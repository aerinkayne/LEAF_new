START TRANSACTION;

INSERT INTO `groups` (`groupID`, `parentGroupID`, `name`, `groupDescription`)
VALUES (4, NULL, 'Privacy Officer', '')
ON DUPLICATE KEY UPDATE
    `parentGroupID` = NULL,
    `name` = 'Privacy Officer',
    `groupDescription` = '';

UPDATE `settings` SET `data` = '2026042100' WHERE `settings`.`setting` = 'dbversion';

COMMIT;


/**** Revert DB *****
START TRANSACTION;

DELETE FROM `groups`
WHERE `groupID` = 4;

UPDATE `settings` SET `data` = '2026041900' WHERE `settings`.`setting` = 'dbversion';

COMMIT;
*/
