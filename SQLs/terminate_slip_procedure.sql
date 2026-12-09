DROP PROCEDURE IF EXISTS CREATE_TERMINATION_SLIP;
DROP PROCEDURE IF EXISTS UPDATE_TERMINATION_SLIP;
DROP PROCEDURE IF EXISTS DELETE_TERMINATION_SLIP;

DELIMITER //

CREATE PROCEDURE CREATE_TERMINATION_SLIP(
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
END //

CREATE PROCEDURE UPDATE_TERMINATION_SLIP(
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
END //

CREATE PROCEDURE DELETE_TERMINATION_SLIP(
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
END //

DELIMITER ;
