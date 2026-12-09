DROP PROCEDURE IF EXISTS CREATE_SLIP_DETAIL;
DROP PROCEDURE IF EXISTS UPDATE_SLIP_DETAIL;
DROP PROCEDURE IF EXISTS DELETE_SLIP_DETAIL;

DELIMITER //

CREATE PROCEDURE CREATE_SLIP_DETAIL(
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
END //

CREATE PROCEDURE UPDATE_SLIP_DETAIL(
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
END //

CREATE PROCEDURE DELETE_SLIP_DETAIL(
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
END //

DELIMITER ;
