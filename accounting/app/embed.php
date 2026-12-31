<?php
declare(strict_types=1);

/**
 * The accounting module as a library, for farm pages that post to the books (config/FarmBooks.php).
 * The farm page has already validated the farm session (config/Connection.php); FarmBridge::bootEmbedded()
 * opens the same farm's books for the same person when the first posting is made.
 */
require_once __DIR__ . '/init.php';
