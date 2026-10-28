START TRANSACTION;

ALTER TABLE `sites` ADD COLUMN `site_directory` varchar(250) NOT NULL DEFAULT '' AFTER `site_path`, ADD KEY `site_directory` (`site_directory`);

UPDATE `sites` SET `site_directory` = `site_path`;

UPDATE `settings` SET `data` = '2026092300' WHERE `settings`.`setting` = 'dbversion';

COMMIT;


/**** Revert DB *****
START TRANSACTION;

ALTER TABLE `sites` DROP COLUMN `site_directory`;

UPDATE `settings` SET `data` = '2026082300' WHERE `settings`.`setting` = 'dbversion';

COMMIT;
*/
