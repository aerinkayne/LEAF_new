<?php

$trimmed_url = trim($_SERVER['REQUEST_URI'],'/');
$urlArray = explode("/", $trimmed_url);
$requestPath = [];

function get_next_step($requestPath, $step){
    $path = implode("/", $requestPath);

    $dirCont = scandir($_SERVER['DOCUMENT_ROOT'].'/'.$path);

    foreach ($dirCont as $item){
        if (strtolower($item) === strtolower($step)){
            return $item;
        }
    }
}

if(stristr($_SERVER['REQUEST_URI'],'.txt') !== FALSE){
        header("HTTP/1.0 404 Not Found");
        die();
}

$redirectMatch = null;
try {
    require_once '/var/www/html/app/libs/globals.php';
    require_once '/var/www/html/app/Leaf/Db.php';
    $db = new App\Leaf\Db(DIRECTORY_HOST, DIRECTORY_USER, DIRECTORY_PASS, 'national_leaf_launchpad');
    $rows = $db->query("SELECT `site_path`, `redirects` FROM `sites` WHERE `decommissionTimestamp` = 0 AND `redirects` IS NOT NULL");
    if ($rows) {
        $reqPath = trim(parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH), '/');
        foreach ($rows as $row) {
            $oldUrls = json_decode($row['redirects'], true);
            if (!is_array($oldUrls)) continue;
            foreach ($oldUrls as $oldUrl) {
                $needle = trim((string)$oldUrl, '/');
                if ($needle === '') continue;
                if (stripos($reqPath . '/', $needle . '/') === 0) {
                    if ($redirectMatch === null || strlen($needle) > strlen(trim($redirectMatch['old'], '/'))) {
                        $redirectMatch = ['site_path' => $row['site_path'], 'old' => $needle];
                    }
                }
            }
        }
    }
} catch (Throwable $e) {
    $redirectMatch = null;
}

if ($redirectMatch !== null) {
    $resolvedPath = [];
    foreach (explode('/', trim($redirectMatch['site_path'], '/')) as $step) {
        array_push($resolvedPath, get_next_step($resolvedPath, $step));
    }
    $reqPath   = parse_url($_SERVER['REQUEST_URI'] ?? '', PHP_URL_PATH) ?: '';
    $needle    = '/' . trim((string)$redirectMatch['old'], '/');
    $remainder = (stripos($reqPath, $needle) === 0) ? substr($reqPath, strlen($needle)) : '';

    $location = '/' . implode("/", $resolvedPath) . $remainder;
    if (!empty($_SERVER['QUERY_STRING'])) {
        $location .= '?' . $_SERVER['QUERY_STRING'];
    }

    header("HTTP/1.1 301 Moved Permanently");
    header("Location: " . $location);
    die();
}

header("HTTP/1.0 404 Not Found");
die();

?>
