<div>
    <h2>Privacy Dashboard</h2>
<style>
    #privacy-dashboard-results table.leaf_grid {
        width: 100%;
        border: 1px solid black;
        border-collapse: collapse;
        table-layout: fixed;
        background-color: white;
    }

    #privacy-dashboard-results table.leaf_grid thead th {
        background-color: rgb(209, 223, 255);
        border-right: 1px solid black;
        border-bottom: 1px solid black;
        text-align: center;
        padding: 8px 4px;
        vertical-align: middle;
        white-space: normal;
    }

    #privacy-dashboard-results table.leaf_grid thead th:last-child {
        border-right: none;
    }

    #privacy-dashboard-results table.leaf_grid tbody td {
        padding: 8px 4px;
        border: 1px solid black;
        vertical-align: middle;
        text-align: center;
        word-break: break-word;
    }

    #privacy-dashboard-results table.leaf_grid tbody tr:nth-child(even) td {
        background-color: #fcfcfc;
    }

    #privacy-dashboard-results table.leaf_grid a {
        font-weight: bold;
        word-break: break-word;
    }

    .privacy-no-uid {
        color: #b50909;
        font-size: 0.85em;
        margin-left: 0.35em;
        white-space: nowrap;
    }

    #privacy-unverified-sites-title {
        color: #b00000;
        font-weight: bold;
    }

    /* Pending table: 5 columns */
    #privacy-pending-sites-table th:nth-child(1),
    #privacy-pending-sites-table td:nth-child(1) {
        width: 18%;
    }
    #privacy-pending-sites-table th:nth-child(2),
    #privacy-pending-sites-table td:nth-child(2) {
        width: 28%;
    }
    #privacy-pending-sites-table th:nth-child(3),
    #privacy-pending-sites-table td:nth-child(3) {
        width: 20%;
    }
    #privacy-pending-sites-table th:nth-child(4),
    #privacy-pending-sites-table td:nth-child(4) {
        width: 20%;
    }
    #privacy-pending-sites-table th:nth-child(5),
    #privacy-pending-sites-table td:nth-child(5) {
        width: 14%;
        text-align: center;
    }

    /* Certified table: 4 columns */
    #privacy-certified-sites-table th:nth-child(1),
    #privacy-certified-sites-table td:nth-child(1) {
        width: 22%;
    }
    #privacy-certified-sites-table th:nth-child(2),
    #privacy-certified-sites-table td:nth-child(2) {
        width: 30%;
    }
    #privacy-certified-sites-table th:nth-child(3),
    #privacy-certified-sites-table td:nth-child(3) {
        width: 24%;
    }
    #privacy-certified-sites-table th:nth-child(4),
    #privacy-certified-sites-table td:nth-child(4) {
        width: 24%;
    }

    #pageloadIndicator {
        visibility: hidden;
        display: none;
        margin: 12px 0 18px;
    }

    #privacy-dashboard-results.is-loading {
        opacity: 0.55;
    }
</style>

    <p>LEAF-S Site Certification Report</p>
    <p>This report allows you to view and navigate between sites under the current orgchart and see latest certification details for each site.</p>

    <div id="pageloadIndicator" role="status" aria-live="polite" aria-busy="true">
        <div style="text-align: center; font-size: 24px; font-weight: bold; background-color: white; padding: 16px;">
            Loading... <img src="images/largespinner.gif" alt="" />
            <div id="pageloadStatusText" style="font-size: 16px; font-weight: normal; margin-top: 8px;"></div>
        </div>
    </div>

    <div id="privacy-dashboard-results">

    <h3 id="privacy-unverified-sites-title">Uncertified Sites with Sensitive Data Fields</h3>
    <div id="privacy-unverified-sites-grid"></div>
    <div id="privacy-unverified-sites-empty" style="display: none; margin-top: 8px;">No unverified sensitive sites found.</div>

    <br />

    <h3>Pending Certification</h3>
    <div id="privacy-pending-sites-grid"></div>
    <div id="privacy-pending-sites-empty" style="display: none; margin-top: 8px;">No pending sites found.</div>

    <br />

    <h3>Certified Sites</h3>
    <div id="privacy-certified-sites-grid"></div>
    <div id="privacy-certified-sites-empty" style="display: none; margin-top: 8px;">No certified sites found.</div>
    </div>
</div> <!-- close main content -->

<script src="/app/libs/js/LEAF/formQuery.js"></script>
<script src="/app/libs/js/LEAF/formGrid.js"></script>
<script>
    /**
     * Pulls site rows from the Launchpad report-builder source.
     */
    async function fetchLaunchpadSitesFromReportBuilder(facilityRootDirectory) {
        var launchpadRoot = 'https://' + window.location.host + '/launchpad/';

        // Keep indicator IDs pinned for preprod validation.
        var facilityRootDirectoryIndicator = '22';
        var siteNameIndicator = '21';

        if (!facilityRootDirectory) {
            console.warn('fetchLaunchpadSitesFromReportBuilder: facilityRootDirectory is required.');
            return [];
        }

        function readIndicator(row, indicatorID) {
            if (row && row.s1 && row.s1['id' + indicatorID] != null) {
                return row.s1['id' + indicatorID];
            }
            if (row && row['id' + indicatorID] != null) {
                return row['id' + indicatorID];
            }
            if (row && row.data && row.data[indicatorID] != null) {
                return row.data[indicatorID];
            }
            return null;
        }

        function normalizeTextForMatch(value) {
            return String(value || '')
                .trim()
                .toLowerCase()
                .replace(/[^a-z0-9]+/g, ' ')
                .replace(/\s+/g, ' ');
        }

        function normalizeLaunchpadFlag(value) {
            var normalized = String(value || '').trim().toLowerCase();
            if (normalized === '1' || normalized === 'true' || normalized === 'yes' || normalized === 'y') {
                return true;
            }
            if (normalized === '0' || normalized === 'false' || normalized === 'no' || normalized === 'n') {
                return false;
            }
            return null;
        }

        async function resolveLaunchpadTestSiteIndicatorID() {
            try {
                var indicatorResponse = await fetchPortalJSON(launchpadRoot, 'api/form/indicator/list?x-filterData=indicatorID,title,name,label,description,categoryID');
                var indicatorRows = Array.isArray(indicatorResponse) ? indicatorResponse : [];

                var match = indicatorRows.find(function(item) {
                    return normalizeTextForMatch(item && item.title) === 'test site';
                });

                return match && match.indicatorID != null ? String(match.indicatorID) : null;
            } catch (err) {
                return null;
            }
        }

        var launchpadTestSiteIndicatorID = await resolveLaunchpadTestSiteIndicatorID();

        var query = new LeafFormQuery();
        query.setRootURL(launchpadRoot);
        query.addDataTerm('data', facilityRootDirectoryIndicator, '=', facilityRootDirectory);
        //stepID = 64 filter is checking is Launchpad Site is online
        query.addTerm('stepID', '=', 64);
        query.addTerm('deleted', '=', 0);
        query.getData([facilityRootDirectoryIndicator, siteNameIndicator]);
        if (launchpadTestSiteIndicatorID) {
            query.getData(launchpadTestSiteIndicatorID);
        }
        query.setExtraParams('&x-filterData=recordID,title');

        var response = await query.execute();
        var selectedRows = Object.values(response || {});

        function normalizeSiteKey(value) {
            return String(value || '')
                .trim()
                .toLowerCase()
                .replace(/^\/+/, '')
                .replace(/\//g, '__');
        }

        var sites = selectedRows.map(function(row) {
            var siteName = readIndicator(row, siteNameIndicator);
            var normalizedKey = normalizeSiteKey(siteName);
            var inferredSitePath = '/' + String(siteName || '').replace(/^\/+/, '').replace(/__/g, '/');
            var launchpadIsTestSite = launchpadTestSiteIndicatorID ? normalizeLaunchpadFlag(readIndicator(row, launchpadTestSiteIndicatorID)) : null;

            return {
                recordID: row.recordID || null,
                title: row.title || null,
                site_name: siteName,
                facility_root_directory: readIndicator(row, facilityRootDirectoryIndicator),
                normalized_site_key: normalizedKey,
                site_path: inferredSitePath,
                launchpad_is_test_site: launchpadIsTestSite,
                portal_database: null,
                orgchart_path: null
            };
        }).filter(function(site) {
            return !!site.site_name;
        });

        return sites;
    }

    function escapeHtml(value) {
        return String(value || '')
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#39;');
    }

    function formatUnixTimestamp(value) {
        var ts = Number(value || 0);
        if (!Number.isFinite(ts) || ts <= 0) {
            return 'N/A';
        }
        return new Date(ts * 1000).toLocaleDateString();
    }

    function isApprovedStatus(lastStatus) {
        return String(lastStatus || '').trim().toLowerCase() === 'approved';
    }

    function renderSiteLink(sitePath) {
        if (!sitePath) {
            return 'N/A';
        }
        var siteUrl = 'https://' + window.location.host + sitePath;
        return '<a href="' + escapeHtml(siteUrl) + '" target="_blank" rel="noopener noreferrer">' + escapeHtml(siteUrl) + '</a>';
    }

    var unverifiedSitesGrid = null;
    var pendingSitesGrid = null;
    var certifiedSitesGrid = null;

    function setCellText(cellContainerID, value) {
        var cell = document.getElementById(cellContainerID);
        if (cell) {
            cell.textContent = String(value || 'N/A');
        }
    }

    function setCellHtml(cellContainerID, html) {
        var cell = document.getElementById(cellContainerID);
        if (cell) {
            cell.innerHTML = html;
        }
    }

    function buildEmployeeProfileUrl(empUID) {
        if (!empUID) {
            return '';
        }

        return 'index.php?a=view_employee&empUID=' + encodeURIComponent(empUID);
    }

    function renderEmployeeLink(cellContainerID, label, empUID) {
        var cell = document.getElementById(cellContainerID);
        if (!cell) {
            return;
        }

        if (!empUID) {
            cell.textContent = String(label || 'N/A');
            return;
        }

        var profileUrl = buildEmployeeProfileUrl(empUID);
        logEmployeeLookupInfo('Built employee profile URL', {
            cellContainerID: cellContainerID,
            label: String(label || 'N/A'),
            empUID: empUID,
            profileUrl: profileUrl
        });
        cell.innerHTML = '<a href="' + escapeHtml(profileUrl) + '" target="_blank" rel="noopener noreferrer">' + escapeHtml(label || 'N/A') + '</a>';
    }

    function toggleEmptyMessage(id, shouldShow) {
        var element = document.getElementById(id);
        if (element) {
            element.style.display = shouldShow ? 'block' : 'none';
        }
    }

    var employeeProfileCache = {};

    function logEmployeeLookupDebug(message, details) {
        try {
            console.warn('[Privacy Dashboard][Employee Lookup] ' + message, details || {});
        } catch (err) {
            // Avoid impacting rendering if console is unavailable.
        }
    }

    function logEmployeeLookupInfo(message, details) {
        try {
            console.info('[Privacy Dashboard][Employee Lookup] ' + message, details || {});
        } catch (err) {
            // Avoid impacting rendering if console is unavailable.
        }
    }

    function normalizeEmployeeLookupValue(value) {
        return String(value || '').trim();
    }

    function extractEmployeeLookupHints(value) {
        var normalized = normalizeEmployeeLookupValue(value);
        if (!normalized) {
            return [];
        }

        var hints = [];

        function pushHint(candidate) {
            var normalizedCandidate = normalizeEmployeeLookupValue(candidate);
            if (!normalizedCandidate) {
                return;
            }
            hints.push(normalizedCandidate);
        }

        // Pull tokens from common wrappers like "John Doe (vhaabc)" or "John Doe [vhaabc]".
        normalized.replace(/[\[(]([^\])]+)[\])]/g, function(match, innerValue) {
            pushHint(innerValue);
            return match;
        });

        // Pull usernames/emails embedded in freeform strings.
        var tokenMatches = normalized.match(/[A-Za-z]+\\[A-Za-z0-9._-]+|[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}|(?:vha|vaco|vba|cem|oit|vtr)[A-Za-z0-9._-]+/gi) || [];
        tokenMatches.forEach(function(token) {
            pushHint(token);
        });

        return hints;
    }

    function normalizeEmployeeResults(data) {
        if (Array.isArray(data)) {
            return data;
        }

        if (data && Array.isArray(data.results)) {
            return data.results;
        }

        if (data && Array.isArray(data.data)) {
            return data.data;
        }

        if (data && data.employee && typeof data.employee === 'object') {
            return [data.employee];
        }

        if (data && typeof data === 'object') {
            var values = Object.values(data).filter(function(item) {
                return item && typeof item === 'object';
            });

            var looksLikeEmployeeRows = values.some(function(item) {
                return item.empUID != null
                    || item.userName != null
                    || item.firstName != null
                    || item.lastName != null;
            });

            if (looksLikeEmployeeRows) {
                return values;
            }
        }

        return [];
    }

    function buildEmployeeLookupCandidates(value) {
        var normalized = normalizeEmployeeLookupValue(value);
        if (!normalized) {
            return [];
        }

        var candidates = [normalized];

        extractEmployeeLookupHints(normalized).forEach(function(hint) {
            candidates.push(hint);
        });

        // Strip common label decorations like "John Doe (Primary Admin)".
        var withoutParens = normalized.replace(/\s*\([^)]*\)\s*$/, '').trim();
        if (withoutParens && withoutParens !== normalized) {
            candidates.push(withoutParens);
        }

        // Handle domain-qualified usernames like "VA\\jdoe".
        if (normalized.indexOf('\\') !== -1) {
            var slashParts = normalized.split('\\');
            var rightMost = slashParts[slashParts.length - 1].trim();
            if (rightMost) {
                candidates.push(rightMost);
            }
        }

        // Handle "Last, First" display names.
        if (normalized.indexOf(',') !== -1) {
            var pieces = normalized.split(',');
            if (pieces.length >= 2) {
                var last = pieces[0].trim();
                var first = pieces.slice(1).join(' ').trim();
                var firstLast = (first + ' ' + last).trim();
                if (firstLast) {
                    candidates.push(firstLast);
                }
            }
        }

        // If email is provided, also try the local-part as a login.
        if (normalized.indexOf('@') !== -1) {
            var emailLocalPart = normalized.split('@')[0].trim();
            if (emailLocalPart) {
                candidates.push(emailLocalPart);
            }
        }

        // Handle "Name <email@example.com>".
        var angleBracketEmail = normalized.match(/<([^>]+)>/);
        if (angleBracketEmail && angleBracketEmail[1]) {
            candidates.push(angleBracketEmail[1]);
        }

        // Try JSON-style metadata strings if present.
        if (/^[\[{]/.test(normalized)) {
            try {
                var parsedValue = JSON.parse(normalized);
                if (parsedValue && typeof parsedValue === 'object') {
                    candidates.push(parsedValue.empUID || '');
                    candidates.push(parsedValue.userName || '');
                    candidates.push(parsedValue.email || '');
                    var parsedName = String((parsedValue.firstName || '') + ' ' + (parsedValue.lastName || '')).trim();
                    if (parsedName) {
                        candidates.push(parsedName);
                    }
                }
            } catch (err) {
                // Ignore non-JSON strings.
            }
        }

        var deduped = [];
        var seen = {};
        candidates.forEach(function(item) {
            var key = String(item || '').trim();
            if (!key) {
                return;
            }

            var lowered = key.toLowerCase();
            if (seen[lowered]) {
                return;
            }

            seen[lowered] = true;
            deduped.push(key);
        });

        return deduped;
    }

    function getEmployeeProfileByEmpUID(empUID) {
        var normalizedEmpUID = Number(empUID || 0);
        if (!Number.isFinite(normalizedEmpUID) || normalizedEmpUID <= 0) {
            logEmployeeLookupDebug('EmpUID candidate was not numeric', {
                empUID: empUID
            });
            return Promise.resolve(null);
        }

        var cacheKey = 'empUID:' + normalizedEmpUID;
        if (employeeProfileCache[cacheKey]) {
            logEmployeeLookupInfo('EmpUID lookup cache hit', {
                empUID: normalizedEmpUID
            });
            return employeeProfileCache[cacheKey];
        }

        logEmployeeLookupInfo('Starting EmpUID lookup request', {
            empUID: normalizedEmpUID
        });

        employeeProfileCache[cacheKey] = fetch('./api/employee/' + normalizedEmpUID, {credentials: 'same-origin'})
            .then(function(response) {
                if (!response.ok) {
                    throw new Error('Employee lookup failed with status ' + response.status);
                }
                return response.json();
            })
            .then(function(data) {
                var employee = data && data.employee && data.employee.empUID ? data.employee : null;
                if (employee && employee.empUID) {
                    logEmployeeLookupInfo('EmpUID lookup resolved employee', {
                        empUID: normalizedEmpUID,
                        resolvedEmpUID: employee.empUID,
                        userName: employee.userName || null
                    });
                } else {
                    logEmployeeLookupDebug('EmpUID lookup returned no employee payload', {
                        empUID: normalizedEmpUID,
                        responseData: data
                    });
                }

                return employee;
            })
            .catch(function(err) {
                logEmployeeLookupDebug('EmpUID lookup request failed', {
                    empUID: normalizedEmpUID,
                    error: String(err && err.message ? err.message : err)
                });
                return null;
            });

        return employeeProfileCache[cacheKey];
    }

    function getEmployeeProfileByLogin(login) {
        var normalizedLogin = normalizeEmployeeLookupValue(login);
        if (!normalizedLogin) {
            return Promise.resolve(null);
        }

        var cacheKey = 'login:' + normalizedLogin.toLowerCase();
        if (employeeProfileCache[cacheKey]) {
            return employeeProfileCache[cacheKey];
        }

        function pickBestMatch(results) {
            var list = normalizeEmployeeResults(results);
            if (list.length === 0) {
                logEmployeeLookupDebug('Employee search returned no parsed rows', {
                    login: normalizedLogin,
                    rawType: typeof results,
                    rawKeys: results && typeof results === 'object' ? Object.keys(results).slice(0, 10) : []
                });
                return null;
            }

            function normalizeName(text) {
                return String(text || '')
                    .trim()
                    .toLowerCase()
                    .replace(/\s+/g, ' ')
                    .replace(/[^a-z0-9 ]+/g, '');
            }

            var normalizedLookup = normalizeName(normalizedLogin);

            var exactLogin = list.find(function(item) {
                return String(item && item.userName ? item.userName : '').trim().toLowerCase() === normalizedLogin.toLowerCase();
            });
            if (exactLogin) {
                logEmployeeLookupInfo('Matched employee by exact username', {
                    login: normalizedLogin,
                    empUID: exactLogin.empUID || null
                });
                return exactLogin;
            }

            var exactName = list.find(function(item) {
                var fullName = normalizeName((item && item.firstName ? item.firstName : '') + ' ' + (item && item.lastName ? item.lastName : ''));
                if (fullName === normalizedLookup) {
                    return true;
                }

                var reverseName = normalizeName((item && item.lastName ? item.lastName : '') + ' ' + (item && item.firstName ? item.firstName : ''));
                return reverseName === normalizedLookup;
            });

            if (exactName) {
                logEmployeeLookupInfo('Matched employee by exact full name', {
                    login: normalizedLogin,
                    empUID: exactName.empUID || null
                });
                return exactName;
            }

            var firstWithUID = list.find(function(item) {
                return Number(item && item.empUID ? item.empUID : 0) > 0;
            });

            if (firstWithUID) {
                logEmployeeLookupInfo('Selected first employee result containing empUID', {
                    login: normalizedLogin,
                    empUID: firstWithUID.empUID || null
                });
                return firstWithUID;
            }

            logEmployeeLookupDebug('Employee results returned without usable empUID', {
                login: normalizedLogin,
                resultCount: list.length,
                sample: list[0] || null,
                parsedRows: list.slice(0, 5).map(function(item) {
                    return {
                        empUID: item && item.empUID != null ? item.empUID : null,
                        userName: item && item.userName != null ? item.userName : null,
                        firstName: item && item.firstName != null ? item.firstName : null,
                        lastName: item && item.lastName != null ? item.lastName : null
                    };
                })
            });

            return list[0];
        }

        function fetchBySearchQuery() {
            var requestUrl = './api/?a=employee/search&q=' + encodeURIComponent(normalizedLogin) + '&indicatorID=&noLimit=0';

            logEmployeeLookupInfo('Executing employee search request', {
                login: normalizedLogin,
                requestUrl: requestUrl
            });

            return fetch(requestUrl, {credentials: 'same-origin'})
                .then(function(response) {
                    if (!response.ok) {
                        throw new Error('Employee fallback search failed with status ' + response.status);
                    }
                    return response.json();
                })
                .then(function(fallbackData) {
                    var parsedRows = normalizeEmployeeResults(fallbackData);
                    logEmployeeLookupInfo('Employee search response received', {
                        login: normalizedLogin,
                        requestUrl: requestUrl,
                        parsedRowCount: parsedRows.length,
                        sampleRow: parsedRows[0] || null
                    });

                    return pickBestMatch(fallbackData);
                });
        }

        employeeProfileCache[cacheKey] = fetchBySearchQuery()
            .catch(function(err) {
                logEmployeeLookupDebug('Login lookup request failed', {
                    login: normalizedLogin,
                    error: String(err && err.message ? err.message : err)
                });
                return null;
            });

        return employeeProfileCache[cacheKey];
    }

    function resolveEmployeeProfile(value) {
        var candidates = buildEmployeeLookupCandidates(value);
        if (candidates.length === 0) {
            logEmployeeLookupDebug('No lookup candidates generated from value', {
                inputValue: normalizeEmployeeLookupValue(value)
            });
            return Promise.resolve(null);
        }

        var empUIDCandidates = candidates.filter(function(candidate) {
            return /^#?\d+$/.test(candidate);
        });
        var loginCandidates = candidates.filter(function(candidate) {
            return !/^#?\d+$/.test(candidate);
        });

        if (empUIDCandidates.length === 0) {
            logEmployeeLookupDebug('No numeric empUID candidates found, trying login/name candidates', {
                inputValue: normalizeEmployeeLookupValue(value),
                candidates: loginCandidates
            });
        } else {
            logEmployeeLookupInfo('Attempting employee resolution from empUID candidates', {
                inputValue: normalizeEmployeeLookupValue(value),
                candidates: empUIDCandidates
            });
        }

        var chain = Promise.resolve(null);
        empUIDCandidates.forEach(function(candidate) {
            chain = chain.then(function(found) {
                if (found && found.empUID) {
                    return found;
                }

                logEmployeeLookupInfo('Trying empUID candidate', {
                    candidate: candidate,
                    inputValue: normalizeEmployeeLookupValue(value)
                });

                return getEmployeeProfileByEmpUID(candidate.replace(/^#/, ''));
            });
        });

        loginCandidates.forEach(function(candidate) {
            chain = chain.then(function(found) {
                if (found && found.empUID) {
                    return found;
                }

                logEmployeeLookupInfo('Trying login/name candidate', {
                    candidate: candidate,
                    inputValue: normalizeEmployeeLookupValue(value)
                });

                return getEmployeeProfileByLogin(candidate);
            });
        });

        return chain.then(function(found) {
            if (!found || !found.empUID) {
                logEmployeeLookupDebug('Unable to resolve employee profile from lookup value', {
                    inputValue: normalizeEmployeeLookupValue(value),
                    empUIDCandidates: empUIDCandidates,
                    loginCandidates: loginCandidates,
                    attemptedCandidateCount: empUIDCandidates.length + loginCandidates.length
                });
            } else {
                logEmployeeLookupInfo('Resolved employee profile from lookup value', {
                    inputValue: normalizeEmployeeLookupValue(value),
                    resolvedEmpUID: found.empUID,
                    resolvedUserName: found.userName || null
                });
            }

            return found;
        });
    }

    function renderEmployeeProfileCell(cellContainerID, label, value) {
        var cell = document.getElementById(cellContainerID);
        if (!cell) {
            return;
        }

        var displayLabel = String(label || 'N/A');
        cell.textContent = displayLabel;

        logEmployeeLookupInfo('Rendering employee profile cell', {
            cellContainerID: cellContainerID,
            label: displayLabel,
            lookupValue: normalizeEmployeeLookupValue(value)
        });

        resolveEmployeeProfile(value).then(function(employee) {
            if ((!employee || !employee.empUID) && normalizeEmployeeLookupValue(label) !== normalizeEmployeeLookupValue(value)) {
                logEmployeeLookupInfo('Primary lookup failed, retrying with label value', {
                    cellContainerID: cellContainerID,
                    label: normalizeEmployeeLookupValue(label)
                });
                return resolveEmployeeProfile(label);
            }

            return employee;
        }).then(function(employee) {
            if (!employee || !employee.empUID) {
                if (displayLabel !== 'N/A') {
                    cell.innerHTML = escapeHtml(displayLabel) + '<span class="privacy-no-uid">(No UID)</span>';
                }

                logEmployeeLookupDebug('Leaving plain text label (no profile resolved)', {
                    cellContainerID: cellContainerID,
                    label: displayLabel,
                    lookupValue: normalizeEmployeeLookupValue(value)
                });
                return;
            }

            logEmployeeLookupInfo('Rendering employee profile link', {
                cellContainerID: cellContainerID,
                label: displayLabel,
                resolvedEmpUID: employee.empUID
            });

            logEmployeeLookupInfo('Associated lookup value to empUID', {
                cellContainerID: cellContainerID,
                label: displayLabel,
                lookupValue: normalizeEmployeeLookupValue(value),
                resolvedEmpUID: employee.empUID,
                resolvedUserName: employee.userName || null
            });

            renderEmployeeLink(cellContainerID, displayLabel, employee.empUID);
        });
    }

    function initPrivacyGrids() {
        if (typeof LeafFormGrid === 'undefined') {
            return;
        }

        if (!unverifiedSitesGrid) {
            unverifiedSitesGrid = new LeafFormGrid('privacy-unverified-sites-grid', {readOnly: true});
            unverifiedSitesGrid.hideIndex();
            unverifiedSitesGrid.disableVirtualHeader();
            unverifiedSitesGrid.setHeaders([
                {
                    name: 'Site Name',
                    indicatorID: 'site_name',
                    callback: function(data) {
                        var row = unverifiedSitesGrid.getDataByIndex(data.index);
                        setCellText(data.cellContainerID, row.site_name || 'N/A');
                    }
                },
                {
                    name: 'Site URL',
                    indicatorID: 'site_url',
                    callback: function(data) {
                        var row = unverifiedSitesGrid.getDataByIndex(data.index);
                        if (!row.site_url) {
                            setCellText(data.cellContainerID, 'N/A');
                            return;
                        }

                        setCellHtml(data.cellContainerID,
                            '<a href="' + escapeHtml(row.site_url) + '" target="_blank" rel="noopener noreferrer">' + escapeHtml(row.site_url) + '</a>'
                        );
                    }
                },
                {
                    name: 'Test Site',
                    indicatorID: 'is_test_site',
                    callback: function(data) {
                        var row = unverifiedSitesGrid.getDataByIndex(data.index);
                        setCellText(data.cellContainerID, row.is_test_site || 'No');
                    }
                },
                {
                    name: 'Primary Admin',
                    indicatorID: 'primary_admin',
                    callback: function(data) {
                        var row = unverifiedSitesGrid.getDataByIndex(data.index);
                        renderEmployeeProfileCell(data.cellContainerID, row.primary_admin || 'N/A', row.primary_admin_lookup || row.primary_admin);
                    }
                }
            ]);
        }

        if (!pendingSitesGrid) {
            pendingSitesGrid = new LeafFormGrid('privacy-pending-sites-grid', {readOnly: true});
            pendingSitesGrid.hideIndex();
            pendingSitesGrid.disableVirtualHeader();
            pendingSitesGrid.setHeaders([
                {
                    name: 'Record ID',
                    indicatorID: 'leaf_secure_record_id',
                    callback: function(data) {
                        var row = pendingSitesGrid.getDataByIndex(data.index);
                        if (!row.leaf_secure_record_id || !row.site_path) {
                            setCellText(data.cellContainerID, 'N/A');
                            return;
                        }

                        setCellHtml(data.cellContainerID,
                            '<a href="https://' + escapeHtml(window.location.host + row.site_path) + '/index.php?a=printview&amp;recordID=' + encodeURIComponent(row.leaf_secure_record_id) + '" target="_blank" rel="noopener noreferrer">' + escapeHtml(row.leaf_secure_record_id) + '</a>'
                        );
                    }
                },
                {
                    name: 'Date Submitted',
                    indicatorID: 'dateSubmittedSort',
                    callback: function(data) {
                        var row = pendingSitesGrid.getDataByIndex(data.index);
                        setCellText(data.cellContainerID, row.dateSubmittedDisplay || 'No certification request created yet');
                    }
                },
                {
                    name: 'Cert Type',
                    indicatorID: 'cert_type',
                    callback: function(data) {
                        var row = pendingSitesGrid.getDataByIndex(data.index);
                        setCellText(data.cellContainerID, row.cert_type || 'Initial');
                    }
                },
                {
                    name: 'Site URL',
                    indicatorID: 'site_url',
                    callback: function(data) {
                        var row = pendingSitesGrid.getDataByIndex(data.index);
                        if (!row.site_url) {
                            setCellText(data.cellContainerID, 'N/A');
                            return;
                        }
                        setCellHtml(data.cellContainerID,
                            '<a href="' + escapeHtml(row.site_url) + '" target="_blank" rel="noopener noreferrer">' + escapeHtml(row.site_url) + '</a>'
                        );
                    }
                },
                {
                    name: 'Test Site',
                    indicatorID: 'is_test_site',
                    callback: function(data) {
                        var row = pendingSitesGrid.getDataByIndex(data.index);
                        setCellText(data.cellContainerID, row.is_test_site || 'No');
                    }
                },
                {
                    name: 'Primary Admin',
                    indicatorID: 'primary_admin',
                    callback: function(data) {
                        var row = pendingSitesGrid.getDataByIndex(data.index);
                        renderEmployeeProfileCell(data.cellContainerID, row.primary_admin || 'N/A', row.primary_admin_lookup || row.primary_admin);
                    }
                },
                {
                    name: 'Privacy Officer',
                    indicatorID: 'privacy_officer',
                    callback: function(data) {
                        var row = pendingSitesGrid.getDataByIndex(data.index);
                        renderEmployeeProfileCell(data.cellContainerID, row.privacy_officer || 'N/A', row.privacy_officer_lookup || row.privacy_officer);
                    }
                },
                {
                    name: 'Take Action',
                    indicatorID: 'take_action',
                    sortable: false,
                    callback: function(data) {
                        var row = pendingSitesGrid.getDataByIndex(data.index);
                        if (!row.take_action || !row.leaf_secure_record_id || !row.site_path) {
                            setCellText(data.cellContainerID, 'N/A');
                            return;
                        }
                        setCellHtml(data.cellContainerID,
                            '<a href="https://' + escapeHtml(window.location.host + row.site_path) + '/index.php?a=printview&amp;recordID=' + encodeURIComponent(row.leaf_secure_record_id) + '" class="buttonNorm" target="_blank" rel="noopener noreferrer" style="text-align: center; font-weight: bold; white-space: normal; display: inline-block; color: inherit; text-decoration: none;">Take Action</a>'
                        );
                    }
                }
            ]);
        }

        if (!certifiedSitesGrid) {
            certifiedSitesGrid = new LeafFormGrid('privacy-certified-sites-grid', {readOnly: true});
            certifiedSitesGrid.hideIndex();
            certifiedSitesGrid.disableVirtualHeader();
            certifiedSitesGrid.setHeaders([
                {
                    name: 'Record ID',
                    indicatorID: 'leaf_secure_record_id',
                    callback: function(data) {
                        var row = certifiedSitesGrid.getDataByIndex(data.index);
                        if (!row.leaf_secure_record_id || !row.site_path) {
                            setCellText(data.cellContainerID, 'N/A');
                            return;
                        }

                        setCellHtml(data.cellContainerID,
                            '<a href="https://' + escapeHtml(window.location.host + row.site_path) + '/index.php?a=printview&amp;recordID=' + encodeURIComponent(row.leaf_secure_record_id) + '" target="_blank" rel="noopener noreferrer">' + escapeHtml(row.leaf_secure_record_id) + '</a>'
                        );
                    }
                },
                {
                    name: 'Date Approved',
                    indicatorID: 'dateApprovedSort',
                    callback: function(data) {
                        var row = certifiedSitesGrid.getDataByIndex(data.index);
                        setCellText(data.cellContainerID, row.dateApprovedDisplay || 'N/A');
                    }
                },
                {
                    name: 'Site URL',
                    indicatorID: 'site_url',
                    callback: function(data) {
                        var row = certifiedSitesGrid.getDataByIndex(data.index);
                        if (!row.site_url) {
                            setCellText(data.cellContainerID, 'N/A');
                            return;
                        }
                        setCellHtml(data.cellContainerID,
                            '<a href="' + escapeHtml(row.site_url) + '" target="_blank" rel="noopener noreferrer">' + escapeHtml(row.site_url) + '</a>'
                        );
                    }
                },
                {
                    name: 'Test Site',
                    indicatorID: 'is_test_site',
                    callback: function(data) {
                        var row = certifiedSitesGrid.getDataByIndex(data.index);
                        setCellText(data.cellContainerID, row.is_test_site || 'No');
                    }
                },
                {
                    name: 'Primary Admin',
                    indicatorID: 'primary_admin',
                    callback: function(data) {
                        var row = certifiedSitesGrid.getDataByIndex(data.index);
                        renderEmployeeProfileCell(data.cellContainerID, row.primary_admin || 'N/A', row.primary_admin_lookup || row.primary_admin);
                    }
                },
                {
                    name: 'Privacy Officer',
                    indicatorID: 'privacy_officer',
                    callback: function(data) {
                        var row = certifiedSitesGrid.getDataByIndex(data.index);
                        renderEmployeeProfileCell(data.cellContainerID, row.privacy_officer || 'N/A', row.privacy_officer_lookup || row.privacy_officer);
                    }
                }
            ]);
        }
    }

    function ensureLeadingSlash(path) {
        var normalized = String(path || '').trim();
        if (!normalized) {
            return '';
        }
        if (normalized.charAt(0) !== '/') {
            normalized = '/' + normalized;
        }
        return normalized.replace(/\/+$/, '');
    }

    function buildPortalBaseCandidates(sitePath) {
        var normalized = ensureLeadingSlash(sitePath);
        if (!normalized) {
            return [];
        }

        var pathParts = String(window.location.pathname || '')
            .split('/')
            .filter(function(part) {
                return !!part;
            });
        var currentTopLevelPrefix = pathParts.length > 0 ? '/' + pathParts[0] : '';

        // Prefer likely request-portal roots first to minimize failed network probes.
        var candidates = [
            normalized + '/LEAF_Request_Portal',
            normalized,
            normalized + '_Request_Portal'
        ];

        // In some deployments the portal lives under an environment prefix (e.g. /Academy/Demo2).
        if (currentTopLevelPrefix && normalized.indexOf(currentTopLevelPrefix + '/') !== 0) {
            var prefixed = currentTopLevelPrefix + normalized;
            candidates.push(prefixed);
            candidates.push(prefixed + '/LEAF_Request_Portal');
        }

        // Some environments use sibling *_Request_Portal path naming.
        if (!/_Request_Portal$/i.test(normalized) && !/\/LEAF_Request_Portal$/i.test(normalized)) {
            if (currentTopLevelPrefix && normalized.indexOf(currentTopLevelPrefix + '/') !== 0) {
                candidates.push(currentTopLevelPrefix + normalized + '_Request_Portal');
            }
        }

        var deduped = [];
        var seen = {};
        for (var i = 0; i < candidates.length; i += 1) {
            var item = candidates[i].replace(/\/+$/, '');
            if (!item || seen[item]) {
                continue;
            }
            seen[item] = true;
            deduped.push(item);
        }

        return deduped;
    }

    function buildLeafSecureQuery(sitePath) {
        var query = new LeafFormQuery();
        query.setRootURL('https://' + window.location.host + ensureLeadingSlash(sitePath) + '/');
        query.addTerm('categoryID', '=', 'leaf_secure');
        query.addTerm('deleted', '=', 0);
        query.join('action_history');
        query.getData([-1, -4]);
        query.setExtraParams('&x-filterData=recordID,submitted,lastStatus,title,action_history.time,action_history.actionTextPasttense,action_history.actionType');
        return query;
    }

    var portalBaseCache = {};
    var failedPortalBaseCache = {};
    var portalFetchCache = {};
    var testSiteInferenceCache = {};

    function buildPortalAbsoluteUrl(portalBasePath) {
        var normalized = ensureLeadingSlash(portalBasePath);
        return 'https://' + window.location.host + normalized + '/';
    }

    function buildPortalApiEndpoint(portalBasePath, endpoint) {
        var normalizedEndpoint = String(endpoint || '').replace(/^\/+/, '');
        return buildPortalAbsoluteUrl(portalBasePath) + normalizedEndpoint;
    }

    async function fetchPortalJSON(portalBasePath, endpoint) {
        var cacheKey = portalBasePath + '::' + endpoint;
        if (portalFetchCache[cacheKey]) {
            return portalFetchCache[cacheKey];
        }

        portalFetchCache[cacheKey] = fetch(buildPortalApiEndpoint(portalBasePath, endpoint), {credentials: 'same-origin'})
            .then(function(response) {
                if (!response.ok) {
                    throw new Error('Portal API request failed for ' + endpoint + ' with status ' + response.status);
                }
                return response.json();
            });

        return portalFetchCache[cacheKey];
    }

    async function fetchHasSensitiveFields(portalBasePath) {
        try {
            var indicators = await fetchPortalJSON(portalBasePath, 'api/form/indicator/list?x-filterData=indicatorID,is_sensitive,categoryID');
            if (!Array.isArray(indicators)) {
                return false;
            }

            return indicators.some(function(item) {
                return String(item && item.is_sensitive ? item.is_sensitive : '0') === '1';
            });
        } catch (err) {
            return false;
        }
    }

    async function fetchSiteSettings(portalBasePath) {
        try {
            return await fetchPortalJSON(portalBasePath, 'api/system/settings');
        } catch (err) {
            return {};
        }
    }

    async function fetchPrimaryAdminInfo(portalBasePath) {
        try {
            var primaryAdmin = await fetchPortalJSON(portalBasePath, 'api/system/primaryadmin');
            if (!primaryAdmin || Array.isArray(primaryAdmin)) {
                return null;
            }

            if (typeof primaryAdmin === 'string') {
                return {
                    label: primaryAdmin,
                    lookup: primaryAdmin
                };
            }

            var fullName = String((primaryAdmin.firstName || '') + ' ' + (primaryAdmin.lastName || '')).trim();
            var label = fullName || primaryAdmin.userName || 'N/A';
            return {
                label: label,
                lookup: primaryAdmin.empUID || primaryAdmin.userName || label
            };
        } catch (err) {
            return null;
        }
    }

    function normalizeAbsoluteUrlForCompare(url) {
        var value = String(url || '').trim();
        if (!value) {
            return '';
        }

        var normalized = value;
        if (!/^https?:\/\//i.test(normalized)) {
            normalized = 'https://' + normalized.replace(/^\/+/, '');
        }

        try {
            var parsed = new URL(normalized);
            var pathname = parsed.pathname.replace(/\/+$/, '');
            return (parsed.origin + pathname + '/').toLowerCase();
        } catch (err) {
            return normalized.toLowerCase().replace(/\/+$/, '/') ;
        }
    }

    function inferTestSiteByName(siteName, portalBasePath) {
        var testPattern = /(^|[^a-z])(test|qa|dev|demo|training|sandbox)([^a-z]|$)/i;
        return testPattern.test(String(siteName || '')) || testPattern.test(String(portalBasePath || ''));
    }

    async function inferIsTestSite(site, portalBasePath, siteSettings) {
        var cacheKey = String(portalBasePath || '');
        if (testSiteInferenceCache[cacheKey] !== undefined) {
            return testSiteInferenceCache[cacheKey];
        }

        var fallback = inferTestSiteByName(site && site.site_name, portalBasePath);
        var siteType = String(siteSettings && siteSettings.siteType ? siteSettings.siteType : '').toLowerCase();

        if (siteType === 'national_subordinate') {
            var linkedPrimary = String(siteSettings && siteSettings.national_linkedPrimary ? siteSettings.national_linkedPrimary : '').trim();
            if (linkedPrimary) {
                try {
                    var primaryPathname = new URL(linkedPrimary).pathname.replace(/\/+$/, '');
                    var primarySettings = await fetchPortalJSON(primaryPathname, 'api/system/settings');
                    var subordinateList = String(primarySettings && primarySettings.national_linkedSubordinateList ? primarySettings.national_linkedSubordinateList : '');
                    var firstSubordinate = subordinateList
                        .split(/\r?\n/)
                        .map(function(item) {
                            return item.trim();
                        })
                        .filter(function(item) {
                            return !!item;
                        })[0] || '';

                    if (firstSubordinate) {
                        var currentAbsolute = normalizeAbsoluteUrlForCompare(buildPortalAbsoluteUrl(portalBasePath));
                        var firstAbsolute = normalizeAbsoluteUrlForCompare(firstSubordinate);
                        var inferred = firstAbsolute !== '' && currentAbsolute === firstAbsolute;
                        testSiteInferenceCache[cacheKey] = inferred;
                        return inferred;
                    }
                } catch (err) {
                    // Fall through to heuristic.
                }
            }
        }

        testSiteInferenceCache[cacheKey] = fallback;
        return fallback;
    }

    async function resolvePortalBasePath(sitePath) {
        var key = String(sitePath || '');
        if (portalBaseCache[key]) {
            return portalBaseCache[key];
        }

        var candidates = buildPortalBaseCandidates(sitePath);
        if (candidates.length === 0) {
            throw new Error('Unable to resolve portal base path: empty site path.');
        }

        for (var i = 0; i < candidates.length; i += 1) {
            var candidate = candidates[i];

            if (failedPortalBaseCache[candidate]) {
                continue;
            }

            try {
                var probeQuery = buildLeafSecureQuery(candidate);
                await probeQuery.execute();
                portalBaseCache[key] = candidate;
                return candidate;
            } catch (err) {
                failedPortalBaseCache[candidate] = true;
                // Continue trying other candidate paths.
            }
        }

        throw new Error('Unable to resolve working portal API path for site: ' + sitePath);
    }

    async function fetchLeafSecureRecords(sitePath) {
        var portalBasePath = await resolvePortalBasePath(sitePath);
        var query = buildLeafSecureQuery(portalBasePath);
        var payload = await query.execute();
        return {
            records: Object.values(payload || {}),
            portalBasePath: portalBasePath
        };
    }

    function readQueryValue(row, indicatorID) {
        var indicatorKey = String(indicatorID);
        var sources = [row, row && row.s1, row && row.data];
        var lookupKeys = [indicatorKey, 'id' + indicatorKey];

        for (var i = 0; i < sources.length; i += 1) {
            var source = sources[i];
            if (!source || typeof source !== 'object') {
                continue;
            }

            for (var j = 0; j < lookupKeys.length; j += 1) {
                var key = lookupKeys[j];
                if (source[key] != null) {
                    return source[key];
                }
            }
        }

        return null;
    }

    function getApprovalTimestampFromHistory(history) {
        if (!Array.isArray(history) || history.length === 0) {
            return null;
        }

        var approval = history.find(function(item) {
            return String(item && item.actionTextPasttense ? item.actionTextPasttense : '').trim().toLowerCase() === 'approved';
        });

        if (!approval) {
            approval = history.find(function(item) {
                var actionType = String(item && item.actionType ? item.actionType : '').trim().toLowerCase();
                return actionType === 'approve' || actionType === 'concur';
            });
        }

        if (!approval || !approval.time) {
            return null;
        }

        var ts = Number(approval.time);
        return Number.isFinite(ts) && ts > 0 ? ts : null;
    }

    function getLatestRecord(records) {
        var submittedRecords = records.filter(function(item) {
            return Number(item && item.submitted ? item.submitted : 0) > 0;
        });

        var source = submittedRecords.length > 0 ? submittedRecords : records;
        source.sort(function(a, b) {
            var submitA = Number(a && a.submitted ? a.submitted : 0);
            var submitB = Number(b && b.submitted ? b.submitted : 0);
            if (submitA !== submitB) {
                return submitB - submitA;
            }
            return Number(b && b.recordID ? b.recordID : 0) - Number(a && a.recordID ? a.recordID : 0);
        });

        return source.length > 0 ? source[0] : null;
    }

    function getApprovedRecords(records) {
        if (!Array.isArray(records) || records.length === 0) {
            return [];
        }

        var approved = records.filter(function(item) {
            if (!item || !item.recordID) {
                return false;
            }

            if (isApprovedStatus(item.lastStatus || item.status)) {
                return true;
            }

            return getApprovalTimestampFromHistory(item.action_history) !== null;
        });

        approved.sort(function(a, b) {
            var approvedA = Number(getApprovalTimestampFromHistory(a.action_history) || 0);
            var approvedB = Number(getApprovalTimestampFromHistory(b.action_history) || 0);
            if (approvedA !== approvedB) {
                return approvedB - approvedA;
            }

            return Number(b.recordID || 0) - Number(a.recordID || 0);
        });

        return approved;
    }

    function isRecordApproved(record) {
        if (!record) {
            return false;
        }

        if (isApprovedStatus(record.lastStatus || record.status)) {
            return true;
        }

        return getApprovalTimestampFromHistory(record.action_history) !== null;
    }

    async function hydrateSiteDetails(site) {
        var sitePath = site.site_path;
        if (!sitePath) {
            return null;
        }

        var recordsResult = await fetchLeafSecureRecords(sitePath);
        var records = recordsResult.records;
        var portalBasePath = recordsResult.portalBasePath;
        var hasLeafSecureRequest = records.length > 0;

        var metadata = await Promise.all([
            fetchHasSensitiveFields(portalBasePath),
            fetchSiteSettings(portalBasePath),
            fetchPrimaryAdminInfo(portalBasePath)
        ]);

        var hasSensitiveFields = metadata[0] === true;
        var siteSettings = metadata[1] || {};
        var primaryAdminInfo = metadata[2];
        var isTestSite = site && site.launchpad_is_test_site !== null && site.launchpad_is_test_site !== undefined
            ? site.launchpad_is_test_site === true
            : await inferIsTestSite(site, portalBasePath, siteSettings);

        function resolvePrimaryAdmin(defaultLabel, defaultLookup) {
            if (defaultLabel) {
                return {
                    label: defaultLabel,
                    lookup: defaultLookup || defaultLabel
                };
            }

            if (primaryAdminInfo && primaryAdminInfo.label) {
                return {
                    label: primaryAdminInfo.label,
                    lookup: primaryAdminInfo.lookup || primaryAdminInfo.label
                };
            }

            return {
                label: 'N/A',
                lookup: null
            };
        }

        if (records.length === 0) {
            var fallbackAdmin = resolvePrimaryAdmin(null, null);
            return {
                site_name: site.site_name || 'N/A',
                site_path: portalBasePath,
                primary_admin: fallbackAdmin.label,
                primary_admin_lookup: fallbackAdmin.lookup,
                privacy_officer: 'N/A',
                privacy_officer_lookup: null,
                dateSubmitted: null,
                leaf_secure_record_id: null,
                has_leaf_secure_request: hasLeafSecureRequest,
                has_sensitive_fields: hasSensitiveFields,
                is_test_site: isTestSite,
                has_current_pending_request: false,
                pending_records: [],
                certified_records: [],
                certified: false,
                dateApproved: null
            };
        }

        var latestRecord = getLatestRecord(records);
        if (!latestRecord || !latestRecord.recordID) {
            var noRecordAdmin = resolvePrimaryAdmin(null, null);
            return {
                site_name: site.site_name || 'N/A',
                site_path: portalBasePath,
                primary_admin: noRecordAdmin.label,
                primary_admin_lookup: noRecordAdmin.lookup,
                privacy_officer: 'N/A',
                privacy_officer_lookup: null,
                dateSubmitted: null,
                leaf_secure_record_id: null,
                has_leaf_secure_request: hasLeafSecureRequest,
                has_sensitive_fields: hasSensitiveFields,
                is_test_site: isTestSite,
                has_current_pending_request: false,
                pending_records: [],
                certified_records: [],
                certified: false,
                dateApproved: null
            };
        }

        var recordID = latestRecord.recordID;
        var lastStatus = String(latestRecord.lastStatus || latestRecord.status || '').trim();
        var certified = isApprovedStatus(lastStatus);
        var dateApproved = certified ? getApprovalTimestampFromHistory(latestRecord.action_history) : null;
        var privacyOfficer = readQueryValue(latestRecord, -1);
        var primaryAdmin = readQueryValue(latestRecord, -4);
        var resolvedPrimaryAdmin = resolvePrimaryAdmin(primaryAdmin, primaryAdmin);
        var submitted = Number(latestRecord.submitted || 0) > 0 ? Number(latestRecord.submitted) : null;
        var submittedRecords = records.filter(function(item) {
            return item && item.recordID && Number(item.submitted || 0) > 0;
        });
        var pendingRecordsSource = records.filter(function(item) {
            return item && item.recordID && !isRecordApproved(item);
        });

        var approvedCompletionTimes = submittedRecords
            .filter(function(item) {
                return isRecordApproved(item);
            })
            .map(function(item) {
                return {
                    recordID: item.recordID,
                    approvedTime: Number(getApprovalTimestampFromHistory(item.action_history) || 0)
                };
            })
            .filter(function(item) {
                return item.approvedTime > 0;
            });

        var hasCurrentPendingRequest = pendingRecordsSource.length > 0;

        var earliestPendingRecord = pendingRecordsSource.slice().sort(function(a, b) {
            var submittedA = Number(a && a.submitted ? a.submitted : 0);
            var submittedB = Number(b && b.submitted ? b.submitted : 0);
            if (submittedA !== submittedB) {
                return submittedA - submittedB;
            }

            return Number(a && a.recordID ? a.recordID : 0) - Number(b && b.recordID ? b.recordID : 0);
        })[0] || null;
        var initialPendingRecordID = earliestPendingRecord && earliestPendingRecord.recordID ? earliestPendingRecord.recordID : null;

        var pendingRecords = pendingRecordsSource
            .sort(function(a, b) {
                var submittedA = Number(a && a.submitted ? a.submitted : 0);
                var submittedB = Number(b && b.submitted ? b.submitted : 0);
                if (submittedA !== submittedB) {
                    return submittedB - submittedA;
                }

                return Number(b && b.recordID ? b.recordID : 0) - Number(a && a.recordID ? a.recordID : 0);
            })
            .map(function(item) {
                var itemPrimaryAdmin = readQueryValue(item, -4);
                var itemResolvedPrimaryAdmin = resolvePrimaryAdmin(itemPrimaryAdmin, itemPrimaryAdmin);
                var itemPrivacyOfficer = readQueryValue(item, -1);
                var itemSubmitted = Number(item.submitted || 0) > 0 ? Number(item.submitted) : null;
                var isFirstPendingRecordForSite = initialPendingRecordID !== null && initialPendingRecordID === item.recordID;
                var hasPriorCompletedRequest = approvedCompletionTimes.some(function(approvedItem) {
                    return approvedItem.recordID !== item.recordID
                        && itemSubmitted !== null
                        && approvedItem.approvedTime < itemSubmitted;
                });

                return {
                    leaf_secure_record_id: item.recordID,
                    dateSubmitted: itemSubmitted,
                    site_path: portalBasePath,
                    is_test_site: isTestSite,
                    primary_admin: itemResolvedPrimaryAdmin.label,
                    primary_admin_lookup: itemResolvedPrimaryAdmin.lookup,
                    privacy_officer: itemPrivacyOfficer || 'N/A',
                    privacy_officer_lookup: itemPrivacyOfficer || null,
                    cert_type: isFirstPendingRecordForSite && !hasPriorCompletedRequest ? 'Initial' : 'Recertification',
                    is_pending: !isRecordApproved(item)
                };
            });
        var approvedRecords = getApprovedRecords(records).map(function(item) {
            var approvedPrimaryAdmin = readQueryValue(item, -4);
            var approvedResolvedPrimaryAdmin = resolvePrimaryAdmin(approvedPrimaryAdmin, approvedPrimaryAdmin);
            var approvedPrivacyOfficer = readQueryValue(item, -1);
            return {
                leaf_secure_record_id: item.recordID,
                dateApproved: getApprovalTimestampFromHistory(item.action_history),
                primary_admin: approvedResolvedPrimaryAdmin.label,
                primary_admin_lookup: approvedResolvedPrimaryAdmin.lookup,
                privacy_officer: approvedPrivacyOfficer || 'N/A',
                privacy_officer_lookup: approvedPrivacyOfficer || null
            };
        });

        return {
            site_name: site.site_name || 'N/A',
            site_path: portalBasePath,
            primary_admin: resolvedPrimaryAdmin.label,
            primary_admin_lookup: resolvedPrimaryAdmin.lookup,
            privacy_officer: privacyOfficer || 'N/A',
            privacy_officer_lookup: privacyOfficer || null,
            dateSubmitted: submitted,
            leaf_secure_record_id: recordID,
            has_leaf_secure_request: hasLeafSecureRequest,
            has_sensitive_fields: hasSensitiveFields,
            is_test_site: isTestSite,
            has_current_pending_request: hasCurrentPendingRequest,
            pending_records: pendingRecords,
            certified_records: approvedRecords,
            certified: certified,
            dateApproved: dateApproved
        };
    }

    function renderPrivacyTables(rows) {
        if (!unverifiedSitesGrid || !pendingSitesGrid || !certifiedSitesGrid) {
            return;
        }

        var unverifiedRows = rows.filter(function(row) {
            return row && row.has_sensitive_fields === true && row.has_leaf_secure_request !== true;
        });

        var pendingRows = [];
        rows.forEach(function(row) {
            if (!row || row.has_current_pending_request !== true) {
                return;
            }

            if (!Array.isArray(row.pending_records) || row.pending_records.length === 0) {
                return;
            }

            row.pending_records.forEach(function(pendingRecord) {
                pendingRows.push({
                    site_path: pendingRecord.site_path || row.site_path || '',
                    is_test_site: pendingRecord.is_test_site === true,
                    primary_admin: pendingRecord.primary_admin || row.primary_admin || 'N/A',
                    primary_admin_lookup: pendingRecord.primary_admin_lookup || row.primary_admin_lookup || null,
                    privacy_officer: pendingRecord.privacy_officer || row.privacy_officer || 'N/A',
                    privacy_officer_lookup: pendingRecord.privacy_officer_lookup || row.privacy_officer_lookup || null,
                    leaf_secure_record_id: pendingRecord.leaf_secure_record_id || null,
                    dateSubmitted: pendingRecord.dateSubmitted || null,
                    cert_type: pendingRecord.cert_type || 'Initial',
                    is_pending: pendingRecord.is_pending === true
                });
            });
        });
        var certifiedRows = [];
        rows.forEach(function(row) {
            if (!row || !Array.isArray(row.certified_records) || row.certified_records.length === 0) {
                return;
            }

            row.certified_records.forEach(function(certifiedRecord) {
                certifiedRows.push({
                    site_path: row.site_path || '',
                    is_test_site: row.is_test_site === true,
                    primary_admin: certifiedRecord.primary_admin || row.primary_admin || 'N/A',
                    primary_admin_lookup: certifiedRecord.primary_admin_lookup || row.primary_admin_lookup || null,
                    privacy_officer: certifiedRecord.privacy_officer || row.privacy_officer || 'N/A',
                    privacy_officer_lookup: certifiedRecord.privacy_officer_lookup || row.privacy_officer_lookup || null,
                    leaf_secure_record_id: certifiedRecord.leaf_secure_record_id || null,
                    dateApproved: certifiedRecord.dateApproved || null
                });
            });
        });

        var unverifiedData = unverifiedRows.map(function(row, index) {
            var siteUrl = row.site_path ? 'https://' + window.location.host + row.site_path : '';
            return {
                recordID: 'unverified-' + (row.site_path || index),
                site_name: row.site_name || 'N/A',
                site_url: siteUrl,
                is_test_site: row.is_test_site === true ? 'Yes' : 'No',
                primary_admin: row.primary_admin || 'N/A',
                primary_admin_lookup: row.primary_admin_lookup || null
            };
        });

        var pendingData = pendingRows.map(function(row, index) {
            var siteUrl = row.site_path ? 'https://' + window.location.host + row.site_path : '';
            return {
                recordID: row.leaf_secure_record_id || ('pending-' + index),
                dateSubmittedSort: Number(row.dateSubmitted || 0),
                dateSubmittedDisplay: row.dateSubmitted ? formatUnixTimestamp(row.dateSubmitted) : 'Not yet submitted',
                cert_type: row.cert_type || 'Initial',
                site_url: siteUrl,
                is_test_site: row.is_test_site === true ? 'Yes' : 'No',
                primary_admin: row.primary_admin || 'N/A',
                primary_admin_lookup: row.primary_admin_lookup || null,
                privacy_officer: row.privacy_officer || 'N/A',
                privacy_officer_lookup: row.privacy_officer_lookup || null,
                leaf_secure_record_id: row.leaf_secure_record_id || null,
                site_path: row.site_path || '',
                take_action: row.leaf_secure_record_id && row.dateSubmitted ? 1 : 0
            };
        });

        var certifiedData = certifiedRows.map(function(row, index) {
            var siteUrl = row.site_path ? 'https://' + window.location.host + row.site_path : '';
            return {
                recordID: row.leaf_secure_record_id || ('certified-' + index),
                leaf_secure_record_id: row.leaf_secure_record_id || null,
                site_path: row.site_path || '',
                dateApprovedSort: Number(row.dateApproved || 0),
                dateApprovedDisplay: row.dateApproved ? formatUnixTimestamp(row.dateApproved) : 'N/A',
                site_url: siteUrl,
                is_test_site: row.is_test_site === true ? 'Yes' : 'No',
                primary_admin: row.primary_admin || 'N/A',
                primary_admin_lookup: row.primary_admin_lookup || null,
                privacy_officer: row.privacy_officer || 'N/A'
                ,privacy_officer_lookup: row.privacy_officer_lookup || null
            };
        });

        toggleEmptyMessage('privacy-unverified-sites-empty', unverifiedData.length === 0);
        toggleEmptyMessage('privacy-pending-sites-empty', pendingData.length === 0);
        toggleEmptyMessage('privacy-certified-sites-empty', certifiedData.length === 0);

        unverifiedSitesGrid.setData(unverifiedData);
        unverifiedSitesGrid.renderBody();

        pendingSitesGrid.setData(pendingData);
        pendingSitesGrid.renderBody();

        certifiedSitesGrid.setData(certifiedData);
        certifiedSitesGrid.renderBody();
    }

    async function hydrateSitesWithConcurrency(sites, concurrency, onProgress) {
        var hydrated = [];
        var nextIndex = 0;
        var processedCount = 0;
        var workerCount = Math.max(1, Math.min(Number(concurrency || 1), sites.length || 1));

        async function worker() {
            while (true) {
                var index = nextIndex;
                nextIndex += 1;

                if (index >= sites.length) {
                    return;
                }

                var site = sites[index];
                try {
                    var siteData = await hydrateSiteDetails(site);
                    if (siteData !== null) {
                        hydrated.push(siteData);
                    }
                } catch (err) {
                    console.warn('Site hydration failed:', site, err);
                }

                processedCount += 1;

                if (typeof onProgress === 'function') {
                    onProgress({
                        rows: hydrated.slice(),
                        processed: processedCount,
                        total: sites.length
                    });
                }
            }
        }

        var workers = [];
        for (var i = 0; i < workerCount; i += 1) {
            workers.push(worker());
        }

        await Promise.all(workers);
        return hydrated;
    }

    document.addEventListener('DOMContentLoaded', function() {
        var facilityRootDirectory = '<!--{$facilityRootDirectory|default:""|escape:"javascript"}-->';
        var loadingState = document.getElementById('pageloadIndicator');
        var loadingText = document.getElementById('pageloadStatusText');
        var dashboardResults = document.getElementById('privacy-dashboard-results');

        function setLoadingState(isLoading, statusText) {
            if (loadingState) {
                if (isLoading) {
                    loadingState.style.visibility = 'visible';
                    loadingState.style.display = 'block';
                } else {
                    loadingState.style.visibility = 'hidden';
                    loadingState.style.display = 'none';
                }
                loadingState.setAttribute('aria-busy', isLoading ? 'true' : 'false');
            }

            if (loadingText && statusText) {
                loadingText.textContent = statusText;
            }

            if (dashboardResults) {
                dashboardResults.classList.toggle('is-loading', !!isLoading);
            }
        }

        if (typeof LeafFormQuery === 'undefined') {
            console.error('LeafFormQuery is not available.');
            return;
        }

        if (typeof LeafFormGrid === 'undefined') {
            console.error('LeafFormGrid is not available.');
            return;
        }

        initPrivacyGrids();

        setLoadingState(true, 'Loading site data...');

        fetchLaunchpadSitesFromReportBuilder(facilityRootDirectory)
            .then(async function(sites) {
                // Render incrementally so users see rows as soon as site results arrive.
                var hydrated = await hydrateSitesWithConcurrency(sites, 4, function(progress) {
                    renderPrivacyTables(progress.rows);
                    setLoadingState(true, 'Loading site data (' + progress.rows.length + ' sites found)...');
                });

                renderPrivacyTables(hydrated);
                setLoadingState(false);
            })
            .catch(function(error) {
                setLoadingState(false);
                console.error('Failed to load Launchpad report builder sites:', error);
            });
    });
</script>