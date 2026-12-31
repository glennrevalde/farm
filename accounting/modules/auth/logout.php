<?php
declare(strict_types=1);

// Log out of the farm system (the books share its session)
Auth::logout();
redirect(FarmBridge::portalUrl('logout.php'));
