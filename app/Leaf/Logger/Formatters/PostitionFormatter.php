<?php

namespace App\Leaf\Logger\Formatters;

class PostitionFormatter
{
    const TEMPLATES = [
        DataActions::ADD.'-'.LoggableTypes::POSITION_PARENT => [
            "message"=>"Position %s created",
            "variables"=>"positionTitle"
        ],
        DataActions::DELETE.'-'.LoggableTypes::POSITION_PARENT=> [
            "message"=>"Position %s deleted",
            "variables"=>"positionID"
        ],
        DataActions::MODIFY.'-'.LoggableTypes::POSITION_PARENT=> [
            "message"=>"Position name has changed to %s",
            "variables"=>"positionTitle"
        ],
        DataActions::ADD.'-'.LoggableTypes::EMPLOYEE=> [
            "message"=>"User %s has been added to Position %s",
            "variables"=>"empUID,positionID"
        ],
        DataActions::DELETE.'-'.LoggableTypes::EMPLOYEE=> [
            "message"=>"User %s has been removed from Position %s",
            "variables"=>"empUID,positionID"
        ],
        DataActions::MODIFY.'-'.LoggableTypes::SUPERVISOR=> [
            "message"=>"Supervisor changed to %s",
            "variables"=>"positionID,supervisorTitle"
        ],
    ];

    const TABLE = "positions";
}
