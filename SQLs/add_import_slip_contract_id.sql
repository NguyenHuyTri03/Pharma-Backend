-- Run once against an existing pharmacy_management schema.
-- Before running, confirm every import slip uses exactly one detail contract:
-- SELECT i.id
-- FROM import_slips i
-- LEFT JOIN slip_details d ON d.import_slip_id = i.id
-- GROUP BY i.id
-- HAVING COUNT(DISTINCT d.contract_id) <> 1;
-- Resolve any returned rows before continuing. The NOT NULL alteration below
-- intentionally fails rather than assigning an ambiguous contract.

ALTER TABLE `import_slips`
    ADD COLUMN `contract_id` int DEFAULT NULL AFTER `supplier_id`;

UPDATE `import_slips` i
JOIN (
    SELECT `import_slip_id`, MIN(`contract_id`) AS `contract_id`
    FROM `slip_details`
    WHERE `contract_id` IS NOT NULL
    GROUP BY `import_slip_id`
    HAVING COUNT(DISTINCT `contract_id`) = 1
) d ON d.`import_slip_id` = i.`id`
SET i.`contract_id` = d.`contract_id`;

ALTER TABLE `import_slips`
    MODIFY COLUMN `contract_id` int NOT NULL,
    ADD KEY `fk_import_contract` (`contract_id`),
    ADD CONSTRAINT `fk_import_contract`
        FOREIGN KEY (`contract_id`) REFERENCES `contracts` (`id`)
        ON DELETE RESTRICT ON UPDATE CASCADE;

ALTER TABLE `log_import_slips`
    ADD COLUMN `contract_id` int DEFAULT NULL AFTER `supplier_id`;

-- After this migration, run import_slip_procedure.sql and then
-- audit_and_integrity_triggers.sql to replace the stored procedures and
-- triggers with versions that write and validate the new column.
