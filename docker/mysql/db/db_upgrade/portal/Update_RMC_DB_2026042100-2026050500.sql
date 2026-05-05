START TRANSACTION;

ALTER TABLE `indicators`
ADD `sensitiveAddedTime` timestamp NULL DEFAULT NULL AFTER `is_sensitive`;

-- Backfill existing sensitive fields with their creation time as best approximation.
UPDATE `indicators`
SET `sensitiveAddedTime` = `timeAdded`
WHERE `is_sensitive` = 1;

UPDATE `settings` SET `data` = '2026050500' WHERE `settings`.`setting` = 'dbversion';

COMMIT;


/**** Revert DB *****
START TRANSACTION;

ALTER TABLE `indicators`
DROP `sensitiveAddedTime`;

UPDATE `settings` SET `data` = '2026042100' WHERE `settings`.`setting` = 'dbversion';

COMMIT;
*/
