<?php
/**
 * tools/migrate.php — brings existing databases up to date WITHOUT deleting anything.
 *
 *   php tools/migrate.php            apply changes to the central DB and every farm DB
 *   php tools/migrate.php --dry-run  only show what would change
 *   php tools/migrate.php --farm=ga_trizom_farms_inc   limit to one farm database
 *
 * What it does (details in config/FarmMigrator.php):
 *   Central DB: users.reset_attempts; database_connections.schema_version / schema_updated_at.
 *   Each farm DB listed in database_connections:
 *     - keeps the farm's old stock and purchase tables as legacy_* (items, feeds, medicines, vaccines, ...);
 *     - adds the missing tables and columns of database/tenant_schema.sql (farm tables and the
 *       accounting tables), the missing triggers and default rows;
 *     - loads the setup data of the books (chart of accounts, lists, roles) into empty accounting tables;
 *     - once: carries the farm's stock (as opening inventory), suppliers, buyers and the book value of
 *       its animals over into its books.
 *   No table, column or row is deleted: old tables are renamed legacy_*, and only the farm records' foreign
 *   keys to those old tables are taken off. One update at a time per server.
 *
 * Back up every database first (phpMyAdmin > Export). Works on MySQL 5.5+ / MariaDB.
 * Run it from a terminal (XAMPP: C:\xampp\php\php.exe tools\migrate.php). The platform super admin can
 * also run it from the admin portal: Farm Dashboard > Update Databases.
 */

if (PHP_SAPI !== 'cli') {
    http_response_code(404);
    exit;
}

require_once __DIR__ . '/../config/FarmMigrator.php';

$dry  = in_array('--dry-run', $argv, true);
$only = null;
foreach ($argv as $a) {
    if (strpos($a, '--farm=') === 0) {
        $only = substr($a, 7);
    }
}

$mig = new FarmMigrator($dry);
$stopped = null;
try {
    $mig->central();
    $mig->farms($only);
} catch (RuntimeException $e) {
    $stopped = $e->getMessage();
} finally {
    $mig->cleanup();
}
if ($stopped !== null) {
    fwrite(STDERR, $stopped . PHP_EOL);
    exit(1);
}
echo PHP_EOL . ($dry ? 'Dry run finished: ' : 'Finished: ') . "{$mig->changes} change(s), {$mig->errors} error(s)." . PHP_EOL;
exit($mig->errors > 0 ? 1 : 0);
