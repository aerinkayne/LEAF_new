START TRANSACTION;

ALTER TABLE `sites` ADD COLUMN `redirects` JSON DEFAULT NULL;

UPDATE `settings` SET `data` = '2026092300' WHERE `settings`.`setting` = 'dbversion';

COMMIT;


/**** Revert DB *****
START TRANSACTION;

ALTER TABLE `indicators` DROP COLUMN `redirects`;

UPDATE `settings` SET `data` = '2026082300' WHERE `settings`.`setting` = 'dbversion';

COMMIT;
*/
