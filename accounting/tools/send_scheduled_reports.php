<?php
declare(strict_types=1);

/**
 * E-mails memorized reports that have a schedule (daily / weekly / monthly) as CSV attachments.
 * Run once a day, e.g.  0 6 * * *  php /path/to/FarmSystem/accounting/tools/send_scheduled_reports.php
 * The same line sends the reports of every active farm (or add --farm=N for one farm).
 * Uses PHP mail(); configure sendmail / SMTP in php.ini for your server.
 * Each report runs with the permissions of the user who memorized it.
 */
if (PHP_SAPI !== 'cli') {
    exit('Run this from the command line.');
}
require __DIR__ . '/../app/bootstrap.php';
require __DIR__ . '/lib.php';

// Each farm's reports are sent from its own database. Without --farm the script runs itself once per active
// farm, each in a separate process, so nothing read for one farm is ever at hand while another farm's reports are made.
$opts = getopt('', ['farm:']);
if (!isset($opts['farm'])) {
    $ids = central_db()->query("SELECT f.farm_id FROM farms f JOIN database_connections dc ON dc.db_key = f.db_key AND dc.is_active = 1
                                 WHERE f.farm_status = 1 ORDER BY f.farm_id")->fetchAll(PDO::FETCH_COLUMN);
    if (!function_exists('passthru')) {
        out('passthru() is switched off: run this script once per farm with --farm=N (' . implode(', ', $ids) . ').');
        exit(1);
    }
    foreach ($ids as $fid) {
        out('--- farm ' . $fid);
        passthru(escapeshellarg(PHP_BINARY) . ' ' . escapeshellarg(__FILE__) . ' --farm=' . (int)$fid);
    }
    exit(0);
}
try {
    FarmBridge::openFarm((int)$opts['farm']);
} catch (Throwable $e) {
    out('Farm ' . (int)$opts['farm'] . ' could not be opened: ' . $e->getMessage());
    exit(0);
}
if (!Schema::ready()) {
    out('Farm ' . (int)$opts['farm'] . ' has no accounting tables yet (run tools/migrate.php): nothing sent.');
    exit(0);
}

$due = DB::all(
    "SELECT m.*, u.status FROM memorized_reports m JOIN acct_users u ON u.id = m.created_by
      WHERE m.schedule IS NOT NULL AND m.email_to IS NOT NULL AND u.status = 'active'
        AND (m.last_sent_at IS NULL
             OR (m.schedule = 'daily' AND m.last_sent_at < CURDATE())
             OR (m.schedule = 'weekly' AND m.last_sent_at < CURDATE() - INTERVAL 6 DAY)
             OR (m.schedule = 'monthly' AND m.last_sent_at < CURDATE() - INTERVAL 1 MONTH))"
);
$company = Settings::get('company_name');
foreach ($due as $m) {
    Auth::actAs((int)$m['created_by']);
    if (!Access::page($m['report_key'])) {
        out("Skipped {$m['name']}: the owner no longer has access.");
        continue;
    }
    $def = Access::pageDef($m['report_key']);
    parse_str((string)$m['query_string'], $q);
    $_GET = $q;
    [$head, $rows] = Report::csvFor($def['params']['report'] ?? '');
    $fh = fopen('php://temp', 'w+');
    fputcsv($fh, $head, ',', '"', '');
    foreach ($rows as $r) {
        fputcsv($fh, $r, ',', '"', '');
    }
    rewind($fh);
    $csv = stream_get_contents($fh);
    $boundary = 'b' . bin2hex(random_bytes(8));
    $file = preg_replace('/\W+/', '_', strtolower($m['name'])) . '.csv';
    $body = "--$boundary\r\nContent-Type: text/plain; charset=utf-8\r\n\r\n{$m['name']} from $company, generated " . date('m/d/Y h:i A') . ".\r\n"
        . "--$boundary\r\nContent-Type: text/csv; name=\"$file\"\r\nContent-Transfer-Encoding: base64\r\nContent-Disposition: attachment; filename=\"$file\"\r\n\r\n"
        . chunk_split(base64_encode($csv)) . "--$boundary--";
    $ok = @mail((string)$m['email_to'], $m['name'] . ' - ' . $company, $body, "MIME-Version: 1.0\r\nContent-Type: multipart/mixed; boundary=\"$boundary\"");
    DB::update('memorized_reports', ['last_sent_at' => date('Y-m-d H:i:s')], 'id = :id', ['id' => $m['id']]);
    Audit::log($ok ? 'report_emailed' : 'report_email_failed', 'home', 'memorized_report', (int)$m['id'], $m['name'], ['reason' => 'To ' . $m['email_to'], 'page_key' => $m['report_key']]);
    out(($ok ? 'Sent ' : 'FAILED ') . $m['name'] . ' to ' . $m['email_to']);
}
out(count($due) . ' scheduled report(s) processed.');
