<div>
    <h2>Privacy Dashboard</h2>
<style>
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

        var query = new LeafFormQuery();
        query.setRootURL(launchpadRoot);
        query.addDataTerm('data', facilityRootDirectoryIndicator, '=', facilityRootDirectory);
        //stepID = 64 filter is checking is Launchpad Site is online
        query.addTerm('stepID', '=', 64);
        query.addTerm('deleted', '=', 0);
        query.getData([facilityRootDirectoryIndicator, siteNameIndicator]);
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

            return {
                recordID: row.recordID || null,
                title: row.title || null,
                site_name: siteName,
                facility_root_directory: readIndicator(row, facilityRootDirectoryIndicator),
                normalized_site_key: normalizedKey,
                site_path: inferredSitePath,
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

    function toggleEmptyMessage(id, shouldShow) {
        var element = document.getElementById(id);
        if (element) {
            element.style.display = shouldShow ? 'block' : 'none';
        }
    }

    function initPrivacyGrids() {
        if (typeof LeafFormGrid === 'undefined') {
            return;
        }

        if (!pendingSitesGrid) {
            pendingSitesGrid = new LeafFormGrid('privacy-pending-sites-grid', {readOnly: true});
            pendingSitesGrid.hideIndex();
            pendingSitesGrid.disableVirtualHeader();
            pendingSitesGrid.setHeaders([
                {
                    name: 'Date Submitted',
                    indicatorID: 'dateSubmittedSort',
                    callback: function(data) {
                        var row = pendingSitesGrid.getDataByIndex(data.index);
                        setCellText(data.cellContainerID, row.dateSubmittedDisplay || 'No certification request created yet');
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
                    name: 'Primary Admin',
                    indicatorID: 'primary_admin',
                    callback: function(data) {
                        var row = pendingSitesGrid.getDataByIndex(data.index);
                        setCellText(data.cellContainerID, row.primary_admin || 'N/A');
                    }
                },
                {
                    name: 'Privacy Officer',
                    indicatorID: 'privacy_officer',
                    callback: function(data) {
                        var row = pendingSitesGrid.getDataByIndex(data.index);
                        setCellText(data.cellContainerID, row.privacy_officer || 'N/A');
                    }
                },
                {
                    name: 'Take Action',
                    indicatorID: 'take_action',
                    sortable: false,
                    callback: function(data) {
                        var row = pendingSitesGrid.getDataByIndex(data.index);
                        if (!row.leaf_secure_record_id || !row.site_path) {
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
                    name: 'Primary Admin',
                    indicatorID: 'primary_admin',
                    callback: function(data) {
                        var row = certifiedSitesGrid.getDataByIndex(data.index);
                        setCellText(data.cellContainerID, row.primary_admin || 'N/A');
                    }
                },
                {
                    name: 'Privacy Officer',
                    indicatorID: 'privacy_officer',
                    callback: function(data) {
                        var row = certifiedSitesGrid.getDataByIndex(data.index);
                        setCellText(data.cellContainerID, row.privacy_officer || 'N/A');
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

    async function hydrateSiteDetails(site) {
        var sitePath = site.site_path;
        if (!sitePath) {
            return null;
        }

        var recordsResult = await fetchLeafSecureRecords(sitePath);
        var records = recordsResult.records;
        var portalBasePath = recordsResult.portalBasePath;
        if (records.length === 0) {
            return {
                site_path: portalBasePath,
                primary_admin: 'N/A',
                privacy_officer: 'N/A',
                dateSubmitted: null,
                leaf_secure_record_id: null,
                certified: false,
                dateApproved: null
            };
        }

        var latestRecord = getLatestRecord(records);
        if (!latestRecord || !latestRecord.recordID) {
            return {
                site_path: portalBasePath,
                primary_admin: 'N/A',
                privacy_officer: 'N/A',
                dateSubmitted: null,
                leaf_secure_record_id: null,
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
        var submitted = Number(latestRecord.submitted || 0) > 0 ? Number(latestRecord.submitted) : null;

        return {
            site_path: portalBasePath,
            primary_admin: primaryAdmin || 'N/A',
            privacy_officer: privacyOfficer || 'N/A',
            dateSubmitted: submitted,
            leaf_secure_record_id: recordID,
            certified: certified,
            dateApproved: dateApproved
        };
    }

    function renderPrivacyTables(rows) {
        if (!pendingSitesGrid || !certifiedSitesGrid) {
            return;
        }

        var pendingRows = rows.filter(function(row) {
            return row && row.certified !== true;
        });
        var certifiedRows = rows.filter(function(row) {
            return row && row.certified === true;
        });

        var pendingData = pendingRows.map(function(row, index) {
            var siteUrl = row.site_path ? 'https://' + window.location.host + row.site_path : '';
            return {
                recordID: row.leaf_secure_record_id || ('pending-' + index),
                dateSubmittedSort: Number(row.dateSubmitted || 0),
                dateSubmittedDisplay: row.dateSubmitted ? formatUnixTimestamp(row.dateSubmitted) : 'No certification request created yet',
                site_url: siteUrl,
                primary_admin: row.primary_admin || 'N/A',
                privacy_officer: row.privacy_officer || 'N/A',
                leaf_secure_record_id: row.leaf_secure_record_id || null,
                site_path: row.site_path || '',
                take_action: row.leaf_secure_record_id ? 1 : 0
            };
        });

        var certifiedData = certifiedRows.map(function(row, index) {
            var siteUrl = row.site_path ? 'https://' + window.location.host + row.site_path : '';
            return {
                recordID: row.leaf_secure_record_id || ('certified-' + index),
                dateApprovedSort: Number(row.dateApproved || 0),
                dateApprovedDisplay: row.dateApproved ? formatUnixTimestamp(row.dateApproved) : 'N/A',
                site_url: siteUrl,
                primary_admin: row.primary_admin || 'N/A',
                privacy_officer: row.privacy_officer || 'N/A'
            };
        });

        toggleEmptyMessage('privacy-pending-sites-empty', pendingData.length === 0);
        toggleEmptyMessage('privacy-certified-sites-empty', certifiedData.length === 0);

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