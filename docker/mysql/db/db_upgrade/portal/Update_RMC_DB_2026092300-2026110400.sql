START TRANSACTION;

ALTER TABLE `categories`
    ADD COLUMN `sorn` INT NULL DEFAULT NULL AFTER `needToKnow`;

UPDATE `settings` SET `data` = '2026110400' WHERE `settings`.`setting` = 'dbversion';

COMMIT;


/**** Revert DB *****
START TRANSACTION;

ALTER TABLE `categories`
    DROP COLUMN `sorn`;

UPDATE `settings` SET `data` = '2026092300' WHERE `settings`.`setting` = 'dbversion';

COMMIT;
*/
