-- Maintenance cleanup for slip_details.
-- This bypasses only the before-delete trigger, then restores the trigger.
-- Use only when the table should be emptied.

USE `pharmacy_management`;

SET @cleanup_user_id = NULL;
SELECT id INTO @cleanup_user_id
FROM accounts
ORDER BY id
LIMIT 1;

SET @current_user_id = @cleanup_user_id;

DROP TRIGGER IF EXISTS `trg_slip_details_before_delete`;

START TRANSACTION;
DELETE FROM `slip_details`;
COMMIT;

DELIMITER ;;
CREATE TRIGGER `trg_slip_details_before_delete`
BEFORE DELETE ON `slip_details`
FOR EACH ROW
BEGIN
    DECLARE v_status INT DEFAULT NULL;

    IF OLD.import_slip_id IS NOT NULL THEN
        SELECT status INTO v_status
        FROM import_slips
        WHERE id = OLD.import_slip_id
        FOR UPDATE;
    ELSEIF OLD.export_slip_id IS NOT NULL THEN
        SELECT status INTO v_status
        FROM export_slips
        WHERE id = OLD.export_slip_id
        FOR UPDATE;
    ELSEIF OLD.destruction_slip_id IS NOT NULL THEN
        SELECT status INTO v_status
        FROM termination_slips
        WHERE id = OLD.destruction_slip_id
        FOR UPDATE;
    ELSE
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Exactly one slip ID must be provided';
    END IF;

    IF v_status IS NULL OR v_status <> 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Details can only be deleted from draft slips';
    END IF;
END;;
DELIMITER ;

SET @current_user_id = NULL;
