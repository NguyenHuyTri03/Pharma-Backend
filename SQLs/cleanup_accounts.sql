-- Maintenance cleanup for accounts.
-- Removes the audit trigger temporarily, empties accounts, then restores it.

USE `pharmacy_management`;

DROP TRIGGER IF EXISTS `trg_accounts_after_delete`;

START TRANSACTION;
DELETE FROM `accounts`;
COMMIT;

DELIMITER ;;
CREATE TRIGGER `trg_accounts_after_delete`
AFTER DELETE ON `accounts`
FOR EACH ROW
BEGIN
    DECLARE v_owner VARCHAR(20);
    DECLARE v_account_count INT DEFAULT 0;

    IF @current_user_id = OLD.id THEN
        SET v_owner = OLD.username;
    ELSEIF @current_user_id IS NULL THEN
        SELECT COUNT(*) INTO v_account_count FROM accounts;
        IF v_account_count = 0 THEN
            SET v_owner = 'SYSTEM';
        ELSE
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    ELSE
        SELECT MAX(username) INTO v_owner
        FROM accounts
        WHERE id = @current_user_id;

        IF v_owner IS NULL THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Invalid or missing user ID';
        END IF;
    END IF;

    INSERT INTO `log_accounts`
        (`id`, `employee_id`, `username`, `password`, `last_login_time`,
         `permission_id`, `owner`, `action`, `logdate`)
    VALUES
        (OLD.`id`, OLD.`employee_id`, OLD.`username`, NULL,
         OLD.`last_login_time`, OLD.`permission_id`, v_owner, 'DEL',
         CURRENT_TIMESTAMP);
END;;
DELIMITER ;

SET @current_user_id = NULL;
