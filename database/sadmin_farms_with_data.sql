-- ============================================================================
-- GATZ SmartFarm — CENTRAL database (sadmin_farms), WITH YOUR DATA
-- Your users, farms, farm database connections and farm assignments as exported on
-- 2026-10-26, plus the users.reset_attempts and database_connections.schema_version /
-- schema_updated_at columns. Importing REPLACES these 4 tables. Then open the portal's
-- Update Databases page (or run php tools/migrate.php) to bring the farm databases up to date.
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

-- Records of users
INSERT INTO `users` (`user_id`, `full_name`, `email`, `password`, `role`, `status`, `phone_no`, `is_owner`, `created_at`, `is_global`, `reset_token`, `reset_expires`) VALUES
('18', 'Louis Vincent Tajanlangit', 'vinxvadezxz@gmail.com', '$2y$10$unSNdgG8/GG/mbEAjLosuu3/r2pFBYseYFCcvRZjOneyACvLSmktS', 'superadmin', '1', '+639295634050', '1', '2026-03-23 16:29:53', '1', NULL, NULL),
('19', 'Fermin Rivera Revalde', 'revaldefermin@gmail.com', '$2y$10$ku93IMFHM/.Zg9GXcvSonuCiSHjO9U9GkyP8vSu3l6.IPjY4gu5g2', 'superadmin', '1', '+639153774410', '0', '2026-03-23 16:32:34', '1', NULL, NULL),
('20', 'Glenn Revalde Tajanlangit', 'glennrevalde@gmail.com', '$2y$10$hR/u05Jp4pjv/j3SRBFL3eHk3jFEszSH3IOHn5np/ilyKNPSyp49u', 'superadmin', '1', '+639225557328', '0', '2026-03-23 16:37:12', '1', NULL, NULL),
('21', 'Glenn Revalde Tajanlangit', 'glennrevalde@yahoo.com', '$2y$10$pScdPFRNZZ3kelj/bSGbPuOF8Gbxr.YLQxR5MgH.V8HI6WsQ8hszy', 'superadmin', '1', '09225557328', '1', '2026-03-23 16:38:09', '0', NULL, NULL),
('22', 'Louis Vincent Tajanlangit', 'vinxvade@gmail.com', '$2y$10$7u42454sIWdoYaJ3uYbtJ.cqcbvbHOFYK2HEZMvCux4n7RzHBQoAy', 'employee', '1', '09624361162', '0', '2026-03-23 17:39:58', '0', NULL, NULL),
('23', 'Fermin Revalde', 'fermin.revalde@Proton.me', '$2y$10$bQc/3L7.nqMoXLiVrQTbTOEzY/gazywmzHAk85lTUaq1n/X1Sg1ce', 'employee', '1', '+639153774410', '0', '2026-03-23 17:40:40', '0', NULL, NULL),
('24', 'Ernedita Demil', 'larrydemil27@gmail.com', '$2y$10$hfzUltqyuIKfP.0fL0Sao.IpfecfkaOnKnek8PjYE5l/ZoyZ7pcZ2', 'employee', '1', '09353720233', '0', '2026-03-27 17:48:19', '0', NULL, NULL),
('25', 'jonerie', 'jonerietabotabo@gmail.com', '$2y$10$5nx.UqjYAFv5VpVt2Bu/iutw6i56YQFlPxDBpXEbolqPAjByooFtC', 'employee', '1', '09662540485', '0', '2026-05-19 14:28:24', '0', NULL, NULL),
('26', 'Bryan', 'bryanalegres@gmail.com', '$2y$10$gNHyZ5CXEgvZO42UmbE/b.DSeFNEXWkbOQebKuXLnzdsNhOZhTGEy', 'employee', '1', '09667428437', '0', '2026-05-19 14:28:35', '0', NULL, NULL);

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

-- Records of farms
INSERT INTO `farms` (`farm_id`, `farm_name`, `owner_id`, `farm_status`, `farm_code`, `db_key`, `created_at`) VALUES
('14', 'GA Trizom Farms Inc.', '21', '1', 'FP-B5DEAA', 'farm_ece1244a0a8a', '2026-03-23 17:33:14'),
('15', 'CCCS Piggery Farm', '21', '1', 'FP-4CA63B', 'farm_2c2f039c3eb2', '2026-03-23 17:58:11'),
('16', 'Test Farm', '21', '1', 'FP-DF08AC', 'farm_489abd37a481', '2026-03-29 21:06:17');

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

-- Records of database_connections
INSERT INTO `database_connections` (`db_key`, `db_name`, `db_host`, `db_user`, `db_pass`, `db_port`, `is_active`, `created_at`) VALUES
('farm_2c2f039c3eb2', 'cccs_farms', 'localhost', 'cccs_farms_140', '11c3a2798e07038f', '3306', '1', '2026-03-23 17:58:11'),
('farm_489abd37a481', 'test_farms', 'localhost', 'test_farm_526', '077a0e7d04b80b4f', '3306', '1', '2026-03-29 21:06:17'),
('farm_ece1244a0a8a', 'ga_trizom_farms_inc', 'localhost', 'ga_trizom_fa_656', '5a4b204431f28d22', '3306', '1', '2026-03-23 17:33:14');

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

-- Records of assigned_farms
INSERT INTO `assigned_farms` (`assignment_id`, `user_id`, `farm_id`, `assigned_at`) VALUES
('37', '21', '14', '2026-03-23 17:33:14'),
('38', '22', '14', '2026-03-23 17:39:58'),
('40', '23', '14', '2026-03-23 17:40:40'),
('42', '21', '15', '2026-03-23 17:58:11'),
('43', '22', '15', '2026-03-23 18:28:11'),
('44', '23', '15', '2026-03-23 18:30:20'),
('46', '24', '15', '2026-03-27 17:48:19'),
('48', '21', '16', '2026-03-29 21:06:17'),
('49', '22', '16', '2026-03-29 21:08:54'),
('50', '23', '16', '2026-04-12 17:25:30'),
('52', '25', '15', '2026-05-19 14:28:24'),
('53', '26', '15', '2026-05-19 14:28:35');

SET FOREIGN_KEY_CHECKS = 1;
