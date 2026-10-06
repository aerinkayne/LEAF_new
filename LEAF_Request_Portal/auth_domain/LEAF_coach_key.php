<?php
use App\Leaf\Logger\DataActionLogger;
use App\Leaf\Logger\Formatters\DataActions;
use App\Leaf\Logger\Formatters\LoggableTypes;
use App\Leaf\Logger\LogItem;
use App\Leaf\XSSHelpers;

// Give authorized national support teams local administrator access.
require_once '/var/www/html/app/libs/loaders/Leaf_autoloader.php';

ini_set('display_errors', 1);

// Restrict platform sites
if(strpos(ABSOLUTE_PORT_PATH, DOMAIN_PATH.'/platform') !== false) {
    echo 'Error: platform sites restricted';
    http_response_code(403);
    exit;
}

$db_national = new App\Leaf\Db(DIRECTORY_HOST, DIRECTORY_USER, DIRECTORY_PASS, DIRECTORY_DB);

$login->setBaseDir('../');
$login->loginUser();

$userID = $login->getUserID();

$vars = array(
    ':userName' => $userID,
    ':coachGroupID' => 17,
    ':nationalTeamGroupID' => 54,
);
$sql = 'SELECT `employee`.`empUID`, `relation_group_employee`.`groupID`
        FROM `employee`
        INNER JOIN `relation_group_employee` USING (`empUID`)
        WHERE `employee`.`userName` = :userName
        AND `relation_group_employee`.`groupID` IN
            (:coachGroupID, :nationalTeamGroupID)';

$memberships = $db_national->prepared_query($sql, $vars);

$nationalGroupIDs = array_map('intval', array_column($memberships, 'groupID'));

if (count($nationalGroupIDs) === 0) {
    echo 'No action taken';
    exit;
}

$auditDisplay = in_array(54, $nationalGroupIDs, true)
    ? 'LEAF National Team'
    : 'LEAF Coach Key';
$localEmpUID = (int)$login->getEmpUID();
$vars = [':userID' => $userID];
$sql = 'SELECT `active`
        FROM `users`
        WHERE `userID` = :userID
        AND `groupID` = 1
        AND `backupID` = ""';
$portalMembership = $db->prepared_query($sql, $vars);

$vars = [':empUID' => $localEmpUID];
$sql = 'SELECT `empUID`
        FROM `relation_group_employee`
        WHERE `empUID` = :empUID
        AND `groupID` = 1';
$orgchartMembership = $oc_db->prepared_query($sql, $vars);

$portalAccessChanged = count($portalMembership) === 0
    || (int)$portalMembership[0]['active'] !== 1;
$orgchartAccessChanged = count($orgchartMembership) === 0;

if ($portalAccessChanged) {
    $vars = [':userID' => $userID];
    $sql = 'INSERT INTO users (userID, groupID, backupID,
                locallyManaged, active)
            VALUES (:userID, 1, "", 1, 1)
            ON DUPLICATE KEY UPDATE locallyManaged = 1, active = 1';
    $db->prepared_query($sql, $vars);

    $portalLogger = new DataActionLogger($db, $login);
    $portalLogger->logAction(DataActions::ADD, LoggableTypes::EMPLOYEE, [
        new LogItem('users', 'userID', $userID, $login->getName()),
        new LogItem('users', 'groupID', 1, 'System Administrators'),
    ], $auditDisplay);
}

if ($orgchartAccessChanged) {
    $vars = [':empUID' => $localEmpUID];
    $sql = 'INSERT INTO relation_group_employee (empUID, groupID)
            VALUES (:empUID, 1)';
    $oc_db->prepared_query($sql, $vars);

    $orgchartLogger = new DataActionLogger($oc_db, $login);
    $orgchartLogger->logAction(DataActions::ADD, LoggableTypes::EMPLOYEE, [
        new LogItem('relation_group_employee', 'groupID', 1, 'System Administrators'),
        new LogItem('relation_group_employee', 'empUID', $localEmpUID, $login->getName()),
    ], $auditDisplay);
}

if ($portalAccessChanged || $orgchartAccessChanged) {
    echo 'Added ' . XSSHelpers::xscrub($userID) . ' to Portal and Orgchart admin lists';
} else {
    echo XSSHelpers::xscrub($userID) . ' already has Portal and Orgchart administrator access';
}
