START TRANSACTION;

UPDATE `indicators` SET `html`='<script>\r\n(() => {\r\n    let resBlock = document.querySelector(\'.response.blockIndicator_{{ iID }}\');\r\n    if(resBlock !== null) {\r\n        let htmlContent = document.createElement(\'div\');\r\n        htmlContent.setAttribute(\'id\', \'validate_approver_{{ iID }}\');\r\n        htmlContent.style.display = \'none\';\r\n        resBlock.prepend(htmlContent);\r\n        htmlContent.innerHTML = `<div class=\"entry_error\" style=\"margin-bottom:1rem;\">\r\n            <span role=\"img\" alt=\"warning\" class=\"icon_error\">!</span>Invalid Selection: Self-selection is not permitted.  Please select another user.\r\n        </div>`;\r\n\r\n        const q = `{\"terms\":[` +\r\n            `{\"id\":\"recordID\",\"operator\":\"=\",\"match\":\"{{ recordID }}\",\"gate\":\"AND\"},` +\r\n            `{\"id\":\"deleted\",\"operator\":\"=\",\"match\":0,\"gate\":\"AND\"}],` +\r\n            `\"joins\":[\"initiatorName\"],\"sort\":{}}&x-filterData=userID`;\r\n\r\n        fetch(`api/form/query/?q=${q}`)\r\n        .then(res => res.json())\r\n        .then(data => {\r\n            const requestInitiatorUserID = (data[\'{{ recordID }}\']?.userID ?? \'\').toLowerCase().trim();\r\n            if (typeof leaf_employeeSelector !== \'undefined\' &&\r\n                typeof leaf_employeeSelector?.[\'{{ iID }}\']  !== \'undefined\'\r\n            ) {\r\n              	const handleSelections = async () => {\r\n                    const empHandler = await leaf_employeeSelector[\'{{ iID }}\'];\r\n                    const currentResultHandler = empHandler?.resultHandler;\r\n                    empHandler.setResultHandler(() => {\r\n                        if(typeof currentResultHandler === \'function\') {\r\n                            currentResultHandler();\r\n                        }\r\n                        const selectedEmpUID = empHandler.selection;\r\n                        const selectedUsername = (empHandler?.selectionData?.[selectedEmpUID]?.userName ?? \'\').toLowerCase().trim();\r\n\r\n                        let selectorInputEl = document.querySelector(`#${empHandler.prefixID}input`); \r\n                        if(requestInitiatorUserID === selectedUsername) {\r\n                            htmlContent.style.display = \'block\';\r\n                            selectorInputEl.value = \'\';\r\n\r\n                        } else {\r\n                            if(htmlContent.style.display === \'block\' && selectorInputEl.value !== \'\') {\r\n                                htmlContent.style.display = \'none\';\r\n                            }\r\n                        }\r\n                    });\r\n                }\r\n                handleSelections();\r\n            }\r\n        }).catch(err => console.log(err));\r\n    }\r\n})();\r\n</script>'
WHERE `indicatorID` IN (-1, -4);

UPDATE `settings` SET `data` = '2026041600' WHERE `settings`.`setting` = 'dbversion';

COMMIT;


/**** Revert DB *****
START TRANSACTION;

UPDATE `indicators` SET `html`= NULL WHERE `indicatorID` IN (-1, -4);

UPDATE `settings` SET `data` = '2026031200' WHERE `settings`.`setting` = 'dbversion';

COMMIT;
*/