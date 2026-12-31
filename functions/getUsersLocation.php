<?php
// functions/getUsersLocation.php
//
// Sets $USER_LOCATION_ to the location the logged-in farm user is restricted to.
// 1000 means "all locations" (farm super admin). Pages compare against 1000.

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}
require_once __DIR__ . '/../config/Connection.php';
require_once __DIR__ . '/../config/Queries.php';

if (!function_exists('getUsersLocation')) {
    function getUsersLocation($conn, $user_id)
    {
        $result = retrieveData($conn, "SELECT LOCATION_ID FROM users WHERE USER_ID = :user_id", [':user_id' => $user_id]);
        if (!empty($result)) {
            return $result[0]['LOCATION_ID'];
        }
        return null; // no location assigned
    }
}

$USER_LOCATION_ = getUsersLocation($conn, $_SESSION['user']['USER_ID'] ?? 0);
