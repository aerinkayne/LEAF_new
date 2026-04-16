START TRANSACTION;

ALTER TABLE `workflow_steps`
ADD `stepType` enum('progress','holding') NOT NULL DEFAULT 'progress' AFTER `stepID`;

UPDATE `settings` SET `data` = '2026041600' WHERE `settings`.`setting` = 'dbversion';

COMMIT;


/**** Revert DB *****
START TRANSACTION;

ALTER TABLE `workflow_steps`
DROP `stepType`;

UPDATE `settings` SET `data` = '2026031200' WHERE `settings`.`setting` = 'dbversion';

COMMIT;
*/