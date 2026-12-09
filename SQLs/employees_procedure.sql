DELIMITER //

CREATE PROCEDURE CREATE_EMPLOYEE(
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
END //

CREATE PROCEDURE UPDATE_EMPLOYEE(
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
END //

CREATE PROCEDURE DELETE_EMPLOYEE(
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
END //

DELIMITER ;