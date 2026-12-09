DELIMITER //

CREATE PROCEDURE CREATE_MEDICINE(
    IN p_name VARCHAR(50),
    IN p_active_ingredient VARCHAR(30),
    IN p_strength INT,
    IN p_unit VARCHAR(10),
    IN p_dosage_form VARCHAR(100),
    IN p_indication VARCHAR(100),
    IN p_contraindication VARCHAR(100),
    IN p_import_price INT,
    IN p_sale_price INT,
    IN p_current_user_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

    SET @current_user_id = p_current_user_id;

    INSERT INTO medicines (
        name, active_ingredient, strength, unit,
        dosage_form, indication, contraindication,
        import_price, sale_price
    )
    VALUES (
        p_name, p_active_ingredient, p_strength, p_unit,
        p_dosage_form, p_indication, p_contraindication,
        p_import_price, p_sale_price
    );

    SET @current_user_id = NULL;
END //

CREATE PROCEDURE UPDATE_MEDICINE(
    IN p_id INT,
    IN p_name VARCHAR(50),
    IN p_active_ingredient VARCHAR(30),
    IN p_strength INT,
    IN p_unit VARCHAR(10),
    IN p_dosage_form VARCHAR(100),
    IN p_indication VARCHAR(100),
    IN p_contraindication VARCHAR(100),
    IN p_import_price INT,
    IN p_sale_price INT,
    IN p_current_user_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

    SET @current_user_id = p_current_user_id;

    UPDATE medicines
    SET
        name = p_name,
        active_ingredient = p_active_ingredient,
        strength = p_strength,
        unit = p_unit,
        dosage_form = p_dosage_form,
        indication = p_indication,
        contraindication = p_contraindication,
        import_price = p_import_price,
        sale_price = p_sale_price
    WHERE id = p_id;

    SET @current_user_id = NULL;
END //

CREATE PROCEDURE DELETE_MEDICINE(
    IN p_id INT,
    IN p_current_user_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET @current_user_id = NULL;
        RESIGNAL;
    END;

    SET @current_user_id = p_current_user_id;

    DELETE FROM medicines
    WHERE id = p_id;

    SET @current_user_id = NULL;
END //

DELIMITER ;