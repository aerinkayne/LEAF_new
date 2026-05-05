START TRANSACTION;

ALTER TABLE `action_history`
    ADD KEY `recordID_time` (`recordID`, `time`);

ALTER TABLE `notes`
    ADD KEY `recordID_timestamp` (`recordID`, `timestamp`);

ALTER TABLE `email_tracker`
    ADD KEY `recordID_timestamp` (`recordID`, `timestamp`);

UPDATE `settings` SET `data` = '2026050500' WHERE `settings`.`setting` = 'dbversion';

COMMIT;

/**** Revert DB *****
START TRANSACTION;

ALTER TABLE `action_history`
    DROP INDEX `recordID_time`;

ALTER TABLE `notes`
    DROP INDEX `recordID_timestamp`;

ALTER TABLE `email_tracker`
    DROP INDEX `recordID_timestamp`;

UPDATE `settings` SET `data` = '2026031200' WHERE `settings`.`setting` = 'dbversion';

COMMIT;
*/
