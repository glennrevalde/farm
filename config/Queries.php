<?php
// config/Queries.php
//
// Small helpers around PDO prepared statements.
// On a database error the request stops with a generic message (details go to the PHP error log;
// set APP_DEBUG=true in config/.env to show them on screen while developing).

require_once __DIR__ . '/Database.php';

if (!function_exists('retrieveData')) {

    function farm_query_failed(PDOException $e, string $sql): void
    {
        error_log('[FarmSystem] SQL error: ' . $e->getMessage() . ' | ' . preg_replace('/\s+/', ' ', $sql));
        app_abort(app_debug() ? 'Database error: ' . $e->getMessage() : 'A database error occurred. Please try again.', 500);
    }

    /**
     * Runs a SELECT and returns all rows as associative arrays.
     * @param PDO    $conn
     * @param string $sql    query with ? or :named placeholders
     * @param array  $params values for the placeholders
     */
    function retrieveData($conn, $sql, $params = [])
    {
        try {
            $stmt = $conn->prepare($sql);
            $stmt->execute($params);
            return $stmt->fetchAll(PDO::FETCH_ASSOC);
        } catch (PDOException $e) {
            farm_query_failed($e, $sql);
        }
        return [];
    }

    /**
     * Runs an INSERT / UPDATE / DELETE. Returns true on success.
     */
    function modifyTable($conn, $sql, $params = [])
    {
        try {
            $stmt = $conn->prepare($sql);
            $stmt->execute($params);
            return true;
        } catch (PDOException $e) {
            farm_query_failed($e, $sql);
        }
        return false;
    }
}
