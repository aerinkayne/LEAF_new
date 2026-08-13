<div>
    <h2>Privacy Dashboard</h2>
<style>
    #privacy-dashboard-results table.leaf_grid {
        width: 100%;
        border: 1px solid black;
        border-collapse: collapse;
        table-layout: fixed;
        background-color: white;
        margin-bottom: 4px;
    }

    #privacy-dashboard-results table.leaf_grid th {
        padding: 8px 4px;
    }

    #privacy-dashboard-results table.leaf_grid thead th {
        background-color: rgb(209, 223, 255);
        border-right: 1px solid black;
        border-bottom: 1px solid black;
        text-align: center;
        font-size: 18px;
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

    #privacy-unverified-sites-table tbody td:nth-child(2),
    #privacy-pending-sites-table tbody td:nth-child(5),
    #privacy-certified-sites-table tbody td:nth-child(4),
    #privacy-unsubmitted-sites-table tbody td:nth-child(4),
    #privacy-history-sites-table tbody td:nth-child(4) {
        text-align: left;
    }

    #privacy-dashboard-results table.leaf_grid tbody tr:nth-child(even) td {
        background-color: #fcfcfc;
    }

    #privacy-dashboard-results table.leaf_grid a {
        font-weight: bold;
        word-break: break-word;
    }

    #privacy-unverified-sites-grid,
    #privacy-pending-sites-grid,
    #privacy-certified-sites-grid,
    #privacy-unsubmitted-sites-grid,
    #privacy-history-sites-grid {
        padding: 0 16px;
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

    /* Unverified table: 4 columns */
    #privacy-unverified-sites-table th:nth-child(3),
    #privacy-unverified-sites-table td:nth-child(3) {
        width: 10%;
    }
    #privacy-unverified-sites-table th:nth-child(2),
    #privacy-unverified-sites-table td:nth-child(2) {
        width: 30%;
    }

    /* Pending table: 9 columns */
    #privacy-pending-sites-table th:nth-child(1),
    #privacy-pending-sites-table td:nth-child(1) {
        width: 10%;
    }
    #privacy-pending-sites-table th:nth-child(2),
    #privacy-pending-sites-table td:nth-child(2) {
        width: 14%;
    }
    #privacy-pending-sites-table th:nth-child(3),
    #privacy-pending-sites-table td:nth-child(3) {
        width: 8%;
    }
    #privacy-pending-sites-table th:nth-child(4),
    #privacy-pending-sites-table td:nth-child(4) {
        width: 11%;
    }
    #privacy-pending-sites-table th:nth-child(5),
    #privacy-pending-sites-table td:nth-child(5) {
        width: 18%;
    }
    #privacy-pending-sites-table th:nth-child(6),
    #privacy-pending-sites-table td:nth-child(6) {
        width: 7%;
    }
    #privacy-pending-sites-table th:nth-child(7),
    #privacy-pending-sites-table td:nth-child(7) {
        width: 12%;
    }
    #privacy-pending-sites-table th:nth-child(8),
    #privacy-pending-sites-table td:nth-child(8) {
        width: 12%;
    }
    #privacy-pending-sites-table th:nth-child(9),
    #privacy-pending-sites-table td:nth-child(9) {
        width: 8%;
    }

    /* Certified table: 7 columns */
    #privacy-certified-sites-table th:nth-child(1),
    #privacy-certified-sites-table td:nth-child(1) {
        width: 12%;
    }
    #privacy-certified-sites-table th:nth-child(2),
    #privacy-certified-sites-table td:nth-child(2) {
        width: 16%;
    }
    #privacy-certified-sites-table th:nth-child(3),
    #privacy-certified-sites-table td:nth-child(3) {
        width: 14%;
    }
    #privacy-certified-sites-table th:nth-child(4),
    #privacy-certified-sites-table td:nth-child(4) {
        width: 24%;
    }
    #privacy-certified-sites-table th:nth-child(5),
    #privacy-certified-sites-table td:nth-child(5) {
        width: 8%;
    }
    #privacy-certified-sites-table th:nth-child(6),
    #privacy-certified-sites-table td:nth-child(6) {
        width: 13%;
    }
    #privacy-certified-sites-table th:nth-child(7),
    #privacy-certified-sites-table td:nth-child(7) {
        width: 13%;
    }

    /* History table: 7 columns */
    #privacy-history-sites-table th:nth-child(1),
    #privacy-history-sites-table td:nth-child(1) {
        width: 12%;
    }
    #privacy-history-sites-table th:nth-child(2),
    #privacy-history-sites-table td:nth-child(2) {
        width: 16%;
    }
    #privacy-history-sites-table th:nth-child(3),
    #privacy-history-sites-table td:nth-child(3) {
        width: 14%;
    }
    #privacy-history-sites-table th:nth-child(4),
    #privacy-history-sites-table td:nth-child(4) {
        width: 24%;
    }
    #privacy-history-sites-table th:nth-child(5),
    #privacy-history-sites-table td:nth-child(5) {
        width: 8%;
    }
    #privacy-history-sites-table th:nth-child(6),
    #privacy-history-sites-table td:nth-child(6) {
        width: 13%;
    }
    #privacy-history-sites-table th:nth-child(7),
    #privacy-history-sites-table td:nth-child(7) {
        width: 13%;
    }

    /* Not submitted table: 7 columns */
    #privacy-unsubmitted-sites-table th:nth-child(1),
    #privacy-unsubmitted-sites-table td:nth-child(1) {
        width: 10%;
    }
    #privacy-unsubmitted-sites-table th:nth-child(2),
    #privacy-unsubmitted-sites-table td:nth-child(2) {
        width: 10%;
    }
    #privacy-unsubmitted-sites-table th:nth-child(3),
    #privacy-unsubmitted-sites-table td:nth-child(3) {
        width: 12%;
    }
    #privacy-unsubmitted-sites-table th:nth-child(4),
    #privacy-unsubmitted-sites-table td:nth-child(4) {
        width: 25%;
    }
    #privacy-unsubmitted-sites-table th:nth-child(5),
    #privacy-unsubmitted-sites-table td:nth-child(5) {
        width: 7%;
    }
    #privacy-unsubmitted-sites-table th:nth-child(6),
    #privacy-unsubmitted-sites-table td:nth-child(6) {
        width: 14%;
    }
    #privacy-unsubmitted-sites-table th:nth-child(7),
    #privacy-unsubmitted-sites-table td:nth-child(7) {
        width: 22%;
    }

    #pageloadIndicator {
        visibility: hidden;
        display: none;
        margin: 12px 0 18px;
    }

    #privacy-dashboard-results.is-loading {
        opacity: 0.55;
    }

    .privacy-table-section {
        margin-bottom: 18px;
    }

    .privacy-table-section:last-child {
        margin-bottom: 0;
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

        <div id="privacy-unverified-section" class="privacy-table-section">
            <h3 id="privacy-unverified-sites-title">Uncertified Sites with Sensitive Data Fields</h3>
            <div id="privacy-unverified-sites-grid"></div>
            <div id="privacy-unverified-sites-empty" style="display: none; margin-top: 8px;">No unverified sensitive sites found.</div>
        </div>

        <div id="privacy-pending-section" class="privacy-table-section">
            <h3 id="privacy-pending-sites-title">Pending Certification</h3>
            <div id="privacy-pending-sites-grid"></div>
            <div id="privacy-pending-sites-empty" style="display: none; margin-top: 8px;">No pending sites found.</div>
        </div>

        <div id="privacy-certified-section" class="privacy-table-section">
            <h3 id="privacy-certified-sites-title">Certified Sites</h3>
            <div id="privacy-certified-sites-grid"></div>
            <div id="privacy-certified-sites-empty" style="display: none; margin-top: 8px;">No certified sites found.</div>
        </div>

        <div id="privacy-unsubmitted-section" class="privacy-table-section">
            <h3 id="privacy-unsubmitted-sites-title">Certification Requests in Draft</h3>
            <div id="privacy-unsubmitted-sites-grid"></div>
            <div id="privacy-unsubmitted-sites-empty" style="display: none; margin-top: 8px;">No created requests waiting for submission.</div>
        </div>

        <div id="privacy-history-section" class="privacy-table-section">
            <h3 id="privacy-history-sites-title">Historical Records</h3>
            <div id="privacy-history-sites-grid"></div>
            <div id="privacy-history-sites-empty" style="display: none; margin-top: 8px;">No historical records found.</div>
        </div>

    </div>
</div> <!-- close main content -->

<script src="/app/libs/js/LEAF/formQuery.js"></script>
<script src="/app/libs/js/LEAF/formGrid.js"></script>
<script src="/app/libs/js/LEAF/intervalQueue.js"></script>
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
    var unsubmittedSitesGrid = null;
    var historySitesGrid = null;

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
        cell.innerHTML = '<a href="' + escapeHtml(profileUrl) + '" target="_blank" rel="noopener noreferrer">' + escapeHtml(label || 'N/A') + '</a>';
    }

    function toggleSectionVisibility(id, shouldShow) {
        var element = document.getElementById(id);
        if (element) {
            element.style.display = shouldShow ? '' : 'none';
        }
    }

    function extractEmpUIDFromLookup(value) {
        if (value == null) {
            return {
                empUID: null,
                source: 'nullish',
                reason: 'Lookup value is null or undefined'
            };
        }

        if (typeof value === 'number' && Number.isFinite(value) && value > 0) {
            return {
                empUID: String(Math.trunc(value)),
                source: 'number',
                reason: null
            };
        }

        if (typeof value === 'object' && value.empUID != null) {
            var objectEmpUID = Number(value.empUID);
            if (Number.isFinite(objectEmpUID) && objectEmpUID > 0) {
                return {
                    empUID: String(Math.trunc(objectEmpUID)),
                    source: 'object.empUID',
                    reason: null
                };
            }
        }

        var normalized = String(value).trim();
        if (!normalized) {
            return {
                empUID: null,
                source: 'empty-string',
                reason: 'Lookup value is empty after trimming'
            };
        }

        if (/^#?\d+$/.test(normalized)) {
            return {
                empUID: normalized.replace(/^#/, ''),
                source: 'numeric-string',
                reason: null
            };
        }

        if (/^[\[{]/.test(normalized)) {
            try {
                var parsed = JSON.parse(normalized);
                if (parsed && parsed.empUID != null) {
                    var parsedEmpUID = Number(parsed.empUID);
                    if (Number.isFinite(parsedEmpUID) && parsedEmpUID > 0) {
                        return {
                            empUID: String(Math.trunc(parsedEmpUID)),
                            source: 'json.empUID',
                            reason: null
                        };
                    }
                }

                return {
                    empUID: null,
                    source: 'json-without-valid-empuid',
                    reason: 'JSON parsed but empUID missing or invalid'
                };
            } catch (err) {
                return {
                    empUID: null,
                    source: 'malformed-json',
                    reason: 'Lookup value looks like JSON but failed to parse'
                };
            }
        }

        return {
            empUID: null,
            source: 'unsupported-format',
            reason: 'Lookup value does not contain an immediate empUID'
        };
    }

    function renderEmployeeProfileCell(cellContainerID, label, value, context) {
        var cell = document.getElementById(cellContainerID);
        if (!cell) {
            return;
        }

        var displayLabel = String(label || 'Unassigned');
        var normalizedLabel = displayLabel.trim().toLowerCase();
        var normalizedValue = String(value || '').trim().toLowerCase();
        var debugContext = {
            table: context && context.table ? context.table : 'unknown',
            role: context && context.role ? context.role : 'unknown',
            site_name: context && context.site_name ? context.site_name : 'N/A',
            site_path: context && context.site_path ? context.site_path : 'N/A',
            record_id: context && context.record_id ? context.record_id : 'N/A',
            display_label: displayLabel,
            lookup_value: value
        };

        cell.textContent = displayLabel;

        // Never render profile links for explicit unassigned values.
        if (normalizedLabel === 'n/a' || normalizedLabel === 'unassigned' || normalizedValue === 'n/a' || normalizedValue === 'unassigned') {
            console.debug('[PrivacyDashboard][EmployeeLink][SKIP_NA]', debugContext);
            return;
        }

        var empUIDResult = extractEmpUIDFromLookup(value);
        if (!empUIDResult.empUID) {
            console.warn('[PrivacyDashboard][EmployeeLink][MISSING_EMPU_ID]', {
                table: debugContext.table,
                role: debugContext.role,
                site_name: debugContext.site_name,
                site_path: debugContext.site_path,
                record_id: debugContext.record_id,
                display_label: debugContext.display_label,
                lookup_value: debugContext.lookup_value,
                source: empUIDResult.source,
                reason: empUIDResult.reason
            });

            if (normalizedLabel === 'unassigned' || normalizedLabel === 'n/a') {
                cell.textContent = displayLabel;
                return;
            }

            if (displayLabel !== 'N/A') {
                cell.innerHTML = escapeHtml(displayLabel) + '<span class="privacy-no-uid">(Account Disabled)</span>';
            }
            return;
        }

        console.debug('[PrivacyDashboard][EmployeeLink][FOUND_EMPU_ID]', {
            table: debugContext.table,
            role: debugContext.role,
            site_name: debugContext.site_name,
            site_path: debugContext.site_path,
            record_id: debugContext.record_id,
            display_label: debugContext.display_label,
            lookup_value: debugContext.lookup_value,
            empUID: empUIDResult.empUID,
            source: empUIDResult.source,
            profile_url: buildEmployeeProfileUrl(empUIDResult.empUID)
        });

        renderEmployeeLink(cellContainerID, displayLabel, empUIDResult.empUID);
    }

    function deriveFacilityRootDirectoryFromPathname() {
        var pathname = String(window.location.pathname || '').trim();
        if (!pathname) {
            return '';
        }

        var normalizedPath = pathname.replace(/\/+$/, '');
        var lowerPath = normalizedPath.toLowerCase();
        var orgchartSegment = '/orgchart';
        var orgchartIndex = lowerPath.indexOf(orgchartSegment + '/');

        if (orgchartIndex === -1 && lowerPath.endsWith(orgchartSegment)) {
            orgchartIndex = lowerPath.length - orgchartSegment.length;
        }

        if (orgchartIndex <= 0) {
            return '';
        }

        return normalizedPath
            .slice(0, orgchartIndex)
            .replace(/^\/+/, '')
            .replace(/\/+$/, '');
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
                        renderEmployeeProfileCell(data.cellContainerID, row.primary_admin || 'N/A', row.primary_admin_lookup || row.primary_admin, {
                            table: 'unverified',
                            role: 'primary_admin',
                            site_name: row.site_name || 'N/A',
                            site_path: row.site_path || '',
                            record_id: row.leaf_secure_record_id || row.recordID || null
                        });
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
                        setCellText(data.cellContainerID, row.dateSubmittedDisplay || 'N/A');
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
                    name: 'Site Name',
                    indicatorID: 'site_name',
                    callback: function(data) {
                        var row = pendingSitesGrid.getDataByIndex(data.index);
                        setCellText(data.cellContainerID, row.site_name || 'N/A');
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
                        renderEmployeeProfileCell(data.cellContainerID, row.primary_admin || 'N/A', row.primary_admin_lookup || row.primary_admin, {
                            table: 'pending',
                            role: 'primary_admin',
                            site_name: row.site_name || 'N/A',
                            site_path: row.site_path || '',
                            record_id: row.leaf_secure_record_id || row.recordID || null
                        });
                    }
                },
                {
                    name: 'Privacy Officer',
                    indicatorID: 'privacy_officer',
                    callback: function(data) {
                        var row = pendingSitesGrid.getDataByIndex(data.index);
                        renderEmployeeProfileCell(data.cellContainerID, row.privacy_officer || 'N/A', row.privacy_officer_lookup || row.privacy_officer, {
                            table: 'pending',
                            role: 'privacy_officer',
                            site_name: row.site_name || 'N/A',
                            site_path: row.site_path || '',
                            record_id: row.leaf_secure_record_id || row.recordID || null
                        });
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
                    name: 'Site Name',
                    indicatorID: 'site_name',
                    callback: function(data) {
                        var row = certifiedSitesGrid.getDataByIndex(data.index);
                        setCellText(data.cellContainerID, row.site_name || 'N/A');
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
                        renderEmployeeProfileCell(data.cellContainerID, row.primary_admin || 'N/A', row.primary_admin_lookup || row.primary_admin, {
                            table: 'certified',
                            role: 'primary_admin',
                            site_name: row.site_name || 'N/A',
                            site_path: row.site_path || '',
                            record_id: row.leaf_secure_record_id || row.recordID || null
                        });
                    }
                },
                {
                    name: 'Privacy Officer',
                    indicatorID: 'privacy_officer',
                    callback: function(data) {
                        var row = certifiedSitesGrid.getDataByIndex(data.index);
                        renderEmployeeProfileCell(data.cellContainerID, row.privacy_officer || 'N/A', row.privacy_officer_lookup || row.privacy_officer, {
                            table: 'certified',
                            role: 'privacy_officer',
                            site_name: row.site_name || 'N/A',
                            site_path: row.site_path || '',
                            record_id: row.leaf_secure_record_id || row.recordID || null
                        });
                    }
                }
            ]);
        }

        if (!unsubmittedSitesGrid) {
            unsubmittedSitesGrid = new LeafFormGrid('privacy-unsubmitted-sites-grid', {readOnly: true});
            unsubmittedSitesGrid.hideIndex();
            unsubmittedSitesGrid.disableVirtualHeader();
            unsubmittedSitesGrid.setHeaders([
                {
                    name: 'Record ID',
                    indicatorID: 'leaf_secure_record_id',
                    callback: function(data) {
                        var row = unsubmittedSitesGrid.getDataByIndex(data.index);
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
                    name: 'Cert Type',
                    indicatorID: 'cert_type',
                    callback: function(data) {
                        var row = unsubmittedSitesGrid.getDataByIndex(data.index);
                        setCellText(data.cellContainerID, row.cert_type || 'Initial');
                    }
                },
                {
                    name: 'Site Name',
                    indicatorID: 'site_name',
                    callback: function(data) {
                        var row = unsubmittedSitesGrid.getDataByIndex(data.index);
                        setCellText(data.cellContainerID, row.site_name || 'N/A');
                    }
                },
                {
                    name: 'Site URL',
                    indicatorID: 'site_url',
                    callback: function(data) {
                        var row = unsubmittedSitesGrid.getDataByIndex(data.index);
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
                        var row = unsubmittedSitesGrid.getDataByIndex(data.index);
                        setCellText(data.cellContainerID, row.is_test_site || 'No');
                    }
                },
                {
                    name: 'Primary Admin',
                    indicatorID: 'primary_admin',
                    callback: function(data) {
                        var row = unsubmittedSitesGrid.getDataByIndex(data.index);
                        renderEmployeeProfileCell(data.cellContainerID, row.primary_admin || 'N/A', row.primary_admin_lookup || row.primary_admin, {
                            table: 'draft',
                            role: 'primary_admin',
                            site_name: row.site_name || 'N/A',
                            site_path: row.site_path || '',
                            record_id: row.leaf_secure_record_id || row.recordID || null
                        });
                    }
                },
                {
                    name: 'Privacy Officer',
                    indicatorID: 'privacy_officer',
                    callback: function(data) {
                        var row = unsubmittedSitesGrid.getDataByIndex(data.index);
                        renderEmployeeProfileCell(data.cellContainerID, row.privacy_officer || 'N/A', row.privacy_officer_lookup || row.privacy_officer, {
                            table: 'draft',
                            role: 'privacy_officer',
                            site_name: row.site_name || 'N/A',
                            site_path: row.site_path || '',
                            record_id: row.leaf_secure_record_id || row.recordID || null
                        });
                    }
                }
            ]);
        }

        if (!historySitesGrid) {
            historySitesGrid = new LeafFormGrid('privacy-history-sites-grid', {readOnly: true});
            historySitesGrid.hideIndex();
            historySitesGrid.disableVirtualHeader();
            historySitesGrid.setHeaders([
                {
                    name: 'Record ID',
                    indicatorID: 'leaf_secure_record_id',
                    callback: function(data) {
                        var row = historySitesGrid.getDataByIndex(data.index);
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
                        var row = historySitesGrid.getDataByIndex(data.index);
                        setCellText(data.cellContainerID, row.dateApprovedDisplay || 'N/A');
                    }
                },
                {
                    name: 'Site Name',
                    indicatorID: 'site_name',
                    callback: function(data) {
                        var row = historySitesGrid.getDataByIndex(data.index);
                        setCellText(data.cellContainerID, row.site_name || 'N/A');
                    }
                },
                {
                    name: 'Site URL',
                    indicatorID: 'site_url',
                    callback: function(data) {
                        var row = historySitesGrid.getDataByIndex(data.index);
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
                        var row = historySitesGrid.getDataByIndex(data.index);
                        setCellText(data.cellContainerID, row.is_test_site || 'No');
                    }
                },
                {
                    name: 'Primary Admin',
                    indicatorID: 'primary_admin',
                    callback: function(data) {
                        var row = historySitesGrid.getDataByIndex(data.index);
                        renderEmployeeProfileCell(data.cellContainerID, row.primary_admin || 'N/A', row.primary_admin_lookup || row.primary_admin, {
                            table: 'history',
                            role: 'primary_admin',
                            site_name: row.site_name || 'N/A',
                            site_path: row.site_path || '',
                            record_id: row.leaf_secure_record_id || row.recordID || null
                        });
                    }
                },
                {
                    name: 'Privacy Officer',
                    indicatorID: 'privacy_officer',
                    callback: function(data) {
                        var row = historySitesGrid.getDataByIndex(data.index);
                        renderEmployeeProfileCell(data.cellContainerID, row.privacy_officer || 'N/A', row.privacy_officer_lookup || row.privacy_officer, {
                            table: 'history',
                            role: 'privacy_officer',
                            site_name: row.site_name || 'N/A',
                            site_path: row.site_path || '',
                            record_id: row.leaf_secure_record_id || row.recordID || null
                        });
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
        var records = Object.values(payload || {});

        console.debug('[PrivacyDashboard][SecureRequest][RAW_PAYLOAD]', {
            site_path: sitePath || 'N/A',
            portal_base_path: portalBasePath || 'N/A',
            payload: payload
        });

        records.forEach(function(record, index) {
            console.debug('[PrivacyDashboard][SecureRequest][RECORD]', {
                site_path: sitePath || 'N/A',
                portal_base_path: portalBasePath || 'N/A',
                record_index: index,
                record_id: record && record.recordID ? record.recordID : null,
                secure_request: record
            });
        });

        return {
            records: records,
            portalBasePath: portalBasePath
        };
    }

    function readQueryValue(row, indicatorID) {
        var indicatorKey = String(indicatorID);
        var source = row && row.s1 && typeof row.s1 === 'object' ? row.s1 : null;
        if (!source) {
            return null;
        }

        var primaryKey = 'id' + indicatorKey + '_orgchart';
        if (source[primaryKey] != null) {
            return source[primaryKey];
        }

        return null;
    }

    function readQueryLabel(row, indicatorID) {
        var indicatorKey = String(indicatorID);
        var source = row && row.s1 && typeof row.s1 === 'object' ? row.s1 : null;
        if (!source) {
            return null;
        }

        var labelKey = 'id' + indicatorKey;
        if (source[labelKey] != null) {
            return source[labelKey];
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
            fetchSiteSettings(portalBasePath)
        ]);

        var hasSensitiveFields = metadata[0] === true;
        var siteSettings = metadata[1] || {};
        var isTestSite = site && site.launchpad_is_test_site !== null && site.launchpad_is_test_site !== undefined
            ? site.launchpad_is_test_site === true
            : await inferIsTestSite(site, portalBasePath, siteSettings);

        function resolveAssignee(rawLabel, rawLookup) {
            var normalizedLabel = String(rawLabel || '').trim();
            if (!normalizedLabel) {
                return {
                    label: 'Unassigned',
                    lookup: null
                };
            }

            return {
                label: normalizedLabel,
                lookup: rawLookup || null
            };
        }

        if (records.length === 0) {
            var fallbackAdmin = resolveAssignee(null, null);
            return {
                site_name: site.site_name || 'N/A',
                site_path: portalBasePath,
                primary_admin: fallbackAdmin.label,
                primary_admin_lookup: fallbackAdmin.lookup,
                privacy_officer: 'Unassigned',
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
            var noRecordAdmin = resolveAssignee(null, null);
            return {
                site_name: site.site_name || 'N/A',
                site_path: portalBasePath,
                primary_admin: noRecordAdmin.label,
                primary_admin_lookup: noRecordAdmin.lookup,
                privacy_officer: 'Unassigned',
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
        var privacyOfficerLabel = readQueryLabel(latestRecord, -1);
        var privacyOfficerLookup = readQueryValue(latestRecord, -1);
        var primaryAdminLabel = readQueryLabel(latestRecord, -4);
        var primaryAdminLookup = readQueryValue(latestRecord, -4);
        var resolvedPrimaryAdmin = resolveAssignee(primaryAdminLabel, primaryAdminLookup);
        var resolvedPrivacyOfficer = resolveAssignee(privacyOfficerLabel, privacyOfficerLookup);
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
                var itemPrimaryAdminLabel = readQueryLabel(item, -4);
                var itemPrimaryAdminLookup = readQueryValue(item, -4);
                var itemResolvedPrimaryAdmin = resolveAssignee(itemPrimaryAdminLabel, itemPrimaryAdminLookup);
                var itemPrivacyOfficerLabel = readQueryLabel(item, -1);
                var itemPrivacyOfficerLookup = readQueryValue(item, -1);
                var itemResolvedPrivacyOfficer = resolveAssignee(itemPrivacyOfficerLabel, itemPrivacyOfficerLookup);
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
                    privacy_officer: itemResolvedPrivacyOfficer.label,
                    privacy_officer_lookup: itemResolvedPrivacyOfficer.lookup,
                    cert_type: isFirstPendingRecordForSite && !hasPriorCompletedRequest ? 'Initial' : 'Recertification',
                    is_pending: !isRecordApproved(item)
                };
            });
        var approvedRecords = getApprovedRecords(records).map(function(item) {
            var approvedPrimaryAdminLabel = readQueryLabel(item, -4);
            var approvedPrimaryAdminLookup = readQueryValue(item, -4);
            var approvedResolvedPrimaryAdmin = resolveAssignee(approvedPrimaryAdminLabel, approvedPrimaryAdminLookup);
            var approvedPrivacyOfficerLabel = readQueryLabel(item, -1);
            var approvedPrivacyOfficerLookup = readQueryValue(item, -1);
            var approvedResolvedPrivacyOfficer = resolveAssignee(approvedPrivacyOfficerLabel, approvedPrivacyOfficerLookup);
            return {
                leaf_secure_record_id: item.recordID,
                dateApproved: getApprovalTimestampFromHistory(item.action_history),
                primary_admin: approvedResolvedPrimaryAdmin.label,
                primary_admin_lookup: approvedResolvedPrimaryAdmin.lookup,
                privacy_officer: approvedResolvedPrivacyOfficer.label,
                privacy_officer_lookup: approvedResolvedPrivacyOfficer.lookup
            };
        });

        return {
            site_name: site.site_name || 'N/A',
            site_path: portalBasePath,
            primary_admin: resolvedPrimaryAdmin.label,
            primary_admin_lookup: resolvedPrimaryAdmin.lookup,
            privacy_officer: resolvedPrivacyOfficer.label,
            privacy_officer_lookup: resolvedPrivacyOfficer.lookup,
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
        if (!unverifiedSitesGrid || !pendingSitesGrid || !certifiedSitesGrid || !unsubmittedSitesGrid || !historySitesGrid) {
            return;
        }

        var unverifiedRows = rows.filter(function(row) {
            return row && row.has_sensitive_fields === true && row.has_leaf_secure_request !== true;
        });

        var submittedPendingRows = [];
        var unsubmittedRows = [];
        rows.forEach(function(row) {
            if (!row || row.has_current_pending_request !== true) {
                return;
            }

            if (!Array.isArray(row.pending_records) || row.pending_records.length === 0) {
                return;
            }

            row.pending_records.forEach(function(pendingRecord) {
                var flattenedPendingRow = {
                    site_name: pendingRecord.site_name || row.site_name || 'N/A',
                    site_path: pendingRecord.site_path || row.site_path || '',
                    is_test_site: pendingRecord.is_test_site === true,
                    primary_admin: pendingRecord.primary_admin || 'Unassigned',
                    primary_admin_lookup: pendingRecord.primary_admin_lookup || null,
                    privacy_officer: pendingRecord.privacy_officer || 'Unassigned',
                    privacy_officer_lookup: pendingRecord.privacy_officer_lookup || null,
                    leaf_secure_record_id: pendingRecord.leaf_secure_record_id || null,
                    dateSubmitted: pendingRecord.dateSubmitted || null,
                    cert_type: pendingRecord.cert_type || 'Initial',
                    is_pending: pendingRecord.is_pending === true
                };

                if (flattenedPendingRow.dateSubmitted) {
                    submittedPendingRows.push(flattenedPendingRow);
                    return;
                }

                unsubmittedRows.push(flattenedPendingRow);
            });
        });
        var certifiedRows = [];
        var historicalRows = [];
        rows.forEach(function(row) {
            if (!row || !Array.isArray(row.certified_records) || row.certified_records.length === 0) {
                return;
            }

            var latestCertifiedRecord = row.certified_records[0];
            if (latestCertifiedRecord) {
                certifiedRows.push({
                    site_name: latestCertifiedRecord.site_name || row.site_name || 'N/A',
                    site_path: row.site_path || '',
                    is_test_site: row.is_test_site === true,
                    primary_admin: latestCertifiedRecord.primary_admin || 'Unassigned',
                    primary_admin_lookup: latestCertifiedRecord.primary_admin_lookup || null,
                    privacy_officer: latestCertifiedRecord.privacy_officer || 'Unassigned',
                    privacy_officer_lookup: latestCertifiedRecord.privacy_officer_lookup || null,
                    leaf_secure_record_id: latestCertifiedRecord.leaf_secure_record_id || null,
                    dateApproved: latestCertifiedRecord.dateApproved || null
                });
            }

            row.certified_records.slice(1).forEach(function(certifiedRecord) {
                historicalRows.push({
                    site_name: certifiedRecord.site_name || row.site_name || 'N/A',
                    site_path: row.site_path || '',
                    is_test_site: row.is_test_site === true,
                    primary_admin: certifiedRecord.primary_admin || 'Unassigned',
                    primary_admin_lookup: certifiedRecord.primary_admin_lookup || null,
                    privacy_officer: certifiedRecord.privacy_officer || 'Unassigned',
                    privacy_officer_lookup: certifiedRecord.privacy_officer_lookup || null,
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
                primary_admin: row.primary_admin || 'Unassigned',
                primary_admin_lookup: row.primary_admin_lookup || null
            };
        });

        var pendingData = submittedPendingRows.map(function(row, index) {
            var siteUrl = row.site_path ? 'https://' + window.location.host + row.site_path : '';
            return {
                recordID: row.leaf_secure_record_id || ('pending-' + index),
                dateSubmittedSort: Number(row.dateSubmitted || 0),
            dateSubmittedDisplay: row.dateSubmitted ? formatUnixTimestamp(row.dateSubmitted) : 'N/A',
                cert_type: row.cert_type || 'Initial',
                site_name: row.site_name || 'N/A',
                site_url: siteUrl,
                is_test_site: row.is_test_site === true ? 'Yes' : 'No',
                primary_admin: row.primary_admin || 'Unassigned',
                primary_admin_lookup: row.primary_admin_lookup || null,
                privacy_officer: row.privacy_officer || 'Unassigned',
                privacy_officer_lookup: row.privacy_officer_lookup || null,
                leaf_secure_record_id: row.leaf_secure_record_id || null,
                site_path: row.site_path || '',
                take_action: row.leaf_secure_record_id && row.site_path ? 1 : 0
            };
        });

        var unsubmittedData = unsubmittedRows.map(function(row, index) {
            var siteUrl = row.site_path ? 'https://' + window.location.host + row.site_path : '';
            return {
                recordID: row.leaf_secure_record_id || ('unsubmitted-' + index),
                cert_type: row.cert_type || 'Initial',
                site_name: row.site_name || 'N/A',
                site_url: siteUrl,
                is_test_site: row.is_test_site === true ? 'Yes' : 'No',
                primary_admin: row.primary_admin || 'Unassigned',
                primary_admin_lookup: row.primary_admin_lookup || null,
                privacy_officer: row.privacy_officer || 'Unassigned',
                privacy_officer_lookup: row.privacy_officer_lookup || null,
                leaf_secure_record_id: row.leaf_secure_record_id || null,
                site_path: row.site_path || '',
                take_action: row.leaf_secure_record_id && row.site_path ? 1 : 0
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
                site_name: row.site_name || 'N/A',
                site_url: siteUrl,
                is_test_site: row.is_test_site === true ? 'Yes' : 'No',
                primary_admin: row.primary_admin || 'Unassigned',
                primary_admin_lookup: row.primary_admin_lookup || null,
                privacy_officer: row.privacy_officer || 'Unassigned'
                ,privacy_officer_lookup: row.privacy_officer_lookup || null
            };
        });

        historicalRows.sort(function(a, b) {
            var approvedA = Number(a.dateApproved || 0);
            var approvedB = Number(b.dateApproved || 0);
            if (approvedA !== approvedB) {
                return approvedB - approvedA;
            }

            return Number(b.leaf_secure_record_id || 0) - Number(a.leaf_secure_record_id || 0);
        });

        var historyData = historicalRows.map(function(row, index) {
            var siteUrl = row.site_path ? 'https://' + window.location.host + row.site_path : '';
            return {
                recordID: row.leaf_secure_record_id || ('history-' + index),
                leaf_secure_record_id: row.leaf_secure_record_id || null,
                site_path: row.site_path || '',
                dateApprovedSort: Number(row.dateApproved || 0),
                dateApprovedDisplay: row.dateApproved ? formatUnixTimestamp(row.dateApproved) : 'N/A',
                site_name: row.site_name || 'N/A',
                site_url: siteUrl,
                is_test_site: row.is_test_site === true ? 'Yes' : 'No',
                primary_admin: row.primary_admin || 'Unassigned',
                primary_admin_lookup: row.primary_admin_lookup || null,
                privacy_officer: row.privacy_officer || 'Unassigned',
                privacy_officer_lookup: row.privacy_officer_lookup || null
            };
        });

        toggleSectionVisibility('privacy-unverified-section', unverifiedData.length > 0);
        toggleSectionVisibility('privacy-pending-section', pendingData.length > 0);
        toggleSectionVisibility('privacy-certified-section', certifiedData.length > 0);
        toggleSectionVisibility('privacy-unsubmitted-section', unsubmittedData.length > 0);
        toggleSectionVisibility('privacy-history-section', historyData.length > 0);

        unverifiedSitesGrid.setData(unverifiedData);
        unverifiedSitesGrid.renderBody();

        pendingSitesGrid.setData(pendingData);
        pendingSitesGrid.renderBody();

        certifiedSitesGrid.setData(certifiedData);
        certifiedSitesGrid.renderBody();

        unsubmittedSitesGrid.setData(unsubmittedData);
        unsubmittedSitesGrid.renderBody();

        historySitesGrid.setData(historyData);
        historySitesGrid.renderBody();
    }

    async function hydrateSitesWithConcurrency(sites, concurrency, onProgress) {
        var hydrated = [];
        var processedCount = 0;
        var queue = new intervalQueue();
        var queueConcurrency = Math.max(1, Math.min(Number(concurrency || 1), sites.length || 1));
        queue.setConcurrency(queueConcurrency);

        function notifyProgress() {
            if (typeof onProgress === 'function') {
                onProgress({
                    rows: hydrated.slice(),
                    processed: processedCount,
                    total: sites.length
                });
            }
        }

        queue.setWorker(async function(site) {
            var siteData = await hydrateSiteDetails(site);
            if (siteData !== null) {
                hydrated.push(siteData);
            }

            processedCount += 1;
            notifyProgress();
        });

        queue.setOnWorkerError(function(site, err) {
            console.warn('Site hydration failed:', site, err);
            processedCount += 1;
            notifyProgress();
        });

        queue.setQueue(sites);
        await queue.start();
        return hydrated;
    }

    document.addEventListener('DOMContentLoaded', function() {
        var facilityRootDirectory = '<!--{$facilityRootDirectory|default:""|escape:"javascript"}-->';
        if (!facilityRootDirectory) {
            facilityRootDirectory = deriveFacilityRootDirectoryFromPathname();
        }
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

        if (typeof intervalQueue === 'undefined') {
            console.error('intervalQueue is not available.');
            return;
        }

        initPrivacyGrids();

        setLoadingState(true, 'Loading site data...');

        fetchLaunchpadSitesFromReportBuilder(facilityRootDirectory)
            .then(async function(sites) {
                // Render incrementally so users see rows as soon as site results arrive.
                var hydrated = await hydrateSitesWithConcurrency(sites, 3, function(progress) {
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