-- DESTRUCTIVE: this script drops and recreates pharmacy_management.
-- It creates an empty schema. Seed an employee and the first account manually afterward.
-- The first account password must already be a bcrypt hash.
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;
DROP DATABASE IF EXISTS `pharmacy_management`;
CREATE DATABASE `pharmacy_management` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `pharmacy_management`;


-- Base tables

CREATE TABLE `accounts` (
  `id` int NOT NULL AUTO_INCREMENT,
  `employee_id` int NOT NULL,
  `username` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_login_time` datetime DEFAULT NULL,
  `permission_id` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `employee_id` (`employee_id`),
  UNIQUE KEY `username` (`username`),
  CONSTRAINT `fk_accounts_employee` FOREIGN KEY (`employee_id`) REFERENCES `employees` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `batches` (
  `id` int NOT NULL AUTO_INCREMENT,
  `medicine_id` int NOT NULL,
  `batch_number` int NOT NULL,
  `manufacture_date` datetime DEFAULT NULL,
  `expiry_date` datetime DEFAULT NULL,
  `quantity` int NOT NULL DEFAULT '0',
  `storage_location` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_batches_medicine` (`medicine_id`),
  CONSTRAINT `fk_batches_medicine` FOREIGN KEY (`medicine_id`) REFERENCES `medicines` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_batches_quantity` CHECK ((`quantity` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `contracts` (
  `id` int NOT NULL AUTO_INCREMENT,
  `supplier_id` int NOT NULL,
  `medicine_id` int NOT NULL,
  `unit_price` int NOT NULL,
  `effective_date` datetime DEFAULT NULL,
  `status` int DEFAULT NULL,
  `total_value` int DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_contracts_supplier` (`supplier_id`),
  KEY `fk_contracts_medicine` (`medicine_id`),
  CONSTRAINT `fk_contracts_medicine` FOREIGN KEY (`medicine_id`) REFERENCES `medicines` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_contracts_supplier` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `departments` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `deputy_head_name` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `position` (
  `position_id` int NOT NULL AUTO_INCREMENT,
  `position_code` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `full_position_name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`position_id`),
  UNIQUE KEY `uq_position_code` (`position_code`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `role_permissions` (
  `role_id` int NOT NULL,
  `feature_key` varchar(50) NOT NULL,
  `action_key` varchar(30) NOT NULL,
  `allowed` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`role_id`, `feature_key`, `action_key`),
  CONSTRAINT `fk_role_permissions_position`
    FOREIGN KEY (`role_id`) REFERENCES `position` (`position_id`)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `employees` (
  `id` int NOT NULL AUTO_INCREMENT,
  `full_name` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `date_of_birth` datetime DEFAULT NULL,
  `gender` int DEFAULT NULL,
  `address` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `phone` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `email` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `position_id` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_employees_position` (`position_id`),
  CONSTRAINT `fk_employees_position` FOREIGN KEY (`position_id`) REFERENCES `position` (`position_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `export_slips` (
  `id` int NOT NULL AUTO_INCREMENT,
  `employee_account_id` int NOT NULL,
  `manager_account_id` int NOT NULL,
  `department_id` int NOT NULL,
  `created_at` datetime DEFAULT NULL,
  `export_date` datetime DEFAULT NULL,
  `note` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `total_amount` int DEFAULT '0',
  `status` int NOT NULL DEFAULT '0',
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_export_employee` (`employee_account_id`),
  KEY `fk_export_manager` (`manager_account_id`),
  KEY `fk_export_department` (`department_id`),
  CONSTRAINT `fk_export_department` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_export_employee` FOREIGN KEY (`employee_account_id`) REFERENCES `accounts` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_export_manager` FOREIGN KEY (`manager_account_id`) REFERENCES `accounts` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_export_slips_status` CHECK ((`status` IN (0, 1)))
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `import_slips` (
  `id` int NOT NULL AUTO_INCREMENT,
  `employee_account_id` int NOT NULL,
  `manager_account_id` int NOT NULL,
  `supplier_id` int NOT NULL,
  `contract_id` int NOT NULL,
  `created_at` datetime DEFAULT NULL,
  `import_date` datetime DEFAULT NULL,
  `note` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `total_amount` int DEFAULT '0',
  `status` int NOT NULL DEFAULT '0',
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_import_employee` (`employee_account_id`),
  KEY `fk_import_manager` (`manager_account_id`),
  KEY `fk_import_supplier` (`supplier_id`),
  KEY `fk_import_contract` (`contract_id`),
  CONSTRAINT `fk_import_employee` FOREIGN KEY (`employee_account_id`) REFERENCES `accounts` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_import_manager` FOREIGN KEY (`manager_account_id`) REFERENCES `accounts` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_import_supplier` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_import_contract` FOREIGN KEY (`contract_id`) REFERENCES `contracts` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_import_slips_status` CHECK ((`status` IN (0, 1)))
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `medicines` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `active_ingredient` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `strength` int DEFAULT NULL,
  `unit` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `dosage_form` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `indication` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `contraindication` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `import_price` int DEFAULT NULL,
  `sale_price` int DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `slip_details` (
  `id` int NOT NULL AUTO_INCREMENT,
  `import_slip_id` int DEFAULT NULL,
  `export_slip_id` int DEFAULT NULL,
  `destruction_slip_id` int DEFAULT NULL,
  `contract_id` int DEFAULT NULL,
  `medicine_id` int NOT NULL,
  `batch_id` int NOT NULL,
  `quantity` int NOT NULL,
  `total_amount` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `fk_details_import` (`import_slip_id`),
  KEY `fk_details_export` (`export_slip_id`),
  KEY `fk_details_destruction` (`destruction_slip_id`),
  KEY `fk_details_medicine` (`medicine_id`),
  KEY `fk_details_batch` (`batch_id`),
  KEY `fk_details_contract` (`contract_id`),
  CONSTRAINT `fk_details_batch` FOREIGN KEY (`batch_id`) REFERENCES `batches` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_details_destruction` FOREIGN KEY (`destruction_slip_id`) REFERENCES `termination_slips` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_details_export` FOREIGN KEY (`export_slip_id`) REFERENCES `export_slips` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_details_import` FOREIGN KEY (`import_slip_id`) REFERENCES `import_slips` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_details_medicine` FOREIGN KEY (`medicine_id`) REFERENCES `medicines` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_details_amount` CHECK ((`total_amount` >= 0)),
  CONSTRAINT `chk_details_quantity` CHECK ((`quantity` > 0)),
  CONSTRAINT `fk_details_contract` FOREIGN KEY (`contract_id`) REFERENCES `contracts` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `suppliers` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tax_code` varchar(15) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `phone` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `termination_slips` (
  `id` int NOT NULL AUTO_INCREMENT,
  `employee_account_id` int NOT NULL,
  `manager_account_id` int NOT NULL,
  `department_id` int NOT NULL,
  `created_at` datetime DEFAULT NULL,
  `termination_date` datetime DEFAULT NULL,
  `note` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `total_amount` int DEFAULT '0',
  `status` int NOT NULL DEFAULT '0',
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_termination_employee` (`employee_account_id`),
  KEY `fk_termination_manager` (`manager_account_id`),
  KEY `fk_termination_department` (`department_id`),
  CONSTRAINT `fk_termination_department` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_termination_employee` FOREIGN KEY (`employee_account_id`) REFERENCES `accounts` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_termination_manager` FOREIGN KEY (`manager_account_id`) REFERENCES `accounts` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_termination_slips_status` CHECK ((`status` IN (0, 1)))
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Snapshot audit tables. Source IDs are retained as non-unique values; no row data is copied.

CREATE TABLE `log_accounts` LIKE `accounts`;
ALTER TABLE `log_accounts`
    MODIFY COLUMN `id` int NOT NULL,
    DROP PRIMARY KEY,
    DROP INDEX `employee_id`,
    DROP INDEX `username`,
    MODIFY COLUMN `password` varchar(200) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
    ADD COLUMN `owner` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
    ADD COLUMN `action` varchar(3) COLLATE utf8mb4_unicode_ci NOT NULL,
    ADD COLUMN `logdate` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP;

CREATE TABLE `log_batches` LIKE `batches`;
ALTER TABLE `log_batches`
    MODIFY COLUMN `id` int NOT NULL,
    DROP PRIMARY KEY,
    ADD COLUMN `owner` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
    ADD COLUMN `action` varchar(3) COLLATE utf8mb4_unicode_ci NOT NULL,
    ADD COLUMN `logdate` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP;

CREATE TABLE `log_contracts` LIKE `contracts`;
ALTER TABLE `log_contracts`
    MODIFY COLUMN `id` int NOT NULL,
    DROP PRIMARY KEY,
    ADD COLUMN `owner` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
    ADD COLUMN `action` varchar(3) COLLATE utf8mb4_unicode_ci NOT NULL,
    ADD COLUMN `logdate` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP;

CREATE TABLE `log_departments` LIKE `departments`;
ALTER TABLE `log_departments`
    MODIFY COLUMN `id` int NOT NULL,
    DROP PRIMARY KEY,
    ADD COLUMN `owner` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
    ADD COLUMN `action` varchar(3) COLLATE utf8mb4_unicode_ci NOT NULL,
    ADD COLUMN `logdate` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP;

CREATE TABLE `log_employees` LIKE `employees`;
ALTER TABLE `log_employees`
    MODIFY COLUMN `id` int NOT NULL,
    DROP PRIMARY KEY,
    ADD COLUMN `owner` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
    ADD COLUMN `action` varchar(3) COLLATE utf8mb4_unicode_ci NOT NULL,
    ADD COLUMN `logdate` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP;

CREATE TABLE `log_export_slips` LIKE `export_slips`;
ALTER TABLE `log_export_slips`
    MODIFY COLUMN `id` int NOT NULL,
    DROP PRIMARY KEY,
    ADD COLUMN `owner` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
    ADD COLUMN `action` varchar(3) COLLATE utf8mb4_unicode_ci NOT NULL,
    ADD COLUMN `logdate` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP;

CREATE TABLE `log_import_slips` LIKE `import_slips`;
ALTER TABLE `log_import_slips`
    MODIFY COLUMN `id` int NOT NULL,
    DROP PRIMARY KEY,
    ADD COLUMN `owner` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
    ADD COLUMN `action` varchar(3) COLLATE utf8mb4_unicode_ci NOT NULL,
    ADD COLUMN `logdate` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP;

CREATE TABLE `log_medicines` LIKE `medicines`;
ALTER TABLE `log_medicines`
    MODIFY COLUMN `id` int NOT NULL,
    DROP PRIMARY KEY,
    ADD COLUMN `owner` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
    ADD COLUMN `action` varchar(3) COLLATE utf8mb4_unicode_ci NOT NULL,
    ADD COLUMN `logdate` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP;

CREATE TABLE `log_position` LIKE `position`;
ALTER TABLE `log_position`
    MODIFY COLUMN `position_id` int NOT NULL,
    DROP PRIMARY KEY,
    DROP INDEX `uq_position_code`,
    ADD COLUMN `owner` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
    ADD COLUMN `action` varchar(3) COLLATE utf8mb4_unicode_ci NOT NULL,
    ADD COLUMN `logdate` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP;

CREATE TABLE `log_slip_details` LIKE `slip_details`;
ALTER TABLE `log_slip_details`
    MODIFY COLUMN `id` int NOT NULL,
    DROP PRIMARY KEY,
    ADD COLUMN `owner` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
    ADD COLUMN `action` varchar(3) COLLATE utf8mb4_unicode_ci NOT NULL,
    ADD COLUMN `logdate` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP;

CREATE TABLE `log_suppliers` LIKE `suppliers`;
ALTER TABLE `log_suppliers`
    MODIFY COLUMN `id` int NOT NULL,
    DROP PRIMARY KEY,
    ADD COLUMN `owner` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
    ADD COLUMN `action` varchar(3) COLLATE utf8mb4_unicode_ci NOT NULL,
    ADD COLUMN `logdate` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP;

CREATE TABLE `log_termination_slips` LIKE `termination_slips`;
ALTER TABLE `log_termination_slips`
    MODIFY COLUMN `id` int NOT NULL,
    DROP PRIMARY KEY,
    ADD COLUMN `owner` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
    ADD COLUMN `action` varchar(3) COLLATE utf8mb4_unicode_ci NOT NULL,
    ADD COLUMN `logdate` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP;

SET FOREIGN_KEY_CHECKS = 1;

-- Audit and slip-integrity triggers
DROP TRIGGER IF EXISTS trg_contracts_before_update;
DROP TRIGGER IF EXISTS trg_import_slips_before_insert;
DROP TRIGGER IF EXISTS trg_import_slips_before_update;
DROP TRIGGER IF EXISTS trg_slip_details_before_insert;
DROP TRIGGER IF EXISTS trg_slip_details_before_update;
DROP TRIGGER IF EXISTS trg_slip_details_before_delete;
DROP TRIGGER IF EXISTS `trg_accounts_after_insert`;
DROP TRIGGER IF EXISTS `trg_accounts_after_update`;
DROP TRIGGER IF EXISTS `trg_accounts_after_delete`;
DROP TRIGGER IF EXISTS `trg_batches_after_insert`;
DROP TRIGGER IF EXISTS `trg_batches_after_update`;
DROP TRIGGER IF EXISTS `trg_batches_after_delete`;
DROP TRIGGER IF EXISTS `trg_contracts_after_insert`;
DROP TRIGGER IF EXISTS `trg_contracts_after_update`;
DROP TRIGGER IF EXISTS `trg_contracts_after_delete`;
DROP TRIGGER IF EXISTS `trg_departments_after_insert`;
DROP TRIGGER IF EXISTS `trg_departments_after_update`;
DROP TRIGGER IF EXISTS `trg_departments_after_delete`;
DROP TRIGGER IF EXISTS `trg_position_after_insert`;
DROP TRIGGER IF EXISTS `trg_position_after_update`;
DROP TRIGGER IF EXISTS `trg_position_after_delete`;
DROP TRIGGER IF EXISTS `trg_employees_after_insert`;
DROP TRIGGER IF EXISTS `trg_employees_after_update`;
DROP TRIGGER IF EXISTS `trg_employees_after_delete`;
DROP TRIGGER IF EXISTS `trg_export_slips_after_insert`;
DROP TRIGGER IF EXISTS `trg_export_slips_after_update`;
DROP TRIGGER IF EXISTS `trg_export_slips_after_delete`;
DROP TRIGGER IF EXISTS `trg_import_slips_after_insert`;
DROP TRIGGER IF EXISTS `trg_import_slips_after_update`;
DROP TRIGGER IF EXISTS `trg_import_slips_after_delete`;
DROP TRIGGER IF EXISTS `trg_medicines_after_insert`;
DROP TRIGGER IF EXISTS `trg_medicines_after_update`;
DROP TRIGGER IF EXISTS `trg_medicines_after_delete`;
DROP TRIGGER IF EXISTS `trg_slip_details_after_insert`;
DROP TRIGGER IF EXISTS `trg_slip_details_after_update`;
DROP TRIGGER IF EXISTS `trg_slip_details_after_delete`;
DROP TRIGGER IF EXISTS `trg_suppliers_after_insert`;
DROP TRIGGER IF EXISTS `trg_suppliers_after_update`;
DROP TRIGGER IF EXISTS `trg_suppliers_after_delete`;
DROP TRIGGER IF EXISTS `trg_termination_slips_after_insert`;
DROP TRIGGER IF EXISTS `trg_termination_slips_after_update`;
DROP TRIGGER IF EXISTS `trg_termination_slips_after_delete`;

DELIMITER //

CREATE TRIGGER `trg_accounts_after_insert` AFTER INSERT ON `accounts` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL AND NEW.id = 1 THEN
        SET v_owner = 'SYSTEM';
    ELSEIF @current_user_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid or missing user ID';
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_accounts` (`id`, `employee_id`, `username`, `password`, `last_login_time`, `permission_id`, `owner`, `action`, `logdate`)
    VALUES (NEW.`id`, NEW.`employee_id`, NEW.`username`, NULL, NEW.`last_login_time`, NEW.`permission_id`, v_owner, 'INS', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_accounts_after_update` AFTER UPDATE ON `accounts` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_accounts` (`id`, `employee_id`, `username`, `password`, `last_login_time`, `permission_id`, `owner`, `action`, `logdate`)
    VALUES (NEW.`id`, NEW.`employee_id`, NEW.`username`, NULL, NEW.`last_login_time`, NEW.`permission_id`, v_owner, 'UPD', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_accounts_after_delete` AFTER DELETE ON `accounts` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id = OLD.id THEN
        SET v_owner = OLD.username;
    ELSEIF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_accounts` (`id`, `employee_id`, `username`, `password`, `last_login_time`, `permission_id`, `owner`, `action`, `logdate`)
    VALUES (OLD.`id`, OLD.`employee_id`, OLD.`username`, NULL, OLD.`last_login_time`, OLD.`permission_id`, v_owner, 'DEL', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_batches_after_insert` AFTER INSERT ON `batches` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_batches` (`id`, `medicine_id`, `batch_number`, `manufacture_date`, `expiry_date`, `quantity`, `storage_location`, `owner`, `action`, `logdate`)
    VALUES (NEW.`id`, NEW.`medicine_id`, NEW.`batch_number`, NEW.`manufacture_date`, NEW.`expiry_date`, NEW.`quantity`, NEW.`storage_location`, v_owner, 'INS', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_batches_after_update` AFTER UPDATE ON `batches` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_batches` (`id`, `medicine_id`, `batch_number`, `manufacture_date`, `expiry_date`, `quantity`, `storage_location`, `owner`, `action`, `logdate`)
    VALUES (NEW.`id`, NEW.`medicine_id`, NEW.`batch_number`, NEW.`manufacture_date`, NEW.`expiry_date`, NEW.`quantity`, NEW.`storage_location`, v_owner, 'UPD', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_batches_after_delete` AFTER DELETE ON `batches` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_batches` (`id`, `medicine_id`, `batch_number`, `manufacture_date`, `expiry_date`, `quantity`, `storage_location`, `owner`, `action`, `logdate`)
    VALUES (OLD.`id`, OLD.`medicine_id`, OLD.`batch_number`, OLD.`manufacture_date`, OLD.`expiry_date`, OLD.`quantity`, OLD.`storage_location`, v_owner, 'DEL', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_contracts_after_insert` AFTER INSERT ON `contracts` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_contracts` (`id`, `supplier_id`, `medicine_id`, `unit_price`, `effective_date`, `status`, `total_value`, `owner`, `action`, `logdate`)
    VALUES (NEW.`id`, NEW.`supplier_id`, NEW.`medicine_id`, NEW.`unit_price`, NEW.`effective_date`, NEW.`status`, NEW.`total_value`, v_owner, 'INS', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_contracts_after_update` AFTER UPDATE ON `contracts` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_contracts` (`id`, `supplier_id`, `medicine_id`, `unit_price`, `effective_date`, `status`, `total_value`, `owner`, `action`, `logdate`)
    VALUES (NEW.`id`, NEW.`supplier_id`, NEW.`medicine_id`, NEW.`unit_price`, NEW.`effective_date`, NEW.`status`, NEW.`total_value`, v_owner, 'UPD', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_contracts_after_delete` AFTER DELETE ON `contracts` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_contracts` (`id`, `supplier_id`, `medicine_id`, `unit_price`, `effective_date`, `status`, `total_value`, `owner`, `action`, `logdate`)
    VALUES (OLD.`id`, OLD.`supplier_id`, OLD.`medicine_id`, OLD.`unit_price`, OLD.`effective_date`, OLD.`status`, OLD.`total_value`, v_owner, 'DEL', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_departments_after_insert` AFTER INSERT ON `departments` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_departments` (`id`, `name`, `phone`, `deputy_head_name`, `owner`, `action`, `logdate`)
    VALUES (NEW.`id`, NEW.`name`, NEW.`phone`, NEW.`deputy_head_name`, v_owner, 'INS', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_departments_after_update` AFTER UPDATE ON `departments` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_departments` (`id`, `name`, `phone`, `deputy_head_name`, `owner`, `action`, `logdate`)
    VALUES (NEW.`id`, NEW.`name`, NEW.`phone`, NEW.`deputy_head_name`, v_owner, 'UPD', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_departments_after_delete` AFTER DELETE ON `departments` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_departments` (`id`, `name`, `phone`, `deputy_head_name`, `owner`, `action`, `logdate`)
    VALUES (OLD.`id`, OLD.`name`, OLD.`phone`, OLD.`deputy_head_name`, v_owner, 'DEL', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_position_after_insert` AFTER INSERT ON `position` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_position` (`position_id`, `position_code`, `full_position_name`, `owner`, `action`, `logdate`)
    VALUES (NEW.`position_id`, NEW.`position_code`, NEW.`full_position_name`, v_owner, 'INS', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_position_after_update` AFTER UPDATE ON `position` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_position` (`position_id`, `position_code`, `full_position_name`, `owner`, `action`, `logdate`)
    VALUES (NEW.`position_id`, NEW.`position_code`, NEW.`full_position_name`, v_owner, 'UPD', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_position_after_delete` AFTER DELETE ON `position` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_position` (`position_id`, `position_code`, `full_position_name`, `owner`, `action`, `logdate`)
    VALUES (OLD.`position_id`, OLD.`position_code`, OLD.`full_position_name`, v_owner, 'DEL', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_employees_after_insert` AFTER INSERT ON `employees` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_employees` (`id`, `full_name`, `date_of_birth`, `gender`, `address`, `phone`, `email`, `position_id`, `owner`, `action`, `logdate`)
    VALUES (NEW.`id`, NEW.`full_name`, NEW.`date_of_birth`, NEW.`gender`, NEW.`address`, NEW.`phone`, NEW.`email`, NEW.`position_id`, v_owner, 'INS', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_employees_after_update` AFTER UPDATE ON `employees` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_employees` (`id`, `full_name`, `date_of_birth`, `gender`, `address`, `phone`, `email`, `position_id`, `owner`, `action`, `logdate`)
    VALUES (NEW.`id`, NEW.`full_name`, NEW.`date_of_birth`, NEW.`gender`, NEW.`address`, NEW.`phone`, NEW.`email`, NEW.`position_id`, v_owner, 'UPD', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_employees_after_delete` AFTER DELETE ON `employees` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_employees` (`id`, `full_name`, `date_of_birth`, `gender`, `address`, `phone`, `email`, `position_id`, `owner`, `action`, `logdate`)
    VALUES (OLD.`id`, OLD.`full_name`, OLD.`date_of_birth`, OLD.`gender`, OLD.`address`, OLD.`phone`, OLD.`email`, OLD.`position_id`, v_owner, 'DEL', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_export_slips_after_insert` AFTER INSERT ON `export_slips` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_export_slips` (`id`, `employee_account_id`, `manager_account_id`, `department_id`, `created_at`, `export_date`, `note`, `total_amount`, `status`, `updated_at`, `owner`, `action`, `logdate`)
    VALUES (NEW.`id`, NEW.`employee_account_id`, NEW.`manager_account_id`, NEW.`department_id`, NEW.`created_at`, NEW.`export_date`, NEW.`note`, NEW.`total_amount`, NEW.`status`, NEW.`updated_at`, v_owner, 'INS', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_export_slips_after_update` AFTER UPDATE ON `export_slips` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_export_slips` (`id`, `employee_account_id`, `manager_account_id`, `department_id`, `created_at`, `export_date`, `note`, `total_amount`, `status`, `updated_at`, `owner`, `action`, `logdate`)
    VALUES (NEW.`id`, NEW.`employee_account_id`, NEW.`manager_account_id`, NEW.`department_id`, NEW.`created_at`, NEW.`export_date`, NEW.`note`, NEW.`total_amount`, NEW.`status`, NEW.`updated_at`, v_owner, 'UPD', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_export_slips_after_delete` AFTER DELETE ON `export_slips` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_export_slips` (`id`, `employee_account_id`, `manager_account_id`, `department_id`, `created_at`, `export_date`, `note`, `total_amount`, `status`, `updated_at`, `owner`, `action`, `logdate`)
    VALUES (OLD.`id`, OLD.`employee_account_id`, OLD.`manager_account_id`, OLD.`department_id`, OLD.`created_at`, OLD.`export_date`, OLD.`note`, OLD.`total_amount`, OLD.`status`, OLD.`updated_at`, v_owner, 'DEL', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_import_slips_after_insert` AFTER INSERT ON `import_slips` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_import_slips` (`id`, `employee_account_id`, `manager_account_id`, `supplier_id`, `contract_id`, `created_at`, `import_date`, `note`, `total_amount`, `status`, `updated_at`, `owner`, `action`, `logdate`)
    VALUES (NEW.`id`, NEW.`employee_account_id`, NEW.`manager_account_id`, NEW.`supplier_id`, NEW.`contract_id`, NEW.`created_at`, NEW.`import_date`, NEW.`note`, NEW.`total_amount`, NEW.`status`, NEW.`updated_at`, v_owner, 'INS', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_import_slips_after_update` AFTER UPDATE ON `import_slips` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_import_slips` (`id`, `employee_account_id`, `manager_account_id`, `supplier_id`, `contract_id`, `created_at`, `import_date`, `note`, `total_amount`, `status`, `updated_at`, `owner`, `action`, `logdate`)
    VALUES (NEW.`id`, NEW.`employee_account_id`, NEW.`manager_account_id`, NEW.`supplier_id`, NEW.`contract_id`, NEW.`created_at`, NEW.`import_date`, NEW.`note`, NEW.`total_amount`, NEW.`status`, NEW.`updated_at`, v_owner, 'UPD', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_import_slips_after_delete` AFTER DELETE ON `import_slips` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_import_slips` (`id`, `employee_account_id`, `manager_account_id`, `supplier_id`, `contract_id`, `created_at`, `import_date`, `note`, `total_amount`, `status`, `updated_at`, `owner`, `action`, `logdate`)
    VALUES (OLD.`id`, OLD.`employee_account_id`, OLD.`manager_account_id`, OLD.`supplier_id`, OLD.`contract_id`, OLD.`created_at`, OLD.`import_date`, OLD.`note`, OLD.`total_amount`, OLD.`status`, OLD.`updated_at`, v_owner, 'DEL', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_medicines_after_insert` AFTER INSERT ON `medicines` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_medicines` (`id`, `name`, `active_ingredient`, `strength`, `unit`, `dosage_form`, `indication`, `contraindication`, `import_price`, `sale_price`, `owner`, `action`, `logdate`)
    VALUES (NEW.`id`, NEW.`name`, NEW.`active_ingredient`, NEW.`strength`, NEW.`unit`, NEW.`dosage_form`, NEW.`indication`, NEW.`contraindication`, NEW.`import_price`, NEW.`sale_price`, v_owner, 'INS', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_medicines_after_update` AFTER UPDATE ON `medicines` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_medicines` (`id`, `name`, `active_ingredient`, `strength`, `unit`, `dosage_form`, `indication`, `contraindication`, `import_price`, `sale_price`, `owner`, `action`, `logdate`)
    VALUES (NEW.`id`, NEW.`name`, NEW.`active_ingredient`, NEW.`strength`, NEW.`unit`, NEW.`dosage_form`, NEW.`indication`, NEW.`contraindication`, NEW.`import_price`, NEW.`sale_price`, v_owner, 'UPD', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_medicines_after_delete` AFTER DELETE ON `medicines` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_medicines` (`id`, `name`, `active_ingredient`, `strength`, `unit`, `dosage_form`, `indication`, `contraindication`, `import_price`, `sale_price`, `owner`, `action`, `logdate`)
    VALUES (OLD.`id`, OLD.`name`, OLD.`active_ingredient`, OLD.`strength`, OLD.`unit`, OLD.`dosage_form`, OLD.`indication`, OLD.`contraindication`, OLD.`import_price`, OLD.`sale_price`, v_owner, 'DEL', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_slip_details_after_insert` AFTER INSERT ON `slip_details` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_slip_details` (`id`, `import_slip_id`, `export_slip_id`, `destruction_slip_id`, `medicine_id`, `batch_id`, `quantity`, `total_amount`, `owner`, `action`, `logdate`)
    VALUES (NEW.`id`, NEW.`import_slip_id`, NEW.`export_slip_id`, NEW.`destruction_slip_id`, NEW.`medicine_id`, NEW.`batch_id`, NEW.`quantity`, NEW.`total_amount`, v_owner, 'INS', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_slip_details_after_update` AFTER UPDATE ON `slip_details` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_slip_details` (`id`, `import_slip_id`, `export_slip_id`, `destruction_slip_id`, `medicine_id`, `batch_id`, `quantity`, `total_amount`, `owner`, `action`, `logdate`)
    VALUES (NEW.`id`, NEW.`import_slip_id`, NEW.`export_slip_id`, NEW.`destruction_slip_id`, NEW.`medicine_id`, NEW.`batch_id`, NEW.`quantity`, NEW.`total_amount`, v_owner, 'UPD', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_slip_details_after_delete` AFTER DELETE ON `slip_details` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_slip_details` (`id`, `import_slip_id`, `export_slip_id`, `destruction_slip_id`, `medicine_id`, `batch_id`, `quantity`, `total_amount`, `owner`, `action`, `logdate`)
    VALUES (OLD.`id`, OLD.`import_slip_id`, OLD.`export_slip_id`, OLD.`destruction_slip_id`, OLD.`medicine_id`, OLD.`batch_id`, OLD.`quantity`, OLD.`total_amount`, v_owner, 'DEL', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_suppliers_after_insert` AFTER INSERT ON `suppliers` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_suppliers` (`id`, `name`, `tax_code`, `phone`, `owner`, `action`, `logdate`)
    VALUES (NEW.`id`, NEW.`name`, NEW.`tax_code`, NEW.`phone`, v_owner, 'INS', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_suppliers_after_update` AFTER UPDATE ON `suppliers` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_suppliers` (`id`, `name`, `tax_code`, `phone`, `owner`, `action`, `logdate`)
    VALUES (NEW.`id`, NEW.`name`, NEW.`tax_code`, NEW.`phone`, v_owner, 'UPD', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_suppliers_after_delete` AFTER DELETE ON `suppliers` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_suppliers` (`id`, `name`, `tax_code`, `phone`, `owner`, `action`, `logdate`)
    VALUES (OLD.`id`, OLD.`name`, OLD.`tax_code`, OLD.`phone`, v_owner, 'DEL', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_termination_slips_after_insert` AFTER INSERT ON `termination_slips` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_termination_slips` (`id`, `employee_account_id`, `manager_account_id`, `department_id`, `created_at`, `termination_date`, `note`, `total_amount`, `status`, `updated_at`, `owner`, `action`, `logdate`)
    VALUES (NEW.`id`, NEW.`employee_account_id`, NEW.`manager_account_id`, NEW.`department_id`, NEW.`created_at`, NEW.`termination_date`, NEW.`note`, NEW.`total_amount`, NEW.`status`, NEW.`updated_at`, v_owner, 'INS', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_termination_slips_after_update` AFTER UPDATE ON `termination_slips` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_termination_slips` (`id`, `employee_account_id`, `manager_account_id`, `department_id`, `created_at`, `termination_date`, `note`, `total_amount`, `status`, `updated_at`, `owner`, `action`, `logdate`)
    VALUES (NEW.`id`, NEW.`employee_account_id`, NEW.`manager_account_id`, NEW.`department_id`, NEW.`created_at`, NEW.`termination_date`, NEW.`note`, NEW.`total_amount`, NEW.`status`, NEW.`updated_at`, v_owner, 'UPD', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER `trg_termination_slips_after_delete` AFTER DELETE ON `termination_slips` FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner FROM accounts WHERE id = @current_user_id;
        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;
    INSERT INTO `log_termination_slips` (`id`, `employee_account_id`, `manager_account_id`, `department_id`, `created_at`, `termination_date`, `note`, `total_amount`, `status`, `updated_at`, `owner`, `action`, `logdate`)
    VALUES (OLD.`id`, OLD.`employee_account_id`, OLD.`manager_account_id`, OLD.`department_id`, OLD.`created_at`, OLD.`termination_date`, OLD.`note`, OLD.`total_amount`, OLD.`status`, OLD.`updated_at`, v_owner, 'DEL', CURRENT_TIMESTAMP);
END //
CREATE TRIGGER trg_contracts_before_update
BEFORE UPDATE ON contracts FOR EACH ROW
BEGIN
    DECLARE v_mismatch_count INT DEFAULT 0;

    SELECT COUNT(*) INTO v_mismatch_count
    FROM import_slips i
    LEFT JOIN slip_details d ON d.import_slip_id = i.id
    WHERE i.contract_id = OLD.id
      AND (
          i.supplier_id <> NEW.supplier_id
          OR (d.id IS NOT NULL AND d.medicine_id <> NEW.medicine_id)
      );

    IF v_mismatch_count > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Contract supplier or medicine is used by import details';
    END IF;
END //
CREATE TRIGGER trg_import_slips_before_insert
BEFORE INSERT ON import_slips FOR EACH ROW
BEGIN
    DECLARE v_matches INT DEFAULT 0;

    SELECT COUNT(*) INTO v_matches
    FROM contracts
    WHERE id = NEW.contract_id AND supplier_id = NEW.supplier_id;

    IF v_matches = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Import contract must belong to the selected supplier';
    END IF;
END //
CREATE TRIGGER trg_import_slips_before_update
BEFORE UPDATE ON import_slips FOR EACH ROW
BEGIN
    DECLARE v_mismatch_count INT DEFAULT 0;
    DECLARE v_contract_matches INT DEFAULT 0;

    SELECT COUNT(*) INTO v_contract_matches
    FROM contracts
    WHERE id = NEW.contract_id AND supplier_id = NEW.supplier_id;

    IF v_contract_matches = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Import contract must belong to the selected supplier';
    END IF;

    SELECT COUNT(*) INTO v_mismatch_count
    FROM slip_details d
    JOIN contracts c ON c.id = d.contract_id
    WHERE d.import_slip_id = OLD.id
      AND (d.contract_id <> NEW.contract_id OR c.supplier_id <> NEW.supplier_id);

    IF v_mismatch_count > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Import slip contract cannot change while details use another contract';
    END IF;
END //
CREATE TRIGGER trg_slip_details_before_insert
BEFORE INSERT ON slip_details FOR EACH ROW
BEGIN
    DECLARE v_status INT DEFAULT NULL;
    DECLARE v_matches INT DEFAULT 0;

    IF ((NEW.import_slip_id IS NOT NULL) +
        (NEW.export_slip_id IS NOT NULL) +
        (NEW.destruction_slip_id IS NOT NULL)) <> 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Exactly one slip ID must be provided';
    END IF;

    SELECT COUNT(*) INTO v_matches
    FROM batches
    WHERE id = NEW.batch_id AND medicine_id = NEW.medicine_id;
    IF v_matches = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Batch must belong to the selected medicine';
    END IF;

    IF NEW.import_slip_id IS NOT NULL THEN
        IF NEW.contract_id IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Import details require a contract';
        END IF;
        SELECT status INTO v_status FROM import_slips
        WHERE id = NEW.import_slip_id FOR UPDATE;
        IF v_status IS NULL OR v_status <> 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Details can only be added to draft slips';
        END IF;
        SELECT COUNT(*) INTO v_matches
        FROM contracts c
        JOIN import_slips i ON i.id = NEW.import_slip_id
        WHERE c.id = NEW.contract_id
          AND c.id = i.contract_id
          AND c.supplier_id = i.supplier_id
          AND c.medicine_id = NEW.medicine_id;
        IF v_matches = 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Contract supplier and medicine must match the import detail';
        END IF;
    ELSE
        IF NEW.contract_id IS NOT NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Only import details can reference a contract';
        END IF;
        IF NEW.export_slip_id IS NOT NULL THEN
            SELECT status INTO v_status FROM export_slips
            WHERE id = NEW.export_slip_id FOR UPDATE;
        ELSE
            SELECT status INTO v_status FROM termination_slips
            WHERE id = NEW.destruction_slip_id FOR UPDATE;
        END IF;
        IF v_status IS NULL OR v_status <> 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Details can only be added to draft slips';
        END IF;
    END IF;
END //
CREATE TRIGGER trg_slip_details_before_update
BEFORE UPDATE ON slip_details FOR EACH ROW
BEGIN
    DECLARE v_status INT DEFAULT NULL;
    DECLARE v_matches INT DEFAULT 0;

    IF NOT (NEW.import_slip_id <=> OLD.import_slip_id)
       OR NOT (NEW.export_slip_id <=> OLD.export_slip_id)
       OR NOT (NEW.destruction_slip_id <=> OLD.destruction_slip_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A slip detail cannot be moved to another parent';
    END IF;

    SELECT COUNT(*) INTO v_matches
    FROM batches
    WHERE id = NEW.batch_id AND medicine_id = NEW.medicine_id;
    IF v_matches = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Batch must belong to the selected medicine';
    END IF;

    IF NEW.import_slip_id IS NOT NULL THEN
        IF NEW.contract_id IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Import details require a contract';
        END IF;
        SELECT status INTO v_status FROM import_slips
        WHERE id = NEW.import_slip_id FOR UPDATE;
        IF v_status IS NULL OR v_status <> 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Details can only be modified on draft slips';
        END IF;
        SELECT COUNT(*) INTO v_matches
        FROM contracts c
        JOIN import_slips i ON i.id = NEW.import_slip_id
        WHERE c.id = NEW.contract_id
          AND c.id = i.contract_id
          AND c.supplier_id = i.supplier_id
          AND c.medicine_id = NEW.medicine_id;
        IF v_matches = 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Contract supplier and medicine must match the import detail';
        END IF;
    ELSE
        IF NEW.contract_id IS NOT NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Only import details can reference a contract';
        END IF;
        IF NEW.export_slip_id IS NOT NULL THEN
            SELECT status INTO v_status FROM export_slips
            WHERE id = NEW.export_slip_id FOR UPDATE;
        ELSEIF NEW.destruction_slip_id IS NOT NULL THEN
            SELECT status INTO v_status FROM termination_slips
            WHERE id = NEW.destruction_slip_id FOR UPDATE;
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Exactly one slip ID must be provided';
        END IF;
        IF v_status IS NULL OR v_status <> 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Details can only be modified on draft slips';
        END IF;
    END IF;
END //
CREATE TRIGGER trg_slip_details_before_delete
BEFORE DELETE ON slip_details FOR EACH ROW
BEGIN
    DECLARE v_status INT DEFAULT NULL;

    IF OLD.import_slip_id IS NOT NULL THEN
        SELECT status INTO v_status FROM import_slips
        WHERE id = OLD.import_slip_id FOR UPDATE;
    ELSEIF OLD.export_slip_id IS NOT NULL THEN
        SELECT status INTO v_status FROM export_slips
        WHERE id = OLD.export_slip_id FOR UPDATE;
    ELSEIF OLD.destruction_slip_id IS NOT NULL THEN
        SELECT status INTO v_status FROM termination_slips
        WHERE id = OLD.destruction_slip_id FOR UPDATE;
    ELSE
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Exactly one slip ID must be provided';
    END IF;

    IF v_status IS NULL OR v_status <> 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Details can only be deleted from draft slips';
    END IF;
END //
DELIMITER ;

SET @current_user_id = NULL;
INSERT INTO `position` (`position_code`, `full_position_name`) VALUES
    ('AD', 'Quản trị viên'),
    ('MG', 'Trưởng phòng'),
    ('SE', 'Nhân viên kho'),
    ('CM', 'Quản lý hợp đồng');

INSERT IGNORE INTO `role_permissions` (`role_id`, `feature_key`, `action_key`, `allowed`)
SELECT p.position_id, f.feature_key, a.action_key,
       CASE
         WHEN p.position_code IN ('AD', 'MG') THEN 1
         WHEN p.position_code = 'SE'
           AND f.feature_key IN ('import_slips', 'export_slips', 'termination_slips')
           AND a.action_key IN ('view', 'create', 'edit', 'delete', 'approve_confirm') THEN 1
         WHEN p.position_code = 'SE'
           AND f.feature_key NOT IN ('role_permissions', 'accounts')
           AND a.action_key = 'view' THEN 1
         WHEN p.position_code = 'CM'
           AND f.feature_key IN ('contracts', 'import_slips')
           AND a.action_key IN ('view', 'create', 'edit', 'delete', 'approve_confirm') THEN 1
         ELSE 0
       END
FROM `position` p
JOIN (
  SELECT 'dashboard' AS feature_key UNION ALL SELECT 'employees'
  UNION ALL SELECT 'accounts' UNION ALL SELECT 'medicines'
  UNION ALL SELECT 'suppliers' UNION ALL SELECT 'batches'
  UNION ALL SELECT 'departments' UNION ALL SELECT 'import_slips'
  UNION ALL SELECT 'export_slips' UNION ALL SELECT 'termination_slips'
  UNION ALL SELECT 'contracts' UNION ALL SELECT 'role_permissions'
) f
JOIN (
  SELECT 'view' AS action_key UNION ALL SELECT 'create'
  UNION ALL SELECT 'edit' UNION ALL SELECT 'delete'
  UNION ALL SELECT 'approve_confirm'
) a
WHERE p.position_code IN ('AD', 'MG', 'SE', 'CM');
SET @current_user_id = NULL;

DELIMITER $$
-- Stored procedures

CREATE PROCEDURE `CREATE_ACCOUNT`(
    IN p_employee_id INT,
    IN p_username VARCHAR(20),
    IN p_password VARCHAR(200),
    IN p_logged_in_user_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

    -- Store the ID of the user performing this operation
    SET @current_user_id = p_logged_in_user_id;

    -- Create the account
    INSERT INTO ACCOUNTS (
        employee_id,
        username,
        password
    )
    VALUES (
        p_employee_id,
        p_username,
        p_password
    );

    -- Clear the session variable
    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `CREATE_BATCH`(
    IN p_medicine_id INT,
    IN p_batch_number INT,
    IN p_manufacture_date DATETIME,
    IN p_expiry_date DATETIME,
    IN p_quantity INT,
    IN p_storage_location VARCHAR(10),
    IN p_logged_in_user_id INT
)
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

SET @current_user_id = p_logged_in_user_id;

    INSERT INTO batches (
        medicine_id, batch_number, manufacture_date,
        expiry_date, quantity, storage_location
    )
    VALUES (
        p_medicine_id, p_batch_number, p_manufacture_date,
        p_expiry_date, p_quantity, p_storage_location
    );

    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `CREATE_CONTRACT`(
    IN p_supplier_id INT,
    IN p_medicine_id INT,
    IN p_unit_price INT,
    IN p_effective_date DATETIME,
    IN p_status INT,
    IN p_total_value INT,
    IN p_logged_in_user_id INT
)
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

SET @current_user_id = p_logged_in_user_id;

    INSERT INTO contracts (
        supplier_id, medicine_id, unit_price,
        effective_date, status, total_value
    )
    VALUES (
        p_supplier_id, p_medicine_id, p_unit_price,
        p_effective_date, p_status, p_total_value
    );

    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `CREATE_DEPARTMENT`(
    IN p_name VARCHAR(30),
    IN p_phone VARCHAR(20),
    IN p_deputy_head_name VARCHAR(30),
    IN p_logged_in_user_id INT
)
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

SET @current_user_id = p_logged_in_user_id;

    INSERT INTO departments (
        name, phone, deputy_head_name
    )
    VALUES (
        p_name, p_phone, p_deputy_head_name
    );

    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `CREATE_EMPLOYEE`(
    IN p_full_name VARCHAR(30),
    IN p_date_of_birth DATETIME,
    IN p_gender INT,
    IN p_address VARCHAR(100),
    IN p_phone VARCHAR(20),
    IN p_email VARCHAR(50),
    IN p_position_id INT,
    IN p_logged_in_user_id INT
)
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

SET @current_user_id = p_logged_in_user_id;

    INSERT INTO employees (
        full_name, date_of_birth, gender,
        address, phone, email, position_id
    )
    VALUES (
        p_full_name, p_date_of_birth, p_gender,
        p_address, p_phone, p_email, p_position_id
    );

    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `CREATE_EXPORT_SLIP`(
    IN p_employee_account_id INT,
    IN p_manager_account_id INT,
    IN p_department_id INT,
    IN p_export_date DATETIME,
    IN p_note VARCHAR(100),
    IN p_total_amount INT,
    IN p_status INT,
    IN p_logged_in_user_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

    SET @current_user_id = p_logged_in_user_id;

    IF p_status IS NULL OR p_status <> 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'New export slips must start as drafts';
    END IF;

    INSERT INTO export_slips (
        employee_account_id, manager_account_id, department_id,
        created_at, export_date, note, total_amount, status, updated_at
    )
    VALUES (
        p_employee_account_id, p_manager_account_id, p_department_id,
        CURRENT_TIMESTAMP, p_export_date, p_note, p_total_amount, 0,
        CURRENT_TIMESTAMP
    );

    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `CREATE_IMPORT_SLIP`(
    IN p_employee_account_id INT,
    IN p_manager_account_id INT,
    IN p_supplier_id INT,
    IN p_contract_id INT,
    IN p_import_date DATETIME,
    IN p_note VARCHAR(100),
    IN p_total_amount INT,
    IN p_status INT,
    IN p_logged_in_user_id INT
)
BEGIN
    DECLARE v_contract_matches INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

    SET @current_user_id = p_logged_in_user_id;

    IF p_status IS NULL OR p_status <> 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'New import slips must start as drafts';
    END IF;

    SELECT COUNT(*) INTO v_contract_matches
    FROM contracts
    WHERE id = p_contract_id AND supplier_id = p_supplier_id;
    IF v_contract_matches = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Import contract must belong to the selected supplier';
    END IF;

    INSERT INTO import_slips (
        employee_account_id, manager_account_id, supplier_id, contract_id,
        created_at, import_date, note, total_amount, status, updated_at
    )
    VALUES (
        p_employee_account_id, p_manager_account_id, p_supplier_id, p_contract_id,
        CURRENT_TIMESTAMP, p_import_date, p_note, p_total_amount, 0,
        CURRENT_TIMESTAMP
    );

    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `CREATE_MEDICINE`(
    IN p_name VARCHAR(50),
    IN p_active_ingredient VARCHAR(30),
    IN p_strength INT,
    IN p_unit VARCHAR(10),
    IN p_dosage_form VARCHAR(100),
    IN p_indication VARCHAR(100),
    IN p_contraindication VARCHAR(100),
    IN p_import_price INT,
    IN p_sale_price INT,
    IN p_current_user_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

    SET @current_user_id = p_current_user_id;

    INSERT INTO medicines (
        name, active_ingredient, strength, unit,
        dosage_form, indication, contraindication,
        import_price, sale_price
    )
    VALUES (
        p_name, p_active_ingredient, p_strength, p_unit,
        p_dosage_form, p_indication, p_contraindication,
        p_import_price, p_sale_price
    );

    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `CREATE_SLIP_DETAIL`(
    IN p_import_slip_id INT,
    IN p_export_slip_id INT,
    IN p_destruction_slip_id INT,
    IN p_contract_id INT,
    IN p_medicine_id INT,
    IN p_batch_id INT,
    IN p_quantity INT,
    IN p_total_amount INT,
    IN p_logged_in_user_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

    SET @current_user_id = p_logged_in_user_id;

    INSERT INTO slip_details (
        import_slip_id, export_slip_id, destruction_slip_id,
        contract_id, medicine_id, batch_id, quantity, total_amount
    )
    VALUES (
        p_import_slip_id, p_export_slip_id, p_destruction_slip_id,
        p_contract_id, p_medicine_id, p_batch_id, p_quantity, p_total_amount
    );

    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `CREATE_SUPPLIER`(
    IN p_name VARCHAR(30),
    IN p_tax_code VARCHAR(15),
    IN p_phone VARCHAR(20),
    IN p_logged_in_user_id INT
)
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

SET @current_user_id = p_logged_in_user_id;

    INSERT INTO suppliers (
        name, tax_code, phone
    )
    VALUES (
        p_name, p_tax_code, p_phone
    );

    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `CREATE_TERMINATION_SLIP`(
    IN p_employee_account_id INT,
    IN p_manager_account_id INT,
    IN p_department_id INT,
    IN p_termination_date DATETIME,
    IN p_note VARCHAR(100),
    IN p_total_amount INT,
    IN p_status INT,
    IN p_logged_in_user_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

    SET @current_user_id = p_logged_in_user_id;

    IF p_status IS NULL OR p_status <> 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'New termination slips must start as drafts';
    END IF;

    INSERT INTO termination_slips (
        employee_account_id, manager_account_id, department_id,
        created_at, termination_date, note, total_amount, status, updated_at
    )
    VALUES (
        p_employee_account_id, p_manager_account_id, p_department_id,
        CURRENT_TIMESTAMP, p_termination_date, p_note, p_total_amount, 0,
        CURRENT_TIMESTAMP
    );

    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `DELETE_ACCOUNT`(
    IN p_account_id INT,
    IN p_logged_in_user_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

    -- Store the ID of the user performing this operation
    SET @current_user_id = p_logged_in_user_id;

    -- Update the account
    DELETE FROM ACCOUNTS
    WHERE id = p_account_id;

    -- Clear the session variable
    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `DELETE_BATCH`(
    IN p_id INT,
    IN p_logged_in_user_id INT
)
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

SET @current_user_id = p_logged_in_user_id;

    DELETE FROM batches
    WHERE id = p_id;

    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `DELETE_CONTRACT`(
    IN p_id INT,
    IN p_logged_in_user_id INT
)
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

SET @current_user_id = p_logged_in_user_id;

    DELETE FROM contracts
    WHERE id = p_id;

    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `DELETE_DEPARTMENT`(
    IN p_id INT,
    IN p_logged_in_user_id INT
)
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

SET @current_user_id = p_logged_in_user_id;

    DELETE FROM departments
    WHERE id = p_id;

    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `DELETE_EMPLOYEE`(
    IN p_id INT,
    IN p_logged_in_user_id INT
)
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

SET @current_user_id = p_logged_in_user_id;

    DELETE FROM employees
    WHERE id = p_id;

    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `DELETE_EXPORT_SLIP`(
    IN p_id INT,
    IN p_logged_in_user_id INT
)
BEGIN
    DECLARE v_current_status INT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SET @current_user_id = p_logged_in_user_id;

    SELECT status INTO v_current_status
    FROM export_slips
    WHERE id = p_id
    FOR UPDATE;

    IF v_current_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Export slip not found';
    END IF;
    IF v_current_status <> 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Confirmed export slips cannot be deleted';
    END IF;

    DELETE FROM slip_details WHERE export_slip_id = p_id;
    DELETE FROM export_slips WHERE id = p_id;

    COMMIT;
    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `DELETE_IMPORT_SLIP`(
    IN p_id INT,
    IN p_logged_in_user_id INT
)
BEGIN
    DECLARE v_current_status INT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SET @current_user_id = p_logged_in_user_id;

    SELECT status INTO v_current_status
    FROM import_slips
    WHERE id = p_id
    FOR UPDATE;

    IF v_current_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Import slip not found';
    END IF;
    IF v_current_status <> 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Confirmed import slips cannot be deleted';
    END IF;

    DELETE FROM slip_details WHERE import_slip_id = p_id;
    DELETE FROM import_slips WHERE id = p_id;

    COMMIT;
    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `DELETE_MEDICINE`(
    IN p_id INT,
    IN p_current_user_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

    SET @current_user_id = p_current_user_id;

    DELETE FROM medicines
    WHERE id = p_id;

    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `DELETE_SLIP_DETAIL`(
    IN p_id INT,
    IN p_logged_in_user_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

    SET @current_user_id = p_logged_in_user_id;

    DELETE FROM slip_details
    WHERE id = p_id;

    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `DELETE_SUPPLIER`(
    IN p_id INT,
    IN p_logged_in_user_id INT
)
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

SET @current_user_id = p_logged_in_user_id;

    DELETE FROM suppliers
    WHERE id = p_id;

    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `DELETE_TERMINATION_SLIP`(
    IN p_id INT,
    IN p_logged_in_user_id INT
)
BEGIN
    DECLARE v_current_status INT DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SET @current_user_id = p_logged_in_user_id;

    SELECT status INTO v_current_status
    FROM termination_slips
    WHERE id = p_id
    FOR UPDATE;

    IF v_current_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Termination slip not found';
    END IF;
    IF v_current_status <> 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Confirmed termination slips cannot be deleted';
    END IF;

    DELETE FROM slip_details WHERE destruction_slip_id = p_id;
    DELETE FROM termination_slips WHERE id = p_id;

    COMMIT;
    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `UPDATE_ACCOUNT`(
    IN p_account_id INT,
    IN p_employee_id INT,
    IN p_username VARCHAR(20),
    IN p_permission_id INT,
    IN p_password VARCHAR(200),
    IN p_logged_in_user_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

    -- Store the ID of the user performing this operation
    SET @current_user_id = p_logged_in_user_id;

    -- Update the account
    UPDATE ACCOUNTS
    SET
        employee_id = p_employee_id,
        username = p_username,
        permission_id = p_permission_id,
        password = COALESCE(p_password, password)
    WHERE id = p_account_id;

    -- Clear the session variable
    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `UPDATE_BATCH`(
    IN p_id INT,
    IN p_medicine_id INT,
    IN p_batch_number INT,
    IN p_manufacture_date DATETIME,
    IN p_expiry_date DATETIME,
    IN p_quantity INT,
    IN p_storage_location VARCHAR(10),
    IN p_logged_in_user_id INT
)
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

SET @current_user_id = p_logged_in_user_id;

    UPDATE batches
    SET
        medicine_id = p_medicine_id,
        batch_number = p_batch_number,
        manufacture_date = p_manufacture_date,
        expiry_date = p_expiry_date,
        quantity = p_quantity,
        storage_location = p_storage_location
    WHERE id = p_id;

    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `UPDATE_CONTRACT`(
    IN p_id INT,
    IN p_supplier_id INT,
    IN p_medicine_id INT,
    IN p_unit_price INT,
    IN p_effective_date DATETIME,
    IN p_status INT,
    IN p_total_value INT,
    IN p_logged_in_user_id INT
)
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

SET @current_user_id = p_logged_in_user_id;

    UPDATE contracts
    SET
        supplier_id = p_supplier_id,
        medicine_id = p_medicine_id,
        unit_price = p_unit_price,
        effective_date = p_effective_date,
        status = p_status,
        total_value = p_total_value
    WHERE id = p_id;

    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `UPDATE_DEPARTMENT`(
    IN p_id INT,
    IN p_name VARCHAR(30),
    IN p_phone VARCHAR(20),
    IN p_deputy_head_name VARCHAR(30),
    IN p_logged_in_user_id INT
)
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

SET @current_user_id = p_logged_in_user_id;

    UPDATE departments
    SET
        name = p_name,
        phone = p_phone,
        deputy_head_name = p_deputy_head_name
    WHERE id = p_id;

    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `UPDATE_EMPLOYEE`(
    IN p_id INT,
    IN p_full_name VARCHAR(30),
    IN p_date_of_birth DATETIME,
    IN p_gender INT,
    IN p_address VARCHAR(100),
    IN p_phone VARCHAR(20),
    IN p_email VARCHAR(50),
    IN p_position_id INT,
    IN p_logged_in_user_id INT
)
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

SET @current_user_id = p_logged_in_user_id;

    UPDATE employees
    SET
        full_name = p_full_name,
        date_of_birth = p_date_of_birth,
        gender = p_gender,
        address = p_address,
        phone = p_phone,
        email = p_email,
        position_id = p_position_id
    WHERE id = p_id;

    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `UPDATE_EXPORT_SLIP`(
    IN p_id INT,
    IN p_employee_account_id INT,
    IN p_manager_account_id INT,
    IN p_department_id INT,
    IN p_export_date DATETIME,
    IN p_note VARCHAR(100),
    IN p_total_amount INT,
    IN p_status INT,
    IN p_logged_in_user_id INT
)
BEGIN
    DECLARE v_current_status INT DEFAULT NULL;
    DECLARE v_detail_count INT DEFAULT 0;
    DECLARE v_batch_count INT DEFAULT 0;
    DECLARE v_shortage_count INT DEFAULT 0;
    DECLARE v_updated_batch_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SET @current_user_id = p_logged_in_user_id;

    SELECT status INTO v_current_status
    FROM export_slips
    WHERE id = p_id
    FOR UPDATE;

    IF v_current_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Export slip not found';
    END IF;
    IF v_current_status <> 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Confirmed export slips cannot be modified';
    END IF;
    IF p_status IS NULL OR p_status NOT IN (0, 1) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Export slip status must be draft or confirmed';
    END IF;

    IF p_status = 1 THEN
        SELECT COUNT(*) INTO v_detail_count
        FROM slip_details
        WHERE export_slip_id = p_id;

        IF v_detail_count = 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'An export slip needs details before confirmation';
        END IF;

        SELECT COUNT(*) INTO v_batch_count
        FROM (
            SELECT batch_id
            FROM slip_details
            WHERE export_slip_id = p_id
            GROUP BY batch_id
        ) detail_batches;

        SELECT COUNT(*) INTO v_shortage_count
        FROM (
            SELECT batch_id, SUM(quantity) AS total_quantity
            FROM slip_details
            WHERE export_slip_id = p_id
            GROUP BY batch_id
        ) required_stock
        JOIN batches b ON b.id = required_stock.batch_id
        WHERE b.quantity < required_stock.total_quantity;

        IF v_shortage_count > 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Insufficient batch quantity for export';
        END IF;

        UPDATE batches b
        JOIN (
            SELECT batch_id, SUM(quantity) AS total_quantity
            FROM slip_details
            WHERE export_slip_id = p_id
            GROUP BY batch_id
        ) d ON d.batch_id = b.id
        SET b.quantity = b.quantity - d.total_quantity
        WHERE b.quantity >= d.total_quantity;

        SET v_updated_batch_count = ROW_COUNT();
        IF v_updated_batch_count <> v_batch_count THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Insufficient batch quantity for export';
        END IF;
    END IF;

    UPDATE export_slips
    SET
        employee_account_id = p_employee_account_id,
        manager_account_id = p_manager_account_id,
        department_id = p_department_id,
        export_date = p_export_date,
        note = p_note,
        total_amount = p_total_amount,
        status = p_status,
        updated_at = CURRENT_TIMESTAMP
    WHERE id = p_id;

    COMMIT;
    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `UPDATE_IMPORT_SLIP`(
    IN p_id INT,
    IN p_employee_account_id INT,
    IN p_manager_account_id INT,
    IN p_supplier_id INT,
    IN p_contract_id INT,
    IN p_import_date DATETIME,
    IN p_note VARCHAR(100),
    IN p_total_amount INT,
    IN p_status INT,
    IN p_logged_in_user_id INT
)
BEGIN
    DECLARE v_current_status INT DEFAULT NULL;
    DECLARE v_detail_count INT DEFAULT 0;
    DECLARE v_mismatched_contracts INT DEFAULT 0;
    DECLARE v_contract_matches INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SET @current_user_id = p_logged_in_user_id;

    SELECT status INTO v_current_status
    FROM import_slips
    WHERE id = p_id
    FOR UPDATE;

    IF v_current_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Import slip not found';
    END IF;
    IF v_current_status <> 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Confirmed import slips cannot be modified';
    END IF;
    IF p_status IS NULL OR p_status NOT IN (0, 1) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Import slip status must be draft or confirmed';
    END IF;

    SELECT COUNT(*) INTO v_contract_matches
    FROM contracts
    WHERE id = p_contract_id AND supplier_id = p_supplier_id;
    IF v_contract_matches = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Import contract must belong to the selected supplier';
    END IF;

    SELECT COUNT(*) INTO v_mismatched_contracts
    FROM slip_details d
    JOIN contracts c ON c.id = d.contract_id
    WHERE d.import_slip_id = p_id
      AND (d.contract_id <> p_contract_id OR c.supplier_id <> p_supplier_id);

    IF v_mismatched_contracts > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Existing detail contracts do not match the supplier';
    END IF;

    IF p_status = 1 THEN
        SELECT COUNT(*) INTO v_detail_count
        FROM slip_details
        WHERE import_slip_id = p_id;

        IF v_detail_count = 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'An import slip needs details before confirmation';
        END IF;

        UPDATE batches b
        JOIN (
            SELECT batch_id, SUM(quantity) AS total_quantity
            FROM slip_details
            WHERE import_slip_id = p_id
            GROUP BY batch_id
        ) d ON d.batch_id = b.id
        SET b.quantity = b.quantity + d.total_quantity;
    END IF;

    UPDATE import_slips
    SET
        employee_account_id = p_employee_account_id,
        manager_account_id = p_manager_account_id,
        supplier_id = p_supplier_id,
        contract_id = p_contract_id,
        import_date = p_import_date,
        note = p_note,
        total_amount = p_total_amount,
        status = p_status,
        updated_at = CURRENT_TIMESTAMP
    WHERE id = p_id;

    COMMIT;
    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `UPDATE_MEDICINE`(
    IN p_id INT,
    IN p_name VARCHAR(50),
    IN p_active_ingredient VARCHAR(30),
    IN p_strength INT,
    IN p_unit VARCHAR(10),
    IN p_dosage_form VARCHAR(100),
    IN p_indication VARCHAR(100),
    IN p_contraindication VARCHAR(100),
    IN p_import_price INT,
    IN p_sale_price INT,
    IN p_current_user_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

    SET @current_user_id = p_current_user_id;

    UPDATE medicines
    SET
        name = p_name,
        active_ingredient = p_active_ingredient,
        strength = p_strength,
        unit = p_unit,
        dosage_form = p_dosage_form,
        indication = p_indication,
        contraindication = p_contraindication,
        import_price = p_import_price,
        sale_price = p_sale_price
    WHERE id = p_id;

    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `UPDATE_SLIP_DETAIL`(
    IN p_id INT,
    IN p_import_slip_id INT,
    IN p_export_slip_id INT,
    IN p_destruction_slip_id INT,
    IN p_contract_id INT,
    IN p_medicine_id INT,
    IN p_batch_id INT,
    IN p_quantity INT,
    IN p_total_amount INT,
    IN p_logged_in_user_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

    SET @current_user_id = p_logged_in_user_id;

    UPDATE slip_details
    SET
        import_slip_id = p_import_slip_id,
        export_slip_id = p_export_slip_id,
        destruction_slip_id = p_destruction_slip_id,
        contract_id = p_contract_id,
        medicine_id = p_medicine_id,
        batch_id = p_batch_id,
        quantity = p_quantity,
        total_amount = p_total_amount
    WHERE id = p_id;

    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `UPDATE_SUPPLIER`(
    IN p_id INT,
    IN p_name VARCHAR(30),
    IN p_tax_code VARCHAR(15),
    IN p_phone VARCHAR(20),
    IN p_logged_in_user_id INT
)
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

SET @current_user_id = p_logged_in_user_id;

    UPDATE suppliers
    SET
        name = p_name,
        tax_code = p_tax_code,
        phone = p_phone
    WHERE id = p_id;

    SET @current_user_id = NULL;
END$$

CREATE PROCEDURE `UPDATE_TERMINATION_SLIP`(
    IN p_id INT,
    IN p_employee_account_id INT,
    IN p_manager_account_id INT,
    IN p_department_id INT,
    IN p_termination_date DATETIME,
    IN p_note VARCHAR(100),
    IN p_total_amount INT,
    IN p_status INT,
    IN p_logged_in_user_id INT
)
BEGIN
    DECLARE v_current_status INT DEFAULT NULL;
    DECLARE v_detail_count INT DEFAULT 0;
    DECLARE v_batch_count INT DEFAULT 0;
    DECLARE v_shortage_count INT DEFAULT 0;
    DECLARE v_updated_batch_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SET @current_user_id = p_logged_in_user_id;

    SELECT status INTO v_current_status
    FROM termination_slips
    WHERE id = p_id
    FOR UPDATE;

    IF v_current_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Termination slip not found';
    END IF;
    IF v_current_status <> 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Confirmed termination slips cannot be modified';
    END IF;
    IF p_status IS NULL OR p_status NOT IN (0, 1) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Termination slip status must be draft or confirmed';
    END IF;

    IF p_status = 1 THEN
        SELECT COUNT(*) INTO v_detail_count
        FROM slip_details
        WHERE destruction_slip_id = p_id;

        IF v_detail_count = 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'A termination slip needs details before confirmation';
        END IF;

        SELECT COUNT(*) INTO v_batch_count
        FROM (
            SELECT batch_id
            FROM slip_details
            WHERE destruction_slip_id = p_id
            GROUP BY batch_id
        ) detail_batches;

        SELECT COUNT(*) INTO v_shortage_count
        FROM (
            SELECT batch_id, SUM(quantity) AS total_quantity
            FROM slip_details
            WHERE destruction_slip_id = p_id
            GROUP BY batch_id
        ) required_stock
        JOIN batches b ON b.id = required_stock.batch_id
        WHERE b.quantity < required_stock.total_quantity;

        IF v_shortage_count > 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Insufficient batch quantity for termination';
        END IF;

        UPDATE batches b
        JOIN (
            SELECT batch_id, SUM(quantity) AS total_quantity
            FROM slip_details
            WHERE destruction_slip_id = p_id
            GROUP BY batch_id
        ) d ON d.batch_id = b.id
        SET b.quantity = b.quantity - d.total_quantity
        WHERE b.quantity >= d.total_quantity;

        SET v_updated_batch_count = ROW_COUNT();
        IF v_updated_batch_count <> v_batch_count THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Insufficient batch quantity for termination';
        END IF;
    END IF;

    UPDATE termination_slips
    SET
        employee_account_id = p_employee_account_id,
        manager_account_id = p_manager_account_id,
        department_id = p_department_id,
        termination_date = p_termination_date,
        note = p_note,
        total_amount = p_total_amount,
        status = p_status,
        updated_at = CURRENT_TIMESTAMP
    WHERE id = p_id;

    COMMIT;
    SET @current_user_id = NULL;
END$$

DELIMITER ;
