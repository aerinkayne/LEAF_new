<?php

namespace App\Leaf\Logger\Formatters;

class ServiceChiefFormatter
{
    const TEMPLATES = [
        DataActions::ADD.'-'.LoggableTypes::SERVICE_CHIEF => [
            "message"=>"added <strong>new user:</strong> %s to <strong>service:</strong> %s",
            "variables"=>"userID,serviceID"
        ],
        DataActions::DELETE.'-'.LoggableTypes::SERVICE_CHIEF=> [
            "message"=>"pruned <strong>user:</strong> %s from <strong>service:</strong> %s",
            "variables"=>"userID,serviceID"
        ],
        DataActions::MODIFY.'-'.LoggableTypes::SERVICE_CHIEF=> [
            "message"=>"removed <strong>user:</strong> %s from <strong>service:</strong> %s",
            "variables"=>"userID,serviceID"
        ],
    ];

    const TABLE = "service_chiefs";
}
