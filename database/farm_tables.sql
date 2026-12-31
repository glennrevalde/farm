-- ============================================================================
-- GATZ SmartFarm — farm tables of a farm (tenant) database
-- This is the farm half of database/tenant_schema.sql; the other half is the
-- accounting module (accounting/database/schema.sql, triggers.sql and
-- farm_seed.sql). tools/build_schema.php joins them into tenant_schema.sql.
-- Edit this file (not tenant_schema.sql), then run: php tools/build_schema.php
-- MySQL 5.5+ compatible. Running it on an existing farm database DROPS its
-- tables — use tools/migrate.php to upgrade an existing farm instead.
-- ============================================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for access_control
-- ----------------------------
DROP TABLE IF EXISTS `access_control`;
CREATE TABLE `access_control`  (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `dashboard` tinyint(1) NULL DEFAULT 0,
  `animal_record` tinyint(1) NULL DEFAULT 0,
  `farm_roles` tinyint(4) NULL DEFAULT 0,
  `employee_list` tinyint(4) NULL DEFAULT 0,
  `animal_type` tinyint(1) NULL DEFAULT 0,
  `location` tinyint(1) NULL DEFAULT 0,
  `building` tinyint(1) NULL DEFAULT 0,
  `pen` tinyint(1) NULL DEFAULT 0,
  `breed` tinyint(1) NULL DEFAULT 0,
  `veterinary` tinyint(1) NULL DEFAULT 0,
  `diseases` tinyint(1) NULL DEFAULT 0,
  `buyer` tinyint(1) NULL DEFAULT 0,
  `costing` tinyint(1) NULL DEFAULT 0,
  `animal_cost` tinyint(1) NULL DEFAULT 0,
  `feed_consumption` tinyint(1) NULL DEFAULT 0,
  `medication_treatment` tinyint(1) NULL DEFAULT 0,
  `vaccinations` tinyint(1) NULL DEFAULT 0,
  `vitamins_supplements` tinyint(1) NULL DEFAULT 0,
  `veterinary_checkups` tinyint(1) NULL DEFAULT 0,
  `farm` tinyint(1) NULL DEFAULT 0,
  `animal_class` tinyint(1) NULL DEFAULT 0,
  `edit_bio_info` tinyint(1) NULL DEFAULT 0,
  `event_scheduler` tinyint(1) NULL DEFAULT 0,
  `animal_transfer` tinyint(1) NULL DEFAULT 0,
  `sow_status` tinyint(1) NULL DEFAULT 0,
  `fcr_management` tinyint(1) NULL DEFAULT 0,
  `animal_weights` tinyint(1) NULL DEFAULT 0,
  `animal_operations` tinyint(1) NULL DEFAULT 0,
  `sow_cards` tinyint(1) NULL DEFAULT 0,
  `birth_certificate` tinyint(1) NULL DEFAULT 0,
  `cost_transfer` tinyint(1) NULL DEFAULT 0,
  `analytics_dashboard` tinyint(1) NULL DEFAULT 0,
  `animals_livestock_analytics` tinyint(1) NULL DEFAULT 0,
  `medicine_analytics` tinyint(1) NULL DEFAULT 0,
  `vitamins_supplements_analytics` tinyint(1) NULL DEFAULT 0,
  `vaccines_analytics` tinyint(1) NULL DEFAULT 0,
  `feeds_feeding_analytics` tinyint(1) NULL DEFAULT 0,
  `housing_facilities_analytics` tinyint(1) NULL DEFAULT 0,
  `farm_equipment_tools_analytics` tinyint(1) NULL DEFAULT 0,
  `sanitation_waste_analytics` tinyint(1) NULL DEFAULT 0,
  `breeding_reproduction_analytics` tinyint(1) NULL DEFAULT 0,
  `administration_records_analytics` tinyint(1) NULL DEFAULT 0,
  `maintenance_parts_analytics` tinyint(1) NULL DEFAULT 0,
  `utilities_consumables_analytics` tinyint(1) NULL DEFAULT 0,
  `others_analytics` tinyint(1) NULL DEFAULT 0,
  `reports` tinyint(1) NULL DEFAULT 0,
  `animal_report` tinyint(1) NULL DEFAULT 0,
  `active_users_report` tinyint(1) NULL DEFAULT 0,
  `medicine_report` tinyint(1) NULL DEFAULT 0,
  `feeds_feeding_supplies_report` tinyint(1) NULL DEFAULT 0,
  `housing_facilities_report` tinyint(1) NULL DEFAULT 0,
  `farm_equipment_tools_report` tinyint(1) NULL DEFAULT 0,
  `sanitation_waste_management_report` tinyint(1) NULL DEFAULT 0,
  `breeding_reproduction_report` tinyint(1) NULL DEFAULT 0,
  `administration_records_report` tinyint(1) NULL DEFAULT 0,
  `maintenance_parts_report` tinyint(1) NULL DEFAULT 0,
  `utilities_consumables_report` tinyint(1) NULL DEFAULT 0,
  `vitamins_supplements_report` tinyint(1) NULL DEFAULT 0,
  `vaccine_report` tinyint(1) NULL DEFAULT 0,
  `others_report` tinyint(1) NULL DEFAULT 0,
  `audit_log_report` tinyint(1) NULL DEFAULT 0,
  `medication_report` tinyint(1) NULL DEFAULT 0,
  `vaccination_report` tinyint(1) NULL DEFAULT 0,
  `vitamins_supplements_transaction_report` tinyint(1) NULL DEFAULT 0,
  `feeding_transaction_report` tinyint(1) NULL DEFAULT 0,
  `animal_sales_report` tinyint(1) NULL DEFAULT 0,
  `transactions` tinyint(1) NULL DEFAULT 0,
  `individual_operations` tinyint(1) NULL DEFAULT 0,
  `feeding` tinyint(1) NULL DEFAULT 0,
  `medication` tinyint(1) NULL DEFAULT 0,
  `vitamins_supplements_trans` tinyint(1) NULL DEFAULT 0,
  `check_ups` tinyint(1) NULL DEFAULT 0,
  `vaccination` tinyint(1) NULL DEFAULT 0,
  `purchases` tinyint(1) NULL DEFAULT 0,
  `sell_animals` tinyint(1) NULL DEFAULT 0,
  `batch_group_operations` tinyint(1) NULL DEFAULT 0,
  `group_medication` tinyint(1) NULL DEFAULT 0,
  `group_vitamins` tinyint(1) NULL DEFAULT 0,
  `group_checkup` tinyint(1) NULL DEFAULT 0,
  `group_vaccination` tinyint(1) NULL DEFAULT 0,
  `group_sell_animals` tinyint(1) NULL DEFAULT 0,
  `group_mortality` tinyint(1) NULL DEFAULT 0,
  `settings` tinyint(1) NULL DEFAULT 0,
  `manage_accounts` tinyint(1) NULL DEFAULT 0,
  `audit_logs` tinyint(1) NULL DEFAULT 0,
  `created_at` datetime NOT NULL,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `suppliers` tinyint(1) NULL DEFAULT 0,
  `concerns` tinyint(4) NULL DEFAULT 0,
  `file_concerns` tinyint(4) NULL DEFAULT 0,
  `animal_misc_fees` tinyint(4) NULL DEFAULT 0,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `unique_user_access`(`user_id`) USING BTREE,
  CONSTRAINT `access_control_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`USER_ID`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8 COLLATE = utf8_general_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for animal_classifications
-- ----------------------------
DROP TABLE IF EXISTS `animal_classifications`;
CREATE TABLE `animal_classifications`  (
  `CLASS_ID` int(11) NOT NULL AUTO_INCREMENT,
  `STAGE_NAME` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `MIN_DAYS` int(11) NOT NULL,
  `MAX_DAYS` int(11) NOT NULL,
  `REQUIRED_SEX` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `FCR` decimal(10, 2) NULL DEFAULT NULL,
  `UPDATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`CLASS_ID`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for animal_fcr_logs
-- ----------------------------
DROP TABLE IF EXISTS `animal_fcr_logs`;
CREATE TABLE `animal_fcr_logs`  (
  `LOG_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_ID` int(11) NOT NULL,
  `PEN_ID` int(11) NOT NULL,
  `LOG_DATE` date NOT NULL,
  `BIRTH_WEIGHT` decimal(10, 2) NULL DEFAULT 0.00,
  `FEED_SHARE_KG` decimal(10, 2) NOT NULL COMMENT 'Total Pen Feed / Animal Count',
  `FCR_USED` decimal(10, 4) NOT NULL,
  `TOTAL_GAIN_EST` decimal(10, 2) NOT NULL,
  `ESTIMATED_WEIGHT` decimal(10, 2) NOT NULL,
  `ACTUAL_WEIGHT` decimal(10, 2) NOT NULL,
  `VARIANCE` decimal(10, 2) NOT NULL,
  `CREATED_BY` int(11) NULL DEFAULT NULL,
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`LOG_ID`) USING BTREE,
  INDEX `idx_animal_fcr`(`ANIMAL_ID`) USING BTREE,
  CONSTRAINT `animal_fcr_logs_ibfk_1` FOREIGN KEY (`ANIMAL_ID`) REFERENCES `animal_records` (`ANIMAL_ID`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for animal_misc_fees
-- ----------------------------
DROP TABLE IF EXISTS `animal_misc_fees`;
CREATE TABLE `animal_misc_fees`  (
  `FEE_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_ID` int(11) NOT NULL,
  `AMOUNT` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `FEE_DESCRIPTION` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`FEE_ID`) USING BTREE,
  INDEX `ANIMAL_ID`(`ANIMAL_ID`) USING BTREE,
  CONSTRAINT `animal_misc_fees_ibfk_1` FOREIGN KEY (`ANIMAL_ID`) REFERENCES `animal_records` (`ANIMAL_ID`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for animal_records
-- ----------------------------
DROP TABLE IF EXISTS `animal_records`;
CREATE TABLE `animal_records`  (
  `ANIMAL_ID` int(11) NOT NULL AUTO_INCREMENT,
  `TAG_NO` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `ANIMAL_TYPE_ID` int(11) NULL DEFAULT NULL,
  `BREED_ID` int(11) NULL DEFAULT NULL,
  `BIRTH_DATE` date NULL DEFAULT NULL,
  `SEX` char(1) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `WEIGHT_AT_BIRTH` decimal(10, 2) NULL DEFAULT 0.00,
  `WEANING_WEIGHT` decimal(10, 2) NULL DEFAULT NULL,
  `CURRENT_ESTIMATED_WEIGHT` decimal(10, 2) NULL DEFAULT 0.00,
  `CURRENT_ACTUAL_WEIGHT` decimal(10, 2) NULL DEFAULT 0.00,
  `ACQUISITION_COST` decimal(10, 2) NULL DEFAULT 0.00,
  `CURRENT_STATUS` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `LOCATION_ID` int(11) NULL DEFAULT NULL,
  `BUILDING_ID` int(11) NULL DEFAULT NULL,
  `PEN_ID` int(11) NULL DEFAULT NULL,
  `IS_ACTIVE` tinyint(1) NULL DEFAULT NULL,
  `CREATED_AT` datetime NULL DEFAULT NULL,
  `UPDATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `LAST_COST_RESET_DATE` datetime NULL DEFAULT NULL,
  `ANIMAL_ITEM_ID` int(11) NULL DEFAULT NULL,
  `MOTHER_ID` int(11) NULL DEFAULT NULL,
  `FATHER_ID` int(11) NULL DEFAULT NULL,
  `CLASS_ID` int(11) NULL DEFAULT NULL,
  `IS_PURCHASED` tinyint(1) NOT NULL DEFAULT 0 COMMENT '1 = Purchased, 0 = Farm Born',
  `TOTAL_MISC_AMT` decimal(12, 2) NULL DEFAULT 0.00,
  `DATE_OF_DEATH` datetime NULL DEFAULT NULL,
  `PURCHASE_TXN_ID` int(11) NULL DEFAULT NULL COMMENT 'bill or cash voucher in the books for a bought animal',
  PRIMARY KEY (`ANIMAL_ID`) USING BTREE,
  INDEX `ix_ar_purchase_txn`(`PURCHASE_TXN_ID`) USING BTREE,
  INDEX `idx_tag_no`(`TAG_NO`) USING BTREE,
  INDEX `idx_current_status`(`CURRENT_STATUS`) USING BTREE,
  INDEX `ANIMAL_TYPE_ID`(`ANIMAL_TYPE_ID`) USING BTREE,
  INDEX `BREED_ID`(`BREED_ID`) USING BTREE,
  INDEX `LOCATION_ID`(`LOCATION_ID`) USING BTREE,
  INDEX `BUILDING_ID`(`BUILDING_ID`) USING BTREE,
  INDEX `PEN_ID`(`PEN_ID`) USING BTREE,
  INDEX `fk_animal_class`(`CLASS_ID`) USING BTREE,
  INDEX `fk_mother_id`(`MOTHER_ID`) USING BTREE,
  CONSTRAINT `animal_records_ibfk_1` FOREIGN KEY (`ANIMAL_TYPE_ID`) REFERENCES `animal_type` (`ANIMAL_TYPE_ID`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `animal_records_ibfk_2` FOREIGN KEY (`BREED_ID`) REFERENCES `breeds` (`BREED_ID`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `animal_records_ibfk_3` FOREIGN KEY (`LOCATION_ID`) REFERENCES `locations` (`LOCATION_ID`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `animal_records_ibfk_4` FOREIGN KEY (`BUILDING_ID`) REFERENCES `buildings` (`BUILDING_ID`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `animal_records_ibfk_5` FOREIGN KEY (`PEN_ID`) REFERENCES `pens` (`PEN_ID`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_animal_class` FOREIGN KEY (`CLASS_ID`) REFERENCES `animal_classifications` (`CLASS_ID`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_mother_id` FOREIGN KEY (`MOTHER_ID`) REFERENCES `animal_records` (`ANIMAL_ID`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for animal_sales
-- ----------------------------
DROP TABLE IF EXISTS `animal_sales`;
CREATE TABLE `animal_sales`  (
  `sale_id` int(11) NOT NULL AUTO_INCREMENT,
  `animal_id` int(11) NOT NULL,
  `sale_date` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `customer_name` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci NULL DEFAULT NULL,
  `weight_at_sale` decimal(10, 2) NULL DEFAULT NULL,
  `price_per_kg` decimal(10, 2) NULL DEFAULT NULL,
  `final_sale_price` decimal(12, 2) NOT NULL,
  `cost_acquisition` decimal(12, 2) NULL DEFAULT 0.00,
  `cost_feed_total` decimal(12, 2) NULL DEFAULT 0.00,
  `cost_medication_total` decimal(12, 2) NULL DEFAULT 0.00,
  `cost_vaccination_total` decimal(12, 2) NULL DEFAULT 0.00,
  `cost_checkup_total` decimal(12, 2) NULL DEFAULT 0.00,
  `cost_vitamins_total` decimal(12, 2) NULL DEFAULT 0.00,
  `cost_overhead` decimal(12, 2) NULL DEFAULT 0.00,
  `total_net_worth` decimal(12, 2) NULL DEFAULT 0.00,
  `gross_profit` decimal(12, 2) NULL DEFAULT 0.00,
  `notes` text CHARACTER SET utf8 COLLATE utf8_general_ci NULL,
  `created_by` int(11) NULL DEFAULT NULL,
  `transaction_type` tinyint(1) NULL DEFAULT 1 COMMENT '1=Sale, 0=Mortality',
  `batch_id` varchar(50) CHARACTER SET utf8 COLLATE utf8_general_ci NULL DEFAULT NULL,
  `customer_id` int(11) NULL DEFAULT NULL COMMENT 'buyer in the books (customers.id)',
  `acct_txn_id` int(11) NULL DEFAULT NULL COMMENT 'sales receipt in the books (transactions.id)',
  `cost_txn_id` int(11) NULL DEFAULT NULL COMMENT 'cost of livestock sold entry in the books',
  `book_value` decimal(12, 2) NULL DEFAULT NULL COMMENT 'book value relieved from Livestock',
  PRIMARY KEY (`sale_id`) USING BTREE,
  INDEX `ix_as_sale_date`(`sale_date`) USING BTREE,
  INDEX `animal_id`(`animal_id`) USING BTREE,
  CONSTRAINT `animal_sales_ibfk_1` FOREIGN KEY (`animal_id`) REFERENCES `animal_records` (`ANIMAL_ID`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8 COLLATE = utf8_general_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for animal_type
-- ----------------------------
DROP TABLE IF EXISTS `animal_type`;
CREATE TABLE `animal_type`  (
  `ANIMAL_TYPE_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_TYPE_NAME` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`ANIMAL_TYPE_ID`) USING BTREE,
  INDEX `idx_animal_type_name`(`ANIMAL_TYPE_NAME`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for audit_logs
-- ----------------------------
DROP TABLE IF EXISTS `audit_logs`;
CREATE TABLE `audit_logs`  (
  `LOG_ID` int(11) NOT NULL AUTO_INCREMENT,
  `USER_ID` int(11) NULL DEFAULT NULL,
  `USERNAME` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `ACTION_TYPE` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `TABLE_NAME` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `ACTION_DETAILS` varchar(4000) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `IP_ADDRESS` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `LOG_DATE` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`LOG_ID`) USING BTREE,
  INDEX `idx_audit_date`(`LOG_DATE`) USING BTREE,
  INDEX `idx_user_id`(`USER_ID`) USING BTREE,
  INDEX `idx_action_type`(`ACTION_TYPE`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for breeds
-- ----------------------------
DROP TABLE IF EXISTS `breeds`;
CREATE TABLE `breeds`  (
  `BREED_ID` int(11) NOT NULL AUTO_INCREMENT,
  `BREED_NAME` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `ANIMAL_TYPE_ID` int(11) NULL DEFAULT NULL,
  PRIMARY KEY (`BREED_ID`) USING BTREE,
  INDEX `idx_breed_name`(`BREED_NAME`(191)) USING BTREE,
  INDEX `ANIMAL_TYPE_ID`(`ANIMAL_TYPE_ID`) USING BTREE,
  CONSTRAINT `breeds_ibfk_1` FOREIGN KEY (`ANIMAL_TYPE_ID`) REFERENCES `animal_type` (`ANIMAL_TYPE_ID`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for buildings
-- ----------------------------
DROP TABLE IF EXISTS `buildings`;
CREATE TABLE `buildings`  (
  `BUILDING_ID` int(11) NOT NULL AUTO_INCREMENT,
  `BUILDING_NAME` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `LOCATION_ID` int(11) NOT NULL,
  `UPDATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`BUILDING_ID`) USING BTREE,
  INDEX `idx_building_name`(`BUILDING_NAME`(191)) USING BTREE,
  INDEX `LOCATION_ID`(`LOCATION_ID`) USING BTREE,
  CONSTRAINT `buildings_ibfk_1` FOREIGN KEY (`LOCATION_ID`) REFERENCES `locations` (`LOCATION_ID`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for check_ups
-- ----------------------------
DROP TABLE IF EXISTS `check_ups`;
CREATE TABLE `check_ups`  (
  `CHECK_UP_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_ID` bigint(20) NOT NULL,
  `VET_NAME` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `CHECKUP_DATE` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `REMARKS` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `COST` decimal(10, 2) NULL DEFAULT 0.00,
  `DATE_UPDATED` datetime NULL DEFAULT NULL,
  PRIMARY KEY (`CHECK_UP_ID`) USING BTREE,
  INDEX `idx_animal_checkup`(`ANIMAL_ID`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for concerns
-- ----------------------------
DROP TABLE IF EXISTS `concerns`;
CREATE TABLE `concerns`  (
  `CONCERN_ID` int(11) NOT NULL AUTO_INCREMENT,
  `USER_ID` int(11) NOT NULL,
  `CATEGORY` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `PRIORITY` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'Medium',
  `SUBJECT` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `DESCRIPTION` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `STATUS` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'Pending',
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `UPDATED_AT` datetime NULL DEFAULT NULL,
  PRIMARY KEY (`CONCERN_ID`) USING BTREE,
  INDEX `user_id_idx`(`USER_ID`) USING BTREE,
  INDEX `status_idx`(`STATUS`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for cost_transfers
-- ----------------------------
DROP TABLE IF EXISTS `cost_transfers`;
CREATE TABLE `cost_transfers`  (
  `TRANSFER_ID` int(11) NOT NULL AUTO_INCREMENT,
  `SOW_ID` int(11) NOT NULL,
  `BOAR_ID` int(11) NULL DEFAULT NULL,
  `SOW_COST` decimal(10, 2) NULL DEFAULT 0.00,
  `BOAR_COST` decimal(10, 2) NULL DEFAULT 0.00,
  `TOTAL_AMOUNT` decimal(10, 2) NOT NULL,
  `PIGLET_COUNT` int(11) NOT NULL,
  `COST_PER_HEAD` decimal(10, 2) NOT NULL,
  `TRANSFER_DATE` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `CREATED_BY` int(11) NULL DEFAULT 1,
  PRIMARY KEY (`TRANSFER_ID`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8 COLLATE = utf8_general_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for disease_treatments
-- ----------------------------
DROP TABLE IF EXISTS `disease_treatments`;
CREATE TABLE `disease_treatments`  (
  `TREATMENT_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_ID` int(11) NOT NULL,
  `DISEASE_ID` int(11) NOT NULL,
  `VET_ID` int(11) NULL DEFAULT NULL,
  `TREATMENT_DATE` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `NOTES` varchar(4000) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  PRIMARY KEY (`TREATMENT_ID`) USING BTREE,
  INDEX `ANIMAL_ID`(`ANIMAL_ID`) USING BTREE,
  INDEX `DISEASE_ID`(`DISEASE_ID`) USING BTREE,
  CONSTRAINT `disease_treatments_ibfk_1` FOREIGN KEY (`ANIMAL_ID`) REFERENCES `animal_records` (`ANIMAL_ID`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `disease_treatments_ibfk_2` FOREIGN KEY (`DISEASE_ID`) REFERENCES `diseases` (`DISEASE_ID`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for diseases
-- ----------------------------
DROP TABLE IF EXISTS `diseases`;
CREATE TABLE `diseases`  (
  `DISEASE_ID` int(11) NOT NULL AUTO_INCREMENT,
  `DISEASE_NAME` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `SYMPTOMS` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `NOTES` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  PRIMARY KEY (`DISEASE_ID`) USING BTREE,
  INDEX `idx_disease_name`(`DISEASE_NAME`(191)) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for employees
-- ----------------------------
DROP TABLE IF EXISTS `employees`;
CREATE TABLE `employees`  (
  `EMPLOYEE_ID` int(11) NOT NULL AUTO_INCREMENT,
  `EMPLOYEE_CODE` int(11) NOT NULL,
  `FULL_NAME` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `POSITION` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `CONTACT_NO` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `HIRE_DATE` date NULL DEFAULT NULL,
  `STATUS` enum('Active','Inactive') CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT 'Active',
  PRIMARY KEY (`EMPLOYEE_ID`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for event_schedules
-- ----------------------------
DROP TABLE IF EXISTS `event_schedules`;
CREATE TABLE `event_schedules`  (
  `EVENT_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_ID` int(11) NOT NULL,
  `EVENT_TYPE` varchar(50) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `ITEM_ID` int(11) NULL DEFAULT NULL,
  `LEGACY_ITEM_ID` int(11) NULL DEFAULT NULL COMMENT 'stock row before the books',
  `START_DATE` datetime NOT NULL,
  `END_DATE` datetime NULL DEFAULT NULL,
  `INTERVAL_DAYS` int(11) NULL DEFAULT NULL,
  `STATUS` enum('Pending','Done','Cancelled','Archived') CHARACTER SET utf8 COLLATE utf8_general_ci NULL DEFAULT 'Pending',
  `COMPLETED_AT` datetime NULL DEFAULT NULL,
  `IS_ACTIVE` tinyint(1) NULL DEFAULT 1,
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`EVENT_ID`) USING BTREE,
  INDEX `ANIMAL_ID`(`ANIMAL_ID`) USING BTREE,
  CONSTRAINT `event_schedules_ibfk_1` FOREIGN KEY (`ANIMAL_ID`) REFERENCES `animal_records` (`ANIMAL_ID`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8 COLLATE = utf8_general_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for farm_roles
-- ----------------------------
DROP TABLE IF EXISTS `farm_roles`;
CREATE TABLE `farm_roles`  (
  `ROLE_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ROLE_NAME` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `DESCRIPTION` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  PRIMARY KEY (`ROLE_ID`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for farm_transactions
-- ----------------------------
DROP TABLE IF EXISTS `farm_transactions`;
CREATE TABLE `farm_transactions`  (
  `TRANS_ID` int(11) NOT NULL AUTO_INCREMENT,
  `TRANS_TYPE_ID` int(11) NOT NULL,
  `TRANS_DATE` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `ANIMAL_ID` int(11) NULL DEFAULT NULL,
  `TAG_NO` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `LOCATION_ID` int(11) NOT NULL,
  `BUILDING_ID` int(11) NULL DEFAULT NULL,
  `PEN_ID` int(11) NULL DEFAULT NULL,
  `ITEM_ID` int(11) NULL DEFAULT NULL,
  `QTY` int(11) NULL DEFAULT NULL,
  `UNIT_ID` int(11) NULL DEFAULT NULL,
  `FEES` decimal(12, 2) NULL DEFAULT NULL,
  `REMARKS` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `CREATED_BY` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  PRIMARY KEY (`TRANS_ID`) USING BTREE,
  INDEX `TRANS_TYPE_ID`(`TRANS_TYPE_ID`) USING BTREE,
  INDEX `ANIMAL_ID`(`ANIMAL_ID`) USING BTREE,
  INDEX `LOCATION_ID`(`LOCATION_ID`) USING BTREE,
  INDEX `BUILDING_ID`(`BUILDING_ID`) USING BTREE,
  INDEX `PEN_ID`(`PEN_ID`) USING BTREE,
  INDEX `ITEM_ID`(`ITEM_ID`) USING BTREE,
  CONSTRAINT `farm_transactions_ibfk_1` FOREIGN KEY (`TRANS_TYPE_ID`) REFERENCES `transaction_types` (`TRANS_TYPE_ID`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `farm_transactions_ibfk_2` FOREIGN KEY (`ANIMAL_ID`) REFERENCES `animal_records` (`ANIMAL_ID`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `farm_transactions_ibfk_3` FOREIGN KEY (`LOCATION_ID`) REFERENCES `locations` (`LOCATION_ID`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `farm_transactions_ibfk_4` FOREIGN KEY (`BUILDING_ID`) REFERENCES `buildings` (`BUILDING_ID`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `farm_transactions_ibfk_5` FOREIGN KEY (`PEN_ID`) REFERENCES `pens` (`PEN_ID`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for fcr_configurations
-- ----------------------------
DROP TABLE IF EXISTS `fcr_configurations`;
CREATE TABLE `fcr_configurations`  (
  `CONFIG_ID` int(11) NOT NULL AUTO_INCREMENT,
  `CONFIG_TYPE` enum('Individual','Location','Building','Pen','Age') CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `LOCATION_ID` int(11) NULL DEFAULT NULL,
  `BUILDING_ID` int(11) NULL DEFAULT NULL,
  `PEN_ID` int(11) NULL DEFAULT NULL,
  `ANIMAL_ID` int(11) NULL DEFAULT NULL,
  `MIN_AGE_DAYS` int(11) NULL DEFAULT NULL,
  `MAX_AGE_DAYS` int(11) NULL DEFAULT NULL,
  `TARGET_FCR` decimal(5, 2) NOT NULL,
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`CONFIG_ID`) USING BTREE,
  INDEX `idx_hierarchy`(`LOCATION_ID`, `BUILDING_ID`, `PEN_ID`) USING BTREE,
  INDEX `idx_animal`(`ANIMAL_ID`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for feed_transactions
-- ----------------------------
DROP TABLE IF EXISTS `feed_transactions`;
CREATE TABLE `feed_transactions`  (
  `FT_ID` int(11) NOT NULL AUTO_INCREMENT,
  `FEED_ID` int(11) NOT NULL,
  `ANIMAL_ID` int(11) NOT NULL,
  `TRANSACTION_DATE` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `REMARKS` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `QUANTITY_KG` decimal(10, 3) NULL DEFAULT NULL,
  `TRANSACTION_COST` decimal(12, 2) NULL DEFAULT NULL,
  `BATCH_ID` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `ACCT_TXN_ID` int(11) NULL DEFAULT NULL COMMENT 'the inventory adjustment in the books (transactions.id)',
  `LEGACY_FEED_ID` int(11) NULL DEFAULT NULL COMMENT 'feed stock row before the books (legacy_feeds)',
  `LOCATION_ID` int(11) NULL DEFAULT NULL COMMENT 'farm location the feed was taken from',
  PRIMARY KEY (`FT_ID`) USING BTREE,
  INDEX `idx_feed_id`(`FEED_ID`) USING BTREE,
  INDEX `idx_animal_id`(`ANIMAL_ID`) USING BTREE,
  INDEX `BATCH_ID`(`BATCH_ID`) USING BTREE,
  INDEX `ix_ft_txn`(`ACCT_TXN_ID`) USING BTREE,
  CONSTRAINT `feed_transactions_ibfk_2` FOREIGN KEY (`ANIMAL_ID`) REFERENCES `animal_records` (`ANIMAL_ID`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for livestock_book_entries
-- What the books carry for each animal under Livestock: the feed, medicine, vaccine and
-- vitamin costs taken from stock, the purchase cost, cost transfers between animals, and
-- the value relieved when the animal is sold or dies (sum of AMOUNT = book value).
-- ----------------------------
DROP TABLE IF EXISTS `livestock_book_entries`;
CREATE TABLE `livestock_book_entries`  (
  `ENTRY_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_ID` int(11) NOT NULL,
  `ENTRY_DATE` datetime NOT NULL,
  `ENTRY_TYPE` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'opening, purchase, feed, medication, vaccination, vitamins, transfer_in, transfer_out, sale, mortality, reversal',
  `AMOUNT` decimal(14, 2) NOT NULL COMMENT '+ adds to the book value, - takes from it',
  `ACCT_TXN_ID` int(11) NULL DEFAULT NULL COMMENT 'transaction in the books (transactions.id)',
  `SOURCE_TABLE` varchar(40) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `SOURCE_ID` varchar(60) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'row or batch in the farm table',
  `NOTES` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `CREATED_BY` int(11) NULL DEFAULT NULL,
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`ENTRY_ID`) USING BTREE,
  INDEX `idx_lbe_animal`(`ANIMAL_ID`) USING BTREE,
  INDEX `idx_lbe_txn`(`ACCT_TXN_ID`) USING BTREE,
  INDEX `idx_lbe_source`(`SOURCE_TABLE`, `SOURCE_ID`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for locations
-- ----------------------------
DROP TABLE IF EXISTS `locations`;
CREATE TABLE `locations`  (
  `LOCATION_ID` int(11) NOT NULL AUTO_INCREMENT,
  `LOCATION_NAME` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `COMPLETE_ADDRESS` varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `CREATED_AT` datetime NULL DEFAULT NULL,
  `UPDATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `LONGITUDE` decimal(9, 6) NULL DEFAULT NULL,
  `LATITUDE` decimal(9, 6) NULL DEFAULT NULL,
  `WEANING_DAYS` int(11) NULL DEFAULT 30,
  PRIMARY KEY (`LOCATION_ID`) USING BTREE,
  INDEX `idx_location_name`(`LOCATION_NAME`(191)) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for mortality_records
-- ----------------------------
DROP TABLE IF EXISTS `mortality_records`;
CREATE TABLE `mortality_records`  (
  `mortality_id` int(11) NOT NULL AUTO_INCREMENT,
  `animal_id` int(11) NOT NULL,
  `mortality_date` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `recipient_buyer` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `weight_at_death` decimal(10, 2) NULL DEFAULT NULL,
  `recovered_cost` decimal(12, 2) NOT NULL DEFAULT 0.00,
  `cost_acquisition` decimal(12, 2) NULL DEFAULT 0.00,
  `cost_feed_total` decimal(12, 2) NULL DEFAULT 0.00,
  `cost_medication_total` decimal(12, 2) NULL DEFAULT 0.00,
  `cost_vaccination_total` decimal(12, 2) NULL DEFAULT 0.00,
  `cost_checkup_total` decimal(12, 2) NULL DEFAULT 0.00,
  `cost_vitamins_total` decimal(12, 2) NULL DEFAULT 0.00,
  `cost_overhead` decimal(12, 2) NULL DEFAULT 0.00,
  `total_net_worth` decimal(12, 2) NULL DEFAULT 0.00,
  `net_profit_loss` decimal(12, 2) NULL DEFAULT 0.00,
  `loss_reason` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `notes` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL,
  `created_by` int(11) NULL DEFAULT NULL,
  `batch_id` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `customer_id` int(11) NULL DEFAULT NULL COMMENT 'buyer of the carcass in the books (customers.id)',
  `acct_txn_id` int(11) NULL DEFAULT NULL COMMENT 'mortality loss entry in the books (transactions.id)',
  `recovery_txn_id` int(11) NULL DEFAULT NULL COMMENT 'sales receipt for the amount recovered',
  `book_value` decimal(12, 2) NULL DEFAULT NULL COMMENT 'book value relieved from Livestock',
  PRIMARY KEY (`mortality_id`) USING BTREE,
  INDEX `ix_mr_date`(`mortality_date`) USING BTREE,
  INDEX `ix_mr_batch`(`batch_id`) USING BTREE,
  INDEX `idx_mortality_animal`(`animal_id`) USING BTREE,
  CONSTRAINT `mortality_records_ibfk_1` FOREIGN KEY (`animal_id`) REFERENCES `animal_records` (`ANIMAL_ID`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for operational_cost
-- ----------------------------
DROP TABLE IF EXISTS `operational_cost`;
CREATE TABLE `operational_cost`  (
  `op_cost_id` int(11) NOT NULL AUTO_INCREMENT,
  `animal_id` int(11) NOT NULL,
  `operation_cost` decimal(10, 2) NOT NULL DEFAULT 0.00,
  `description` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci NULL DEFAULT 'Operational Cost',
  `datetime_created` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`op_cost_id`) USING BTREE,
  INDEX `idx_anim_date`(`animal_id`, `datetime_created`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8 COLLATE = utf8_general_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for pens
-- ----------------------------
DROP TABLE IF EXISTS `pens`;
CREATE TABLE `pens`  (
  `PEN_ID` int(11) NOT NULL AUTO_INCREMENT,
  `PEN_NAME` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `BUILDING_ID` int(11) NOT NULL,
  `UPDATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`PEN_ID`) USING BTREE,
  INDEX `idx_pen_name`(`PEN_NAME`(191)) USING BTREE,
  INDEX `BUILDING_ID`(`BUILDING_ID`) USING BTREE,
  CONSTRAINT `pens_ibfk_1` FOREIGN KEY (`BUILDING_ID`) REFERENCES `buildings` (`BUILDING_ID`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for service_day_limits
-- ----------------------------
DROP TABLE IF EXISTS `service_day_limits`;
CREATE TABLE `service_day_limits`  (
  `SERVICE_NUMBER` int(11) NOT NULL,
  `MAX_DAYS_ALLOWED` int(11) NOT NULL,
  PRIMARY KEY (`SERVICE_NUMBER`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for sow_birthing_records
-- ----------------------------
DROP TABLE IF EXISTS `sow_birthing_records`;
CREATE TABLE `sow_birthing_records`  (
  `RECORD_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_ID` int(11) NOT NULL,
  `PARITY` int(11) NOT NULL COMMENT 'Birth Instance (1, 2, 3...)',
  `DATE_FARROWED` date NOT NULL,
  `TOTAL_BORN` int(11) NULL DEFAULT 0,
  `ACTIVE_COUNT` int(11) NULL DEFAULT 0 COMMENT 'Survived',
  `DEAD_COUNT` int(11) NULL DEFAULT 0,
  `MUMMIFIED_COUNT` int(11) NULL DEFAULT 0,
  `CREATED_BY` int(11) NULL DEFAULT NULL,
  `REMARKS` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`RECORD_ID`) USING BTREE,
  INDEX `ANIMAL_ID`(`ANIMAL_ID`) USING BTREE,
  CONSTRAINT `sow_birthing_records_ibfk_1` FOREIGN KEY (`ANIMAL_ID`) REFERENCES `animal_records` (`ANIMAL_ID`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for sow_service_history
-- ----------------------------
DROP TABLE IF EXISTS `sow_service_history`;
CREATE TABLE `sow_service_history`  (
  `SERVICE_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_ID` int(11) NOT NULL,
  `SERVICE_NUMBER` int(11) NOT NULL COMMENT '1 to 5',
  `SERVICE_TYPE` enum('Natural','Artificial') CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT 'Natural',
  `BOAR_ID` int(11) NULL DEFAULT NULL,
  `SERVICE_START_DATE` date NOT NULL,
  `SERVICE_END_DATE` date NULL DEFAULT NULL,
  `IS_ACTIVE` tinyint(1) NULL DEFAULT 0,
  `IS_CANCELLED` tinyint(1) NULL DEFAULT 0 COMMENT 'True if Undone',
  `CYCLE_ID` int(11) NULL DEFAULT NULL COMMENT 'Group services into one breeding cycle',
  `REMARKS` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL,
  `CREATED_BY` int(11) NULL DEFAULT NULL,
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`SERVICE_ID`) USING BTREE,
  INDEX `ANIMAL_ID`(`ANIMAL_ID`) USING BTREE,
  INDEX `fk_service_boar`(`BOAR_ID`) USING BTREE,
  CONSTRAINT `fk_service_boar` FOREIGN KEY (`BOAR_ID`) REFERENCES `animal_records` (`ANIMAL_ID`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `sow_service_history_ibfk_1` FOREIGN KEY (`ANIMAL_ID`) REFERENCES `animal_records` (`ANIMAL_ID`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for sow_status_history
-- ----------------------------
DROP TABLE IF EXISTS `sow_status_history`;
CREATE TABLE `sow_status_history`  (
  `STATUS_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_ID` int(11) NOT NULL,
  `STATUS_NAME` enum('DRY','SERVICE 1','SERVICE 2','SERVICE 3','SERVICE 4','SERVICE 5','PREGNANT','BIRTHING','ABORTION') CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `PARITY` int(11) NULL DEFAULT NULL,
  `STATUS_START_DATE` datetime NULL DEFAULT NULL,
  `STATUS_END_DATE` datetime NULL DEFAULT NULL,
  `IS_ACTIVE` tinyint(1) NULL DEFAULT 0,
  `CREATED_BY` int(11) NULL DEFAULT NULL,
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `SOW_CARD_CREATED` tinyint(1) NULL DEFAULT 0 COMMENT '1 if sow card created for this birthing cycle',
  PRIMARY KEY (`STATUS_ID`) USING BTREE,
  INDEX `idx_animal_active`(`ANIMAL_ID`, `IS_ACTIVE`) USING BTREE,
  CONSTRAINT `sow_status_history_ibfk_1` FOREIGN KEY (`ANIMAL_ID`) REFERENCES `animal_records` (`ANIMAL_ID`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for transaction_types
-- ----------------------------
DROP TABLE IF EXISTS `transaction_types`;
CREATE TABLE `transaction_types`  (
  `TRANS_TYPE_ID` int(11) NOT NULL AUTO_INCREMENT,
  `TRANS_TYPE_NAME` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`TRANS_TYPE_ID`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for treatment_transactions
-- ----------------------------
DROP TABLE IF EXISTS `treatment_transactions`;
CREATE TABLE `treatment_transactions`  (
  `TT_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_ID` int(11) NULL DEFAULT NULL,
  `ITEM_ID` int(11) NULL DEFAULT NULL,
  `DOSAGE` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `ADMINISTERED_BY` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `QUANTITY_USED` decimal(10, 2) NULL DEFAULT NULL,
  `TRANSACTION_DATE` datetime NULL DEFAULT NULL,
  `REMARKS` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `DATE_UPDATED` datetime NULL DEFAULT NULL,
  `TOTAL_COST` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT 'Cost of the medicine quantity used in this transaction',
  `BATCH_ID` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `ACCT_TXN_ID` int(11) NULL DEFAULT NULL COMMENT 'the inventory adjustment in the books (transactions.id)',
  `LEGACY_ITEM_ID` int(11) NULL DEFAULT NULL COMMENT 'medicine stock row before the books (legacy_medicines)',
  `LOCATION_ID` int(11) NULL DEFAULT NULL COMMENT 'farm location the medicine was taken from',
  PRIMARY KEY (`TT_ID`) USING BTREE,
  INDEX `ix_tt_date`(`TRANSACTION_DATE`) USING BTREE,
  INDEX `ix_tt_batch`(`BATCH_ID`) USING BTREE,
  INDEX `ix_tt_item`(`ITEM_ID`) USING BTREE,
  INDEX `ix_tt_txn`(`ACCT_TXN_ID`) USING BTREE,
  INDEX `idx_treatment_animal`(`ANIMAL_ID`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for user_types
-- ----------------------------
DROP TABLE IF EXISTS `user_types`;
CREATE TABLE `user_types`  (
  `USER_TYPE_ID` int(11) NOT NULL,
  `USER_TYPE_NAME` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`USER_TYPE_ID`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci ROW_FORMAT = Compact;

-- ----------------------------
-- Table structure for users
-- ----------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `USER_ID`      int(11) NOT NULL AUTO_INCREMENT,
  `FULL_NAME`    varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `EMAIL`        varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `PASSWORD`     varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `CREATED_AT`   datetime NULL DEFAULT NULL,
  `USER_TYPE`    int(11) NULL DEFAULT 1,
  `CONTACT_INFO` bigint(20) NULL DEFAULT NULL,
  `GOOGLE_ID`    varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `IS_ACTIVE`    tinyint(1) NOT NULL DEFAULT 1,
  `DATE_UPDATED` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `LOCATION_ID`  int(11) NULL DEFAULT NULL,
  PRIMARY KEY (`USER_ID`) USING BTREE,
  UNIQUE INDEX `EMAIL`(`EMAIL`) USING BTREE,
  INDEX `idx_email`(`EMAIL`) USING BTREE,
  INDEX `idx_user_type`(`USER_TYPE`) USING BTREE,
  CONSTRAINT `users_ibfk_1` FOREIGN KEY (`USER_TYPE`) REFERENCES `user_types` (`USER_TYPE_ID`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB CHARACTER SET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=Compact;

-- ----------------------------
-- Table structure for vaccination_records
-- ----------------------------
DROP TABLE IF EXISTS `vaccination_records`;
CREATE TABLE `vaccination_records` (
  `VACCINATION_ID`  int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_ID`       int(11) NOT NULL,
  `ITEM_ID`         int(11) NOT NULL,
  `VET_NAME`        varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `QUANTITY`        decimal(10,3) NULL DEFAULT NULL,
  `UNIT_ID`         int(11) NULL DEFAULT NULL,
  `VACCINATION_COST` decimal(12,2) NULL DEFAULT 0.00,
  `ADMINISTERED_BY` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `VACCINE_COST`    decimal(12,2) NULL DEFAULT 0.00,
  `REMARKS`         varchar(1000) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `VACCINATION_DATE` datetime NULL DEFAULT NULL,
  `DATE_UPDATED`    timestamp NULL DEFAULT NULL,
  `BATCH_ID` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `ACCT_TXN_ID` int(11) NULL DEFAULT NULL COMMENT 'the inventory adjustment in the books (transactions.id)',
  `LEGACY_ITEM_ID` int(11) NULL DEFAULT NULL COMMENT 'vaccine stock row before the books (legacy_vaccines)',
  `LOCATION_ID` int(11) NULL DEFAULT NULL COMMENT 'farm location the vaccine was taken from',
  PRIMARY KEY (`VACCINATION_ID`) USING BTREE,
  INDEX `ix_vr_date`(`VACCINATION_DATE`) USING BTREE,
  INDEX `ix_vr_batch`(`BATCH_ID`) USING BTREE,
  INDEX `ix_vr_item`(`ITEM_ID`) USING BTREE,
  INDEX `ix_vr_txn`(`ACCT_TXN_ID`) USING BTREE,
  INDEX `idx_vr_animal`(`ANIMAL_ID`) USING BTREE,
  CONSTRAINT `vaccination_records_ibfk_1` FOREIGN KEY (`ANIMAL_ID`) REFERENCES `animal_records` (`ANIMAL_ID`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB CHARACTER SET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=Compact;

-- ----------------------------
-- Table structure for veterinarians
-- ----------------------------
DROP TABLE IF EXISTS `veterinarians`;
CREATE TABLE `veterinarians` (
  `VET_ID`      int(11) NOT NULL AUTO_INCREMENT,
  `FULL_NAME`   varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `CONTACT_INFO` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `IS_ACTIVE`   tinyint(1) NOT NULL DEFAULT 1,
  `CREATED_AT`  datetime NULL DEFAULT NULL,
  `UPDATED_AT`  timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`VET_ID`) USING BTREE,
  INDEX `idx_vet_name`(`FULL_NAME`) USING BTREE
) ENGINE=InnoDB CHARACTER SET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=Compact;

-- ----------------------------
-- Table structure for vitamins_supplements_transactions
-- ----------------------------
DROP TABLE IF EXISTS `vitamins_supplements_transactions`;
CREATE TABLE `vitamins_supplements_transactions` (
  `VST_ID`           int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_ID`        int(11) NULL DEFAULT NULL,
  `ITEM_ID`          int(11) NULL DEFAULT NULL,
  `DOSAGE`           varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `QUANTITY_USED`    decimal(10,2) NULL DEFAULT NULL,
  `TRANSACTION_DATE` datetime NULL DEFAULT NULL,
  `REMARKS`          varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `CREATED_AT`       timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `DATE_UPDATED`     datetime NULL DEFAULT NULL,
  `TOTAL_COST`       decimal(10,2) NOT NULL DEFAULT 0.00,
  `ADMINISTERED_BY`  varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `BATCH_ID` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL,
  `ACCT_TXN_ID` int(11) NULL DEFAULT NULL COMMENT 'the inventory adjustment in the books (transactions.id)',
  `LEGACY_ITEM_ID` int(11) NULL DEFAULT NULL COMMENT 'vitamin stock row before the books (legacy_vitamins_supplements)',
  `LOCATION_ID` int(11) NULL DEFAULT NULL COMMENT 'farm location the vitamin was taken from',
  PRIMARY KEY (`VST_ID`) USING BTREE,
  INDEX `ix_vst_date`(`TRANSACTION_DATE`) USING BTREE,
  INDEX `ix_vst_batch`(`BATCH_ID`) USING BTREE,
  INDEX `ix_vst_item`(`ITEM_ID`) USING BTREE,
  INDEX `ix_vst_txn`(`ACCT_TXN_ID`) USING BTREE,
  INDEX `idx_vst_animal`(`ANIMAL_ID`) USING BTREE
) ENGINE=InnoDB CHARACTER SET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=Compact;

-- ----------------------------
-- Default reference data
-- ----------------------------
INSERT INTO `user_types` VALUES (1,'New User'),(2,'Farm Employee'),(3,'Admin'),(4,'Super Admin');
INSERT INTO `animal_classifications` VALUES
(1,'Piglet',0,30,NULL,1.10,'2026-02-01 12:17:11'),
(2,'Starter Hog',31,60,NULL,1.50,'2026-01-11 21:54:39'),
(3,'Grower Hog',61,100,NULL,2.30,'2026-01-05 11:45:32'),
(4,'Finisher Hog',101,150,NULL,2.80,'2026-01-05 11:45:32'),
(5,'Jr. Boar',151,240,'M',3.00,'2026-01-05 11:45:32'),
(6,'Gilt',151,240,'F',3.00,'2026-01-05 11:45:32'),
(7,'Boar',241,5000,'M',3.20,'2026-01-05 11:45:32'),
(8,'Sow',241,5000,'F',0.35,'2026-01-08 21:40:36');
INSERT INTO `farm_roles` VALUES
(1,'Farm Manager','Oversees overall farm operations.'),
(2,'Farm Employee','Assists with daily manual labor and feeding.'),
(3,'Farm Quality Assurance Checker','Checks the quality of all transactions.'),
(5,'Farm Breeding Personnel','Manages breeding and reproduction records.');
INSERT INTO `service_day_limits` VALUES (1,21),(2,21),(3,21),(4,21),(5,21);

-- ----------------------------
-- Automatic animal classification by age
-- ----------------------------
DROP TRIGGER IF EXISTS `trg_classify_animal_insert`;
DELIMITER $$
CREATE TRIGGER `trg_classify_animal_insert` BEFORE INSERT ON `animal_records` FOR EACH ROW
BEGIN
    DECLARE found_class_id INT DEFAULT NULL;
    IF NEW.BIRTH_DATE IS NOT NULL THEN
        SELECT CLASS_ID INTO found_class_id
        FROM animal_classifications
        WHERE DATEDIFF(CURDATE(), NEW.BIRTH_DATE) BETWEEN MIN_DAYS AND MAX_DAYS
          AND (REQUIRED_SEX IS NULL OR REQUIRED_SEX = NEW.SEX)
        LIMIT 1;
    END IF;
    IF found_class_id IS NULL THEN
        SELECT CLASS_ID INTO found_class_id FROM animal_classifications WHERE STAGE_NAME = 'Unknown Stage' LIMIT 1;
    END IF;
    IF found_class_id IS NOT NULL THEN
        SET NEW.CLASS_ID = found_class_id;
    END IF;
END$$
DELIMITER ;

-- ----------------------------
-- Daily re-classification (runs only when the MySQL event scheduler is ON)
-- ----------------------------
DROP EVENT IF EXISTS `daily_animal_classification_update`;
CREATE EVENT `daily_animal_classification_update`
ON SCHEDULE EVERY 1 DAY STARTS CURRENT_TIMESTAMP
DO UPDATE animal_records ar
    JOIN animal_classifications ac
        ON DATEDIFF(NOW(), ar.BIRTH_DATE) BETWEEN ac.MIN_DAYS AND ac.MAX_DAYS
    SET ar.CLASS_ID = ac.CLASS_ID
    WHERE ar.IS_ACTIVE = 1
      AND ar.BIRTH_DATE IS NOT NULL
      AND (ac.REQUIRED_SEX IS NULL OR ac.REQUIRED_SEX = ar.SEX);

SET FOREIGN_KEY_CHECKS = 1;
