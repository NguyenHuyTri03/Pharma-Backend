DELIMITER //

CREATE PROCEDURE CREATE_DEPARTMENT(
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
END //

CREATE PROCEDURE UPDATE_DEPARTMENT(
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
END //

CREATE PROCEDURE DELETE_DEPARTMENT(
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
END //

DELIMITER ;