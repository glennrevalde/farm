<?php
// config/SadminConnection.php
//
// Connection to the CENTRAL database (sadmin_farms): users, farms, assigned_farms,
// database_connections. Used by the portal (globalxadminzportal/*).
//
// Sets $conn for the portal pages. Farm-app code that needs the central database
// while $conn holds the farm database must call central_db() instead of including
// this file, so the farm connection is not overwritten.

require_once __DIR__ . '/Database.php';

/* Kept for compatibility with older code that reads these keys */
$SETTINGS["USERS"]     = '';
$SETTINGS["USERSData"] = '';
$SETTINGS["UserBadge"] = '';
$SETTINGS["UserName"]  = '';

$conn = central_db();
