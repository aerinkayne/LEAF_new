<?php

/*
 * Static-analysis bootstrap for runtime values that are normally created by
 * app/libs/loaders/Leaf_autoloader.php after site discovery.
 */

$runtimeConstants = [
    'ABSOLUTE_ORG_PATH' => '',
    'ABSOLUTE_PORT_PATH' => '',
    'DIRECTORY_DB' => '',
    'DIRECTORY_HOST' => '',
    'DIRECTORY_PASS' => '',
    'DIRECTORY_USER' => '',
    'LEAF_NEXUS_URL' => '',
    'OC_DB' => null,
    'ORGCHART_DB' => '',
    'PORTAL_CONFIG' => null,
    'PORTAL_DB' => '',
    'PORTAL_PATH' => '',
    'S_LIB_PATH' => '',
];

foreach ($runtimeConstants as $constant => $value) {
    if (!defined($constant)) {
        define($constant, $value);
    }
}
