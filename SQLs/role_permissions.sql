CREATE TABLE IF NOT EXISTS `role_permissions` (
  `role_id` int NOT NULL,
  `feature_key` varchar(50) NOT NULL,
  `action_key` varchar(30) NOT NULL,
  `allowed` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`role_id`, `feature_key`, `action_key`),
  CONSTRAINT `fk_role_permissions_position`
    FOREIGN KEY (`role_id`) REFERENCES `position` (`position_id`)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- The position audit triggers require a valid logged-in account for owner
-- resolution. On an empty account table, the trigger uses SYSTEM.
SET @current_user_id = (
  SELECT id
  FROM `accounts`
  ORDER BY id
  LIMIT 1
);

INSERT INTO `position` (`position_code`, `full_position_name`)
VALUES ('CM', 'Contract Manager')
ON DUPLICATE KEY UPDATE `full_position_name` = VALUES(`full_position_name`);

INSERT IGNORE INTO `role_permissions` (`role_id`, `feature_key`, `action_key`, `allowed`)
SELECT p.position_id, f.feature_key, a.action_key,
       CASE
         WHEN p.position_code IN ('AD', 'MG') THEN 1
         WHEN p.position_code = 'SE' AND f.feature_key IN (
           'import_slips', 'export_slips', 'termination_slips'
         ) AND a.action_key IN ('view', 'create', 'edit', 'delete', 'approve_confirm') THEN 1
         WHEN p.position_code = 'SE' AND f.feature_key NOT IN (
           'role_permissions', 'accounts'
         ) AND a.action_key = 'view' THEN 1
         WHEN p.position_code = 'CM'
           AND f.feature_key IN ('contracts', 'import_slips')
           AND a.action_key IN ('view', 'create', 'edit', 'delete', 'approve_confirm') THEN 1
         ELSE 0
       END
FROM `position` p
JOIN (
  SELECT 'dashboard' AS feature_key UNION ALL SELECT 'employees'
  UNION ALL SELECT 'accounts' UNION ALL SELECT 'medicines'
  UNION ALL SELECT 'suppliers' UNION ALL SELECT 'batches'
  UNION ALL SELECT 'departments' UNION ALL SELECT 'import_slips'
  UNION ALL SELECT 'export_slips' UNION ALL SELECT 'termination_slips'
  UNION ALL SELECT 'contracts' UNION ALL SELECT 'role_permissions'
) f
JOIN (
  SELECT 'view' AS action_key UNION ALL SELECT 'create'
  UNION ALL SELECT 'edit' UNION ALL SELECT 'delete'
  UNION ALL SELECT 'approve_confirm'
) a
WHERE p.position_code IN ('AD', 'MG', 'SE', 'CM');

SET @current_user_id = NULL;
