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

                    // Query for privacy officer (group 4 member) by userID.
                    // Resolve display name via directory lookup to avoid schema coupling.
                    $privacyOfficerSql = 'SELECT `userID` FROM `users` WHERE `groupID` = 4 LIMIT 1';
                    $privacyOfficerResult = $this->db->query($privacyOfficerSql);
                    $privacyOfficer = 'N/A';

                    if (is_array($privacyOfficerResult) && count($privacyOfficerResult) > 0) {
                        $poUserID = $privacyOfficerResult[0]['userID'] ?? '';
                        if ($poUserID !== '' && class_exists('VAMC_Directory')) {
                            $dir = new \VAMC_Directory();
                            $poLookup = $dir->lookupLogin($poUserID);
                            if (is_array($poLookup) && isset($poLookup[0])) {
                                $firstName = $poLookup[0]['firstName'] ?? '';
                                $lastName = $poLookup[0]['lastName'] ?? '';
                                $resolvedName = trim($firstName . ' ' . $lastName);
                                $privacyOfficer = $resolvedName !== '' ? $resolvedName : $poUserID;
                            } else {
                                $privacyOfficer = $poUserID;
                            }
                        } else if ($poUserID !== '') {
                            $privacyOfficer = $poUserID;
                        }
                    }

                    $siteData = array(
                        'launchpadID' => $portal['launchpadID'],
                        'site_path' => $portal['site_path'],
                        'portal_database' => $portal['portal_database'],
                        'site_url' => $portal['site_path'],
                        'primary_admin' => $primaryAdmin,
                        'privacy_officer' => $privacyOfficer,
                        'dateSubmitted' => $leafSecureValue,
                        'certified' => $certified,
                        'certifiedAt' => $certifiedAt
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
