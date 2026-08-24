START TRANSACTION;

INSERT 
INTO `indicators` (
    `indicatorID`, 
    `name`, 
    `format`,  
    `parentID`, 
    `categoryID`, 
    `html`, 
    `htmlPrint`,
    `required`, 
    `sort`, 
    `timeAdded`, 
    `lastUpdated`, 
    `disabled`, 
    `is_sensitive`, 
    `trackChanges` 
    ) 
VALUES
(
    -9,	
    'Snapshot of Form Fields',	
    'textarea',	
    -2,	
    'leaf_secure',	
    '<script>$(function() { $(\".blockIndicator_-9\").hide(); });</script>',	
    '<script>$(function() { $(\"[id^=subIndicator_-9_], [id^=xhrIndicator_-9_]\").hide(); });</script>',		
    0,	
    3,	
    '2026-08-23 00:00:00',	
    1787492079,	
    0,	
    0,	
    1
    );

UPDATE `settings` SET `data` = '2026082300' WHERE `settings`.`setting` = 'dbversion';

COMMIT;


/**** Revert DB *****
START TRANSACTION;

DELETE FROM `indicators` WHERE ((`indicatorID` = '-9'));

UPDATE `settings` SET `data` = '2026070200' WHERE `settings`.`setting` = 'dbversion';

COMMIT;
*/
