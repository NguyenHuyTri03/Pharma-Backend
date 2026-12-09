DELIMITER //

CREATE PROCEDURE CREATE_BATCH(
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
END //

CREATE PROCEDURE UPDATE_BATCH(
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
END //

CREATE PROCEDURE DELETE_BATCH(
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
END //

DELIMITER ;