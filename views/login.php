<?php
// Sign-in and password reset are handled by the central portal
// (globalxadminzportal/login.php → "Forgot password"). This page only redirects there.
header('Location: ../globalxadminzportal/login.php');
exit;
