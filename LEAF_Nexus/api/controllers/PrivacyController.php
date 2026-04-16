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
            $certified_sites = array();

            foreach ($portals as $portal) {
                $safeDatabase = Security::isSafeSqlIdentifier($portal['portal_database']);

                if ($safeDatabase !== null) {
                    // Switch to portal database
                    $sql = 'USE `' . $safeDatabase . '`';
                    $this->db->query($sql);

                    // Query settings table for leafSecure certification status
                    $settingsSql = 'SELECT `setting`, `data` FROM `settings` WHERE `setting` = "leafSecure"';
                    $settingsResult = $this->db->query($settingsSql);

                    $leafSecureValue = 0;
                    $certifiedAt = null;
                    $certified = false;

                    if ($settingsResult && $settingsResult->num_rows > 0) {
                        $row = $settingsResult->fetch_assoc();
                        $leafSecureValue = intval($row['data']);
                        if ($leafSecureValue > 0) {
                            $certified = true;
                            $certifiedAt = $leafSecureValue;
                        }
                    }

                    $certified_sites[] = array(
                        'launchpadID' => $portal['launchpadID'],
                        'site_path' => $portal['site_path'],
                        'portal_database' => $portal['portal_database'],
                        'certified' => $certified,
                        'certifiedAt' => $certifiedAt
                    );
                }
            }

            return $certified_sites;
        });

        return $this->index['GET']->runControl($act['key'], $act['args']);
    }

    public function post($act)
    {
        $this->index['POST'] = new ControllerMap();
        return $this->index['POST']->runControl($act['key'], $act['args']);
    }
}
