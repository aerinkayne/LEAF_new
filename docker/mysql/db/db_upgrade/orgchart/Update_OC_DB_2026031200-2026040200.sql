START TRANSACTION;

UPDATE `groups`
SET `groupTitle` = 'Privacy Officer',
    `groupAbbreviation` = NULL,
    `phoneticGroupTitle` = 'PRFSFSR'
WHERE `groupID` = 4;

INSERT INTO `group_privileges` (`groupID`, `categoryID`, `UID`, `read`, `write`, `grant`)
VALUES (4, 'group', 4, 1, 1, 1) AS `new`
ON DUPLICATE KEY UPDATE
    `read` = `new`.`read`,
    `write` = `new`.`write`,
    `grant` = `new`.`grant`;

INSERT INTO `group_privileges` (`groupID`, `categoryID`, `UID`, `read`, `write`, `grant`)
VALUES (4, 'group', 2, 1, 0, 0) AS `new`
ON DUPLICATE KEY UPDATE
    `read` = `new`.`read`,
    `write` = `new`.`write`,
    `grant` = `new`.`grant`;

UPDATE `settings` SET `data` = '2026040200' WHERE `settings`.`setting` = 'dbversion';

COMMIT;

/**** Revert DB *****
START TRANSACTION;

UPDATE `groups`
SET `groupTitle` = 'System Reserved.2',
    `groupAbbreviation` = NULL,
    `phoneticGroupTitle` = 'SSTMRSRFT'
WHERE `groupID` = 4;

DELETE FROM `group_privileges`
WHERE `groupID` = 4
  AND (
    (`categoryID` = 'group' AND `UID` = 4)
    OR (`categoryID` = 'group' AND `UID` = 2)
  );

UPDATE `settings` SET `data` = '2026031200' WHERE `settings`.`setting` = 'dbversion';

COMMIT;
*/
