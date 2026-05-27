<?php
/*
 * As a work of the United States government, this project is in the public domain within the United States.
 */

/*
    System controls
    Date: September 17, 2015

*/

namespace Orgchart;

use \App\Leaf\Db;
use App\Leaf\Setting;
use App\Leaf\Security;

class Platform
{
    public $siteRoot = '';

    private $db;

    private $login;

    private $launchpad_db;

    public function __construct(Db $db, Login $login, Db $launchpad_db)
    {
        $this->db = $db;
        $this->login = $login;
        $this->launchpad_db = $launchpad_db;

        $protocol = 'https';
        $this->siteRoot = "{$protocol}://" . HTTP_HOST . dirname($_SERVER['REQUEST_URI']) . '/';
    }

    public function getLaunchpadSites(): array
    {
        $orgchart_path = strpos(LEAF_NEXUS_URL, HTTP_HOST) !== false ? str_replace('/orgchart', '', trim(PORTAL_PATH, '/')) : trim(PORTAL_PATH, '/');
        $vars = array(':orgchart_path' => '/' . $orgchart_path);
        $sql = 'SELECT `launchpadID`, `site_path`, `portal_database`
                FROM `sites`
                WHERE `orgchart_path` = :orgchart_path
                AND `site_type` = "portal"';

        $sites = $this->launchpad_db->prepared_query($sql, $vars);

        return $sites;
    }

    public function getTags(Db $portal_db): array
    {
        $vars = array(':tag' => 'orgchartImportTags');
        $sql = 'SELECT `data`
                FROM `settings`
                WHERE `setting` = :tag';

        $tags = $portal_db->prepared_query($sql, $vars);
        if (empty($tags) || !isset($tags[0]['data'])) {
            return array();
        }

        $decodedTags = json_decode($tags[0]['data'], true);

        return is_array($decodedTags) ? $decodedTags : array();
    }

    public function getPortalData(): array
    {
        $portals = $this->getLaunchpadSites();
        $returnValue = array();

        foreach ($portals as $portal) {
            $portalData = $this->buildPortalData($portal);
            if ($portalData !== null) {
                $returnValue[] = $portalData;
            }
        }
        return $returnValue;
    }

    private function buildPortalData(array $portal): ?array
    {
        $safeDatabase = Security::isSafeSqlIdentifier($portal['portal_database']);
        if ($safeDatabase === null) {
            return null;
        }

        $sql = 'USE `' . $safeDatabase . '`';
        $this->db->query($sql);

        $setting = new Setting($this->db);
        $settings = $setting->getSettings();

        $certifiedAt = $this->extractCertifiedTimestamp($settings['leafSecure'] ?? null);
        $certified = $certifiedAt !== null && $certifiedAt > 0;

        return array(
            'launchpadID' => $portal['launchpadID'],
            'site_path' => $portal['site_path'],
            'site_url' => $portal['site_path'],
            'orgchartImportTags' => $this->getTags($this->db),
            'primary_admin' => $this->getPrimaryAdminDisplay(),
            'privacy_officer' => 'N/A',
            'dateSubmitted' => null,
            'certified' => $certified,
            'certifiedAt' => $certifiedAt,
            'leaf_secure_record_id' => null
        );
    }

    private function getPrimaryAdminDisplay(): string
    {
        $system = new System($this->db, $this->login);
        $primaryAdmin = $system->getPrimaryAdmin();

        if (isset($primaryAdmin['firstName']) || isset($primaryAdmin['lastName'])) {
            $first = trim((string)($primaryAdmin['firstName'] ?? ''));
            $last = trim((string)($primaryAdmin['lastName'] ?? ''));
            $name = trim($first . ' ' . $last);

            if ($name !== '') {
                return $name;
            }
        }

        return 'N/A';
    }

    private function extractCertifiedTimestamp($leafSecureSetting): ?int
    {
        if (is_numeric($leafSecureSetting)) {
            $timestamp = intval($leafSecureSetting);
            return $timestamp > 0 ? $timestamp : null;
        }

        return null;
    }
}