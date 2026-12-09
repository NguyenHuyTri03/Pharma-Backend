DROP PROCEDURE IF EXISTS CREATE_IMPORT_SLIP;
DROP PROCEDURE IF EXISTS UPDATE_IMPORT_SLIP;
DROP PROCEDURE IF EXISTS DELETE_IMPORT_SLIP;

DELIMITER //

CREATE PROCEDURE CREATE_IMPORT_SLIP(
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
END //

CREATE PROCEDURE UPDATE_IMPORT_SLIP(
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
END //

CREATE PROCEDURE DELETE_IMPORT_SLIP(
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
END //

DELIMITER ;
