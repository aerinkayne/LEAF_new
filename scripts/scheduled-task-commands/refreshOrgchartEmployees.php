<?php
use App\Leaf\XSSHelpers;
// this file will need to be added, Pete's destruction ticket has it already.
require_once 'globals.php';
require_once '/var/www/html/app/Leaf/Db.php';
require_once '/var/www/html/app/Leaf/XSSHelpers.php';
require_once '/var/www/html/app/Leaf/ErrorNotify.php';

$startTime = microtime(true);

$db = new App\Leaf\Db(DIRECTORY_HOST, DIRECTORY_USER, DIRECTORY_PASS, 'national_leaf_launchpad');
$errorNotify = new App\Leaf\ErrorNotify();
$orgcharts = $db->query("SELECT `site_directory` FROM `sites` WHERE `site_type` = 'orgchart'");
$dir = '/var/www/html';

$failedArray = [];

foreach ($orgcharts as $orgchart) {

    echo "Orgchart: " . $dir . XSSHelpers::xscrub($orgchart['site_directory']) . '/scripts/refreshOrgchartEmployees.php';

    $scriptPath = realpath($dir . XSSHelpers::xscrub($orgchart['site_directory']) . '/scripts/refreshOrgchartEmployees.php');
    
    if (is_file($scriptPath) && $scriptPath !== false && strpos($scriptPath, $dir) === 0) {
        
        $response = exec('php ' . $scriptPath);
        
        if($response == '0'){
            $failedArray[] = XSSHelpers::xscrub($orgchart['site_directory']).' (Failed)';
            echo XSSHelpers::xscrub($orgchart['site_directory']) . " (refreshOrgchartEmployees Failed)\r\n";
        } else {
            echo XSSHelpers::xscrub($orgchart['site_directory']) . " (refreshOrgchartEmployees Success)\r\n";
        }
    } else {
        $failedArray[] = XSSHelpers::xscrub($orgchart['site_directory']).' (File Not Found)';
        echo XSSHelpers::xscrub($orgchart['site_directory']) . " refreshOrgchartEmployees file was not found\r\n";
    }
}

// send email this could be brought into the class to allow for reuse

$errorNotify->sendNotification('Orgchart Refresh Error',$failedArray);

$endTime = microtime(true);
$timeInMinutes = round(($endTime - $startTime) / 60, 2);
echo "Update took {$timeInMinutes} minutes";
echo date('Y-m-d g:i:s a') . "\r\n";
