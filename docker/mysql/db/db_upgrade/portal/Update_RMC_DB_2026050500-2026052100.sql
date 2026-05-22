START TRANSACTION;

ALTER TABLE `categories`
ADD `allowRequestorCancel` enum('0','1') NOT NULL DEFAULT '0' AFTER `destructionAge`;

UPDATE `settings` SET `data` = '2026052100' WHERE `settings`.`setting` = 'dbversion';

COMMIT;


/**** Revert DB *****
START TRANSACTION;

ALTER TABLE `categories`
DROP `allowRequestorCancel`;

UPDATE `settings` SET `data` = '2026050500' WHERE `settings`.`setting` = 'dbversion';

COMMIT;
*/