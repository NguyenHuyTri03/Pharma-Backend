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
