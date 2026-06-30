<?php

namespace App\Leaf\Logger\Formatters;

class PortalGroupFormatter{

    const TEMPLATES = [
        DataActions::IMPORT.'-'.LoggableTypes::PORTAL_GROUP => [
            "message"=>"imported <strong>group: </strong>%s",
            "variables"=>"groupID"
        ],
        DataActions::ADD.'-'.LoggableTypes::PORTAL_GROUP => [
            "message"=>"added <strong>new group:</strong> %s",
            "variables"=>"name"
        ],
        DataActions::DELETE.'-'.LoggableTypes::PORTAL_GROUP => [
            "message"=>"deleted <strong>group:</strong> %s",
            "variables"=>"groupID"
        ],
        DataActions::ADD.'-'.LoggableTypes::EMPLOYEE => [
            "message" => "added <strong>new user:</strong> %s to <strong>group:</strong> %s",
            "variables" => "userID,groupID"
        ],
        DataActions::DELETE.'-'.LoggableTypes::EMPLOYEE => [
            "message" => "removed <strong>user:</strong> %s from <strong>group:</strong> %s",
            "variables" => "userID,groupID"
        ],
        DataActions::PRUNE.'-'.LoggableTypes::EMPLOYEE => [
            "message" => "pruned <strong>user:</strong> %s from <strong>group:</strong> %s",
            "variables" => "userID,groupID"
        ]
    ];

    const TABLE = "groups";
}