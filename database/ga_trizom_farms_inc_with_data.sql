-- ============================================================================
-- GATZ SmartFarm — FARM database ga_trizom_farms_inc (GA Trizom Farms Inc.), WITH YOUR DATA,
-- after the update that adds the accounting books.
-- Built from the GA Trizom database delivered earlier (your export of 2026-10-26; see database/README.md
-- for the six tables that export was missing) after running the database update on it:
-- * the farm's records, unchanged, plus the columns that link them to the books;
-- * the books: chart of accounts, lists and roles, the opening stock of every feed, medicine, vaccine and
--   vitamin per farm location, the suppliers and buyers as vendors and customers, and the opening book
--   value of every animal;
-- * the farm's old stock and purchase tables kept as archives (legacy_*).
-- Import it into an EMPTY database (restoring or moving the farm). Importing it over an existing database
-- REPLACES every table in it. To update a live farm database and keep what is in it, do not import this
-- file: run the update instead (Admin Portal > Farm Dashboard > Update Databases, or php tools/migrate.php).
-- Generated 2026-10-27. MySQL 5.5+ compatible (also MariaDB / MySQL 8).
-- ============================================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for access_control
-- ----------------------------
DROP TABLE IF EXISTS `access_control`;
CREATE TABLE `access_control` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `dashboard` tinyint(1) DEFAULT 0,
  `animal_record` tinyint(1) DEFAULT 0,
  `farm_roles` tinyint(4) DEFAULT 0,
  `employee_list` tinyint(4) DEFAULT 0,
  `animal_type` tinyint(1) DEFAULT 0,
  `location` tinyint(1) DEFAULT 0,
  `building` tinyint(1) DEFAULT 0,
  `pen` tinyint(1) DEFAULT 0,
  `breed` tinyint(1) DEFAULT 0,
  `veterinary` tinyint(1) DEFAULT 0,
  `diseases` tinyint(1) DEFAULT 0,
  `buyer` tinyint(1) DEFAULT 0,
  `costing` tinyint(1) DEFAULT 0,
  `animal_cost` tinyint(1) DEFAULT 0,
  `feed_consumption` tinyint(1) DEFAULT 0,
  `medication_treatment` tinyint(1) DEFAULT 0,
  `vaccinations` tinyint(1) DEFAULT 0,
  `vitamins_supplements` tinyint(1) DEFAULT 0,
  `veterinary_checkups` tinyint(1) DEFAULT 0,
  `farm` tinyint(1) DEFAULT 0,
  `animal_class` tinyint(1) DEFAULT 0,
  `edit_bio_info` tinyint(1) DEFAULT 0,
  `event_scheduler` tinyint(1) DEFAULT 0,
  `animal_transfer` tinyint(1) DEFAULT 0,
  `sow_status` tinyint(1) DEFAULT 0,
  `fcr_management` tinyint(1) DEFAULT 0,
  `animal_weights` tinyint(1) DEFAULT 0,
  `animal_operations` tinyint(1) DEFAULT 0,
  `sow_cards` tinyint(1) DEFAULT 0,
  `birth_certificate` tinyint(1) DEFAULT 0,
  `cost_transfer` tinyint(1) DEFAULT 0,
  `analytics_dashboard` tinyint(1) DEFAULT 0,
  `animals_livestock_analytics` tinyint(1) DEFAULT 0,
  `medicine_analytics` tinyint(1) DEFAULT 0,
  `vitamins_supplements_analytics` tinyint(1) DEFAULT 0,
  `vaccines_analytics` tinyint(1) DEFAULT 0,
  `feeds_feeding_analytics` tinyint(1) DEFAULT 0,
  `housing_facilities_analytics` tinyint(1) DEFAULT 0,
  `farm_equipment_tools_analytics` tinyint(1) DEFAULT 0,
  `sanitation_waste_analytics` tinyint(1) DEFAULT 0,
  `breeding_reproduction_analytics` tinyint(1) DEFAULT 0,
  `administration_records_analytics` tinyint(1) DEFAULT 0,
  `maintenance_parts_analytics` tinyint(1) DEFAULT 0,
  `utilities_consumables_analytics` tinyint(1) DEFAULT 0,
  `others_analytics` tinyint(1) DEFAULT 0,
  `reports` tinyint(1) DEFAULT 0,
  `animal_report` tinyint(1) DEFAULT 0,
  `active_users_report` tinyint(1) DEFAULT 0,
  `medicine_report` tinyint(1) DEFAULT 0,
  `feeds_feeding_supplies_report` tinyint(1) DEFAULT 0,
  `housing_facilities_report` tinyint(1) DEFAULT 0,
  `farm_equipment_tools_report` tinyint(1) DEFAULT 0,
  `sanitation_waste_management_report` tinyint(1) DEFAULT 0,
  `breeding_reproduction_report` tinyint(1) DEFAULT 0,
  `administration_records_report` tinyint(1) DEFAULT 0,
  `maintenance_parts_report` tinyint(1) DEFAULT 0,
  `utilities_consumables_report` tinyint(1) DEFAULT 0,
  `vitamins_supplements_report` tinyint(1) DEFAULT 0,
  `vaccine_report` tinyint(1) DEFAULT 0,
  `others_report` tinyint(1) DEFAULT 0,
  `audit_log_report` tinyint(1) DEFAULT 0,
  `medication_report` tinyint(1) DEFAULT 0,
  `vaccination_report` tinyint(1) DEFAULT 0,
  `vitamins_supplements_transaction_report` tinyint(1) DEFAULT 0,
  `feeding_transaction_report` tinyint(1) DEFAULT 0,
  `animal_sales_report` tinyint(1) DEFAULT 0,
  `transactions` tinyint(1) DEFAULT 0,
  `individual_operations` tinyint(1) DEFAULT 0,
  `feeding` tinyint(1) DEFAULT 0,
  `medication` tinyint(1) DEFAULT 0,
  `vitamins_supplements_trans` tinyint(1) DEFAULT 0,
  `check_ups` tinyint(1) DEFAULT 0,
  `vaccination` tinyint(1) DEFAULT 0,
  `purchases` tinyint(1) DEFAULT 0,
  `sell_animals` tinyint(1) DEFAULT 0,
  `batch_group_operations` tinyint(1) DEFAULT 0,
  `group_medication` tinyint(1) DEFAULT 0,
  `group_vitamins` tinyint(1) DEFAULT 0,
  `group_checkup` tinyint(1) DEFAULT 0,
  `group_vaccination` tinyint(1) DEFAULT 0,
  `group_sell_animals` tinyint(1) DEFAULT 0,
  `group_mortality` tinyint(1) DEFAULT 0,
  `settings` tinyint(1) DEFAULT 0,
  `manage_accounts` tinyint(1) DEFAULT 0,
  `audit_logs` tinyint(1) DEFAULT 0,
  `created_at` datetime NOT NULL,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `suppliers` tinyint(1) DEFAULT 0,
  `concerns` tinyint(4) DEFAULT 0,
  `file_concerns` tinyint(4) DEFAULT 0,
  `animal_misc_fees` tinyint(4) DEFAULT 0,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `unique_user_access` (`user_id`) USING BTREE,
  CONSTRAINT `access_control_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`USER_ID`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Records of access_control
-- ----------------------------
INSERT INTO `access_control` (`id`, `user_id`, `dashboard`, `animal_record`, `farm_roles`, `employee_list`, `animal_type`, `location`, `building`, `pen`, `breed`, `veterinary`, `diseases`, `buyer`, `costing`, `animal_cost`, `feed_consumption`, `medication_treatment`, `vaccinations`, `vitamins_supplements`, `veterinary_checkups`, `farm`, `animal_class`, `edit_bio_info`, `event_scheduler`, `animal_transfer`, `sow_status`, `fcr_management`, `animal_weights`, `animal_operations`, `sow_cards`, `birth_certificate`, `cost_transfer`, `analytics_dashboard`, `animals_livestock_analytics`, `medicine_analytics`, `vitamins_supplements_analytics`, `vaccines_analytics`, `feeds_feeding_analytics`, `housing_facilities_analytics`, `farm_equipment_tools_analytics`, `sanitation_waste_analytics`, `breeding_reproduction_analytics`, `administration_records_analytics`, `maintenance_parts_analytics`, `utilities_consumables_analytics`, `others_analytics`, `reports`, `animal_report`, `active_users_report`, `medicine_report`, `feeds_feeding_supplies_report`, `housing_facilities_report`, `farm_equipment_tools_report`, `sanitation_waste_management_report`, `breeding_reproduction_report`, `administration_records_report`, `maintenance_parts_report`, `utilities_consumables_report`, `vitamins_supplements_report`, `vaccine_report`, `others_report`, `audit_log_report`, `medication_report`, `vaccination_report`, `vitamins_supplements_transaction_report`, `feeding_transaction_report`, `animal_sales_report`, `transactions`, `individual_operations`, `feeding`, `medication`, `vitamins_supplements_trans`, `check_ups`, `vaccination`, `purchases`, `sell_animals`, `batch_group_operations`, `group_medication`, `group_vitamins`, `group_checkup`, `group_vaccination`, `group_sell_animals`, `group_mortality`, `settings`, `manage_accounts`, `audit_logs`, `created_at`, `updated_at`, `suppliers`, `concerns`, `file_concerns`, `animal_misc_fees`) VALUES
('1', '2', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '0', '1', '1', '1', '2026-03-23 18:14:57', '2026-03-29 02:20:17', '1', '1', '1', '0'),
('2', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '0', '1', '1', '1', '2026-03-23 18:15:54', '2026-03-29 02:20:25', '1', '1', '1', '0'),
('3', '3', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '1', '0', '1', '1', '1', '2026-03-23 18:16:04', '2026-03-29 02:20:04', '1', '1', '1', '0');

-- ----------------------------
-- Table structure for accounts
-- ----------------------------
DROP TABLE IF EXISTS `accounts`;
CREATE TABLE `accounts` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(20) NOT NULL,
  `name` varchar(120) NOT NULL,
  `account_type` enum('Bank','Accounts Receivable','Other Current Asset','Fixed Asset','Other Asset','Accounts Payable','Credit Card','Other Current Liability','Long Term Liability','Equity','Income','Other Income','Cost of Goods Sold','Expense','Other Expense') NOT NULL,
  `category` enum('Asset','Liability','Equity','Income','Expense') NOT NULL,
  `normal_balance` enum('Debit','Credit') NOT NULL,
  `parent_id` int(10) unsigned DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `bank_account_no` varchar(40) DEFAULT NULL,
  `with_sl` tinyint(1) NOT NULL DEFAULT 0,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `is_system` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_accounts_code` (`code`),
  KEY `ix_acc_with_sl` (`with_sl`),
  KEY `fk_accounts_parent` (`parent_id`),
  CONSTRAINT `fk_accounts_parent` FOREIGN KEY (`parent_id`) REFERENCES `accounts` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of accounts
-- ----------------------------
INSERT INTO `accounts` (`id`, `code`, `name`, `account_type`, `category`, `normal_balance`, `parent_id`, `description`, `bank_account_no`, `with_sl`, `is_active`, `is_system`, `created_at`, `updated_at`) VALUES
('1', '1000', 'Cash', 'Bank', 'Asset', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('2', '1001', 'Cash on Hand', 'Bank', 'Asset', 'Debit', '1', NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('3', '1005', 'Petty Cash Fund', 'Bank', 'Asset', 'Debit', '1', NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('4', '1010', 'Cash in Bank', 'Bank', 'Asset', 'Debit', '1', NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('5', '1050', 'Undeposited Funds', 'Other Current Asset', 'Asset', 'Debit', NULL, NULL, NULL, '0', '1', '1', '2026-10-26 17:24:44', NULL),
('6', '1060', 'Card Clearing', 'Other Current Asset', 'Asset', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('7', '1065', 'E-wallet Clearing', 'Other Current Asset', 'Asset', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('8', '1100', 'Accounts Receivable', 'Accounts Receivable', 'Asset', 'Debit', NULL, NULL, NULL, '0', '1', '1', '2026-10-26 17:24:44', NULL),
('9', '1150', 'Allowance for Doubtful Accounts', 'Other Current Asset', 'Asset', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('10', '1200', 'Inventory - Farm Supplies', 'Other Current Asset', 'Asset', 'Debit', NULL, NULL, NULL, '0', '1', '1', '2026-10-26 17:24:44', NULL),
('11', '1201', 'Inventory - Feeds', 'Other Current Asset', 'Asset', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('12', '1202', 'Inventory - Medicines', 'Other Current Asset', 'Asset', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('13', '1203', 'Inventory - Vaccines', 'Other Current Asset', 'Asset', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('14', '1204', 'Inventory - Vitamins and Supplements', 'Other Current Asset', 'Asset', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('15', '1250', 'Livestock', 'Other Current Asset', 'Asset', 'Debit', NULL, NULL, NULL, '0', '1', '1', '2026-10-26 17:24:44', NULL),
('16', '1300', 'Input Tax', 'Other Current Asset', 'Asset', 'Debit', NULL, NULL, NULL, '0', '1', '1', '2026-10-26 17:24:44', NULL),
('17', '1310', 'Creditable Withholding Tax', 'Other Current Asset', 'Asset', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('18', '1315', 'Creditable VAT Withheld', 'Other Current Asset', 'Asset', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('19', '1400', 'Prepaid Expenses', 'Other Current Asset', 'Asset', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('20', '1410', 'Advances to Suppliers', 'Other Current Asset', 'Asset', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('21', '1500', 'Land', 'Fixed Asset', 'Asset', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('22', '1510', 'Farm Buildings and Housing', 'Fixed Asset', 'Asset', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('23', '1515', 'Accumulated Depreciation - Farm Buildings', 'Fixed Asset', 'Asset', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('24', '1520', 'Farm Machinery and Equipment', 'Fixed Asset', 'Asset', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('25', '1525', 'Accumulated Depreciation - Machinery', 'Fixed Asset', 'Asset', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('26', '1530', 'Transportation Equipment', 'Fixed Asset', 'Asset', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('27', '1535', 'Accumulated Depreciation - Transportation', 'Fixed Asset', 'Asset', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('28', '1540', 'Furniture and Fixtures', 'Fixed Asset', 'Asset', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('29', '1545', 'Accumulated Depreciation - Furniture', 'Fixed Asset', 'Asset', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('30', '1550', 'Computer Equipment', 'Fixed Asset', 'Asset', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('31', '1555', 'Accumulated Depreciation - Computer Equipment', 'Fixed Asset', 'Asset', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('32', '1600', 'Security Deposits', 'Other Asset', 'Asset', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('33', '2000', 'Accounts Payable', 'Accounts Payable', 'Liability', 'Credit', NULL, NULL, NULL, '0', '1', '1', '2026-10-26 17:24:44', NULL),
('34', '2050', 'Company Credit Card', 'Credit Card', 'Liability', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('35', '2100', 'Output Tax', 'Other Current Liability', 'Liability', 'Credit', NULL, NULL, NULL, '0', '1', '1', '2026-10-26 17:24:44', NULL),
('36', '2110', 'Withholding Tax Payable', 'Other Current Liability', 'Liability', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('37', '2115', 'VAT Withheld Payable', 'Other Current Liability', 'Liability', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('38', '2120', 'Gift Vouchers Outstanding', 'Other Current Liability', 'Liability', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('39', '2130', 'Customer Deposits', 'Other Current Liability', 'Liability', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('40', '2200', 'Accrued Expenses', 'Other Current Liability', 'Liability', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('41', '2500', 'Loans Payable', 'Long Term Liability', 'Liability', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('42', '3000', 'Owner\'s Capital', 'Equity', 'Equity', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('43', '3100', 'Owner\'s Drawings', 'Equity', 'Equity', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('44', '3200', 'Retained Earnings', 'Equity', 'Equity', 'Credit', NULL, NULL, NULL, '0', '1', '1', '2026-10-26 17:24:44', NULL),
('45', '3900', 'Opening Balance Equity', 'Equity', 'Equity', 'Credit', NULL, NULL, NULL, '0', '1', '1', '2026-10-26 17:24:44', NULL),
('46', '4000', 'Sales of Livestock', 'Income', 'Income', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('47', '4005', 'Sales - Other Farm Products', 'Income', 'Income', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('48', '4010', 'Service Income', 'Income', 'Income', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('49', '4020', 'Delivery Income', 'Income', 'Income', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('50', '4050', 'Sales Returns and Allowances', 'Income', 'Income', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('51', '4060', 'Sales Discounts', 'Income', 'Income', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('52', '4070', 'Item Group Price Variance', 'Income', 'Income', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('53', '4110', 'Reimbursable Expense Income', 'Income', 'Income', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('54', '4100', 'Finance Charge Income', 'Other Income', 'Income', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('55', '4200', 'Interest Income', 'Other Income', 'Income', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('56', '4300', 'Gain (Loss) on Disposal of Assets', 'Other Income', 'Income', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('57', '4400', 'Recovery from Dead Animals', 'Other Income', 'Income', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('58', '5000', 'Cost of Goods Sold', 'Cost of Goods Sold', 'Expense', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('59', '5005', 'Cost of Livestock Sold', 'Cost of Goods Sold', 'Expense', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('60', '5050', 'Purchase Discounts', 'Cost of Goods Sold', 'Expense', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('61', '5100', 'Inventory Adjustments and Shrinkage', 'Cost of Goods Sold', 'Expense', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('62', '5200', 'Direct Labor Absorbed', 'Cost of Goods Sold', 'Expense', 'Credit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('63', '5300', 'Livestock Mortality Loss', 'Cost of Goods Sold', 'Expense', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('64', '6000', 'Salaries and Wages', 'Expense', 'Expense', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('65', '6010', 'Rent Expense', 'Expense', 'Expense', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('66', '6020', 'Utilities Expense', 'Expense', 'Expense', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('67', '6030', 'Repairs and Maintenance', 'Expense', 'Expense', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('68', '6040', 'Office Supplies and Records', 'Expense', 'Expense', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('69', '6050', 'Fuel and Oil', 'Expense', 'Expense', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('70', '6070', 'Professional Fees', 'Expense', 'Expense', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('71', '6075', 'Veterinary Services', 'Expense', 'Expense', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('72', '6080', 'Bank and Merchant Charges', 'Expense', 'Expense', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('73', '6090', 'Depreciation Expense', 'Expense', 'Expense', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('74', '6100', 'Freight and Delivery', 'Expense', 'Expense', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('75', '6110', 'Purchases - Non-inventory', 'Expense', 'Expense', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('76', '6120', 'Sanitation and Waste Management', 'Expense', 'Expense', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('77', '6130', 'Breeding and Reproduction Supplies', 'Expense', 'Expense', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('78', '6140', 'Farm Supplies Used', 'Expense', 'Expense', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('79', '6200', 'Cash Over and Short', 'Expense', 'Expense', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('80', '6900', 'Miscellaneous Expense', 'Expense', 'Expense', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL),
('81', '7000', 'Interest Expense', 'Other Expense', 'Expense', 'Debit', NULL, NULL, NULL, '0', '1', '0', '2026-10-26 17:24:44', NULL);

-- ----------------------------
-- Table structure for acct_users
-- ----------------------------
DROP TABLE IF EXISTS `acct_users`;
CREATE TABLE `acct_users` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `username` varchar(150) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `full_name` varchar(120) NOT NULL,
  `email` varchar(150) DEFAULT NULL,
  `farm_user_id` int(11) DEFAULT NULL,
  `employee_no` varchar(30) DEFAULT NULL,
  `pos_default_site_id` int(10) unsigned DEFAULT NULL,
  `pos_default_class_id` int(10) unsigned DEFAULT NULL,
  `status` enum('active','inactive','locked') NOT NULL DEFAULT 'active',
  `approval_status` varchar(10) NOT NULL DEFAULT 'approved',
  `created_via` varchar(12) NOT NULL DEFAULT 'admin',
  `approved_by` int(10) unsigned DEFAULT NULL,
  `approved_at` datetime DEFAULT NULL,
  `rejected_reason` varchar(255) DEFAULT NULL,
  `is_platform` tinyint(1) NOT NULL DEFAULT 0,
  `must_change_password` tinyint(1) NOT NULL DEFAULT 1,
  `password_changed_at` datetime DEFAULT NULL,
  `failed_attempts` int(11) NOT NULL DEFAULT 0,
  `last_login_at` datetime DEFAULT NULL,
  `last_login_ip` varchar(45) DEFAULT NULL,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_users_username` (`username`),
  UNIQUE KEY `uq_acct_users_farm_user` (`farm_user_id`),
  KEY `ix_users_approval` (`approval_status`),
  KEY `ix_users_pos_site` (`pos_default_site_id`),
  KEY `ix_users_pos_class` (`pos_default_class_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for animal_classifications
-- ----------------------------
DROP TABLE IF EXISTS `animal_classifications`;
CREATE TABLE `animal_classifications` (
  `CLASS_ID` int(11) NOT NULL AUTO_INCREMENT,
  `STAGE_NAME` varchar(100) NOT NULL,
  `MIN_DAYS` int(11) NOT NULL,
  `MAX_DAYS` int(11) NOT NULL,
  `REQUIRED_SEX` char(1) DEFAULT NULL,
  `FCR` decimal(10,2) DEFAULT NULL,
  `UPDATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`CLASS_ID`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Records of animal_classifications
-- ----------------------------
INSERT INTO `animal_classifications` (`CLASS_ID`, `STAGE_NAME`, `MIN_DAYS`, `MAX_DAYS`, `REQUIRED_SEX`, `FCR`, `UPDATED_AT`) VALUES
('1', 'Piglet', '0', '35', NULL, '1.10', '2026-04-10 17:12:45'),
('2', 'Starter Hog', '36', '80', NULL, '1.50', '2026-04-10 17:59:05'),
('3', 'Grower Hog', '81', '150', NULL, '2.30', '2026-04-10 17:59:11'),
('4', 'Finisher Hog', '151', '210', NULL, '2.80', '2026-04-11 16:32:53'),
('5', 'Jr. Boar', '211', '240', 'M', '3.00', '2026-04-11 16:32:56'),
('6', 'Gilt', '211', '240', 'F', '3.00', '2026-04-11 16:32:58'),
('7', 'Boar', '241', '5000', 'M', '3.20', '2026-01-05 11:45:32'),
('8', 'Sow', '241', '5000', 'F', '0.35', '2026-01-08 21:40:36');

-- ----------------------------
-- Table structure for animal_fcr_logs
-- ----------------------------
DROP TABLE IF EXISTS `animal_fcr_logs`;
CREATE TABLE `animal_fcr_logs` (
  `LOG_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_ID` int(11) NOT NULL,
  `PEN_ID` int(11) NOT NULL,
  `LOG_DATE` date NOT NULL,
  `BIRTH_WEIGHT` decimal(10,2) DEFAULT 0.00,
  `FEED_SHARE_KG` decimal(10,2) NOT NULL COMMENT 'Total Pen Feed / Animal Count',
  `FCR_USED` decimal(10,4) NOT NULL,
  `TOTAL_GAIN_EST` decimal(10,2) NOT NULL,
  `ESTIMATED_WEIGHT` decimal(10,2) NOT NULL,
  `ACTUAL_WEIGHT` decimal(10,2) NOT NULL,
  `VARIANCE` decimal(10,2) NOT NULL,
  `CREATED_BY` int(11) DEFAULT NULL,
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`LOG_ID`) USING BTREE,
  KEY `idx_animal_fcr` (`ANIMAL_ID`) USING BTREE,
  CONSTRAINT `animal_fcr_logs_ibfk_1` FOREIGN KEY (`ANIMAL_ID`) REFERENCES `animal_records` (`ANIMAL_ID`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Table structure for animal_misc_fees
-- ----------------------------
DROP TABLE IF EXISTS `animal_misc_fees`;
CREATE TABLE `animal_misc_fees` (
  `FEE_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_ID` int(11) NOT NULL,
  `AMOUNT` decimal(10,2) NOT NULL DEFAULT 0.00,
  `FEE_DESCRIPTION` varchar(500) NOT NULL,
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`FEE_ID`) USING BTREE,
  KEY `ANIMAL_ID` (`ANIMAL_ID`) USING BTREE,
  CONSTRAINT `animal_misc_fees_ibfk_1` FOREIGN KEY (`ANIMAL_ID`) REFERENCES `animal_records` (`ANIMAL_ID`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Table structure for animal_records
-- ----------------------------
DROP TABLE IF EXISTS `animal_records`;
CREATE TABLE `animal_records` (
  `ANIMAL_ID` int(11) NOT NULL AUTO_INCREMENT,
  `TAG_NO` varchar(100) NOT NULL,
  `ANIMAL_TYPE_ID` int(11) DEFAULT NULL,
  `BREED_ID` int(11) DEFAULT NULL,
  `BIRTH_DATE` date DEFAULT NULL,
  `SEX` char(1) DEFAULT NULL,
  `WEIGHT_AT_BIRTH` decimal(10,2) DEFAULT 0.00,
  `WEANING_WEIGHT` decimal(10,2) DEFAULT NULL,
  `CURRENT_ESTIMATED_WEIGHT` decimal(10,2) DEFAULT 0.00,
  `CURRENT_ACTUAL_WEIGHT` decimal(10,2) DEFAULT 0.00,
  `ACQUISITION_COST` decimal(10,2) DEFAULT 0.00,
  `CURRENT_STATUS` varchar(50) DEFAULT NULL,
  `LOCATION_ID` int(11) DEFAULT NULL,
  `BUILDING_ID` int(11) DEFAULT NULL,
  `PEN_ID` int(11) DEFAULT NULL,
  `IS_ACTIVE` tinyint(1) DEFAULT NULL,
  `CREATED_AT` datetime DEFAULT NULL,
  `UPDATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `LAST_COST_RESET_DATE` datetime DEFAULT NULL,
  `ANIMAL_ITEM_ID` int(11) DEFAULT NULL,
  `MOTHER_ID` int(11) DEFAULT NULL,
  `FATHER_ID` int(11) DEFAULT NULL,
  `CLASS_ID` int(11) DEFAULT NULL,
  `IS_PURCHASED` tinyint(1) NOT NULL DEFAULT 0 COMMENT '1 = Purchased, 0 = Farm Born',
  `TOTAL_MISC_AMT` decimal(12,2) DEFAULT 0.00,
  `DATE_OF_DEATH` datetime DEFAULT NULL,
  `PURCHASE_TXN_ID` int(11) DEFAULT NULL COMMENT 'bill or cash voucher in the books for a bought animal',
  PRIMARY KEY (`ANIMAL_ID`) USING BTREE,
  KEY `idx_tag_no` (`TAG_NO`) USING BTREE,
  KEY `idx_current_status` (`CURRENT_STATUS`) USING BTREE,
  KEY `ANIMAL_TYPE_ID` (`ANIMAL_TYPE_ID`) USING BTREE,
  KEY `BREED_ID` (`BREED_ID`) USING BTREE,
  KEY `LOCATION_ID` (`LOCATION_ID`) USING BTREE,
  KEY `BUILDING_ID` (`BUILDING_ID`) USING BTREE,
  KEY `PEN_ID` (`PEN_ID`) USING BTREE,
  KEY `fk_animal_class` (`CLASS_ID`) USING BTREE,
  KEY `fk_mother_id` (`MOTHER_ID`) USING BTREE,
  KEY `ix_ar_purchase_txn` (`PURCHASE_TXN_ID`),
  CONSTRAINT `animal_records_ibfk_1` FOREIGN KEY (`ANIMAL_TYPE_ID`) REFERENCES `animal_type` (`ANIMAL_TYPE_ID`),
  CONSTRAINT `animal_records_ibfk_2` FOREIGN KEY (`BREED_ID`) REFERENCES `breeds` (`BREED_ID`),
  CONSTRAINT `animal_records_ibfk_3` FOREIGN KEY (`LOCATION_ID`) REFERENCES `locations` (`LOCATION_ID`),
  CONSTRAINT `animal_records_ibfk_4` FOREIGN KEY (`BUILDING_ID`) REFERENCES `buildings` (`BUILDING_ID`),
  CONSTRAINT `animal_records_ibfk_5` FOREIGN KEY (`PEN_ID`) REFERENCES `pens` (`PEN_ID`),
  CONSTRAINT `fk_animal_class` FOREIGN KEY (`CLASS_ID`) REFERENCES `animal_classifications` (`CLASS_ID`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_mother_id` FOREIGN KEY (`MOTHER_ID`) REFERENCES `animal_records` (`ANIMAL_ID`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Records of animal_records
-- ----------------------------
INSERT INTO `animal_records` (`ANIMAL_ID`, `TAG_NO`, `ANIMAL_TYPE_ID`, `BREED_ID`, `BIRTH_DATE`, `SEX`, `WEIGHT_AT_BIRTH`, `WEANING_WEIGHT`, `CURRENT_ESTIMATED_WEIGHT`, `CURRENT_ACTUAL_WEIGHT`, `ACQUISITION_COST`, `CURRENT_STATUS`, `LOCATION_ID`, `BUILDING_ID`, `PEN_ID`, `IS_ACTIVE`, `CREATED_AT`, `UPDATED_AT`, `LAST_COST_RESET_DATE`, `ANIMAL_ITEM_ID`, `MOTHER_ID`, `FATHER_ID`, `CLASS_ID`, `IS_PURCHASED`, `TOTAL_MISC_AMT`, `DATE_OF_DEATH`, `PURCHASE_TXN_ID`) VALUES
('148', 'CPS0001', '12', '17', '2024-08-01', 'F', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '40', '1', '2026-03-16 15:11:08', '2026-03-17 16:17:40', NULL, NULL, NULL, NULL, '8', '0', '0.00', NULL, NULL),
('149', 'CPB0001', '12', '18', '2024-07-16', 'M', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '48', '1', '2026-03-16 15:13:33', '2026-03-16 16:13:50', NULL, NULL, NULL, NULL, '7', '0', '0.00', NULL, NULL),
('155', 'CPS0002', '12', '17', '2024-07-25', 'F', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '51', '1', '2026-03-16 15:15:34', '2026-03-16 16:13:53', NULL, NULL, NULL, NULL, '8', '0', '0.00', NULL, NULL),
('156', 'CPS0001-P2-01', '12', '17', '2026-01-30', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '30', '1', NULL, '2026-04-21 08:08:48', NULL, NULL, '148', '149', '3', '0', '0.00', NULL, NULL),
('157', 'CPS0001-P2-02', '12', '17', '2026-01-30', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '30', '1', NULL, '2026-04-21 08:08:48', NULL, NULL, '148', '149', '3', '0', '0.00', NULL, NULL),
('158', 'CPS0001-P2-03', '12', '17', '2026-01-30', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '30', '1', NULL, '2026-04-21 08:08:48', NULL, NULL, '148', '149', '3', '0', '0.00', NULL, NULL),
('159', 'CPS0001-P2-04', '12', '17', '2026-01-30', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '30', '1', NULL, '2026-04-21 08:08:48', NULL, NULL, '148', '149', '3', '0', '0.00', NULL, NULL),
('160', 'CPS0001-P2-05', '12', '17', '2026-01-30', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '30', '1', NULL, '2026-04-21 08:08:48', NULL, NULL, '148', '149', '3', '0', '0.00', NULL, NULL),
('161', 'CPS0001-P2-06', '12', '17', '2026-01-30', 'M', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '30', '1', NULL, '2026-04-21 08:08:48', NULL, NULL, '148', '149', '3', '0', '0.00', NULL, NULL),
('162', 'CPS0001-P2-07', '12', '17', '2026-01-30', 'M', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '30', '1', NULL, '2026-04-21 08:08:48', NULL, NULL, '148', '149', '3', '0', '0.00', NULL, NULL),
('163', 'CPS0001-P2-08', '12', '17', '2026-01-30', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '30', '1', NULL, '2026-04-21 08:08:48', NULL, NULL, '148', '149', '3', '0', '0.00', NULL, NULL),
('164', 'CPS0003', '12', '17', '2024-07-12', 'F', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '52', '1', '2026-03-16 15:57:36', '2026-03-16 16:14:23', NULL, NULL, NULL, NULL, '8', '0', '0.00', NULL, NULL),
('165', 'CPS0004', '12', '17', '2024-07-03', 'F', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '43', '1', '2026-03-16 16:12:04', '2026-03-17 16:27:36', NULL, NULL, NULL, NULL, '8', '0', '0.00', NULL, NULL),
('166', 'CPS0005', '12', '17', '2024-07-24', 'F', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '45', '1', '2026-03-16 16:15:54', '2026-03-17 16:26:27', NULL, NULL, NULL, NULL, '8', '0', '0.00', NULL, NULL),
('167', 'CPS0006', '12', '17', '2024-07-22', 'F', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '36', '1', '2026-03-16 16:26:23', '2026-05-02 13:49:23', NULL, NULL, NULL, NULL, '8', '0', '0.00', NULL, NULL),
('168', 'CPS0007', '12', '17', '2024-07-10', 'F', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '44', '1', '2026-03-16 16:32:53', '2026-03-17 16:23:34', NULL, NULL, NULL, NULL, '8', '0', '0.00', NULL, NULL),
('169', 'CPS0008', '12', '17', '2024-07-12', 'F', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '47', '1', '2026-03-16 16:37:30', '2026-03-17 16:29:33', NULL, NULL, NULL, NULL, '8', '0', '0.00', NULL, NULL),
('170', 'CPS0009', '12', '17', '2024-07-11', 'F', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '46', '1', '2026-03-16 16:52:50', '2026-03-17 16:25:05', NULL, NULL, NULL, NULL, '8', '0', '0.00', NULL, NULL),
('171', 'CPS0010', '12', '17', '2024-07-25', 'F', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '56', '1', '2026-03-16 16:54:07', '2026-03-16 16:54:07', NULL, NULL, NULL, NULL, '8', '0', '0.00', NULL, NULL),
('172', 'CPS0585', '12', '17', '2025-01-16', 'F', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '32', '1', '2026-03-16 18:28:13', '2026-04-14 16:58:57', NULL, NULL, NULL, NULL, '8', '0', '0.00', NULL, NULL),
('173', 'CPB1401', '12', '18', '2025-01-16', 'M', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '41', '1', '2026-03-16 18:29:25', '2026-04-14 17:33:33', NULL, NULL, NULL, NULL, '7', '0', '0.00', NULL, NULL),
('174', 'CPB1402', '12', '18', '2025-01-16', 'M', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '42', '1', '2026-03-16 18:30:08', '2026-04-14 17:34:48', NULL, NULL, NULL, NULL, '7', '0', '0.00', NULL, NULL),
('175', 'CPS0585-P1-01', '12', '17', '2026-02-02', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '75', '1', NULL, '2026-04-24 17:32:44', NULL, NULL, '172', '174', '3', '0', '0.00', NULL, NULL),
('176', 'CPS0585-P1-02', '12', '17', '2026-02-02', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '75', '1', NULL, '2026-04-24 17:32:44', NULL, NULL, '172', '174', '3', '0', '0.00', NULL, NULL),
('177', 'CPS0585-P1-03', '12', '17', '2026-02-02', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '75', '1', NULL, '2026-04-24 17:32:44', NULL, NULL, '172', '174', '3', '0', '0.00', NULL, NULL),
('178', 'CPS0585-P1-04', '12', '17', '2026-02-02', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '75', '1', NULL, '2026-04-24 17:32:44', NULL, NULL, '172', '174', '3', '0', '0.00', NULL, NULL),
('179', 'CPS0585-P1-05', '12', '17', '2026-02-02', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '75', '1', NULL, '2026-04-24 17:32:44', NULL, NULL, '172', '174', '3', '0', '0.00', NULL, NULL),
('180', 'CPS0585-P1-06', '12', '17', '2026-02-02', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '75', '1', NULL, '2026-04-24 17:32:44', NULL, NULL, '172', '174', '3', '0', '0.00', NULL, NULL),
('181', 'CPS0585-P1-07', '12', '17', '2026-02-02', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '75', '1', NULL, '2026-04-24 17:32:44', NULL, NULL, '172', '174', '3', '0', '0.00', NULL, NULL),
('182', 'CPS0585-P1-08', '12', '17', '2026-02-02', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '75', '1', NULL, '2026-04-24 17:32:44', NULL, NULL, '172', '174', '3', '0', '0.00', NULL, NULL),
('183', 'CPS0585-P1-09', '12', '17', '2026-02-02', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '75', '1', NULL, '2026-04-24 17:32:44', NULL, NULL, '172', '174', '3', '0', '0.00', NULL, NULL),
('184', 'CPS0585-P1-10', '12', '17', '2026-02-02', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '75', '1', NULL, '2026-04-24 17:32:44', NULL, NULL, '172', '174', '3', '0', '0.00', NULL, NULL),
('185', 'CPS0585-P1-11', '12', '17', '2026-02-02', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '75', '1', NULL, '2026-04-24 17:32:44', NULL, NULL, '172', '174', '3', '0', '0.00', NULL, NULL),
('186', 'CPS0585-P1-12', '12', '17', '2026-02-02', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '75', '1', NULL, '2026-04-24 17:32:44', NULL, NULL, '172', '174', '3', '0', '0.00', NULL, NULL),
('187', 'CPS0585-P1-13', '12', '17', '2026-02-02', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Deceased', '14', '15', '75', '0', NULL, '2026-05-14 13:40:40', NULL, NULL, '172', '174', '3', '0', '0.00', '2026-05-11 05:00:00', NULL),
('188', 'CBP1400', '12', '18', '2025-01-10', 'M', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '62', '1', '2026-03-20 16:19:55', '2026-04-14 17:09:00', NULL, NULL, NULL, NULL, '7', '0', '0.00', NULL, NULL),
('189', 'CPS1458', '12', '17', '2024-08-20', 'F', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '57', '1', '2026-03-20 16:28:27', '2026-03-20 16:28:27', NULL, NULL, NULL, NULL, '8', '0', '0.00', NULL, NULL),
('190', 'CPS6603', '12', '17', '2024-10-12', 'F', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '33', '1', '2026-03-20 16:29:38', '2026-03-20 16:29:38', NULL, NULL, NULL, NULL, '8', '0', '0.00', NULL, NULL),
('191', 'CSP3110', '12', '17', '2024-10-15', 'F', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '14', '23', '1', '2026-03-20 16:31:05', '2026-04-28 14:05:23', NULL, NULL, NULL, NULL, '8', '0', '0.00', NULL, NULL),
('192', 'CPS6688', '12', '17', '2024-10-13', 'F', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '60', '1', '2026-03-20 18:20:19', '2026-03-20 18:20:19', NULL, NULL, NULL, NULL, '8', '0', '0.00', NULL, NULL),
('193', '14A-1', '12', '20', '2025-09-06', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '70', '1', '2026-03-25 15:22:23', '2026-05-05 13:40:56', NULL, '242', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('194', '14A-2', '12', '20', '2025-09-06', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '70', '1', '2026-03-25 15:26:05', '2026-05-05 13:40:56', NULL, '243', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('195', '14A-3', '12', '20', '2025-09-06', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '70', '1', '2026-03-25 15:28:57', '2026-05-05 13:40:56', NULL, '244', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('196', '14A-4', '12', '20', '2025-09-06', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '70', '1', '2026-03-25 15:30:35', '2026-05-05 13:40:56', NULL, '245', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('197', '14A-5', '12', '20', '2025-09-06', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '70', '1', '2026-03-25 15:31:37', '2026-05-05 13:40:56', NULL, '246', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('198', '14A-6', '12', '20', '2025-09-06', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '70', '1', '2026-03-25 15:32:14', '2026-05-05 13:40:56', NULL, '247', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('199', '14A-7', '12', '20', '2025-09-06', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '70', '1', '2026-03-25 15:33:05', '2026-05-05 13:40:56', NULL, '248', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('200', '14A-8', '12', '20', '2025-09-06', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '70', '1', '2026-03-25 15:33:33', '2026-05-05 13:40:56', NULL, '249', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('201', '14A-9', '12', '20', '2025-09-06', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '70', '1', '2026-03-25 15:34:25', '2026-05-05 13:40:56', NULL, '250', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('202', '14A-10', '12', '20', '2025-09-06', 'F', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '70', '1', '2026-03-25 15:35:17', '2026-05-05 13:40:56', NULL, '251', NULL, NULL, '8', '1', '0.00', NULL, NULL),
('203', '14A-11', '12', '20', '2025-09-06', 'F', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '70', '1', '2026-03-25 15:36:47', '2026-05-05 13:40:56', NULL, '252', NULL, NULL, '8', '1', '0.00', NULL, NULL),
('204', '14A-12', '12', '20', '2025-09-06', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '70', '1', '2026-03-25 15:38:13', '2026-05-05 13:40:56', NULL, '253', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('205', '14A-13', '12', '20', '2025-09-06', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '70', '1', '2026-03-25 15:38:37', '2026-05-05 13:40:56', NULL, '254', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('206', 'Batch 17-2', '12', '20', '2025-12-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '68', '1', '2026-03-25 16:00:32', '2026-05-15 17:21:17', NULL, '256', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('207', 'Batch 17-4', '12', '20', '2025-12-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '68', '1', '2026-03-25 16:00:32', '2026-05-15 17:21:17', NULL, '258', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('208', 'Batch 17-3', '12', '20', '2025-12-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '68', '1', '2026-03-25 16:00:32', '2026-05-15 17:21:17', NULL, '257', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('209', 'Batch 17-5', '12', '20', '2025-12-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '68', '1', '2026-03-25 16:00:32', '2026-05-15 17:21:17', NULL, '259', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('210', 'Batch 17-6', '12', '20', '2025-12-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '68', '1', '2026-03-25 16:00:32', '2026-05-15 17:21:17', NULL, '260', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('211', 'Batch 17-7', '12', '20', '2025-12-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '68', '1', '2026-03-25 16:00:32', '2026-05-15 17:21:17', NULL, '261', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('212', 'Batch 17-8', '12', '20', '2025-12-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '68', '1', '2026-03-25 16:00:32', '2026-05-15 17:21:17', NULL, '262', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('213', 'Batch 17-9', '12', '20', '2025-12-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '68', '1', '2026-03-25 16:00:32', '2026-05-15 17:21:17', NULL, '263', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('214', 'Batch 17-10', '12', '20', '2025-12-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '68', '1', '2026-03-25 16:00:33', '2026-05-15 17:21:17', NULL, '264', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('215', 'Batch 17-11', '12', '20', '2025-12-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '68', '1', '2026-03-25 16:00:33', '2026-05-15 17:21:17', NULL, '265', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('216', 'Batch 17-12', '12', '20', '2025-12-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '68', '1', '2026-03-25 16:00:33', '2026-05-15 17:21:17', NULL, '266', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('217', 'Batch 17-1', '12', '20', '2025-12-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '68', '1', '2026-03-25 16:00:33', '2026-05-15 17:21:17', NULL, '255', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('218', 'Batch 14B-1', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:01', '2026-06-08 11:53:22', NULL, '267', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('219', 'Batch 14B-2', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:01', '2026-06-08 11:53:22', NULL, '268', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('220', 'Batch 14B-3', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:01', '2026-06-08 11:53:22', NULL, '269', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('221', 'Batch 14B-5', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:01', '2026-06-08 11:53:22', NULL, '271', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('222', 'Batch 14B-4', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:01', '2026-06-08 11:53:22', NULL, '270', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('223', 'Batch 14B-6', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:01', '2026-06-08 11:53:22', NULL, '272', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('224', 'Batch 14B-7', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:02', '2026-06-08 11:53:22', NULL, '273', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('225', 'Batch 14B-8', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:02', '2026-06-08 11:53:22', NULL, '274', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('226', 'Batch 14B-9', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:02', '2026-06-08 11:53:22', NULL, '275', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('227', 'Batch 14B-10', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:02', '2026-06-08 11:53:22', NULL, '276', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('228', 'Batch 14B-11', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:02', '2026-06-08 11:53:22', NULL, '277', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('229', 'Batch 14B-12', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:02', '2026-06-08 11:53:22', NULL, '278', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('230', 'Batch 14B-13', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:02', '2026-06-08 11:53:22', NULL, '279', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('231', 'Batch 14B-14', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:02', '2026-06-08 11:53:22', NULL, '280', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('232', 'Batch 14B-15', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:02', '2026-06-08 11:53:22', NULL, '281', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('233', 'Batch 14B-16', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:02', '2026-06-08 11:53:22', NULL, '282', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('234', 'Batch 14B-17', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:02', '2026-06-08 11:53:22', NULL, '283', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('235', 'Batch 14B-18', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:02', '2026-06-08 11:53:22', NULL, '284', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('236', 'Batch 14B-19', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:03', '2026-06-08 11:53:22', NULL, '285', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('237', 'Batch 14B-20', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:03', '2026-06-08 11:53:22', NULL, '286', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('238', 'Batch 14B-21', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:03', '2026-06-08 11:53:22', NULL, '287', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('239', 'Batch 14B-22', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:03', '2026-06-08 11:53:22', NULL, '288', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('240', 'Batch 14B-23', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:03', '2026-06-08 11:53:22', NULL, '289', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('241', 'Batch 14B-24', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:03', '2026-06-08 11:53:22', NULL, '290', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('242', 'Batch 14B-25', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:03', '2026-06-08 11:53:22', NULL, '291', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('243', 'Batch 14B-26', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:03', '2026-06-08 11:53:22', NULL, '292', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('244', 'Batch 14B-27', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:03', '2026-06-08 11:53:22', NULL, '293', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('245', 'Batch 14B-28', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:03', '2026-06-08 11:53:22', NULL, '294', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('246', 'Batch 14B-29', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:03', '2026-06-08 11:53:22', NULL, '295', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('247', 'Batch 14B-30', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:04', '2026-06-08 11:53:22', NULL, '296', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('248', 'Batch 14B-31', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:04', '2026-06-08 11:53:22', NULL, '297', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('249', 'Batch 14B-32', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:04', '2026-06-08 11:53:22', NULL, '298', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('250', 'Batch 14B-33', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:04', '2026-06-08 11:53:22', NULL, '299', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('251', 'Batch 14B-34', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:04', '2026-06-08 11:53:22', NULL, '300', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('252', 'Batch 14B-35', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:04', '2026-06-08 11:53:22', NULL, '301', NULL, NULL, '7', '1', '0.00', NULL, NULL);
INSERT INTO `animal_records` (`ANIMAL_ID`, `TAG_NO`, `ANIMAL_TYPE_ID`, `BREED_ID`, `BIRTH_DATE`, `SEX`, `WEIGHT_AT_BIRTH`, `WEANING_WEIGHT`, `CURRENT_ESTIMATED_WEIGHT`, `CURRENT_ACTUAL_WEIGHT`, `ACQUISITION_COST`, `CURRENT_STATUS`, `LOCATION_ID`, `BUILDING_ID`, `PEN_ID`, `IS_ACTIVE`, `CREATED_AT`, `UPDATED_AT`, `LAST_COST_RESET_DATE`, `ANIMAL_ITEM_ID`, `MOTHER_ID`, `FATHER_ID`, `CLASS_ID`, `IS_PURCHASED`, `TOTAL_MISC_AMT`, `DATE_OF_DEATH`, `PURCHASE_TXN_ID`) VALUES
('253', 'Batch 14B-36', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:04', '2026-06-08 11:53:22', NULL, '302', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('254', 'Batch 14B-37', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:04', '2026-06-08 11:53:22', NULL, '303', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('255', 'Batch 14B-38', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:04', '2026-06-08 11:53:22', NULL, '304', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('256', 'Batch 14B-39', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:04', '2026-06-08 11:53:22', NULL, '305', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('257', 'Batch 14B-40', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:04', '2026-06-08 11:53:22', NULL, '306', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('258', 'Batch 14B-41', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:04', '2026-06-08 11:53:22', NULL, '307', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('259', 'Batch 14B-42', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:05', '2026-06-08 11:53:22', NULL, '308', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('260', 'Batch 14B-43', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:05', '2026-06-08 11:53:22', NULL, '309', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('261', 'Batch 14B-44', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:05', '2026-06-08 11:53:22', NULL, '310', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('262', 'Batch 14B-45', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:05', '2026-06-08 11:53:22', NULL, '311', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('263', 'Batch 14B-46', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:05', '2026-06-08 11:53:22', NULL, '312', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('264', 'Batch 14B-47', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:05', '2026-06-08 11:53:22', NULL, '313', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('265', 'Batch 14B-48', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:05', '2026-06-08 11:53:22', NULL, '314', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('266', 'Batch 14B-49', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:05', '2026-06-08 11:53:22', NULL, '315', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('267', 'Batch 14B-50', '12', '20', '2025-10-10', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '65', '1', '2026-03-25 16:12:05', '2026-06-08 11:53:22', NULL, '316', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('268', 'Batch 14C-1', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:29', '2026-06-17 14:49:08', NULL, '317', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('269', 'Batch 14C-2', '12', '20', '2025-10-15', 'F', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:29', '2026-06-17 14:49:08', NULL, '318', NULL, NULL, '8', '1', '0.00', NULL, NULL),
('270', 'Batch 14C-3', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:29', '2026-06-17 14:49:08', NULL, '319', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('271', 'Batch 14C-4', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:29', '2026-06-17 14:49:08', NULL, '320', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('272', 'Batch 14C-5', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:29', '2026-06-17 14:49:08', NULL, '321', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('273', 'Batch 14C-6', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:29', '2026-06-17 14:49:08', NULL, '322', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('274', 'Batch 14C-7', '12', '20', '2025-10-15', 'F', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:29', '2026-06-17 14:49:08', NULL, '323', NULL, NULL, '8', '1', '0.00', NULL, NULL),
('275', 'Batch 14C-8', '12', '20', '2025-10-15', 'F', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:29', '2026-06-17 14:49:08', NULL, '324', NULL, NULL, '8', '1', '0.00', NULL, NULL),
('276', 'Batch 14C-9', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:29', '2026-06-17 14:49:08', NULL, '325', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('277', 'Batch 14C-10', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:29', '2026-06-17 14:49:08', NULL, '326', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('278', 'Batch 14C-11', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:30', '2026-06-17 14:49:08', NULL, '327', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('279', 'Batch 14C-12', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:30', '2026-06-17 14:49:08', NULL, '328', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('280', 'Batch 14C-13', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:30', '2026-06-17 14:49:08', NULL, '329', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('281', 'Batch 14C-14', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:30', '2026-06-17 14:49:08', NULL, '330', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('282', 'Batch 14C-15', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:30', '2026-06-17 14:49:08', NULL, '331', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('283', 'Batch 14C-16', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:30', '2026-06-17 14:49:08', NULL, '332', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('284', 'Batch 14C-17', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:30', '2026-06-17 14:49:08', NULL, '333', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('285', 'Batch 14C-18', '12', '20', '2025-10-15', 'F', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:30', '2026-06-17 14:49:08', NULL, '334', NULL, NULL, '8', '1', '0.00', NULL, NULL),
('286', 'Batch 14C-19', '12', '20', '2025-10-15', 'F', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:30', '2026-06-17 14:49:08', NULL, '335', NULL, NULL, '8', '1', '0.00', NULL, NULL),
('287', 'Batch 14C-20', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:30', '2026-06-17 14:49:08', NULL, '336', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('288', 'Batch 14C-21', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:30', '2026-06-17 14:49:08', NULL, '337', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('289', 'Batch 14C-22', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:31', '2026-06-17 14:49:08', NULL, '338', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('290', 'Batch 14C-23', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:31', '2026-06-17 14:49:08', NULL, '339', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('291', 'Batch 14C-24', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:31', '2026-06-17 14:49:08', NULL, '340', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('292', 'Batch 14C-25', '12', '20', '2025-10-15', 'F', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:31', '2026-06-17 14:49:08', NULL, '341', NULL, NULL, '8', '1', '0.00', NULL, NULL),
('293', 'Batch 14C-26', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:31', '2026-06-17 14:49:08', NULL, '342', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('294', 'Batch 14C-27', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:31', '2026-06-17 14:49:08', NULL, '343', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('295', 'Batch 14C-28', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:31', '2026-06-17 14:49:08', NULL, '344', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('296', 'Batch 14C-29', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:31', '2026-06-17 14:49:08', NULL, '345', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('297', 'Batch 14C-30', '12', '20', '2025-10-15', 'F', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:31', '2026-06-17 14:49:08', NULL, '346', NULL, NULL, '8', '1', '0.00', NULL, NULL),
('298', 'Batch 14C-31', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:31', '2026-06-17 14:49:08', NULL, '347', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('299', 'Batch 14C-32', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:31', '2026-06-17 14:49:08', NULL, '348', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('300', 'Batch 14C-33', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:32', '2026-06-17 14:49:08', NULL, '349', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('301', 'Batch 14C-34', '12', '20', '2025-10-15', 'F', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:32', '2026-06-17 14:49:08', NULL, '350', NULL, NULL, '8', '1', '0.00', NULL, NULL),
('302', 'Batch 14C-35', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:32', '2026-06-17 14:49:08', NULL, '351', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('303', 'Batch 14C-36', '12', '20', '2025-10-15', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '66', '1', '2026-03-25 16:32:32', '2026-06-17 14:49:08', NULL, '352', NULL, NULL, '7', '1', '0.00', NULL, NULL),
('304', 'BATCH 15-1', '12', '20', '2025-11-23', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '69', '1', '2026-03-25 16:39:36', '2026-04-24 17:32:44', NULL, '353', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('305', 'BATCH 15-2', '12', '20', '2025-11-23', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '69', '1', '2026-03-25 16:39:36', '2026-04-24 17:32:44', NULL, '354', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('306', 'BATCH 15-3', '12', '20', '2025-11-23', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '69', '1', '2026-03-25 16:39:36', '2026-04-24 17:32:44', NULL, '355', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('307', 'BATCH 15-4', '12', '20', '2025-11-23', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '69', '1', '2026-03-25 16:39:36', '2026-04-24 17:32:44', NULL, '356', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('308', 'BATCH 15-5', '12', '20', '2025-11-23', 'F', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '69', '1', '2026-03-25 16:39:37', '2026-04-24 17:32:44', NULL, '357', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('309', 'BATCH 15-6', '12', '20', '2025-11-23', 'F', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '69', '1', '2026-03-25 16:39:37', '2026-04-24 17:32:44', NULL, '358', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('310', 'BATCH 15-7', '12', '20', '2025-11-23', 'F', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '69', '1', '2026-03-25 16:39:37', '2026-04-24 17:32:44', NULL, '359', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('311', 'BATCH 15-8', '12', '20', '2025-11-23', 'F', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '69', '1', '2026-03-25 16:39:37', '2026-04-24 17:32:44', NULL, '360', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('312', 'BATCH 15-9', '12', '20', '2025-11-23', 'F', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '69', '1', '2026-03-25 16:39:37', '2026-04-24 17:32:44', NULL, '361', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('313', 'BATCH 15-10', '12', '20', '2025-11-23', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '69', '1', '2026-03-25 16:39:37', '2026-04-24 17:32:44', NULL, '362', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('314', 'BATCH 15-11', '12', '20', '2025-11-23', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '69', '1', '2026-03-25 16:39:37', '2026-04-24 17:32:44', NULL, '363', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('315', 'BATCH 15-12', '12', '20', '2025-11-23', 'F', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '69', '1', '2026-03-25 16:39:37', '2026-04-24 17:32:44', NULL, '364', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('316', 'BATCH 16-3', '12', '20', '2025-12-07', 'F', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '71', '1', '2026-03-25 16:46:09', '2026-05-14 13:40:33', NULL, '367', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('317', 'BATCH 16-1', '12', '20', '2025-12-07', 'F', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '71', '1', '2026-03-25 16:46:09', '2026-05-14 13:40:33', NULL, '365', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('318', 'BATCH 16-2', '12', '20', '2025-12-07', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '71', '1', '2026-03-25 16:46:09', '2026-05-14 13:40:33', NULL, '366', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('319', 'BATCH 16-4', '12', '20', '2025-12-07', 'F', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '71', '1', '2026-03-25 16:46:10', '2026-05-14 13:40:33', NULL, '368', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('320', 'BATCH 16-5', '12', '20', '2025-12-07', 'F', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '71', '1', '2026-03-25 16:46:10', '2026-05-14 13:40:33', NULL, '369', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('321', 'BATCH 16-6', '12', '20', '2025-12-07', 'F', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '71', '1', '2026-03-25 16:46:10', '2026-05-14 13:40:33', NULL, '370', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('322', 'BATCH 16-7', '12', '20', '2025-12-07', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '71', '1', '2026-03-25 16:46:10', '2026-05-14 13:40:33', NULL, '371', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('323', 'BATCH 16-8', '12', '20', '2025-12-07', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '71', '1', '2026-03-25 16:46:10', '2026-05-14 13:40:33', NULL, '372', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('324', 'BATCH 16-9', '12', '20', '2025-12-07', 'F', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '71', '1', '2026-03-25 16:46:10', '2026-05-14 13:40:33', NULL, '373', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('325', 'BATCH 16-10', '12', '20', '2025-12-07', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '71', '1', '2026-03-25 16:46:10', '2026-05-14 13:40:33', NULL, '374', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('326', 'BATCH 16-11', '12', '20', '2025-12-07', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '71', '1', '2026-03-25 16:46:10', '2026-05-14 13:40:33', NULL, '375', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('327', 'BATCH 16-12', '12', '20', '2025-12-07', 'F', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '71', '1', '2026-03-25 16:46:10', '2026-05-14 13:40:33', NULL, '376', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('328', 'BATCH 16-13', '12', '20', '2025-12-07', 'F', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '71', '1', '2026-03-25 16:46:10', '2026-05-14 13:40:33', NULL, '377', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('329', 'BATCH 16-14', '12', '20', '2025-12-07', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '71', '1', '2026-03-25 16:46:10', '2026-05-14 13:40:33', NULL, '378', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('330', 'BATCH 16-15', '12', '20', '2025-12-07', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '71', '1', '2026-03-25 16:46:10', '2026-05-14 13:40:33', NULL, '379', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('331', 'BATCH 16-16', '12', '20', '2025-12-07', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '71', '1', '2026-03-25 16:46:10', '2026-05-14 13:40:33', NULL, '380', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('332', 'BATCH 16-17', '12', '20', '2025-12-07', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '71', '1', '2026-03-25 16:46:11', '2026-05-14 13:40:33', NULL, '381', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('333', 'BATCH 16-18', '12', '20', '2025-12-07', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '71', '1', '2026-03-25 16:46:11', '2026-05-14 13:40:33', NULL, '382', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('334', 'BATCH 16-19', '12', '20', '2025-12-07', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '71', '1', '2026-03-25 16:46:11', '2026-05-14 13:40:33', NULL, '383', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('335', 'BATCH 16-20', '12', '20', '2025-12-07', 'M', '0.00', NULL, '0.00', '0.00', '3500.00', 'Active', '15', '17', '71', '1', '2026-03-25 16:46:11', '2026-05-14 13:40:33', NULL, '384', NULL, NULL, '4', '1', '0.00', NULL, NULL),
('336', 'CPS0004-P2-01', '12', '17', '2025-11-07', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '31', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '165', '149', NULL, '0', '0.00', NULL, NULL),
('337', 'CPS0004-P2-02', '12', '17', '2025-11-07', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '31', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '165', '149', NULL, '0', '0.00', NULL, NULL),
('338', 'CPS0004-P2-03', '12', '17', '2025-11-07', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '31', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '165', '149', NULL, '0', '0.00', NULL, NULL),
('339', 'CPS0004-P2-04', '12', '17', '2025-11-07', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '31', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '165', '149', NULL, '0', '0.00', NULL, NULL),
('340', 'CPS0004-P2-05', '12', '17', '2025-11-07', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '31', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '165', '149', NULL, '0', '0.00', NULL, NULL),
('341', 'CPS0004-P2-06', '12', '17', '2025-11-07', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '31', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '165', '149', NULL, '0', '0.00', NULL, NULL),
('342', 'CPS0004-P2-07', '12', '17', '2025-11-07', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '31', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '165', '149', NULL, '0', '0.00', NULL, NULL),
('343', 'CPS0004-P2-08', '12', '17', '2025-11-07', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '31', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '165', '149', NULL, '0', '0.00', NULL, NULL),
('344', 'CPS0004-P2-09', '12', '17', '2025-11-07', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '31', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '165', '149', NULL, '0', '0.00', NULL, NULL),
('345', 'CPS0004-P2-10', '12', '17', '2025-11-07', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '31', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '165', '149', NULL, '0', '0.00', NULL, NULL),
('346', 'CPS0004-P2-11', '12', '17', '2025-11-07', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '31', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '165', '149', NULL, '0', '0.00', NULL, NULL),
('347', 'CPS0004-P2-12', '12', '17', '2025-11-07', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '31', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '165', '149', NULL, '0', '0.00', NULL, NULL),
('348', 'CPS0003-P2-01', '12', '17', '2025-11-11', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '31', '1', NULL, '2026-06-17 14:49:08', NULL, NULL, '164', '149', NULL, '0', '0.00', NULL, NULL),
('349', 'CPS0003-P2-02', '12', '17', '2025-11-11', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '31', '1', NULL, '2026-06-17 14:49:08', NULL, NULL, '164', '149', NULL, '0', '0.00', NULL, NULL),
('350', 'CPS0003-P2-03', '12', '17', '2025-11-11', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '31', '1', NULL, '2026-06-17 14:49:08', NULL, NULL, '164', '149', NULL, '0', '0.00', NULL, NULL),
('351', 'CPS0003-P2-04', '12', '17', '2025-11-11', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '31', '1', NULL, '2026-06-17 14:49:08', NULL, NULL, '164', '149', NULL, '0', '0.00', NULL, NULL),
('352', 'CPS0003-P2-05', '12', '17', '2025-11-11', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '31', '1', NULL, '2026-06-17 14:49:08', NULL, NULL, '164', '149', NULL, '0', '0.00', NULL, NULL);
INSERT INTO `animal_records` (`ANIMAL_ID`, `TAG_NO`, `ANIMAL_TYPE_ID`, `BREED_ID`, `BIRTH_DATE`, `SEX`, `WEIGHT_AT_BIRTH`, `WEANING_WEIGHT`, `CURRENT_ESTIMATED_WEIGHT`, `CURRENT_ACTUAL_WEIGHT`, `ACQUISITION_COST`, `CURRENT_STATUS`, `LOCATION_ID`, `BUILDING_ID`, `PEN_ID`, `IS_ACTIVE`, `CREATED_AT`, `UPDATED_AT`, `LAST_COST_RESET_DATE`, `ANIMAL_ITEM_ID`, `MOTHER_ID`, `FATHER_ID`, `CLASS_ID`, `IS_PURCHASED`, `TOTAL_MISC_AMT`, `DATE_OF_DEATH`, `PURCHASE_TXN_ID`) VALUES
('353', 'CPS0003-P2-06', '12', '17', '2025-11-11', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '31', '1', NULL, '2026-06-17 14:49:08', NULL, NULL, '164', '149', NULL, '0', '0.00', NULL, NULL),
('354', 'CPS0006-P2-01', '12', '17', '2025-11-14', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '31', '1', NULL, '2026-06-17 14:49:08', NULL, NULL, '167', '149', NULL, '0', '0.00', NULL, NULL),
('355', 'CPS0006-P2-02', '12', '17', '2025-11-14', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '31', '1', NULL, '2026-06-17 14:49:08', NULL, NULL, '167', '149', NULL, '0', '0.00', NULL, NULL),
('356', 'CPS0006-P2-03', '12', '17', '2025-11-14', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '31', '1', NULL, '2026-06-17 14:49:08', NULL, NULL, '167', '149', NULL, '0', '0.00', NULL, NULL),
('357', 'CPS0006-P2-04', '12', '17', '2025-11-14', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '31', '1', NULL, '2026-06-17 14:49:08', NULL, NULL, '167', '149', NULL, '0', '0.00', NULL, NULL),
('358', 'CPS0006-P2-05', '12', '17', '2025-11-14', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '31', '1', NULL, '2026-06-17 14:49:08', NULL, NULL, '167', '149', NULL, '0', '0.00', NULL, NULL),
('359', 'CPS0002-P2-01', '12', '17', '2025-11-25', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '28', '1', NULL, '2026-04-26 22:21:33', NULL, NULL, '155', '149', '4', '0', '0.00', NULL, NULL),
('360', 'CPS0002-P2-02', '12', '17', '2025-11-25', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '28', '1', NULL, '2026-04-26 22:21:33', NULL, NULL, '155', '149', '4', '0', '0.00', NULL, NULL),
('361', 'CPS0002-P2-03', '12', '17', '2025-11-25', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '28', '1', NULL, '2026-04-26 22:21:33', NULL, NULL, '155', '149', '4', '0', '0.00', NULL, NULL),
('362', 'CPS0002-P2-04', '12', '17', '2025-11-25', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '28', '1', NULL, '2026-04-26 22:21:33', NULL, NULL, '155', '149', '4', '0', '0.00', NULL, NULL),
('363', 'CPS0002-P2-05', '12', '17', '2025-11-25', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '28', '1', NULL, '2026-04-26 22:21:33', NULL, NULL, '155', '149', '4', '0', '0.00', NULL, NULL),
('364', 'CPS0002-P2-06', '12', '17', '2025-11-25', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '28', '1', NULL, '2026-04-26 22:21:33', NULL, NULL, '155', '149', '4', '0', '0.00', NULL, NULL),
('365', 'CPS0002-P2-07', '12', '17', '2025-11-25', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '28', '1', NULL, '2026-04-26 22:21:33', NULL, NULL, '155', '149', '4', '0', '0.00', NULL, NULL),
('366', 'CPS0002-P2-08', '12', '17', '2025-11-25', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '28', '1', NULL, '2026-04-26 22:21:33', NULL, NULL, '155', '149', '4', '0', '0.00', NULL, NULL),
('367', 'CPS1458-P1-01', '12', '17', '2025-12-17', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '29', '1', NULL, '2026-05-18 17:15:45', NULL, NULL, '189', '188', '4', '0', '0.00', NULL, NULL),
('368', 'CPS1458-P1-02', '12', '17', '2025-12-17', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '29', '1', NULL, '2026-05-18 17:15:45', NULL, NULL, '189', '188', '4', '0', '0.00', NULL, NULL),
('369', 'CPS1458-P1-03', '12', '17', '2025-12-17', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '29', '1', NULL, '2026-05-18 17:15:45', NULL, NULL, '189', '188', '4', '0', '0.00', NULL, NULL),
('370', 'CPS1458-P1-04', '12', '17', '2025-12-17', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '29', '1', NULL, '2026-05-18 17:15:45', NULL, NULL, '189', '188', '4', '0', '0.00', NULL, NULL),
('371', 'CPS1458-P1-05', '12', '17', '2025-12-17', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '29', '1', NULL, '2026-05-18 17:15:45', NULL, NULL, '189', '188', '4', '0', '0.00', NULL, NULL),
('372', 'CPS1458-P1-06', '12', '17', '2025-12-17', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '29', '1', NULL, '2026-05-18 17:15:45', NULL, NULL, '189', '188', '4', '0', '0.00', NULL, NULL),
('373', 'CPS1458-P1-07', '12', '17', '2025-12-17', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '29', '1', NULL, '2026-05-18 17:15:45', NULL, NULL, '189', '188', '4', '0', '0.00', NULL, NULL),
('374', 'CPS1458-P1-08', '12', '17', '2025-12-17', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '29', '1', NULL, '2026-05-18 17:15:45', NULL, NULL, '189', '188', '4', '0', '0.00', NULL, NULL),
('375', 'CPS1458-P1-09', '12', '17', '2025-12-17', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '29', '1', NULL, '2026-05-18 17:15:45', NULL, NULL, '189', '188', '4', '0', '0.00', NULL, NULL),
('376', 'CPS1458-P1-10', '12', '17', '2025-12-17', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '29', '1', NULL, '2026-05-18 17:15:45', NULL, NULL, '189', '188', '4', '0', '0.00', NULL, NULL),
('377', 'CPS1458-P1-11', '12', '17', '2025-12-17', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '29', '1', NULL, '2026-05-18 17:15:45', NULL, NULL, '189', '188', '4', '0', '0.00', NULL, NULL),
('378', 'CPS1458-P1-12', '12', '17', '2025-12-17', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '29', '1', NULL, '2026-05-18 17:15:45', NULL, NULL, '189', '188', '4', '0', '0.00', NULL, NULL),
('379', 'CPS0009-P2-01', '12', '17', '2026-01-14', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '27', '1', NULL, '2026-06-17 14:49:08', NULL, NULL, '170', '149', '4', '0', '0.00', NULL, NULL),
('380', 'CPS0009-P2-02', '12', '17', '2026-01-14', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '27', '1', NULL, '2026-06-17 14:49:08', NULL, NULL, '170', '149', '4', '0', '0.00', NULL, NULL),
('381', 'CPS0009-P2-03', '12', '17', '2026-01-14', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '27', '1', NULL, '2026-06-17 14:49:08', NULL, NULL, '170', '149', '4', '0', '0.00', NULL, NULL),
('382', 'CPS0009-P2-04', '12', '17', '2026-01-14', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '27', '1', NULL, '2026-06-17 14:49:08', NULL, NULL, '170', '149', '4', '0', '0.00', NULL, NULL),
('383', 'CPS0009-P2-05', '12', '17', '2026-01-14', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '27', '1', NULL, '2026-06-17 14:49:08', NULL, NULL, '170', '149', '4', '0', '0.00', NULL, NULL),
('384', 'CPS0009-P2-06', '12', '17', '2026-01-14', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '27', '1', NULL, '2026-06-17 14:49:08', NULL, NULL, '170', '149', '4', '0', '0.00', NULL, NULL),
('385', 'CPS0009-P2-07', '12', '17', '2026-01-14', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '27', '1', NULL, '2026-06-17 14:49:08', NULL, NULL, '170', '149', '4', '0', '0.00', NULL, NULL),
('386', 'CPS0009-P2-08', '12', '17', '2026-01-14', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '27', '1', NULL, '2026-06-17 14:49:08', NULL, NULL, '170', '149', '4', '0', '0.00', NULL, NULL),
('387', 'CPS0009-P2-09', '12', '17', '2026-01-14', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '27', '1', NULL, '2026-06-17 14:49:08', NULL, NULL, '170', '149', '4', '0', '0.00', NULL, NULL),
('388', 'CPS0009-P2-10', '12', '17', '2026-01-14', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '27', '1', NULL, '2026-06-17 14:49:08', NULL, NULL, '170', '149', '4', '0', '0.00', NULL, NULL),
('389', 'CPS0009-P2-11', '12', '17', '2026-01-14', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '27', '1', NULL, '2026-06-17 14:49:08', NULL, NULL, '170', '149', '4', '0', '0.00', NULL, NULL),
('390', 'CPS0009-P2-12', '12', '17', '2026-01-14', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '27', '1', NULL, '2026-06-17 14:49:08', NULL, NULL, '170', '149', '4', '0', '0.00', NULL, NULL),
('391', 'CPS6603-P1-01', '12', '17', '2026-02-03', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '30', '1', NULL, '2026-04-26 22:21:33', NULL, NULL, '190', '174', '3', '0', '0.00', NULL, NULL),
('392', 'CPS6603-P1-02', '12', '17', '2026-02-03', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '30', '1', NULL, '2026-04-26 22:21:33', NULL, NULL, '190', '174', '3', '0', '0.00', NULL, NULL),
('393', 'CPS6603-P1-03', '12', '17', '2026-02-03', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '30', '1', NULL, '2026-04-26 22:21:33', NULL, NULL, '190', '174', '3', '0', '0.00', NULL, NULL),
('394', 'CSP3110-P1-01', '12', '17', '2026-03-02', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '191', '149', '3', '0', '0.00', NULL, NULL),
('395', 'CSP3110-P1-02', '12', '17', '2026-03-02', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '191', '149', '3', '0', '0.00', NULL, NULL),
('396', 'CSP3110-P1-03', '12', '17', '2026-03-02', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '191', '149', '3', '0', '0.00', NULL, NULL),
('397', 'CSP3110-P1-04', '12', '17', '2026-03-02', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '191', '149', '3', '0', '0.00', NULL, NULL),
('398', 'CSP3110-P1-05', '12', '17', '2026-03-02', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '191', '149', '3', '0', '0.00', NULL, NULL),
('399', 'CSP3110-P1-06', '12', '17', '2026-03-02', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '191', '149', '3', '0', '0.00', NULL, NULL),
('400', 'CSP3110-P1-07', '12', '17', '2026-03-02', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '191', '149', '3', '0', '0.00', NULL, NULL),
('401', 'CSP3110-P1-08', '12', '17', '2026-03-02', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '191', '149', '3', '0', '0.00', NULL, NULL),
('402', 'CSP3110-P1-09', '12', '17', '2026-03-02', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '191', '149', '3', '0', '0.00', NULL, NULL),
('403', 'CSP3110-P1-10', '12', '17', '2026-03-02', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '191', '149', '3', '0', '0.00', NULL, NULL),
('404', 'CSP3110-P1-11', '12', '17', '2026-03-02', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '191', '149', '3', '0', '0.00', NULL, NULL),
('405', 'CSP3110-P1-12', '12', '17', '2026-03-02', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '191', '149', '3', '0', '0.00', NULL, NULL),
('406', 'CPS0010-P2-01', '12', '17', '2026-03-03', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '171', '149', '3', '0', '0.00', NULL, NULL),
('407', 'CPS0010-P2-02', '12', '17', '2026-03-03', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '171', '149', '3', '0', '0.00', NULL, NULL),
('408', 'CPS0010-P2-03', '12', '17', '2026-03-03', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '171', '149', '3', '0', '0.00', NULL, NULL),
('409', 'CPS0010-P2-04', '12', '17', '2026-03-03', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '171', '149', '3', '0', '0.00', NULL, NULL),
('410', 'CPS0010-P2-05', '12', '17', '2026-03-03', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '171', '149', '3', '0', '0.00', NULL, NULL),
('411', 'CPS0010-P2-06', '12', '17', '2026-03-03', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '171', '149', '3', '0', '0.00', NULL, NULL),
('412', 'CPS0010-P2-07', '12', '17', '2026-03-03', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '171', '149', '3', '0', '0.00', NULL, NULL),
('413', 'CPS0010-P2-08', '12', '17', '2026-03-03', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '171', '149', '3', '0', '0.00', NULL, NULL),
('414', 'CPS0010-P2-09', '12', '17', '2026-03-03', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '171', '149', '3', '0', '0.00', NULL, NULL),
('415', 'CPS0010-P2-10', '12', '17', '2026-03-03', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '171', '149', '3', '0', '0.00', NULL, NULL),
('416', 'CPS0010-P2-11', '12', '17', '2026-03-03', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '171', '149', '3', '0', '0.00', NULL, NULL),
('417', 'CPS0010-P2-12', '12', '17', '2026-03-03', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '171', '149', '3', '0', '0.00', NULL, NULL),
('418', 'CPS0010-P2-13', '12', '17', '2026-03-03', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '171', '149', '3', '0', '0.00', NULL, NULL),
('419', 'CPS0010-P2-14', '12', '17', '2026-03-03', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '15', '74', '1', NULL, '2026-05-27 15:37:05', NULL, NULL, '171', '149', '3', '0', '0.00', NULL, NULL),
('420', 'CPS0579', '12', '17', '2024-08-20', 'F', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '49', '1', '2026-04-15 15:15:09', '2026-04-15 15:15:09', NULL, NULL, NULL, NULL, '8', '0', '0.00', NULL, NULL),
('421', 'CPS0538', '12', '17', '2024-08-22', 'F', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '76', '1', '2026-04-15 15:53:32', '2026-04-15 16:13:31', NULL, NULL, NULL, NULL, '8', '0', '0.00', NULL, NULL),
('422', 'CPS0602', '12', '17', '2024-08-22', 'F', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '53', '1', '2026-04-15 15:53:33', '2026-04-15 16:13:04', NULL, NULL, NULL, NULL, '8', '0', '0.00', NULL, NULL),
('423', 'CPS0919', '12', '17', '2024-08-22', 'F', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '58', '1', '2026-04-15 15:53:33', '2026-04-15 16:12:18', NULL, NULL, NULL, NULL, '8', '0', '0.00', NULL, NULL),
('424', 'CPS1256', '12', '17', '2024-08-22', 'F', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '58', '1', '2026-04-15 15:53:33', '2026-04-15 16:11:13', NULL, NULL, NULL, NULL, '8', '0', '0.00', NULL, NULL),
('425', 'CPS7707', '12', '17', '2024-08-22', 'F', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '59', '1', '2026-04-15 15:53:33', '2026-04-15 16:10:14', NULL, NULL, NULL, NULL, '8', '0', '0.00', NULL, NULL),
('426', 'CPS0880', '12', '17', '2024-08-22', 'F', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '61', '1', '2026-04-15 15:53:33', '2026-04-15 16:09:43', NULL, NULL, NULL, NULL, '8', '0', '0.00', NULL, NULL),
('427', 'CPS6607', '12', '17', '2024-08-22', 'F', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '63', '1', '2026-04-15 15:53:33', '2026-04-15 16:09:05', NULL, NULL, NULL, NULL, '8', '0', '0.00', NULL, NULL),
('428', 'CPS6697', '12', '17', '2024-08-22', 'F', '0.00', NULL, '0.00', '0.00', '20000.00', 'Active', '14', '16', '34', '1', '2026-04-15 15:53:33', '2026-04-28 14:05:04', NULL, NULL, NULL, NULL, '8', '0', '0.00', NULL, NULL),
('429', 'CPS6697-P1-01', '12', '17', '2026-04-28', 'F', '1.03', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '34', '1', NULL, '2026-06-03 17:54:02', NULL, NULL, '428', '173', '2', '0', '0.00', NULL, NULL),
('430', 'CPS6697-P1-02', '12', '17', '2026-04-28', 'M', '0.96', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '34', '1', NULL, '2026-06-03 17:54:02', NULL, NULL, '428', '173', '2', '0', '0.00', NULL, NULL),
('431', 'CPS6697-P1-03', '12', '17', '2026-04-28', 'F', '1.09', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '34', '1', NULL, '2026-06-03 17:54:02', NULL, NULL, '428', '173', '2', '0', '0.00', NULL, NULL),
('432', 'CPS6697-P1-04', '12', '17', '2026-04-28', 'F', '1.21', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '34', '1', NULL, '2026-06-03 17:54:02', NULL, NULL, '428', '173', '2', '0', '0.00', NULL, NULL),
('433', 'CPS6697-P1-05', '12', '17', '2026-04-28', 'M', '1.13', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '34', '1', NULL, '2026-06-03 17:54:02', NULL, NULL, '428', '173', '2', '0', '0.00', NULL, NULL),
('434', 'CPS6697-P1-06', '12', '17', '2026-04-28', 'M', '1.13', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '34', '1', NULL, '2026-06-03 17:54:02', NULL, NULL, '428', '173', '2', '0', '0.00', NULL, NULL),
('435', 'CPS6697-P1-07', '12', '17', '2026-04-28', 'M', '1.01', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '34', '1', NULL, '2026-06-03 17:54:02', NULL, NULL, '428', '173', '2', '0', '0.00', NULL, NULL),
('436', 'CPS6697-P1-08', '12', '17', '2026-04-28', 'F', '0.87', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '34', '1', NULL, '2026-06-03 17:54:02', NULL, NULL, '428', '173', '2', '0', '0.00', NULL, NULL),
('437', 'CPS6697-P1-09', '12', '17', '2026-04-28', 'M', '1.12', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '34', '1', NULL, '2026-06-03 17:54:02', NULL, NULL, '428', '173', '2', '0', '0.00', NULL, NULL),
('438', 'CPS0004-P3-01', '12', '17', '2026-04-28', 'M', '1.89', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '43', '1', NULL, '2026-06-03 17:54:02', NULL, NULL, '165', '149', '2', '0', '0.00', NULL, NULL),
('439', 'CPS0004-P3-02', '12', '17', '2026-04-28', 'F', '1.26', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '43', '1', NULL, '2026-06-03 17:54:02', NULL, NULL, '165', '149', '2', '0', '0.00', NULL, NULL),
('440', 'CPS0004-P3-03', '12', '17', '2026-04-28', 'F', '1.03', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '43', '1', NULL, '2026-06-03 17:54:02', NULL, NULL, '165', '149', '2', '0', '0.00', NULL, NULL),
('441', 'CPS0004-P3-04', '12', '17', '2026-04-28', 'M', '1.15', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '43', '1', NULL, '2026-06-03 17:54:02', NULL, NULL, '165', '149', '2', '0', '0.00', NULL, NULL),
('442', 'CPS0004-P3-05', '12', '17', '2026-04-28', 'F', '1.34', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '43', '1', NULL, '2026-06-03 17:54:02', NULL, NULL, '165', '149', '2', '0', '0.00', NULL, NULL),
('443', 'CPS0004-P3-06', '12', '17', '2026-04-28', 'M', '0.74', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '43', '1', NULL, '2026-06-03 17:54:02', NULL, NULL, '165', '149', '2', '0', '0.00', NULL, NULL),
('444', 'CPS0004-P3-07', '12', '17', '2026-04-28', 'M', '1.50', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '43', '1', NULL, '2026-06-03 17:54:02', NULL, NULL, '165', '149', '2', '0', '0.00', NULL, NULL),
('445', 'CPS0004-P3-08', '12', '17', '2026-04-28', 'F', '1.45', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '43', '1', NULL, '2026-06-03 17:54:02', NULL, NULL, '165', '149', '2', '0', '0.00', NULL, NULL),
('446', 'CPS0004-P2-09', '12', '17', '2026-04-28', 'U', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '43', '1', NULL, '2026-06-03 17:54:02', NULL, NULL, '165', '149', '2', '0', '0.00', NULL, NULL),
('447', 'CPS0004-P3-10', '12', '17', '2026-04-28', 'M', '1.13', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '43', '1', NULL, '2026-06-03 17:54:02', NULL, NULL, '165', '149', '2', '0', '0.00', NULL, NULL),
('448', 'CPS6697-P1-10', '12', '17', '2026-04-28', 'M', '1.20', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '34', '1', NULL, '2026-06-03 17:54:02', NULL, NULL, '428', '173', '2', '0', '0.00', NULL, NULL),
('449', 'CPS0006-P3-01', '12', '17', '2026-05-01', 'F', '0.71', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '36', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '167', '174', '2', '0', '0.00', NULL, NULL),
('450', 'CPS0006-P3-02', '12', '17', '2026-05-01', 'F', '1.30', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '36', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '167', '174', '2', '0', '0.00', NULL, NULL),
('451', 'CPS0006-P3-03', '12', '17', '2026-05-01', 'M', '1.13', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '36', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '167', '174', '2', '0', '0.00', NULL, NULL),
('452', 'CPS0006-P3-04', '12', '17', '2026-05-01', 'F', '1.60', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '36', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '167', '174', '2', '0', '0.00', NULL, NULL);
INSERT INTO `animal_records` (`ANIMAL_ID`, `TAG_NO`, `ANIMAL_TYPE_ID`, `BREED_ID`, `BIRTH_DATE`, `SEX`, `WEIGHT_AT_BIRTH`, `WEANING_WEIGHT`, `CURRENT_ESTIMATED_WEIGHT`, `CURRENT_ACTUAL_WEIGHT`, `ACQUISITION_COST`, `CURRENT_STATUS`, `LOCATION_ID`, `BUILDING_ID`, `PEN_ID`, `IS_ACTIVE`, `CREATED_AT`, `UPDATED_AT`, `LAST_COST_RESET_DATE`, `ANIMAL_ITEM_ID`, `MOTHER_ID`, `FATHER_ID`, `CLASS_ID`, `IS_PURCHASED`, `TOTAL_MISC_AMT`, `DATE_OF_DEATH`, `PURCHASE_TXN_ID`) VALUES
('453', 'CPS0006-P3-05', '12', '17', '2026-05-01', 'F', '1.36', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '36', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '167', '174', '2', '0', '0.00', NULL, NULL),
('454', 'CPS0006-P3-06', '12', '17', '2026-05-01', 'M', '1.50', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '36', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '167', '174', '2', '0', '0.00', NULL, NULL),
('455', 'CPS0006-P3-07', '12', '17', '2026-05-01', 'M', '1.21', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '36', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '167', '174', '2', '0', '0.00', NULL, NULL),
('456', 'CPS0006-P3-08', '12', '17', '2026-05-01', 'F', '1.29', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '36', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '167', '174', '2', '0', '0.00', NULL, NULL),
('457', 'CPS0006-P3-09', '12', '17', '2026-05-01', 'M', '1.50', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '36', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '167', '174', '2', '0', '0.00', NULL, NULL),
('458', 'CPS0006-P3-10', '12', '17', '2026-05-01', 'F', '0.00', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '36', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '167', '174', '2', '0', '0.00', NULL, NULL),
('459', 'CPS0006-P3-11', '12', '17', '2026-05-01', 'F', '1.50', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '36', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '167', '174', '2', '0', '0.00', NULL, NULL),
('460', 'CPS0006-P3-12', '12', '17', '2026-05-01', 'F', '1.52', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '36', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '167', '174', '2', '0', '0.00', NULL, NULL),
('461', 'CPS0006-P2-13', '12', '17', '2026-05-01', 'F', '1.16', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '36', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '167', '174', '2', '0', '0.00', NULL, NULL),
('462', 'CPS0006-P3-14', '12', '17', '2026-05-01', 'F', '1.18', NULL, '0.00', '0.00', '0.00', 'Active', '14', '16', '36', '1', NULL, '2026-06-08 11:53:22', NULL, NULL, '167', '174', '2', '0', '0.00', NULL, NULL);

-- ----------------------------
-- Table structure for animal_sales
-- ----------------------------
DROP TABLE IF EXISTS `animal_sales`;
CREATE TABLE `animal_sales` (
  `sale_id` int(11) NOT NULL AUTO_INCREMENT,
  `animal_id` int(11) NOT NULL,
  `sale_date` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `customer_name` varchar(255) DEFAULT NULL,
  `weight_at_sale` decimal(10,2) DEFAULT NULL,
  `price_per_kg` decimal(10,2) DEFAULT NULL,
  `final_sale_price` decimal(12,2) NOT NULL,
  `cost_acquisition` decimal(12,2) DEFAULT 0.00,
  `cost_feed_total` decimal(12,2) DEFAULT 0.00,
  `cost_medication_total` decimal(12,2) DEFAULT 0.00,
  `cost_vaccination_total` decimal(12,2) DEFAULT 0.00,
  `cost_checkup_total` decimal(12,2) DEFAULT 0.00,
  `cost_vitamins_total` decimal(12,2) DEFAULT 0.00,
  `cost_overhead` decimal(12,2) DEFAULT 0.00,
  `total_net_worth` decimal(12,2) DEFAULT 0.00,
  `gross_profit` decimal(12,2) DEFAULT 0.00,
  `notes` text DEFAULT NULL,
  `created_by` int(11) DEFAULT NULL,
  `transaction_type` tinyint(1) DEFAULT 1 COMMENT '1=Sale, 0=Mortality',
  `batch_id` varchar(50) DEFAULT NULL,
  `customer_id` int(11) DEFAULT NULL COMMENT 'buyer in the books (customers.id)',
  `acct_txn_id` int(11) DEFAULT NULL COMMENT 'sales receipt in the books (transactions.id)',
  `cost_txn_id` int(11) DEFAULT NULL COMMENT 'cost of livestock sold entry in the books',
  `book_value` decimal(12,2) DEFAULT NULL COMMENT 'book value relieved from Livestock',
  PRIMARY KEY (`sale_id`) USING BTREE,
  KEY `animal_id` (`animal_id`) USING BTREE,
  KEY `ix_as_sale_date` (`sale_date`),
  CONSTRAINT `animal_sales_ibfk_1` FOREIGN KEY (`animal_id`) REFERENCES `animal_records` (`ANIMAL_ID`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Table structure for animal_type
-- ----------------------------
DROP TABLE IF EXISTS `animal_type`;
CREATE TABLE `animal_type` (
  `ANIMAL_TYPE_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_TYPE_NAME` varchar(100) NOT NULL,
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`ANIMAL_TYPE_ID`) USING BTREE,
  KEY `idx_animal_type_name` (`ANIMAL_TYPE_NAME`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Records of animal_type
-- ----------------------------
INSERT INTO `animal_type` (`ANIMAL_TYPE_ID`, `ANIMAL_TYPE_NAME`, `CREATED_AT`) VALUES
('12', 'Hog', '2026-03-16 14:56:47');

-- ----------------------------
-- Table structure for approval_codes
-- ----------------------------
DROP TABLE IF EXISTS `approval_codes`;
CREATE TABLE `approval_codes` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(12) NOT NULL,
  `purpose` varchar(160) DEFAULT NULL,
  `for_user_id` int(10) unsigned DEFAULT NULL,
  `page_key` varchar(60) DEFAULT NULL,
  `max_amount` decimal(15,2) DEFAULT NULL,
  `status` varchar(10) NOT NULL DEFAULT 'open',
  `issued_by` int(10) unsigned NOT NULL,
  `issued_at` datetime NOT NULL,
  `expires_at` datetime NOT NULL,
  `used_by` int(10) unsigned DEFAULT NULL,
  `used_at` datetime DEFAULT NULL,
  `used_on` varchar(160) DEFAULT NULL,
  `used_txn_id` bigint(20) unsigned DEFAULT NULL,
  `cancelled_by` int(10) unsigned DEFAULT NULL,
  `cancelled_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_approval_codes_code` (`code`),
  KEY `ix_approval_codes_status` (`status`,`expires_at`),
  KEY `ix_approval_codes_issued` (`issued_by`,`issued_at`),
  CONSTRAINT `fk_apc_issuer` FOREIGN KEY (`issued_by`) REFERENCES `acct_users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for asset_categories
-- ----------------------------
DROP TABLE IF EXISTS `asset_categories`;
CREATE TABLE `asset_categories` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(80) NOT NULL,
  `asset_account_id` int(10) unsigned NOT NULL,
  `accum_dep_account_id` int(10) unsigned NOT NULL,
  `dep_expense_account_id` int(10) unsigned NOT NULL,
  `default_method` enum('straight_line','declining_balance','units_of_production','syd') NOT NULL DEFAULT 'straight_line',
  `default_life_years` decimal(5,2) NOT NULL DEFAULT 5.00,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  KEY `fk_ac_asset` (`asset_account_id`),
  KEY `fk_ac_accum` (`accum_dep_account_id`),
  KEY `fk_ac_exp` (`dep_expense_account_id`),
  CONSTRAINT `fk_ac_accum` FOREIGN KEY (`accum_dep_account_id`) REFERENCES `accounts` (`id`),
  CONSTRAINT `fk_ac_asset` FOREIGN KEY (`asset_account_id`) REFERENCES `accounts` (`id`),
  CONSTRAINT `fk_ac_exp` FOREIGN KEY (`dep_expense_account_id`) REFERENCES `accounts` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of asset_categories
-- ----------------------------
INSERT INTO `asset_categories` (`id`, `name`, `asset_account_id`, `accum_dep_account_id`, `dep_expense_account_id`, `default_method`, `default_life_years`, `is_active`) VALUES
('1', 'Farm Buildings and Housing', '22', '23', '73', 'straight_line', '20.00', '1'),
('2', 'Farm Machinery and Equipment', '24', '25', '73', 'straight_line', '5.00', '1'),
('3', 'Farm Tools', '24', '25', '73', 'straight_line', '3.00', '1'),
('4', 'Transportation Equipment', '26', '27', '73', 'declining_balance', '5.00', '1'),
('5', 'Furniture and Fixtures', '28', '29', '73', 'straight_line', '5.00', '1'),
('6', 'Computer Equipment', '30', '31', '73', 'declining_balance', '3.00', '1');

-- ----------------------------
-- Table structure for asset_depreciation
-- ----------------------------
DROP TABLE IF EXISTS `asset_depreciation`;
CREATE TABLE `asset_depreciation` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `asset_id` int(10) unsigned NOT NULL,
  `period_year` smallint(6) NOT NULL,
  `period_month` tinyint(4) NOT NULL,
  `units_used` decimal(15,2) DEFAULT NULL,
  `amount` decimal(15,2) NOT NULL,
  `txn_id` bigint(20) unsigned NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_ad_period` (`asset_id`,`period_year`,`period_month`),
  KEY `fk_ad_txn` (`txn_id`),
  CONSTRAINT `fk_ad_asset` FOREIGN KEY (`asset_id`) REFERENCES `fixed_assets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_ad_txn` FOREIGN KEY (`txn_id`) REFERENCES `transactions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for asset_locations
-- ----------------------------
DROP TABLE IF EXISTS `asset_locations`;
CREATE TABLE `asset_locations` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_asset_locations_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for asset_maintenance
-- ----------------------------
DROP TABLE IF EXISTS `asset_maintenance`;
CREATE TABLE `asset_maintenance` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `maint_no` varchar(30) NOT NULL,
  `asset_id` int(10) unsigned NOT NULL,
  `maint_date` date NOT NULL,
  `maint_type` varchar(20) NOT NULL DEFAULT 'repair',
  `status` varchar(20) NOT NULL DEFAULT 'completed',
  `problem` varchar(255) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `vendor_id` int(10) unsigned DEFAULT NULL,
  `performed_by` varchar(120) DEFAULT NULL,
  `ref_no` varchar(60) DEFAULT NULL,
  `meter_reading` decimal(15,2) DEFAULT NULL,
  `downtime_days` decimal(7,2) DEFAULT NULL,
  `parts_total` decimal(15,2) NOT NULL DEFAULT 0.00,
  `labor_total` decimal(15,2) NOT NULL DEFAULT 0.00,
  `tax_total` decimal(15,2) NOT NULL DEFAULT 0.00,
  `total` decimal(15,2) NOT NULL DEFAULT 0.00,
  `with_vat` tinyint(1) NOT NULL DEFAULT 0,
  `payment_mode` varchar(20) NOT NULL DEFAULT 'none',
  `pay_account_id` int(10) unsigned DEFAULT NULL,
  `parts_account_id` int(10) unsigned DEFAULT NULL,
  `labor_account_id` int(10) unsigned DEFAULT NULL,
  `class_id` int(10) unsigned DEFAULT NULL,
  `txn_id` bigint(20) unsigned DEFAULT NULL,
  `schedule_id` int(10) unsigned DEFAULT NULL,
  `next_service_date` date DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `void_reason` varchar(255) DEFAULT NULL,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_maint_no` (`maint_no`),
  KEY `ix_maint_asset` (`asset_id`,`maint_date`),
  KEY `ix_maint_vendor` (`vendor_id`),
  KEY `ix_maint_txn` (`txn_id`),
  KEY `ix_maint_class` (`class_id`),
  KEY `ix_maint_schedule` (`schedule_id`),
  CONSTRAINT `fk_maint_asset` FOREIGN KEY (`asset_id`) REFERENCES `fixed_assets` (`id`),
  CONSTRAINT `fk_maint_class` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`),
  CONSTRAINT `fk_maint_schedule` FOREIGN KEY (`schedule_id`) REFERENCES `asset_pm_schedules` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_maint_txn` FOREIGN KEY (`txn_id`) REFERENCES `transactions` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_maint_vendor` FOREIGN KEY (`vendor_id`) REFERENCES `vendors` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for asset_maintenance_labor
-- ----------------------------
DROP TABLE IF EXISTS `asset_maintenance_labor`;
CREATE TABLE `asset_maintenance_labor` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `maintenance_id` int(10) unsigned NOT NULL,
  `line_no` int(11) NOT NULL DEFAULT 0,
  `description` varchar(200) NOT NULL,
  `worker` varchar(120) DEFAULT NULL,
  `charge_type` varchar(10) NOT NULL DEFAULT 'hourly',
  `hours` decimal(9,2) NOT NULL DEFAULT 0.00,
  `rate` decimal(15,4) NOT NULL DEFAULT 0.0000,
  `amount` decimal(15,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (`id`),
  KEY `ix_mlabor_maint` (`maintenance_id`),
  CONSTRAINT `fk_mlabor_maint` FOREIGN KEY (`maintenance_id`) REFERENCES `asset_maintenance` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for asset_maintenance_parts
-- ----------------------------
DROP TABLE IF EXISTS `asset_maintenance_parts`;
CREATE TABLE `asset_maintenance_parts` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `maintenance_id` int(10) unsigned NOT NULL,
  `line_no` int(11) NOT NULL DEFAULT 0,
  `part_no` varchar(60) DEFAULT NULL,
  `description` varchar(200) NOT NULL,
  `serial_no` varchar(60) DEFAULT NULL,
  `model_no` varchar(60) DEFAULT NULL,
  `size_spec` varchar(60) DEFAULT NULL,
  `brand` varchar(60) DEFAULT NULL,
  `qty` decimal(15,4) NOT NULL DEFAULT 1.0000,
  `unit` varchar(20) DEFAULT NULL,
  `unit_cost` decimal(15,4) NOT NULL DEFAULT 0.0000,
  `amount` decimal(15,2) NOT NULL DEFAULT 0.00,
  `warranty_until` date DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ix_mparts_maint` (`maintenance_id`),
  KEY `ix_mparts_partno` (`part_no`),
  CONSTRAINT `fk_mparts_maint` FOREIGN KEY (`maintenance_id`) REFERENCES `asset_maintenance` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for asset_maintenance_photos
-- ----------------------------
DROP TABLE IF EXISTS `asset_maintenance_photos`;
CREATE TABLE `asset_maintenance_photos` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `maintenance_id` int(10) unsigned NOT NULL,
  `file_name` varchar(120) NOT NULL,
  `original_name` varchar(190) DEFAULT NULL,
  `mime_type` varchar(60) DEFAULT NULL,
  `file_size` int(10) unsigned NOT NULL DEFAULT 0,
  `caption` varchar(190) DEFAULT NULL,
  `uploaded_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ix_mphotos_maint` (`maintenance_id`),
  CONSTRAINT `fk_mphotos_maint` FOREIGN KEY (`maintenance_id`) REFERENCES `asset_maintenance` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for asset_meter_readings
-- ----------------------------
DROP TABLE IF EXISTS `asset_meter_readings`;
CREATE TABLE `asset_meter_readings` (
  `asset_id` int(10) unsigned NOT NULL,
  `period_year` smallint(6) NOT NULL,
  `period_month` tinyint(4) NOT NULL,
  `units` decimal(15,2) NOT NULL,
  `entered_by` int(10) unsigned DEFAULT NULL,
  `entered_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`asset_id`,`period_year`,`period_month`),
  CONSTRAINT `fk_amr_asset` FOREIGN KEY (`asset_id`) REFERENCES `fixed_assets` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for asset_pm_log
-- ----------------------------
DROP TABLE IF EXISTS `asset_pm_log`;
CREATE TABLE `asset_pm_log` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `schedule_id` int(10) unsigned NOT NULL,
  `asset_id` int(10) unsigned NOT NULL,
  `task_name` varchar(160) NOT NULL,
  `due_date` date DEFAULT NULL,
  `done_date` date NOT NULL,
  `done_meter` decimal(15,2) DEFAULT NULL,
  `maintenance_id` int(10) unsigned DEFAULT NULL,
  `remarks` varchar(255) DEFAULT NULL,
  `done_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ix_pmlog_schedule` (`schedule_id`),
  KEY `ix_pmlog_asset` (`asset_id`,`done_date`),
  CONSTRAINT `fk_pmlog_asset` FOREIGN KEY (`asset_id`) REFERENCES `fixed_assets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_pmlog_schedule` FOREIGN KEY (`schedule_id`) REFERENCES `asset_pm_schedules` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for asset_pm_schedules
-- ----------------------------
DROP TABLE IF EXISTS `asset_pm_schedules`;
CREATE TABLE `asset_pm_schedules` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `asset_id` int(10) unsigned NOT NULL,
  `task_name` varchar(160) NOT NULL,
  `task_type` varchar(30) NOT NULL DEFAULT 'other',
  `interval_value` int(11) DEFAULT NULL,
  `interval_unit` varchar(10) DEFAULT NULL,
  `meter_interval` decimal(15,2) DEFAULT NULL,
  `next_due_date` date DEFAULT NULL,
  `next_due_meter` decimal(15,2) DEFAULT NULL,
  `remind_days` int(11) NOT NULL DEFAULT 14,
  `last_done_date` date DEFAULT NULL,
  `last_done_meter` decimal(15,2) DEFAULT NULL,
  `assigned_to` varchar(120) DEFAULT NULL,
  `notes` varchar(255) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ix_pm_asset` (`asset_id`),
  KEY `ix_pm_due` (`is_active`,`next_due_date`),
  CONSTRAINT `fk_pm_asset` FOREIGN KEY (`asset_id`) REFERENCES `fixed_assets` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for audit_logs
-- ----------------------------
DROP TABLE IF EXISTS `audit_logs`;
CREATE TABLE `audit_logs` (
  `LOG_ID` int(11) NOT NULL AUTO_INCREMENT,
  `USER_ID` int(11) DEFAULT NULL,
  `USERNAME` varchar(100) DEFAULT NULL,
  `ACTION_TYPE` varchar(50) DEFAULT NULL,
  `TABLE_NAME` varchar(50) DEFAULT NULL,
  `ACTION_DETAILS` varchar(4000) DEFAULT NULL,
  `IP_ADDRESS` varchar(50) DEFAULT NULL,
  `LOG_DATE` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`LOG_ID`) USING BTREE,
  KEY `idx_audit_date` (`LOG_DATE`) USING BTREE,
  KEY `idx_user_id` (`USER_ID`) USING BTREE,
  KEY `idx_action_type` (`ACTION_TYPE`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Records of audit_logs
-- ----------------------------
INSERT INTO `audit_logs` (`LOG_ID`, `USER_ID`, `USERNAME`, `ACTION_TYPE`, `TABLE_NAME`, `ACTION_DETAILS`, `IP_ADDRESS`, `LOG_DATE`) VALUES
('1210', NULL, 'Louis Vincent Tajanlangit', 'LOGIN_GOOGLE', 'USERS', 'User logged in via Google', '::1', '2026-03-16 14:15:23'),
('1211', '12', 'Louis Vincent Tajanlangit', 'ADD_LOCATION', 'LOCATIONS', 'Added new Location: Test Location (Address: General Aviation Road, Buaya, Lapu-Lapu, Central Visayas, 6015, Philippines, Lapu-Lapu, Central Visayas, ID: 14)', '::1', '2026-03-16 14:16:45'),
('1212', '12', 'Louis Vincent Tajanlangit', 'ADD_BUILDING', 'BUILDINGS', 'Added new Building: Test Building (Location: Test Location, ID: 14)', '::1', '2026-03-16 14:17:49'),
('1213', '30', 'Fermin Revalde', 'UPDATE_LOCATION', 'LOCATIONS', 'Updated Location ID 14: \'Subaspa Aloguinsan\' (Address: Lower Fatima Rosario, Aloguinsan, Cebu)', '::1', '2026-03-16 14:20:35'),
('1214', '30', 'Fermin Revalde', 'UPDATE_LOCATION', 'LOCATIONS', 'Updated Location ID 14: \'Subaspa Farm Aloguinsan\' (Address: Lower Fatima Rosario, Aloguinsan, Cebu)', '::1', '2026-03-16 14:20:54'),
('1215', '30', 'Fermin Revalde', 'UPDATE_BUILDING', 'BUILDINGS', 'Updated Building ID 14: \'Building 1\' (New Location: Subaspa Farm Aloguinsan)', '::1', '2026-03-16 14:22:08'),
('1216', '30', 'Fermin Revalde', 'ADD_BUILDING', 'BUILDINGS', 'Added new Building: Building 2 (Location: Subaspa Farm Aloguinsan, ID: 15)', '::1', '2026-03-16 14:22:29'),
('1217', '30', 'Fermin Revalde', 'ADD_BUILDING', 'BUILDINGS', 'Added new Building: Breeding Bldg 1 (Location: Subaspa Farm Aloguinsan, ID: 16)', '::1', '2026-03-16 14:22:55'),
('1218', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Pen 1 (Building: Building 1, ID: 23)', '::1', '2026-03-16 14:23:46'),
('1219', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Pen 2 (Building: Building 1, ID: 24)', '::1', '2026-03-16 14:24:07'),
('1220', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Pen 3 (Building: Building 1, ID: 25)', '::1', '2026-03-16 14:24:25'),
('1221', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Pen 4 (Building: Building 1, ID: 26)', '::1', '2026-03-16 14:25:32'),
('1222', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Pen 1 (Building: Building 2, ID: 27)', '::1', '2026-03-16 14:25:52'),
('1223', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Pen 2 (Building: Building 2, ID: 28)', '::1', '2026-03-16 14:26:06'),
('1224', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Pen 3 (Building: Building 2, ID: 29)', '::1', '2026-03-16 14:26:21'),
('1225', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Pen 4 (Building: Building 2, ID: 30)', '::1', '2026-03-16 14:26:38'),
('1226', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Pen 5 (Building: Building 2, ID: 31)', '::1', '2026-03-16 14:26:54'),
('1227', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Farrowing Pen 1 (Building: Breeding Bldg 1, ID: 32)', '::1', '2026-03-16 14:28:59'),
('1228', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Farrowing Pen 2 (Building: Breeding Bldg 1, ID: 33)', '::1', '2026-03-16 14:29:16'),
('1229', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Farrowing Pen 3 (Building: Breeding Bldg 1, ID: 34)', '::1', '2026-03-16 14:29:27'),
('1230', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Farrowing Pen 4 (Building: Breeding Bldg 1, ID: 35)', '::1', '2026-03-16 14:29:52'),
('1231', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Farrowing Pen 5 (Building: Breeding Bldg 1, ID: 36)', '::1', '2026-03-16 14:30:16'),
('1232', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Farrowing Pen 6 (Building: Breeding Bldg 1, ID: 37)', '::1', '2026-03-16 14:30:54'),
('1233', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Farrowing Pen 7 (Building: Breeding Bldg 1, ID: 38)', '::1', '2026-03-16 14:31:12'),
('1234', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Farrowing Pen 8 (Building: Breeding Bldg 1, ID: 39)', '::1', '2026-03-16 14:31:40'),
('1235', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 1 (Building: Breeding Bldg 1, ID: 40)', '::1', '2026-03-16 14:32:40'),
('1236', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 2 (Building: Breeding Bldg 1, ID: 41)', '::1', '2026-03-16 14:33:02'),
('1237', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 3 (Building: Breeding Bldg 1, ID: 42)', '::1', '2026-03-16 14:33:21'),
('1238', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 4 (Building: Breeding Bldg 1, ID: 43)', '::1', '2026-03-16 14:34:11'),
('1239', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 5 (Building: Breeding Bldg 1, ID: 44)', '::1', '2026-03-16 14:34:29'),
('1240', NULL, 'Louis Vincent P. Tajanlangit', 'LOGIN_GOOGLE', 'USERS', 'User logged in via Google', '::1', '2026-03-16 14:34:40'),
('1241', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 6 (Building: Breeding Bldg 1, ID: 45)', '::1', '2026-03-16 14:34:44'),
('1242', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 7 (Building: Breeding Bldg 1, ID: 46)', '::1', '2026-03-16 14:34:56'),
('1243', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 8 (Building: Breeding Bldg 1, ID: 47)', '::1', '2026-03-16 14:35:15'),
('1244', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 9 (Building: Breeding Bldg 1, ID: 48)', '::1', '2026-03-16 14:35:28'),
('1245', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 10 (Building: Breeding Bldg 1, ID: 49)', '::1', '2026-03-16 14:35:42'),
('1246', '4', 'Louis Vincent P. Tajanlangit', 'ADD_PEN', 'PENS', 'Added new Pen: Test Pen (Building: Building 1, ID: 50)', '::1', '2026-03-16 14:35:55'),
('1247', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 12 (Building: Breeding Bldg 1, ID: 51)', '::1', '2026-03-16 14:35:58'),
('1248', '4', 'Louis Vincent P. Tajanlangit', 'UPDATE_PEN', 'PENS', 'Updated Pen ID 50: \'Test Pen [To Delete]\' (New Building: Building 1)', '::1', '2026-03-16 14:36:09'),
('1249', '4', 'Louis Vincent P. Tajanlangit', 'HARD_DELETE_PEN', 'PENS', 'Permanently Deleted Pen: Test Pen [To Delete] (ID: 50)', '::1', '2026-03-16 14:36:15'),
('1250', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 13 (Building: Breeding Bldg 1, ID: 52)', '::1', '2026-03-16 14:36:16'),
('1251', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 14 (Building: Breeding Bldg 1, ID: 53)', '::1', '2026-03-16 14:36:28'),
('1252', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 15 (Building: Breeding Bldg 1, ID: 54)', '::1', '2026-03-16 14:36:42'),
('1253', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 16 (Building: Breeding Bldg 1, ID: 55)', '::1', '2026-03-16 14:36:56'),
('1254', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 17 (Building: Breeding Bldg 1, ID: 56)', '::1', '2026-03-16 14:37:10'),
('1255', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 18 (Building: Breeding Bldg 1, ID: 57)', '::1', '2026-03-16 14:37:22'),
('1256', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 19 (Building: Breeding Bldg 1, ID: 58)', '::1', '2026-03-16 14:37:36'),
('1257', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 20 (Building: Breeding Bldg 1, ID: 59)', '::1', '2026-03-16 14:37:50'),
('1258', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 21 (Building: Breeding Bldg 1, ID: 60)', '::1', '2026-03-16 14:38:15'),
('1259', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 22 (Building: Breeding Bldg 1, ID: 61)', '::1', '2026-03-16 14:38:28'),
('1260', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 23 (Building: Breeding Bldg 1, ID: 62)', '::1', '2026-03-16 14:38:41'),
('1261', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 24 (Building: Breeding Bldg 1, ID: 63)', '::1', '2026-03-16 14:41:53'),
('1262', '30', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 25 (Building: Breeding Bldg 1, ID: 64)', '::1', '2026-03-16 14:42:07'),
('1263', '4', 'Louis Vincent P. Tajanlangit', 'ADD_EMPLOYEE', 'EMPLOYEES', 'Added employee: Test Employee (Code: 457, Farm Manager)', '::1', '2026-03-16 14:54:57'),
('1264', '4', 'Louis Vincent P. Tajanlangit', 'EDIT_EMPLOYEE', 'EMPLOYEES', 'Updated employee ID 3: Test Employee (Code: 45743, Active)', '::1', '2026-03-16 14:55:01'),
('1265', '4', 'Louis Vincent P. Tajanlangit', 'DELETE_EMPLOYEE', 'EMPLOYEES', 'Deleted employee: Test Employee (ID: 3)', '::1', '2026-03-16 14:55:05'),
('1266', '4', 'Louis Vincent P. Tajanlangit', 'ADD_ANIMAL_TYPE', 'ANIMAL_TYPE', 'Added new Animal Type: Hog (ID: 12)', '::1', '2026-03-16 14:56:47'),
('1267', '4', 'Louis Vincent P. Tajanlangit', 'ADD_BREED', 'BREEDS', 'Added new Breed: Duroc (Type: Hog, ID: 16)', '::1', '2026-03-16 15:00:33'),
('1268', '4', 'Louis Vincent P. Tajanlangit', 'ADD_BREED', 'BREEDS', 'Added new Breed: CP - Sow (Type: Hog, ID: 17)', '::1', '2026-03-16 15:01:03'),
('1269', '4', 'Louis Vincent P. Tajanlangit', 'ADD_BREED', 'BREEDS', 'Added new Breed: CP - Boar (Type: Hog, ID: 18)', '::1', '2026-03-16 15:01:14'),
('1270', '4', 'Louis Vincent P. Tajanlangit', 'ADD_BREED', 'BREEDS', 'Added new Breed: Large White (Type: Hog, ID: 19)', '::1', '2026-03-16 15:01:38'),
('1271', '30', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPS0001, Sex: F, ID: 148 (Cost: 8500)', '::1', '2026-03-16 15:11:08'),
('1272', '30', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPB0001, Sex: M, ID: 149 (Cost: 8500)', '::1', '2026-03-16 15:13:33'),
('1273', '4', 'Louis Vincent P. Tajanlangit', 'ADD_BIRTHING_RECORD', 'SOW_BIRTHING_RECORDS', 'Recorded birthing for Sow Tag: CPS0001. Parity: 1. Born: 5 (Active: 5). Date: 2026-03-16', '::1', '2026-03-16 15:13:37'),
('1274', '4', 'Louis Vincent P. Tajanlangit', 'DELETE_ANIMAL', 'ANIMAL_RECORDS', 'Deleted Animal Record (ID: 150). Tag: CPS0001-P1-01.', '::1', '2026-03-16 15:14:20'),
('1275', '4', 'Louis Vincent P. Tajanlangit', 'DELETE_ANIMAL', 'ANIMAL_RECORDS', 'Deleted Animal Record (ID: 151). Tag: CPS0001-P1-02.', '::1', '2026-03-16 15:14:25'),
('1276', '4', 'Louis Vincent P. Tajanlangit', 'DELETE_ANIMAL', 'ANIMAL_RECORDS', 'Deleted Animal Record (ID: 153). Tag: CPS0001-P1-04.', '::1', '2026-03-16 15:14:28'),
('1277', '4', 'Louis Vincent P. Tajanlangit', 'DELETE_ANIMAL', 'ANIMAL_RECORDS', 'Deleted Animal Record (ID: 154). Tag: CPS0001-P1-05.', '::1', '2026-03-16 15:14:31'),
('1278', '4', 'Louis Vincent P. Tajanlangit', 'DELETE_ANIMAL', 'ANIMAL_RECORDS', 'Deleted Animal Record (ID: 152). Tag: CPS0001-P1-03.', '::1', '2026-03-16 15:14:34'),
('1279', '30', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPS0002, Sex: F, ID: 155 (Cost: 8500)', '::1', '2026-03-16 15:15:34'),
('1280', '30', 'Fermin Revalde', 'EDIT_BIRTHING_RECORD', 'SOW_BIRTHING_RECORDS', 'Updated Record #24 for Sow CPS0001 (Parity 1). New Data: Born=13, Active=13, Dead=0, Mummy=0.', '::1', '2026-03-16 15:32:42'),
('1281', '30', 'Fermin Revalde', 'ADD_BIRTHING_RECORD', 'SOW_BIRTHING_RECORDS', 'Recorded birthing for Sow Tag: CPS0001. Parity: 2. Born: 8 (Active: 8). Date: 2026-01-30', '::1', '2026-03-16 15:35:28'),
('1282', '30', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPS0003, Sex: F, ID: 164 (Cost: 8500)', '::1', '2026-03-16 15:57:36'),
('1283', '30', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal (ID: 164). Birth: 2025-07-12 -> 2024-07-12', '::1', '2026-03-16 16:07:03'),
('1284', '30', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPS0004, Sex: F, ID: 165 (Cost: 20000)', '::1', '2026-03-16 16:12:04'),
('1285', '4', 'Louis Vincent P. Tajanlangit', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal (ID: 161). Sex: U -> M; Dam: 148 -> ; Sire:  -> 149', '::1', '2026-03-16 16:12:05'),
('1286', '30', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPS0005, Sex: F, ID: 166 (Cost: 20000)', '::1', '2026-03-16 16:15:54'),
('1287', '30', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPS0006, Sex: F, ID: 167 (Cost: 20000)', '::1', '2026-03-16 16:26:23'),
('1288', '30', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPS0007, Sex: F, ID: 168 (Cost: 20000)', '::1', '2026-03-16 16:32:53'),
('1289', '30', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPS0008, Sex: F, ID: 169 (Cost: 20000)', '::1', '2026-03-16 16:37:30'),
('1290', '4', 'Louis Vincent P. Tajanlangit', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal (ID: 169). Birth: 2026-03-16 -> 2023-10-03', '::1', '2026-03-16 16:39:48'),
('1291', '30', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal (ID: 169). Birth: 2023-10-03 -> 2024-07-12', '::1', '2026-03-16 16:40:20'),
('1292', '30', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPS0009, Sex: F, ID: 170 (Cost: 20000)', '::1', '2026-03-16 16:52:50'),
('1293', '30', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPS0010, Sex: F, ID: 171 (Cost: 20000)', '::1', '2026-03-16 16:54:07'),
('1294', '30', 'Fermin Revalde', 'ADD_SUPPLIER', 'SUPPLIERS', 'Added new supplier: RMD Agrivet.', '::1', '2026-03-16 17:12:20'),
('1295', '30', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added new Feed Purchase: Vienovo Pre Starter (Supplier: RMD Agrivet, Qty: 15, Cost: 20550). Expiry: 2026-11-06', '::1', '2026-03-16 17:23:41'),
('1296', '4', 'Louis Vincent P. Tajanlangit', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal (ID: 162). Sex: U -> M; Dam: 148 -> ; Sire:  -> 149', '::1', '2026-03-16 17:36:34'),
('1297', '30', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 8 animals to: Subaspa Farm Aloguinsan > Building 2 > Pen 1', '::1', '2026-03-16 17:48:49'),
('1298', '30', 'Fermin Revalde', 'CONFIRM_FEED', 'ITEMS/FEEDS', 'Confirmed Feed Purchase (ID: 241): Vienovo Pre Starter (Added 375 kg to Inventory, Expiry: 2026-11-06)', '::1', '2026-03-16 17:51:36'),
('1299', '4', 'Louis Vincent P. Tajanlangit', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 162.', '::1', '2026-03-16 18:13:40'),
('1300', '30', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPS0585, Sex: F, ID: 172 (Cost: 20000)', '::1', '2026-03-16 18:28:13'),
('1301', '30', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPS1401, Sex: M, ID: 173 (Cost: 20000)', '::1', '2026-03-16 18:29:25'),
('1302', '30', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPS1402, Sex: M, ID: 174 (Cost: 20000)', '::1', '2026-03-16 18:30:08'),
('1303', '30', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0585 status: \'DRY\' -> \'SERVICE 1\' on 2025-10-10 06:30. Action: next_stage', '::1', '2026-03-16 18:31:52'),
('1304', '30', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0585 status: \'SERVICE 1\' -> \'PREGNANT\' on 2025-11-10 18:32. Action: next_stage', '::1', '2026-03-16 18:32:42'),
('1305', '30', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0585 status: \'PREGNANT\' -> \'BIRTHING\' on 2026-02-02 23:43. Action: next_stage', '::1', '2026-03-16 18:33:15'),
('1306', '30', 'Fermin Revalde', 'ADD_BIRTHING_RECORD', 'SOW_BIRTHING_RECORDS', 'Recorded birthing for Sow Tag: CPS0585. Parity: 1. Born: 13 (Active: 13). Date: 2026-02-02', '::1', '2026-03-16 18:34:30'),
('1307', '30', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0585 status: \'BIRTHING\' -> \'DRY\' on 2026-03-12 18:35. Action: next_stage', '::1', '2026-03-16 18:36:52'),
('1308', '30', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 14 animals to: Subaspa Farm Aloguinsan > Breeding Bldg 1 > Farrowing Pen 1', '::1', '2026-03-16 18:39:08'),
('1309', NULL, 'Louis Vincent Tajanlangit', 'LOGIN_GOOGLE', 'USERS', 'User logged in via Google', '::1', '2026-03-16 19:29:29');
INSERT INTO `audit_logs` (`LOG_ID`, `USER_ID`, `USERNAME`, `ACTION_TYPE`, `TABLE_NAME`, `ACTION_DETAILS`, `IP_ADDRESS`, `LOG_DATE`) VALUES
('1310', NULL, 'Louis Vincent Tajanlangit', 'LOGIN_GOOGLE', 'USERS', 'User logged in via Google', '::1', '2026-03-17 08:22:56'),
('1311', NULL, 'Fermin Revalde', 'LOGIN_GOOGLE', 'USERS', 'User logged in via Google', '::1', '2026-03-17 09:09:06'),
('1312', '30', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 2 animals to: Subaspa Farm Aloguinsan > Breeding Bldg 1 > Farrowing Pen 3', '::1', '2026-03-17 16:14:16'),
('1313', '30', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 1 animals to: Subaspa Farm Aloguinsan > Breeding Bldg 1 > Gestating Pen 3', '::1', '2026-03-17 16:15:19'),
('1314', '30', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 1 animals to: Subaspa Farm Aloguinsan > Breeding Bldg 1 > Gestating Pen 2', '::1', '2026-03-17 16:16:37'),
('1315', '30', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 1 animals to: Subaspa Farm Aloguinsan > Breeding Bldg 1 > Gestating Pen 1', '::1', '2026-03-17 16:17:40'),
('1316', '30', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 1 animals to: Subaspa Farm Aloguinsan > Breeding Bldg 1 > Farrowing Pen 5', '::1', '2026-03-17 16:21:41'),
('1317', '30', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 1 animals to: Subaspa Farm Aloguinsan > Breeding Bldg 1 > Farrowing Pen 6', '::1', '2026-03-17 16:21:57'),
('1318', '30', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 1 animals to: Subaspa Farm Aloguinsan > Breeding Bldg 1 > Gestating Pen 5', '::1', '2026-03-17 16:23:34'),
('1319', '30', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 1 animals to: Subaspa Farm Aloguinsan > Breeding Bldg 1 > Gestating Pen 7', '::1', '2026-03-17 16:25:05'),
('1320', '30', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 1 animals to: Subaspa Farm Aloguinsan > Breeding Bldg 1 > Gestating Pen 6', '::1', '2026-03-17 16:26:27'),
('1321', '30', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 1 animals to: Subaspa Farm Aloguinsan > Breeding Bldg 1 > Gestating Pen 4', '::1', '2026-03-17 16:27:36'),
('1322', '30', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 1 animals to: Subaspa Farm Aloguinsan > Breeding Bldg 1 > Gestating Pen 8', '::1', '2026-03-17 16:29:33'),
('1323', '30', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 173.', '::1', '2026-03-17 17:30:41'),
('1324', '30', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 174.', '::1', '2026-03-17 17:31:13'),
('1325', NULL, 'Fermin Revalde', 'LOGIN_GOOGLE', 'USERS', 'User logged in via Google', '::1', '2026-03-19 07:36:45'),
('1326', NULL, 'Fermin Revalde', 'LOGIN_GOOGLE', 'USERS', 'User logged in via Google', '::1', '2026-03-19 13:40:23'),
('1327', NULL, 'Fermin Revalde', 'LOGIN_GOOGLE', 'USERS', 'User logged in via Google', '112.198.195.141', '2026-03-20 15:05:52'),
('1328', '30', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CBP1400, Sex: M, ID: 188 (Cost: 20000)', '112.198.195.141', '2026-03-20 16:19:55'),
('1329', '30', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 188.', '112.198.195.141', '2026-03-20 16:22:02'),
('1330', '30', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPS1458, Sex: F, ID: 189 (Cost: 20000)', '112.198.195.141', '2026-03-20 16:28:27'),
('1331', '30', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPS6603, Sex: F, ID: 190 (Cost: 20000)', '112.198.195.141', '2026-03-20 16:29:38'),
('1332', '30', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CSP3110, Sex: F, ID: 191 (Cost: 20000)', '112.198.195.141', '2026-03-20 16:31:05'),
('1333', NULL, 'Louis Vincent P. Tajanlangit', 'LOGIN_GOOGLE', 'USERS', 'User logged in via Google', '112.198.195.141', '2026-03-20 18:05:56'),
('1334', '30', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPS6688, Sex: F, ID: 192 (Cost: 20000)', '112.198.195.141', '2026-03-20 18:20:19'),
('1335', '30', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS6688 status: \'DRY\' -> \'SERVICE 1\' on 2025-12-01 18:20. Action: next_stage', '112.198.195.141', '2026-03-20 18:22:10'),
('1336', NULL, 'Glenn Tajanlangit', 'LOGIN_GOOGLE', 'USERS', 'User logged in via Google', '222.127.189.213', '2026-03-21 20:11:41'),
('1337', NULL, 'Louis Vincent P. Tajanlangit', 'LOGIN_GOOGLE', 'USERS', 'User logged in via Google', '112.198.195.141', '2026-03-23 14:43:43'),
('1338', '2', 'Louis Vincent Tajanlangit', 'ACCESS_UPDATE', 'ACCESS_CONTROL', 'Updated User ID 2: Role set to Super Admin (4), Assigned to Location ID 1000 & permissions saved.', '112.198.195.141', '2026-03-23 18:14:57'),
('1339', '1', 'Louis Vincent Tajanlangit', 'ACCESS_UPDATE', 'ACCESS_CONTROL', 'Updated User ID 1: Role set to Super Admin (4), Assigned to Location ID 1000 & permissions saved.', '112.198.195.141', '2026-03-23 18:15:54'),
('1340', '3', 'Louis Vincent Tajanlangit', 'ACCESS_UPDATE', 'ACCESS_CONTROL', 'Updated User ID 3: Role set to Super Admin (4), Assigned to Location ID 1000 & permissions saved.', '112.198.195.141', '2026-03-23 18:16:04'),
('1341', '3', 'Fermin Revalde', 'ADD_LOCATION', 'LOCATIONS', 'Added new Location: MCV Farm (Address: Brgy Bago, Cebu, Asturias, ID: 15)', '112.198.195.141', '2026-03-23 18:26:46'),
('1342', '3', 'Fermin Revalde', 'ADD_BUILDING', 'BUILDINGS', 'Added new Building: Building 1 (Location: MCV Farm, ID: 17)', '112.198.195.141', '2026-03-23 18:28:50'),
('1343', '3', 'Fermin Revalde', 'UPDATE_LOCATION', 'LOCATIONS', 'Updated Location ID 15: \'MCV Farm Asturias\' (Address: Brgy Bago, Cebu, Asturias)', '112.198.195.141', '2026-03-24 14:20:58'),
('1344', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Pen 1 (Building: Building 1, ID: 65)', '112.198.195.141', '2026-03-24 14:26:41'),
('1345', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Pen 2 (Building: Building 1, ID: 66)', '112.198.195.141', '2026-03-24 14:27:03'),
('1346', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Pen 3 (Building: Building 1, ID: 67)', '112.198.195.141', '2026-03-24 14:27:17'),
('1347', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Pen 4 (Building: Building 1, ID: 68)', '112.198.195.141', '2026-03-24 14:27:28'),
('1348', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Pen 5 (Building: Building 1, ID: 69)', '112.198.195.141', '2026-03-24 14:27:44'),
('1349', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Pen 6 (Building: Building 1, ID: 70)', '112.198.195.141', '2026-03-24 14:27:58'),
('1350', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Pen 7 (Building: Building 1, ID: 71)', '112.198.195.141', '2026-03-24 14:28:12'),
('1351', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Pen 8 (Building: Building 1, ID: 72)', '112.198.195.141', '2026-03-24 14:30:11'),
('1352', '3', 'Fermin Revalde', 'HARD_DELETE_PEN', 'PENS', 'Permanently Deleted Pen: Gestating Pen 25 (ID: 64)', '112.198.195.141', '2026-03-24 14:30:41'),
('1353', '3', 'Fermin Revalde', 'ADD_ANIMAL_TYPE', 'ANIMAL_TYPE', 'Added new Animal Type: Piglet (ID: 13)', '112.198.195.141', '2026-03-24 15:53:38'),
('1354', '3', 'Fermin Revalde', 'ADD_ANIMAL_TYPE', 'ANIMAL_TYPE', 'Added new Animal Type: CP Gilt (ID: 14)', '112.198.195.141', '2026-03-24 15:55:14'),
('1355', '3', 'Fermin Revalde', 'ADD_ANIMAL_TYPE', 'ANIMAL_TYPE', 'Added new Animal Type: Weaner (ID: 15)', '112.198.195.141', '2026-03-24 15:55:30'),
('1356', '3', 'Fermin Revalde', 'BATCH_EDIT_TAGS', 'ANIMAL_RECORDS', 'Batch Tag Update (13 animals). Changes: ID 175: \'CPS0585-P1-01\' -> \'CPS0585-P1-01-B7\' | ID 176: \'CPS0585-P1-02\' -> \'CPS0585-P1-02-B7\' | ID 177: \'CPS0585-P1-03\' -> \'CPS0585-P1-03-B7\' | ID 178: \'CPS0585-P1-04\' -> \'CPS0585-P1-04-B7\' | ID 179: \'CPS0585-P1-05\' -> \'CPS0585-P1-05-B7\' | ID 180: \'CPS0585-P1-06\' -> \'CPS0585-P1-06-B7\' | ID 181: \'CPS0585-P1-07\' -> \'CPS0585-P1-07-B7\' | ID 182: \'CPS0585-P1-08\' -> \'CPS0585-P1-08-B7\' | ID 183: \'CPS0585-P1-09\' -> \'CPS0585-P1-09-B7\' | ID 184: \'CPS0585-P1-10\' -> \'CPS0585-P1-10-B7\' | ID 185: \'CPS0585-P1-11\' -> \'CPS0585-P1-11-B7\' | ID 186: \'CPS0585-P1-12\' -> \'CPS0585-P1-12-B7\' | ID 187: \'CPS0585-P1-13\' -> \'CPS0585-P1-13-B7\'', '112.198.195.141', '2026-03-24 18:12:02'),
('1357', '3', 'Fermin Revalde', 'BATCH_EDIT_TAGS', 'ANIMAL_RECORDS', 'Batch Tag Update (8 animals). Changes: ID 156: \'CPS0001-P2-01\' -> \'CPS0001-P2-01-B6\' | ID 157: \'CPS0001-P2-02\' -> \'CPS0001-P2-02-B6\' | ID 158: \'CPS0001-P2-03\' -> \'CPS0001-P2-03-B6\' | ID 159: \'CPS0001-P2-04\' -> \'CPS0001-P2-04-B6\' | ID 160: \'CPS0001-P2-05\' -> \'CPS0001-P2-05-B6\' | ID 161: \'CPS0001-P2-06\' -> \'CPS0001-P2-06-B6\' | ID 162: \'CPS0001-P2-07\' -> \'CPS0001-P2-07-B6\' | ID 163: \'CPS0001-P2-08\' -> \'CPS0001-P2-08-B6\'', '112.198.195.141', '2026-03-24 18:18:12'),
('1358', '1', 'Glenn Revalde Tajanlangit', 'ADD_LOCATION', 'LOCATIONS', 'Added new Location: delete_location (Address: Marigondon, Lapu-Lapu, Central Visayas, 6015, Philippines, Lapu-Lapu, Central Visayas, ID: 16)', '112.198.195.141', '2026-03-25 14:48:07'),
('1359', '1', 'Glenn Revalde Tajanlangit', 'HARD_DELETE_LOCATION', 'LOCATIONS', 'Permanently Deleted Location: delete_location (ID: 16)', '112.198.195.141', '2026-03-25 14:48:13'),
('1360', '1', 'Glenn Revalde Tajanlangit', 'ADD_LOCATION', 'LOCATIONS', 'Added new Location: delete_location (Address: Buagsong, Cordova, Cebu, Central Visayas, 6017, Philippines, Cordova, Cebu, ID: 17)', '112.198.195.141', '2026-03-25 14:48:31'),
('1361', '1', 'Glenn Revalde Tajanlangit', 'ADD_BUILDING', 'BUILDINGS', 'Added new Building: delete_building (Location: delete_location, ID: 18)', '112.198.195.141', '2026-03-25 14:49:00'),
('1362', '1', 'Glenn Revalde Tajanlangit', 'ADD_PEN', 'PENS', 'Added new Pen: delete_pen (Building: delete_building, ID: 73)', '112.198.195.141', '2026-03-25 14:49:33'),
('1363', '1', 'Glenn Revalde Tajanlangit', 'HARD_DELETE_PEN', 'PENS', 'Permanently Deleted Pen: delete_pen (ID: 73)', '112.198.195.141', '2026-03-25 14:49:57'),
('1364', '1', 'Glenn Revalde Tajanlangit', 'HARD_DELETE_BUILDING', 'BUILDINGS', 'Permanently Deleted Building: delete_building (ID: 18)', '112.198.195.141', '2026-03-25 14:50:11'),
('1365', '1', 'Glenn Revalde Tajanlangit', 'HARD_DELETE_LOCATION', 'LOCATIONS', 'Permanently Deleted Location: delete_location (ID: 17)', '112.198.195.141', '2026-03-25 14:50:19'),
('1366', '3', 'Fermin Revalde', 'ADD_SUPPLIER', 'SUPPLIERS', 'Added new supplier: MCV Farm.', '112.198.195.141', '2026-03-25 14:57:39'),
('1367', '3', 'Fermin Revalde', 'ADD_SUPPLIER', 'SUPPLIERS', 'Added new supplier: Pacifica Agrivet Asturias.', '112.198.195.141', '2026-03-25 14:58:13'),
('1368', '1', 'Glenn Revalde Tajanlangit', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: 14A-1 (Supplier: MCV Farm, Cost: 3500). New ID: 242', '112.198.195.141', '2026-03-25 15:02:44'),
('1369', '1', 'Glenn Revalde Tajanlangit', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: 14A-1 (ID: 242). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 15:02:55'),
('1370', '3', 'Fermin Revalde', 'ADD_BREED', 'BREEDS', 'Added new Breed: PIC (Type: Piglet, ID: 20)', '112.198.195.141', '2026-03-25 15:05:07'),
('1371', '1', 'Glenn Revalde Tajanlangit', 'EDIT_BREED', 'BREEDS', 'Updated Breed (ID: 20). Type: \'Piglet\' -> \'Hog\'', '112.198.195.141', '2026-03-25 15:10:08'),
('1372', '1', 'Glenn Revalde Tajanlangit', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: 14A-1, Sex: M, ID: 193 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 15:22:23'),
('1373', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: 14A-2 (Supplier: MCV Farm, Cost: 3500). New ID: 243', '112.198.195.141', '2026-03-25 15:24:31'),
('1374', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: 14A-2 (ID: 243). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 15:24:40'),
('1375', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: 14A-2, Sex: M, ID: 194 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 15:26:05'),
('1376', '1', 'Glenn Revalde Tajanlangit', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: 14A-3 (Supplier: MCV Farm, Cost: 3500). New ID: 244', '112.198.195.141', '2026-03-25 15:28:19'),
('1377', '1', 'Glenn Revalde Tajanlangit', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: 14A-4 (Supplier: MCV Farm, Cost: 3500). New ID: 245', '112.198.195.141', '2026-03-25 15:28:19'),
('1378', '1', 'Glenn Revalde Tajanlangit', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: 14A-5 (Supplier: MCV Farm, Cost: 3500). New ID: 246', '112.198.195.141', '2026-03-25 15:28:19'),
('1379', '1', 'Glenn Revalde Tajanlangit', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: 14A-6 (Supplier: MCV Farm, Cost: 3500). New ID: 247', '112.198.195.141', '2026-03-25 15:28:19'),
('1380', '1', 'Glenn Revalde Tajanlangit', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: 14A-7 (Supplier: MCV Farm, Cost: 3500). New ID: 248', '112.198.195.141', '2026-03-25 15:28:19'),
('1381', '1', 'Glenn Revalde Tajanlangit', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: 14A-8 (Supplier: MCV Farm, Cost: 3500). New ID: 249', '112.198.195.141', '2026-03-25 15:28:19'),
('1382', '1', 'Glenn Revalde Tajanlangit', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: 14A-9 (Supplier: MCV Farm, Cost: 3500). New ID: 250', '112.198.195.141', '2026-03-25 15:28:19'),
('1383', '1', 'Glenn Revalde Tajanlangit', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: 14A-10 (Supplier: MCV Farm, Cost: 3500). New ID: 251', '112.198.195.141', '2026-03-25 15:28:19'),
('1384', '1', 'Glenn Revalde Tajanlangit', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: 14A-11 (Supplier: MCV Farm, Cost: 3500). New ID: 252', '112.198.195.141', '2026-03-25 15:28:19'),
('1385', '1', 'Glenn Revalde Tajanlangit', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: 14A-12 (Supplier: MCV Farm, Cost: 3500). New ID: 253', '112.198.195.141', '2026-03-25 15:28:19'),
('1386', '1', 'Glenn Revalde Tajanlangit', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: 14A-13 (Supplier: MCV Farm, Cost: 3500). New ID: 254', '112.198.195.141', '2026-03-25 15:28:19'),
('1387', '1', 'Glenn Revalde Tajanlangit', 'BULK_CONFIRM_ANIMAL', 'ITEMS', 'Bulk confirmed 11 pending animal purchase records.', '112.198.195.141', '2026-03-25 15:28:24'),
('1388', '1', 'Glenn Revalde Tajanlangit', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: 14A-3, Sex: M, ID: 195 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 15:28:57'),
('1389', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: 14A-4, Sex: M, ID: 196 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 15:30:35'),
('1390', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: 14A-5, Sex: M, ID: 197 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 15:31:37'),
('1391', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: 14A-6, Sex: M, ID: 198 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 15:32:14'),
('1392', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: 14A-7, Sex: M, ID: 199 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 15:33:05'),
('1393', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: 14A-8, Sex: M, ID: 200 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 15:33:33'),
('1394', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: 14A-9, Sex: M, ID: 201 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 15:34:25'),
('1395', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: 14A-10, Sex: F, ID: 202 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 15:35:17'),
('1396', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: 14A-11, Sex: F, ID: 203 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 15:36:47'),
('1397', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 199.', '112.198.195.141', '2026-03-25 15:37:11'),
('1398', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 198.', '112.198.195.141', '2026-03-25 15:37:19'),
('1399', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 197.', '112.198.195.141', '2026-03-25 15:37:34'),
('1400', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 196.', '112.198.195.141', '2026-03-25 15:37:41'),
('1401', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 195.', '112.198.195.141', '2026-03-25 15:37:51'),
('1402', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: 14A-12, Sex: M, ID: 204 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 15:38:13'),
('1403', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: 14A-13, Sex: M, ID: 205 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 15:38:37'),
('1404', '3', 'Fermin Revalde', 'BULK_BIO_UPDATE', 'ANIMAL_RECORDS', 'Updated biological info (Type, Breed, Sex, DOB) & re-classified 13 animals.', '112.198.195.141', '2026-03-25 15:42:31'),
('1405', '3', 'Fermin Revalde', 'BULK_BIO_UPDATE', 'ANIMAL_RECORDS', 'Updated biological info (Type, Breed, Sex, DOB) & re-classified 13 animals.', '112.198.195.141', '2026-03-25 15:42:35'),
('1406', '1', 'Glenn Revalde Tajanlangit', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 17-1 (Supplier: MCV Farm, Cost: 3500). New ID: 255', '112.198.195.141', '2026-03-25 15:57:31'),
('1407', '1', 'Glenn Revalde Tajanlangit', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 17-2 (Supplier: MCV Farm, Cost: 3500). New ID: 256', '112.198.195.141', '2026-03-25 15:57:31'),
('1408', '1', 'Glenn Revalde Tajanlangit', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 17-3 (Supplier: MCV Farm, Cost: 3500). New ID: 257', '112.198.195.141', '2026-03-25 15:57:31'),
('1409', '1', 'Glenn Revalde Tajanlangit', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 17-4 (Supplier: MCV Farm, Cost: 3500). New ID: 258', '112.198.195.141', '2026-03-25 15:57:31');
INSERT INTO `audit_logs` (`LOG_ID`, `USER_ID`, `USERNAME`, `ACTION_TYPE`, `TABLE_NAME`, `ACTION_DETAILS`, `IP_ADDRESS`, `LOG_DATE`) VALUES
('1410', '1', 'Glenn Revalde Tajanlangit', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 17-5 (Supplier: MCV Farm, Cost: 3500). New ID: 259', '112.198.195.141', '2026-03-25 15:57:31'),
('1411', '1', 'Glenn Revalde Tajanlangit', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 17-6 (Supplier: MCV Farm, Cost: 3500). New ID: 260', '112.198.195.141', '2026-03-25 15:57:31'),
('1412', '1', 'Glenn Revalde Tajanlangit', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 17-7 (Supplier: MCV Farm, Cost: 3500). New ID: 261', '112.198.195.141', '2026-03-25 15:57:31'),
('1413', '1', 'Glenn Revalde Tajanlangit', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 17-8 (Supplier: MCV Farm, Cost: 3500). New ID: 262', '112.198.195.141', '2026-03-25 15:57:31'),
('1414', '1', 'Glenn Revalde Tajanlangit', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 17-9 (Supplier: MCV Farm, Cost: 3500). New ID: 263', '112.198.195.141', '2026-03-25 15:57:31'),
('1415', '1', 'Glenn Revalde Tajanlangit', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 17-10 (Supplier: MCV Farm, Cost: 3500). New ID: 264', '112.198.195.141', '2026-03-25 15:57:31'),
('1416', '1', 'Glenn Revalde Tajanlangit', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 17-11 (Supplier: MCV Farm, Cost: 3500). New ID: 265', '112.198.195.141', '2026-03-25 15:57:31'),
('1417', '1', 'Glenn Revalde Tajanlangit', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 17-12 (Supplier: MCV Farm, Cost: 3500). New ID: 266', '112.198.195.141', '2026-03-25 15:57:31'),
('1418', '1', 'Glenn Revalde Tajanlangit', 'BULK_CONFIRM_ANIMAL', 'ITEMS', 'Bulk confirmed 12 pending animal purchase records.', '112.198.195.141', '2026-03-25 15:57:42'),
('1419', '1', 'Glenn Revalde Tajanlangit', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 17-2, Sex: M, ID: 206 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:00:32'),
('1420', '1', 'Glenn Revalde Tajanlangit', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 17-4, Sex: M, ID: 207 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:00:32'),
('1421', '1', 'Glenn Revalde Tajanlangit', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 17-3, Sex: M, ID: 208 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:00:32'),
('1422', '1', 'Glenn Revalde Tajanlangit', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 17-5, Sex: M, ID: 209 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:00:32'),
('1423', '1', 'Glenn Revalde Tajanlangit', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 17-6, Sex: M, ID: 210 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:00:32'),
('1424', '1', 'Glenn Revalde Tajanlangit', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 17-7, Sex: M, ID: 211 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:00:32'),
('1425', '1', 'Glenn Revalde Tajanlangit', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 17-8, Sex: M, ID: 212 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:00:32'),
('1426', '1', 'Glenn Revalde Tajanlangit', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 17-9, Sex: M, ID: 213 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:00:32'),
('1427', '1', 'Glenn Revalde Tajanlangit', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 17-10, Sex: M, ID: 214 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:00:33'),
('1428', '1', 'Glenn Revalde Tajanlangit', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 17-11, Sex: M, ID: 215 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:00:33'),
('1429', '1', 'Glenn Revalde Tajanlangit', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 17-12, Sex: M, ID: 216 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:00:33'),
('1430', '1', 'Glenn Revalde Tajanlangit', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 17-1, Sex: M, ID: 217 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:00:33'),
('1431', '1', 'Glenn Revalde Tajanlangit', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 12 animals to: MCV Farm Asturias > Building 1 > Pen 4', '112.198.195.141', '2026-03-25 16:01:35'),
('1432', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-1 (Supplier: MCV Farm, Cost: 3500). New ID: 267', '112.198.195.141', '2026-03-25 16:03:55'),
('1433', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-2 (Supplier: MCV Farm, Cost: 3500). New ID: 268', '112.198.195.141', '2026-03-25 16:03:55'),
('1434', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-3 (Supplier: MCV Farm, Cost: 3500). New ID: 269', '112.198.195.141', '2026-03-25 16:03:55'),
('1435', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-4 (Supplier: MCV Farm, Cost: 3500). New ID: 270', '112.198.195.141', '2026-03-25 16:03:55'),
('1436', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-5 (Supplier: MCV Farm, Cost: 3500). New ID: 271', '112.198.195.141', '2026-03-25 16:03:55'),
('1437', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-6 (Supplier: MCV Farm, Cost: 3500). New ID: 272', '112.198.195.141', '2026-03-25 16:03:55'),
('1438', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-7 (Supplier: MCV Farm, Cost: 3500). New ID: 273', '112.198.195.141', '2026-03-25 16:03:55'),
('1439', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-8 (Supplier: MCV Farm, Cost: 3500). New ID: 274', '112.198.195.141', '2026-03-25 16:03:55'),
('1440', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-9 (Supplier: MCV Farm, Cost: 3500). New ID: 275', '112.198.195.141', '2026-03-25 16:03:55'),
('1441', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-10 (Supplier: MCV Farm, Cost: 3500). New ID: 276', '112.198.195.141', '2026-03-25 16:03:55'),
('1442', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-11 (Supplier: MCV Farm, Cost: 3500). New ID: 277', '112.198.195.141', '2026-03-25 16:03:55'),
('1443', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-12 (Supplier: MCV Farm, Cost: 3500). New ID: 278', '112.198.195.141', '2026-03-25 16:03:55'),
('1444', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-13 (Supplier: MCV Farm, Cost: 3500). New ID: 279', '112.198.195.141', '2026-03-25 16:03:55'),
('1445', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-14 (Supplier: MCV Farm, Cost: 3500). New ID: 280', '112.198.195.141', '2026-03-25 16:03:55'),
('1446', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-15 (Supplier: MCV Farm, Cost: 3500). New ID: 281', '112.198.195.141', '2026-03-25 16:03:55'),
('1447', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-16 (Supplier: MCV Farm, Cost: 3500). New ID: 282', '112.198.195.141', '2026-03-25 16:03:55'),
('1448', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-17 (Supplier: MCV Farm, Cost: 3500). New ID: 283', '112.198.195.141', '2026-03-25 16:03:55'),
('1449', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-18 (Supplier: MCV Farm, Cost: 3500). New ID: 284', '112.198.195.141', '2026-03-25 16:03:55'),
('1450', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-19 (Supplier: MCV Farm, Cost: 3500). New ID: 285', '112.198.195.141', '2026-03-25 16:03:55'),
('1451', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-20 (Supplier: MCV Farm, Cost: 3500). New ID: 286', '112.198.195.141', '2026-03-25 16:03:55'),
('1452', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-21 (Supplier: MCV Farm, Cost: 3500). New ID: 287', '112.198.195.141', '2026-03-25 16:03:55'),
('1453', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-22 (Supplier: MCV Farm, Cost: 3500). New ID: 288', '112.198.195.141', '2026-03-25 16:03:55'),
('1454', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-23 (Supplier: MCV Farm, Cost: 3500). New ID: 289', '112.198.195.141', '2026-03-25 16:03:55'),
('1455', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-24 (Supplier: MCV Farm, Cost: 3500). New ID: 290', '112.198.195.141', '2026-03-25 16:03:55'),
('1456', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-25 (Supplier: MCV Farm, Cost: 3500). New ID: 291', '112.198.195.141', '2026-03-25 16:03:55'),
('1457', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-26 (Supplier: MCV Farm, Cost: 3500). New ID: 292', '112.198.195.141', '2026-03-25 16:03:55'),
('1458', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-27 (Supplier: MCV Farm, Cost: 3500). New ID: 293', '112.198.195.141', '2026-03-25 16:03:55'),
('1459', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-28 (Supplier: MCV Farm, Cost: 3500). New ID: 294', '112.198.195.141', '2026-03-25 16:03:55'),
('1460', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-29 (Supplier: MCV Farm, Cost: 3500). New ID: 295', '112.198.195.141', '2026-03-25 16:03:55'),
('1461', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-30 (Supplier: MCV Farm, Cost: 3500). New ID: 296', '112.198.195.141', '2026-03-25 16:03:55'),
('1462', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-31 (Supplier: MCV Farm, Cost: 3500). New ID: 297', '112.198.195.141', '2026-03-25 16:03:55'),
('1463', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-32 (Supplier: MCV Farm, Cost: 3500). New ID: 298', '112.198.195.141', '2026-03-25 16:03:55'),
('1464', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-33 (Supplier: MCV Farm, Cost: 3500). New ID: 299', '112.198.195.141', '2026-03-25 16:03:55'),
('1465', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-34 (Supplier: MCV Farm, Cost: 3500). New ID: 300', '112.198.195.141', '2026-03-25 16:03:55'),
('1466', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-35 (Supplier: MCV Farm, Cost: 3500). New ID: 301', '112.198.195.141', '2026-03-25 16:03:55'),
('1467', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-36 (Supplier: MCV Farm, Cost: 3500). New ID: 302', '112.198.195.141', '2026-03-25 16:03:55'),
('1468', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-37 (Supplier: MCV Farm, Cost: 3500). New ID: 303', '112.198.195.141', '2026-03-25 16:03:55'),
('1469', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-38 (Supplier: MCV Farm, Cost: 3500). New ID: 304', '112.198.195.141', '2026-03-25 16:03:55'),
('1470', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-39 (Supplier: MCV Farm, Cost: 3500). New ID: 305', '112.198.195.141', '2026-03-25 16:03:55'),
('1471', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-40 (Supplier: MCV Farm, Cost: 3500). New ID: 306', '112.198.195.141', '2026-03-25 16:03:55'),
('1472', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-41 (Supplier: MCV Farm, Cost: 3500). New ID: 307', '112.198.195.141', '2026-03-25 16:03:55'),
('1473', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-42 (Supplier: MCV Farm, Cost: 3500). New ID: 308', '112.198.195.141', '2026-03-25 16:03:55'),
('1474', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-43 (Supplier: MCV Farm, Cost: 3500). New ID: 309', '112.198.195.141', '2026-03-25 16:03:55'),
('1475', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-44 (Supplier: MCV Farm, Cost: 3500). New ID: 310', '112.198.195.141', '2026-03-25 16:03:55'),
('1476', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-45 (Supplier: MCV Farm, Cost: 3500). New ID: 311', '112.198.195.141', '2026-03-25 16:03:55'),
('1477', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-46 (Supplier: MCV Farm, Cost: 3500). New ID: 312', '112.198.195.141', '2026-03-25 16:03:55'),
('1478', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-47 (Supplier: MCV Farm, Cost: 3500). New ID: 313', '112.198.195.141', '2026-03-25 16:03:55'),
('1479', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-48 (Supplier: MCV Farm, Cost: 3500). New ID: 314', '112.198.195.141', '2026-03-25 16:03:55'),
('1480', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-49 (Supplier: MCV Farm, Cost: 3500). New ID: 315', '112.198.195.141', '2026-03-25 16:03:55'),
('1481', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14B-50 (Supplier: MCV Farm, Cost: 3500). New ID: 316', '112.198.195.141', '2026-03-25 16:03:55'),
('1482', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-1 (ID: 267). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:05:21'),
('1483', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-2 (ID: 268). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:05:25'),
('1484', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-3 (ID: 269). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:05:28'),
('1485', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-4 (ID: 270). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:05:34'),
('1486', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-5 (ID: 271). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:05:41'),
('1487', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-6 (ID: 272). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:05:46'),
('1488', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-7 (ID: 273). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:05:49'),
('1489', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-8 (ID: 274). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:05:52'),
('1490', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-9 (ID: 275). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:05:56'),
('1491', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-10 (ID: 276). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:06:00'),
('1492', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-11 (ID: 277). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:06:04'),
('1493', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-12 (ID: 278). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:06:08'),
('1494', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-13 (ID: 279). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:06:11'),
('1495', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-14 (ID: 280). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:06:14'),
('1496', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-15 (ID: 281). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:06:18'),
('1497', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-16 (ID: 282). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:06:21'),
('1498', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-17 (ID: 283). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:06:24'),
('1499', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-18 (ID: 284). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:06:27'),
('1500', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-19 (ID: 285). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:06:31'),
('1501', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-20 (ID: 286). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:06:35'),
('1502', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-21 (ID: 287). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:06:38'),
('1503', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-22 (ID: 288). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:06:42'),
('1504', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-23 (ID: 289). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:06:49'),
('1505', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-24 (ID: 290). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:06:52'),
('1506', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-25 (ID: 291). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:06:56'),
('1507', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-26 (ID: 292). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:06:59'),
('1508', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-27 (ID: 293). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:07:02'),
('1509', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-28 (ID: 294). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:07:06');
INSERT INTO `audit_logs` (`LOG_ID`, `USER_ID`, `USERNAME`, `ACTION_TYPE`, `TABLE_NAME`, `ACTION_DETAILS`, `IP_ADDRESS`, `LOG_DATE`) VALUES
('1510', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-29 (ID: 295). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:07:10'),
('1511', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-30 (ID: 296). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:07:12'),
('1512', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-31 (ID: 297). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:07:15'),
('1513', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-32 (ID: 298). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:07:18'),
('1514', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-33 (ID: 299). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:07:22'),
('1515', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-34 (ID: 300). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:07:27'),
('1516', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-35 (ID: 301). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:07:31'),
('1517', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-36 (ID: 302). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:07:34'),
('1518', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-37 (ID: 303). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:07:38'),
('1519', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-38 (ID: 304). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:07:42'),
('1520', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-39 (ID: 305). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:07:47'),
('1521', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-40 (ID: 306). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:07:50'),
('1522', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-41 (ID: 307). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:07:53'),
('1523', '3', 'Fermin Revalde', 'CONFIRM_ANIMAL', 'ITEMS', 'Confirmed Animal Purchase: Batch 14B-42 (ID: 308). Status updated to Confirmed.', '112.198.195.141', '2026-03-25 16:07:56'),
('1524', '3', 'Fermin Revalde', 'BULK_CONFIRM_ANIMAL', 'ITEMS', 'Bulk confirmed 8 pending animal purchase records.', '112.198.195.141', '2026-03-25 16:08:09'),
('1525', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-1, Sex: M, ID: 218 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:01'),
('1526', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-2, Sex: M, ID: 219 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:01'),
('1527', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-3, Sex: M, ID: 220 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:01'),
('1528', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-5, Sex: M, ID: 221 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:01'),
('1529', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-4, Sex: M, ID: 222 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:01'),
('1530', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-6, Sex: M, ID: 223 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:01'),
('1531', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-7, Sex: M, ID: 224 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:02'),
('1532', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-8, Sex: M, ID: 225 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:02'),
('1533', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-9, Sex: M, ID: 226 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:02'),
('1534', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-10, Sex: M, ID: 227 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:02'),
('1535', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-11, Sex: M, ID: 228 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:02'),
('1536', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-12, Sex: M, ID: 229 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:02'),
('1537', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-13, Sex: M, ID: 230 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:02'),
('1538', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-14, Sex: M, ID: 231 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:02'),
('1539', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-15, Sex: M, ID: 232 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:02'),
('1540', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-16, Sex: M, ID: 233 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:02'),
('1541', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-17, Sex: M, ID: 234 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:02'),
('1542', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-18, Sex: M, ID: 235 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:03'),
('1543', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-19, Sex: M, ID: 236 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:03'),
('1544', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-20, Sex: M, ID: 237 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:03'),
('1545', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-21, Sex: M, ID: 238 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:03'),
('1546', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-22, Sex: M, ID: 239 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:03'),
('1547', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-23, Sex: M, ID: 240 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:03'),
('1548', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-24, Sex: M, ID: 241 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:03'),
('1549', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-25, Sex: M, ID: 242 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:03'),
('1550', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-26, Sex: M, ID: 243 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:03'),
('1551', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-27, Sex: M, ID: 244 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:03'),
('1552', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-28, Sex: M, ID: 245 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:03'),
('1553', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-29, Sex: M, ID: 246 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:03'),
('1554', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-30, Sex: M, ID: 247 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:04'),
('1555', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-31, Sex: M, ID: 248 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:04'),
('1556', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-32, Sex: M, ID: 249 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:04'),
('1557', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-33, Sex: M, ID: 250 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:04'),
('1558', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-34, Sex: M, ID: 251 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:04'),
('1559', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-35, Sex: M, ID: 252 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:04'),
('1560', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-36, Sex: M, ID: 253 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:04'),
('1561', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-37, Sex: M, ID: 254 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:04'),
('1562', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-38, Sex: M, ID: 255 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:04'),
('1563', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-39, Sex: M, ID: 256 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:04'),
('1564', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-40, Sex: M, ID: 257 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:04'),
('1565', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-41, Sex: M, ID: 258 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:04'),
('1566', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-42, Sex: M, ID: 259 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:05'),
('1567', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-43, Sex: M, ID: 260 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:05'),
('1568', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-44, Sex: M, ID: 261 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:05'),
('1569', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-45, Sex: M, ID: 262 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:05'),
('1570', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-46, Sex: M, ID: 263 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:05'),
('1571', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-47, Sex: M, ID: 264 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:05'),
('1572', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-48, Sex: M, ID: 265 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:05'),
('1573', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-49, Sex: M, ID: 266 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:05'),
('1574', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14B-50, Sex: M, ID: 267 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:12:05'),
('1575', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-1 (Supplier: MCV Farm, Cost: 3500). New ID: 317', '112.198.195.141', '2026-03-25 16:29:08'),
('1576', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-2 (Supplier: MCV Farm, Cost: 3500). New ID: 318', '112.198.195.141', '2026-03-25 16:29:08'),
('1577', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-3 (Supplier: MCV Farm, Cost: 3500). New ID: 319', '112.198.195.141', '2026-03-25 16:29:08'),
('1578', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-4 (Supplier: MCV Farm, Cost: 3500). New ID: 320', '112.198.195.141', '2026-03-25 16:29:08'),
('1579', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-5 (Supplier: MCV Farm, Cost: 3500). New ID: 321', '112.198.195.141', '2026-03-25 16:29:08'),
('1580', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-6 (Supplier: MCV Farm, Cost: 3500). New ID: 322', '112.198.195.141', '2026-03-25 16:29:08'),
('1581', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-7 (Supplier: MCV Farm, Cost: 3500). New ID: 323', '112.198.195.141', '2026-03-25 16:29:08'),
('1582', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-8 (Supplier: MCV Farm, Cost: 3500). New ID: 324', '112.198.195.141', '2026-03-25 16:29:08'),
('1583', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-9 (Supplier: MCV Farm, Cost: 3500). New ID: 325', '112.198.195.141', '2026-03-25 16:29:08'),
('1584', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-10 (Supplier: MCV Farm, Cost: 3500). New ID: 326', '112.198.195.141', '2026-03-25 16:29:08'),
('1585', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-11 (Supplier: MCV Farm, Cost: 3500). New ID: 327', '112.198.195.141', '2026-03-25 16:29:08'),
('1586', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-12 (Supplier: MCV Farm, Cost: 3500). New ID: 328', '112.198.195.141', '2026-03-25 16:29:08'),
('1587', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-13 (Supplier: MCV Farm, Cost: 3500). New ID: 329', '112.198.195.141', '2026-03-25 16:29:08'),
('1588', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-14 (Supplier: MCV Farm, Cost: 3500). New ID: 330', '112.198.195.141', '2026-03-25 16:29:08'),
('1589', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-15 (Supplier: MCV Farm, Cost: 3500). New ID: 331', '112.198.195.141', '2026-03-25 16:29:08'),
('1590', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-16 (Supplier: MCV Farm, Cost: 3500). New ID: 332', '112.198.195.141', '2026-03-25 16:29:08'),
('1591', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-17 (Supplier: MCV Farm, Cost: 3500). New ID: 333', '112.198.195.141', '2026-03-25 16:29:08'),
('1592', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-18 (Supplier: MCV Farm, Cost: 3500). New ID: 334', '112.198.195.141', '2026-03-25 16:29:08'),
('1593', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-19 (Supplier: MCV Farm, Cost: 3500). New ID: 335', '112.198.195.141', '2026-03-25 16:29:08'),
('1594', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-20 (Supplier: MCV Farm, Cost: 3500). New ID: 336', '112.198.195.141', '2026-03-25 16:29:08'),
('1595', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-21 (Supplier: MCV Farm, Cost: 3500). New ID: 337', '112.198.195.141', '2026-03-25 16:29:08'),
('1596', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-22 (Supplier: MCV Farm, Cost: 3500). New ID: 338', '112.198.195.141', '2026-03-25 16:29:08'),
('1597', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-23 (Supplier: MCV Farm, Cost: 3500). New ID: 339', '112.198.195.141', '2026-03-25 16:29:08'),
('1598', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-24 (Supplier: MCV Farm, Cost: 3500). New ID: 340', '112.198.195.141', '2026-03-25 16:29:08'),
('1599', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-25 (Supplier: MCV Farm, Cost: 3500). New ID: 341', '112.198.195.141', '2026-03-25 16:29:08'),
('1600', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-26 (Supplier: MCV Farm, Cost: 3500). New ID: 342', '112.198.195.141', '2026-03-25 16:29:08'),
('1601', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-27 (Supplier: MCV Farm, Cost: 3500). New ID: 343', '112.198.195.141', '2026-03-25 16:29:08'),
('1602', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-28 (Supplier: MCV Farm, Cost: 3500). New ID: 344', '112.198.195.141', '2026-03-25 16:29:08'),
('1603', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-29 (Supplier: MCV Farm, Cost: 3500). New ID: 345', '112.198.195.141', '2026-03-25 16:29:08'),
('1604', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-30 (Supplier: MCV Farm, Cost: 3500). New ID: 346', '112.198.195.141', '2026-03-25 16:29:08'),
('1605', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-31 (Supplier: MCV Farm, Cost: 3500). New ID: 347', '112.198.195.141', '2026-03-25 16:29:08'),
('1606', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-32 (Supplier: MCV Farm, Cost: 3500). New ID: 348', '112.198.195.141', '2026-03-25 16:29:08'),
('1607', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-33 (Supplier: MCV Farm, Cost: 3500). New ID: 349', '112.198.195.141', '2026-03-25 16:29:08'),
('1608', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-34 (Supplier: MCV Farm, Cost: 3500). New ID: 350', '112.198.195.141', '2026-03-25 16:29:08'),
('1609', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-35 (Supplier: MCV Farm, Cost: 3500). New ID: 351', '112.198.195.141', '2026-03-25 16:29:08');
INSERT INTO `audit_logs` (`LOG_ID`, `USER_ID`, `USERNAME`, `ACTION_TYPE`, `TABLE_NAME`, `ACTION_DETAILS`, `IP_ADDRESS`, `LOG_DATE`) VALUES
('1610', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 14C-36 (Supplier: MCV Farm, Cost: 3500). New ID: 352', '112.198.195.141', '2026-03-25 16:29:08'),
('1611', '3', 'Fermin Revalde', 'BULK_CONFIRM_ANIMAL', 'ITEMS', 'Bulk confirmed 36 pending animal purchase records.', '112.198.195.141', '2026-03-25 16:29:32'),
('1612', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-1, Sex: M, ID: 268 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:29'),
('1613', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-2, Sex: F, ID: 269 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:29'),
('1614', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-3, Sex: M, ID: 270 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:29'),
('1615', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-4, Sex: M, ID: 271 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:29'),
('1616', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-5, Sex: M, ID: 272 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:29'),
('1617', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-6, Sex: M, ID: 273 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:29'),
('1618', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-7, Sex: F, ID: 274 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:29'),
('1619', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-8, Sex: F, ID: 275 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:29'),
('1620', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-9, Sex: M, ID: 276 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:29'),
('1621', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-10, Sex: M, ID: 277 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:29'),
('1622', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-11, Sex: M, ID: 278 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:30'),
('1623', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-12, Sex: M, ID: 279 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:30'),
('1624', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-13, Sex: M, ID: 280 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:30'),
('1625', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-14, Sex: M, ID: 281 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:30'),
('1626', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-15, Sex: M, ID: 282 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:30'),
('1627', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-16, Sex: M, ID: 283 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:30'),
('1628', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-17, Sex: M, ID: 284 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:30'),
('1629', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-18, Sex: F, ID: 285 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:30'),
('1630', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-19, Sex: F, ID: 286 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:30'),
('1631', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-20, Sex: M, ID: 287 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:30'),
('1632', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-21, Sex: M, ID: 288 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:30'),
('1633', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-22, Sex: M, ID: 289 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:31'),
('1634', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-23, Sex: M, ID: 290 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:31'),
('1635', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-24, Sex: M, ID: 291 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:31'),
('1636', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-25, Sex: F, ID: 292 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:31'),
('1637', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-26, Sex: M, ID: 293 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:31'),
('1638', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-27, Sex: M, ID: 294 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:31'),
('1639', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-28, Sex: M, ID: 295 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:31'),
('1640', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-29, Sex: M, ID: 296 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:31'),
('1641', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-30, Sex: F, ID: 297 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:31'),
('1642', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-31, Sex: M, ID: 298 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:31'),
('1643', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-32, Sex: M, ID: 299 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:31'),
('1644', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-33, Sex: M, ID: 300 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:32'),
('1645', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-34, Sex: F, ID: 301 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:32'),
('1646', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-35, Sex: M, ID: 302 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:32'),
('1647', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 14C-36, Sex: M, ID: 303 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:32:32'),
('1648', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 15-1 (Supplier: MCV Farm, Cost: 3500). New ID: 353', '112.198.195.141', '2026-03-25 16:38:07'),
('1649', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 15-2 (Supplier: MCV Farm, Cost: 3500). New ID: 354', '112.198.195.141', '2026-03-25 16:38:07'),
('1650', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 15-3 (Supplier: MCV Farm, Cost: 3500). New ID: 355', '112.198.195.141', '2026-03-25 16:38:07'),
('1651', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 15-4 (Supplier: MCV Farm, Cost: 3500). New ID: 356', '112.198.195.141', '2026-03-25 16:38:07'),
('1652', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 15-5 (Supplier: MCV Farm, Cost: 3500). New ID: 357', '112.198.195.141', '2026-03-25 16:38:07'),
('1653', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 15-6 (Supplier: MCV Farm, Cost: 3500). New ID: 358', '112.198.195.141', '2026-03-25 16:38:07'),
('1654', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 15-7 (Supplier: MCV Farm, Cost: 3500). New ID: 359', '112.198.195.141', '2026-03-25 16:38:07'),
('1655', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 15-8 (Supplier: MCV Farm, Cost: 3500). New ID: 360', '112.198.195.141', '2026-03-25 16:38:07'),
('1656', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 15-9 (Supplier: MCV Farm, Cost: 3500). New ID: 361', '112.198.195.141', '2026-03-25 16:38:07'),
('1657', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 15-10 (Supplier: MCV Farm, Cost: 3500). New ID: 362', '112.198.195.141', '2026-03-25 16:38:07'),
('1658', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 15-11 (Supplier: MCV Farm, Cost: 3500). New ID: 363', '112.198.195.141', '2026-03-25 16:38:07'),
('1659', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 15-12 (Supplier: MCV Farm, Cost: 3500). New ID: 364', '112.198.195.141', '2026-03-25 16:38:07'),
('1660', '3', 'Fermin Revalde', 'BULK_CONFIRM_ANIMAL', 'ITEMS', 'Bulk confirmed 12 pending animal purchase records.', '112.198.195.141', '2026-03-25 16:38:12'),
('1661', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 15-1, Sex: M, ID: 304 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:39:36'),
('1662', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 15-2, Sex: M, ID: 305 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:39:36'),
('1663', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 15-3, Sex: M, ID: 306 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:39:36'),
('1664', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 15-4, Sex: M, ID: 307 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:39:36'),
('1665', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 15-5, Sex: F, ID: 308 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:39:37'),
('1666', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 15-6, Sex: F, ID: 309 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:39:37'),
('1667', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 15-7, Sex: F, ID: 310 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:39:37'),
('1668', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 15-8, Sex: F, ID: 311 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:39:37'),
('1669', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 15-9, Sex: F, ID: 312 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:39:37'),
('1670', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 15-10, Sex: M, ID: 313 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:39:37'),
('1671', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 15-11, Sex: M, ID: 314 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:39:37'),
('1672', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 15-12, Sex: F, ID: 315 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:39:37'),
('1673', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 16-1 (Supplier: MCV Farm, Cost: 3500). New ID: 365', '112.198.195.141', '2026-03-25 16:43:25'),
('1674', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 16-2 (Supplier: MCV Farm, Cost: 3500). New ID: 366', '112.198.195.141', '2026-03-25 16:43:25'),
('1675', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 16-3 (Supplier: MCV Farm, Cost: 3500). New ID: 367', '112.198.195.141', '2026-03-25 16:43:25'),
('1676', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 16-4 (Supplier: MCV Farm, Cost: 3500). New ID: 368', '112.198.195.141', '2026-03-25 16:43:25'),
('1677', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 16-5 (Supplier: MCV Farm, Cost: 3500). New ID: 369', '112.198.195.141', '2026-03-25 16:43:25'),
('1678', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 16-6 (Supplier: MCV Farm, Cost: 3500). New ID: 370', '112.198.195.141', '2026-03-25 16:43:25'),
('1679', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 16-7 (Supplier: MCV Farm, Cost: 3500). New ID: 371', '112.198.195.141', '2026-03-25 16:43:25'),
('1680', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 16-8 (Supplier: MCV Farm, Cost: 3500). New ID: 372', '112.198.195.141', '2026-03-25 16:43:25'),
('1681', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 16-9 (Supplier: MCV Farm, Cost: 3500). New ID: 373', '112.198.195.141', '2026-03-25 16:43:25'),
('1682', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 16-10 (Supplier: MCV Farm, Cost: 3500). New ID: 374', '112.198.195.141', '2026-03-25 16:43:25'),
('1683', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 16-11 (Supplier: MCV Farm, Cost: 3500). New ID: 375', '112.198.195.141', '2026-03-25 16:43:25'),
('1684', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 16-12 (Supplier: MCV Farm, Cost: 3500). New ID: 376', '112.198.195.141', '2026-03-25 16:43:25'),
('1685', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 16-13 (Supplier: MCV Farm, Cost: 3500). New ID: 377', '112.198.195.141', '2026-03-25 16:43:25'),
('1686', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 16-14 (Supplier: MCV Farm, Cost: 3500). New ID: 378', '112.198.195.141', '2026-03-25 16:43:25'),
('1687', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 16-15 (Supplier: MCV Farm, Cost: 3500). New ID: 379', '112.198.195.141', '2026-03-25 16:43:25'),
('1688', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 16-16 (Supplier: MCV Farm, Cost: 3500). New ID: 380', '112.198.195.141', '2026-03-25 16:43:25'),
('1689', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 16-17 (Supplier: MCV Farm, Cost: 3500). New ID: 381', '112.198.195.141', '2026-03-25 16:43:25'),
('1690', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 16-18 (Supplier: MCV Farm, Cost: 3500). New ID: 382', '112.198.195.141', '2026-03-25 16:43:25'),
('1691', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 16-19 (Supplier: MCV Farm, Cost: 3500). New ID: 383', '112.198.195.141', '2026-03-25 16:43:25'),
('1692', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 16-20 (Supplier: MCV Farm, Cost: 3500). New ID: 384', '112.198.195.141', '2026-03-25 16:43:25'),
('1693', '3', 'Fermin Revalde', 'BULK_CONFIRM_ANIMAL', 'ITEMS', 'Bulk confirmed 20 pending animal purchase records.', '112.198.195.141', '2026-03-25 16:43:30'),
('1694', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 16-3, Sex: F, ID: 316 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:46:09'),
('1695', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 16-1, Sex: F, ID: 317 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:46:09'),
('1696', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 16-2, Sex: M, ID: 318 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:46:09'),
('1697', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 16-4, Sex: F, ID: 319 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:46:10'),
('1698', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 16-5, Sex: F, ID: 320 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:46:10'),
('1699', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 16-6, Sex: F, ID: 321 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:46:10'),
('1700', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 16-7, Sex: M, ID: 322 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:46:10'),
('1701', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 16-8, Sex: M, ID: 323 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:46:10'),
('1702', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 16-9, Sex: F, ID: 324 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:46:10'),
('1703', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 16-10, Sex: M, ID: 325 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:46:10'),
('1704', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 16-11, Sex: M, ID: 326 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:46:10'),
('1705', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 16-12, Sex: F, ID: 327 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:46:10'),
('1706', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 16-13, Sex: F, ID: 328 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:46:10'),
('1707', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 16-14, Sex: M, ID: 329 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:46:10'),
('1708', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 16-15, Sex: M, ID: 330 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:46:10'),
('1709', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 16-16, Sex: M, ID: 331 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:46:10');
INSERT INTO `audit_logs` (`LOG_ID`, `USER_ID`, `USERNAME`, `ACTION_TYPE`, `TABLE_NAME`, `ACTION_DETAILS`, `IP_ADDRESS`, `LOG_DATE`) VALUES
('1710', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 16-17, Sex: M, ID: 332 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:46:11'),
('1711', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 16-18, Sex: M, ID: 333 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:46:11'),
('1712', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 16-19, Sex: M, ID: 334 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:46:11'),
('1713', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Purchased). Tag: Batch 16-20, Sex: M, ID: 335 (Cost: 3500.00)', '112.198.195.141', '2026-03-25 16:46:11'),
('1714', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 18-1 (Supplier: MCV Farm, Cost: 3500). New ID: 385', '112.198.195.141', '2026-03-25 16:51:04'),
('1715', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 18-2 (Supplier: MCV Farm, Cost: 3500). New ID: 386', '112.198.195.141', '2026-03-25 16:51:04'),
('1716', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 18-3 (Supplier: MCV Farm, Cost: 3500). New ID: 387', '112.198.195.141', '2026-03-25 16:51:04'),
('1717', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 18-4 (Supplier: MCV Farm, Cost: 3500). New ID: 388', '112.198.195.141', '2026-03-25 16:51:04'),
('1718', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 18-5 (Supplier: MCV Farm, Cost: 3500). New ID: 389', '112.198.195.141', '2026-03-25 16:51:04'),
('1719', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 18-6 (Supplier: MCV Farm, Cost: 3500). New ID: 390', '112.198.195.141', '2026-03-25 16:51:04'),
('1720', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 18-7 (Supplier: MCV Farm, Cost: 3500). New ID: 391', '112.198.195.141', '2026-03-25 16:51:04'),
('1721', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 18-8 (Supplier: MCV Farm, Cost: 3500). New ID: 392', '112.198.195.141', '2026-03-25 16:51:04'),
('1722', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 18-9 (Supplier: MCV Farm, Cost: 3500). New ID: 393', '112.198.195.141', '2026-03-25 16:51:04'),
('1723', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 18-10 (Supplier: MCV Farm, Cost: 3500). New ID: 394', '112.198.195.141', '2026-03-25 16:51:04'),
('1724', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 18-11 (Supplier: MCV Farm, Cost: 3500). New ID: 395', '112.198.195.141', '2026-03-25 16:51:04'),
('1725', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 18-12 (Supplier: MCV Farm, Cost: 3500). New ID: 396', '112.198.195.141', '2026-03-25 16:51:04'),
('1726', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 18-13 (Supplier: MCV Farm, Cost: 3500). New ID: 397', '112.198.195.141', '2026-03-25 16:51:04'),
('1727', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 18-14 (Supplier: MCV Farm, Cost: 3500). New ID: 398', '112.198.195.141', '2026-03-25 16:51:04'),
('1728', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 18-15 (Supplier: MCV Farm, Cost: 3500). New ID: 399', '112.198.195.141', '2026-03-25 16:51:04'),
('1729', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 18-16 (Supplier: MCV Farm, Cost: 3500). New ID: 400', '112.198.195.141', '2026-03-25 16:51:04'),
('1730', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added Animal Purchase: Batch 18-17 (Supplier: MCV Farm, Cost: 3500). New ID: 401', '112.198.195.141', '2026-03-25 16:51:04'),
('1731', '3', 'Fermin Revalde', 'BULK_CONFIRM_ANIMAL', 'ITEMS', 'Bulk confirmed 17 pending animal purchase records.', '112.198.195.141', '2026-03-25 16:51:15'),
('1733', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added new Feed Purchase: Vienovo Pre Starter (Supplier: RMD Agrivet, Qty: 125, Cost: 171250). Expiry: 2026-04-15', '112.198.195.141', '2026-03-26 14:42:04'),
('1734', '3', 'Fermin Revalde', 'EDIT_ITEM', 'ITEMS', 'Updated Feeds Purchase (ID: 402). Name: Vienovo Pre Starter -> Vienovo Pre Starter. Qty: 125 -> 5. Expiry: 2026-04-15 -> 2026-04-15', '112.198.195.141', '2026-03-26 14:43:14'),
('1735', '3', 'Fermin Revalde', 'EDIT_ITEM', 'ITEMS', 'Updated Feeds Purchase (ID: 402). Name: Vienovo Pre Starter -> Vienovo Pre Starter. Qty: 5 -> 5. Expiry: 2026-04-15 -> 2026-05-15', '112.198.195.141', '2026-03-26 14:44:11'),
('1736', '3', 'Fermin Revalde', 'CONFIRM_FEED', 'ITEMS/FEEDS', 'Confirmed Feed Purchase (ID: 402): Vienovo Pre Starter (Added 125 kg to Inventory, Expiry: 2026-05-15)', '112.198.195.141', '2026-03-26 14:44:31'),
('1737', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added new Feed Purchase: Vienovo Starter (Supplier: RMD Agrivet, Qty: 14, Cost: 28560). Expiry: 2026-05-30', '112.198.195.141', '2026-03-26 15:03:18'),
('1738', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added new Feed Purchase: Vienovo Grower (Supplier: RMD Agrivet, Qty: 14, Cost: 27160). Expiry: 2026-05-30', '112.198.195.141', '2026-03-26 15:06:12'),
('1739', '3', 'Fermin Revalde', 'EDIT_ITEM', 'ITEMS', 'Updated Feeds Purchase (ID: 404). Name: Vienovo Grower -> Vienovo Grower. Qty: 14 -> 14. Expiry: 2026-05-30 -> 2026-05-30', '112.198.195.141', '2026-03-26 15:31:28'),
('1740', '3', 'Fermin Revalde', 'ADD_ITEM', 'ITEMS', 'Added new Feed Purchase: Vienovo Pre Starter (Supplier: RMD Agrivet, Qty: 8, Cost: 10960). Expiry: 2026-05-30', '112.198.195.141', '2026-03-26 15:35:29'),
('1741', '3', 'Fermin Revalde', 'EDIT_ITEM', 'ITEMS', 'Updated Feeds Purchase (ID: 404). Name: Vienovo Grower -> Vienovo Grower. Qty: 14 -> 14. Expiry: 2026-05-30 -> 2026-05-30', '112.198.195.141', '2026-03-26 18:10:38'),
('1742', '3', 'Fermin Revalde', 'BULK_CONFIRM_FEED', 'ITEMS/FEEDS', 'Confirmed 3 items into Inventory. Added/Merged Batches: Vienovo Starter [2026-05-30] (x14), Vienovo Grower [2026-05-30] (x14), Vienovo Pre Starter [2026-05-30] (x8)', '112.198.195.141', '2026-03-26 18:11:53'),
('1743', '2', 'Louis Vincent Tajanlangit', 'EDIT_PROFILE', 'USERS', 'Updated own profile (ID: 2). Contact: 9624361162 -> 09624361162.', '112.198.195.141', '2026-03-27 14:08:24'),
('1744', '3', 'Louis Vincent Tajanlangit', 'ACCESS_UPDATE', 'ACCESS_CONTROL', 'Updated User ID 3: Role set to Super Admin (4), Assigned to Location ID 1000 & permissions saved.', '222.127.189.213', '2026-03-29 02:20:04'),
('1745', '2', 'Louis Vincent Tajanlangit', 'ACCESS_UPDATE', 'ACCESS_CONTROL', 'Updated User ID 2: Role set to Super Admin (4), Assigned to Location ID 1000 & permissions saved.', '222.127.189.213', '2026-03-29 02:20:17'),
('1746', '1', 'Louis Vincent Tajanlangit', 'ACCESS_UPDATE', 'ACCESS_CONTROL', 'Updated User ID 1: Role set to Super Admin (4), Assigned to Location ID 1000 & permissions saved.', '222.127.189.213', '2026-03-29 02:20:25'),
('1747', '1', 'Glenn Revalde Tajanlangit', 'HARD_DELETE_ANIMAL_TYPE', 'ANIMAL_TYPE', 'Permanently Deleted Animal Type: Piglet (ID: 13)', '222.127.189.213', '2026-03-29 22:08:15'),
('1748', '1', 'Glenn Revalde Tajanlangit', 'HARD_DELETE_ANIMAL_TYPE', 'ANIMAL_TYPE', 'Permanently Deleted Animal Type: CP Gilt (ID: 14)', '222.127.189.213', '2026-03-29 22:08:18'),
('1749', '1', 'Glenn Revalde Tajanlangit', 'HARD_DELETE_ANIMAL_TYPE', 'ANIMAL_TYPE', 'Permanently Deleted Animal Type: Weaner (ID: 15)', '222.127.189.213', '2026-03-29 22:08:22'),
('1750', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Pen 6 (Building: Building 2, ID: 74)', '180.190.50.21', '2026-04-10 04:53:09'),
('1751', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Pen 7 (Building: Building 2, ID: 75)', '180.190.50.21', '2026-04-10 04:53:48'),
('1752', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS6688 status: \'SERVICE 1\' -> \'SERVICE 2\' on 2026-01-11 16:42. Action: repeat_service', '110.54.185.167', '2026-04-12 16:43:17'),
('1753', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0004 status: \'DRY\' -> \'SERVICE 1\' on 2025-07-15 16:50. Action: next_stage', '110.54.185.167', '2026-04-12 16:51:58'),
('1754', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0004 status: \'SERVICE 1\' -> \'PREGNANT\' on 2025-08-07 16:53. Action: next_stage', '110.54.185.167', '2026-04-12 16:53:37'),
('1755', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0004 status: \'PREGNANT\' -> \'BIRTHING\' on 2025-11-07 16:53. Action: next_stage', '110.54.185.167', '2026-04-12 16:54:19'),
('1756', '3', 'Fermin Revalde', 'ADD_BIRTHING_RECORD', 'SOW_BIRTHING_RECORDS', 'Recorded birthing for Sow Tag: CPS0004. Parity: 1. Born: 12 (Active: 12). Date: 2025-11-07', '110.54.185.167', '2026-04-12 16:56:17'),
('1757', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0004 status: \'BIRTHING\' -> \'DRY\' on 2026-11-08 16:56. Action: next_stage', '110.54.185.167', '2026-04-12 16:57:24'),
('1758', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0003 status: \'DRY\' -> \'SERVICE 1\' on 2025-07-18 17:05. Action: next_stage', '110.54.185.167', '2026-04-12 17:07:19'),
('1759', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0003 status: \'SERVICE 1\' -> \'PREGNANT\' on 2025-08-15 17:07. Action: next_stage', '110.54.185.167', '2026-04-12 17:08:15'),
('1760', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0003 status: \'PREGNANT\' -> \'BIRTHING\' on 2025-11-11 17:10. Action: next_stage', '110.54.185.167', '2026-04-12 17:10:35'),
('1761', '3', 'Fermin Revalde', 'ADD_BIRTHING_RECORD', 'SOW_BIRTHING_RECORDS', 'Recorded birthing for Sow Tag: CPS0003. Parity: 1. Born: 6 (Active: 6). Date: 2025-11-11', '110.54.185.167', '2026-04-12 17:11:00'),
('1762', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0003 status: \'BIRTHING\' -> \'DRY\' on 2025-11-12 17:11. Action: next_stage', '110.54.185.167', '2026-04-12 17:11:30'),
('1763', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0003 status: \'DRY\' -> \'SERVICE 1\' on 2026-01-03 17:12. Action: next_stage', '110.54.185.167', '2026-04-12 17:13:39'),
('1764', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0003 status: \'SERVICE 1\' -> \'SERVICE 2\' on 2025-01-25 17:14. Action: repeat_service', '110.54.185.167', '2026-04-12 17:15:01'),
('1765', '3', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 12 animals to: Subaspa Farm Aloguinsan > Building 2 > Pen 5', '110.54.185.167', '2026-04-12 17:17:55'),
('1766', '3', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 6 animals to: Subaspa Farm Aloguinsan > Building 2 > Pen 5', '110.54.185.167', '2026-04-12 17:19:49'),
('1767', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0004 status: \'DRY\' -> \'SERVICE 1\' on 2025-01-02 17:42:00. Parity: N/A. Action: next_stage', '110.54.185.167', '2026-04-12 17:42:50'),
('1768', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0006 status: \'DRY\' -> \'SERVICE 1\' on 2025-07-22 17:49:00. Parity: N/A. Action: next_stage', '110.54.185.167', '2026-04-12 17:50:05'),
('1769', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0006 status: \'SERVICE 1\' -> \'PREGNANT\' on 2025-08-15 17:50:00. Parity: N/A. Action: next_stage', '110.54.185.167', '2026-04-12 17:50:51'),
('1770', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0006 status: \'PREGNANT\' -> \'BIRTHING\' on 2025-11-14 17:50:00. Parity: 1. Action: next_stage', '110.54.185.167', '2026-04-12 17:51:29'),
('1771', '3', 'Fermin Revalde', 'ADD_BIRTHING_RECORD', 'SOW_BIRTHING_RECORDS', 'Recorded birthing for Sow Tag: CPS0006. Parity: 1. Born: 5 (Active: 5). Date: 2025-11-14', '110.54.185.167', '2026-04-12 17:52:07'),
('1772', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0006 status: \'BIRTHING\' -> \'DRY\' on 2025-12-15 17:52. Action: next_stage', '110.54.185.167', '2026-04-12 17:53:37'),
('1773', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0006 status: \'DRY\' -> \'SERVICE 1\' on 2026-01-06 17:54. Action: next_stage', '110.54.185.167', '2026-04-12 17:56:08'),
('1774', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0002 status: \'DRY\' -> \'SERVICE 1\' on 2025-08-01 17:58. Action: next_stage', '110.54.185.167', '2026-04-12 17:58:44'),
('1775', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0002 status: \'SERVICE 1\' -> \'PREGNANT\' on 2025-08-25 17:59. Action: next_stage', '110.54.185.167', '2026-04-12 17:59:42'),
('1776', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0002 status: \'PREGNANT\' -> \'BIRTHING\' on 2025-11-25 18:00. Action: next_stage', '110.54.185.167', '2026-04-12 18:00:29'),
('1777', '3', 'Fermin Revalde', 'ADD_BIRTHING_RECORD', 'SOW_BIRTHING_RECORDS', 'Recorded birthing for Sow Tag: CPS0002. Parity: 1. Born: 8 (Active: 8). Date: 2025-11-25', '110.54.185.167', '2026-04-12 18:01:08'),
('1778', '3', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 8 animals to: Subaspa Farm Aloguinsan > Building 2 > Pen 2', '110.54.185.167', '2026-04-12 18:04:56'),
('1779', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS1458 status: \'DRY\' -> \'SERVICE 1\' on 2025-08-22 18:14:00. Parity: N/A. Action: next_stage', '110.54.185.167', '2026-04-12 18:15:53'),
('1780', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS1458 status: \'SERVICE 1\' -> \'PREGNANT\' on 2025-09-20 18:16:00. Parity: N/A. Action: next_stage', '110.54.185.167', '2026-04-12 18:16:27'),
('1781', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS1458 status: \'PREGNANT\' -> \'BIRTHING\' on 2025-12-17 18:14:00. Parity: 1. Action: next_stage', '110.54.185.167', '2026-04-12 18:17:09'),
('1782', '3', 'Fermin Revalde', 'ADD_BIRTHING_RECORD', 'SOW_BIRTHING_RECORDS', 'Recorded birthing for Sow Tag: CPS1458. Parity: 1. Born: 12 (Active: 12). Date: 2025-12-17', '110.54.185.167', '2026-04-12 18:17:38'),
('1783', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS1458 status: \'BIRTHING\' -> \'DRY\' on 2026-01-15 18:14:00. Parity: 1. Action: next_stage', '110.54.185.167', '2026-04-12 18:19:03'),
('1784', '3', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 12 animals to: Subaspa Farm Aloguinsan > Building 2 > Pen 3', '110.54.185.167', '2026-04-12 18:26:54'),
('1785', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0009 status: \'DRY\' -> \'SERVICE 1\' on 2025-09-18 18:28:00. Parity: N/A. Action: next_stage', '110.54.185.167', '2026-04-12 18:29:12'),
('1786', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0009 status: \'SERVICE 1\' -> \'PREGNANT\' on 2025-10-15 18:29:00. Parity: N/A. Action: next_stage', '110.54.185.167', '2026-04-12 18:30:45'),
('1787', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0009 status: \'PREGNANT\' -> \'BIRTHING\' on 2026-01-14 18:28:00. Parity: 2. Action: next_stage', '110.54.185.167', '2026-04-12 18:31:28'),
('1788', '3', 'Fermin Revalde', 'ADD_BIRTHING_RECORD', 'SOW_BIRTHING_RECORDS', 'Recorded birthing for Sow Tag: CPS0009. Parity: 1. Born: 12 (Active: 12). Date: 2026-01-14', '110.54.185.167', '2026-04-12 18:31:52'),
('1789', '3', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 12 animals to: Subaspa Farm Aloguinsan > Building 2 > Pen 1', '110.54.185.167', '2026-04-12 18:36:13'),
('1790', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0009 status: \'BIRTHING\' -> \'DRY\' on 2026-02-15 18:28:00. Parity: 2. Action: next_stage', '110.54.185.167', '2026-04-12 18:38:21'),
('1791', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0009 status: \'DRY\' -> \'SERVICE 1\' on 2026-04-05 18:38:00. Parity: 2. Action: next_stage', '110.54.185.167', '2026-04-12 18:39:45'),
('1792', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0001 status: \'DRY\' -> \'SERVICE 1\' on 2025-10-06 19:28:00. Parity: N/A. Action: next_stage', '110.54.185.167', '2026-04-12 19:30:02'),
('1793', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0001 status: \'SERVICE 1\' -> \'PREGNANT\' on 2025-10-31 19:28:00. Parity: N/A. Action: next_stage', '110.54.185.167', '2026-04-12 19:30:23'),
('1794', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0001 status: \'PREGNANT\' -> \'BIRTHING\' on 2026-01-30 19:28:00. Parity: 2. Action: next_stage', '110.54.185.167', '2026-04-12 19:31:00'),
('1795', '3', 'Fermin Revalde', 'SOW_STATUS_UNDO', 'SOW_STATUS_HISTORY', 'Reverted Sow CPS0001 from \'DRY\' back to \'BIRTHING\' at 2026-04-12 19:36:00.', '110.54.185.167', '2026-04-12 19:39:07'),
('1796', '3', 'Fermin Revalde', 'SOW_STATUS_UNDO', 'SOW_STATUS_HISTORY', 'Reverted Sow CPS0001 from \'BIRTHING\' back to \'PREGNANT\' at 2026-04-12 19:39:00.', '110.54.185.167', '2026-04-12 19:39:25'),
('1797', '3', 'Fermin Revalde', 'SOW_STATUS_UNDO', 'SOW_STATUS_HISTORY', 'Reverted Sow CPS0001 from \'PREGNANT\' back to \'SERVICE 1\' at 2026-04-12 19:39:00.', '110.54.185.167', '2026-04-12 19:39:33'),
('1798', '3', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 13 animals to: Subaspa Farm Aloguinsan > Building 2 > Pen 7', '110.54.185.167', '2026-04-12 19:46:07'),
('1799', '3', 'Fermin Revalde', 'BATCH_EDIT_TAGS', 'ANIMAL_RECORDS', 'Batch Tag Update (21 animals). Changes: ID 156: \'CPS0001-P2-01-B6\' -> \'CPS0001-P2-01\' | ID 157: \'CPS0001-P2-02-B6\' -> \'CPS0001-P2-02\' | ID 158: \'CPS0001-P2-03-B6\' -> \'CPS0001-P2-03\' | ID 159: \'CPS0001-P2-04-B6\' -> \'CPS0001-P2-04\' | ID 160: \'CPS0001-P2-05-B6\' -> \'CPS0001-P2-05\' | ID 161: \'CPS0001-P2-06-B6\' -> \'CPS0001-P2-06\' | ID 162: \'CPS0001-P2-07-B6\' -> \'CPS0001-P2-07\' | ID 163: \'CPS0001-P2-08-B6\' -> \'CPS0001-P2-08\' | ID 175: \'CPS0585-P1-01-B7\' -> \'CPS0585-P1-01\' | ID 176: \'CPS0585-P1-02-B7\' -> \'CPS0585-P1-02\' | ID 177: \'CPS0585-P1-03-B7\' -> \'CPS0585-P1-03\' | ID 178: \'CPS0585-P1-04-B7\' -> \'CPS0585-P1-04\' | ID 179: \'CPS0585-P1-05-B7\' -> \'CPS0585-P1-05\' | ID 180: \'CPS0585-P1-06-B7\' -> \'CPS0585-P1-06\' | ID 181: \'CPS0585-P1-07-B7\' -> \'CPS0585-P1-07\' | ID 182: \'CPS0585-P1-08-B7\' -> \'CPS0585-P1-08\' | ID 183: \'CPS0585-P1-09-B7\' -> \'CPS0585-P1-09\' | ID 184: \'CPS0585-P1-10-B7\' -> \'CPS0585-P1-10\' | ID 185: \'CPS0585-P1-11-B7\' -> \'CPS0585-P1-11\' | ID 186: \'CPS0585-P1-12-B7\' -> \'CPS0585-P1-12\' | ID 187: \'CPS0585-P1-13-B7\' -> \'CPS0585-P1-13\'', '110.54.185.167', '2026-04-12 19:49:07'),
('1800', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS6603 status: \'DRY\' -> \'SERVICE 1\' on 2025-10-13 19:55:00. Parity: N/A. Action: next_stage', '110.54.185.167', '2026-04-12 19:55:40'),
('1801', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS6603 status: \'SERVICE 1\' -> \'PREGNANT\' on 2025-11-08 19:55:00. Parity: N/A. Action: next_stage', '110.54.185.167', '2026-04-12 20:00:11'),
('1802', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS6603 status: \'PREGNANT\' -> \'BIRTHING\' on 2026-02-03 19:55:00. Parity: 1. Action: next_stage', '110.54.185.167', '2026-04-12 20:00:48'),
('1803', '3', 'Fermin Revalde', 'ADD_BIRTHING_RECORD', 'SOW_BIRTHING_RECORDS', 'Recorded birthing for Sow Tag: CPS6603. Parity: 1. Born: 3 (Active: 3). Date: 2026-02-03', '110.54.185.167', '2026-04-12 20:01:37'),
('1804', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CSP3110 status: \'DRY\' -> \'SERVICE 1\' on 2025-11-07 21:19:00. Parity: N/A. Action: next_stage', '110.54.185.167', '2026-04-12 21:20:22'),
('1805', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CSP3110 status: \'SERVICE 1\' -> \'PREGNANT\' on 2025-12-05 21:19:00. Parity: N/A. Action: next_stage', '110.54.185.167', '2026-04-12 21:20:46'),
('1806', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CSP3110 status: \'PREGNANT\' -> \'BIRTHING\' on 2026-03-02 21:19:00. Parity: 1. Action: next_stage', '110.54.185.167', '2026-04-12 21:21:21'),
('1807', '3', 'Fermin Revalde', 'ADD_BIRTHING_RECORD', 'SOW_BIRTHING_RECORDS', 'Recorded birthing for Sow Tag: CSP3110. Parity: 1. Born: 12 (Active: 12). Date: 2026-03-02', '110.54.185.167', '2026-04-12 21:21:49'),
('1808', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0010 status: \'DRY\' -> \'SERVICE 1\' on 2025-11-07 13:30:00. Parity: N/A. Action: next_stage', '112.198.195.141', '2026-04-13 13:31:04'),
('1809', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0010 status: \'SERVICE 1\' -> \'PREGNANT\' on 2025-12-02 13:30:00. Parity: N/A. Action: next_stage', '112.198.195.141', '2026-04-13 13:31:20'),
('1810', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0010 status: \'PREGNANT\' -> \'BIRTHING\' on 2026-03-03 13:30:00. Parity: 2. Action: next_stage', '112.198.195.141', '2026-04-13 13:32:17');
INSERT INTO `audit_logs` (`LOG_ID`, `USER_ID`, `USERNAME`, `ACTION_TYPE`, `TABLE_NAME`, `ACTION_DETAILS`, `IP_ADDRESS`, `LOG_DATE`) VALUES
('1811', '3', 'Fermin Revalde', 'ADD_BIRTHING_RECORD', 'SOW_BIRTHING_RECORDS', 'Recorded birthing for Sow Tag: CPS0010. Parity: 1. Born: 14 (Active: 14). Date: 2026-03-03', '112.198.195.141', '2026-04-13 13:32:57'),
('1812', '3', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 5 animals to: Subaspa Farm Aloguinsan > Building 2 > Pen 5', '112.198.195.141', '2026-04-13 14:42:37'),
('1813', '3', 'Fermin Revalde', 'BATCH_EDIT_TAGS', 'ANIMAL_RECORDS', 'Batch Tag Update (14 animals). Changes: ID 406: \'CPS0010-P1-01\' -> \'CPS0010-P2-01\' | ID 407: \'CPS0010-P1-02\' -> \'CPS0010-P2-02\' | ID 408: \'CPS0010-P1-03\' -> \'CPS0010-P2-03\' | ID 409: \'CPS0010-P1-04\' -> \'CPS0010-P2-04\' | ID 410: \'CPS0010-P1-05\' -> \'CPS0010-P2-05\' | ID 411: \'CPS0010-P1-06\' -> \'CPS0010-P2-06\' | ID 412: \'CPS0010-P1-07\' -> \'CPS0010-P2-07\' | ID 413: \'CPS0010-P1-08\' -> \'CPS0010-P2-08\' | ID 414: \'CPS0010-P1-09\' -> \'CPS0010-P2-09\' | ID 415: \'CPS0010-P1-10\' -> \'CPS0010-P2-10\' | ID 416: \'CPS0010-P1-11\' -> \'CPS0010-P2-11\' | ID 417: \'CPS0010-P1-12\' -> \'CPS0010-P2-12\' | ID 418: \'CPS0010-P1-13\' -> \'CPS0010-P2-13\' | ID 419: \'CPS0010-P1-14\' -> \'CPS0010-P2-14\'', '112.198.195.141', '2026-04-13 14:46:53'),
('1814', '3', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 8 animals to: Subaspa Farm Aloguinsan > Building 2 > Pen 4', '112.198.195.141', '2026-04-13 15:03:46'),
('1815', '3', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 3 animals to: Subaspa Farm Aloguinsan > Building 2 > Pen 4', '112.198.195.141', '2026-04-13 15:14:55'),
('1816', '3', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 12 animals to: Subaspa Farm Aloguinsan > Building 2 > Pen 6', '112.198.195.141', '2026-04-13 15:53:00'),
('1817', '3', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 14 animals to: Subaspa Farm Aloguinsan > Building 2 > Pen 6', '112.198.195.141', '2026-04-13 15:53:39'),
('1818', '3', 'Fermin Revalde', 'BULK_BIO_UPDATE', 'ANIMAL_RECORDS', 'Updated biological info (Type, Breed, Sex, DOB) & re-classified 1 animals.', '112.198.195.141', '2026-04-14 16:58:57'),
('1819', '3', 'Fermin Revalde', 'BULK_BIO_UPDATE', 'ANIMAL_RECORDS', 'Updated biological info (Type, Breed, Sex, DOB) & re-classified 1 animals.', '112.198.195.141', '2026-04-14 16:59:15'),
('1820', '3', 'Fermin Revalde', 'BULK_BIO_UPDATE', 'ANIMAL_RECORDS', 'Updated biological info (Type, Breed, Sex, DOB) & re-classified 1 animals.', '112.198.195.141', '2026-04-14 17:09:00'),
('1821', '3', 'Fermin Revalde', 'BULK_BIO_UPDATE', 'ANIMAL_RECORDS', 'Updated biological info (Type, Breed, Sex, DOB) & re-classified 1 animals.', '112.198.195.141', '2026-04-14 17:33:33'),
('1822', '3', 'Fermin Revalde', 'BULK_BIO_UPDATE', 'ANIMAL_RECORDS', 'Updated biological info (Type, Breed, Sex, DOB) & re-classified 1 animals.', '112.198.195.141', '2026-04-14 17:34:48'),
('1823', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 11 (Building: Breeding Bldg 1, ID: 76)', '112.198.195.141', '2026-04-14 18:13:52'),
('1824', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPS0579, Sex: F, ID: 420 (Cost: 20000)', '112.198.195.141', '2026-04-15 15:15:09'),
('1825', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPS0538, Sex: F, ID: 421 (Cost: 20000)', '112.198.195.141', '2026-04-15 15:53:33'),
('1826', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPS0602, Sex: F, ID: 422 (Cost: 20000)', '112.198.195.141', '2026-04-15 15:53:33'),
('1827', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPS0919, Sex: F, ID: 423 (Cost: 20000)', '112.198.195.141', '2026-04-15 15:53:33'),
('1828', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPS1256, Sex: F, ID: 424 (Cost: 20000)', '112.198.195.141', '2026-04-15 15:53:33'),
('1829', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPS7707, Sex: F, ID: 425 (Cost: 20000)', '112.198.195.141', '2026-04-15 15:53:33'),
('1830', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPS0880, Sex: F, ID: 426 (Cost: 20000)', '112.198.195.141', '2026-04-15 15:53:33'),
('1831', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPS6607, Sex: F, ID: 427 (Cost: 20000)', '112.198.195.141', '2026-04-15 15:53:33'),
('1832', '3', 'Fermin Revalde', 'ADD_ANIMAL', 'ANIMAL_RECORDS', 'Added Animal (Farm Born). Tag: CPS6697, Sex: F, ID: 428 (Cost: 20000)', '112.198.195.141', '2026-04-15 15:53:33'),
('1833', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 427.', '112.198.195.141', '2026-04-15 16:09:05'),
('1834', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 426.', '112.198.195.141', '2026-04-15 16:09:43'),
('1835', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 425.', '112.198.195.141', '2026-04-15 16:10:14'),
('1836', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 424.', '112.198.195.141', '2026-04-15 16:11:13'),
('1837', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 423.', '112.198.195.141', '2026-04-15 16:12:18'),
('1838', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 422.', '112.198.195.141', '2026-04-15 16:13:04'),
('1839', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 421.', '112.198.195.141', '2026-04-15 16:13:31'),
('1840', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 315.', '112.198.195.141', '2026-04-16 17:59:06'),
('1841', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 314.', '112.198.195.141', '2026-04-16 17:59:23'),
('1842', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 313.', '112.198.195.141', '2026-04-16 17:59:41'),
('1843', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 312.', '112.198.195.141', '2026-04-16 18:00:01'),
('1844', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 311.', '112.198.195.141', '2026-04-16 18:00:15'),
('1845', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 310.', '112.198.195.141', '2026-04-16 18:00:33'),
('1846', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 309.', '112.198.195.141', '2026-04-16 18:00:47'),
('1847', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 308.', '112.198.195.141', '2026-04-16 18:01:03'),
('1848', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 307.', '112.198.195.141', '2026-04-16 18:01:13'),
('1849', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 306.', '112.198.195.141', '2026-04-16 18:01:27'),
('1850', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 305.', '112.198.195.141', '2026-04-16 18:01:42'),
('1851', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 304.', '112.198.195.141', '2026-04-16 18:01:58'),
('1852', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 335.', '112.198.195.141', '2026-04-16 18:04:50'),
('1853', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 334.', '112.198.195.141', '2026-04-16 18:05:17'),
('1854', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 333.', '112.198.195.141', '2026-04-16 18:05:34'),
('1855', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 332.', '112.198.195.141', '2026-04-16 18:05:52'),
('1856', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 331.', '112.198.195.141', '2026-04-16 18:06:07'),
('1857', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 330.', '112.198.195.141', '2026-04-16 18:06:23'),
('1858', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 329.', '112.198.195.141', '2026-04-16 18:06:38'),
('1859', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 328.', '112.198.195.141', '2026-04-16 18:06:52'),
('1860', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 327.', '112.198.195.141', '2026-04-16 18:07:09'),
('1861', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 326.', '112.198.195.141', '2026-04-16 18:08:01'),
('1862', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 325.', '112.198.195.141', '2026-04-16 18:08:23'),
('1863', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 324.', '112.198.195.141', '2026-04-16 18:08:38'),
('1864', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 323.', '112.198.195.141', '2026-04-16 18:08:50'),
('1865', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 322.', '112.198.195.141', '2026-04-16 18:09:09'),
('1866', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 321.', '112.198.195.141', '2026-04-16 18:09:27'),
('1867', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 320.', '112.198.195.141', '2026-04-16 18:09:44'),
('1868', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 319.', '112.198.195.141', '2026-04-16 18:09:59'),
('1869', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 318.', '112.198.195.141', '2026-04-16 18:10:17'),
('1870', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 319.', '112.198.195.141', '2026-04-16 18:10:38'),
('1871', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 317.', '112.198.195.141', '2026-04-16 18:10:58'),
('1872', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 316.', '112.198.195.141', '2026-04-16 18:11:46'),
('1873', '3', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 1 animals to: Subaspa Farm Aloguinsan > Breeding Bldg 1 > Farrowing Pen 4', '112.198.195.141', '2026-04-28 13:52:09'),
('1874', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS6697 status: \'DRY\' -> \'SERVICE 1\' on 2026-01-03 13:53:00. Parity: N/A. Action: next_stage', '112.198.195.141', '2026-04-28 13:55:17'),
('1875', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS6697 status: \'SERVICE 1\' -> \'PREGNANT\' on 2026-01-30 13:53:00. Parity: N/A. Action: next_stage', '112.198.195.141', '2026-04-28 13:55:34'),
('1876', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0006 status: \'SERVICE 1\' -> \'PREGNANT\' on 2026-02-10 17:54:00. Parity: N/A. Action: next_stage', '112.198.195.141', '2026-04-28 13:57:18'),
('1877', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0004 status: \'SERVICE 1\' -> \'PREGNANT\' on 2026-03-03 16:50:00. Parity: N/A. Action: next_stage', '112.198.195.141', '2026-04-28 13:58:43'),
('1878', '3', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 1 animals to: Subaspa Farm Aloguinsan > Breeding Bldg 1 > Farrowing Pen 3', '112.198.195.141', '2026-04-28 14:05:04'),
('1879', '3', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 1 animals to: Subaspa Farm Aloguinsan > Building 1 > Pen 1', '112.198.195.141', '2026-04-28 14:05:23'),
('1880', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS6697 status: \'PREGNANT\' -> \'BIRTHING\' on 2026-04-28 13:53:00. Parity: 1. Action: next_stage', '112.198.195.141', '2026-04-28 14:09:14'),
('1881', '3', 'Fermin Revalde', 'ADD_BIRTHING_RECORD', 'SOW_BIRTHING_RECORDS', 'Recorded birthing for Sow Tag: CPS6697. Parity: 1. Born: 9 (Active: 9). Date: 2026-04-28', '112.198.195.141', '2026-04-28 14:09:57'),
('1882', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0004 status: \'PREGNANT\' -> \'BIRTHING\' on 2026-04-28 06:50:00. Parity: 3. Action: next_stage', '112.198.195.141', '2026-04-28 17:53:49'),
('1883', '3', 'Fermin Revalde', 'ADD_BIRTHING_RECORD', 'SOW_BIRTHING_RECORDS', 'Recorded birthing for Sow Tag: CPS0004. Parity: 2. Born: 10 (Active: 10). Date: 2026-04-28', '112.198.195.141', '2026-04-28 17:54:24'),
('1884', '3', 'Fermin Revalde', 'ADD_BIRTHING_RECORD', 'SOW_BIRTHING_RECORDS', 'Recorded birthing for Sow Tag: CPS6697. Parity: 2. Born: 1 (Active: 1). Date: 2026-04-28', '112.198.195.141', '2026-04-29 14:55:16'),
('1885', '1', 'Glenn Revalde Tajanlangit', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 448.', '222.127.189.213', '2026-04-29 15:22:52'),
('1886', '3', 'Fermin Revalde', 'GROUP_TRANSFER', 'ANIMAL_RECORDS', 'Transferred 1 animals to: Subaspa Farm Aloguinsan > Breeding Bldg 1 > Farrowing Pen 5', '112.198.195.141', '2026-05-02 13:49:23'),
('1887', '3', 'Fermin Revalde', 'SOW_STATUS_CHANGE', 'SOW_STATUS_HISTORY', 'Updated Sow CPS0006 status: \'PREGNANT\' -> \'BIRTHING\' on 2026-05-01 06:54:00. Parity: 3. Action: next_stage', '112.198.195.141', '2026-05-02 13:51:31'),
('1888', '3', 'Fermin Revalde', 'ADD_BIRTHING_RECORD', 'SOW_BIRTHING_RECORDS', 'Recorded birthing for Sow Tag: CPS0006. Parity: 2. Born: 14 (Active: 14). Date: 2026-05-01', '112.198.195.141', '2026-05-02 13:52:03'),
('1889', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 429.', '112.198.195.141', '2026-05-04 17:28:12'),
('1890', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 430.', '112.198.195.141', '2026-05-04 17:32:05'),
('1891', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 431.', '112.198.195.141', '2026-05-04 17:33:37'),
('1892', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 432.', '112.198.195.141', '2026-05-04 17:34:32'),
('1893', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 433.', '112.198.195.141', '2026-05-04 17:35:21'),
('1894', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 434.', '112.198.195.141', '2026-05-04 17:36:24'),
('1895', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 435.', '112.198.195.141', '2026-05-04 17:38:02'),
('1896', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 436.', '112.198.195.141', '2026-05-04 17:38:40'),
('1897', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 437.', '112.198.195.141', '2026-05-04 17:39:16'),
('1898', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 448.', '112.198.195.141', '2026-05-04 17:40:48'),
('1899', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 438.', '112.198.195.141', '2026-05-04 17:48:21'),
('1900', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 439.', '112.198.195.141', '2026-05-04 17:49:03'),
('1901', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 440.', '112.198.195.141', '2026-05-04 17:49:46'),
('1902', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 441.', '112.198.195.141', '2026-05-04 17:50:43'),
('1903', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 442.', '112.198.195.141', '2026-05-04 17:51:16'),
('1904', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 443.', '112.198.195.141', '2026-05-04 17:52:21'),
('1905', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 444.', '112.198.195.141', '2026-05-04 17:53:01'),
('1906', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 445.', '112.198.195.141', '2026-05-04 17:53:35'),
('1907', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 447.', '112.198.195.141', '2026-05-04 17:54:13'),
('1908', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 449.', '112.198.195.141', '2026-05-05 13:43:07'),
('1909', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 450.', '112.198.195.141', '2026-05-05 13:44:00'),
('1910', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 451.', '112.198.195.141', '2026-05-05 13:45:00');
INSERT INTO `audit_logs` (`LOG_ID`, `USER_ID`, `USERNAME`, `ACTION_TYPE`, `TABLE_NAME`, `ACTION_DETAILS`, `IP_ADDRESS`, `LOG_DATE`) VALUES
('1911', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 452.', '112.198.195.141', '2026-05-05 13:46:27'),
('1912', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 453.', '112.198.195.141', '2026-05-05 13:47:11'),
('1913', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 454.', '112.198.195.141', '2026-05-05 13:49:28'),
('1914', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 455.', '112.198.195.141', '2026-05-05 13:50:09'),
('1915', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 456.', '112.198.195.141', '2026-05-05 13:52:27'),
('1916', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 457.', '112.198.195.141', '2026-05-05 13:53:21'),
('1917', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 458.', '112.198.195.141', '2026-05-05 13:54:40'),
('1918', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 459.', '112.198.195.141', '2026-05-05 13:55:55'),
('1919', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 460.', '112.198.195.141', '2026-05-05 13:56:29'),
('1920', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 460.', '112.198.195.141', '2026-05-05 13:59:20'),
('1921', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 462.', '112.198.195.141', '2026-05-05 14:00:30'),
('1922', '3', 'Fermin Revalde', 'EDIT_ANIMAL', 'ANIMAL_RECORDS', 'Updated Animal ID: 461.', '112.198.195.141', '2026-05-05 14:01:11'),
('1923', '3', 'Fermin Revalde', 'ADD_BUILDING', 'BUILDINGS', 'Added new Building: Building 2 (Location: MCV Farm Asturias, ID: 18)', '112.198.195.141', '2026-05-30 16:38:33'),
('1924', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 1 (Building: Building 2, ID: 77)', '112.198.195.141', '2026-05-30 16:50:07'),
('1925', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 2 (Building: Building 2, ID: 78)', '112.198.195.141', '2026-05-30 16:50:25'),
('1926', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 3 (Building: Building 2, ID: 79)', '112.198.195.141', '2026-05-30 16:50:37'),
('1927', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 4 (Building: Building 2, ID: 80)', '112.198.195.141', '2026-05-30 16:50:49'),
('1928', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 5 (Building: Building 2, ID: 81)', '112.198.195.141', '2026-05-30 16:51:10'),
('1929', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 6 (Building: Building 2, ID: 82)', '112.198.195.141', '2026-05-30 16:51:43'),
('1930', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 7 (Building: Building 2, ID: 83)', '112.198.195.141', '2026-05-30 16:52:00'),
('1931', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 8 (Building: Building 2, ID: 84)', '112.198.195.141', '2026-05-30 16:52:15'),
('1932', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 9 (Building: Building 2, ID: 85)', '112.198.195.141', '2026-05-30 16:52:33'),
('1933', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 10 (Building: Building 2, ID: 86)', '112.198.195.141', '2026-05-30 16:52:49'),
('1934', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 11 (Building: Building 2, ID: 87)', '112.198.195.141', '2026-05-30 16:53:03'),
('1935', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 12 (Building: Building 2, ID: 88)', '112.198.195.141', '2026-05-30 16:53:22'),
('1936', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 13 (Building: Building 2, ID: 89)', '112.198.195.141', '2026-05-30 16:53:42'),
('1937', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 14 (Building: Building 2, ID: 90)', '112.198.195.141', '2026-05-30 16:54:01'),
('1938', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 15 (Building: Building 2, ID: 91)', '112.198.195.141', '2026-05-30 16:54:15'),
('1939', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 16 (Building: Building 2, ID: 92)', '112.198.195.141', '2026-05-30 16:54:30'),
('1940', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestatating Pen 17 (Building: Building 2, ID: 93)', '112.198.195.141', '2026-05-30 16:54:48'),
('1941', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 18 (Building: Building 2, ID: 94)', '112.198.195.141', '2026-05-30 16:55:11'),
('1942', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 19 (Building: Building 2, ID: 95)', '112.198.195.141', '2026-05-30 16:55:31'),
('1943', '3', 'Fermin Revalde', 'ADD_PEN', 'PENS', 'Added new Pen: Gestating Pen 20 (Building: Building 2, ID: 96)', '112.198.195.141', '2026-05-30 16:56:04'),
('1944', '2', 'Louis Vincent Tajanlangit', 'ADD_ROLE', 'FARM_ROLES', 'Added role: Farm Quality Assurance Checker', '::1', '2026-06-19 16:21:51'),
('1945', '2', 'Louis Vincent Tajanlangit', 'DELETE_ROLE', 'FARM_ROLES', 'Deleted role ID: 2', '::1', '2026-06-19 16:22:11');

-- ----------------------------
-- Table structure for audit_trail
-- ----------------------------
DROP TABLE IF EXISTS `audit_trail`;
CREATE TABLE `audit_trail` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `user_id` int(10) unsigned DEFAULT NULL,
  `username` varchar(50) DEFAULT NULL,
  `user_roles` varchar(255) DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `workstation` varchar(255) DEFAULT NULL,
  `site_id` int(10) unsigned DEFAULT NULL,
  `terminal_id` int(10) unsigned DEFAULT NULL,
  `module` varchar(20) NOT NULL,
  `page_key` varchar(60) DEFAULT NULL,
  `action` varchar(30) NOT NULL,
  `record_type` varchar(40) DEFAULT NULL,
  `record_id` bigint(20) DEFAULT NULL,
  `record_ref` varchar(160) DEFAULT NULL,
  `amount` decimal(15,2) DEFAULT NULL,
  `changes` longtext DEFAULT NULL,
  `snapshot` longtext DEFAULT NULL,
  `reason` varchar(255) DEFAULT NULL,
  `approved_by` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ix_audit_date` (`created_at`),
  KEY `ix_audit_user` (`user_id`,`created_at`),
  KEY `ix_audit_record` (`record_type`,`record_id`),
  KEY `ix_audit_action` (`action`),
  KEY `ix_audit_module` (`module`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of audit_trail
-- ----------------------------
INSERT INTO `audit_trail` (`id`, `created_at`, `user_id`, `username`, `user_roles`, `ip_address`, `workstation`, `site_id`, `terminal_id`, `module`, `page_key`, `action`, `record_type`, `record_id`, `record_ref`, `amount`, `changes`, `snapshot`, `reason`, `approved_by`) VALUES
('1', '2026-10-26 17:24:44', NULL, NULL, NULL, 'cli', 'CLI', '1', NULL, 'inv', 'inv.adjust', 'create', 'transaction', '1', 'Inventory Adjustment ADJ-00001', '0.00', NULL, '{\"txn_type\":\"inventory_adjustment\",\"txn_no\":\"ADJ-00001\",\"txn_date\":\"2026-10-27\",\"due_date\":null,\"ref_no\":\"OPENING\",\"payee_name\":null,\"site_id\":1,\"site2_id\":null,\"terms_id\":null,\"sales_rep_id\":null,\"memo\":\"Opening stock carried over from the farm\'s inventory\",\"subtotal\":\"0.00\",\"tax_total\":\"0.00\",\"discount_amount\":\"0.00\",\"withholding_amount\":\"0.00\",\"total\":\"0.00\",\"status\":\"open\",\"is_pending\":0,\"is_voided\":0,\"receipt_no\":null,\"process_type\":null,\"alloc_method\":null,\"process_formula_id\":null,\"process_batches\":null,\"customer\":null,\"vendor\":null,\"account\":\"Opening Balance Equity\",\"class\":null,\"other_name\":null,\"lines\":[{\"line_kind\":\"item\",\"item\":\"FEED-0001\",\"account\":null,\"description\":\"Opening stock (legacy_feeds #95)\",\"qty\":\"375.0000\",\"rate\":\"54.8000\",\"discount_amount\":\"0.00\",\"amount\":\"0.00\",\"tax_amount\":\"0.00\",\"site_id\":1,\"is_billable\":0,\"output_role\":null,\"alloc_basis\":\"0.0000\",\"class\":null}]}', 'Farm data conversion', NULL),
('2', '2026-10-26 17:24:44', NULL, NULL, NULL, 'cli', 'CLI', '2', NULL, 'inv', 'inv.adjust', 'create', 'transaction', '2', 'Inventory Adjustment ADJ-00002', '0.00', NULL, '{\"txn_type\":\"inventory_adjustment\",\"txn_no\":\"ADJ-00002\",\"txn_date\":\"2026-10-27\",\"due_date\":null,\"ref_no\":\"OPENING\",\"payee_name\":null,\"site_id\":2,\"site2_id\":null,\"terms_id\":null,\"sales_rep_id\":null,\"memo\":\"Opening stock carried over from the farm\'s inventory\",\"subtotal\":\"0.00\",\"tax_total\":\"0.00\",\"discount_amount\":\"0.00\",\"withholding_amount\":\"0.00\",\"total\":\"0.00\",\"status\":\"open\",\"is_pending\":0,\"is_voided\":0,\"receipt_no\":null,\"process_type\":null,\"alloc_method\":null,\"process_formula_id\":null,\"process_batches\":null,\"customer\":null,\"vendor\":null,\"account\":\"Opening Balance Equity\",\"class\":null,\"other_name\":null,\"lines\":[{\"line_kind\":\"item\",\"item\":\"FEED-0001\",\"account\":null,\"description\":\"Opening stock (legacy_feeds #96)\",\"qty\":\"125.0000\",\"rate\":\"54.8000\",\"discount_amount\":\"0.00\",\"amount\":\"0.00\",\"tax_amount\":\"0.00\",\"site_id\":2,\"is_billable\":0,\"output_role\":null,\"alloc_basis\":\"0.0000\",\"class\":null},{\"line_kind\":\"item\",\"item\":\"FEED-0002\",\"account\":null,\"description\":\"Opening stock (legacy_feeds #97)\",\"qty\":\"700.0000\",\"rate\":\"38.8000\",\"discount_amount\":\"0.00\",\"amount\":\"0.00\",\"tax_amount\":\"0.00\",\"site_id\":2,\"is_billable\":0,\"output_role\":null,\"alloc_basis\":\"0.0000\",\"class\":null},{\"line_kind\":\"item\",\"item\":\"FEED-0001\",\"account\":null,\"description\":\"Opening stock (legacy_feeds #98)\",\"qty\":\"200.0000\",\"rate\":\"54.8000\",\"discount_amount\":\"0.00\",\"amount\":\"0.00\",\"tax_amount\":\"0.00\",\"site_id\":2,\"is_billable\":0,\"output_role\":null,\"alloc_basis\":\"0.0000\",\"class\":null},{\"line_kind\":\"item\",\"item\":\"FEED-0003\",\"account\":null,\"description\":\"Opening stock (legacy_feeds #99)\",\"qty\":\"700.0000\",\"rate\":\"40.8000\",\"discount_amount\":\"0.00\",\"amount\":\"0.00\",\"tax_amount\":\"0.00\",\"site_id\":2,\"is_billable\":0,\"output_role\":null,\"alloc_basis\":\"0.0000\",\"class\":null}]}', 'Farm data conversion', NULL),
('3', '2026-10-26 17:24:44', NULL, NULL, NULL, 'cli', 'CLI', NULL, NULL, 'coa', 'coa.journal', 'create', 'transaction', '3', 'Journal Entry JE-00001', '1060500.00', NULL, '{\"txn_type\":\"journal\",\"txn_no\":\"JE-00001\",\"txn_date\":\"2026-10-27\",\"due_date\":null,\"ref_no\":\"OPENING\",\"payee_name\":null,\"site_id\":null,\"site2_id\":null,\"terms_id\":null,\"sales_rep_id\":null,\"memo\":\"Opening book value of the animals on the farm\",\"subtotal\":\"0.00\",\"tax_total\":\"0.00\",\"discount_amount\":\"0.00\",\"withholding_amount\":\"0.00\",\"total\":\"1060500.00\",\"status\":\"open\",\"is_pending\":0,\"is_voided\":0,\"receipt_no\":null,\"process_type\":null,\"alloc_method\":null,\"process_formula_id\":null,\"process_batches\":null,\"customer\":null,\"vendor\":null,\"account\":null,\"class\":null,\"other_name\":null,\"lines\":[{\"line_kind\":\"journal\",\"item\":null,\"account\":\"1250\",\"description\":\"171 animals on the farm\",\"qty\":\"0.0000\",\"rate\":\"0.0000\",\"discount_amount\":\"0.00\",\"amount\":\"1060500.00\",\"tax_amount\":\"0.00\",\"site_id\":null,\"is_billable\":0,\"output_role\":null,\"alloc_basis\":\"0.0000\",\"class\":null},{\"line_kind\":\"journal\",\"item\":null,\"account\":\"3900\",\"description\":\"Opening book value of livestock\",\"qty\":\"0.0000\",\"rate\":\"0.0000\",\"discount_amount\":\"0.00\",\"amount\":\"-1060500.00\",\"tax_amount\":\"0.00\",\"site_id\":null,\"is_billable\":0,\"output_role\":null,\"alloc_basis\":\"0.0000\",\"class\":null}]}', 'Farm data conversion', NULL);

-- ----------------------------
-- Table structure for backup_log
-- ----------------------------
DROP TABLE IF EXISTS `backup_log`;
CREATE TABLE `backup_log` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `action` varchar(10) NOT NULL,
  `file_name` varchar(190) NOT NULL,
  `file_size` bigint(20) unsigned NOT NULL DEFAULT 0,
  `tables_count` int(11) NOT NULL DEFAULT 0,
  `rows_count` int(11) NOT NULL DEFAULT 0,
  `note` varchar(255) DEFAULT NULL,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ix_bl_action` (`action`,`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for bank_reconciliations
-- ----------------------------
DROP TABLE IF EXISTS `bank_reconciliations`;
CREATE TABLE `bank_reconciliations` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `account_id` int(10) unsigned NOT NULL,
  `statement_date` date NOT NULL,
  `beginning_balance` decimal(15,2) NOT NULL DEFAULT 0.00,
  `ending_balance` decimal(15,2) NOT NULL DEFAULT 0.00,
  `cleared_balance` decimal(15,2) NOT NULL DEFAULT 0.00,
  `difference` decimal(15,2) NOT NULL DEFAULT 0.00,
  `service_charge_txn_id` bigint(20) unsigned DEFAULT NULL,
  `interest_txn_id` bigint(20) unsigned DEFAULT NULL,
  `service_charge` decimal(15,2) NOT NULL DEFAULT 0.00,
  `service_date` date DEFAULT NULL,
  `service_account_id` int(10) unsigned DEFAULT NULL,
  `interest_earned` decimal(15,2) NOT NULL DEFAULT 0.00,
  `interest_date` date DEFAULT NULL,
  `interest_account_id` int(10) unsigned DEFAULT NULL,
  `class_id` int(10) unsigned DEFAULT NULL,
  `status` enum('in_progress','completed') NOT NULL DEFAULT 'in_progress',
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `completed_by` int(10) unsigned DEFAULT NULL,
  `completed_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ix_br_account` (`account_id`,`statement_date`),
  CONSTRAINT `fk_br_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for billing_groups
-- ----------------------------
DROP TABLE IF EXISTS `billing_groups`;
CREATE TABLE `billing_groups` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(60) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for breeds
-- ----------------------------
DROP TABLE IF EXISTS `breeds`;
CREATE TABLE `breeds` (
  `BREED_ID` int(11) NOT NULL AUTO_INCREMENT,
  `BREED_NAME` varchar(200) NOT NULL,
  `ANIMAL_TYPE_ID` int(11) DEFAULT NULL,
  PRIMARY KEY (`BREED_ID`) USING BTREE,
  KEY `idx_breed_name` (`BREED_NAME`(191)) USING BTREE,
  KEY `ANIMAL_TYPE_ID` (`ANIMAL_TYPE_ID`) USING BTREE,
  CONSTRAINT `breeds_ibfk_1` FOREIGN KEY (`ANIMAL_TYPE_ID`) REFERENCES `animal_type` (`ANIMAL_TYPE_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Records of breeds
-- ----------------------------
INSERT INTO `breeds` (`BREED_ID`, `BREED_NAME`, `ANIMAL_TYPE_ID`) VALUES
('16', 'Duroc', '12'),
('17', 'CP - Sow', '12'),
('18', 'CP - Boar', '12'),
('19', 'Large White', '12'),
('20', 'PIC', '12');

-- ----------------------------
-- Table structure for budgets
-- ----------------------------
DROP TABLE IF EXISTS `budgets`;
CREATE TABLE `budgets` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `kind` varchar(10) NOT NULL DEFAULT 'pl',
  `fiscal_year` smallint(6) NOT NULL,
  `start_month` tinyint(4) NOT NULL DEFAULT 1,
  `class_id` int(10) unsigned DEFAULT NULL,
  `customer_id` int(10) unsigned DEFAULT NULL,
  `notes` varchar(255) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_budget` (`kind`,`fiscal_year`,`name`),
  KEY `ix_budget_class` (`class_id`),
  KEY `ix_budget_customer` (`customer_id`),
  CONSTRAINT `fk_budget_class` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`),
  CONSTRAINT `fk_budget_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for budget_lines
-- ----------------------------
DROP TABLE IF EXISTS `budget_lines`;
CREATE TABLE `budget_lines` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `budget_id` int(10) unsigned NOT NULL,
  `account_id` int(10) unsigned NOT NULL,
  `customer_id` int(10) unsigned DEFAULT NULL,
  `period_month` tinyint(4) NOT NULL,
  `amount` decimal(15,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_budget_line` (`budget_id`,`account_id`,`customer_id`,`period_month`),
  KEY `ix_bl_account` (`account_id`),
  KEY `fk_bl_customer` (`customer_id`),
  CONSTRAINT `fk_bl_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`),
  CONSTRAINT `fk_bl_budget` FOREIGN KEY (`budget_id`) REFERENCES `budgets` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_bl_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for buildings
-- ----------------------------
DROP TABLE IF EXISTS `buildings`;
CREATE TABLE `buildings` (
  `BUILDING_ID` int(11) NOT NULL AUTO_INCREMENT,
  `BUILDING_NAME` varchar(200) NOT NULL,
  `LOCATION_ID` int(11) NOT NULL,
  `UPDATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`BUILDING_ID`) USING BTREE,
  KEY `idx_building_name` (`BUILDING_NAME`(191)) USING BTREE,
  KEY `LOCATION_ID` (`LOCATION_ID`) USING BTREE,
  CONSTRAINT `buildings_ibfk_1` FOREIGN KEY (`LOCATION_ID`) REFERENCES `locations` (`LOCATION_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Records of buildings
-- ----------------------------
INSERT INTO `buildings` (`BUILDING_ID`, `BUILDING_NAME`, `LOCATION_ID`, `UPDATED_AT`) VALUES
('14', 'Building 1', '14', '2026-03-16 14:22:08'),
('15', 'Building 2', '14', '2026-03-16 14:22:29'),
('16', 'Breeding Bldg 1', '14', '2026-03-16 14:22:55'),
('17', 'Building 1', '15', '2026-03-23 18:28:50'),
('18', 'Building 2', '15', '2026-05-30 16:38:33');

-- ----------------------------
-- Table structure for check_ups
-- ----------------------------
DROP TABLE IF EXISTS `check_ups`;
CREATE TABLE `check_ups` (
  `CHECK_UP_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_ID` bigint(20) NOT NULL,
  `VET_NAME` varchar(100) NOT NULL,
  `CHECKUP_DATE` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `REMARKS` varchar(255) DEFAULT NULL,
  `COST` decimal(10,2) DEFAULT 0.00,
  `DATE_UPDATED` datetime DEFAULT NULL,
  PRIMARY KEY (`CHECK_UP_ID`) USING BTREE,
  KEY `idx_animal_checkup` (`ANIMAL_ID`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Table structure for classes
-- ----------------------------
DROP TABLE IF EXISTS `classes`;
CREATE TABLE `classes` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(80) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_classes_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for concerns
-- ----------------------------
DROP TABLE IF EXISTS `concerns`;
CREATE TABLE `concerns` (
  `CONCERN_ID` int(11) NOT NULL AUTO_INCREMENT,
  `USER_ID` int(11) NOT NULL,
  `CATEGORY` varchar(100) NOT NULL,
  `PRIORITY` varchar(50) NOT NULL DEFAULT 'Medium',
  `SUBJECT` varchar(255) NOT NULL,
  `DESCRIPTION` text NOT NULL,
  `STATUS` varchar(50) NOT NULL DEFAULT 'Pending',
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `UPDATED_AT` datetime DEFAULT NULL,
  PRIMARY KEY (`CONCERN_ID`) USING BTREE,
  KEY `user_id_idx` (`USER_ID`) USING BTREE,
  KEY `status_idx` (`STATUS`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Records of concerns
-- ----------------------------
INSERT INTO `concerns` (`CONCERN_ID`, `USER_ID`, `CATEGORY`, `PRIORITY`, `SUBJECT`, `DESCRIPTION`, `STATUS`, `CREATED_AT`, `UPDATED_AT`) VALUES
('1', '2', 'Animal Health Alert', 'Critical', 'ASF', '[ THIS IS FOR TEST ONLY ] \r\nCP-1001 have ASF', 'Pending', '2026-03-29 09:57:29', NULL);

-- ----------------------------
-- Table structure for cost_transfers
-- ----------------------------
DROP TABLE IF EXISTS `cost_transfers`;
CREATE TABLE `cost_transfers` (
  `TRANSFER_ID` int(11) NOT NULL AUTO_INCREMENT,
  `SOW_ID` int(11) NOT NULL,
  `BOAR_ID` int(11) DEFAULT NULL,
  `SOW_COST` decimal(10,2) DEFAULT 0.00,
  `BOAR_COST` decimal(10,2) DEFAULT 0.00,
  `TOTAL_AMOUNT` decimal(10,2) NOT NULL,
  `PIGLET_COUNT` int(11) NOT NULL,
  `COST_PER_HEAD` decimal(10,2) NOT NULL,
  `TRANSFER_DATE` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `CREATED_BY` int(11) DEFAULT 1,
  PRIMARY KEY (`TRANSFER_ID`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Table structure for customers
-- ----------------------------
DROP TABLE IF EXISTS `customers`;
CREATE TABLE `customers` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `parent_id` int(10) unsigned DEFAULT NULL,
  `name` varchar(120) NOT NULL,
  `company_name` varchar(120) DEFAULT NULL,
  `contact_person` varchar(120) DEFAULT NULL,
  `phone` varchar(40) DEFAULT NULL,
  `mobile` varchar(40) DEFAULT NULL,
  `email` varchar(120) DEFAULT NULL,
  `billing_address` varchar(255) DEFAULT NULL,
  `shipping_address` varchar(255) DEFAULT NULL,
  `tin` varchar(30) DEFAULT NULL,
  `wht_ids` varchar(100) DEFAULT NULL,
  `terms_id` int(10) unsigned DEFAULT NULL,
  `credit_limit` decimal(15,2) NOT NULL DEFAULT 0.00,
  `price_level_id` int(10) unsigned DEFAULT NULL,
  `tax_code_id` int(10) unsigned DEFAULT NULL,
  `payment_method_id` int(10) unsigned DEFAULT NULL,
  `customer_type_id` int(10) unsigned DEFAULT NULL,
  `sales_rep_id` int(10) unsigned DEFAULT NULL,
  `billing_group_id` int(10) unsigned DEFAULT NULL,
  `allow_pos_charge` tinyint(1) NOT NULL DEFAULT 0,
  `notes` text DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ix_customers_name` (`name`),
  KEY `fk_cust_parent` (`parent_id`),
  KEY `fk_cust_terms` (`terms_id`),
  KEY `fk_cust_pl` (`price_level_id`),
  KEY `fk_cust_tax` (`tax_code_id`),
  KEY `fk_cust_pm` (`payment_method_id`),
  KEY `fk_cust_type` (`customer_type_id`),
  KEY `fk_cust_rep` (`sales_rep_id`),
  KEY `fk_cust_bg` (`billing_group_id`),
  CONSTRAINT `fk_cust_bg` FOREIGN KEY (`billing_group_id`) REFERENCES `billing_groups` (`id`),
  CONSTRAINT `fk_cust_parent` FOREIGN KEY (`parent_id`) REFERENCES `customers` (`id`),
  CONSTRAINT `fk_cust_pl` FOREIGN KEY (`price_level_id`) REFERENCES `price_levels` (`id`),
  CONSTRAINT `fk_cust_pm` FOREIGN KEY (`payment_method_id`) REFERENCES `payment_methods` (`id`),
  CONSTRAINT `fk_cust_rep` FOREIGN KEY (`sales_rep_id`) REFERENCES `sales_reps` (`id`),
  CONSTRAINT `fk_cust_tax` FOREIGN KEY (`tax_code_id`) REFERENCES `tax_codes` (`id`),
  CONSTRAINT `fk_cust_terms` FOREIGN KEY (`terms_id`) REFERENCES `terms` (`id`),
  CONSTRAINT `fk_cust_type` FOREIGN KEY (`customer_type_id`) REFERENCES `customer_types` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of customers
-- ----------------------------
INSERT INTO `customers` (`id`, `parent_id`, `name`, `company_name`, `contact_person`, `phone`, `mobile`, `email`, `billing_address`, `shipping_address`, `tin`, `wht_ids`, `terms_id`, `credit_limit`, `price_level_id`, `tax_code_id`, `payment_method_id`, `customer_type_id`, `sales_rep_id`, `billing_group_id`, `allow_pos_charge`, `notes`, `is_active`, `created_at`, `updated_at`) VALUES
('1', NULL, 'N/A', 'N/A', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '0.00', NULL, NULL, NULL, '1', NULL, NULL, '0', 'Buyer from the farm system', '1', '2026-10-26 17:24:44', NULL);

-- ----------------------------
-- Table structure for customer_types
-- ----------------------------
DROP TABLE IF EXISTS `customer_types`;
CREATE TABLE `customer_types` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(60) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of customer_types
-- ----------------------------
INSERT INTO `customer_types` (`id`, `name`) VALUES
('1', 'Livestock Buyer'),
('2', 'Trader'),
('3', 'Meat Processor'),
('4', 'Retail'),
('5', 'Government');

-- ----------------------------
-- Table structure for default_accounts
-- ----------------------------
DROP TABLE IF EXISTS `default_accounts`;
CREATE TABLE `default_accounts` (
  `setting_key` varchar(40) NOT NULL,
  `label` varchar(120) NOT NULL,
  `module` varchar(20) NOT NULL,
  `account_id` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`setting_key`),
  KEY `fk_da_account` (`account_id`),
  CONSTRAINT `fk_da_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of default_accounts
-- ----------------------------
INSERT INTO `default_accounts` (`setting_key`, `label`, `module`, `account_id`) VALUES
('ap', 'Accounts Payable', 'vend', '33'),
('ar', 'Accounts Receivable', 'cust', '8'),
('card_clearing', 'Card Clearing', 'pos', '6'),
('cash_on_hand', 'Cash on Hand (Register)', 'pos', '2'),
('cash_over_short', 'Cash Over and Short', 'pos', '79'),
('cogs', 'Cost of Goods Sold', 'inv', '58'),
('cvat_withheld', 'Creditable VAT Withheld', 'cust', '18'),
('cwt', 'Creditable Withholding Tax', 'cust', '17'),
('default_expense', 'Default Purchases / Expense', 'vend', '75'),
('ewallet_clearing', 'E-wallet Clearing', 'pos', '7'),
('finance_charge_income', 'Finance Charge Income', 'cust', '54'),
('gain_loss_disposal', 'Gain / Loss on Disposal of Assets', 'fa', '56'),
('group_price_variance', 'Item Group Price Variance', 'inv', '52'),
('input_tax', 'Input Tax', 'vend', '16'),
('interest_income', 'Interest Income', 'bank', '55'),
('inventory_adjustment', 'Inventory Adjustment (Shrinkage)', 'inv', '61'),
('inventory_asset', 'Inventory Asset', 'inv', '10'),
('livestock', 'Livestock (feed, medicine, vaccine and vitamin costs; animals bought)', 'farm', '15'),
('livestock_cogs', 'Cost of Livestock Sold', 'farm', '59'),
('livestock_mortality', 'Livestock Mortality Loss', 'farm', '63'),
('livestock_sales', 'Sales of Livestock', 'farm', '46'),
('merchant_fees', 'Bank / Merchant Charges', 'bank', '72'),
('mortality_recovery', 'Recovery from Dead Animals (carcass sold)', 'farm', '57'),
('opening_equity', 'Opening Balance Equity', 'coa', '45'),
('output_tax', 'Output Tax', 'cust', '35'),
('processing_absorbed', 'Processing Labor & Overhead Absorbed', 'inv', '62'),
('processing_variance', 'Processing / Disassembly Variance', 'inv', '61'),
('purchase_discounts', 'Purchase Discounts', 'vend', '60'),
('reimbursable_income', 'Reimbursable Expense Income', 'cust', '53'),
('retained_earnings', 'Retained Earnings', 'coa', '44'),
('sales_discounts', 'Sales Discounts', 'cust', '51'),
('sales_income', 'Default Sales Income', 'cust', '47'),
('sales_returns', 'Sales Returns and Allowances', 'cust', '50'),
('undeposited_funds', 'Undeposited Funds', 'cust', '5'),
('vat_withheld_payable', 'VAT Withheld Payable', 'vend', '37'),
('vendor_advances', 'Advances to Suppliers', 'vend', '20'),
('wht_payable', 'Withholding Tax Payable (Expanded)', 'vend', '36');

-- ----------------------------
-- Table structure for diseases
-- ----------------------------
DROP TABLE IF EXISTS `diseases`;
CREATE TABLE `diseases` (
  `DISEASE_ID` int(11) NOT NULL AUTO_INCREMENT,
  `DISEASE_NAME` varchar(200) NOT NULL,
  `SYMPTOMS` varchar(2000) DEFAULT NULL,
  `NOTES` varchar(2000) DEFAULT NULL,
  PRIMARY KEY (`DISEASE_ID`) USING BTREE,
  KEY `idx_disease_name` (`DISEASE_NAME`(191)) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Table structure for disease_treatments
-- ----------------------------
DROP TABLE IF EXISTS `disease_treatments`;
CREATE TABLE `disease_treatments` (
  `TREATMENT_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_ID` int(11) NOT NULL,
  `DISEASE_ID` int(11) NOT NULL,
  `VET_ID` int(11) DEFAULT NULL,
  `TREATMENT_DATE` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `NOTES` varchar(4000) DEFAULT NULL,
  PRIMARY KEY (`TREATMENT_ID`) USING BTREE,
  KEY `ANIMAL_ID` (`ANIMAL_ID`) USING BTREE,
  KEY `DISEASE_ID` (`DISEASE_ID`) USING BTREE,
  CONSTRAINT `disease_treatments_ibfk_1` FOREIGN KEY (`ANIMAL_ID`) REFERENCES `animal_records` (`ANIMAL_ID`),
  CONSTRAINT `disease_treatments_ibfk_2` FOREIGN KEY (`DISEASE_ID`) REFERENCES `diseases` (`DISEASE_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Table structure for employees
-- ----------------------------
DROP TABLE IF EXISTS `employees`;
CREATE TABLE `employees` (
  `EMPLOYEE_ID` int(11) NOT NULL AUTO_INCREMENT,
  `EMPLOYEE_CODE` int(11) NOT NULL,
  `FULL_NAME` varchar(100) NOT NULL,
  `POSITION` varchar(50) NOT NULL,
  `CONTACT_NO` varchar(20) DEFAULT NULL,
  `HIRE_DATE` date DEFAULT NULL,
  `STATUS` enum('Active','Inactive') DEFAULT 'Active',
  PRIMARY KEY (`EMPLOYEE_ID`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Table structure for entity_notes
-- ----------------------------
DROP TABLE IF EXISTS `entity_notes`;
CREATE TABLE `entity_notes` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `entity_type` enum('customer','vendor','item') NOT NULL,
  `entity_id` int(10) unsigned NOT NULL,
  `note` text NOT NULL,
  `is_todo` tinyint(1) NOT NULL DEFAULT 0,
  `due_date` date DEFAULT NULL,
  `is_done` tinyint(1) NOT NULL DEFAULT 0,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ix_notes_entity` (`entity_type`,`entity_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for event_schedules
-- ----------------------------
DROP TABLE IF EXISTS `event_schedules`;
CREATE TABLE `event_schedules` (
  `EVENT_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_ID` int(11) NOT NULL,
  `EVENT_TYPE` varchar(50) NOT NULL,
  `ITEM_ID` int(11) DEFAULT NULL,
  `LEGACY_ITEM_ID` int(11) DEFAULT NULL COMMENT 'stock row before the books',
  `START_DATE` datetime NOT NULL,
  `END_DATE` datetime DEFAULT NULL,
  `INTERVAL_DAYS` int(11) DEFAULT NULL,
  `STATUS` enum('Pending','Done','Cancelled','Archived') DEFAULT 'Pending',
  `COMPLETED_AT` datetime DEFAULT NULL,
  `IS_ACTIVE` tinyint(1) DEFAULT 1,
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`EVENT_ID`) USING BTREE,
  KEY `ANIMAL_ID` (`ANIMAL_ID`) USING BTREE,
  CONSTRAINT `event_schedules_ibfk_1` FOREIGN KEY (`ANIMAL_ID`) REFERENCES `animal_records` (`ANIMAL_ID`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Table structure for farm_roles
-- ----------------------------
DROP TABLE IF EXISTS `farm_roles`;
CREATE TABLE `farm_roles` (
  `ROLE_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ROLE_NAME` varchar(100) NOT NULL,
  `DESCRIPTION` text DEFAULT NULL,
  PRIMARY KEY (`ROLE_ID`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Records of farm_roles
-- ----------------------------
INSERT INTO `farm_roles` (`ROLE_ID`, `ROLE_NAME`, `DESCRIPTION`) VALUES
('1', 'Farm Manager', 'Oversees overall farm operations.');

-- ----------------------------
-- Table structure for farm_transactions
-- ----------------------------
DROP TABLE IF EXISTS `farm_transactions`;
CREATE TABLE `farm_transactions` (
  `TRANS_ID` int(11) NOT NULL AUTO_INCREMENT,
  `TRANS_TYPE_ID` int(11) NOT NULL,
  `TRANS_DATE` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `ANIMAL_ID` int(11) DEFAULT NULL,
  `TAG_NO` varchar(100) DEFAULT NULL,
  `LOCATION_ID` int(11) NOT NULL,
  `BUILDING_ID` int(11) DEFAULT NULL,
  `PEN_ID` int(11) DEFAULT NULL,
  `ITEM_ID` int(11) DEFAULT NULL,
  `QTY` int(11) DEFAULT NULL,
  `UNIT_ID` int(11) DEFAULT NULL,
  `FEES` decimal(12,2) DEFAULT NULL,
  `REMARKS` varchar(2000) DEFAULT NULL,
  `CREATED_BY` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`TRANS_ID`) USING BTREE,
  KEY `TRANS_TYPE_ID` (`TRANS_TYPE_ID`) USING BTREE,
  KEY `ANIMAL_ID` (`ANIMAL_ID`) USING BTREE,
  KEY `LOCATION_ID` (`LOCATION_ID`) USING BTREE,
  KEY `BUILDING_ID` (`BUILDING_ID`) USING BTREE,
  KEY `PEN_ID` (`PEN_ID`) USING BTREE,
  KEY `ITEM_ID` (`ITEM_ID`) USING BTREE,
  CONSTRAINT `farm_transactions_ibfk_1` FOREIGN KEY (`TRANS_TYPE_ID`) REFERENCES `transaction_types` (`TRANS_TYPE_ID`),
  CONSTRAINT `farm_transactions_ibfk_2` FOREIGN KEY (`ANIMAL_ID`) REFERENCES `animal_records` (`ANIMAL_ID`),
  CONSTRAINT `farm_transactions_ibfk_3` FOREIGN KEY (`LOCATION_ID`) REFERENCES `locations` (`LOCATION_ID`),
  CONSTRAINT `farm_transactions_ibfk_4` FOREIGN KEY (`BUILDING_ID`) REFERENCES `buildings` (`BUILDING_ID`),
  CONSTRAINT `farm_transactions_ibfk_5` FOREIGN KEY (`PEN_ID`) REFERENCES `pens` (`PEN_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Table structure for fcr_configurations
-- ----------------------------
DROP TABLE IF EXISTS `fcr_configurations`;
CREATE TABLE `fcr_configurations` (
  `CONFIG_ID` int(11) NOT NULL AUTO_INCREMENT,
  `CONFIG_TYPE` enum('Individual','Location','Building','Pen','Age') NOT NULL,
  `LOCATION_ID` int(11) DEFAULT NULL,
  `BUILDING_ID` int(11) DEFAULT NULL,
  `PEN_ID` int(11) DEFAULT NULL,
  `ANIMAL_ID` int(11) DEFAULT NULL,
  `MIN_AGE_DAYS` int(11) DEFAULT NULL,
  `MAX_AGE_DAYS` int(11) DEFAULT NULL,
  `TARGET_FCR` decimal(5,2) NOT NULL,
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`CONFIG_ID`) USING BTREE,
  KEY `idx_hierarchy` (`LOCATION_ID`,`BUILDING_ID`,`PEN_ID`) USING BTREE,
  KEY `idx_animal` (`ANIMAL_ID`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Table structure for feed_transactions
-- ----------------------------
DROP TABLE IF EXISTS `feed_transactions`;
CREATE TABLE `feed_transactions` (
  `FT_ID` int(11) NOT NULL AUTO_INCREMENT,
  `FEED_ID` int(11) NOT NULL,
  `ANIMAL_ID` int(11) NOT NULL,
  `TRANSACTION_DATE` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `REMARKS` varchar(255) DEFAULT NULL,
  `QUANTITY_KG` decimal(10,3) DEFAULT NULL,
  `TRANSACTION_COST` decimal(12,2) DEFAULT NULL,
  `BATCH_ID` varchar(50) DEFAULT NULL,
  `ACCT_TXN_ID` int(11) DEFAULT NULL COMMENT 'the inventory adjustment in the books (transactions.id)',
  `LEGACY_FEED_ID` int(11) DEFAULT NULL COMMENT 'feed stock row before the books (legacy_feeds)',
  `LOCATION_ID` int(11) DEFAULT NULL COMMENT 'farm location the feed was taken from',
  PRIMARY KEY (`FT_ID`) USING BTREE,
  KEY `idx_feed_id` (`FEED_ID`) USING BTREE,
  KEY `idx_animal_id` (`ANIMAL_ID`) USING BTREE,
  KEY `BATCH_ID` (`BATCH_ID`) USING BTREE,
  KEY `ix_ft_txn` (`ACCT_TXN_ID`),
  CONSTRAINT `feed_transactions_ibfk_2` FOREIGN KEY (`ANIMAL_ID`) REFERENCES `animal_records` (`ANIMAL_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Table structure for fixed_assets
-- ----------------------------
DROP TABLE IF EXISTS `fixed_assets`;
CREATE TABLE `fixed_assets` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `asset_no` varchar(30) NOT NULL,
  `description` varchar(160) NOT NULL,
  `category_id` int(10) unsigned NOT NULL,
  `location` varchar(120) DEFAULT NULL,
  `location_id` int(10) unsigned DEFAULT NULL,
  `site_id` int(10) unsigned DEFAULT NULL,
  `class_id` int(10) unsigned DEFAULT NULL,
  `serial_no` varchar(60) DEFAULT NULL,
  `vendor_id` int(10) unsigned DEFAULT NULL,
  `acquisition_date` date NOT NULL,
  `cost` decimal(15,2) NOT NULL,
  `salvage_value` decimal(15,2) NOT NULL DEFAULT 0.00,
  `useful_life_years` decimal(5,2) NOT NULL,
  `method` enum('straight_line','declining_balance','units_of_production','syd') NOT NULL,
  `db_multiplier` decimal(4,2) NOT NULL DEFAULT 2.00,
  `total_units` decimal(15,2) DEFAULT NULL,
  `unit_label` varchar(30) DEFAULT NULL,
  `basis_date` date DEFAULT NULL,
  `basis_nbv` decimal(15,2) DEFAULT NULL,
  `basis_life_months` int(11) DEFAULT NULL,
  `opening_accum_dep` decimal(15,2) NOT NULL DEFAULT 0.00,
  `opening_through` date DEFAULT NULL,
  `acquisition_txn_id` bigint(20) unsigned DEFAULT NULL,
  `status` enum('active','fully_depreciated','disposed') NOT NULL DEFAULT 'active',
  `disposal_date` date DEFAULT NULL,
  `disposal_proceeds` decimal(15,2) DEFAULT NULL,
  `disposal_txn_id` bigint(20) unsigned DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `current_meter` decimal(15,2) DEFAULT NULL,
  `meter_unit` varchar(20) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_fa_no` (`asset_no`),
  KEY `ix_fa_location` (`location_id`),
  KEY `ix_fa_class` (`class_id`),
  KEY `fk_fa_cat` (`category_id`),
  KEY `fk_fa_site` (`site_id`),
  KEY `fk_fa_vendor` (`vendor_id`),
  KEY `fk_fa_acq` (`acquisition_txn_id`),
  KEY `fk_fa_disp` (`disposal_txn_id`),
  CONSTRAINT `fk_fa_acq` FOREIGN KEY (`acquisition_txn_id`) REFERENCES `transactions` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_fa_cat` FOREIGN KEY (`category_id`) REFERENCES `asset_categories` (`id`),
  CONSTRAINT `fk_fa_class` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`),
  CONSTRAINT `fk_fa_disp` FOREIGN KEY (`disposal_txn_id`) REFERENCES `transactions` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_fa_location` FOREIGN KEY (`location_id`) REFERENCES `asset_locations` (`id`),
  CONSTRAINT `fk_fa_site` FOREIGN KEY (`site_id`) REFERENCES `sites` (`id`),
  CONSTRAINT `fk_fa_vendor` FOREIGN KEY (`vendor_id`) REFERENCES `vendors` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for import_batches
-- ----------------------------
DROP TABLE IF EXISTS `import_batches`;
CREATE TABLE `import_batches` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `import_type` varchar(40) NOT NULL,
  `file_name` varchar(190) DEFAULT NULL,
  `rows_total` int(11) NOT NULL DEFAULT 0,
  `rows_ok` int(11) NOT NULL DEFAULT 0,
  `rows_failed` int(11) NOT NULL DEFAULT 0,
  `created_ids` longtext DEFAULT NULL,
  `messages` longtext DEFAULT NULL,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ix_ib_type` (`import_type`,`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for inventory_movements
-- ----------------------------
DROP TABLE IF EXISTS `inventory_movements`;
CREATE TABLE `inventory_movements` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `txn_id` bigint(20) unsigned NOT NULL,
  `txn_line_id` bigint(20) unsigned DEFAULT NULL,
  `txn_date` date NOT NULL,
  `item_id` int(10) unsigned NOT NULL,
  `site_id` int(10) unsigned NOT NULL,
  `qty` decimal(15,4) NOT NULL DEFAULT 0.0000,
  `unit_cost` decimal(15,4) NOT NULL DEFAULT 0.0000,
  `total_cost` decimal(15,2) NOT NULL DEFAULT 0.00,
  `qty_after` decimal(15,4) NOT NULL DEFAULT 0.0000,
  `avg_after` decimal(15,4) NOT NULL DEFAULT 0.0000,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ix_im_item_date` (`item_id`,`txn_date`),
  KEY `ix_im_txn` (`txn_id`),
  KEY `fk_im_site` (`site_id`),
  CONSTRAINT `fk_im_item` FOREIGN KEY (`item_id`) REFERENCES `items` (`id`),
  CONSTRAINT `fk_im_site` FOREIGN KEY (`site_id`) REFERENCES `sites` (`id`),
  CONSTRAINT `fk_im_txn` FOREIGN KEY (`txn_id`) REFERENCES `transactions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of inventory_movements
-- ----------------------------
INSERT INTO `inventory_movements` (`id`, `txn_id`, `txn_line_id`, `txn_date`, `item_id`, `site_id`, `qty`, `unit_cost`, `total_cost`, `qty_after`, `avg_after`, `created_at`) VALUES
('1', '1', '1', '2026-10-27', '3', '1', '375.0000', '54.8000', '20550.00', '375.0000', '54.8000', '2026-10-26 17:24:44'),
('2', '2', '2', '2026-10-27', '3', '2', '125.0000', '54.8000', '6850.00', '500.0000', '54.8000', '2026-10-26 17:24:44'),
('3', '2', '3', '2026-10-27', '4', '2', '700.0000', '38.8000', '27160.00', '700.0000', '38.8000', '2026-10-26 17:24:44'),
('4', '2', '4', '2026-10-27', '3', '2', '200.0000', '54.8000', '10960.00', '700.0000', '54.8000', '2026-10-26 17:24:44'),
('5', '2', '5', '2026-10-27', '5', '2', '700.0000', '40.8000', '28560.00', '700.0000', '40.8000', '2026-10-26 17:24:44');

-- ----------------------------
-- Table structure for items
-- ----------------------------
DROP TABLE IF EXISTS `items`;
CREATE TABLE `items` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `item_type` enum('service','inventory','non_inventory','assembly','other_charge','subtotal','group','discount','payment') NOT NULL,
  `code` varchar(40) NOT NULL,
  `barcode` varchar(60) DEFAULT NULL,
  `name` varchar(120) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `purchase_description` varchar(255) DEFAULT NULL,
  `category_id` int(10) unsigned DEFAULT NULL,
  `unit` varchar(20) DEFAULT NULL,
  `uom_set_id` int(10) unsigned DEFAULT NULL,
  `sales_uom_id` int(10) unsigned DEFAULT NULL,
  `purchase_uom_id` int(10) unsigned DEFAULT NULL,
  `cost` decimal(15,4) NOT NULL DEFAULT 0.0000,
  `avg_cost` decimal(15,4) NOT NULL DEFAULT 0.0000,
  `sales_price` decimal(15,4) NOT NULL DEFAULT 0.0000,
  `discount_pct` decimal(6,2) NOT NULL DEFAULT 0.00,
  `income_account_id` int(10) unsigned DEFAULT NULL,
  `cogs_account_id` int(10) unsigned DEFAULT NULL,
  `asset_account_id` int(10) unsigned DEFAULT NULL,
  `expense_account_id` int(10) unsigned DEFAULT NULL,
  `tax_code_id` int(10) unsigned DEFAULT NULL,
  `group_variance_account_id` int(10) unsigned DEFAULT NULL,
  `preferred_vendor_id` int(10) unsigned DEFAULT NULL,
  `reorder_point` decimal(15,4) NOT NULL DEFAULT 0.0000,
  `max_stock` decimal(15,4) NOT NULL DEFAULT 0.0000,
  `build_point` decimal(15,4) NOT NULL DEFAULT 0.0000,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_items_code` (`code`),
  KEY `ix_items_barcode` (`barcode`),
  KEY `fk_items_cat` (`category_id`),
  KEY `fk_items_inc` (`income_account_id`),
  KEY `fk_items_cogs` (`cogs_account_id`),
  KEY `fk_items_asset` (`asset_account_id`),
  KEY `fk_items_exp` (`expense_account_id`),
  KEY `fk_items_tax` (`tax_code_id`),
  KEY `fk_items_gvar` (`group_variance_account_id`),
  KEY `fk_items_vendor` (`preferred_vendor_id`),
  KEY `fk_items_uom` (`uom_set_id`),
  KEY `fk_items_suom` (`sales_uom_id`),
  KEY `fk_items_puom` (`purchase_uom_id`),
  CONSTRAINT `fk_items_asset` FOREIGN KEY (`asset_account_id`) REFERENCES `accounts` (`id`),
  CONSTRAINT `fk_items_cat` FOREIGN KEY (`category_id`) REFERENCES `item_categories` (`id`),
  CONSTRAINT `fk_items_cogs` FOREIGN KEY (`cogs_account_id`) REFERENCES `accounts` (`id`),
  CONSTRAINT `fk_items_exp` FOREIGN KEY (`expense_account_id`) REFERENCES `accounts` (`id`),
  CONSTRAINT `fk_items_gvar` FOREIGN KEY (`group_variance_account_id`) REFERENCES `accounts` (`id`),
  CONSTRAINT `fk_items_inc` FOREIGN KEY (`income_account_id`) REFERENCES `accounts` (`id`),
  CONSTRAINT `fk_items_puom` FOREIGN KEY (`purchase_uom_id`) REFERENCES `uom_units` (`id`),
  CONSTRAINT `fk_items_suom` FOREIGN KEY (`sales_uom_id`) REFERENCES `uom_units` (`id`),
  CONSTRAINT `fk_items_tax` FOREIGN KEY (`tax_code_id`) REFERENCES `tax_codes` (`id`),
  CONSTRAINT `fk_items_uom` FOREIGN KEY (`uom_set_id`) REFERENCES `uom_sets` (`id`),
  CONSTRAINT `fk_items_vendor` FOREIGN KEY (`preferred_vendor_id`) REFERENCES `vendors` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of items
-- ----------------------------
INSERT INTO `items` (`id`, `item_type`, `code`, `barcode`, `name`, `description`, `purchase_description`, `category_id`, `unit`, `uom_set_id`, `sales_uom_id`, `purchase_uom_id`, `cost`, `avg_cost`, `sales_price`, `discount_pct`, `income_account_id`, `cogs_account_id`, `asset_account_id`, `expense_account_id`, `tax_code_id`, `group_variance_account_id`, `preferred_vendor_id`, `reorder_point`, `max_stock`, `build_point`, `is_active`, `created_at`, `updated_at`) VALUES
('1', 'other_charge', 'FARM-LIVESTOCK', NULL, 'Sale of livestock', 'Sale of livestock (each animal on its own line)', NULL, '13', 'head', NULL, NULL, NULL, '0.0000', '0.0000', '0.0000', '0.00', '46', NULL, NULL, '59', '3', NULL, NULL, '0.0000', '0.0000', '0.0000', '1', '2026-10-26 17:24:44', NULL),
('2', 'other_charge', 'FARM-CARCASS', NULL, 'Sale of dead animal (carcass)', 'Amount recovered from a dead animal', NULL, '13', 'head', NULL, NULL, NULL, '0.0000', '0.0000', '0.0000', '0.00', '57', NULL, NULL, '63', '3', NULL, NULL, '0.0000', '0.0000', '0.0000', '1', '2026-10-26 17:24:44', NULL),
('3', 'inventory', 'FEED-0001', NULL, 'Vienovo Pre Starter', 'Vienovo Pre Starter', 'Vienovo Pre Starter', '1', 'kg', '2', NULL, NULL, '54.8000', '54.8000', '0.0000', '0.00', '47', '58', '11', NULL, NULL, NULL, NULL, '0.0000', '0.0000', '0.0000', '1', '2026-10-26 17:24:44', NULL),
('4', 'inventory', 'FEED-0002', NULL, 'Vienovo Grower', 'Vienovo Grower', 'Vienovo Grower', '1', 'kg', '2', NULL, NULL, '38.8000', '38.8000', '0.0000', '0.00', '47', '58', '11', NULL, NULL, NULL, NULL, '0.0000', '0.0000', '0.0000', '1', '2026-10-26 17:24:44', NULL),
('5', 'inventory', 'FEED-0003', NULL, 'Vienovo Starter', 'Vienovo Starter', 'Vienovo Starter', '1', 'kg', '2', NULL, NULL, '40.8000', '40.8000', '0.0000', '0.00', '47', '58', '11', NULL, NULL, NULL, NULL, '0.0000', '0.0000', '0.0000', '1', '2026-10-26 17:24:44', NULL);

-- ----------------------------
-- Table structure for item_categories
-- ----------------------------
DROP TABLE IF EXISTS `item_categories`;
CREATE TABLE `item_categories` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(60) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of item_categories
-- ----------------------------
INSERT INTO `item_categories` (`id`, `name`) VALUES
('1', 'Feeds & Feeding Supplies'),
('2', 'Medicines'),
('3', 'Vaccines'),
('4', 'Vitamins & Supplements'),
('5', 'Breeding & Reproduction'),
('6', 'Sanitation & Waste Management'),
('7', 'Housing & Facilities'),
('8', 'Farm Equipment & Tools'),
('9', 'Maintenance & Parts'),
('10', 'Utilities & Consumables'),
('11', 'Administration & Records'),
('12', 'Others'),
('13', 'Livestock');

-- ----------------------------
-- Table structure for item_components
-- ----------------------------
DROP TABLE IF EXISTS `item_components`;
CREATE TABLE `item_components` (
  `parent_item_id` int(10) unsigned NOT NULL,
  `component_item_id` int(10) unsigned NOT NULL,
  `qty` decimal(15,4) NOT NULL DEFAULT 1.0000,
  PRIMARY KEY (`parent_item_id`,`component_item_id`),
  KEY `fk_ic_comp` (`component_item_id`),
  CONSTRAINT `fk_ic_comp` FOREIGN KEY (`component_item_id`) REFERENCES `items` (`id`),
  CONSTRAINT `fk_ic_parent` FOREIGN KEY (`parent_item_id`) REFERENCES `items` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for item_group_sales
-- ----------------------------
DROP TABLE IF EXISTS `item_group_sales`;
CREATE TABLE `item_group_sales` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `txn_id` bigint(20) unsigned NOT NULL,
  `group_ref` int(10) unsigned NOT NULL DEFAULT 0,
  `group_item_id` int(10) unsigned NOT NULL,
  `txn_type` varchar(30) NOT NULL,
  `txn_date` date NOT NULL,
  `customer_id` int(10) unsigned DEFAULT NULL,
  `site_id` int(10) unsigned DEFAULT NULL,
  `terminal_id` int(10) unsigned DEFAULT NULL,
  `class_id` int(10) unsigned DEFAULT NULL,
  `sales_rep_id` int(10) unsigned DEFAULT NULL,
  `created_by` int(10) unsigned DEFAULT NULL,
  `qty` decimal(15,4) NOT NULL DEFAULT 0.0000,
  `group_price` decimal(15,4) NOT NULL DEFAULT 0.0000,
  `amount` decimal(15,2) NOT NULL DEFAULT 0.00,
  `consolidated` decimal(15,2) NOT NULL DEFAULT 0.00,
  `variance` decimal(15,2) NOT NULL DEFAULT 0.00,
  `tax_amount` decimal(15,2) NOT NULL DEFAULT 0.00,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ix_igs_txn` (`txn_id`),
  KEY `ix_igs_group` (`group_item_id`,`txn_date`),
  KEY `ix_igs_date` (`txn_type`,`txn_date`),
  CONSTRAINT `fk_igs_group` FOREIGN KEY (`group_item_id`) REFERENCES `items` (`id`),
  CONSTRAINT `fk_igs_txn` FOREIGN KEY (`txn_id`) REFERENCES `transactions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for item_site_stock
-- ----------------------------
DROP TABLE IF EXISTS `item_site_stock`;
CREATE TABLE `item_site_stock` (
  `item_id` int(10) unsigned NOT NULL,
  `site_id` int(10) unsigned NOT NULL,
  `qty_on_hand` decimal(15,4) NOT NULL DEFAULT 0.0000,
  PRIMARY KEY (`item_id`,`site_id`),
  KEY `fk_iss_site` (`site_id`),
  CONSTRAINT `fk_iss_item` FOREIGN KEY (`item_id`) REFERENCES `items` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_iss_site` FOREIGN KEY (`site_id`) REFERENCES `sites` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of item_site_stock
-- ----------------------------
INSERT INTO `item_site_stock` (`item_id`, `site_id`, `qty_on_hand`) VALUES
('3', '1', '375.0000'),
('3', '2', '325.0000'),
('4', '2', '700.0000'),
('5', '2', '700.0000');

-- ----------------------------
-- Table structure for journal_lines
-- ----------------------------
DROP TABLE IF EXISTS `journal_lines`;
CREATE TABLE `journal_lines` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `txn_id` bigint(20) unsigned NOT NULL,
  `txn_date` date NOT NULL,
  `account_id` int(10) unsigned NOT NULL,
  `debit` decimal(15,2) NOT NULL DEFAULT 0.00,
  `credit` decimal(15,2) NOT NULL DEFAULT 0.00,
  `customer_id` int(10) unsigned DEFAULT NULL,
  `vendor_id` int(10) unsigned DEFAULT NULL,
  `item_id` int(10) unsigned DEFAULT NULL,
  `site_id` int(10) unsigned DEFAULT NULL,
  `class_id` int(10) unsigned DEFAULT NULL,
  `other_name_id` int(10) unsigned DEFAULT NULL,
  `memo` varchar(255) DEFAULT NULL,
  `cleared` tinyint(1) NOT NULL DEFAULT 0,
  `reconciliation_id` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ix_jl_account_date` (`account_id`,`txn_date`),
  KEY `ix_jl_txn` (`txn_id`),
  KEY `ix_jl_customer` (`customer_id`),
  KEY `ix_jl_vendor` (`vendor_id`),
  KEY `ix_jl_class` (`class_id`,`txn_date`),
  KEY `ix_jl_other_name` (`other_name_id`),
  CONSTRAINT `fk_jl_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`),
  CONSTRAINT `fk_jl_class` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`),
  CONSTRAINT `fk_jl_other_name` FOREIGN KEY (`other_name_id`) REFERENCES `other_names` (`id`),
  CONSTRAINT `fk_jl_txn` FOREIGN KEY (`txn_id`) REFERENCES `transactions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of journal_lines
-- ----------------------------
INSERT INTO `journal_lines` (`id`, `txn_id`, `txn_date`, `account_id`, `debit`, `credit`, `customer_id`, `vendor_id`, `item_id`, `site_id`, `class_id`, `other_name_id`, `memo`, `cleared`, `reconciliation_id`, `created_at`) VALUES
('1', '1', '2026-10-27', '11', '20550.00', '0.00', NULL, NULL, '3', '1', NULL, NULL, 'Opening stock (legacy_feeds #95)', '0', NULL, '2026-10-26 17:24:44'),
('2', '1', '2026-10-27', '45', '0.00', '20550.00', NULL, NULL, '3', '1', NULL, NULL, 'Opening stock (legacy_feeds #95)', '0', NULL, '2026-10-26 17:24:44'),
('3', '2', '2026-10-27', '11', '6850.00', '0.00', NULL, NULL, '3', '2', NULL, NULL, 'Opening stock (legacy_feeds #96)', '0', NULL, '2026-10-26 17:24:44'),
('4', '2', '2026-10-27', '45', '0.00', '6850.00', NULL, NULL, '3', '2', NULL, NULL, 'Opening stock (legacy_feeds #96)', '0', NULL, '2026-10-26 17:24:44'),
('5', '2', '2026-10-27', '11', '27160.00', '0.00', NULL, NULL, '4', '2', NULL, NULL, 'Opening stock (legacy_feeds #97)', '0', NULL, '2026-10-26 17:24:44'),
('6', '2', '2026-10-27', '45', '0.00', '27160.00', NULL, NULL, '4', '2', NULL, NULL, 'Opening stock (legacy_feeds #97)', '0', NULL, '2026-10-26 17:24:44'),
('7', '2', '2026-10-27', '11', '10960.00', '0.00', NULL, NULL, '3', '2', NULL, NULL, 'Opening stock (legacy_feeds #98)', '0', NULL, '2026-10-26 17:24:44'),
('8', '2', '2026-10-27', '45', '0.00', '10960.00', NULL, NULL, '3', '2', NULL, NULL, 'Opening stock (legacy_feeds #98)', '0', NULL, '2026-10-26 17:24:44'),
('9', '2', '2026-10-27', '11', '28560.00', '0.00', NULL, NULL, '5', '2', NULL, NULL, 'Opening stock (legacy_feeds #99)', '0', NULL, '2026-10-26 17:24:44'),
('10', '2', '2026-10-27', '45', '0.00', '28560.00', NULL, NULL, '5', '2', NULL, NULL, 'Opening stock (legacy_feeds #99)', '0', NULL, '2026-10-26 17:24:44'),
('11', '3', '2026-10-27', '15', '1060500.00', '0.00', NULL, NULL, NULL, NULL, NULL, NULL, '171 animals on the farm', '0', NULL, '2026-10-26 17:24:44'),
('12', '3', '2026-10-27', '45', '0.00', '1060500.00', NULL, NULL, NULL, NULL, NULL, NULL, 'Opening book value of livestock', '0', NULL, '2026-10-26 17:24:44');

-- ----------------------------
-- Table structure for legacy_buyers
-- ----------------------------
DROP TABLE IF EXISTS `legacy_buyers`;
CREATE TABLE `legacy_buyers` (
  `BUYER_ID` int(11) NOT NULL AUTO_INCREMENT,
  `FULL_NAME` varchar(255) NOT NULL,
  `CONTACT_NO` varchar(50) DEFAULT NULL,
  `ADDRESS` text DEFAULT NULL,
  `IS_ACTIVE` tinyint(1) DEFAULT 1,
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`BUYER_ID`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Table structure for legacy_feeds
-- ----------------------------
DROP TABLE IF EXISTS `legacy_feeds`;
CREATE TABLE `legacy_feeds` (
  `FEED_ID` int(11) NOT NULL AUTO_INCREMENT,
  `FEED_NAME` varchar(100) NOT NULL,
  `TOTAL_WEIGHT_KG` decimal(10,3) DEFAULT 0.000,
  `DATE_UPDATED` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `LOCATION_ID` int(11) DEFAULT NULL,
  `TOTAL_COST` decimal(12,2) DEFAULT 0.00,
  `DATE_CREATED` datetime DEFAULT NULL,
  `EXPIRATION_DATE` date NOT NULL,
  PRIMARY KEY (`FEED_ID`) USING BTREE,
  UNIQUE KEY `unique_feed_batch` (`FEED_NAME`,`LOCATION_ID`,`EXPIRATION_DATE`) USING BTREE,
  KEY `idx_feed_name` (`FEED_NAME`) USING BTREE,
  KEY `LOCATION_ID` (`LOCATION_ID`) USING BTREE,
  CONSTRAINT `legacy_feeds_ibfk_1` FOREIGN KEY (`LOCATION_ID`) REFERENCES `locations` (`LOCATION_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Records of legacy_feeds
-- ----------------------------
INSERT INTO `legacy_feeds` (`FEED_ID`, `FEED_NAME`, `TOTAL_WEIGHT_KG`, `DATE_UPDATED`, `LOCATION_ID`, `TOTAL_COST`, `DATE_CREATED`, `EXPIRATION_DATE`) VALUES
('95', 'Vienovo Pre Starter', '375.000', '2026-03-16 17:51:36', '14', '20550.00', '2026-03-16 17:51:36', '2026-11-06'),
('96', 'Vienovo Pre Starter', '125.000', '2026-03-26 14:44:31', '15', '6850.00', '2026-03-26 14:44:31', '2026-05-15'),
('97', 'Vienovo Grower', '700.000', '2026-03-26 18:11:53', '15', '27160.00', '2026-03-26 18:11:53', '2026-05-30'),
('98', 'Vienovo Pre Starter', '200.000', '2026-03-26 18:11:53', '15', '10960.00', '2026-03-26 18:11:53', '2026-05-30'),
('99', 'Vienovo Starter', '700.000', '2026-03-26 18:11:53', '15', '28560.00', '2026-03-26 18:11:53', '2026-05-30');

-- ----------------------------
-- Table structure for legacy_inventory_adjustments
-- ----------------------------
DROP TABLE IF EXISTS `legacy_inventory_adjustments`;
CREATE TABLE `legacy_inventory_adjustments` (
  `ADJUSTMENT_ID` int(11) NOT NULL AUTO_INCREMENT,
  `TRANSACTION_DATE` datetime NOT NULL,
  `CATEGORY` varchar(50) NOT NULL COMMENT 'feed, medicine, vitamin, vaccine',
  `REF_ID` int(11) NOT NULL COMMENT 'The ID from source table',
  `ITEM_NAME` varchar(255) NOT NULL,
  `BATCH_EXPIRY` date DEFAULT NULL,
  `ADJUSTMENT_TYPE` varchar(20) NOT NULL DEFAULT 'Deduct',
  `INPUT_MODE` varchar(20) NOT NULL COMMENT 'By Amount or By Balance',
  `QUANTITY` decimal(10,3) NOT NULL COMMENT 'The actual amount deducted/added',
  `PREVIOUS_STOCK` decimal(10,3) NOT NULL,
  `NEW_STOCK` decimal(10,3) NOT NULL,
  `REASON` varchar(100) NOT NULL,
  `REMARKS` text DEFAULT NULL,
  `CREATED_BY` int(11) DEFAULT NULL,
  `DATE_CREATED` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`ADJUSTMENT_ID`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Table structure for legacy_items
-- ----------------------------
DROP TABLE IF EXISTS `legacy_items`;
CREATE TABLE `legacy_items` (
  `ITEM_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ITEM_NAME` varchar(300) NOT NULL,
  `ITEM_TYPE_ID` int(11) NOT NULL,
  `UNIT_ID` int(11) NOT NULL,
  `UNIT_COST` decimal(12,2) DEFAULT NULL,
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `ITEM_CATEGORY` tinyint(1) DEFAULT 0,
  `ITEM_DESCRIPTION` varchar(500) DEFAULT NULL,
  `ITEM_NET_WEIGHT` decimal(10,2) DEFAULT NULL,
  `DATE_OF_PURCHASE` varchar(30) DEFAULT NULL,
  `QUANTITY` int(11) DEFAULT NULL,
  `TOTAL_COST` decimal(10,2) DEFAULT NULL,
  `TOTAL_QTY` decimal(10,2) DEFAULT NULL,
  `LOCATION_ID` int(11) DEFAULT NULL,
  `BUILDING_ID` int(11) DEFAULT NULL,
  `PEN_ID` int(11) DEFAULT NULL,
  `STATUS` int(11) DEFAULT 0,
  `DATE_UPDATED` datetime DEFAULT NULL,
  `EXPIRATION_DATE` date DEFAULT NULL,
  `SUPPLIER` varchar(255) DEFAULT NULL,
  `REFERENCE_NO` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`ITEM_ID`) USING BTREE,
  KEY `idx_item_name` (`ITEM_NAME`(191)) USING BTREE,
  KEY `idx_item_category` (`ITEM_CATEGORY`) USING BTREE,
  KEY `ITEM_TYPE_ID` (`ITEM_TYPE_ID`) USING BTREE,
  KEY `UNIT_ID` (`UNIT_ID`) USING BTREE,
  CONSTRAINT `legacy_items_ibfk_1` FOREIGN KEY (`ITEM_TYPE_ID`) REFERENCES `legacy_item_types` (`ITEM_TYPE_ID`),
  CONSTRAINT `legacy_items_ibfk_2` FOREIGN KEY (`UNIT_ID`) REFERENCES `legacy_units` (`UNIT_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Records of legacy_items
-- ----------------------------
INSERT INTO `legacy_items` (`ITEM_ID`, `ITEM_NAME`, `ITEM_TYPE_ID`, `UNIT_ID`, `UNIT_COST`, `CREATED_AT`, `ITEM_CATEGORY`, `ITEM_DESCRIPTION`, `ITEM_NET_WEIGHT`, `DATE_OF_PURCHASE`, `QUANTITY`, `TOTAL_COST`, `TOTAL_QTY`, `LOCATION_ID`, `BUILDING_ID`, `PEN_ID`, `STATUS`, `DATE_UPDATED`, `EXPIRATION_DATE`, `SUPPLIER`, `REFERENCE_NO`) VALUES
('241', 'Vienovo Pre Starter', '2', '3', '1370.00', '2026-03-16 17:23:41', '1', '', '25.00', '2025-06-06', '15', '20550.00', NULL, '14', '14', NULL, '1', '2026-03-16 17:51:36', '2026-11-06', 'RMD Agrivet', 'DR125443'),
('242', '14A-1', '13', '4', '3500.00', '2026-03-25 15:02:44', '0', '', '6.50', '2025-09-09', '1', '3500.00', '1.00', '15', '17', '70', '1', '2026-03-25 15:02:55', NULL, 'MCV Farm', NULL),
('243', '14A-2', '13', '4', '3500.00', '2026-03-25 15:24:31', '0', '', '6.50', '2025-09-09', '1', '3500.00', '1.00', '15', '17', '70', '1', '2026-03-25 15:24:40', NULL, 'MCV Farm', NULL),
('244', '14A-3', '13', '4', '3500.00', '2026-03-25 15:28:19', '0', '', '6.50', '2025-09-09', '1', '3500.00', '1.00', '15', '17', '70', '1', '2026-03-25 15:28:24', NULL, 'MCV Farm', NULL),
('245', '14A-4', '13', '4', '3500.00', '2026-03-25 15:28:19', '0', '', '6.50', '2025-09-09', '1', '3500.00', '1.00', '15', '17', '70', '1', '2026-03-25 15:28:24', NULL, 'MCV Farm', NULL),
('246', '14A-5', '13', '4', '3500.00', '2026-03-25 15:28:19', '0', '', '6.50', '2025-09-09', '1', '3500.00', '1.00', '15', '17', '70', '1', '2026-03-25 15:28:24', NULL, 'MCV Farm', NULL),
('247', '14A-6', '13', '4', '3500.00', '2026-03-25 15:28:19', '0', '', '6.50', '2025-09-09', '1', '3500.00', '1.00', '15', '17', '70', '1', '2026-03-25 15:28:24', NULL, 'MCV Farm', NULL),
('248', '14A-7', '13', '4', '3500.00', '2026-03-25 15:28:19', '0', '', '6.50', '2025-09-09', '1', '3500.00', '1.00', '15', '17', '70', '1', '2026-03-25 15:28:24', NULL, 'MCV Farm', NULL),
('249', '14A-8', '13', '4', '3500.00', '2026-03-25 15:28:19', '0', '', '6.50', '2025-09-09', '1', '3500.00', '1.00', '15', '17', '70', '1', '2026-03-25 15:28:24', NULL, 'MCV Farm', NULL),
('250', '14A-9', '13', '4', '3500.00', '2026-03-25 15:28:19', '0', '', '6.50', '2025-09-09', '1', '3500.00', '1.00', '15', '17', '70', '1', '2026-03-25 15:28:24', NULL, 'MCV Farm', NULL),
('251', '14A-10', '13', '4', '3500.00', '2026-03-25 15:28:19', '0', '', '6.50', '2025-09-09', '1', '3500.00', '1.00', '15', '17', '70', '1', '2026-03-25 15:28:24', NULL, 'MCV Farm', NULL),
('252', '14A-11', '13', '4', '3500.00', '2026-03-25 15:28:19', '0', '', '6.50', '2025-09-09', '1', '3500.00', '1.00', '15', '17', '70', '1', '2026-03-25 15:28:24', NULL, 'MCV Farm', NULL),
('253', '14A-12', '13', '4', '3500.00', '2026-03-25 15:28:19', '0', '', '6.50', '2025-09-09', '1', '3500.00', '1.00', '15', '17', '70', '1', '2026-03-25 15:28:24', NULL, 'MCV Farm', NULL),
('254', '14A-13', '13', '4', '3500.00', '2026-03-25 15:28:19', '0', '', '6.50', '2025-09-09', '1', '3500.00', '1.00', '15', '17', '70', '1', '2026-03-25 15:28:24', NULL, 'MCV Farm', NULL),
('255', 'Batch 17-1', '13', '4', '3500.00', '2026-03-25 15:57:31', '0', '', '6.50', '2025-12-08', '1', '3500.00', '1.00', '15', '17', '68', '1', '2026-03-25 15:57:42', NULL, 'MCV Farm', NULL),
('256', 'Batch 17-2', '13', '4', '3500.00', '2026-03-25 15:57:31', '0', '', '6.50', '2025-12-08', '1', '3500.00', '1.00', '15', '17', '68', '1', '2026-03-25 15:57:42', NULL, 'MCV Farm', NULL),
('257', 'Batch 17-3', '13', '4', '3500.00', '2026-03-25 15:57:31', '0', '', '6.50', '2025-12-08', '1', '3500.00', '1.00', '15', '17', '68', '1', '2026-03-25 15:57:42', NULL, 'MCV Farm', NULL),
('258', 'Batch 17-4', '13', '4', '3500.00', '2026-03-25 15:57:31', '0', '', '6.50', '2025-12-08', '1', '3500.00', '1.00', '15', '17', '68', '1', '2026-03-25 15:57:42', NULL, 'MCV Farm', NULL),
('259', 'Batch 17-5', '13', '4', '3500.00', '2026-03-25 15:57:31', '0', '', '6.50', '2025-12-08', '1', '3500.00', '1.00', '15', '17', '68', '1', '2026-03-25 15:57:42', NULL, 'MCV Farm', NULL),
('260', 'Batch 17-6', '13', '4', '3500.00', '2026-03-25 15:57:31', '0', '', '6.50', '2025-12-08', '1', '3500.00', '1.00', '15', '17', '68', '1', '2026-03-25 15:57:42', NULL, 'MCV Farm', NULL),
('261', 'Batch 17-7', '13', '4', '3500.00', '2026-03-25 15:57:31', '0', '', '6.50', '2025-12-08', '1', '3500.00', '1.00', '15', '17', '68', '1', '2026-03-25 15:57:42', NULL, 'MCV Farm', NULL),
('262', 'Batch 17-8', '13', '4', '3500.00', '2026-03-25 15:57:31', '0', '', '6.50', '2025-12-08', '1', '3500.00', '1.00', '15', '17', '68', '1', '2026-03-25 15:57:42', NULL, 'MCV Farm', NULL),
('263', 'Batch 17-9', '13', '4', '3500.00', '2026-03-25 15:57:31', '0', '', '6.50', '2025-12-08', '1', '3500.00', '1.00', '15', '17', '68', '1', '2026-03-25 15:57:42', NULL, 'MCV Farm', NULL),
('264', 'Batch 17-10', '13', '4', '3500.00', '2026-03-25 15:57:31', '0', '', '6.50', '2025-12-08', '1', '3500.00', '1.00', '15', '17', '68', '1', '2026-03-25 15:57:42', NULL, 'MCV Farm', NULL),
('265', 'Batch 17-11', '13', '4', '3500.00', '2026-03-25 15:57:31', '0', '', '6.50', '2025-12-08', '1', '3500.00', '1.00', '15', '17', '68', '1', '2026-03-25 15:57:42', NULL, 'MCV Farm', NULL),
('266', 'Batch 17-12', '13', '4', '3500.00', '2026-03-25 15:57:31', '0', '', '6.50', '2025-12-08', '1', '3500.00', '1.00', '15', '17', '68', '1', '2026-03-25 15:57:42', NULL, 'MCV Farm', NULL),
('267', 'Batch 14B-1', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:05:21', NULL, 'MCV Farm', NULL),
('268', 'Batch 14B-2', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:05:25', NULL, 'MCV Farm', NULL),
('269', 'Batch 14B-3', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:05:28', NULL, 'MCV Farm', NULL),
('270', 'Batch 14B-4', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:05:34', NULL, 'MCV Farm', NULL),
('271', 'Batch 14B-5', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:05:41', NULL, 'MCV Farm', NULL),
('272', 'Batch 14B-6', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:05:46', NULL, 'MCV Farm', NULL),
('273', 'Batch 14B-7', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:05:49', NULL, 'MCV Farm', NULL),
('274', 'Batch 14B-8', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:05:52', NULL, 'MCV Farm', NULL),
('275', 'Batch 14B-9', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:05:56', NULL, 'MCV Farm', NULL),
('276', 'Batch 14B-10', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:06:00', NULL, 'MCV Farm', NULL),
('277', 'Batch 14B-11', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:06:04', NULL, 'MCV Farm', NULL),
('278', 'Batch 14B-12', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:06:08', NULL, 'MCV Farm', NULL),
('279', 'Batch 14B-13', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:06:11', NULL, 'MCV Farm', NULL),
('280', 'Batch 14B-14', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:06:14', NULL, 'MCV Farm', NULL),
('281', 'Batch 14B-15', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:06:18', NULL, 'MCV Farm', NULL),
('282', 'Batch 14B-16', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:06:21', NULL, 'MCV Farm', NULL),
('283', 'Batch 14B-17', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:06:24', NULL, 'MCV Farm', NULL),
('284', 'Batch 14B-18', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:06:27', NULL, 'MCV Farm', NULL),
('285', 'Batch 14B-19', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:06:31', NULL, 'MCV Farm', NULL),
('286', 'Batch 14B-20', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:06:35', NULL, 'MCV Farm', NULL),
('287', 'Batch 14B-21', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:06:38', NULL, 'MCV Farm', NULL),
('288', 'Batch 14B-22', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:06:42', NULL, 'MCV Farm', NULL),
('289', 'Batch 14B-23', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:06:49', NULL, 'MCV Farm', NULL),
('290', 'Batch 14B-24', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:06:52', NULL, 'MCV Farm', NULL),
('291', 'Batch 14B-25', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:06:56', NULL, 'MCV Farm', NULL),
('292', 'Batch 14B-26', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:06:59', NULL, 'MCV Farm', NULL),
('293', 'Batch 14B-27', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:07:02', NULL, 'MCV Farm', NULL),
('294', 'Batch 14B-28', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:07:06', NULL, 'MCV Farm', NULL),
('295', 'Batch 14B-29', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:07:10', NULL, 'MCV Farm', NULL),
('296', 'Batch 14B-30', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:07:12', NULL, 'MCV Farm', NULL),
('297', 'Batch 14B-31', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:07:15', NULL, 'MCV Farm', NULL),
('298', 'Batch 14B-32', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:07:18', NULL, 'MCV Farm', NULL),
('299', 'Batch 14B-33', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:07:22', NULL, 'MCV Farm', NULL),
('300', 'Batch 14B-34', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:07:27', NULL, 'MCV Farm', NULL),
('301', 'Batch 14B-35', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:07:31', NULL, 'MCV Farm', NULL),
('302', 'Batch 14B-36', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:07:34', NULL, 'MCV Farm', NULL),
('303', 'Batch 14B-37', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:07:38', NULL, 'MCV Farm', NULL),
('304', 'Batch 14B-38', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:07:42', NULL, 'MCV Farm', NULL),
('305', 'Batch 14B-39', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:07:47', NULL, 'MCV Farm', NULL),
('306', 'Batch 14B-40', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:07:50', NULL, 'MCV Farm', NULL),
('307', 'Batch 14B-41', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:07:53', NULL, 'MCV Farm', NULL),
('308', 'Batch 14B-42', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:07:56', NULL, 'MCV Farm', NULL),
('309', 'Batch 14B-43', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:08:09', NULL, 'MCV Farm', NULL),
('310', 'Batch 14B-44', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:08:09', NULL, 'MCV Farm', NULL),
('311', 'Batch 14B-45', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:08:09', NULL, 'MCV Farm', NULL),
('312', 'Batch 14B-46', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:08:09', NULL, 'MCV Farm', NULL),
('313', 'Batch 14B-47', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:08:09', NULL, 'MCV Farm', NULL),
('314', 'Batch 14B-48', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:08:09', NULL, 'MCV Farm', NULL),
('315', 'Batch 14B-49', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:08:09', NULL, 'MCV Farm', NULL),
('316', 'Batch 14B-50', '13', '4', '3500.00', '2026-03-25 16:03:55', '0', '', '6.50', '2025-10-01', '1', '3500.00', '1.00', '15', '17', '65', '1', '2026-03-25 16:08:09', NULL, 'MCV Farm', NULL),
('317', 'Batch 14C-1', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('318', 'Batch 14C-2', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('319', 'Batch 14C-3', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('320', 'Batch 14C-4', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('321', 'Batch 14C-5', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('322', 'Batch 14C-6', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('323', 'Batch 14C-7', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('324', 'Batch 14C-8', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('325', 'Batch 14C-9', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('326', 'Batch 14C-10', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('327', 'Batch 14C-11', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('328', 'Batch 14C-12', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('329', 'Batch 14C-13', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('330', 'Batch 14C-14', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('331', 'Batch 14C-15', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('332', 'Batch 14C-16', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('333', 'Batch 14C-17', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('334', 'Batch 14C-18', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('335', 'Batch 14C-19', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('336', 'Batch 14C-20', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('337', 'Batch 14C-21', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('338', 'Batch 14C-22', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('339', 'Batch 14C-23', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('340', 'Batch 14C-24', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL);
INSERT INTO `legacy_items` (`ITEM_ID`, `ITEM_NAME`, `ITEM_TYPE_ID`, `UNIT_ID`, `UNIT_COST`, `CREATED_AT`, `ITEM_CATEGORY`, `ITEM_DESCRIPTION`, `ITEM_NET_WEIGHT`, `DATE_OF_PURCHASE`, `QUANTITY`, `TOTAL_COST`, `TOTAL_QTY`, `LOCATION_ID`, `BUILDING_ID`, `PEN_ID`, `STATUS`, `DATE_UPDATED`, `EXPIRATION_DATE`, `SUPPLIER`, `REFERENCE_NO`) VALUES
('341', 'Batch 14C-25', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('342', 'Batch 14C-26', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('343', 'Batch 14C-27', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('344', 'Batch 14C-28', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('345', 'Batch 14C-29', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('346', 'Batch 14C-30', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('347', 'Batch 14C-31', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('348', 'Batch 14C-32', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('349', 'Batch 14C-33', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('350', 'Batch 14C-34', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('351', 'Batch 14C-35', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('352', 'Batch 14C-36', '13', '4', '3500.00', '2026-03-25 16:29:08', '0', '', '6.50', '2025-10-07', '1', '3500.00', '1.00', '15', '17', '66', '1', '2026-03-25 16:29:32', NULL, 'MCV Farm', NULL),
('353', 'Batch 15-1', '13', '4', '3500.00', '2026-03-25 16:38:07', '0', '', '6.50', '2025-11-09', '1', '3500.00', '1.00', '15', '17', '69', '1', '2026-03-25 16:38:12', NULL, 'MCV Farm', NULL),
('354', 'Batch 15-2', '13', '4', '3500.00', '2026-03-25 16:38:07', '0', '', '6.50', '2025-11-09', '1', '3500.00', '1.00', '15', '17', '69', '1', '2026-03-25 16:38:12', NULL, 'MCV Farm', NULL),
('355', 'Batch 15-3', '13', '4', '3500.00', '2026-03-25 16:38:07', '0', '', '6.50', '2025-11-09', '1', '3500.00', '1.00', '15', '17', '69', '1', '2026-03-25 16:38:12', NULL, 'MCV Farm', NULL),
('356', 'Batch 15-4', '13', '4', '3500.00', '2026-03-25 16:38:07', '0', '', '6.50', '2025-11-09', '1', '3500.00', '1.00', '15', '17', '69', '1', '2026-03-25 16:38:12', NULL, 'MCV Farm', NULL),
('357', 'Batch 15-5', '13', '4', '3500.00', '2026-03-25 16:38:07', '0', '', '6.50', '2025-11-09', '1', '3500.00', '1.00', '15', '17', '69', '1', '2026-03-25 16:38:12', NULL, 'MCV Farm', NULL),
('358', 'Batch 15-6', '13', '4', '3500.00', '2026-03-25 16:38:07', '0', '', '6.50', '2025-11-09', '1', '3500.00', '1.00', '15', '17', '69', '1', '2026-03-25 16:38:12', NULL, 'MCV Farm', NULL),
('359', 'Batch 15-7', '13', '4', '3500.00', '2026-03-25 16:38:07', '0', '', '6.50', '2025-11-09', '1', '3500.00', '1.00', '15', '17', '69', '1', '2026-03-25 16:38:12', NULL, 'MCV Farm', NULL),
('360', 'Batch 15-8', '13', '4', '3500.00', '2026-03-25 16:38:07', '0', '', '6.50', '2025-11-09', '1', '3500.00', '1.00', '15', '17', '69', '1', '2026-03-25 16:38:12', NULL, 'MCV Farm', NULL),
('361', 'Batch 15-9', '13', '4', '3500.00', '2026-03-25 16:38:07', '0', '', '6.50', '2025-11-09', '1', '3500.00', '1.00', '15', '17', '69', '1', '2026-03-25 16:38:12', NULL, 'MCV Farm', NULL),
('362', 'Batch 15-10', '13', '4', '3500.00', '2026-03-25 16:38:07', '0', '', '6.50', '2025-11-09', '1', '3500.00', '1.00', '15', '17', '69', '1', '2026-03-25 16:38:12', NULL, 'MCV Farm', NULL),
('363', 'Batch 15-11', '13', '4', '3500.00', '2026-03-25 16:38:07', '0', '', '6.50', '2025-11-09', '1', '3500.00', '1.00', '15', '17', '69', '1', '2026-03-25 16:38:12', NULL, 'MCV Farm', NULL),
('364', 'Batch 15-12', '13', '4', '3500.00', '2026-03-25 16:38:07', '0', '', '6.50', '2025-11-09', '1', '3500.00', '1.00', '15', '17', '69', '1', '2026-03-25 16:38:12', NULL, 'MCV Farm', NULL),
('365', 'Batch 16-1', '13', '4', '3500.00', '2026-03-25 16:43:25', '0', '', '6.50', '2025-11-22', '1', '3500.00', '1.00', '15', '17', '71', '1', '2026-03-25 16:43:30', NULL, 'MCV Farm', NULL),
('366', 'Batch 16-2', '13', '4', '3500.00', '2026-03-25 16:43:25', '0', '', '6.50', '2025-11-22', '1', '3500.00', '1.00', '15', '17', '71', '1', '2026-03-25 16:43:30', NULL, 'MCV Farm', NULL),
('367', 'Batch 16-3', '13', '4', '3500.00', '2026-03-25 16:43:25', '0', '', '6.50', '2025-11-22', '1', '3500.00', '1.00', '15', '17', '71', '1', '2026-03-25 16:43:30', NULL, 'MCV Farm', NULL),
('368', 'Batch 16-4', '13', '4', '3500.00', '2026-03-25 16:43:25', '0', '', '6.50', '2025-11-22', '1', '3500.00', '1.00', '15', '17', '71', '1', '2026-03-25 16:43:30', NULL, 'MCV Farm', NULL),
('369', 'Batch 16-5', '13', '4', '3500.00', '2026-03-25 16:43:25', '0', '', '6.50', '2025-11-22', '1', '3500.00', '1.00', '15', '17', '71', '1', '2026-03-25 16:43:30', NULL, 'MCV Farm', NULL),
('370', 'Batch 16-6', '13', '4', '3500.00', '2026-03-25 16:43:25', '0', '', '6.50', '2025-11-22', '1', '3500.00', '1.00', '15', '17', '71', '1', '2026-03-25 16:43:30', NULL, 'MCV Farm', NULL),
('371', 'Batch 16-7', '13', '4', '3500.00', '2026-03-25 16:43:25', '0', '', '6.50', '2025-11-22', '1', '3500.00', '1.00', '15', '17', '71', '1', '2026-03-25 16:43:30', NULL, 'MCV Farm', NULL),
('372', 'Batch 16-8', '13', '4', '3500.00', '2026-03-25 16:43:25', '0', '', '6.50', '2025-11-22', '1', '3500.00', '1.00', '15', '17', '71', '1', '2026-03-25 16:43:30', NULL, 'MCV Farm', NULL),
('373', 'Batch 16-9', '13', '4', '3500.00', '2026-03-25 16:43:25', '0', '', '6.50', '2025-11-22', '1', '3500.00', '1.00', '15', '17', '71', '1', '2026-03-25 16:43:30', NULL, 'MCV Farm', NULL),
('374', 'Batch 16-10', '13', '4', '3500.00', '2026-03-25 16:43:25', '0', '', '6.50', '2025-11-22', '1', '3500.00', '1.00', '15', '17', '71', '1', '2026-03-25 16:43:30', NULL, 'MCV Farm', NULL),
('375', 'Batch 16-11', '13', '4', '3500.00', '2026-03-25 16:43:25', '0', '', '6.50', '2025-11-22', '1', '3500.00', '1.00', '15', '17', '71', '1', '2026-03-25 16:43:30', NULL, 'MCV Farm', NULL),
('376', 'Batch 16-12', '13', '4', '3500.00', '2026-03-25 16:43:25', '0', '', '6.50', '2025-11-22', '1', '3500.00', '1.00', '15', '17', '71', '1', '2026-03-25 16:43:30', NULL, 'MCV Farm', NULL),
('377', 'Batch 16-13', '13', '4', '3500.00', '2026-03-25 16:43:25', '0', '', '6.50', '2025-11-22', '1', '3500.00', '1.00', '15', '17', '71', '1', '2026-03-25 16:43:30', NULL, 'MCV Farm', NULL),
('378', 'Batch 16-14', '13', '4', '3500.00', '2026-03-25 16:43:25', '0', '', '6.50', '2025-11-22', '1', '3500.00', '1.00', '15', '17', '71', '1', '2026-03-25 16:43:30', NULL, 'MCV Farm', NULL),
('379', 'Batch 16-15', '13', '4', '3500.00', '2026-03-25 16:43:25', '0', '', '6.50', '2025-11-22', '1', '3500.00', '1.00', '15', '17', '71', '1', '2026-03-25 16:43:30', NULL, 'MCV Farm', NULL),
('380', 'Batch 16-16', '13', '4', '3500.00', '2026-03-25 16:43:25', '0', '', '6.50', '2025-11-22', '1', '3500.00', '1.00', '15', '17', '71', '1', '2026-03-25 16:43:30', NULL, 'MCV Farm', NULL),
('381', 'Batch 16-17', '13', '4', '3500.00', '2026-03-25 16:43:25', '0', '', '6.50', '2025-11-22', '1', '3500.00', '1.00', '15', '17', '71', '1', '2026-03-25 16:43:30', NULL, 'MCV Farm', NULL),
('382', 'Batch 16-18', '13', '4', '3500.00', '2026-03-25 16:43:25', '0', '', '6.50', '2025-11-22', '1', '3500.00', '1.00', '15', '17', '71', '1', '2026-03-25 16:43:30', NULL, 'MCV Farm', NULL),
('383', 'Batch 16-19', '13', '4', '3500.00', '2026-03-25 16:43:25', '0', '', '6.50', '2025-11-22', '1', '3500.00', '1.00', '15', '17', '71', '1', '2026-03-25 16:43:30', NULL, 'MCV Farm', NULL),
('384', 'Batch 16-20', '13', '4', '3500.00', '2026-03-25 16:43:25', '0', '', '6.50', '2025-11-22', '1', '3500.00', '1.00', '15', '17', '71', '1', '2026-03-25 16:43:30', NULL, 'MCV Farm', NULL),
('385', 'Batch 18-1', '13', '4', '3500.00', '2026-03-25 16:51:04', '0', '', '6.50', '2025-12-31', '1', '3500.00', '1.00', '15', '17', '67', '1', '2026-03-25 16:51:15', NULL, 'MCV Farm', NULL),
('386', 'Batch 18-2', '13', '4', '3500.00', '2026-03-25 16:51:04', '0', '', '6.50', '2025-12-31', '1', '3500.00', '1.00', '15', '17', '67', '1', '2026-03-25 16:51:15', NULL, 'MCV Farm', NULL),
('387', 'Batch 18-3', '13', '4', '3500.00', '2026-03-25 16:51:04', '0', '', '6.50', '2025-12-31', '1', '3500.00', '1.00', '15', '17', '67', '1', '2026-03-25 16:51:15', NULL, 'MCV Farm', NULL),
('388', 'Batch 18-4', '13', '4', '3500.00', '2026-03-25 16:51:04', '0', '', '6.50', '2025-12-31', '1', '3500.00', '1.00', '15', '17', '67', '1', '2026-03-25 16:51:15', NULL, 'MCV Farm', NULL),
('389', 'Batch 18-5', '13', '4', '3500.00', '2026-03-25 16:51:04', '0', '', '6.50', '2025-12-31', '1', '3500.00', '1.00', '15', '17', '67', '1', '2026-03-25 16:51:15', NULL, 'MCV Farm', NULL),
('390', 'Batch 18-6', '13', '4', '3500.00', '2026-03-25 16:51:04', '0', '', '6.50', '2025-12-31', '1', '3500.00', '1.00', '15', '17', '67', '1', '2026-03-25 16:51:15', NULL, 'MCV Farm', NULL),
('391', 'Batch 18-7', '13', '4', '3500.00', '2026-03-25 16:51:04', '0', '', '6.50', '2025-12-31', '1', '3500.00', '1.00', '15', '17', '67', '1', '2026-03-25 16:51:15', NULL, 'MCV Farm', NULL),
('392', 'Batch 18-8', '13', '4', '3500.00', '2026-03-25 16:51:04', '0', '', '6.50', '2025-12-31', '1', '3500.00', '1.00', '15', '17', '67', '1', '2026-03-25 16:51:15', NULL, 'MCV Farm', NULL),
('393', 'Batch 18-9', '13', '4', '3500.00', '2026-03-25 16:51:04', '0', '', '6.50', '2025-12-31', '1', '3500.00', '1.00', '15', '17', '67', '1', '2026-03-25 16:51:15', NULL, 'MCV Farm', NULL),
('394', 'Batch 18-10', '13', '4', '3500.00', '2026-03-25 16:51:04', '0', '', '6.50', '2025-12-31', '1', '3500.00', '1.00', '15', '17', '67', '1', '2026-03-25 16:51:15', NULL, 'MCV Farm', NULL),
('395', 'Batch 18-11', '13', '4', '3500.00', '2026-03-25 16:51:04', '0', '', '6.50', '2025-12-31', '1', '3500.00', '1.00', '15', '17', '67', '1', '2026-03-25 16:51:15', NULL, 'MCV Farm', NULL),
('396', 'Batch 18-12', '13', '4', '3500.00', '2026-03-25 16:51:04', '0', '', '6.50', '2025-12-31', '1', '3500.00', '1.00', '15', '17', '67', '1', '2026-03-25 16:51:15', NULL, 'MCV Farm', NULL),
('397', 'Batch 18-13', '13', '4', '3500.00', '2026-03-25 16:51:04', '0', '', '6.50', '2025-12-31', '1', '3500.00', '1.00', '15', '17', '67', '1', '2026-03-25 16:51:15', NULL, 'MCV Farm', NULL),
('398', 'Batch 18-14', '13', '4', '3500.00', '2026-03-25 16:51:04', '0', '', '6.50', '2025-12-31', '1', '3500.00', '1.00', '15', '17', '67', '1', '2026-03-25 16:51:15', NULL, 'MCV Farm', NULL),
('399', 'Batch 18-15', '13', '4', '3500.00', '2026-03-25 16:51:04', '0', '', '6.50', '2025-12-31', '1', '3500.00', '1.00', '15', '17', '67', '1', '2026-03-25 16:51:15', NULL, 'MCV Farm', NULL),
('400', 'Batch 18-16', '13', '4', '3500.00', '2026-03-25 16:51:04', '0', '', '6.50', '2025-12-31', '1', '3500.00', '1.00', '15', '17', '67', '1', '2026-03-25 16:51:15', NULL, 'MCV Farm', NULL),
('401', 'Batch 18-17', '13', '4', '3500.00', '2026-03-25 16:51:04', '0', '', '6.50', '2025-12-31', '1', '3500.00', '1.00', '15', '17', '67', '1', '2026-03-25 16:51:15', NULL, 'MCV Farm', NULL),
('402', 'Vienovo Pre Starter', '2', '3', '1370.00', '2026-03-26 14:42:04', '1', '', '25.00', '2025-10-15', '5', '6850.00', NULL, '15', '17', '70', '1', '2026-03-26 14:44:31', '2026-05-15', 'RMD Agrivet', 'DR103029'),
('403', 'Vienovo Starter', '2', '3', '2040.00', '2026-03-26 15:03:18', '1', 'Batch 14A - 14 bags  Starter - Completion', '50.00', '2025-10-30', '14', '28560.00', NULL, '15', '17', '70', '1', '2026-03-26 18:11:53', '2026-05-30', 'RMD Agrivet', 'DR103648'),
('404', 'Vienovo Grower', '2', '3', '1940.00', '2026-03-26 15:06:12', '1', 'Batch 14A Partial of 78 bags Requirement', '50.00', '2025-11-15', '14', '27160.00', NULL, '15', '17', '70', '1', '2026-03-26 18:11:53', '2026-05-30', 'RMD Agrivet', 'DR104002'),
('405', 'Vienovo Pre Starter', '2', '3', '1370.00', '2026-03-26 15:35:29', '1', 'Batch 14 B - Completion of 8 bags Requirement', '25.00', '2025-11-15', '8', '10960.00', NULL, '15', '17', '70', '1', '2026-03-26 18:11:53', '2026-05-30', 'RMD Agrivet', 'DR104002');

-- ----------------------------
-- Table structure for legacy_item_map
-- ----------------------------
DROP TABLE IF EXISTS `legacy_item_map`;
CREATE TABLE `legacy_item_map` (
  `SOURCE_TABLE` varchar(40) NOT NULL,
  `SOURCE_ID` int(11) NOT NULL,
  `ITEM_ID` int(11) NOT NULL,
  `LOCATION_ID` int(11) DEFAULT NULL,
  PRIMARY KEY (`SOURCE_TABLE`,`SOURCE_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of legacy_item_map
-- ----------------------------
INSERT INTO `legacy_item_map` (`SOURCE_TABLE`, `SOURCE_ID`, `ITEM_ID`, `LOCATION_ID`) VALUES
('legacy_feeds', '95', '3', '14'),
('legacy_feeds', '96', '3', '15'),
('legacy_feeds', '97', '4', '15'),
('legacy_feeds', '98', '3', '15'),
('legacy_feeds', '99', '5', '15');

-- ----------------------------
-- Table structure for legacy_item_types
-- ----------------------------
DROP TABLE IF EXISTS `legacy_item_types`;
CREATE TABLE `legacy_item_types` (
  `ITEM_TYPE_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ITEM_TYPE_NAME` varchar(100) NOT NULL,
  PRIMARY KEY (`ITEM_TYPE_ID`) USING BTREE,
  KEY `idx_item_type_name` (`ITEM_TYPE_NAME`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Records of legacy_item_types
-- ----------------------------
INSERT INTO `legacy_item_types` (`ITEM_TYPE_ID`, `ITEM_TYPE_NAME`) VALUES
('7', 'Administration & Records'),
('13', 'Animals'),
('6', 'Breeding & Reproduction'),
('4', 'Farm Equipment & Tools'),
('2', 'Feeds & Feeding Supplies'),
('3', 'Housing & Facilities'),
('8', 'Maintenance & Parts'),
('1', 'Medicine'),
('12', 'Others'),
('5', 'Sanitation & Waste Management'),
('9', 'Utilities & Consumables'),
('11', 'Vaccine'),
('10', 'Vitamins & Supplements');

-- ----------------------------
-- Table structure for legacy_medicines
-- ----------------------------
DROP TABLE IF EXISTS `legacy_medicines`;
CREATE TABLE `legacy_medicines` (
  `SUPPLY_ID` int(11) NOT NULL AUTO_INCREMENT,
  `SUPPLY_NAME` varchar(255) NOT NULL,
  `TOTAL_STOCK` decimal(10,3) DEFAULT 0.000,
  `DATE_UPDATED` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `UNIT_ID` int(11) DEFAULT NULL,
  `DATE_CREATED` datetime DEFAULT NULL,
  `TOTAL_COST` decimal(10,2) NOT NULL DEFAULT 0.00 COMMENT 'Total value of current stock (Unit Cost * Stock)',
  `EXPIRATION_DATE` date NOT NULL,
  `LOCATION_ID` int(11) DEFAULT NULL COMMENT 'References locations.LOCATION_ID',
  PRIMARY KEY (`SUPPLY_ID`) USING BTREE,
  KEY `idx_supply_name` (`SUPPLY_NAME`(191)) USING BTREE,
  KEY `UNIT_ID` (`UNIT_ID`) USING BTREE,
  KEY `fk_medicine_location` (`LOCATION_ID`) USING BTREE,
  CONSTRAINT `fk_medicine_location` FOREIGN KEY (`LOCATION_ID`) REFERENCES `locations` (`LOCATION_ID`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `legacy_medicines_ibfk_1` FOREIGN KEY (`UNIT_ID`) REFERENCES `legacy_units` (`UNIT_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Table structure for legacy_suppliers
-- ----------------------------
DROP TABLE IF EXISTS `legacy_suppliers`;
CREATE TABLE `legacy_suppliers` (
  `SUPPLIER_ID` int(11) NOT NULL AUTO_INCREMENT,
  `SUPPLIER_NAME` varchar(255) NOT NULL COMMENT 'Company or Individual Name',
  `CONTACT_PERSON` varchar(255) DEFAULT NULL,
  `CONTACT_NUMBER` varchar(50) DEFAULT NULL,
  `EMAIL` varchar(100) DEFAULT NULL,
  `ADDRESS` text DEFAULT NULL,
  `STATUS` enum('Active','Inactive') DEFAULT 'Active',
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `UPDATED_AT` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`SUPPLIER_ID`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Records of legacy_suppliers
-- ----------------------------
INSERT INTO `legacy_suppliers` (`SUPPLIER_ID`, `SUPPLIER_NAME`, `CONTACT_PERSON`, `CONTACT_NUMBER`, `EMAIL`, `ADDRESS`, `STATUS`, `CREATED_AT`, `UPDATED_AT`) VALUES
('5', 'RMD Agrivet', 'Cristy Garbo', '09176365985', '', 'Lahug Cebu City', 'Active', '2026-03-16 17:12:20', NULL),
('6', 'MCV Farm', 'Bernard Govico', '09614027520', '', '', 'Active', '2026-03-25 14:57:39', NULL),
('7', 'Pacifica Agrivet Asturias', '', '', '', '', 'Active', '2026-03-25 14:58:13', NULL);

-- ----------------------------
-- Table structure for legacy_units
-- ----------------------------
DROP TABLE IF EXISTS `legacy_units`;
CREATE TABLE `legacy_units` (
  `UNIT_ID` int(11) NOT NULL AUTO_INCREMENT,
  `UNIT_NAME` varchar(100) NOT NULL,
  `UNIT_ABBR` varchar(10) NOT NULL,
  `DATE_UPDATED` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`UNIT_ID`) USING BTREE,
  KEY `idx_unit_name` (`UNIT_NAME`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Records of legacy_units
-- ----------------------------
INSERT INTO `legacy_units` (`UNIT_ID`, `UNIT_NAME`, `UNIT_ABBR`, `DATE_UPDATED`) VALUES
('1', 'milliliter', 'ml', NULL),
('2', 'grams', 'g', NULL),
('3', 'kilograms', 'kg', NULL),
('4', 'pieces', 'pcs', NULL);

-- ----------------------------
-- Table structure for legacy_vaccines
-- ----------------------------
DROP TABLE IF EXISTS `legacy_vaccines`;
CREATE TABLE `legacy_vaccines` (
  `SUPPLY_ID` int(11) NOT NULL AUTO_INCREMENT,
  `SUPPLY_NAME` varchar(255) DEFAULT NULL,
  `TOTAL_STOCK` bigint(20) DEFAULT NULL,
  `DATE_UPDATED` datetime DEFAULT NULL,
  `UNIT_ID` bigint(20) DEFAULT NULL,
  `DATE_CREATED` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `TOTAL_COST` decimal(10,2) NOT NULL DEFAULT 0.00,
  `EXPIRATION_DATE` date NOT NULL,
  `LOCATION_ID` int(11) DEFAULT NULL,
  PRIMARY KEY (`SUPPLY_ID`) USING BTREE,
  KEY `idx_vaccine_name` (`SUPPLY_NAME`(191)) USING BTREE,
  KEY `fk_vaccine_location` (`LOCATION_ID`) USING BTREE,
  CONSTRAINT `fk_vaccine_location` FOREIGN KEY (`LOCATION_ID`) REFERENCES `locations` (`LOCATION_ID`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Table structure for legacy_vitamins_supplements
-- ----------------------------
DROP TABLE IF EXISTS `legacy_vitamins_supplements`;
CREATE TABLE `legacy_vitamins_supplements` (
  `SUPPLY_ID` int(11) NOT NULL AUTO_INCREMENT,
  `SUPPLY_NAME` varchar(255) DEFAULT NULL,
  `TOTAL_STOCK` bigint(20) DEFAULT NULL,
  `DATE_UPDATED` datetime DEFAULT NULL,
  `UNIT_ID` bigint(20) DEFAULT NULL,
  `DATE_CREATED` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `TOTAL_COST` decimal(10,2) NOT NULL DEFAULT 0.00,
  `EXPIRATION_DATE` date NOT NULL,
  `LOCATION_ID` int(11) DEFAULT NULL,
  PRIMARY KEY (`SUPPLY_ID`) USING BTREE,
  KEY `idx_vitamin_name` (`SUPPLY_NAME`(191)) USING BTREE,
  KEY `fk_vitamin_location` (`LOCATION_ID`) USING BTREE,
  CONSTRAINT `fk_vitamin_location` FOREIGN KEY (`LOCATION_ID`) REFERENCES `locations` (`LOCATION_ID`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Table structure for livestock_book_entries
-- ----------------------------
DROP TABLE IF EXISTS `livestock_book_entries`;
CREATE TABLE `livestock_book_entries` (
  `ENTRY_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_ID` int(11) NOT NULL,
  `ENTRY_DATE` datetime NOT NULL,
  `ENTRY_TYPE` varchar(20) NOT NULL COMMENT 'opening, purchase, feed, medication, vaccination, vitamins, transfer_in, transfer_out, sale, mortality, reversal',
  `AMOUNT` decimal(14,2) NOT NULL COMMENT '+ adds to the book value, - takes from it',
  `ACCT_TXN_ID` int(11) DEFAULT NULL COMMENT 'transaction in the books (transactions.id)',
  `SOURCE_TABLE` varchar(40) DEFAULT NULL,
  `SOURCE_ID` varchar(60) DEFAULT NULL COMMENT 'row or batch in the farm table',
  `NOTES` varchar(255) DEFAULT NULL,
  `CREATED_BY` int(11) DEFAULT NULL,
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`ENTRY_ID`) USING BTREE,
  KEY `idx_lbe_animal` (`ANIMAL_ID`) USING BTREE,
  KEY `idx_lbe_txn` (`ACCT_TXN_ID`) USING BTREE,
  KEY `idx_lbe_source` (`SOURCE_TABLE`,`SOURCE_ID`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Records of livestock_book_entries
-- ----------------------------
INSERT INTO `livestock_book_entries` (`ENTRY_ID`, `ANIMAL_ID`, `ENTRY_DATE`, `ENTRY_TYPE`, `AMOUNT`, `ACCT_TXN_ID`, `SOURCE_TABLE`, `SOURCE_ID`, `NOTES`, `CREATED_BY`, `CREATED_AT`) VALUES
('1', '148', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '148', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('2', '149', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '149', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('3', '155', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '155', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('4', '164', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '164', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('5', '165', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '165', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('6', '166', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '166', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('7', '167', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '167', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('8', '168', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '168', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('9', '169', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '169', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('10', '170', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '170', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('11', '171', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '171', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('12', '172', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '172', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('13', '173', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '173', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('14', '174', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '174', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('15', '188', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '188', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('16', '189', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '189', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('17', '190', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '190', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('18', '191', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '191', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('19', '192', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '192', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('20', '193', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '193', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('21', '194', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '194', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('22', '195', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '195', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('23', '196', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '196', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('24', '197', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '197', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('25', '198', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '198', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('26', '199', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '199', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('27', '200', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '200', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('28', '201', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '201', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('29', '202', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '202', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('30', '203', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '203', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('31', '204', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '204', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('32', '205', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '205', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('33', '206', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '206', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('34', '207', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '207', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('35', '208', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '208', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('36', '209', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '209', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('37', '210', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '210', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('38', '211', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '211', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('39', '212', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '212', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('40', '213', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '213', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('41', '214', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '214', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('42', '215', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '215', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('43', '216', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '216', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('44', '217', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '217', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('45', '218', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '218', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('46', '219', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '219', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('47', '220', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '220', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('48', '221', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '221', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('49', '222', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '222', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('50', '223', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '223', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('51', '224', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '224', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('52', '225', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '225', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('53', '226', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '226', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('54', '227', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '227', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('55', '228', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '228', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('56', '229', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '229', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('57', '230', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '230', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('58', '231', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '231', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('59', '232', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '232', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('60', '233', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '233', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('61', '234', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '234', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('62', '235', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '235', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('63', '236', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '236', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('64', '237', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '237', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('65', '238', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '238', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('66', '239', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '239', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('67', '240', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '240', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('68', '241', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '241', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('69', '242', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '242', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('70', '243', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '243', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('71', '244', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '244', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('72', '245', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '245', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('73', '246', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '246', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('74', '247', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '247', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('75', '248', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '248', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('76', '249', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '249', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('77', '250', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '250', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('78', '251', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '251', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('79', '252', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '252', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('80', '253', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '253', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('81', '254', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '254', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('82', '255', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '255', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('83', '256', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '256', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('84', '257', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '257', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('85', '258', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '258', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('86', '259', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '259', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('87', '260', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '260', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('88', '261', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '261', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('89', '262', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '262', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('90', '263', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '263', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('91', '264', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '264', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('92', '265', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '265', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('93', '266', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '266', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('94', '267', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '267', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('95', '268', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '268', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('96', '269', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '269', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('97', '270', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '270', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('98', '271', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '271', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('99', '272', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '272', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('100', '273', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '273', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44');
INSERT INTO `livestock_book_entries` (`ENTRY_ID`, `ANIMAL_ID`, `ENTRY_DATE`, `ENTRY_TYPE`, `AMOUNT`, `ACCT_TXN_ID`, `SOURCE_TABLE`, `SOURCE_ID`, `NOTES`, `CREATED_BY`, `CREATED_AT`) VALUES
('101', '274', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '274', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('102', '275', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '275', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('103', '276', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '276', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('104', '277', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '277', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('105', '278', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '278', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('106', '279', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '279', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('107', '280', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '280', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('108', '281', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '281', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('109', '282', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '282', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('110', '283', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '283', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('111', '284', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '284', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('112', '285', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '285', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('113', '286', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '286', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('114', '287', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '287', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('115', '288', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '288', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('116', '289', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '289', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('117', '290', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '290', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('118', '291', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '291', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('119', '292', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '292', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('120', '293', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '293', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('121', '294', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '294', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('122', '295', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '295', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('123', '296', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '296', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('124', '297', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '297', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('125', '298', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '298', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('126', '299', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '299', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('127', '300', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '300', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('128', '301', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '301', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('129', '302', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '302', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('130', '303', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '303', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('131', '304', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '304', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('132', '305', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '305', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('133', '306', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '306', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('134', '307', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '307', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('135', '308', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '308', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('136', '309', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '309', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('137', '310', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '310', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('138', '311', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '311', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('139', '312', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '312', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('140', '313', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '313', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('141', '314', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '314', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('142', '315', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '315', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('143', '316', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '316', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('144', '317', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '317', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('145', '318', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '318', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('146', '319', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '319', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('147', '320', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '320', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('148', '321', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '321', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('149', '322', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '322', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('150', '323', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '323', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('151', '324', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '324', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('152', '325', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '325', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('153', '326', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '326', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('154', '327', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '327', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('155', '328', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '328', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('156', '329', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '329', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('157', '330', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '330', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('158', '331', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '331', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('159', '332', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '332', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('160', '333', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '333', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('161', '334', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '334', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('162', '335', '2026-10-27 00:00:00', 'opening', '3500.00', '3', 'animal_records', '335', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('163', '420', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '420', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('164', '421', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '421', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('165', '422', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '422', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('166', '423', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '423', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('167', '424', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '424', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('168', '425', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '425', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('169', '426', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '426', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('170', '427', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '427', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44'),
('171', '428', '2026-10-27 00:00:00', 'opening', '20000.00', '3', 'animal_records', '428', 'Acquisition, feed, medicine, vaccine and vitamin costs before the books, less costs passed on to piglets', NULL, '2026-10-26 17:24:44');

-- ----------------------------
-- Table structure for locations
-- ----------------------------
DROP TABLE IF EXISTS `locations`;
CREATE TABLE `locations` (
  `LOCATION_ID` int(11) NOT NULL AUTO_INCREMENT,
  `LOCATION_NAME` varchar(200) NOT NULL,
  `COMPLETE_ADDRESS` varchar(1000) DEFAULT NULL,
  `CREATED_AT` datetime DEFAULT NULL,
  `UPDATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `LONGITUDE` decimal(9,6) DEFAULT NULL,
  `LATITUDE` decimal(9,6) DEFAULT NULL,
  `WEANING_DAYS` int(11) DEFAULT 30,
  PRIMARY KEY (`LOCATION_ID`) USING BTREE,
  KEY `idx_location_name` (`LOCATION_NAME`(191)) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Records of locations
-- ----------------------------
INSERT INTO `locations` (`LOCATION_ID`, `LOCATION_NAME`, `COMPLETE_ADDRESS`, `CREATED_AT`, `UPDATED_AT`, `LONGITUDE`, `LATITUDE`, `WEANING_DAYS`) VALUES
('14', 'Subaspa Farm Aloguinsan', 'Lower Fatima Rosario, Aloguinsan, Cebu', '2026-03-16 14:16:45', '2026-03-16 14:20:54', '123.992086', '10.318014', '30'),
('15', 'MCV Farm Asturias', 'Brgy Bago, Cebu, Asturias', '2026-03-23 18:26:46', '2026-03-24 14:20:58', '123.620050', '10.283032', '30');

-- ----------------------------
-- Table structure for memorized_reports
-- ----------------------------
DROP TABLE IF EXISTS `memorized_reports`;
CREATE TABLE `memorized_reports` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `group_name` varchar(60) DEFAULT NULL,
  `report_key` varchar(60) NOT NULL,
  `query_string` text DEFAULT NULL,
  `is_shared` tinyint(1) NOT NULL DEFAULT 0,
  `schedule` varchar(10) DEFAULT NULL,
  `email_to` varchar(255) DEFAULT NULL,
  `last_sent_at` datetime DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `fk_mr_user` (`created_by`),
  CONSTRAINT `fk_mr_user` FOREIGN KEY (`created_by`) REFERENCES `acct_users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for memorized_txns
-- ----------------------------
DROP TABLE IF EXISTS `memorized_txns`;
CREATE TABLE `memorized_txns` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `group_name` varchar(60) DEFAULT NULL,
  `txn_type` varchar(30) NOT NULL,
  `entity_label` varchar(160) DEFAULT NULL,
  `amount` decimal(15,2) NOT NULL DEFAULT 0.00,
  `payload` longtext NOT NULL,
  `how` varchar(20) NOT NULL DEFAULT 'remind',
  `frequency` varchar(10) NOT NULL DEFAULT 'monthly',
  `every_n` int(11) NOT NULL DEFAULT 1,
  `next_date` date DEFAULT NULL,
  `days_in_advance` int(11) NOT NULL DEFAULT 5,
  `remaining` int(11) DEFAULT NULL,
  `end_date` date DEFAULT NULL,
  `last_entered` date DEFAULT NULL,
  `entered_count` int(11) NOT NULL DEFAULT 0,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `notes` varchar(255) DEFAULT NULL,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ix_mt_due` (`is_active`,`next_date`),
  KEY `ix_mt_type` (`txn_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for modules
-- ----------------------------
DROP TABLE IF EXISTS `modules`;
CREATE TABLE `modules` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(20) NOT NULL,
  `name` varchar(80) NOT NULL,
  `icon` varchar(40) DEFAULT NULL,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_modules_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of modules
-- ----------------------------
INSERT INTO `modules` (`id`, `code`, `name`, `icon`, `sort_order`) VALUES
('1', 'home', 'Home', 'house', '1'),
('2', 'coa', 'Financial Set-up & Reports', 'journal-bookmark', '2'),
('3', 'fa', 'Fixed Assets', 'building', '3'),
('4', 'cust', 'Customers', 'people', '4'),
('5', 'vend', 'Vendors', 'truck', '5'),
('6', 'inv', 'Inventory', 'box-seam', '6'),
('7', 'pos', 'Point of Sale', 'cart', '7'),
('8', 'bank', 'Banking', 'bank', '8'),
('9', 'bir', 'BIR Reports', 'file-earmark-ruled', '9'),
('10', 'admin', 'System Administration', 'shield-lock', '10');

-- ----------------------------
-- Table structure for mortality_records
-- ----------------------------
DROP TABLE IF EXISTS `mortality_records`;
CREATE TABLE `mortality_records` (
  `mortality_id` int(11) NOT NULL AUTO_INCREMENT,
  `animal_id` int(11) NOT NULL,
  `mortality_date` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `recipient_buyer` varchar(255) DEFAULT NULL,
  `weight_at_death` decimal(10,2) DEFAULT NULL,
  `recovered_cost` decimal(12,2) NOT NULL DEFAULT 0.00,
  `cost_acquisition` decimal(12,2) DEFAULT 0.00,
  `cost_feed_total` decimal(12,2) DEFAULT 0.00,
  `cost_medication_total` decimal(12,2) DEFAULT 0.00,
  `cost_vaccination_total` decimal(12,2) DEFAULT 0.00,
  `cost_checkup_total` decimal(12,2) DEFAULT 0.00,
  `cost_vitamins_total` decimal(12,2) DEFAULT 0.00,
  `cost_overhead` decimal(12,2) DEFAULT 0.00,
  `total_net_worth` decimal(12,2) DEFAULT 0.00,
  `net_profit_loss` decimal(12,2) DEFAULT 0.00,
  `loss_reason` varchar(100) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `created_by` int(11) DEFAULT NULL,
  `batch_id` varchar(50) DEFAULT NULL,
  `customer_id` int(11) DEFAULT NULL COMMENT 'buyer of the carcass in the books (customers.id)',
  `acct_txn_id` int(11) DEFAULT NULL COMMENT 'mortality loss entry in the books (transactions.id)',
  `recovery_txn_id` int(11) DEFAULT NULL COMMENT 'sales receipt for the amount recovered',
  `book_value` decimal(12,2) DEFAULT NULL COMMENT 'book value relieved from Livestock',
  PRIMARY KEY (`mortality_id`) USING BTREE,
  KEY `idx_mortality_animal` (`animal_id`) USING BTREE,
  KEY `ix_mr_date` (`mortality_date`),
  KEY `ix_mr_batch` (`batch_id`),
  CONSTRAINT `mortality_records_ibfk_1` FOREIGN KEY (`animal_id`) REFERENCES `animal_records` (`ANIMAL_ID`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Records of mortality_records
-- ----------------------------
INSERT INTO `mortality_records` (`mortality_id`, `animal_id`, `mortality_date`, `recipient_buyer`, `weight_at_death`, `recovered_cost`, `cost_acquisition`, `cost_feed_total`, `cost_medication_total`, `cost_vaccination_total`, `cost_checkup_total`, `cost_vitamins_total`, `cost_overhead`, `total_net_worth`, `net_profit_loss`, `loss_reason`, `notes`, `created_by`, `batch_id`, `customer_id`, `acct_txn_id`, `recovery_txn_id`, `book_value`) VALUES
('1', '187', '2026-05-11 05:00:00', 'N/A', '0.00', '4500.00', '0.00', '0.00', '0.00', '0.00', '0.00', '0.00', '0.00', '0.00', '4500.00', 'Deceased', 'Died 4 days after arrival. est feeds usage pre starter  of 2.5kg  @52.72/kilo = P131.8 + Transport + Labor Cost', '23', NULL, '1', NULL, NULL, NULL);

-- ----------------------------
-- Table structure for operational_cost
-- ----------------------------
DROP TABLE IF EXISTS `operational_cost`;
CREATE TABLE `operational_cost` (
  `op_cost_id` int(11) NOT NULL AUTO_INCREMENT,
  `animal_id` int(11) NOT NULL,
  `operation_cost` decimal(10,2) NOT NULL DEFAULT 0.00,
  `description` varchar(255) DEFAULT 'Operational Cost',
  `datetime_created` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`op_cost_id`) USING BTREE,
  KEY `idx_anim_date` (`animal_id`,`datetime_created`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Records of operational_cost
-- ----------------------------
INSERT INTO `operational_cost` (`op_cost_id`, `animal_id`, `operation_cost`, `description`, `datetime_created`) VALUES
('1', '67', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('2', '68', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('3', '74', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('4', '75', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('5', '76', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('6', '77', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('7', '78', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('8', '79', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('9', '80', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('10', '81', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('11', '82', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('12', '83', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('13', '84', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('14', '85', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('15', '87', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('16', '88', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('17', '89', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('18', '90', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('19', '91', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('20', '92', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('21', '93', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('22', '94', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('23', '95', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('24', '96', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('25', '97', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('26', '98', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('27', '99', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('28', '100', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('29', '101', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('30', '102', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('31', '103', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('32', '104', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('33', '105', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('34', '106', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('35', '107', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('36', '108', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('37', '109', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('38', '110', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('39', '111', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('40', '112', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('41', '127', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('42', '128', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('43', '129', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('44', '130', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('45', '131', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('46', '132', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('47', '133', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('48', '134', '150.00', 'Feed: Hog Starter (5kg)', '2026-03-15 12:00:00'),
('49', '68', '15.00', 'Vitamin: Vitamin C (Qty: 10)', '2026-03-15 12:00:00'),
('50', '68', '18.57', 'Treatment: Paracetamol (Qty: 10)', '2026-03-15 12:00:00'),
('51', '68', '100.00', 'Checkup Cost (ID: 56)', '2026-03-15 12:00:00'),
('52', '68', '15.00', 'Vaccine: ASF Vaccine (Qty: 10)', '2026-03-15 12:00:00'),
('53', '70', '-7500.00', 'Transfer: Cost to Piglets (Ref: TRF-15)', '2026-03-15 20:45:19'),
('54', '67', '-1500.00', 'Transfer: Cost to Piglets (Ref: TRF-15)', '2026-03-15 20:45:19');

-- ----------------------------
-- Table structure for other_names
-- ----------------------------
DROP TABLE IF EXISTS `other_names`;
CREATE TABLE `other_names` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name_type` varchar(10) NOT NULL DEFAULT 'other',
  `name` varchar(120) NOT NULL,
  `employee_no` varchar(30) DEFAULT NULL,
  `position` varchar(80) DEFAULT NULL,
  `phone` varchar(40) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `tin` varchar(30) DEFAULT NULL,
  `notes` varchar(255) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ix_other_names_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for pages
-- ----------------------------
DROP TABLE IF EXISTS `pages`;
CREATE TABLE `pages` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `page_key` varchar(60) NOT NULL,
  `module_id` int(10) unsigned NOT NULL,
  `name` varchar(120) NOT NULL,
  `page_type` enum('center','transaction','list','report','setup','admin') NOT NULL DEFAULT 'transaction',
  `menu_group` varchar(40) DEFAULT NULL,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `show_in_menu` tinyint(1) NOT NULL DEFAULT 1,
  `description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_pages_key` (`page_key`),
  KEY `fk_pages_module` (`module_id`),
  CONSTRAINT `fk_pages_module` FOREIGN KEY (`module_id`) REFERENCES `modules` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of pages
-- ----------------------------
INSERT INTO `pages` (`id`, `page_key`, `module_id`, `name`, `page_type`, `menu_group`, `sort_order`, `show_in_menu`, `description`) VALUES
('1', 'home.dashboard', '1', 'Home Dashboard', 'center', 'Home', '10', '1', NULL),
('2', 'home.reports', '1', 'Report Center', 'center', 'Home', '20', '1', NULL),
('3', 'home.memorized', '1', 'Memorized Reports', 'list', 'Home', '30', '1', NULL),
('4', 'home.report_layouts', '1', 'Saved Report Layouts', 'list', 'Home', '40', '1', NULL),
('5', 'home.search', '1', 'Search', 'center', 'Home', '50', '0', NULL),
('6', 'home.find', '1', 'Find', 'center', 'Home', '60', '1', NULL),
('7', 'rpt.find', '1', 'Find Results', 'report', 'Reports', '70', '0', NULL),
('8', 'coa.accounts', '2', 'Chart of Accounts', 'list', 'Lists', '80', '1', NULL),
('9', 'coa.classes', '2', 'Class List', 'list', 'Lists', '90', '1', NULL),
('10', 'coa.names', '2', 'Employees & Other Names', 'list', 'Lists', '100', '1', NULL),
('11', 'coa.memorized_txns', '2', 'Memorized Transactions', 'list', 'Lists', '110', '1', NULL),
('12', 'coa.budgets', '2', 'Set Up Budgets', 'setup', 'Setup', '120', '1', NULL),
('13', 'coa.journal', '2', 'Make Journal Entries', 'transaction', 'Transactions', '130', '1', NULL),
('14', 'coa.default_accounts', '2', 'Module Default Accounts', 'setup', 'Setup', '140', '1', NULL),
('15', 'coa.lists', '2', 'Terms, Tax Codes & Other Lists', 'setup', 'Setup', '150', '1', NULL),
('16', 'rpt.trial_balance', '2', 'Trial Balance', 'report', 'Reports', '160', '1', NULL),
('17', 'rpt.balance_sheet', '2', 'Balance Sheet', 'report', 'Reports', '170', '1', NULL),
('18', 'rpt.balance_sheet_class', '2', 'Balance Sheet by Class', 'report', 'Reports', '180', '1', NULL),
('19', 'rpt.trial_balance_range', '2', 'Trial Balance by Date Range', 'report', 'Reports', '190', '1', NULL),
('20', 'rpt.trial_balance_totals', '2', 'Trial Balance of Totals', 'report', 'Reports', '200', '1', NULL),
('21', 'rpt.balance_sheet_range', '2', 'Balance Sheet by Date Range', 'report', 'Reports', '210', '1', NULL),
('22', 'rpt.budget_income', '2', 'Income Statement vs Budget', 'report', 'Reports', '220', '1', NULL),
('23', 'rpt.budget_balance', '2', 'Balance Sheet vs Budget', 'report', 'Reports', '230', '1', NULL),
('24', 'rpt.income_statement', '2', 'Income Statement', 'report', 'Reports', '240', '1', NULL),
('25', 'rpt.income_statement_class', '2', 'Income Statement by Class', 'report', 'Reports', '250', '1', NULL),
('26', 'rpt.cmp_is_month', '2', 'Comparative Income Statement by Month', 'report', 'Reports', '260', '1', NULL),
('27', 'rpt.cmp_is_quarter', '2', 'Comparative Income Statement by Quarter', 'report', 'Reports', '270', '1', NULL),
('28', 'rpt.cmp_is_year', '2', 'Comparative Income Statement by Year', 'report', 'Reports', '280', '1', NULL),
('29', 'rpt.cmp_is_custom', '2', 'Comparative Income Statement by Custom Range', 'report', 'Reports', '290', '1', NULL),
('30', 'rpt.cmp_bs_month', '2', 'Comparative Balance Sheet by Month', 'report', 'Reports', '300', '1', NULL),
('31', 'rpt.cmp_bs_quarter', '2', 'Comparative Balance Sheet by Quarter', 'report', 'Reports', '310', '1', NULL),
('32', 'rpt.cmp_bs_year', '2', 'Comparative Balance Sheet by Year', 'report', 'Reports', '320', '1', NULL),
('33', 'rpt.cmp_bs_custom', '2', 'Comparative Balance Sheet by Custom Date', 'report', 'Reports', '330', '1', NULL),
('34', 'rpt.cash_flow', '2', 'Statement of Cash Flows', 'report', 'Reports', '340', '1', NULL),
('35', 'rpt.general_ledger', '2', 'General Ledger', 'report', 'Reports', '350', '1', NULL),
('36', 'rpt.subsidiary_ledger', '2', 'Subsidiary Ledger', 'report', 'Reports', '360', '1', NULL),
('37', 'rpt.schedule_of_accounts', '2', 'Schedule of Accounts', 'report', 'Reports', '370', '1', NULL),
('38', 'rpt.journal', '2', 'Journal', 'report', 'Reports', '380', '1', NULL),
('39', 'fa.register', '3', 'Fixed Asset Register', 'center', 'Transactions', '390', '1', NULL),
('40', 'fa.depreciation', '3', 'Run Depreciation', 'transaction', 'Transactions', '400', '1', NULL),
('41', 'fa.disposal', '3', 'Dispose of Assets', 'transaction', 'Transactions', '410', '1', NULL),
('42', 'fa.maintenance', '3', 'Asset Maintenance', 'transaction', 'Transactions', '420', '1', NULL),
('43', 'fa.pm', '3', 'Preventive Maintenance', 'transaction', 'Transactions', '430', '1', NULL),
('44', 'fa.categories', '3', 'Asset Categories', 'setup', 'Setup', '440', '1', NULL),
('45', 'fa.locations', '3', 'Asset Locations', 'setup', 'Setup', '450', '1', NULL),
('46', 'rpt.fa_register', '3', 'Fixed Asset Register Report', 'report', 'Reports', '460', '1', NULL),
('47', 'rpt.fa_schedule', '3', 'Depreciation Schedule by Asset', 'report', 'Reports', '470', '1', NULL),
('48', 'rpt.fa_by_category', '3', 'Depreciation by Category', 'report', 'Reports', '480', '1', NULL),
('49', 'rpt.fa_additions', '3', 'Additions and Disposals', 'report', 'Reports', '490', '1', NULL),
('50', 'rpt.fa_maint_history', '3', 'Maintenance History', 'report', 'Reports', '500', '1', NULL),
('51', 'rpt.fa_maint_cost', '3', 'Maintenance Cost by Asset', 'report', 'Reports', '510', '1', NULL),
('52', 'rpt.fa_maint_parts', '3', 'Spare Parts Used', 'report', 'Reports', '520', '1', NULL),
('53', 'rpt.fa_maint_labor', '3', 'Maintenance Labor', 'report', 'Reports', '530', '1', NULL),
('54', 'rpt.fa_pm_upcoming', '3', 'Upcoming Preventive Maintenance', 'report', 'Reports', '540', '1', NULL),
('55', 'rpt.fa_pm_log', '3', 'Completed Preventive Maintenance', 'report', 'Reports', '550', '1', NULL),
('56', 'cust.center', '4', 'Customer Center', 'center', 'Transactions', '560', '1', NULL),
('57', 'cust.estimates', '4', 'Create Estimates', 'transaction', 'Transactions', '570', '1', NULL),
('58', 'cust.sales_orders', '4', 'Create Sales Orders', 'transaction', 'Transactions', '580', '1', NULL),
('59', 'cust.invoices', '4', 'Create Invoices', 'transaction', 'Transactions', '590', '1', NULL),
('60', 'cust.batch_invoices', '4', 'Create Batch Invoices', 'transaction', 'Transactions', '600', '1', NULL),
('61', 'cust.sales_receipts', '4', 'Enter Sales Receipts', 'transaction', 'Transactions', '610', '1', NULL),
('62', 'cust.statement_charges', '4', 'Enter Statement Charges', 'transaction', 'Transactions', '620', '1', NULL),
('63', 'cust.statements', '4', 'Create Statements', 'transaction', 'Transactions', '630', '1', NULL),
('64', 'cust.finance_charges', '4', 'Assess Finance Charges', 'transaction', 'Transactions', '640', '1', NULL),
('65', 'cust.forecast', '4', 'Set Up Forecast', 'setup', 'Transactions', '650', '1', NULL),
('66', 'cust.payments', '4', 'Receive Payments', 'transaction', 'Transactions', '660', '1', NULL),
('67', 'cust.credit_memos', '4', 'Create Credit Memos/Refunds', 'transaction', 'Transactions', '670', '1', NULL),
('68', 'rpt.ar_aging_summary', '4', 'A/R Aging Summary', 'report', 'Customer and Receivables Reports', '680', '1', NULL),
('69', 'rpt.ar_aging_detail', '4', 'A/R Aging Detail', 'report', 'Customer and Receivables Reports', '690', '1', NULL),
('70', 'rpt.customer_balance_summary', '4', 'Customer Balance Summary', 'report', 'Customer and Receivables Reports', '700', '1', NULL),
('71', 'rpt.customer_balance_detail', '4', 'Customer Balance Detail', 'report', 'Customer and Receivables Reports', '710', '1', NULL),
('72', 'rpt.open_invoices', '4', 'Open Invoices', 'report', 'Customer and Receivables Reports', '720', '1', NULL),
('73', 'rpt.collections', '4', 'Collections Report', 'report', 'Customer and Receivables Reports', '730', '1', NULL),
('74', 'rpt.avg_days_summary', '4', 'Average Days to Pay Summary', 'report', 'Customer and Receivables Reports', '740', '1', NULL),
('75', 'rpt.avg_days_detail', '4', 'Average Days to Pay', 'report', 'Customer and Receivables Reports', '750', '1', NULL),
('76', 'rpt.ar_graph', '4', 'Accounts Receivable Graph', 'report', 'Customer and Receivables Reports', '760', '1', NULL),
('77', 'rpt.unbilled_costs', '4', 'Unbilled Cost by Job', 'report', 'Customer and Receivables Reports', '770', '1', NULL),
('78', 'rpt.txn_list_customer', '4', 'Transaction List by Customer', 'report', 'Customer and Receivables Reports', '780', '1', NULL),
('79', 'rpt.item_price_list', '4', 'Item Price List', 'report', 'Customer and Receivables Reports', '790', '1', NULL),
('80', 'rpt.sales_customer_summary', '4', 'Sales by Customer Summary', 'report', 'Sales Reports', '800', '1', NULL),
('81', 'rpt.forecast_vs_actual', '4', 'Forecast vs Actual by Customer', 'report', 'Sales Reports', '810', '1', NULL),
('82', 'rpt.sales_customer_detail', '4', 'Sales by Customer Detail', 'report', 'Sales Reports', '820', '1', NULL),
('83', 'rpt.income_customer_summary', '4', 'Income by Customer Summary', 'report', 'Sales Reports', '830', '1', NULL),
('84', 'rpt.income_customer_detail', '4', 'Income by Customer Detail', 'report', 'Sales Reports', '840', '1', NULL),
('85', 'rpt.sales_item_summary', '4', 'Sales by Item Summary', 'report', 'Sales Reports', '850', '1', NULL),
('86', 'rpt.sales_item_detail', '4', 'Sales by Item Detail', 'report', 'Sales Reports', '860', '1', NULL),
('87', 'rpt.sales_item_group', '4', 'Sales by Item Group', 'report', 'Sales Reports', '870', '1', NULL),
('88', 'rpt.sales_rep_summary', '4', 'Sales by Rep Summary', 'report', 'Sales Reports', '880', '1', NULL),
('89', 'rpt.sales_rep_detail', '4', 'Sales by Rep Detail', 'report', 'Sales Reports', '890', '1', NULL),
('90', 'rpt.inventory_sales_site', '4', 'Inventory Sales by Site', 'report', 'Sales Reports', '900', '1', NULL),
('91', 'rpt.sales_inv_movement', '4', 'Sales Report Through Inventory Movement', 'report', 'Sales Reports', '910', '1', NULL),
('92', 'rpt.pending_sales', '4', 'Pending Sales', 'report', 'Sales Reports', '920', '1', NULL),
('93', 'rpt.open_so_customer', '4', 'Open Sales Orders by Customer', 'report', 'Sales Reports', '930', '1', NULL),
('94', 'rpt.open_so_item', '4', 'Open Sales Orders by Item', 'report', 'Sales Reports', '940', '1', NULL),
('95', 'vend.center', '5', 'Vendor Center', 'center', 'Transactions', '950', '1', NULL),
('96', 'vend.bill_tracker', '5', 'Bill Tracker', 'center', 'Transactions', '960', '1', NULL),
('97', 'vend.bills', '5', 'Enter Bills', 'transaction', 'Transactions', '970', '1', NULL),
('98', 'vend.debit_memos', '5', 'Supplier Debit Memos', 'transaction', 'Transactions', '980', '1', NULL),
('99', 'vend.pay_bills', '5', 'Pay Bills', 'transaction', 'Transactions', '990', '1', NULL),
('100', 'vend.receipts', '5', 'Receipt Management', 'transaction', 'Transactions', '1000', '1', NULL);
INSERT INTO `pages` (`id`, `page_key`, `module_id`, `name`, `page_type`, `menu_group`, `sort_order`, `show_in_menu`, `description`) VALUES
('101', 'vend.purchase_orders', '5', 'Create Purchase Orders', 'transaction', 'Transactions', '1010', '1', NULL),
('102', 'vend.receive_bill', '5', 'Receive Items and Enter Bills', 'transaction', 'Transactions', '1020', '1', NULL),
('103', 'vend.receive_items', '5', 'Receive Items', 'transaction', 'Transactions', '1030', '1', NULL),
('104', 'vend.bill_received', '5', 'Enter Bill for Received Items', 'transaction', 'Transactions', '1040', '1', NULL),
('105', 'vend.advances', '5', 'Advances to Suppliers', 'transaction', 'Transactions', '1050', '1', NULL),
('106', 'rpt.ap_aging_summary', '5', 'A/P Aging Summary', 'report', 'Vendors and Payables Reports', '1060', '1', NULL),
('107', 'rpt.ap_aging_detail', '5', 'A/P Aging Detail', 'report', 'Vendors and Payables Reports', '1070', '1', NULL),
('108', 'rpt.vendor_balance_summary', '5', 'Vendor Balance Summary', 'report', 'Vendors and Payables Reports', '1080', '1', NULL),
('109', 'rpt.vendor_balance_detail', '5', 'Vendor Balance Detail', 'report', 'Vendors and Payables Reports', '1090', '1', NULL),
('110', 'rpt.unpaid_bills', '5', 'Unpaid Bills Detail', 'report', 'Vendors and Payables Reports', '1100', '1', NULL),
('111', 'rpt.txn_list_vendor', '5', 'Transaction List by Vendor', 'report', 'Vendors and Payables Reports', '1110', '1', NULL),
('112', 'rpt.vendor_contacts', '5', 'Vendor Contact List', 'report', 'Vendors and Payables Reports', '1120', '1', NULL),
('113', 'rpt.expenses_vendor_summary', '5', 'Expenses by Vendor Summary', 'report', 'Vendors and Payables Reports', '1130', '1', NULL),
('114', 'rpt.expenses_vendor_detail', '5', 'Expenses by Vendor Detail', 'report', 'Vendors and Payables Reports', '1140', '1', NULL),
('115', 'rpt.vendor_advances', '5', 'Advances to Suppliers', 'report', 'Vendors and Payables Reports', '1150', '1', NULL),
('116', 'inv.center', '6', 'Inventory Center', 'center', 'Transactions', '1160', '1', NULL),
('117', 'inv.items', '6', 'Item List', 'list', 'Lists', '1170', '1', NULL),
('118', 'inv.categories', '6', 'Category List', 'list', 'Lists', '1180', '1', NULL),
('119', 'inv.sites', '6', 'Inventory Site List', 'list', 'Lists', '1190', '1', NULL),
('120', 'inv.uom', '6', 'U/M Set List', 'list', 'Lists', '1200', '1', NULL),
('121', 'inv.formulas', '6', 'Processing Formulas (Multi-Output BOM)', 'list', 'Lists', '1210', '1', NULL),
('122', 'inv.transfers', '6', 'Transfer Inventory', 'transaction', 'Transactions', '1220', '1', NULL),
('123', 'inv.adjust', '6', 'Adjust Quantity/Value on Hand', 'transaction', 'Transactions', '1230', '1', NULL),
('124', 'inv.build', '6', 'Build Assemblies', 'transaction', 'Transactions', '1240', '1', NULL),
('125', 'inv.process', '6', 'Disassemble / Process Items', 'transaction', 'Transactions', '1250', '1', NULL),
('126', 'inv.physical_count', '6', 'Physical Inventory Count', 'transaction', 'Transactions', '1260', '1', NULL),
('127', 'inv.change_prices', '6', 'Change Item Prices', 'transaction', 'Transactions', '1270', '1', NULL),
('128', 'inv.set_prices', '6', 'Set Item Prices and Levels', 'transaction', 'Transactions', '1280', '1', NULL),
('129', 'rpt.qoh_by_site', '6', 'Quantity on Hand by Site', 'report', 'Inventory Reports', '1290', '1', NULL),
('130', 'rpt.inv_valuation_summary', '6', 'Inventory Valuation Summary', 'report', 'Inventory Reports', '1300', '1', NULL),
('131', 'rpt.inv_valuation_site', '6', 'Inventory Valuation Summary by Site', 'report', 'Inventory Reports', '1310', '1', NULL),
('132', 'rpt.inv_valuation_detail', '6', 'Inventory Valuation Detail', 'report', 'Inventory Reports', '1320', '1', NULL),
('133', 'rpt.avg_cost_changes', '6', 'Average Cost Changes', 'report', 'Inventory Reports', '1330', '1', NULL),
('134', 'rpt.stock_status_item', '6', 'Inventory Stock Status by Item', 'report', 'Inventory Reports', '1340', '1', NULL),
('135', 'rpt.stock_status_vendor', '6', 'Inventory Stock Status by Vendor', 'report', 'Inventory Reports', '1350', '1', NULL),
('136', 'rpt.stock_status_site', '6', 'Inventory Stock Status by Site', 'report', 'Inventory Reports', '1360', '1', NULL),
('137', 'rpt.physical_worksheet', '6', 'Physical Inventory Worksheet', 'report', 'Inventory Reports', '1370', '1', NULL),
('138', 'rpt.pending_builds', '6', 'Pending Builds', 'report', 'Inventory Reports', '1380', '1', NULL),
('139', 'rpt.pending_builds_site', '6', 'Pending Builds by Site', 'report', 'Inventory Reports', '1390', '1', NULL),
('140', 'rpt.processing_register', '6', 'Processing & Disassembly Register', 'report', 'Inventory Reports', '1400', '1', NULL),
('141', 'rpt.coproduct_costs', '6', 'Co-product & By-product Cost Allocation', 'report', 'Inventory Reports', '1410', '1', NULL),
('142', 'rpt.process_yield', '6', 'Processing Yield Analysis', 'report', 'Inventory Reports', '1420', '1', NULL),
('143', 'rpt.negative_inventory', '6', 'Negative Inventory Listing', 'report', 'Inventory Reports', '1430', '1', NULL),
('144', 'rpt.inv_no_movement', '6', 'No. of Days Inventory Has No Movement', 'report', 'Inventory Reports', '1440', '1', NULL),
('145', 'rpt.inv_custom', '6', 'Customized Inventory Report', 'report', 'Inventory Reports', '1450', '1', NULL),
('146', 'rpt.inv_movement_summary', '6', 'Inventory Movement Summary Report', 'report', 'Inventory Reports', '1460', '1', NULL),
('147', 'rpt.inv_movement_detail', '6', 'Inventory Movement Detailed Report', 'report', 'Inventory Reports', '1470', '1', NULL),
('148', 'rpt.inv_movement_txns', '6', 'Inventory Movement Transactions', 'report', 'Inventory Reports', '1480', '0', NULL),
('149', 'pos.register', '7', 'POS Register', 'transaction', 'Transactions', '1490', '1', NULL),
('150', 'pos.shifts', '7', 'Shifts, Cash Drops & Readings', 'transaction', 'Transactions', '1500', '1', NULL),
('151', 'pos.receipts', '7', 'POS Receipts, Returns & Voids', 'transaction', 'Transactions', '1510', '1', NULL),
('152', 'pos.approval_codes', '7', 'Approval Codes', 'transaction', 'Transactions', '1520', '1', NULL),
('153', 'pos.terminals', '7', 'POS Terminals', 'setup', 'Setup', '1530', '1', NULL),
('154', 'rpt.pos_sales_txn', '7', 'POS Sales by Transaction No. (detail)', 'report', 'Reports', '1540', '1', NULL),
('155', 'rpt.pos_sales_item', '7', 'POS Sales by Item', 'report', 'Reports', '1550', '1', NULL),
('156', 'rpt.pos_sales_item_group', '7', 'POS Sales by Item Group', 'report', 'Reports', '1560', '1', NULL),
('157', 'rpt.pos_sales_category', '7', 'POS Sales by Category', 'report', 'Reports', '1570', '1', NULL),
('158', 'rpt.pos_sales_cashier', '7', 'POS Sales by Cashier & Payment Method', 'report', 'Reports', '1580', '1', NULL),
('159', 'rpt.pos_sales_payment', '7', 'POS Sales by Payment Method', 'report', 'Reports', '1590', '0', NULL),
('160', 'rpt.pos_sales_hour', '7', 'POS Sales by Hour', 'report', 'Reports', '1600', '1', NULL),
('161', 'rpt.pos_daily_summary', '7', 'POS Daily Sales Summary', 'report', 'Reports', '1610', '1', NULL),
('162', 'rpt.pos_readings', '7', 'X- and Z-Reading Summary', 'report', 'Reports', '1620', '1', NULL),
('163', 'rpt.pos_discount_log', '7', 'POS Discount Log', 'report', 'Reports', '1630', '1', NULL),
('164', 'rpt.pos_void_log', '7', 'POS Void and Refund Log', 'report', 'Reports', '1640', '1', NULL),
('165', 'rpt.pos_ending_inventory', '7', 'Ending Inventory - POS Cashier', 'report', 'Reports', '1650', '1', NULL),
('166', 'bank.write_checks', '8', 'Write Checks', 'transaction', 'Transactions', '1660', '1', NULL),
('167', 'bank.cash_voucher', '8', 'Cash Voucher', 'transaction', 'Transactions', '1670', '1', NULL),
('168', 'bank.register', '8', 'Use Register', 'center', 'Transactions', '1680', '1', NULL),
('169', 'bank.deposits', '8', 'Make Deposits', 'transaction', 'Transactions', '1690', '1', NULL),
('170', 'bank.transfers', '8', 'Transfer Funds', 'transaction', 'Transactions', '1700', '1', NULL),
('171', 'bank.reconcile', '8', 'Reconcile', 'transaction', 'Transactions', '1710', '1', NULL),
('172', 'rpt.recon_summary', '8', 'Reconciliation Summary', 'report', 'Reports', '1720', '1', NULL),
('173', 'rpt.recon_detail', '8', 'Reconciliation Detail', 'report', 'Reports', '1730', '1', NULL),
('174', 'rpt.recon_discrepancy', '8', 'Reconciliation Discrepancy', 'report', 'Reports', '1740', '1', NULL),
('175', 'rpt.check_register', '8', 'Check Register', 'report', 'Reports', '1750', '1', NULL),
('176', 'bir.form_2307', '9', 'Print BIR Form 2307', 'transaction', 'Transactions', '1760', '1', NULL),
('177', 'bir.wht_table', '9', 'Withholding Tax Table', 'setup', 'Setup', '1770', '1', NULL),
('178', 'rpt.bir_wht_summary', '9', 'Summary of Taxes Withheld from Vendors/Suppliers', 'report', 'BIR Reports', '1780', '1', NULL),
('179', 'rpt.bir_ewt_register', '9', 'Expanded Withholding Tax Register (1% / 2%)', 'report', 'BIR Reports', '1790', '1', NULL),
('180', 'rpt.bir_remittance', '9', 'Withholding Tax Remittances (0619-E, 1601-EQ, 1600-VT)', 'report', 'BIR Reports', '1800', '1', NULL),
('181', 'rpt.bir_vat_withholding', '9', 'VAT Withholding Register (1600-VT)', 'report', 'BIR Reports', '1810', '1', NULL),
('182', 'rpt.bir_sales_register', '9', 'Output VAT / Sales Register', 'report', 'BIR Reports', '1820', '1', NULL),
('183', 'rpt.bir_purchase_register', '9', 'Input VAT / Purchases Register', 'report', 'BIR Reports', '1830', '1', NULL),
('184', 'rpt.bir_cvat_withheld', '9', 'Creditable VAT Withheld Schedule (2550Q Schedule 3)', 'report', 'BIR Reports', '1840', '1', NULL),
('185', 'rpt.bir_2550q', '9', 'Quarterly VAT Return Worksheet (2550Q)', 'report', 'BIR Reports', '1850', '1', NULL),
('186', 'admin.users', '10', 'User Accounts', 'admin', 'Setup', '1860', '1', NULL),
('187', 'admin.roles', '10', 'User Role Configuration', 'admin', 'Setup', '1870', '1', NULL),
('188', 'admin.page_access', '10', 'Page Access Configuration', 'admin', 'Setup', '1880', '1', NULL),
('189', 'admin.effective_access', '10', 'Effective Access (View as User)', 'admin', 'Setup', '1890', '1', NULL),
('190', 'admin.settings', '10', 'Company, Security & Closing Date', 'admin', 'Setup', '1900', '1', NULL),
('191', 'admin.utilities', '10', 'Utilities: Verify & Rebuild Data', 'admin', 'Setup', '1910', '1', NULL),
('192', 'admin.import', '10', 'Import from CSV', 'admin', 'Utilities', '1920', '1', NULL),
('193', 'admin.backup', '10', 'Backup & Restore', 'admin', 'Utilities', '1930', '1', NULL),
('194', 'admin.audit_trail', '10', 'Audit Trail', 'report', 'Audit Reports', '1940', '1', NULL),
('195', 'admin.txn_history', '10', 'Transaction History', 'report', 'Audit Reports', '1950', '1', NULL),
('196', 'rpt.voided_deleted_summary', '10', 'Voided and Deleted Transactions Summary', 'report', 'Audit Reports', '1960', '1', NULL),
('197', 'rpt.voided_deleted_detail', '10', 'Voided and Deleted Transactions Detail', 'report', 'Audit Reports', '1970', '1', NULL),
('198', 'rpt.user_activity', '10', 'User Activity', 'report', 'Audit Reports', '1980', '1', NULL),
('199', 'rpt.login_history', '10', 'Login History', 'report', 'Audit Reports', '1990', '1', NULL),
('200', 'rpt.user_access', '10', 'User Access and Permission Changes', 'report', 'Audit Reports', '2000', '1', NULL);

-- ----------------------------
-- Table structure for payment_applications
-- ----------------------------
DROP TABLE IF EXISTS `payment_applications`;
CREATE TABLE `payment_applications` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `payment_txn_id` bigint(20) unsigned NOT NULL,
  `target_txn_id` bigint(20) unsigned NOT NULL,
  `amount` decimal(15,2) NOT NULL DEFAULT 0.00,
  `discount` decimal(15,2) NOT NULL DEFAULT 0.00,
  `withholding` decimal(15,2) NOT NULL DEFAULT 0.00,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ix_pa_payment` (`payment_txn_id`),
  KEY `ix_pa_target` (`target_txn_id`),
  CONSTRAINT `fk_pa_payment` FOREIGN KEY (`payment_txn_id`) REFERENCES `transactions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_pa_target` FOREIGN KEY (`target_txn_id`) REFERENCES `transactions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for payment_methods
-- ----------------------------
DROP TABLE IF EXISTS `payment_methods`;
CREATE TABLE `payment_methods` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(40) NOT NULL,
  `method_type` enum('cash','check','card','ewallet','bank_transfer','voucher','other') NOT NULL DEFAULT 'other',
  `clearing_account_id` int(10) unsigned DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `show_in_pos` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  KEY `fk_pm_account` (`clearing_account_id`),
  CONSTRAINT `fk_pm_account` FOREIGN KEY (`clearing_account_id`) REFERENCES `accounts` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of payment_methods
-- ----------------------------
INSERT INTO `payment_methods` (`id`, `name`, `method_type`, `clearing_account_id`, `is_active`, `show_in_pos`) VALUES
('1', 'Cash', 'cash', NULL, '1', '1'),
('2', 'Check', 'check', NULL, '1', '0'),
('3', 'Credit/Debit Card', 'card', '6', '1', '1'),
('4', 'GCash', 'ewallet', '7', '1', '1'),
('5', 'Maya', 'ewallet', '7', '1', '1'),
('6', 'Bank Transfer', 'bank_transfer', NULL, '1', '0'),
('7', 'Gift Voucher', 'voucher', '38', '1', '1');

-- ----------------------------
-- Table structure for payment_withholdings
-- ----------------------------
DROP TABLE IF EXISTS `payment_withholdings`;
CREATE TABLE `payment_withholdings` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `payment_txn_id` bigint(20) unsigned NOT NULL,
  `target_txn_id` bigint(20) unsigned DEFAULT NULL,
  `wht_id` int(10) unsigned NOT NULL,
  `tax_kind` enum('income','vat') NOT NULL DEFAULT 'income',
  `atc` varchar(10) DEFAULT NULL,
  `rate` decimal(9,4) NOT NULL DEFAULT 0.0000,
  `base` decimal(15,2) NOT NULL DEFAULT 0.00,
  `amount` decimal(15,2) NOT NULL DEFAULT 0.00,
  `account_id` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ix_pw_payment` (`payment_txn_id`),
  KEY `ix_pw_target` (`target_txn_id`),
  KEY `ix_pw_wht` (`wht_id`),
  CONSTRAINT `fk_pw_payment` FOREIGN KEY (`payment_txn_id`) REFERENCES `transactions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_pw_target` FOREIGN KEY (`target_txn_id`) REFERENCES `transactions` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_pw_wht` FOREIGN KEY (`wht_id`) REFERENCES `withholding_taxes` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for pens
-- ----------------------------
DROP TABLE IF EXISTS `pens`;
CREATE TABLE `pens` (
  `PEN_ID` int(11) NOT NULL AUTO_INCREMENT,
  `PEN_NAME` varchar(200) NOT NULL,
  `BUILDING_ID` int(11) NOT NULL,
  `UPDATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`PEN_ID`) USING BTREE,
  KEY `idx_pen_name` (`PEN_NAME`(191)) USING BTREE,
  KEY `BUILDING_ID` (`BUILDING_ID`) USING BTREE,
  CONSTRAINT `pens_ibfk_1` FOREIGN KEY (`BUILDING_ID`) REFERENCES `buildings` (`BUILDING_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Records of pens
-- ----------------------------
INSERT INTO `pens` (`PEN_ID`, `PEN_NAME`, `BUILDING_ID`, `UPDATED_AT`) VALUES
('23', 'Pen 1', '14', '2026-03-16 14:23:46'),
('24', 'Pen 2', '14', '2026-03-16 14:24:07'),
('25', 'Pen 3', '14', '2026-03-16 14:24:25'),
('26', 'Pen 4', '14', '2026-03-16 14:25:32'),
('27', 'Pen 1', '15', '2026-03-16 14:25:52'),
('28', 'Pen 2', '15', '2026-03-16 14:26:06'),
('29', 'Pen 3', '15', '2026-03-16 14:26:21'),
('30', 'Pen 4', '15', '2026-03-16 14:26:38'),
('31', 'Pen 5', '15', '2026-03-16 14:26:54'),
('32', 'Farrowing Pen 1', '16', '2026-03-16 14:28:59'),
('33', 'Farrowing Pen 2', '16', '2026-03-16 14:29:16'),
('34', 'Farrowing Pen 3', '16', '2026-03-16 14:29:27'),
('35', 'Farrowing Pen 4', '16', '2026-03-16 14:29:52'),
('36', 'Farrowing Pen 5', '16', '2026-03-16 14:30:16'),
('37', 'Farrowing Pen 6', '16', '2026-03-16 14:30:54'),
('38', 'Farrowing Pen 7', '16', '2026-03-16 14:31:12'),
('39', 'Farrowing Pen 8', '16', '2026-03-16 14:31:40'),
('40', 'Gestating Pen 1', '16', '2026-03-16 14:32:40'),
('41', 'Gestating Pen 2', '16', '2026-03-16 14:33:02'),
('42', 'Gestating Pen 3', '16', '2026-03-16 14:33:21'),
('43', 'Gestating Pen 4', '16', '2026-03-16 14:34:11'),
('44', 'Gestating Pen 5', '16', '2026-03-16 14:34:29'),
('45', 'Gestating Pen 6', '16', '2026-03-16 14:34:44'),
('46', 'Gestating Pen 7', '16', '2026-03-16 14:34:56'),
('47', 'Gestating Pen 8', '16', '2026-03-16 14:35:15'),
('48', 'Gestating Pen 9', '16', '2026-03-16 14:35:28'),
('49', 'Gestating Pen 10', '16', '2026-03-16 14:35:42'),
('51', 'Gestating Pen 12', '16', '2026-03-16 14:35:58'),
('52', 'Gestating Pen 13', '16', '2026-03-16 14:36:16'),
('53', 'Gestating Pen 14', '16', '2026-03-16 14:36:28'),
('54', 'Gestating Pen 15', '16', '2026-03-16 14:36:42'),
('55', 'Gestating Pen 16', '16', '2026-03-16 14:36:56'),
('56', 'Gestating Pen 17', '16', '2026-03-16 14:37:10'),
('57', 'Gestating Pen 18', '16', '2026-03-16 14:37:22'),
('58', 'Gestating Pen 19', '16', '2026-03-16 14:37:36'),
('59', 'Gestating Pen 20', '16', '2026-03-16 14:37:50'),
('60', 'Gestating Pen 21', '16', '2026-03-16 14:38:15'),
('61', 'Gestating Pen 22', '16', '2026-03-16 14:38:28'),
('62', 'Gestating Pen 23', '16', '2026-03-16 14:38:41'),
('63', 'Gestating Pen 24', '16', '2026-03-16 14:41:53'),
('65', 'Pen 1', '17', '2026-03-24 14:26:41'),
('66', 'Pen 2', '17', '2026-03-24 14:27:03'),
('67', 'Pen 3', '17', '2026-03-24 14:27:17'),
('68', 'Pen 4', '17', '2026-03-24 14:27:28'),
('69', 'Pen 5', '17', '2026-03-24 14:27:44'),
('70', 'Pen 6', '17', '2026-03-24 14:27:58'),
('71', 'Pen 7', '17', '2026-03-24 14:28:12'),
('72', 'Pen 8', '17', '2026-03-24 14:30:11'),
('74', 'Pen 6', '15', '2026-04-10 04:53:09'),
('75', 'Pen 7', '15', '2026-04-10 04:53:48'),
('76', 'Gestating Pen 11', '16', '2026-04-14 18:13:52'),
('77', 'Gestating Pen 1', '18', '2026-05-30 16:50:07'),
('78', 'Gestating Pen 2', '18', '2026-05-30 16:50:25'),
('79', 'Gestating Pen 3', '18', '2026-05-30 16:50:37'),
('80', 'Gestating Pen 4', '18', '2026-05-30 16:50:49'),
('81', 'Gestating Pen 5', '18', '2026-05-30 16:51:09'),
('82', 'Gestating Pen 6', '18', '2026-05-30 16:51:43'),
('83', 'Gestating Pen 7', '18', '2026-05-30 16:52:00'),
('84', 'Gestating Pen 8', '18', '2026-05-30 16:52:15'),
('85', 'Gestating Pen 9', '18', '2026-05-30 16:52:33'),
('86', 'Gestating Pen 10', '18', '2026-05-30 16:52:49'),
('87', 'Gestating Pen 11', '18', '2026-05-30 16:53:03'),
('88', 'Gestating Pen 12', '18', '2026-05-30 16:53:22'),
('89', 'Gestating Pen 13', '18', '2026-05-30 16:53:42'),
('90', 'Gestating Pen 14', '18', '2026-05-30 16:54:01'),
('91', 'Gestating Pen 15', '18', '2026-05-30 16:54:15'),
('92', 'Gestating Pen 16', '18', '2026-05-30 16:54:30'),
('93', 'Gestatating Pen 17', '18', '2026-05-30 16:54:48'),
('94', 'Gestating Pen 18', '18', '2026-05-30 16:55:11'),
('95', 'Gestating Pen 19', '18', '2026-05-30 16:55:31'),
('96', 'Gestating Pen 20', '18', '2026-05-30 16:56:04');

-- ----------------------------
-- Table structure for pos_cash_drops
-- ----------------------------
DROP TABLE IF EXISTS `pos_cash_drops`;
CREATE TABLE `pos_cash_drops` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `shift_id` int(10) unsigned NOT NULL,
  `amount` decimal(15,2) NOT NULL,
  `reason` varchar(255) DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `approved_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `fk_cd_shift` (`shift_id`),
  CONSTRAINT `fk_cd_shift` FOREIGN KEY (`shift_id`) REFERENCES `pos_shifts` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for pos_readings
-- ----------------------------
DROP TABLE IF EXISTS `pos_readings`;
CREATE TABLE `pos_readings` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `reading_type` enum('X','Z') NOT NULL,
  `terminal_id` int(10) unsigned NOT NULL,
  `shift_id` int(10) unsigned NOT NULL,
  `z_no` int(10) unsigned DEFAULT NULL,
  `business_date` date NOT NULL,
  `first_receipt` varchar(30) DEFAULT NULL,
  `last_receipt` varchar(30) DEFAULT NULL,
  `sales_count` int(11) NOT NULL DEFAULT 0,
  `gross_sales` decimal(15,2) NOT NULL DEFAULT 0.00,
  `discounts` decimal(15,2) NOT NULL DEFAULT 0.00,
  `returns` decimal(15,2) NOT NULL DEFAULT 0.00,
  `voids` decimal(15,2) NOT NULL DEFAULT 0.00,
  `net_sales` decimal(15,2) NOT NULL DEFAULT 0.00,
  `tax` decimal(15,2) NOT NULL DEFAULT 0.00,
  `tenders_json` text DEFAULT NULL,
  `cash_drops` decimal(15,2) NOT NULL DEFAULT 0.00,
  `expected_cash` decimal(15,2) NOT NULL DEFAULT 0.00,
  `counted_cash` decimal(15,2) DEFAULT NULL,
  `over_short` decimal(15,2) DEFAULT NULL,
  `created_by` int(10) unsigned NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `fk_pr_term` (`terminal_id`),
  KEY `fk_pr_shift` (`shift_id`),
  CONSTRAINT `fk_pr_shift` FOREIGN KEY (`shift_id`) REFERENCES `pos_shifts` (`id`),
  CONSTRAINT `fk_pr_term` FOREIGN KEY (`terminal_id`) REFERENCES `pos_terminals` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for pos_shifts
-- ----------------------------
DROP TABLE IF EXISTS `pos_shifts`;
CREATE TABLE `pos_shifts` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `terminal_id` int(10) unsigned NOT NULL,
  `cashier_id` int(10) unsigned NOT NULL,
  `business_date` date NOT NULL,
  `opened_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `opening_float` decimal(15,2) NOT NULL DEFAULT 0.00,
  `closed_at` datetime DEFAULT NULL,
  `expected_cash` decimal(15,2) DEFAULT NULL,
  `counted_cash` decimal(15,2) DEFAULT NULL,
  `over_short` decimal(15,2) DEFAULT NULL,
  `over_short_txn_id` bigint(20) unsigned DEFAULT NULL,
  `deposit_txn_id` bigint(20) unsigned DEFAULT NULL,
  `status` enum('open','closed') NOT NULL DEFAULT 'open',
  `closed_by` int(10) unsigned DEFAULT NULL,
  `corrected_by` int(10) unsigned DEFAULT NULL,
  `corrected_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ix_shift_term` (`terminal_id`,`status`),
  KEY `fk_shift_user` (`cashier_id`),
  CONSTRAINT `fk_shift_term` FOREIGN KEY (`terminal_id`) REFERENCES `pos_terminals` (`id`),
  CONSTRAINT `fk_shift_user` FOREIGN KEY (`cashier_id`) REFERENCES `acct_users` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for pos_tenders
-- ----------------------------
DROP TABLE IF EXISTS `pos_tenders`;
CREATE TABLE `pos_tenders` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `txn_id` bigint(20) unsigned NOT NULL,
  `payment_method_id` int(10) unsigned NOT NULL,
  `amount` decimal(15,2) NOT NULL,
  `reference` varchar(60) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ix_pt_txn` (`txn_id`),
  KEY `fk_pt_pm` (`payment_method_id`),
  CONSTRAINT `fk_pt_pm` FOREIGN KEY (`payment_method_id`) REFERENCES `payment_methods` (`id`),
  CONSTRAINT `fk_pt_txn` FOREIGN KEY (`txn_id`) REFERENCES `transactions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for pos_terminals
-- ----------------------------
DROP TABLE IF EXISTS `pos_terminals`;
CREATE TABLE `pos_terminals` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(20) NOT NULL,
  `name` varchar(80) NOT NULL,
  `site_id` int(10) unsigned NOT NULL,
  `cash_account_id` int(10) unsigned NOT NULL,
  `receipt_prefix` varchar(10) NOT NULL DEFAULT 'OR',
  `next_receipt_no` int(10) unsigned NOT NULL DEFAULT 1,
  `next_z_no` int(10) unsigned NOT NULL DEFAULT 1,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `class_id` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_term_code` (`code`),
  KEY `fk_term_class` (`class_id`),
  KEY `fk_term_site` (`site_id`),
  KEY `fk_term_cash` (`cash_account_id`),
  CONSTRAINT `fk_term_cash` FOREIGN KEY (`cash_account_id`) REFERENCES `accounts` (`id`),
  CONSTRAINT `fk_term_class` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`),
  CONSTRAINT `fk_term_site` FOREIGN KEY (`site_id`) REFERENCES `sites` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for price_levels
-- ----------------------------
DROP TABLE IF EXISTS `price_levels`;
CREATE TABLE `price_levels` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(40) NOT NULL,
  `adjust_pct` decimal(6,2) NOT NULL DEFAULT 0.00,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of price_levels
-- ----------------------------
INSERT INTO `price_levels` (`id`, `name`, `adjust_pct`, `is_active`) VALUES
('1', 'Wholesale', '0.00', '1'),
('2', 'Retail', '0.00', '1'),
('3', 'Price Level 3', '0.00', '1'),
('4', 'Price Level 4', '0.00', '1'),
('5', 'Price Level 5', '0.00', '1'),
('6', 'Price Level 6', '0.00', '1'),
('7', 'Price Level 7', '0.00', '1'),
('8', 'Price Level 8', '0.00', '1'),
('9', 'Price Level 9', '0.00', '1'),
('10', 'Price Level 10', '0.00', '1');

-- ----------------------------
-- Table structure for price_level_items
-- ----------------------------
DROP TABLE IF EXISTS `price_level_items`;
CREATE TABLE `price_level_items` (
  `price_level_id` int(10) unsigned NOT NULL,
  `item_id` int(10) unsigned NOT NULL,
  `custom_price` decimal(15,4) NOT NULL,
  PRIMARY KEY (`price_level_id`,`item_id`),
  KEY `fk_pli_item` (`item_id`),
  CONSTRAINT `fk_pli_item` FOREIGN KEY (`item_id`) REFERENCES `items` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_pli_level` FOREIGN KEY (`price_level_id`) REFERENCES `price_levels` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for process_formulas
-- ----------------------------
DROP TABLE IF EXISTS `process_formulas`;
CREATE TABLE `process_formulas` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(30) NOT NULL,
  `name` varchar(120) NOT NULL,
  `process_type` varchar(20) NOT NULL DEFAULT 'co_product',
  `alloc_method` varchar(20) NOT NULL DEFAULT 'sales_value',
  `site_id` int(10) unsigned DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_pf_code` (`code`),
  KEY `fk_pf_site` (`site_id`),
  CONSTRAINT `fk_pf_site` FOREIGN KEY (`site_id`) REFERENCES `sites` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for process_formula_lines
-- ----------------------------
DROP TABLE IF EXISTS `process_formula_lines`;
CREATE TABLE `process_formula_lines` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `formula_id` int(10) unsigned NOT NULL,
  `line_no` int(11) NOT NULL DEFAULT 0,
  `line_type` varchar(10) NOT NULL,
  `item_id` int(10) unsigned DEFAULT NULL,
  `account_id` int(10) unsigned DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `qty` decimal(15,4) NOT NULL DEFAULT 0.0000,
  `output_role` varchar(12) DEFAULT NULL,
  `alloc_basis` decimal(15,4) NOT NULL DEFAULT 0.0000,
  `amount` decimal(15,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (`id`),
  KEY `ix_pfl_formula` (`formula_id`),
  KEY `ix_pfl_item` (`item_id`),
  KEY `fk_pfl_account` (`account_id`),
  CONSTRAINT `fk_pfl_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`),
  CONSTRAINT `fk_pfl_formula` FOREIGN KEY (`formula_id`) REFERENCES `process_formulas` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_pfl_item` FOREIGN KEY (`item_id`) REFERENCES `items` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for receipt_documents
-- ----------------------------
DROP TABLE IF EXISTS `receipt_documents`;
CREATE TABLE `receipt_documents` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `file_path` varchar(255) NOT NULL,
  `original_name` varchar(255) DEFAULT NULL,
  `mime_type` varchar(80) DEFAULT NULL,
  `source` enum('upload','email','mobile') NOT NULL DEFAULT 'upload',
  `vendor_id` int(10) unsigned DEFAULT NULL,
  `receipt_date` date DEFAULT NULL,
  `amount` decimal(15,2) DEFAULT NULL,
  `account_id` int(10) unsigned DEFAULT NULL,
  `memo` varchar(255) DEFAULT NULL,
  `status` enum('for_review','matched','created','rejected') NOT NULL DEFAULT 'for_review',
  `linked_txn_id` bigint(20) unsigned DEFAULT NULL,
  `uploaded_by` int(10) unsigned DEFAULT NULL,
  `uploaded_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `reviewed_by` int(10) unsigned DEFAULT NULL,
  `reviewed_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_rd_vendor` (`vendor_id`),
  KEY `fk_rd_account` (`account_id`),
  KEY `fk_rd_txn` (`linked_txn_id`),
  CONSTRAINT `fk_rd_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`),
  CONSTRAINT `fk_rd_txn` FOREIGN KEY (`linked_txn_id`) REFERENCES `transactions` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_rd_vendor` FOREIGN KEY (`vendor_id`) REFERENCES `vendors` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for reconciliation_discrepancies
-- ----------------------------
DROP TABLE IF EXISTS `reconciliation_discrepancies`;
CREATE TABLE `reconciliation_discrepancies` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `reconciliation_id` int(10) unsigned DEFAULT NULL,
  `account_id` int(10) unsigned NOT NULL,
  `txn_id` bigint(20) unsigned NOT NULL,
  `txn_ref` varchar(80) DEFAULT NULL,
  `change_type` varchar(20) NOT NULL,
  `cleared_amount` decimal(15,2) NOT NULL DEFAULT 0.00,
  `new_amount` decimal(15,2) NOT NULL DEFAULT 0.00,
  `changed_by` int(10) unsigned DEFAULT NULL,
  `changed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `ix_rd_account` (`account_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for reconciliation_items
-- ----------------------------
DROP TABLE IF EXISTS `reconciliation_items`;
CREATE TABLE `reconciliation_items` (
  `reconciliation_id` int(10) unsigned NOT NULL,
  `txn_id` bigint(20) unsigned NOT NULL,
  `amount` decimal(15,2) NOT NULL,
  `cleared` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`reconciliation_id`,`txn_id`),
  CONSTRAINT `fk_ri_rec` FOREIGN KEY (`reconciliation_id`) REFERENCES `bank_reconciliations` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for report_layouts
-- ----------------------------
DROP TABLE IF EXISTS `report_layouts`;
CREATE TABLE `report_layouts` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `report_key` varchar(60) NOT NULL,
  `name` varchar(120) NOT NULL,
  `title` varchar(160) DEFAULT NULL,
  `columns` text DEFAULT NULL,
  `options` text DEFAULT NULL,
  `is_shared` tinyint(1) NOT NULL DEFAULT 0,
  `is_default` tinyint(1) NOT NULL DEFAULT 0,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ix_rl_report` (`report_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for roles
-- ----------------------------
DROP TABLE IF EXISTS `roles`;
CREATE TABLE `roles` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(60) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `is_admin` tinyint(1) NOT NULL DEFAULT 0,
  `is_system` tinyint(1) NOT NULL DEFAULT 0,
  `all_sites` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_roles_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of roles
-- ----------------------------
INSERT INTO `roles` (`id`, `name`, `description`, `is_admin`, `is_system`, `all_sites`, `created_at`, `updated_at`) VALUES
('1', 'Administrator', 'Everything in the books, including user access, roles, page access, the closing date, and the audit trail.', '1', '1', '1', '2026-10-26 17:24:44', NULL),
('2', 'Accountant', 'Financial set-up and reports, fixed assets, banking and reconciliation, the BIR Reports and Withholding Tax Table, all module reports, and the financial statements.', '0', '1', '1', '2026-10-26 17:24:44', NULL),
('3', 'A/R Clerk', 'Customer (livestock buyer) transactions and the Customer and Receivables reports.', '0', '1', '1', '2026-10-26 17:24:44', NULL),
('4', 'A/P Clerk', 'Supplier purchases (purchase orders, receiving, bills), Pay Bills, advances to suppliers, the Vendors and Payables reports, and BIR Form 2307 for suppliers.', '0', '1', '1', '2026-10-26 17:24:44', NULL),
('5', 'Inventory Clerk', 'Farm supplies: items, sites, receiving, adjustments, transfers between locations, stock counts, and inventory quantity reports.', '0', '1', '1', '2026-10-26 17:24:44', NULL),
('6', 'Sales Representative', 'Estimates, sales orders, and invoices, and the Sales reports.', '0', '1', '1', '2026-10-26 17:24:44', NULL),
('7', 'Cashier', 'POS sales, returns, and cash drops at the assigned terminal only.', '0', '1', '1', '2026-10-26 17:24:44', NULL),
('8', 'POS Supervisor', 'Everything a cashier can do, plus approving voids, refunds, price overrides, and large discounts, and running X- and Z-readings.', '0', '1', '1', '2026-10-26 17:24:44', NULL),
('9', 'Auditor', 'View-only access to all transactions, reports, and the audit trail. Cannot create or change anything.', '0', '1', '1', '2026-10-26 17:24:44', NULL);

-- ----------------------------
-- Table structure for role_page_access
-- ----------------------------
DROP TABLE IF EXISTS `role_page_access`;
CREATE TABLE `role_page_access` (
  `role_id` int(10) unsigned NOT NULL,
  `page_id` int(10) unsigned NOT NULL,
  `allowed` tinyint(1) NOT NULL DEFAULT 0,
  `can_create` tinyint(1) NOT NULL DEFAULT 0,
  `can_edit` tinyint(1) NOT NULL DEFAULT 0,
  `can_delete` tinyint(1) NOT NULL DEFAULT 0,
  `can_print` tinyint(1) NOT NULL DEFAULT 0,
  `can_approve` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`role_id`,`page_id`),
  KEY `fk_rpa_page` (`page_id`),
  CONSTRAINT `fk_rpa_page` FOREIGN KEY (`page_id`) REFERENCES `pages` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_rpa_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of role_page_access
-- ----------------------------
INSERT INTO `role_page_access` (`role_id`, `page_id`, `allowed`, `can_create`, `can_edit`, `can_delete`, `can_print`, `can_approve`) VALUES
('2', '1', '1', '0', '0', '0', '1', '0'),
('2', '2', '1', '0', '0', '0', '1', '0'),
('2', '3', '1', '0', '0', '0', '1', '0'),
('2', '4', '1', '0', '0', '0', '1', '0'),
('2', '5', '1', '0', '0', '0', '1', '0'),
('2', '6', '1', '0', '0', '0', '1', '0'),
('2', '7', '1', '0', '0', '0', '1', '0'),
('2', '8', '1', '1', '1', '1', '1', '0'),
('2', '9', '1', '1', '1', '1', '1', '0'),
('2', '10', '1', '1', '1', '1', '1', '0'),
('2', '11', '1', '1', '1', '1', '1', '0'),
('2', '12', '1', '1', '1', '1', '1', '0'),
('2', '13', '1', '1', '1', '1', '1', '0'),
('2', '14', '1', '1', '1', '1', '1', '0'),
('2', '15', '1', '1', '1', '1', '1', '0'),
('2', '16', '1', '1', '1', '1', '1', '0'),
('2', '17', '1', '1', '1', '1', '1', '0'),
('2', '18', '1', '1', '1', '1', '1', '0'),
('2', '19', '1', '1', '1', '1', '1', '0'),
('2', '20', '1', '1', '1', '1', '1', '0'),
('2', '21', '1', '1', '1', '1', '1', '0'),
('2', '22', '1', '1', '1', '1', '1', '0'),
('2', '23', '1', '1', '1', '1', '1', '0'),
('2', '24', '1', '1', '1', '1', '1', '0'),
('2', '25', '1', '1', '1', '1', '1', '0'),
('2', '26', '1', '1', '1', '1', '1', '0'),
('2', '27', '1', '1', '1', '1', '1', '0'),
('2', '28', '1', '1', '1', '1', '1', '0'),
('2', '29', '1', '1', '1', '1', '1', '0'),
('2', '30', '1', '1', '1', '1', '1', '0'),
('2', '31', '1', '1', '1', '1', '1', '0'),
('2', '32', '1', '1', '1', '1', '1', '0'),
('2', '33', '1', '1', '1', '1', '1', '0'),
('2', '34', '1', '1', '1', '1', '1', '0'),
('2', '35', '1', '1', '1', '1', '1', '0'),
('2', '36', '1', '1', '1', '1', '1', '0'),
('2', '37', '1', '1', '1', '1', '1', '0'),
('2', '38', '1', '1', '1', '1', '1', '0'),
('2', '39', '1', '1', '1', '1', '1', '0'),
('2', '40', '1', '1', '1', '1', '1', '0'),
('2', '41', '1', '1', '1', '1', '1', '0'),
('2', '42', '1', '1', '1', '1', '1', '0'),
('2', '43', '1', '1', '1', '1', '1', '0'),
('2', '44', '1', '1', '1', '1', '1', '0'),
('2', '45', '1', '1', '1', '1', '1', '0'),
('2', '46', '1', '1', '1', '1', '1', '0'),
('2', '47', '1', '1', '1', '1', '1', '0'),
('2', '48', '1', '1', '1', '1', '1', '0'),
('2', '49', '1', '1', '1', '1', '1', '0'),
('2', '50', '1', '1', '1', '1', '1', '0'),
('2', '51', '1', '1', '1', '1', '1', '0'),
('2', '52', '1', '1', '1', '1', '1', '0'),
('2', '53', '1', '1', '1', '1', '1', '0'),
('2', '54', '1', '1', '1', '1', '1', '0'),
('2', '55', '1', '1', '1', '1', '1', '0'),
('2', '56', '1', '0', '0', '0', '1', '0'),
('2', '59', '1', '0', '0', '0', '1', '0'),
('2', '66', '1', '0', '0', '0', '1', '0'),
('2', '68', '1', '0', '0', '0', '1', '0'),
('2', '69', '1', '0', '0', '0', '1', '0'),
('2', '70', '1', '0', '0', '0', '1', '0'),
('2', '71', '1', '0', '0', '0', '1', '0'),
('2', '72', '1', '0', '0', '0', '1', '0'),
('2', '73', '1', '0', '0', '0', '1', '0'),
('2', '74', '1', '0', '0', '0', '1', '0'),
('2', '75', '1', '0', '0', '0', '1', '0'),
('2', '76', '1', '0', '0', '0', '1', '0'),
('2', '77', '1', '0', '0', '0', '1', '0'),
('2', '78', '1', '0', '0', '0', '1', '0'),
('2', '79', '1', '0', '0', '0', '1', '0'),
('2', '80', '1', '0', '0', '0', '1', '0'),
('2', '81', '1', '0', '0', '0', '1', '0'),
('2', '82', '1', '0', '0', '0', '1', '0'),
('2', '83', '1', '0', '0', '0', '1', '0'),
('2', '84', '1', '0', '0', '0', '1', '0'),
('2', '85', '1', '0', '0', '0', '1', '0'),
('2', '86', '1', '0', '0', '0', '1', '0'),
('2', '87', '1', '0', '0', '0', '1', '0'),
('2', '88', '1', '0', '0', '0', '1', '0'),
('2', '89', '1', '0', '0', '0', '1', '0'),
('2', '90', '1', '0', '0', '0', '1', '0'),
('2', '91', '1', '0', '0', '0', '1', '0'),
('2', '92', '1', '0', '0', '0', '1', '0'),
('2', '93', '1', '0', '0', '0', '1', '0'),
('2', '94', '1', '0', '0', '0', '1', '0'),
('2', '95', '1', '0', '0', '0', '1', '0'),
('2', '96', '1', '0', '0', '0', '1', '0'),
('2', '97', '1', '0', '0', '0', '1', '0'),
('2', '99', '1', '0', '0', '0', '1', '0'),
('2', '105', '1', '0', '0', '0', '1', '0'),
('2', '106', '1', '0', '0', '0', '1', '0'),
('2', '107', '1', '0', '0', '0', '1', '0'),
('2', '108', '1', '0', '0', '0', '1', '0'),
('2', '109', '1', '0', '0', '0', '1', '0'),
('2', '110', '1', '0', '0', '0', '1', '0'),
('2', '111', '1', '0', '0', '0', '1', '0'),
('2', '112', '1', '0', '0', '0', '1', '0'),
('2', '113', '1', '0', '0', '0', '1', '0'),
('2', '114', '1', '0', '0', '0', '1', '0'),
('2', '115', '1', '0', '0', '0', '1', '0');
INSERT INTO `role_page_access` (`role_id`, `page_id`, `allowed`, `can_create`, `can_edit`, `can_delete`, `can_print`, `can_approve`) VALUES
('2', '116', '1', '0', '0', '0', '1', '0'),
('2', '117', '1', '0', '0', '0', '1', '0'),
('2', '118', '1', '0', '0', '0', '1', '0'),
('2', '120', '1', '0', '0', '0', '1', '0'),
('2', '121', '1', '0', '0', '0', '1', '0'),
('2', '123', '1', '0', '0', '0', '1', '0'),
('2', '125', '1', '0', '0', '0', '1', '0'),
('2', '129', '1', '0', '0', '0', '1', '0'),
('2', '130', '1', '0', '0', '0', '1', '0'),
('2', '131', '1', '0', '0', '0', '1', '0'),
('2', '132', '1', '0', '0', '0', '1', '0'),
('2', '133', '1', '0', '0', '0', '1', '0'),
('2', '134', '1', '0', '0', '0', '1', '0'),
('2', '135', '1', '0', '0', '0', '1', '0'),
('2', '136', '1', '0', '0', '0', '1', '0'),
('2', '137', '1', '0', '0', '0', '1', '0'),
('2', '138', '1', '0', '0', '0', '1', '0'),
('2', '139', '1', '0', '0', '0', '1', '0'),
('2', '140', '1', '0', '0', '0', '1', '0'),
('2', '141', '1', '0', '0', '0', '1', '0'),
('2', '142', '1', '0', '0', '0', '1', '0'),
('2', '143', '1', '0', '0', '0', '1', '0'),
('2', '144', '1', '0', '0', '0', '1', '0'),
('2', '145', '1', '0', '0', '0', '1', '0'),
('2', '146', '1', '0', '0', '0', '1', '0'),
('2', '147', '1', '0', '0', '0', '1', '0'),
('2', '148', '1', '0', '0', '0', '1', '0'),
('2', '154', '1', '0', '0', '0', '1', '0'),
('2', '155', '1', '0', '0', '0', '1', '0'),
('2', '156', '1', '0', '0', '0', '1', '0'),
('2', '157', '1', '0', '0', '0', '1', '0'),
('2', '158', '1', '0', '0', '0', '1', '0'),
('2', '159', '1', '0', '0', '0', '1', '0'),
('2', '160', '1', '0', '0', '0', '1', '0'),
('2', '161', '1', '0', '0', '0', '1', '0'),
('2', '162', '1', '0', '0', '0', '1', '0'),
('2', '163', '1', '0', '0', '0', '1', '0'),
('2', '164', '1', '0', '0', '0', '1', '0'),
('2', '165', '1', '0', '0', '0', '1', '0'),
('2', '166', '1', '1', '1', '1', '1', '0'),
('2', '167', '1', '1', '1', '1', '1', '0'),
('2', '168', '1', '1', '1', '1', '1', '0'),
('2', '169', '1', '1', '1', '1', '1', '0'),
('2', '170', '1', '1', '1', '1', '1', '0'),
('2', '171', '1', '1', '1', '1', '1', '0'),
('2', '172', '1', '1', '1', '1', '1', '0'),
('2', '173', '1', '1', '1', '1', '1', '0'),
('2', '174', '1', '1', '1', '1', '1', '0'),
('2', '175', '1', '1', '1', '1', '1', '0'),
('2', '176', '1', '1', '1', '1', '1', '0'),
('2', '177', '1', '1', '1', '1', '1', '0'),
('2', '178', '1', '1', '1', '1', '1', '0'),
('2', '179', '1', '1', '1', '1', '1', '0'),
('2', '180', '1', '1', '1', '1', '1', '0'),
('2', '181', '1', '1', '1', '1', '1', '0'),
('2', '182', '1', '1', '1', '1', '1', '0'),
('2', '183', '1', '1', '1', '1', '1', '0'),
('2', '184', '1', '1', '1', '1', '1', '0'),
('2', '185', '1', '1', '1', '1', '1', '0'),
('2', '191', '1', '0', '0', '0', '1', '0'),
('3', '1', '1', '0', '0', '0', '1', '0'),
('3', '2', '1', '0', '0', '0', '1', '0'),
('3', '3', '1', '0', '0', '0', '1', '0'),
('3', '4', '1', '0', '0', '0', '1', '0'),
('3', '5', '1', '0', '0', '0', '1', '0'),
('3', '6', '1', '0', '0', '0', '1', '0'),
('3', '7', '1', '0', '0', '0', '1', '0'),
('3', '56', '1', '1', '1', '0', '1', '0'),
('3', '57', '1', '1', '1', '0', '1', '0'),
('3', '58', '1', '1', '1', '0', '1', '0'),
('3', '59', '1', '1', '1', '0', '1', '0'),
('3', '60', '1', '1', '1', '0', '1', '0'),
('3', '61', '1', '1', '1', '0', '1', '0'),
('3', '62', '1', '1', '1', '0', '1', '0'),
('3', '63', '1', '1', '1', '0', '1', '0'),
('3', '64', '1', '1', '1', '0', '1', '0'),
('3', '65', '1', '1', '1', '0', '1', '0'),
('3', '66', '1', '1', '1', '0', '1', '0'),
('3', '67', '1', '1', '1', '0', '1', '0'),
('3', '68', '1', '0', '0', '0', '1', '0'),
('3', '69', '1', '0', '0', '0', '1', '0'),
('3', '70', '1', '0', '0', '0', '1', '0'),
('3', '71', '1', '0', '0', '0', '1', '0'),
('3', '72', '1', '0', '0', '0', '1', '0'),
('3', '73', '1', '0', '0', '0', '1', '0'),
('3', '74', '1', '0', '0', '0', '1', '0'),
('3', '75', '1', '0', '0', '0', '1', '0'),
('3', '76', '1', '0', '0', '0', '1', '0'),
('3', '77', '1', '0', '0', '0', '1', '0'),
('3', '78', '1', '0', '0', '0', '1', '0'),
('3', '79', '1', '0', '0', '0', '1', '0'),
('3', '117', '1', '0', '0', '0', '0', '0'),
('4', '1', '1', '0', '0', '0', '1', '0'),
('4', '2', '1', '0', '0', '0', '1', '0'),
('4', '3', '1', '0', '0', '0', '1', '0'),
('4', '4', '1', '0', '0', '0', '1', '0'),
('4', '5', '1', '0', '0', '0', '1', '0'),
('4', '6', '1', '0', '0', '0', '1', '0'),
('4', '7', '1', '0', '0', '0', '1', '0'),
('4', '95', '1', '1', '1', '0', '1', '0');
INSERT INTO `role_page_access` (`role_id`, `page_id`, `allowed`, `can_create`, `can_edit`, `can_delete`, `can_print`, `can_approve`) VALUES
('4', '96', '1', '1', '1', '0', '1', '0'),
('4', '97', '1', '1', '1', '0', '1', '0'),
('4', '98', '1', '1', '1', '0', '1', '0'),
('4', '99', '1', '1', '1', '0', '1', '0'),
('4', '100', '1', '1', '1', '0', '1', '0'),
('4', '101', '1', '1', '1', '0', '1', '0'),
('4', '102', '1', '1', '1', '0', '1', '0'),
('4', '103', '1', '1', '1', '0', '1', '0'),
('4', '104', '1', '1', '1', '0', '1', '0'),
('4', '105', '1', '1', '1', '0', '1', '0'),
('4', '106', '1', '0', '0', '0', '1', '0'),
('4', '107', '1', '0', '0', '0', '1', '0'),
('4', '108', '1', '0', '0', '0', '1', '0'),
('4', '109', '1', '0', '0', '0', '1', '0'),
('4', '110', '1', '0', '0', '0', '1', '0'),
('4', '111', '1', '0', '0', '0', '1', '0'),
('4', '112', '1', '0', '0', '0', '1', '0'),
('4', '113', '1', '0', '0', '0', '1', '0'),
('4', '114', '1', '0', '0', '0', '1', '0'),
('4', '115', '1', '0', '0', '0', '1', '0'),
('4', '117', '1', '0', '0', '0', '0', '0'),
('4', '176', '1', '0', '0', '0', '1', '0'),
('4', '177', '1', '0', '0', '0', '0', '0'),
('4', '178', '1', '0', '0', '0', '1', '0'),
('4', '179', '1', '0', '0', '0', '1', '0'),
('4', '180', '1', '0', '0', '0', '1', '0'),
('4', '181', '1', '0', '0', '0', '1', '0'),
('5', '1', '1', '0', '0', '0', '1', '0'),
('5', '2', '1', '0', '0', '0', '1', '0'),
('5', '3', '1', '0', '0', '0', '1', '0'),
('5', '4', '1', '0', '0', '0', '1', '0'),
('5', '5', '1', '0', '0', '0', '1', '0'),
('5', '6', '1', '0', '0', '0', '1', '0'),
('5', '7', '1', '0', '0', '0', '1', '0'),
('5', '101', '1', '0', '0', '0', '1', '0'),
('5', '103', '1', '1', '1', '0', '1', '0'),
('5', '116', '1', '0', '0', '0', '1', '0'),
('5', '117', '1', '1', '1', '0', '1', '0'),
('5', '118', '1', '1', '1', '1', '1', '0'),
('5', '119', '1', '1', '1', '0', '1', '0'),
('5', '120', '1', '1', '1', '0', '1', '0'),
('5', '121', '1', '1', '1', '0', '1', '0'),
('5', '122', '1', '1', '1', '0', '1', '0'),
('5', '123', '1', '1', '1', '0', '1', '0'),
('5', '124', '1', '1', '1', '0', '1', '0'),
('5', '125', '1', '1', '1', '0', '1', '0'),
('5', '126', '1', '0', '0', '0', '1', '0'),
('5', '129', '1', '0', '0', '0', '1', '0'),
('5', '134', '1', '0', '0', '0', '1', '0'),
('5', '135', '1', '0', '0', '0', '1', '0'),
('5', '136', '1', '0', '0', '0', '1', '0'),
('5', '137', '1', '0', '0', '0', '1', '0'),
('5', '138', '1', '0', '0', '0', '1', '0'),
('5', '139', '1', '0', '0', '0', '1', '0'),
('5', '140', '1', '0', '0', '0', '1', '0'),
('5', '142', '1', '0', '0', '0', '1', '0'),
('5', '143', '1', '0', '0', '0', '1', '0'),
('5', '144', '1', '0', '0', '0', '1', '0'),
('5', '146', '1', '0', '0', '0', '1', '0'),
('5', '147', '1', '0', '0', '0', '1', '0'),
('5', '148', '1', '0', '0', '0', '1', '0'),
('6', '1', '1', '0', '0', '0', '1', '0'),
('6', '2', '1', '0', '0', '0', '1', '0'),
('6', '3', '1', '0', '0', '0', '1', '0'),
('6', '4', '1', '0', '0', '0', '1', '0'),
('6', '5', '1', '0', '0', '0', '1', '0'),
('6', '6', '1', '0', '0', '0', '1', '0'),
('6', '7', '1', '0', '0', '0', '1', '0'),
('6', '56', '1', '0', '0', '0', '1', '0'),
('6', '57', '1', '1', '1', '0', '1', '0'),
('6', '58', '1', '1', '1', '0', '1', '0'),
('6', '59', '1', '1', '1', '0', '1', '0'),
('6', '79', '1', '0', '0', '0', '1', '0'),
('6', '80', '1', '0', '0', '0', '1', '0'),
('6', '81', '1', '0', '0', '0', '1', '0'),
('6', '82', '1', '0', '0', '0', '1', '0'),
('6', '83', '1', '0', '0', '0', '1', '0'),
('6', '84', '1', '0', '0', '0', '1', '0'),
('6', '85', '1', '0', '0', '0', '1', '0'),
('6', '86', '1', '0', '0', '0', '1', '0'),
('6', '87', '1', '0', '0', '0', '1', '0'),
('6', '88', '1', '0', '0', '0', '1', '0'),
('6', '89', '1', '0', '0', '0', '1', '0'),
('6', '90', '1', '0', '0', '0', '1', '0'),
('6', '91', '1', '0', '0', '0', '1', '0'),
('6', '92', '1', '0', '0', '0', '1', '0'),
('6', '93', '1', '0', '0', '0', '1', '0'),
('6', '94', '1', '0', '0', '0', '1', '0'),
('6', '148', '1', '0', '0', '0', '1', '0'),
('7', '1', '1', '0', '0', '0', '0', '0'),
('7', '149', '1', '1', '0', '0', '1', '0'),
('7', '150', '1', '1', '0', '0', '1', '0'),
('7', '151', '1', '1', '0', '1', '1', '0'),
('7', '165', '1', '0', '0', '0', '1', '0'),
('8', '1', '1', '0', '0', '0', '0', '0'),
('8', '2', '1', '0', '0', '0', '0', '0'),
('8', '149', '1', '1', '1', '1', '1', '1'),
('8', '150', '1', '1', '1', '1', '1', '1'),
('8', '151', '1', '1', '1', '1', '1', '1'),
('8', '152', '1', '1', '1', '1', '1', '1');
INSERT INTO `role_page_access` (`role_id`, `page_id`, `allowed`, `can_create`, `can_edit`, `can_delete`, `can_print`, `can_approve`) VALUES
('8', '153', '1', '0', '0', '0', '1', '0'),
('8', '154', '1', '0', '0', '0', '1', '0'),
('8', '155', '1', '0', '0', '0', '1', '0'),
('8', '156', '1', '0', '0', '0', '1', '0'),
('8', '157', '1', '0', '0', '0', '1', '0'),
('8', '158', '1', '0', '0', '0', '1', '0'),
('8', '159', '1', '0', '0', '0', '1', '0'),
('8', '160', '1', '0', '0', '0', '1', '0'),
('8', '161', '1', '0', '0', '0', '1', '0'),
('8', '162', '1', '0', '0', '0', '1', '0'),
('8', '163', '1', '0', '0', '0', '1', '0'),
('8', '164', '1', '0', '0', '0', '1', '0'),
('8', '165', '1', '0', '0', '0', '1', '0'),
('9', '1', '1', '0', '0', '0', '1', '0'),
('9', '2', '1', '0', '0', '0', '1', '0'),
('9', '3', '1', '0', '0', '0', '1', '0'),
('9', '4', '1', '0', '0', '0', '1', '0'),
('9', '5', '1', '0', '0', '0', '1', '0'),
('9', '6', '1', '0', '0', '0', '1', '0'),
('9', '7', '1', '0', '0', '0', '1', '0'),
('9', '8', '1', '0', '0', '0', '1', '0'),
('9', '9', '1', '0', '0', '0', '1', '0'),
('9', '10', '1', '0', '0', '0', '1', '0'),
('9', '11', '1', '0', '0', '0', '1', '0'),
('9', '12', '1', '0', '0', '0', '1', '0'),
('9', '13', '1', '0', '0', '0', '1', '0'),
('9', '14', '1', '0', '0', '0', '1', '0'),
('9', '15', '1', '0', '0', '0', '1', '0'),
('9', '16', '1', '0', '0', '0', '1', '0'),
('9', '17', '1', '0', '0', '0', '1', '0'),
('9', '18', '1', '0', '0', '0', '1', '0'),
('9', '19', '1', '0', '0', '0', '1', '0'),
('9', '20', '1', '0', '0', '0', '1', '0'),
('9', '21', '1', '0', '0', '0', '1', '0'),
('9', '22', '1', '0', '0', '0', '1', '0'),
('9', '23', '1', '0', '0', '0', '1', '0'),
('9', '24', '1', '0', '0', '0', '1', '0'),
('9', '25', '1', '0', '0', '0', '1', '0'),
('9', '26', '1', '0', '0', '0', '1', '0'),
('9', '27', '1', '0', '0', '0', '1', '0'),
('9', '28', '1', '0', '0', '0', '1', '0'),
('9', '29', '1', '0', '0', '0', '1', '0'),
('9', '30', '1', '0', '0', '0', '1', '0'),
('9', '31', '1', '0', '0', '0', '1', '0'),
('9', '32', '1', '0', '0', '0', '1', '0'),
('9', '33', '1', '0', '0', '0', '1', '0'),
('9', '34', '1', '0', '0', '0', '1', '0'),
('9', '35', '1', '0', '0', '0', '1', '0'),
('9', '36', '1', '0', '0', '0', '1', '0'),
('9', '37', '1', '0', '0', '0', '1', '0'),
('9', '38', '1', '0', '0', '0', '1', '0'),
('9', '39', '1', '0', '0', '0', '1', '0'),
('9', '40', '1', '0', '0', '0', '1', '0'),
('9', '41', '1', '0', '0', '0', '1', '0'),
('9', '42', '1', '0', '0', '0', '1', '0'),
('9', '43', '1', '0', '0', '0', '1', '0'),
('9', '44', '1', '0', '0', '0', '1', '0'),
('9', '45', '1', '0', '0', '0', '1', '0'),
('9', '46', '1', '0', '0', '0', '1', '0'),
('9', '47', '1', '0', '0', '0', '1', '0'),
('9', '48', '1', '0', '0', '0', '1', '0'),
('9', '49', '1', '0', '0', '0', '1', '0'),
('9', '50', '1', '0', '0', '0', '1', '0'),
('9', '51', '1', '0', '0', '0', '1', '0'),
('9', '52', '1', '0', '0', '0', '1', '0'),
('9', '53', '1', '0', '0', '0', '1', '0'),
('9', '54', '1', '0', '0', '0', '1', '0'),
('9', '55', '1', '0', '0', '0', '1', '0'),
('9', '56', '1', '0', '0', '0', '1', '0'),
('9', '57', '1', '0', '0', '0', '1', '0'),
('9', '58', '1', '0', '0', '0', '1', '0'),
('9', '59', '1', '0', '0', '0', '1', '0'),
('9', '60', '1', '0', '0', '0', '1', '0'),
('9', '61', '1', '0', '0', '0', '1', '0'),
('9', '62', '1', '0', '0', '0', '1', '0'),
('9', '63', '1', '0', '0', '0', '1', '0'),
('9', '64', '1', '0', '0', '0', '1', '0'),
('9', '65', '1', '0', '0', '0', '1', '0'),
('9', '66', '1', '0', '0', '0', '1', '0'),
('9', '67', '1', '0', '0', '0', '1', '0'),
('9', '68', '1', '0', '0', '0', '1', '0'),
('9', '69', '1', '0', '0', '0', '1', '0'),
('9', '70', '1', '0', '0', '0', '1', '0'),
('9', '71', '1', '0', '0', '0', '1', '0'),
('9', '72', '1', '0', '0', '0', '1', '0'),
('9', '73', '1', '0', '0', '0', '1', '0'),
('9', '74', '1', '0', '0', '0', '1', '0'),
('9', '75', '1', '0', '0', '0', '1', '0'),
('9', '76', '1', '0', '0', '0', '1', '0'),
('9', '77', '1', '0', '0', '0', '1', '0'),
('9', '78', '1', '0', '0', '0', '1', '0'),
('9', '79', '1', '0', '0', '0', '1', '0'),
('9', '80', '1', '0', '0', '0', '1', '0'),
('9', '81', '1', '0', '0', '0', '1', '0'),
('9', '82', '1', '0', '0', '0', '1', '0'),
('9', '83', '1', '0', '0', '0', '1', '0'),
('9', '84', '1', '0', '0', '0', '1', '0'),
('9', '85', '1', '0', '0', '0', '1', '0'),
('9', '86', '1', '0', '0', '0', '1', '0'),
('9', '87', '1', '0', '0', '0', '1', '0');
INSERT INTO `role_page_access` (`role_id`, `page_id`, `allowed`, `can_create`, `can_edit`, `can_delete`, `can_print`, `can_approve`) VALUES
('9', '88', '1', '0', '0', '0', '1', '0'),
('9', '89', '1', '0', '0', '0', '1', '0'),
('9', '90', '1', '0', '0', '0', '1', '0'),
('9', '91', '1', '0', '0', '0', '1', '0'),
('9', '92', '1', '0', '0', '0', '1', '0'),
('9', '93', '1', '0', '0', '0', '1', '0'),
('9', '94', '1', '0', '0', '0', '1', '0'),
('9', '95', '1', '0', '0', '0', '1', '0'),
('9', '96', '1', '0', '0', '0', '1', '0'),
('9', '97', '1', '0', '0', '0', '1', '0'),
('9', '98', '1', '0', '0', '0', '1', '0'),
('9', '99', '1', '0', '0', '0', '1', '0'),
('9', '100', '1', '0', '0', '0', '1', '0'),
('9', '101', '1', '0', '0', '0', '1', '0'),
('9', '102', '1', '0', '0', '0', '1', '0'),
('9', '103', '1', '0', '0', '0', '1', '0'),
('9', '104', '1', '0', '0', '0', '1', '0'),
('9', '105', '1', '0', '0', '0', '1', '0'),
('9', '106', '1', '0', '0', '0', '1', '0'),
('9', '107', '1', '0', '0', '0', '1', '0'),
('9', '108', '1', '0', '0', '0', '1', '0'),
('9', '109', '1', '0', '0', '0', '1', '0'),
('9', '110', '1', '0', '0', '0', '1', '0'),
('9', '111', '1', '0', '0', '0', '1', '0'),
('9', '112', '1', '0', '0', '0', '1', '0'),
('9', '113', '1', '0', '0', '0', '1', '0'),
('9', '114', '1', '0', '0', '0', '1', '0'),
('9', '115', '1', '0', '0', '0', '1', '0'),
('9', '116', '1', '0', '0', '0', '1', '0'),
('9', '117', '1', '0', '0', '0', '1', '0'),
('9', '118', '1', '0', '0', '0', '1', '0'),
('9', '119', '1', '0', '0', '0', '1', '0'),
('9', '120', '1', '0', '0', '0', '1', '0'),
('9', '121', '1', '0', '0', '0', '1', '0'),
('9', '122', '1', '0', '0', '0', '1', '0'),
('9', '123', '1', '0', '0', '0', '1', '0'),
('9', '124', '1', '0', '0', '0', '1', '0'),
('9', '125', '1', '0', '0', '0', '1', '0'),
('9', '126', '1', '0', '0', '0', '1', '0'),
('9', '127', '1', '0', '0', '0', '1', '0'),
('9', '128', '1', '0', '0', '0', '1', '0'),
('9', '129', '1', '0', '0', '0', '1', '0'),
('9', '130', '1', '0', '0', '0', '1', '0'),
('9', '131', '1', '0', '0', '0', '1', '0'),
('9', '132', '1', '0', '0', '0', '1', '0'),
('9', '133', '1', '0', '0', '0', '1', '0'),
('9', '134', '1', '0', '0', '0', '1', '0'),
('9', '135', '1', '0', '0', '0', '1', '0'),
('9', '136', '1', '0', '0', '0', '1', '0'),
('9', '137', '1', '0', '0', '0', '1', '0'),
('9', '138', '1', '0', '0', '0', '1', '0'),
('9', '139', '1', '0', '0', '0', '1', '0'),
('9', '140', '1', '0', '0', '0', '1', '0'),
('9', '141', '1', '0', '0', '0', '1', '0'),
('9', '142', '1', '0', '0', '0', '1', '0'),
('9', '143', '1', '0', '0', '0', '1', '0'),
('9', '144', '1', '0', '0', '0', '1', '0'),
('9', '145', '1', '0', '0', '0', '1', '0'),
('9', '146', '1', '0', '0', '0', '1', '0'),
('9', '147', '1', '0', '0', '0', '1', '0'),
('9', '148', '1', '0', '0', '0', '1', '0'),
('9', '151', '1', '0', '0', '0', '1', '0'),
('9', '152', '1', '0', '0', '0', '1', '0'),
('9', '153', '1', '0', '0', '0', '1', '0'),
('9', '154', '1', '0', '0', '0', '1', '0'),
('9', '155', '1', '0', '0', '0', '1', '0'),
('9', '156', '1', '0', '0', '0', '1', '0'),
('9', '157', '1', '0', '0', '0', '1', '0'),
('9', '158', '1', '0', '0', '0', '1', '0'),
('9', '159', '1', '0', '0', '0', '1', '0'),
('9', '160', '1', '0', '0', '0', '1', '0'),
('9', '161', '1', '0', '0', '0', '1', '0'),
('9', '162', '1', '0', '0', '0', '1', '0'),
('9', '163', '1', '0', '0', '0', '1', '0'),
('9', '164', '1', '0', '0', '0', '1', '0'),
('9', '165', '1', '0', '0', '0', '1', '0'),
('9', '166', '1', '0', '0', '0', '1', '0'),
('9', '167', '1', '0', '0', '0', '1', '0'),
('9', '168', '1', '0', '0', '0', '1', '0'),
('9', '169', '1', '0', '0', '0', '1', '0'),
('9', '170', '1', '0', '0', '0', '1', '0'),
('9', '171', '1', '0', '0', '0', '1', '0'),
('9', '172', '1', '0', '0', '0', '1', '0'),
('9', '173', '1', '0', '0', '0', '1', '0'),
('9', '174', '1', '0', '0', '0', '1', '0'),
('9', '175', '1', '0', '0', '0', '1', '0'),
('9', '176', '1', '0', '0', '0', '1', '0'),
('9', '177', '1', '0', '0', '0', '1', '0'),
('9', '178', '1', '0', '0', '0', '1', '0'),
('9', '179', '1', '0', '0', '0', '1', '0'),
('9', '180', '1', '0', '0', '0', '1', '0'),
('9', '181', '1', '0', '0', '0', '1', '0'),
('9', '182', '1', '0', '0', '0', '1', '0'),
('9', '183', '1', '0', '0', '0', '1', '0'),
('9', '184', '1', '0', '0', '0', '1', '0'),
('9', '185', '1', '0', '0', '0', '1', '0'),
('9', '194', '1', '0', '0', '0', '1', '0'),
('9', '195', '1', '0', '0', '0', '1', '0'),
('9', '196', '1', '0', '0', '0', '1', '0'),
('9', '197', '1', '0', '0', '0', '1', '0');
INSERT INTO `role_page_access` (`role_id`, `page_id`, `allowed`, `can_create`, `can_edit`, `can_delete`, `can_print`, `can_approve`) VALUES
('9', '198', '1', '0', '0', '0', '1', '0'),
('9', '199', '1', '0', '0', '0', '1', '0'),
('9', '200', '1', '0', '0', '0', '1', '0');

-- ----------------------------
-- Table structure for role_sites
-- ----------------------------
DROP TABLE IF EXISTS `role_sites`;
CREATE TABLE `role_sites` (
  `role_id` int(10) unsigned NOT NULL,
  `site_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`role_id`,`site_id`),
  KEY `fk_rs_site` (`site_id`),
  CONSTRAINT `fk_rs_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_rs_site` FOREIGN KEY (`site_id`) REFERENCES `sites` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for role_special_permissions
-- ----------------------------
DROP TABLE IF EXISTS `role_special_permissions`;
CREATE TABLE `role_special_permissions` (
  `role_id` int(10) unsigned NOT NULL,
  `perm_key` varchar(40) NOT NULL,
  `perm_value` varchar(40) DEFAULT NULL,
  PRIMARY KEY (`role_id`,`perm_key`),
  CONSTRAINT `fk_rsp_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of role_special_permissions
-- ----------------------------
INSERT INTO `role_special_permissions` (`role_id`, `perm_key`, `perm_value`) VALUES
('2', 'closed_period_changes', '0'),
('2', 'coa_changes', '1'),
('2', 'credit_limit_override', '0'),
('2', 'design_reports', '1'),
('2', 'max_amount', ''),
('2', 'max_discount_pct', '0'),
('2', 'max_price_override_pct', '0'),
('2', 'view_bank_balances', '1'),
('2', 'view_costs', '1'),
('3', 'credit_limit_override', '0'),
('3', 'max_amount', '50000'),
('3', 'max_discount_pct', '10'),
('3', 'max_price_override_pct', '5'),
('3', 'view_bank_balances', '0'),
('3', 'view_costs', '0'),
('4', 'max_amount', '100000'),
('4', 'view_bank_balances', '0'),
('4', 'view_costs', '1'),
('5', 'max_amount', '20000'),
('5', 'view_costs', '0'),
('6', 'max_discount_pct', '5'),
('6', 'max_price_override_pct', '0'),
('6', 'view_costs', '0'),
('7', 'max_amount', '0'),
('7', 'max_discount_pct', '5'),
('7', 'max_price_override_pct', '0'),
('7', 'view_costs', '0'),
('8', 'max_amount', '20000'),
('8', 'max_discount_pct', '30'),
('8', 'max_price_override_pct', '20'),
('8', 'view_costs', '0'),
('9', 'view_bank_balances', '1'),
('9', 'view_costs', '1');

-- ----------------------------
-- Table structure for sales_reps
-- ----------------------------
DROP TABLE IF EXISTS `sales_reps`;
CREATE TABLE `sales_reps` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(80) NOT NULL,
  `initials` varchar(10) DEFAULT NULL,
  `user_id` int(10) unsigned DEFAULT NULL,
  `commission_pct` decimal(5,2) NOT NULL DEFAULT 0.00,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  KEY `fk_rep_user` (`user_id`),
  CONSTRAINT `fk_rep_user` FOREIGN KEY (`user_id`) REFERENCES `acct_users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for sequences
-- ----------------------------
DROP TABLE IF EXISTS `sequences`;
CREATE TABLE `sequences` (
  `seq_key` varchar(30) NOT NULL,
  `prefix` varchar(10) NOT NULL DEFAULT '',
  `next_no` int(10) unsigned NOT NULL DEFAULT 1,
  `pad` tinyint(4) NOT NULL DEFAULT 5,
  PRIMARY KEY (`seq_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of sequences
-- ----------------------------
INSERT INTO `sequences` (`seq_key`, `prefix`, `next_no`, `pad`) VALUES
('adjustment', 'ADJ-', '3', '5'),
('advance_apply', 'AAP-', '1', '5'),
('asset', 'FA-', '1', '5'),
('bill', 'BILL-', '1', '5'),
('build', 'BLD-', '1', '5'),
('cash_voucher', 'CAV-', '1', '5'),
('check', '', '1001', '4'),
('credit_memo', 'CM-', '1', '5'),
('debit_memo', 'DM-', '1', '5'),
('deposit', 'DEP-', '1', '5'),
('estimate', 'EST-', '1', '5'),
('finance_charge', 'FC-', '1', '5'),
('inv_transfer', 'IT-', '1', '5'),
('invoice', 'INV-', '1', '5'),
('item_receipt', 'IR-', '1', '5'),
('journal', 'JE-', '2', '5'),
('maintenance', 'MNT-', '1', '5'),
('payment', 'PMT-', '1', '5'),
('pos', 'POS-', '1', '6'),
('processing', 'PRC-', '1', '5'),
('purchase_order', 'PO-', '1', '5'),
('sales_order', 'SO-', '1', '5'),
('sales_receipt', 'SR-', '1', '5'),
('statement_charge', 'SC-', '1', '5'),
('transfer', 'TRF-', '1', '5'),
('vendor_advance', 'ADV-', '1', '5');

-- ----------------------------
-- Table structure for service_day_limits
-- ----------------------------
DROP TABLE IF EXISTS `service_day_limits`;
CREATE TABLE `service_day_limits` (
  `SERVICE_NUMBER` int(11) NOT NULL,
  `MAX_DAYS_ALLOWED` int(11) NOT NULL,
  PRIMARY KEY (`SERVICE_NUMBER`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Records of service_day_limits
-- ----------------------------
INSERT INTO `service_day_limits` (`SERVICE_NUMBER`, `MAX_DAYS_ALLOWED`) VALUES
('1', '21'),
('2', '21'),
('3', '21'),
('4', '21'),
('5', '21');

-- ----------------------------
-- Table structure for settings
-- ----------------------------
DROP TABLE IF EXISTS `settings`;
CREATE TABLE `settings` (
  `setting_key` varchar(60) NOT NULL,
  `setting_value` text DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`setting_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of settings
-- ----------------------------
INSERT INTO `settings` (`setting_key`, `setting_value`, `updated_at`) VALUES
('adopt_group_price', '1', '2026-10-26 17:24:44'),
('allow_negative_stock', '0', '2026-10-26 17:24:44'),
('audit_retention_years', '10', '2026-10-26 17:24:44'),
('bir_signatory_name', '', '2026-10-26 17:24:44'),
('bir_signatory_tin', '', '2026-10-26 17:24:44'),
('bir_signatory_title', '', '2026-10-26 17:24:44'),
('bir_zip_code', '', '2026-10-26 17:24:44'),
('block_zero_cost_processing', '1', '2026-10-26 17:24:44'),
('block_zero_cost_sales', '1', '2026-10-26 17:24:44'),
('bt_printer_autoprint', '0', '2026-10-26 17:24:44'),
('bt_printer_cut', '0', '2026-10-26 17:24:44'),
('bt_printer_enabled', '0', '2026-10-26 17:24:44'),
('bt_printer_feed', '4', '2026-10-26 17:24:44'),
('bt_printer_name', '', '2026-10-26 17:24:44'),
('bt_printer_width', '32', '2026-10-26 17:24:44'),
('closing_date', '', '2026-10-26 17:24:44'),
('company_address', '', '2026-10-26 17:24:44'),
('company_email', '', '2026-10-26 17:24:44'),
('company_logo', '', '2026-10-26 17:24:44'),
('company_name', 'GA Trizom Farms Inc.', '2026-10-26 17:24:44'),
('company_phone', '', '2026-10-26 17:24:44'),
('company_tin', '', '2026-10-26 17:24:44'),
('costing_method', 'weighted_average', '2026-10-26 17:24:44'),
('farm_books_converted', '2026-10-27 01:24:44', '2026-10-26 17:24:44'),
('farm_books_schema', '1', '2026-10-26 17:24:44'),
('finance_charge_grace_days', '0', '2026-10-26 17:24:44'),
('finance_charge_min', '50', '2026-10-26 17:24:44'),
('finance_charge_on_charges', '0', '2026-10-26 17:24:44'),
('finance_charge_rate', '12', '2026-10-26 17:24:44'),
('fiscal_year_start_month', '1', '2026-10-26 17:24:44'),
('inventory_adjust_reasons', 'Physical count\nDamaged or spoiled\nExpired\nLost or stolen\nFound\nUsed on the farm\nCorrection', '2026-10-26 17:24:44'),
('item_search_by_page', '', '2026-10-26 17:24:44'),
('item_search_format', 'code_name', '2026-10-26 17:24:44'),
('large_discount_pct', '10', '2026-10-26 17:24:44'),
('logo_targets', '', '2026-10-26 17:24:44'),
('max_failed_logins', '5', '2026-10-26 17:24:44'),
('pos_posting_mode', 'per_sale', '2026-10-26 17:24:44'),
('pos_receipt_footer', 'Thank you for shopping!\nThis serves as your official receipt.', '2026-10-26 17:24:44'),
('pos_receipt_show_customer', '1', '2026-10-26 17:24:44'),
('pos_receipt_title', 'OFFICIAL RECEIPT', '2026-10-26 17:24:44'),
('pos_receipt_title_charge', 'CHARGE INVOICE', '2026-10-26 17:24:44'),
('pos_receipt_title_payment', 'ACKNOWLEDGEMENT RECEIPT', '2026-10-26 17:24:44'),
('pos_receipt_title_return', 'RETURN / REFUND', '2026-10-26 17:24:44'),
('pw_expiry_days', '90', '2026-10-26 17:24:44'),
('pw_min_length', '8', '2026-10-26 17:24:44'),
('pw_require_number', '1', '2026-10-26 17:24:44'),
('pw_require_symbol', '1', '2026-10-26 17:24:44'),
('pw_require_upper', '1', '2026-10-26 17:24:44'),
('session_timeout_minutes', '30', '2026-10-26 17:24:44'),
('track_group_sales', '1', '2026-10-26 17:24:44'),
('withholding_agent', '1', '2026-10-26 17:24:44');

-- ----------------------------
-- Table structure for sites
-- ----------------------------
DROP TABLE IF EXISTS `sites`;
CREATE TABLE `sites` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(20) NOT NULL,
  `name` varchar(80) NOT NULL,
  `site_type` enum('warehouse','store','stockroom','van','damaged','other') NOT NULL DEFAULT 'warehouse',
  `address` varchar(255) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `farm_location_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_sites_code` (`code`),
  UNIQUE KEY `uq_sites_farm_location` (`farm_location_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of sites
-- ----------------------------
INSERT INTO `sites` (`id`, `code`, `name`, `site_type`, `address`, `is_active`, `farm_location_id`) VALUES
('1', 'LOC14', 'Subaspa Farm Aloguinsan', 'warehouse', 'Lower Fatima Rosario, Aloguinsan, Cebu', '1', '14'),
('2', 'LOC15', 'MCV Farm Asturias', 'warehouse', 'Brgy Bago, Cebu, Asturias', '1', '15');

-- ----------------------------
-- Table structure for sow_birthing_records
-- ----------------------------
DROP TABLE IF EXISTS `sow_birthing_records`;
CREATE TABLE `sow_birthing_records` (
  `RECORD_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_ID` int(11) NOT NULL,
  `PARITY` int(11) NOT NULL COMMENT 'Birth Instance (1, 2, 3...)',
  `DATE_FARROWED` date NOT NULL,
  `TOTAL_BORN` int(11) DEFAULT 0,
  `ACTIVE_COUNT` int(11) DEFAULT 0 COMMENT 'Survived',
  `DEAD_COUNT` int(11) DEFAULT 0,
  `MUMMIFIED_COUNT` int(11) DEFAULT 0,
  `CREATED_BY` int(11) DEFAULT NULL,
  `REMARKS` varchar(500) DEFAULT NULL,
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`RECORD_ID`) USING BTREE,
  KEY `ANIMAL_ID` (`ANIMAL_ID`) USING BTREE,
  CONSTRAINT `sow_birthing_records_ibfk_1` FOREIGN KEY (`ANIMAL_ID`) REFERENCES `animal_records` (`ANIMAL_ID`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Records of sow_birthing_records
-- ----------------------------
INSERT INTO `sow_birthing_records` (`RECORD_ID`, `ANIMAL_ID`, `PARITY`, `DATE_FARROWED`, `TOTAL_BORN`, `ACTIVE_COUNT`, `DEAD_COUNT`, `MUMMIFIED_COUNT`, `CREATED_BY`, `REMARKS`, `CREATED_AT`) VALUES
('24', '148', '1', '2025-06-08', '13', '13', '0', '0', '4', NULL, '2026-03-16 15:13:37'),
('25', '148', '2', '2026-01-30', '8', '8', '0', '0', '30', NULL, '2026-03-16 15:35:28'),
('26', '172', '1', '2026-02-02', '13', '13', '0', '0', '30', NULL, '2026-03-16 18:34:30'),
('27', '165', '1', '2025-11-07', '12', '12', '0', '0', '3', NULL, '2026-04-12 16:56:17'),
('28', '164', '1', '2025-11-11', '6', '6', '0', '0', '3', NULL, '2026-04-12 17:11:00'),
('29', '167', '1', '2025-11-14', '5', '5', '0', '0', '3', NULL, '2026-04-12 17:52:07'),
('30', '155', '1', '2025-11-25', '8', '8', '0', '0', '3', NULL, '2026-04-12 18:01:08'),
('31', '189', '1', '2025-12-17', '12', '12', '0', '0', '3', NULL, '2026-04-12 18:17:38'),
('32', '170', '1', '2026-01-14', '12', '12', '0', '0', '3', NULL, '2026-04-12 18:31:52'),
('33', '190', '1', '2026-02-03', '3', '3', '0', '0', '3', NULL, '2026-04-12 20:01:37'),
('34', '191', '1', '2026-03-02', '12', '12', '0', '0', '3', NULL, '2026-04-12 21:21:49'),
('35', '171', '1', '2026-03-03', '14', '14', '0', '0', '3', NULL, '2026-04-13 13:32:57'),
('36', '428', '1', '2026-04-28', '10', '10', '0', '0', '3', NULL, '2026-04-28 14:09:57'),
('37', '165', '2', '2026-04-28', '10', '10', '0', '0', '3', NULL, '2026-04-28 17:54:24'),
('39', '167', '2', '2026-05-01', '14', '14', '0', '0', '3', NULL, '2026-05-02 13:52:03');

-- ----------------------------
-- Table structure for sow_service_history
-- ----------------------------
DROP TABLE IF EXISTS `sow_service_history`;
CREATE TABLE `sow_service_history` (
  `SERVICE_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_ID` int(11) NOT NULL,
  `SERVICE_NUMBER` int(11) NOT NULL COMMENT '1 to 5',
  `SERVICE_TYPE` enum('Natural','Artificial') DEFAULT 'Natural',
  `BOAR_ID` int(11) DEFAULT NULL,
  `SERVICE_START_DATE` date NOT NULL,
  `SERVICE_END_DATE` date DEFAULT NULL,
  `IS_ACTIVE` tinyint(1) DEFAULT 0,
  `IS_CANCELLED` tinyint(1) DEFAULT 0 COMMENT 'True if Undone',
  `CYCLE_ID` int(11) DEFAULT NULL COMMENT 'Group services into one breeding cycle',
  `REMARKS` varchar(255) DEFAULT NULL,
  `CREATED_BY` int(11) DEFAULT NULL,
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`SERVICE_ID`) USING BTREE,
  KEY `ANIMAL_ID` (`ANIMAL_ID`) USING BTREE,
  KEY `fk_service_boar` (`BOAR_ID`) USING BTREE,
  CONSTRAINT `fk_service_boar` FOREIGN KEY (`BOAR_ID`) REFERENCES `animal_records` (`ANIMAL_ID`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `sow_service_history_ibfk_1` FOREIGN KEY (`ANIMAL_ID`) REFERENCES `animal_records` (`ANIMAL_ID`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Records of sow_service_history
-- ----------------------------
INSERT INTO `sow_service_history` (`SERVICE_ID`, `ANIMAL_ID`, `SERVICE_NUMBER`, `SERVICE_TYPE`, `BOAR_ID`, `SERVICE_START_DATE`, `SERVICE_END_DATE`, `IS_ACTIVE`, `IS_CANCELLED`, `CYCLE_ID`, `REMARKS`, `CREATED_BY`, `CREATED_AT`) VALUES
('45', '172', '1', 'Natural', '174', '2025-10-10', '2025-11-10', '0', '0', NULL, NULL, '30', '2026-03-16 18:31:52'),
('46', '192', '1', 'Natural', '174', '2025-12-01', '2026-01-11', '0', '0', NULL, NULL, '30', '2026-03-20 18:22:10'),
('47', '192', '2', 'Natural', '149', '2026-01-11', NULL, '1', '0', NULL, NULL, '3', '2026-04-12 16:43:17'),
('48', '165', '1', 'Natural', '149', '2025-07-15', '2025-08-07', '0', '0', NULL, NULL, '3', '2026-04-12 16:51:58'),
('49', '164', '1', 'Natural', '149', '2025-07-18', '2025-08-15', '0', '0', NULL, NULL, '3', '2026-04-12 17:07:19'),
('50', '164', '1', 'Natural', '149', '2026-01-03', '2025-01-25', '0', '0', NULL, NULL, '3', '2026-04-12 17:13:39'),
('51', '164', '2', 'Natural', '174', '2025-01-25', NULL, '1', '0', NULL, NULL, '3', '2026-04-12 17:15:01'),
('52', '165', '1', 'Natural', '174', '2025-01-02', '2026-03-03', '0', '0', NULL, NULL, '3', '2026-04-12 17:42:50'),
('53', '167', '1', 'Natural', '149', '2025-07-22', '2025-08-15', '0', '0', NULL, NULL, '3', '2026-04-12 17:50:05'),
('54', '167', '1', 'Natural', '174', '2026-01-06', '2026-02-10', '0', '0', NULL, NULL, '3', '2026-04-12 17:56:08'),
('55', '155', '1', 'Natural', '149', '2025-08-01', '2025-08-25', '0', '0', NULL, NULL, '3', '2026-04-12 17:58:44'),
('56', '189', '1', 'Natural', '188', '2025-08-22', '2025-09-20', '0', '0', NULL, NULL, '3', '2026-04-12 18:15:53'),
('57', '170', '1', 'Natural', '149', '2025-09-18', '2025-10-15', '0', '0', NULL, NULL, '3', '2026-04-12 18:29:12'),
('58', '170', '1', 'Natural', '149', '2026-04-05', NULL, '1', '0', NULL, NULL, '3', '2026-04-12 18:39:45'),
('59', '148', '1', 'Natural', '149', '2025-10-06', NULL, '1', '0', NULL, NULL, '3', '2026-04-12 19:30:02'),
('60', '190', '1', 'Natural', '174', '2025-10-13', '2025-11-08', '0', '0', NULL, NULL, '3', '2026-04-12 19:55:40'),
('61', '191', '1', 'Natural', '149', '2025-11-07', '2025-12-05', '0', '0', NULL, NULL, '3', '2026-04-12 21:20:22'),
('62', '171', '1', 'Natural', '149', '2025-11-07', '2025-12-02', '0', '0', NULL, NULL, '3', '2026-04-13 13:31:04'),
('63', '428', '1', 'Natural', '173', '2026-01-03', '2026-01-30', '0', '0', NULL, NULL, '3', '2026-04-28 13:55:17');

-- ----------------------------
-- Table structure for sow_status_history
-- ----------------------------
DROP TABLE IF EXISTS `sow_status_history`;
CREATE TABLE `sow_status_history` (
  `STATUS_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_ID` int(11) NOT NULL,
  `STATUS_NAME` enum('DRY','SERVICE 1','SERVICE 2','SERVICE 3','SERVICE 4','SERVICE 5','PREGNANT','BIRTHING','ABORTION') NOT NULL,
  `PARITY` int(11) DEFAULT NULL,
  `STATUS_START_DATE` datetime DEFAULT NULL,
  `STATUS_END_DATE` datetime DEFAULT NULL,
  `IS_ACTIVE` tinyint(1) DEFAULT 0,
  `CREATED_BY` int(11) DEFAULT NULL,
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `SOW_CARD_CREATED` tinyint(1) DEFAULT 0 COMMENT '1 if sow card created for this birthing cycle',
  PRIMARY KEY (`STATUS_ID`) USING BTREE,
  KEY `idx_animal_active` (`ANIMAL_ID`,`IS_ACTIVE`) USING BTREE,
  CONSTRAINT `sow_status_history_ibfk_1` FOREIGN KEY (`ANIMAL_ID`) REFERENCES `animal_records` (`ANIMAL_ID`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Records of sow_status_history
-- ----------------------------
INSERT INTO `sow_status_history` (`STATUS_ID`, `ANIMAL_ID`, `STATUS_NAME`, `PARITY`, `STATUS_START_DATE`, `STATUS_END_DATE`, `IS_ACTIVE`, `CREATED_BY`, `CREATED_AT`, `SOW_CARD_CREATED`) VALUES
('132', '172', 'SERVICE 1', NULL, '2025-10-10 06:30:00', '2025-11-10 18:32:00', '0', '30', '2026-03-16 18:31:52', '0'),
('133', '172', 'PREGNANT', NULL, '2025-11-10 18:32:00', '2026-02-02 23:43:00', '0', '30', '2026-03-16 18:32:42', '0'),
('134', '172', 'BIRTHING', '1', '2026-02-02 23:43:00', '2026-03-12 18:35:00', '0', '30', '2026-03-16 18:33:15', '1'),
('135', '172', 'DRY', NULL, '2026-03-12 18:35:00', NULL, '1', '30', '2026-03-16 18:36:52', '0'),
('136', '192', 'SERVICE 1', NULL, '2025-12-01 18:20:00', '2026-01-11 16:42:00', '0', '30', '2026-03-20 18:22:10', '0'),
('137', '192', 'SERVICE 2', NULL, '2026-01-11 16:42:00', NULL, '1', '3', '2026-04-12 16:43:17', '0'),
('138', '165', 'SERVICE 1', NULL, '2025-07-15 16:50:00', '2025-08-07 16:53:00', '0', '3', '2026-04-12 16:51:58', '0'),
('139', '165', 'PREGNANT', NULL, '2025-08-07 16:53:00', '2025-11-07 16:53:00', '0', '3', '2026-04-12 16:53:37', '0'),
('140', '165', 'BIRTHING', '2', '2025-11-07 16:53:00', '2026-11-08 16:56:00', '0', '3', '2026-04-12 16:54:19', '1'),
('141', '165', 'DRY', NULL, '2025-11-08 16:56:00', '2025-01-02 17:42:00', '0', '3', '2026-04-12 16:57:24', '0'),
('142', '164', 'SERVICE 1', NULL, '2025-07-18 17:05:00', '2025-08-15 17:07:00', '0', '3', '2026-04-12 17:07:19', '0'),
('143', '164', 'PREGNANT', NULL, '2025-08-15 17:07:00', '2025-11-11 17:10:00', '0', '3', '2026-04-12 17:08:15', '0'),
('144', '164', 'BIRTHING', '2', '2025-11-11 17:10:00', '2025-11-12 17:11:00', '0', '3', '2026-04-12 17:10:35', '1'),
('145', '164', 'DRY', NULL, '2025-11-12 17:11:00', '2026-01-03 17:12:00', '0', '3', '2026-04-12 17:11:30', '0'),
('146', '164', 'SERVICE 1', NULL, '2026-01-03 17:12:00', '2025-01-25 17:14:00', '0', '3', '2026-04-12 17:13:39', '0'),
('147', '164', 'SERVICE 2', NULL, '2025-01-25 17:14:00', NULL, '1', '3', '2026-04-12 17:15:01', '0'),
('148', '165', 'SERVICE 1', NULL, '2025-01-02 17:42:00', '2026-03-03 16:50:00', '0', '3', '2026-04-12 17:42:50', '0'),
('149', '167', 'SERVICE 1', NULL, '2025-07-22 17:49:00', '2025-08-15 17:50:00', '0', '3', '2026-04-12 17:50:05', '0'),
('150', '167', 'PREGNANT', NULL, '2025-08-15 17:50:00', '2025-11-14 17:50:00', '0', '3', '2026-04-12 17:50:51', '0'),
('151', '167', 'BIRTHING', '2', '2025-11-14 17:50:00', '2025-12-15 17:52:00', '0', '3', '2026-04-12 17:51:29', '1'),
('152', '167', 'DRY', NULL, '2025-12-15 17:52:00', '2026-01-06 17:54:00', '0', '3', '2026-04-12 17:53:37', '0'),
('153', '167', 'SERVICE 1', NULL, '2026-01-06 17:54:00', '2026-02-10 17:54:00', '0', '3', '2026-04-12 17:56:08', '0'),
('155', '155', 'SERVICE 1', NULL, '2025-08-01 17:58:00', '2025-08-25 17:59:00', '0', '3', '2026-04-12 17:58:44', '0'),
('156', '155', 'PREGNANT', NULL, '2025-08-25 17:59:00', '2025-11-25 18:00:00', '0', '3', '2026-04-12 17:59:42', '0'),
('157', '155', 'BIRTHING', '2', '2025-11-25 18:00:00', '2026-04-12 18:13:39', '0', '3', '2026-04-12 18:00:29', '1'),
('158', '155', 'DRY', NULL, '2026-04-12 18:13:39', NULL, '1', '23', '2026-04-12 18:13:39', '0'),
('159', '189', 'SERVICE 1', NULL, '2025-08-22 18:14:00', '2025-09-20 18:16:00', '0', '3', '2026-04-12 18:15:53', '0'),
('160', '189', 'PREGNANT', NULL, '2025-09-20 18:16:00', '2025-12-17 18:14:00', '0', '3', '2026-04-12 18:16:27', '0'),
('161', '189', 'BIRTHING', '1', '2025-12-17 18:14:00', '2026-01-15 18:14:00', '0', '3', '2026-04-12 18:17:09', '1'),
('162', '189', 'DRY', '1', '2026-01-15 18:14:00', NULL, '1', '3', '2026-04-12 18:19:03', '0'),
('163', '170', 'SERVICE 1', NULL, '2025-09-18 18:28:00', '2025-10-15 18:29:00', '0', '3', '2026-04-12 18:29:12', '0'),
('164', '170', 'PREGNANT', NULL, '2025-10-15 18:29:00', '2026-01-14 18:28:00', '0', '3', '2026-04-12 18:30:45', '0'),
('165', '170', 'BIRTHING', '2', '2026-01-14 18:28:00', '2026-02-15 18:28:00', '0', '3', '2026-04-12 18:31:28', '1'),
('166', '170', 'DRY', '2', '2026-02-15 18:28:00', '2026-04-05 18:38:00', '0', '3', '2026-04-12 18:38:21', '0'),
('167', '170', 'SERVICE 1', '2', '2026-04-05 18:38:00', NULL, '1', '3', '2026-04-12 18:39:45', '0'),
('168', '148', 'SERVICE 1', NULL, '2025-10-06 19:28:00', NULL, '1', '3', '2026-04-12 19:30:02', '0'),
('169', '148', 'PREGNANT', NULL, '2025-10-31 19:28:00', '2026-04-12 19:39:00', '0', '3', '2026-04-12 19:30:23', '0'),
('170', '148', 'BIRTHING', '2', '2026-01-30 19:28:00', '2026-04-12 19:39:00', '0', '3', '2026-04-12 19:31:00', '0'),
('171', '148', 'DRY', NULL, '2026-04-12 19:37:13', '2026-04-12 19:36:00', '1', '22', '2026-04-12 19:37:13', '0'),
('172', '190', 'SERVICE 1', NULL, '2025-10-13 19:55:00', '2025-11-08 19:55:00', '0', '3', '2026-04-12 19:55:40', '0'),
('173', '190', 'PREGNANT', NULL, '2025-11-08 19:55:00', '2026-02-03 19:55:00', '0', '3', '2026-04-12 20:00:11', '0'),
('174', '190', 'BIRTHING', '1', '2026-02-03 19:55:00', '2026-04-12 21:17:23', '0', '3', '2026-04-12 20:00:48', '1'),
('175', '190', 'DRY', NULL, '2026-04-12 21:17:24', NULL, '1', '22', '2026-04-12 21:17:24', '0'),
('176', '191', 'SERVICE 1', NULL, '2025-11-07 21:19:00', '2025-12-05 21:19:00', '0', '3', '2026-04-12 21:20:22', '0'),
('177', '191', 'PREGNANT', NULL, '2025-12-05 21:19:00', '2026-03-02 21:19:00', '0', '3', '2026-04-12 21:20:46', '0'),
('178', '191', 'BIRTHING', '1', '2026-03-02 21:19:00', '2026-04-13 14:43:20', '0', '3', '2026-04-12 21:21:21', '1'),
('179', '171', 'SERVICE 1', NULL, '2025-11-07 13:30:00', '2025-12-02 13:30:00', '0', '3', '2026-04-13 13:31:04', '0'),
('180', '171', 'PREGNANT', NULL, '2025-12-02 13:30:00', '2026-03-03 13:30:00', '0', '3', '2026-04-13 13:31:20', '0'),
('181', '171', 'BIRTHING', '1', '2026-03-03 13:30:00', '2026-04-13 14:43:20', '0', '3', '2026-04-13 13:32:17', '1'),
('182', '191', 'DRY', NULL, '2026-04-13 14:43:20', NULL, '1', '23', '2026-04-13 14:43:20', '0'),
('183', '171', 'DRY', NULL, '2026-04-13 14:43:20', NULL, '1', '23', '2026-04-13 14:43:20', '0'),
('184', '428', 'SERVICE 1', NULL, '2026-01-03 13:53:00', '2026-01-30 13:53:00', '0', '3', '2026-04-28 13:55:17', '0'),
('185', '428', 'PREGNANT', NULL, '2026-01-30 13:53:00', '2026-04-28 13:53:00', '0', '3', '2026-04-28 13:55:34', '0'),
('186', '167', 'PREGNANT', NULL, '2026-02-10 17:54:00', '2026-05-01 06:54:00', '0', '3', '2026-04-28 13:57:18', '0'),
('187', '165', 'PREGNANT', NULL, '2026-03-03 16:50:00', '2026-04-28 06:50:00', '0', '3', '2026-04-28 13:58:43', '0'),
('188', '428', 'BIRTHING', '2', '2026-04-28 13:53:00', '2026-06-03 17:54:03', '0', '3', '2026-04-28 14:09:14', '1'),
('189', '165', 'BIRTHING', '2', '2026-04-28 06:50:00', '2026-06-03 17:54:03', '0', '3', '2026-04-28 17:53:49', '1'),
('190', '167', 'BIRTHING', '2', '2026-05-01 06:54:00', '2026-06-08 11:53:22', '0', '3', '2026-05-02 13:51:31', '1'),
('191', '165', 'DRY', NULL, '2026-06-03 17:54:03', NULL, '1', '23', '2026-06-03 17:54:03', '0'),
('192', '428', 'DRY', NULL, '2026-06-03 17:54:03', NULL, '1', '23', '2026-06-03 17:54:03', '0'),
('193', '167', 'DRY', NULL, '2026-06-08 11:53:22', NULL, '1', '21', '2026-06-08 11:53:22', '0');

-- ----------------------------
-- Table structure for tax_codes
-- ----------------------------
DROP TABLE IF EXISTS `tax_codes`;
CREATE TABLE `tax_codes` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(20) NOT NULL,
  `name` varchar(80) NOT NULL,
  `rate` decimal(6,3) NOT NULL DEFAULT 0.000,
  `sales_account_id` int(10) unsigned DEFAULT NULL,
  `purchase_account_id` int(10) unsigned DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_tax_code` (`code`),
  KEY `fk_tax_sales` (`sales_account_id`),
  KEY `fk_tax_purch` (`purchase_account_id`),
  CONSTRAINT `fk_tax_purch` FOREIGN KEY (`purchase_account_id`) REFERENCES `accounts` (`id`),
  CONSTRAINT `fk_tax_sales` FOREIGN KEY (`sales_account_id`) REFERENCES `accounts` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of tax_codes
-- ----------------------------
INSERT INTO `tax_codes` (`id`, `code`, `name`, `rate`, `sales_account_id`, `purchase_account_id`, `is_active`) VALUES
('1', 'VAT12', 'VAT 12%', '12.000', '35', '16', '1'),
('2', 'ZR', 'Zero-rated', '0.000', '35', '16', '1'),
('3', 'EX', 'VAT-exempt', '0.000', '35', '16', '1'),
('4', 'NT', 'Non-taxable', '0.000', '35', '16', '1');

-- ----------------------------
-- Table structure for terms
-- ----------------------------
DROP TABLE IF EXISTS `terms`;
CREATE TABLE `terms` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(40) NOT NULL,
  `net_days` int(11) NOT NULL DEFAULT 0,
  `discount_pct` decimal(5,2) NOT NULL DEFAULT 0.00,
  `discount_days` int(11) NOT NULL DEFAULT 0,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of terms
-- ----------------------------
INSERT INTO `terms` (`id`, `name`, `net_days`, `discount_pct`, `discount_days`, `is_active`) VALUES
('1', 'Due on receipt', '0', '0.00', '0', '1'),
('2', 'Net 15', '15', '0.00', '0', '1'),
('3', 'Net 30', '30', '0.00', '0', '1'),
('4', '2% 10 Net 30', '30', '2.00', '10', '1'),
('5', 'Net 60', '60', '0.00', '0', '1');

-- ----------------------------
-- Table structure for transactions
-- ----------------------------
DROP TABLE IF EXISTS `transactions`;
CREATE TABLE `transactions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `txn_type` varchar(30) NOT NULL,
  `txn_no` varchar(30) DEFAULT NULL,
  `txn_date` date NOT NULL,
  `due_date` date DEFAULT NULL,
  `ship_date` date DEFAULT NULL,
  `ref_no` varchar(60) DEFAULT NULL,
  `customer_id` int(10) unsigned DEFAULT NULL,
  `vendor_id` int(10) unsigned DEFAULT NULL,
  `payee_name` varchar(120) DEFAULT NULL,
  `account_id` int(10) unsigned DEFAULT NULL,
  `account2_id` int(10) unsigned DEFAULT NULL,
  `site_id` int(10) unsigned DEFAULT NULL,
  `site2_id` int(10) unsigned DEFAULT NULL,
  `terms_id` int(10) unsigned DEFAULT NULL,
  `sales_rep_id` int(10) unsigned DEFAULT NULL,
  `payment_method_id` int(10) unsigned DEFAULT NULL,
  `billing_address` varchar(255) DEFAULT NULL,
  `shipping_address` varchar(255) DEFAULT NULL,
  `memo` varchar(255) DEFAULT NULL,
  `customer_message` varchar(255) DEFAULT NULL,
  `subtotal` decimal(15,2) NOT NULL DEFAULT 0.00,
  `tax_total` decimal(15,2) NOT NULL DEFAULT 0.00,
  `discount_amount` decimal(15,2) NOT NULL DEFAULT 0.00,
  `withholding_amount` decimal(15,2) NOT NULL DEFAULT 0.00,
  `cash_back_amount` decimal(15,2) NOT NULL DEFAULT 0.00,
  `total` decimal(15,2) NOT NULL DEFAULT 0.00,
  `status` varchar(20) NOT NULL DEFAULT 'open',
  `is_pending` tinyint(1) NOT NULL DEFAULT 0,
  `is_voided` tinyint(1) NOT NULL DEFAULT 0,
  `void_reason` varchar(255) DEFAULT NULL,
  `voided_by` int(10) unsigned DEFAULT NULL,
  `voided_at` datetime DEFAULT NULL,
  `to_be_printed` tinyint(1) NOT NULL DEFAULT 0,
  `is_printed` tinyint(1) NOT NULL DEFAULT 0,
  `restock` tinyint(1) NOT NULL DEFAULT 1,
  `credit_disposition` varchar(10) DEFAULT NULL,
  `progress_pct` decimal(6,2) DEFAULT NULL,
  `source_txn_id` bigint(20) unsigned DEFAULT NULL,
  `terminal_id` int(10) unsigned DEFAULT NULL,
  `pos_shift_id` int(10) unsigned DEFAULT NULL,
  `receipt_no` varchar(30) DEFAULT NULL,
  `amount_tendered` decimal(15,2) NOT NULL DEFAULT 0.00,
  `change_given` decimal(15,2) NOT NULL DEFAULT 0.00,
  `approved_by` int(10) unsigned DEFAULT NULL,
  `batch_ref` varchar(40) DEFAULT NULL,
  `process_type` varchar(20) DEFAULT NULL,
  `alloc_method` varchar(20) DEFAULT NULL,
  `process_formula_id` int(10) unsigned DEFAULT NULL,
  `process_batches` decimal(15,4) DEFAULT NULL,
  `class_id` int(10) unsigned DEFAULT NULL,
  `other_name_id` int(10) unsigned DEFAULT NULL,
  `received_via` varchar(12) DEFAULT NULL,
  `farm_ref` varchar(60) DEFAULT NULL,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_by` int(10) unsigned DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ix_txn_type_date` (`txn_type`,`txn_date`),
  KEY `ix_txn_customer` (`customer_id`,`txn_date`),
  KEY `ix_txn_vendor` (`vendor_id`,`txn_date`),
  KEY `ix_txn_status` (`status`),
  KEY `ix_txn_source` (`source_txn_id`),
  KEY `ix_txn_shift` (`pos_shift_id`),
  KEY `ix_txn_formula` (`process_formula_id`),
  KEY `ix_txn_class` (`class_id`),
  KEY `ix_txn_other_name` (`other_name_id`),
  KEY `ix_txn_farm_ref` (`farm_ref`),
  KEY `fk_txn_account` (`account_id`),
  KEY `fk_txn_account2` (`account2_id`),
  KEY `fk_txn_site` (`site_id`),
  KEY `fk_txn_site2` (`site2_id`),
  KEY `fk_txn_terms` (`terms_id`),
  KEY `fk_txn_rep` (`sales_rep_id`),
  KEY `fk_txn_pm` (`payment_method_id`),
  CONSTRAINT `fk_txn_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`),
  CONSTRAINT `fk_txn_account2` FOREIGN KEY (`account2_id`) REFERENCES `accounts` (`id`),
  CONSTRAINT `fk_txn_class` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`),
  CONSTRAINT `fk_txn_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`),
  CONSTRAINT `fk_txn_formula` FOREIGN KEY (`process_formula_id`) REFERENCES `process_formulas` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_txn_other_name` FOREIGN KEY (`other_name_id`) REFERENCES `other_names` (`id`),
  CONSTRAINT `fk_txn_pm` FOREIGN KEY (`payment_method_id`) REFERENCES `payment_methods` (`id`),
  CONSTRAINT `fk_txn_rep` FOREIGN KEY (`sales_rep_id`) REFERENCES `sales_reps` (`id`),
  CONSTRAINT `fk_txn_site` FOREIGN KEY (`site_id`) REFERENCES `sites` (`id`),
  CONSTRAINT `fk_txn_site2` FOREIGN KEY (`site2_id`) REFERENCES `sites` (`id`),
  CONSTRAINT `fk_txn_terms` FOREIGN KEY (`terms_id`) REFERENCES `terms` (`id`),
  CONSTRAINT `fk_txn_vendor` FOREIGN KEY (`vendor_id`) REFERENCES `vendors` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of transactions
-- ----------------------------
INSERT INTO `transactions` (`id`, `txn_type`, `txn_no`, `txn_date`, `due_date`, `ship_date`, `ref_no`, `customer_id`, `vendor_id`, `payee_name`, `account_id`, `account2_id`, `site_id`, `site2_id`, `terms_id`, `sales_rep_id`, `payment_method_id`, `billing_address`, `shipping_address`, `memo`, `customer_message`, `subtotal`, `tax_total`, `discount_amount`, `withholding_amount`, `cash_back_amount`, `total`, `status`, `is_pending`, `is_voided`, `void_reason`, `voided_by`, `voided_at`, `to_be_printed`, `is_printed`, `restock`, `credit_disposition`, `progress_pct`, `source_txn_id`, `terminal_id`, `pos_shift_id`, `receipt_no`, `amount_tendered`, `change_given`, `approved_by`, `batch_ref`, `process_type`, `alloc_method`, `process_formula_id`, `process_batches`, `class_id`, `other_name_id`, `received_via`, `farm_ref`, `created_by`, `created_at`, `updated_by`, `updated_at`) VALUES
('1', 'inventory_adjustment', 'ADJ-00001', '2026-10-27', NULL, NULL, 'OPENING', NULL, NULL, NULL, '45', NULL, '1', NULL, NULL, NULL, NULL, NULL, NULL, 'Opening stock carried over from the farm\'s inventory', NULL, '0.00', '0.00', '0.00', '0.00', '0.00', '0.00', 'open', '0', '0', NULL, NULL, NULL, '0', '0', '1', NULL, NULL, NULL, NULL, NULL, NULL, '0.00', '0.00', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'opening:stock:1', NULL, '2026-10-26 17:24:44', NULL, NULL),
('2', 'inventory_adjustment', 'ADJ-00002', '2026-10-27', NULL, NULL, 'OPENING', NULL, NULL, NULL, '45', NULL, '2', NULL, NULL, NULL, NULL, NULL, NULL, 'Opening stock carried over from the farm\'s inventory', NULL, '0.00', '0.00', '0.00', '0.00', '0.00', '0.00', 'open', '0', '0', NULL, NULL, NULL, '0', '0', '1', NULL, NULL, NULL, NULL, NULL, NULL, '0.00', '0.00', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'opening:stock:2', NULL, '2026-10-26 17:24:44', NULL, NULL),
('3', 'journal', 'JE-00001', '2026-10-27', NULL, NULL, 'OPENING', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Opening book value of the animals on the farm', NULL, '0.00', '0.00', '0.00', '0.00', '0.00', '1060500.00', 'open', '0', '0', NULL, NULL, NULL, '0', '0', '1', NULL, NULL, NULL, NULL, NULL, NULL, '0.00', '0.00', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'opening:livestock', NULL, '2026-10-26 17:24:44', NULL, NULL);

-- ----------------------------
-- Table structure for transaction_lines
-- ----------------------------
DROP TABLE IF EXISTS `transaction_lines`;
CREATE TABLE `transaction_lines` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `txn_id` bigint(20) unsigned NOT NULL,
  `line_no` int(11) NOT NULL DEFAULT 0,
  `line_kind` varchar(10) NOT NULL DEFAULT 'item',
  `item_id` int(10) unsigned DEFAULT NULL,
  `account_id` int(10) unsigned DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `qty` decimal(15,4) NOT NULL DEFAULT 0.0000,
  `unit` varchar(20) DEFAULT NULL,
  `uom_id` int(10) unsigned DEFAULT NULL,
  `uom_factor` decimal(15,6) NOT NULL DEFAULT 1.000000,
  `uom_qty` decimal(15,4) NOT NULL DEFAULT 0.0000,
  `uom_rate` decimal(15,4) NOT NULL DEFAULT 0.0000,
  `rate` decimal(15,4) NOT NULL DEFAULT 0.0000,
  `discount_kind` varchar(3) NOT NULL DEFAULT 'pct',
  `discount_pct` decimal(6,2) NOT NULL DEFAULT 0.00,
  `discount_amount` decimal(15,2) NOT NULL DEFAULT 0.00,
  `amount` decimal(15,2) NOT NULL DEFAULT 0.00,
  `tax_code_id` int(10) unsigned DEFAULT NULL,
  `tax_amount` decimal(15,2) NOT NULL DEFAULT 0.00,
  `site_id` int(10) unsigned DEFAULT NULL,
  `customer_id` int(10) unsigned DEFAULT NULL,
  `vendor_id` int(10) unsigned DEFAULT NULL,
  `is_billable` tinyint(1) NOT NULL DEFAULT 0,
  `billed_txn_id` bigint(20) unsigned DEFAULT NULL,
  `ref_txn_id` bigint(20) unsigned DEFAULT NULL,
  `pos_shift_id` int(10) unsigned DEFAULT NULL,
  `source_line_id` bigint(20) unsigned DEFAULT NULL,
  `qty_fulfilled` decimal(15,4) NOT NULL DEFAULT 0.0000,
  `amount_fulfilled` decimal(15,2) NOT NULL DEFAULT 0.00,
  `is_closed` tinyint(1) NOT NULL DEFAULT 0,
  `cost_amount` decimal(15,2) NOT NULL DEFAULT 0.00,
  `value_change` decimal(15,2) NOT NULL DEFAULT 0.00,
  `output_role` varchar(12) DEFAULT NULL,
  `alloc_basis` decimal(15,4) NOT NULL DEFAULT 0.0000,
  `alloc_pct` decimal(9,4) NOT NULL DEFAULT 0.0000,
  `planned_qty` decimal(15,4) DEFAULT NULL,
  `class_id` int(10) unsigned DEFAULT NULL,
  `other_name_id` int(10) unsigned DEFAULT NULL,
  `group_item_id` int(10) unsigned DEFAULT NULL,
  `group_ref` int(10) unsigned DEFAULT NULL,
  `group_qty` decimal(15,4) DEFAULT NULL,
  `group_rate` decimal(15,4) DEFAULT NULL,
  `group_role` varchar(10) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ix_tl_txn` (`txn_id`),
  KEY `ix_tl_group` (`group_item_id`),
  KEY `ix_tl_item` (`item_id`),
  KEY `ix_tl_ref` (`ref_txn_id`),
  KEY `ix_tl_shift` (`pos_shift_id`),
  KEY `ix_tl_source` (`source_line_id`),
  KEY `ix_tl_class` (`class_id`),
  KEY `ix_tl_other_name` (`other_name_id`),
  KEY `fk_tl_account` (`account_id`),
  KEY `fk_tl_tax` (`tax_code_id`),
  KEY `fk_tl_site` (`site_id`),
  KEY `fk_tl_cust` (`customer_id`),
  KEY `fk_tl_uom` (`uom_id`),
  CONSTRAINT `fk_tl_account` FOREIGN KEY (`account_id`) REFERENCES `accounts` (`id`),
  CONSTRAINT `fk_tl_class` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`),
  CONSTRAINT `fk_tl_cust` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`id`),
  CONSTRAINT `fk_tl_item` FOREIGN KEY (`item_id`) REFERENCES `items` (`id`),
  CONSTRAINT `fk_tl_other_name` FOREIGN KEY (`other_name_id`) REFERENCES `other_names` (`id`),
  CONSTRAINT `fk_tl_site` FOREIGN KEY (`site_id`) REFERENCES `sites` (`id`),
  CONSTRAINT `fk_tl_tax` FOREIGN KEY (`tax_code_id`) REFERENCES `tax_codes` (`id`),
  CONSTRAINT `fk_tl_txn` FOREIGN KEY (`txn_id`) REFERENCES `transactions` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_tl_uom` FOREIGN KEY (`uom_id`) REFERENCES `uom_units` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of transaction_lines
-- ----------------------------
INSERT INTO `transaction_lines` (`id`, `txn_id`, `line_no`, `line_kind`, `item_id`, `account_id`, `description`, `qty`, `unit`, `uom_id`, `uom_factor`, `uom_qty`, `uom_rate`, `rate`, `discount_kind`, `discount_pct`, `discount_amount`, `amount`, `tax_code_id`, `tax_amount`, `site_id`, `customer_id`, `vendor_id`, `is_billable`, `billed_txn_id`, `ref_txn_id`, `pos_shift_id`, `source_line_id`, `qty_fulfilled`, `amount_fulfilled`, `is_closed`, `cost_amount`, `value_change`, `output_role`, `alloc_basis`, `alloc_pct`, `planned_qty`, `class_id`, `other_name_id`, `group_item_id`, `group_ref`, `group_qty`, `group_rate`, `group_role`) VALUES
('1', '1', '1', 'item', '3', NULL, 'Opening stock (legacy_feeds #95)', '375.0000', NULL, NULL, '1.000000', '0.0000', '0.0000', '54.8000', 'pct', '0.00', '0.00', '0.00', NULL, '0.00', '1', NULL, NULL, '0', NULL, NULL, NULL, NULL, '0.0000', '0.00', '0', '20550.00', '0.00', NULL, '0.0000', '0.0000', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
('2', '2', '1', 'item', '3', NULL, 'Opening stock (legacy_feeds #96)', '125.0000', NULL, NULL, '1.000000', '0.0000', '0.0000', '54.8000', 'pct', '0.00', '0.00', '0.00', NULL, '0.00', '2', NULL, NULL, '0', NULL, NULL, NULL, NULL, '0.0000', '0.00', '0', '6850.00', '0.00', NULL, '0.0000', '0.0000', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
('3', '2', '2', 'item', '4', NULL, 'Opening stock (legacy_feeds #97)', '700.0000', NULL, NULL, '1.000000', '0.0000', '0.0000', '38.8000', 'pct', '0.00', '0.00', '0.00', NULL, '0.00', '2', NULL, NULL, '0', NULL, NULL, NULL, NULL, '0.0000', '0.00', '0', '27160.00', '0.00', NULL, '0.0000', '0.0000', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
('4', '2', '3', 'item', '3', NULL, 'Opening stock (legacy_feeds #98)', '200.0000', NULL, NULL, '1.000000', '0.0000', '0.0000', '54.8000', 'pct', '0.00', '0.00', '0.00', NULL, '0.00', '2', NULL, NULL, '0', NULL, NULL, NULL, NULL, '0.0000', '0.00', '0', '10960.00', '0.00', NULL, '0.0000', '0.0000', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
('5', '2', '4', 'item', '5', NULL, 'Opening stock (legacy_feeds #99)', '700.0000', NULL, NULL, '1.000000', '0.0000', '0.0000', '40.8000', 'pct', '0.00', '0.00', '0.00', NULL, '0.00', '2', NULL, NULL, '0', NULL, NULL, NULL, NULL, '0.0000', '0.00', '0', '28560.00', '0.00', NULL, '0.0000', '0.0000', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
('6', '3', '1', 'journal', NULL, '15', '171 animals on the farm', '0.0000', NULL, NULL, '1.000000', '0.0000', '0.0000', '0.0000', 'pct', '0.00', '0.00', '1060500.00', NULL, '0.00', NULL, NULL, NULL, '0', NULL, NULL, NULL, NULL, '0.0000', '0.00', '0', '0.00', '0.00', NULL, '0.0000', '0.0000', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
('7', '3', '2', 'journal', NULL, '45', 'Opening book value of livestock', '0.0000', NULL, NULL, '1.000000', '0.0000', '0.0000', '0.0000', 'pct', '0.00', '0.00', '-1060500.00', NULL, '0.00', NULL, NULL, NULL, '0', NULL, NULL, NULL, NULL, '0.0000', '0.00', '0', '0.00', '0.00', NULL, '0.0000', '0.0000', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);

-- ----------------------------
-- Table structure for transaction_types
-- ----------------------------
DROP TABLE IF EXISTS `transaction_types`;
CREATE TABLE `transaction_types` (
  `TRANS_TYPE_ID` int(11) NOT NULL AUTO_INCREMENT,
  `TRANS_TYPE_NAME` varchar(100) NOT NULL,
  PRIMARY KEY (`TRANS_TYPE_ID`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Table structure for treatment_transactions
-- ----------------------------
DROP TABLE IF EXISTS `treatment_transactions`;
CREATE TABLE `treatment_transactions` (
  `TT_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_ID` int(11) DEFAULT NULL,
  `ITEM_ID` int(11) DEFAULT NULL,
  `DOSAGE` varchar(255) DEFAULT NULL,
  `ADMINISTERED_BY` varchar(255) DEFAULT NULL,
  `QUANTITY_USED` decimal(10,2) DEFAULT NULL,
  `TRANSACTION_DATE` datetime DEFAULT NULL,
  `REMARKS` varchar(500) DEFAULT NULL,
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `DATE_UPDATED` datetime DEFAULT NULL,
  `TOTAL_COST` decimal(10,2) NOT NULL DEFAULT 0.00 COMMENT 'Cost of the medicine quantity used in this transaction',
  `BATCH_ID` varchar(50) DEFAULT NULL,
  `ACCT_TXN_ID` int(11) DEFAULT NULL COMMENT 'the inventory adjustment in the books (transactions.id)',
  `LEGACY_ITEM_ID` int(11) DEFAULT NULL COMMENT 'medicine stock row before the books (legacy_medicines)',
  `LOCATION_ID` int(11) DEFAULT NULL COMMENT 'farm location the medicine was taken from',
  PRIMARY KEY (`TT_ID`) USING BTREE,
  KEY `idx_treatment_animal` (`ANIMAL_ID`) USING BTREE,
  KEY `ix_tt_date` (`TRANSACTION_DATE`),
  KEY `ix_tt_batch` (`BATCH_ID`),
  KEY `ix_tt_item` (`ITEM_ID`),
  KEY `ix_tt_txn` (`ACCT_TXN_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Table structure for uom_sets
-- ----------------------------
DROP TABLE IF EXISTS `uom_sets`;
CREATE TABLE `uom_sets` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(60) NOT NULL,
  `uom_kind` varchar(10) NOT NULL DEFAULT 'count',
  `base_unit` varchar(20) NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_uom_sets_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of uom_sets
-- ----------------------------
INSERT INTO `uom_sets` (`id`, `name`, `uom_kind`, `base_unit`, `is_active`, `created_at`, `updated_at`) VALUES
('1', 'Piece', 'count', 'pc', '1', '2026-10-26 17:24:44', NULL),
('2', 'Weight (kg)', 'weight', 'kg', '1', '2026-10-26 17:24:44', NULL),
('3', 'Volume (L)', 'volume', 'L', '1', '2026-10-26 17:24:44', NULL),
('4', 'Dose', 'count', 'dose', '1', '2026-10-26 17:24:44', NULL),
('5', 'Time (hour)', 'time', 'hr', '1', '2026-10-26 17:24:44', NULL);

-- ----------------------------
-- Table structure for uom_units
-- ----------------------------
DROP TABLE IF EXISTS `uom_units`;
CREATE TABLE `uom_units` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `set_id` int(10) unsigned NOT NULL,
  `code` varchar(20) NOT NULL,
  `name` varchar(60) NOT NULL,
  `factor` decimal(15,6) NOT NULL DEFAULT 1.000000,
  `is_base` tinyint(1) NOT NULL DEFAULT 0,
  `is_sales_default` tinyint(1) NOT NULL DEFAULT 0,
  `is_purchase_default` tinyint(1) NOT NULL DEFAULT 0,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_uom_units` (`set_id`,`code`),
  CONSTRAINT `fk_uom_units_set` FOREIGN KEY (`set_id`) REFERENCES `uom_sets` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of uom_units
-- ----------------------------
INSERT INTO `uom_units` (`id`, `set_id`, `code`, `name`, `factor`, `is_base`, `is_sales_default`, `is_purchase_default`, `sort_order`) VALUES
('1', '1', 'pc', 'Piece', '1.000000', '1', '1', '1', '0'),
('2', '1', 'dz', 'Dozen (12 pieces)', '12.000000', '0', '0', '0', '1'),
('3', '1', 'box', 'Box', '1.000000', '0', '0', '0', '2'),
('4', '2', 'kg', 'Kilogram', '1.000000', '1', '1', '1', '0'),
('5', '2', 'g', 'Gram', '0.001000', '0', '0', '0', '1'),
('6', '2', 'sack25', 'Sack of 25 kg', '25.000000', '0', '0', '0', '2'),
('7', '2', 'sack50', 'Sack of 50 kg', '50.000000', '0', '0', '0', '3'),
('8', '3', 'L', 'Liter', '1.000000', '1', '1', '1', '0'),
('9', '3', 'mL', 'Milliliter', '0.001000', '0', '0', '0', '1'),
('10', '4', 'dose', 'Dose', '1.000000', '1', '1', '1', '0'),
('11', '4', 'vial10', 'Vial of 10 doses', '10.000000', '0', '0', '0', '1'),
('12', '4', 'vial50', 'Vial of 50 doses', '50.000000', '0', '0', '0', '2'),
('13', '5', 'hr', 'Hour', '1.000000', '1', '1', '1', '0'),
('14', '5', 'day', 'Day (8 hours)', '8.000000', '0', '0', '0', '1');

-- ----------------------------
-- Table structure for users
-- ----------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `USER_ID` int(11) NOT NULL AUTO_INCREMENT,
  `FULL_NAME` varchar(100) NOT NULL,
  `EMAIL` varchar(150) NOT NULL,
  `PASSWORD` varchar(255) NOT NULL,
  `CREATED_AT` datetime DEFAULT NULL,
  `USER_TYPE` int(11) DEFAULT 1,
  `CONTACT_INFO` bigint(20) DEFAULT NULL,
  `GOOGLE_ID` varchar(255) DEFAULT NULL,
  `IS_ACTIVE` tinyint(1) NOT NULL DEFAULT 1,
  `DATE_UPDATED` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `LOCATION_ID` int(11) DEFAULT NULL,
  PRIMARY KEY (`USER_ID`) USING BTREE,
  UNIQUE KEY `EMAIL` (`EMAIL`) USING BTREE,
  KEY `idx_email` (`EMAIL`) USING BTREE,
  KEY `idx_user_type` (`USER_TYPE`) USING BTREE,
  CONSTRAINT `users_ibfk_1` FOREIGN KEY (`USER_TYPE`) REFERENCES `user_types` (`USER_TYPE_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Records of users
-- ----------------------------
INSERT INTO `users` (`USER_ID`, `FULL_NAME`, `EMAIL`, `PASSWORD`, `CREATED_AT`, `USER_TYPE`, `CONTACT_INFO`, `GOOGLE_ID`, `IS_ACTIVE`, `DATE_UPDATED`, `LOCATION_ID`) VALUES
('1', 'Glenn Revalde Tajanlangit', 'glennrevalde@yahoo.com', '$2y$10$pScdPFRNZZ3kelj/bSGbPuOF8Gbxr.YLQxR5MgH.V8HI6WsQ8hszy', '2026-03-23 17:33:14', '4', '9225557328', NULL, '1', '2026-03-29 02:20:25', '1000'),
('2', 'Louis Vincent Tajanlangit', 'vinxvade@gmail.com', '$2y$10$7u42454sIWdoYaJ3uYbtJ.cqcbvbHOFYK2HEZMvCux4n7RzHBQoAy', '2026-03-23 17:39:58', '4', '9624361162', NULL, '1', '2026-03-29 02:20:17', '1000'),
('3', 'Fermin Revalde', 'fermin.revalde@Proton.me', '$2y$10$bQc/3L7.nqMoXLiVrQTbTOEzY/gazywmzHAk85lTUaq1n/X1Sg1ce', '2026-03-23 17:40:40', '4', '639153774410', NULL, '1', '2026-03-29 02:20:04', '1000');

-- ----------------------------
-- Table structure for user_page_overrides
-- ----------------------------
DROP TABLE IF EXISTS `user_page_overrides`;
CREATE TABLE `user_page_overrides` (
  `user_id` int(10) unsigned NOT NULL,
  `page_id` int(10) unsigned NOT NULL,
  `allowed` tinyint(1) NOT NULL DEFAULT 0,
  `can_create` tinyint(1) NOT NULL DEFAULT 0,
  `can_edit` tinyint(1) NOT NULL DEFAULT 0,
  `can_delete` tinyint(1) NOT NULL DEFAULT 0,
  `can_print` tinyint(1) NOT NULL DEFAULT 0,
  `can_approve` tinyint(1) NOT NULL DEFAULT 0,
  `reason` varchar(255) DEFAULT NULL,
  `created_by` int(10) unsigned DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`user_id`,`page_id`),
  KEY `fk_upo_page` (`page_id`),
  CONSTRAINT `fk_upo_page` FOREIGN KEY (`page_id`) REFERENCES `pages` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_upo_user` FOREIGN KEY (`user_id`) REFERENCES `acct_users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for user_roles
-- ----------------------------
DROP TABLE IF EXISTS `user_roles`;
CREATE TABLE `user_roles` (
  `user_id` int(10) unsigned NOT NULL,
  `role_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`user_id`,`role_id`),
  KEY `fk_ur_role` (`role_id`),
  CONSTRAINT `fk_ur_role` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_ur_user` FOREIGN KEY (`user_id`) REFERENCES `acct_users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for user_sites
-- ----------------------------
DROP TABLE IF EXISTS `user_sites`;
CREATE TABLE `user_sites` (
  `user_id` int(10) unsigned NOT NULL,
  `site_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`user_id`,`site_id`),
  KEY `fk_us_site` (`site_id`),
  CONSTRAINT `fk_us_site` FOREIGN KEY (`site_id`) REFERENCES `sites` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_us_user` FOREIGN KEY (`user_id`) REFERENCES `acct_users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for user_terminals
-- ----------------------------
DROP TABLE IF EXISTS `user_terminals`;
CREATE TABLE `user_terminals` (
  `user_id` int(10) unsigned NOT NULL,
  `terminal_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`user_id`,`terminal_id`),
  KEY `fk_ut_term` (`terminal_id`),
  CONSTRAINT `fk_ut_term` FOREIGN KEY (`terminal_id`) REFERENCES `pos_terminals` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_ut_user` FOREIGN KEY (`user_id`) REFERENCES `acct_users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for user_types
-- ----------------------------
DROP TABLE IF EXISTS `user_types`;
CREATE TABLE `user_types` (
  `USER_TYPE_ID` int(11) NOT NULL,
  `USER_TYPE_NAME` varchar(50) NOT NULL,
  PRIMARY KEY (`USER_TYPE_ID`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Records of user_types
-- ----------------------------
INSERT INTO `user_types` (`USER_TYPE_ID`, `USER_TYPE_NAME`) VALUES
('1', 'New User'),
('2', 'Farm Employee'),
('3', 'Admin'),
('4', 'Super Admin');

-- ----------------------------
-- Table structure for vaccination_records
-- ----------------------------
DROP TABLE IF EXISTS `vaccination_records`;
CREATE TABLE `vaccination_records` (
  `VACCINATION_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_ID` int(11) NOT NULL,
  `ITEM_ID` int(11) NOT NULL,
  `VET_NAME` varchar(200) DEFAULT NULL,
  `QUANTITY` decimal(10,3) DEFAULT NULL,
  `UNIT_ID` int(11) DEFAULT NULL,
  `VACCINATION_COST` decimal(12,2) DEFAULT 0.00,
  `ADMINISTERED_BY` varchar(255) DEFAULT NULL,
  `VACCINE_COST` decimal(12,2) DEFAULT 0.00,
  `REMARKS` varchar(1000) DEFAULT NULL,
  `VACCINATION_DATE` datetime DEFAULT NULL,
  `DATE_UPDATED` timestamp NULL DEFAULT NULL,
  `BATCH_ID` varchar(50) DEFAULT NULL,
  `ACCT_TXN_ID` int(11) DEFAULT NULL COMMENT 'the inventory adjustment in the books (transactions.id)',
  `LEGACY_ITEM_ID` int(11) DEFAULT NULL COMMENT 'vaccine stock row before the books (legacy_vaccines)',
  `LOCATION_ID` int(11) DEFAULT NULL COMMENT 'farm location the vaccine was taken from',
  PRIMARY KEY (`VACCINATION_ID`) USING BTREE,
  KEY `idx_vr_animal` (`ANIMAL_ID`) USING BTREE,
  KEY `ix_vr_date` (`VACCINATION_DATE`),
  KEY `ix_vr_batch` (`BATCH_ID`),
  KEY `ix_vr_item` (`ITEM_ID`),
  KEY `ix_vr_txn` (`ACCT_TXN_ID`),
  CONSTRAINT `vaccination_records_ibfk_1` FOREIGN KEY (`ANIMAL_ID`) REFERENCES `animal_records` (`ANIMAL_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Table structure for vendors
-- ----------------------------
DROP TABLE IF EXISTS `vendors`;
CREATE TABLE `vendors` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(120) NOT NULL,
  `company_name` varchar(120) DEFAULT NULL,
  `contact_person` varchar(120) DEFAULT NULL,
  `phone` varchar(40) DEFAULT NULL,
  `fax` varchar(40) DEFAULT NULL,
  `email` varchar(120) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `tin` varchar(30) DEFAULT NULL,
  `terms_id` int(10) unsigned DEFAULT NULL,
  `credit_limit` decimal(15,2) NOT NULL DEFAULT 0.00,
  `default_expense_account_id` int(10) unsigned DEFAULT NULL,
  `tax_code_id` int(10) unsigned DEFAULT NULL,
  `account_no` varchar(40) DEFAULT NULL,
  `wht_ids` varchar(100) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `ix_vendors_name` (`name`),
  KEY `fk_vend_terms` (`terms_id`),
  KEY `fk_vend_exp` (`default_expense_account_id`),
  KEY `fk_vend_tax` (`tax_code_id`),
  CONSTRAINT `fk_vend_exp` FOREIGN KEY (`default_expense_account_id`) REFERENCES `accounts` (`id`),
  CONSTRAINT `fk_vend_tax` FOREIGN KEY (`tax_code_id`) REFERENCES `tax_codes` (`id`),
  CONSTRAINT `fk_vend_terms` FOREIGN KEY (`terms_id`) REFERENCES `terms` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of vendors
-- ----------------------------
INSERT INTO `vendors` (`id`, `name`, `company_name`, `contact_person`, `phone`, `fax`, `email`, `address`, `tin`, `terms_id`, `credit_limit`, `default_expense_account_id`, `tax_code_id`, `account_no`, `wht_ids`, `notes`, `is_active`, `created_at`, `updated_at`) VALUES
('1', 'RMD Agrivet', 'RMD Agrivet', 'Cristy Garbo', '09176365985', NULL, NULL, 'Lahug Cebu City', NULL, NULL, '0.00', NULL, NULL, NULL, NULL, 'Supplier from the farm system', '1', '2026-10-26 17:24:44', NULL),
('2', 'MCV Farm', 'MCV Farm', 'Bernard Govico', '09614027520', NULL, NULL, NULL, NULL, NULL, '0.00', NULL, NULL, NULL, NULL, 'Supplier from the farm system', '1', '2026-10-26 17:24:44', NULL),
('3', 'Pacifica Agrivet Asturias', 'Pacifica Agrivet Asturias', NULL, NULL, NULL, NULL, NULL, NULL, NULL, '0.00', NULL, NULL, NULL, NULL, 'Supplier from the farm system', '1', '2026-10-26 17:24:44', NULL);

-- ----------------------------
-- Table structure for veterinarians
-- ----------------------------
DROP TABLE IF EXISTS `veterinarians`;
CREATE TABLE `veterinarians` (
  `VET_ID` int(11) NOT NULL AUTO_INCREMENT,
  `FULL_NAME` varchar(150) NOT NULL,
  `CONTACT_INFO` varchar(100) DEFAULT NULL,
  `IS_ACTIVE` tinyint(1) NOT NULL DEFAULT 1,
  `CREATED_AT` datetime DEFAULT NULL,
  `UPDATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`VET_ID`) USING BTREE,
  KEY `idx_vet_name` (`FULL_NAME`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Table structure for vitamins_supplements_transactions
-- ----------------------------
DROP TABLE IF EXISTS `vitamins_supplements_transactions`;
CREATE TABLE `vitamins_supplements_transactions` (
  `VST_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ANIMAL_ID` int(11) DEFAULT NULL,
  `ITEM_ID` int(11) DEFAULT NULL,
  `DOSAGE` varchar(255) DEFAULT NULL,
  `QUANTITY_USED` decimal(10,2) DEFAULT NULL,
  `TRANSACTION_DATE` datetime DEFAULT NULL,
  `REMARKS` varchar(500) DEFAULT NULL,
  `CREATED_AT` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `DATE_UPDATED` datetime DEFAULT NULL,
  `TOTAL_COST` decimal(10,2) NOT NULL DEFAULT 0.00,
  `ADMINISTERED_BY` varchar(255) DEFAULT NULL,
  `BATCH_ID` varchar(50) DEFAULT NULL,
  `ACCT_TXN_ID` int(11) DEFAULT NULL COMMENT 'the inventory adjustment in the books (transactions.id)',
  `LEGACY_ITEM_ID` int(11) DEFAULT NULL COMMENT 'vitamin stock row before the books (legacy_vitamins_supplements)',
  `LOCATION_ID` int(11) DEFAULT NULL COMMENT 'farm location the vitamin was taken from',
  PRIMARY KEY (`VST_ID`) USING BTREE,
  KEY `idx_vst_animal` (`ANIMAL_ID`) USING BTREE,
  KEY `ix_vst_date` (`TRANSACTION_DATE`),
  KEY `ix_vst_batch` (`BATCH_ID`),
  KEY `ix_vst_item` (`ITEM_ID`),
  KEY `ix_vst_txn` (`ACCT_TXN_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci ROW_FORMAT=COMPACT;

-- ----------------------------
-- Table structure for withholding_taxes
-- ----------------------------
DROP TABLE IF EXISTS `withholding_taxes`;
CREATE TABLE `withholding_taxes` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(20) NOT NULL,
  `atc` varchar(10) DEFAULT NULL,
  `name` varchar(100) NOT NULL,
  `tax_kind` enum('income','vat') NOT NULL DEFAULT 'income',
  `rate` decimal(9,4) NOT NULL DEFAULT 0.0000,
  `base_type` enum('net_of_vat','gross') NOT NULL DEFAULT 'net_of_vat',
  `applies_to` enum('purchases','sales','both') NOT NULL DEFAULT 'both',
  `payable_account_id` int(10) unsigned DEFAULT NULL,
  `receivable_account_id` int(10) unsigned DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_wht_code` (`code`),
  KEY `fk_wht_payable` (`payable_account_id`),
  KEY `fk_wht_receivable` (`receivable_account_id`),
  CONSTRAINT `fk_wht_payable` FOREIGN KEY (`payable_account_id`) REFERENCES `accounts` (`id`),
  CONSTRAINT `fk_wht_receivable` FOREIGN KEY (`receivable_account_id`) REFERENCES `accounts` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of withholding_taxes
-- ----------------------------
INSERT INTO `withholding_taxes` (`id`, `code`, `atc`, `name`, `tax_kind`, `rate`, `base_type`, `applies_to`, `payable_account_id`, `receivable_account_id`, `description`, `sort_order`, `is_active`, `created_at`, `updated_at`) VALUES
('1', 'WT-GOODS', 'WC158', 'WT on Goods', 'income', '1.0000', 'net_of_vat', 'both', NULL, NULL, 'Goods bought from regular suppliers by government payors and top withholding agents (RR 11-2018)', '10', '1', '2026-10-26 17:24:44', NULL),
('2', 'WT-SERVICES', 'WC160', 'WT on Services', 'income', '2.0000', 'net_of_vat', 'both', NULL, NULL, 'Services bought from regular suppliers by government payors and top withholding agents (RR 11-2018)', '20', '1', '2026-10-26 17:24:44', NULL),
('3', 'WT-VAT', 'WV010', 'WT on VAT', 'vat', '5.0000', 'net_of_vat', 'both', NULL, NULL, 'Creditable VAT withheld by government buyers on VATable purchases (5% of the VAT-exclusive payment)', '30', '1', '2026-10-26 17:24:44', NULL);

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

-- ----------------------------
-- Audit trail protection (the books)
-- ----------------------------
-- ---------------------------------------------------------------------
--  Audit trail protection: entries can never be changed or deleted,
--  not even by administrators or directly in the database.
-- ---------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_audit_trail_no_update;
DROP TRIGGER IF EXISTS trg_audit_trail_no_delete;

DELIMITER $$
CREATE TRIGGER trg_audit_trail_no_update BEFORE UPDATE ON audit_trail
FOR EACH ROW
BEGIN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Audit trail entries are read-only and cannot be changed.';
END$$

CREATE TRIGGER trg_audit_trail_no_delete BEFORE DELETE ON audit_trail
FOR EACH ROW
BEGIN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Audit trail entries are permanent and cannot be deleted.';
END$$
DELIMITER ;

SET FOREIGN_KEY_CHECKS = 1;
