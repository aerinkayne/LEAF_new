<?php
/*
 * As a work of the United States government, this project is in the public domain within the United States.
 */

namespace Orgchart;

class PlatformController extends RESTfulResponse
{
    public $index = array();

    private $API_VERSION = 1;    // Integer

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
        $verified = $this->login->getMembership();

        $this->index['GET'] = new ControllerMap();

        $this->index['GET']->register('platform/version', function () {
            return $this->API_VERSION;
        });

        $this->index['GET']->register('platform/portal', function ($args) use ($verified) {
            $isAdmin = isset($verified['groupID'][1]);
            $isPrivacyOfficer = $this->login->isPrivacyOfficer();

            if (!$isAdmin && !$isPrivacyOfficer) {
                return 'You do not have access to this resource. Administrator or Privacy Officer access is required.';
            }

            return $this->platform->getPortalData();
        });



        return $this->index['GET']->runControl($act['key'], $act['args']);
    }

    public function post($act)
    {
        $this->index['POST'] = new ControllerMap();


        return $this->index['POST']->runControl($act['key'], $act['args']);
    }

    public function delete($act)
    {
        // Not used in this file
    }
}
