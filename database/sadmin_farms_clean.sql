-- ============================================================================
-- GATZ SmartFarm — CENTRAL database (sadmin_farms), CLEAN
-- Empty structure plus ONE platform super admin so you can sign in:
--   email:    admin@gatzsmartfarm.local
--   password: ChangeMe@2026     (change it right after the first login: Profile)
-- Then create farms from the portal (Create Farm). Each farm gets its own database
-- built from database/tenant_schema.sql automatically.
-- Generated 2026-10-27. MySQL 5.5+ compatible (also MariaDB / MySQL 8).
-- ============================================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for users
-- ----------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users`  (
  `user_id` int(11) NOT NULL AUTO_INCREMENT,
  `full_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `role` enum('superadmin','owner','employee') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'employee',
  `status` tinyint(1) NOT NULL DEFAULT 0 COMMENT '-1=disabled/rejected, 0=pending approval, 1=active',
  `phone_no` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `is_owner` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `is_global` tinyint(4) NULL DEFAULT 0,
  `reset_token` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `reset_expires` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `reset_attempts` tinyint(4) NOT NULL DEFAULT 0 COMMENT 'Wrong password-reset codes entered',
  PRIMARY KEY (`user_id`) USING BTREE,
  UNIQUE INDEX `uq_email`(`email`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for farms
-- ----------------------------
DROP TABLE IF EXISTS `farms`;
CREATE TABLE `farms`  (
  `farm_id` int(11) NOT NULL AUTO_INCREMENT,
  `farm_name` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `owner_id` int(11) NOT NULL COMMENT 'FK → users.user_id',
  `farm_status` tinyint(1) NOT NULL DEFAULT 1 COMMENT '1=active, 0=inactive, -1=archived',
  `farm_code` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'Human-friendly invite code employees use to self-register into this specific farm (e.g. FP-744F00)',
  `db_key` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'Internal routing key → database_connections.db_key. Never exposed to end users.',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`farm_id`) USING BTREE,
  UNIQUE INDEX `uq_farm_code`(`farm_code`) USING BTREE,
  UNIQUE INDEX `db_key`(`db_key`) USING BTREE,
  INDEX `fk_farms_owner`(`owner_id`) USING BTREE,
  CONSTRAINT `fk_farms_owner` FOREIGN KEY (`owner_id`) REFERENCES `users` (`user_id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for database_connections
-- ----------------------------
DROP TABLE IF EXISTS `database_connections`;
CREATE TABLE `database_connections`  (
  `db_key` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'Matches farms.db_key exactly',
  `db_name` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `db_host` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'localhost',
  `db_user` varchar(80) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `db_pass` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `db_port` smallint(5) UNSIGNED NOT NULL DEFAULT 3306,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `schema_version` int(11) NOT NULL DEFAULT 0 COMMENT 'version of the farm database (tools/migrate.php)',
  `schema_updated_at` datetime NULL DEFAULT NULL COMMENT 'when tools/migrate.php last updated the farm database',
  PRIMARY KEY (`db_key`) USING BTREE,
  UNIQUE INDEX `uq_db_name`(`db_name`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for assigned_farms
-- ----------------------------
DROP TABLE IF EXISTS `assigned_farms`;
CREATE TABLE `assigned_farms`  (
  `assignment_id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL COMMENT 'FK → users.user_id',
  `farm_id` int(11) NOT NULL COMMENT 'FK → farms.farm_id',
  `assigned_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`assignment_id`) USING BTREE,
  UNIQUE INDEX `uq_user_farm`(`user_id`, `farm_id`) USING BTREE,
  INDEX `fk_af_farm`(`farm_id`) USING BTREE,
  CONSTRAINT `fk_af_farm` FOREIGN KEY (`farm_id`) REFERENCES `farms` (`farm_id`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_af_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Compact;

INSERT INTO `users` (`full_name`, `email`, `password`, `role`, `status`, `phone_no`, `is_owner`, `is_global`) VALUES
('Platform Administrator', 'admin@gatzsmartfarm.local', '$2y$10$r/gIAIktb9o12QUsHZWU/O31kseDwqDmOf5tCRfGSANhDnQC78I4S', 'superadmin', 1, NULL, 0, 1);

SET FOREIGN_KEY_CHECKS = 1;
