DELIMITER //

CREATE PROCEDURE CREATE_SUPPLIER(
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
END //

CREATE PROCEDURE UPDATE_SUPPLIER(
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
END //

CREATE PROCEDURE DELETE_SUPPLIER(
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
END //

DELIMITER ;