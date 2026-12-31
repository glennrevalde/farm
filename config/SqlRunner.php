<?php
// config/SqlRunner.php
//
// Executes a .sql script (as exported by Navicat / phpMyAdmin) through PDO.
// Understands quoted strings, -- / # / /* */ comments and DELIMITER changes,
// so files containing triggers or events can be run without the mysql client.

if (!function_exists('sql_split_statements')) {

    /** Splits SQL text into individual statements. */
    function sql_split_statements(string $sql): array
    {
        $sql   = str_replace("\r\n", "\n", $sql);
        $len   = strlen($sql);
        $delim = ';';
        $buf   = '';
        $out   = [];
        $i     = 0;
        $atLineStart = true;

        while ($i < $len) {
            // DELIMITER command (only at the start of a line)
            if ($atLineStart && strncasecmp(substr($sql, $i, 10), 'DELIMITER ', 10) === 0) {
                $eol = strpos($sql, "\n", $i);
                $eol = $eol === false ? $len : $eol;
                $delim = trim(substr($sql, $i + 10, $eol - $i - 10));
                $i = $eol + 1;
                continue;
            }

            $c  = $sql[$i];
            $c2 = $i + 1 < $len ? $sql[$i + 1] : '';

            // comments
            if (($c === '-' && $c2 === '-' && ($i + 2 >= $len || ctype_space($sql[$i + 2]))) || $c === '#') {
                $eol = strpos($sql, "\n", $i);
                $i = $eol === false ? $len : $eol;
                continue;
            }
            if ($c === '/' && $c2 === '*') {
                $end = strpos($sql, '*/', $i + 2);
                $end = $end === false ? $len : $end + 2;
                // keep MySQL executable comments (/*! ... */)
                if (($sql[$i + 2] ?? '') === '!') {
                    $buf .= substr($sql, $i, $end - $i);
                }
                $i = $end;
                continue;
            }

            // quoted strings / identifiers
            if ($c === "'" || $c === '"' || $c === '`') {
                $j = $i + 1;
                while ($j < $len) {
                    if ($sql[$j] === '\\' && $c !== '`') { $j += 2; continue; }
                    if ($sql[$j] === $c) {
                        if (($sql[$j + 1] ?? '') === $c) { $j += 2; continue; }
                        break;
                    }
                    $j++;
                }
                $buf .= substr($sql, $i, $j - $i + 1);
                $i = $j + 1;
                $atLineStart = false;
                continue;
            }

            // delimiter
            if (substr($sql, $i, strlen($delim)) === $delim) {
                if (trim($buf) !== '') {
                    $out[] = trim($buf);
                }
                $buf = '';
                $i += strlen($delim);
                continue;
            }

            $buf .= $c;
            if ($c === "\n") {
                $atLineStart = true;
            } elseif (!ctype_space($c)) {
                $atLineStart = false;
            }
            $i++;
        }
        if (trim($buf) !== '') {
            $out[] = trim($buf);
        }
        return $out;
    }

    /** Runs every statement of $sqlText on $pdo. Throws on the first failure. */
    function run_sql_script(PDO $pdo, string $sqlText): int
    {
        $n = 0;
        foreach (sql_split_statements($sqlText) as $stmt) {
            $pdo->exec($stmt);
            $n++;
        }
        return $n;
    }
}
