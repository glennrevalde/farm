<?php
declare(strict_types=1);

/**
 * Loads the accounting module's classes and settings without starting anything: no session, no error
 * handlers, no database. Used by app/bootstrap.php (accounting pages), app/embed.php (farm pages that post
 * to the books) and the command-line tools.
 */
if (!defined('APP_ROOT')) {
    define('APP_ROOT', dirname(__DIR__));

    $GLOBALS['CONFIG'] = require APP_ROOT . '/config/config.php';
    date_default_timezone_set($GLOBALS['CONFIG']['app']['timezone']);

    spl_autoload_register(function (string $class): void {
        if (!preg_match('/^[A-Za-z][A-Za-z0-9_]*$/', $class)) {
            return;    // namespaced classes (PHPMailer, ...) belong to other autoloaders
        }
        $file = APP_ROOT . '/app/' . $class . '.php';
        if (is_file($file)) {
            require $file;
        }
    });

    require APP_ROOT . '/app/helpers.php';
    require_once dirname(APP_ROOT) . '/config/FarmConnection.php';
}
