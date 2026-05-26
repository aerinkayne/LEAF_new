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
        $directory = class_exists('VAMC_Directory') ? new \VAMC_Directory() : null;

        foreach ($portals as $portal) {
            $portalData = $this->buildPortalData($portal, $directory);
            if ($portalData !== null) {
                $returnValue[] = $portalData;
            }
        }
        return $returnValue;
    }

    private function buildPortalData(array $portal, $directory): ?array
    {
        $safeDatabase = Security::isSafeSqlIdentifier($portal['portal_database']);
        if ($safeDatabase === null) {
            return null;
        }

        $sql = 'USE `' . $safeDatabase . '`';
        $this->db->query($sql);

        $settings = $this->getPortalSettings();
        $recordSummary = $this->getLeafSecureRecordSummary($settings['certified'], $directory);

        $resolvedPrimaryAdmin = $recordSummary['recordPrimaryAdmin'] !== ''
            ? $recordSummary['recordPrimaryAdmin']
            : $this->resolveUserDisplay($settings['primaryAdmin'], $directory);

        $resolvedPrivacyOfficer = $recordSummary['recordPrivacyOfficer'] !== ''
            ? $recordSummary['recordPrivacyOfficer']
            : $this->getPrivacyOfficerDisplay($directory);

        return array(
            'launchpadID' => $portal['launchpadID'],
            'site_path' => $portal['site_path'],
            'site_url' => $portal['site_path'],
            'orgchartImportTags' => $this->getTags($this->db),
            'primary_admin' => $resolvedPrimaryAdmin,
            'privacy_officer' => $resolvedPrivacyOfficer,
            'dateSubmitted' => $recordSummary['submittedAt'],
            'certified' => $settings['certified'],
            'certifiedAt' => $settings['certifiedAt'],
            'leaf_secure_record_id' => $recordSummary['leafSecureRecordID'] > 0 ? $recordSummary['leafSecureRecordID'] : null
        );
    }

    private function getPortalSettings(): array
    {
        $settingsSql = 'SELECT `setting`, `data` FROM `settings` WHERE `setting` IN ("leafSecure", "primaryAdmin")';
        $settingsResult = $this->db->query($settingsSql);

        $certifiedAt = null;
        $certified = false;
        $primaryAdmin = 'N/A';

        if (is_array($settingsResult) && count($settingsResult) > 0) {
            foreach ($settingsResult as $row) {
                if ($row['setting'] === 'leafSecure') {
                    $leafSecureValue = intval($row['data']);
                    if ($leafSecureValue > 0) {
                        $certified = true;
                        $certifiedAt = $leafSecureValue;
                    }
                } elseif ($row['setting'] === 'primaryAdmin') {
                    $primaryAdmin = $row['data'];
                }
            }
        }

        return array(
            'certified' => $certified,
            'certifiedAt' => $certifiedAt,
            'primaryAdmin' => $primaryAdmin
        );
    }

    private function getPrivacyOfficerDisplay($directory): string
    {
        $privacyOfficerSql = 'SELECT `userID` FROM `users` WHERE `groupID` = 4 LIMIT 1';
        $privacyOfficerResult = $this->db->query($privacyOfficerSql);

        if (is_array($privacyOfficerResult) && count($privacyOfficerResult) > 0) {
            $poUserID = $privacyOfficerResult[0]['userID'] ?? '';
            if ($poUserID !== '') {
                return $this->resolveUserDisplay($poUserID, $directory);
            }
        }

        return 'N/A';
    }

    private function getLeafSecureRecordSummary(bool $certified, $directory): array
    {
        $leafSecureRecordSql = 'SELECT `r`.`recordID`, `r`.`submitted`
            FROM `records` `r`
            INNER JOIN `category_count` `cc`
                ON `cc`.`recordID` = `r`.`recordID`
                AND `cc`.`categoryID` = "leaf_secure"
            WHERE `r`.`deleted` = 0';

        if ($certified) {
            $leafSecureRecordSql .= ' AND LOWER(COALESCE(`r`.`lastStatus`, "")) = "approved"
                ORDER BY `r`.`submitted` DESC, `r`.`recordID` DESC
                LIMIT 1';
        } else {
            $leafSecureRecordSql .= ' AND `r`.`submitted` > 0
                AND EXISTS (
                    SELECT 1
                    FROM `records_workflow_state` `rws`
                    WHERE `rws`.`recordID` = `r`.`recordID`
                )
                ORDER BY `r`.`submitted` DESC, `r`.`recordID` DESC
                LIMIT 1';
        }

        $leafSecureRecordResult = $this->db->query($leafSecureRecordSql);

        $submittedAt = null;
        $recordPrimaryAdmin = '';
        $recordPrivacyOfficer = '';
        $leafSecureRecordID = 0;

        if (is_array($leafSecureRecordResult) && count($leafSecureRecordResult) > 0) {
            $leafSecureRecordID = intval($leafSecureRecordResult[0]['recordID'] ?? 0);
            $recordSubmittedAt = intval($leafSecureRecordResult[0]['submitted'] ?? 0);
            if ($recordSubmittedAt > 0) {
                $submittedAt = $recordSubmittedAt;
            }

            if ($leafSecureRecordID > 0) {
                $assignments = $this->getLeafSecureAssignments($leafSecureRecordID, $directory);
                $recordPrimaryAdmin = $assignments['recordPrimaryAdmin'];
                $recordPrivacyOfficer = $assignments['recordPrivacyOfficer'];
            }
        }

        return array(
            'submittedAt' => $submittedAt,
            'recordPrimaryAdmin' => $recordPrimaryAdmin,
            'recordPrivacyOfficer' => $recordPrivacyOfficer,
            'leafSecureRecordID' => $leafSecureRecordID
        );
    }

    private function getLeafSecureAssignments(int $recordID, $directory): array
    {
        $assignmentSql = 'SELECT *
            FROM `data`
            WHERE `recordID` = ' . $recordID . '
                AND `series` = 1
                AND `indicatorID` IN (-4, -1)';
        $assignmentResult = $this->db->query($assignmentSql);

        $recordPrimaryAdmin = '';
        $recordPrivacyOfficer = '';

        if (is_array($assignmentResult) && count($assignmentResult) > 0) {
            foreach ($assignmentResult as $assignmentRow) {
                $indicatorID = intval($assignmentRow['indicatorID'] ?? 0);
                $assignedUserID = $assignmentRow['data'] ?? '';
                $metadataName = '';

                if (isset($assignmentRow['metadata']) && $assignmentRow['metadata'] !== null) {
                    $metadata = json_decode((string)$assignmentRow['metadata'], true);
                    if (is_array($metadata)) {
                        $metaFirst = trim((string)($metadata['firstName'] ?? ''));
                        $metaLast = trim((string)($metadata['lastName'] ?? ''));
                        $metadataName = trim($metaFirst . ' ' . $metaLast);
                    }
                }

                $resolvedAssignedUser = $metadataName !== '' ? $metadataName : $this->resolveUserDisplay($assignedUserID, $directory);

                if ($indicatorID === -4) {
                    $recordPrimaryAdmin = $resolvedAssignedUser;
                } elseif ($indicatorID === -1) {
                    $recordPrivacyOfficer = $resolvedAssignedUser;
                }
            }
        }
        return array(
            'recordPrimaryAdmin' => $recordPrimaryAdmin,
            'recordPrivacyOfficer' => $recordPrivacyOfficer
        );
    }

    private function resolveUserDisplay($userID, $directory): string
    {
        $trimmedUserID = trim((string)$userID);
        if ($trimmedUserID === '') {
            return 'N/A';
        }

        if ($directory !== null) {
            $candidateLookups = array();
            $candidateLookups[] = $directory->lookupLogin($trimmedUserID);
            if (preg_match('/^\d+$/', $trimmedUserID) === 1) {
                $candidateLookups[] = $directory->lookupEmpUID($trimmedUserID);
            }

            foreach ($candidateLookups as $lookup) {
                if (is_array($lookup) && isset($lookup[0])) {
                    $firstName = $lookup[0]['firstName'] ?? '';
                    $lastName = $lookup[0]['lastName'] ?? '';
                    $resolvedName = trim($firstName . ' ' . $lastName);
                    if ($resolvedName !== '') {
                        return $resolvedName;
                    }
                }
            }
        }
        return 'N/A';
    }
}