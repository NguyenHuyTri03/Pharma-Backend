DELIMITER //

CREATE PROCEDURE CREATE_CONTRACT(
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
END //

CREATE PROCEDURE UPDATE_CONTRACT(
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
END //

CREATE PROCEDURE DELETE_CONTRACT(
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
END //

DELIMITER ;