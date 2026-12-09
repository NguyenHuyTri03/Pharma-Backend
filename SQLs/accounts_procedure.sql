-- Procedure to create user account
DELIMITER //

CREATE PROCEDURE CREATE_ACCOUNT(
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
END //


-- -----------------------------------------

CREATE PROCEDURE UPDATE_ACCOUNT(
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
END //


-- -----------------------------------------

CREATE PROCEDURE DELETE_ACCOUNT(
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
END //

DELIMITER ;