START TRANSACTION;

ALTER TABLE `workflow_steps`
ADD `stepType` enum('review','holding') NOT NULL DEFAULT 'review' AFTER `stepID`;

UPDATE `settings` SET `data` = '2026032300' WHERE `settings`.`setting` = 'dbversion';

COMMIT;


/**** Revert DB *****
START TRANSACTION;

ALTER TABLE `workflow_steps`
DROP `stepType`;

UPDATE `settings` SET `data` = '2026031200' WHERE `settings`.`setting` = 'dbversion';

COMMIT;
*/