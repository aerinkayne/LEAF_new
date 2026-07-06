START TRANSACTION;

UPDATE `dependencies` SET `description` = 'Person Designated' WHERE `dependencyID` = '-1';
UPDATE `dependencies` SET `description` = 'Group Designated' WHERE `dependencyID` = '-3';

UPDATE `settings` SET `data` = '2026070200' WHERE `settings`.`setting` = 'dbversion';

COMMIT;


/**** Revert DB *****
START TRANSACTION;

UPDATE `dependencies` SET `description` = 'Person Designated by the Requestor' WHERE `dependencyID` = '-1';
UPDATE `dependencies` SET `description` = 'Group Designated by the Requestor' WHERE `dependencyID` = '-3';

UPDATE `settings` SET `data` = '2026061800' WHERE `settings`.`setting` = 'dbversion';

COMMIT;
*/
