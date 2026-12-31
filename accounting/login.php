<?php
declare(strict_types=1);

// The books have no log-in page of their own: people sign in through the farm portal and open
// Accounting from the farm's navigation bar. app/bootstrap.php sends anyone without a valid farm
// session to the portal first.
require __DIR__ . '/app/bootstrap.php';
redirect(url('home.dashboard'));
