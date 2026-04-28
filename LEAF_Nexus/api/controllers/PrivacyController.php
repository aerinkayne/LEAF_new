<?php
/*
 * As a work of the United States government, this project is in the public domain within the United States.
 */

namespace Orgchart;

use App\Leaf\Security;

class PrivacyController extends RESTfulResponse
{
    public $index = array();

    private $API_VERSION = 1;

    private $db;

    private $login;

    private $platform;

    public function __construct($db, $login, Platform $platform)
    {
        $this->db = $db;
        $this->login = $login;
        $this->platform = $platform;
    }

    public function get($act)
    {
        $this->index['GET'] = new ControllerMap();

        $this->index['GET']->register('privacy/version', function () {
            return $this->API_VERSION;
        });

        $this->index['GET']->register('privacy/sites', function ($args) {
            // Gate access to privacy officers only
            if (!$this->login->isPrivacyOfficer()) {
                return array(
                    'error' => 'You do not have access to this resource. Privacy Officer access required.'
                );
            }

            $portals = $this->platform->getLaunchpadSites();
            $pendingSites = array();
            $certifiedSites = array();
            $directory = class_exists('VAMC_Directory') ? new \VAMC_Directory() : null;

            $resolveUserDisplay = function ($userID) use ($directory) {
                $trimmedUserID = trim((string)$userID);
                if ($trimmedUserID === '') {
                    return 'N/A';
                }

                if ($directory !== null) {
                    $candidateLookups = array();

                    // Most values are login IDs, but LEAF-S assignments can also store numeric empUIDs.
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
            };

            foreach ($portals as $portal) {
                $safeDatabase = Security::isSafeSqlIdentifier($portal['portal_database']);

                if ($safeDatabase !== null) {
                    // Switch to portal database
                    $sql = 'USE `' . $safeDatabase . '`';
                    $this->db->query($sql);

                    // Query settings table for leafSecure certification status and primaryAdmin
                    $settingsSql = 'SELECT `setting`, `data` FROM `settings` WHERE `setting` IN ("leafSecure", "primaryAdmin")';
                    $settingsResult = $this->db->query($settingsSql);

                    $leafSecureValue = 0;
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

                    $primaryAdminFromSettings = $resolveUserDisplay($primaryAdmin);

                    // Query for privacy officer (group 4 member) by userID.
                    // Resolve display name via directory lookup to avoid schema coupling.
                    $privacyOfficerSql = 'SELECT `userID` FROM `users` WHERE `groupID` = 4 LIMIT 1';
                    $privacyOfficerResult = $this->db->query($privacyOfficerSql);
                    $privacyOfficer = 'N/A';

                    if (is_array($privacyOfficerResult) && count($privacyOfficerResult) > 0) {
                        $poUserID = $privacyOfficerResult[0]['userID'] ?? '';
                        if ($poUserID !== '') {
                            $privacyOfficer = $resolveUserDisplay($poUserID);
                        }
                    }

                    // Pull assigned LEAF-S approvers from the latest relevant certification record.
                    // -4: Supervisor/ELT approver (mapped to Primary Admin column)
                    // -1: Privacy Officer approver
                    // Pending rows should only use an actual submitted unresolved certification request.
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
                            $assignmentSql = 'SELECT *
                                FROM `data`
                                WHERE `recordID` = ' . $leafSecureRecordID . '
                                    AND `series` = 1
                                    AND `indicatorID` IN (-4, -1)';
                            $assignmentResult = $this->db->query($assignmentSql);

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

                                    $resolvedAssignedUser = $metadataName !== '' ? $metadataName : $resolveUserDisplay($assignedUserID);

                                    if ($indicatorID === -4) {
                                        $recordPrimaryAdmin = $resolvedAssignedUser;
                                    } elseif ($indicatorID === -1) {
                                        $recordPrivacyOfficer = $resolvedAssignedUser;
                                    }
                                }
                            }
                        }
                    }

                    $resolvedPrimaryAdmin = $recordPrimaryAdmin !== '' ? $recordPrimaryAdmin : $primaryAdminFromSettings;
                    $resolvedPrivacyOfficer = $recordPrivacyOfficer !== '' ? $recordPrivacyOfficer : $privacyOfficer;

                    $siteData = array(
                        'launchpadID' => $portal['launchpadID'],
                        'site_path' => $portal['site_path'],
                        'portal_database' => $portal['portal_database'],
                        'site_url' => $portal['site_path'],
                        'primary_admin' => $resolvedPrimaryAdmin,
                        'privacy_officer' => $resolvedPrivacyOfficer,
                        'dateSubmitted' => $submittedAt,
                        'certified' => $certified,
                        'certifiedAt' => $certifiedAt,
                        'leaf_secure_record_id' => $leafSecureRecordID > 0 ? $leafSecureRecordID : null
                    );

                    if ($certified) {
                        $certifiedSites[] = $siteData;
                    } else {
                        $pendingSites[] = $siteData;
                    }
                }
            }

            return array(
                'pendingSites' => $pendingSites,
                'certifiedSites' => $certifiedSites
            );
        });

        return $this->index['GET']->runControl($act['key'], $act['args']);
    }

    public function post($act)
    {
        $this->index['POST'] = new ControllerMap();
        return $this->index['POST']->runControl($act['key'], $act['args']);
    }
}
