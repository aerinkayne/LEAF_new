START TRANSACTION;

ALTER TABLE `indicators`
ADD COLUMN `lastUpdated` INT UNSIGNED NOT NULL DEFAULT (UNIX_TIMESTAMP()) AFTER `timeAdded`;

UPDATE `indicators` 
SET `lastUpdated` = UNIX_TIMESTAMP(`timeAdded`);

UPDATE `settings` SET `data` = '2026061800' WHERE `settings`.`setting` = 'dbversion';

COMMIT;


/**** Revert DB *****
START TRANSACTION;

ALTER TABLE `indicators`
DROP COLUMN `lastUpdated`;

UPDATE `settings` SET `data` = '2026052100' WHERE `settings`.`setting` = 'dbversion';

COMMIT;
*/