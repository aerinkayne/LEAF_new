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
</style>

    <p>LEAF-S Site Certification Report</p>
    <p>This report separates pending sites from certified sites mapped to this Nexus orgchart.</p>

    <h3>Pending Certification</h3>
    <table class="agenda agenda-dashboard" id="privacy-pending-sites-table" style="width: 100%;">
        <thead>
            <tr>
                <th>Date Submitted</th>
                <th>Site URL</th>
                <th>Primary Admin</th>
                <th>Privacy Officer</th>
                <th>Take Action</th>
            </tr>
        </thead>
        <tbody id="privacy-pending-sites-tbody">
            <!--{if $pendingSites|@count == 0}-->
                <tr><td>No pending sites found.</td><td></td><td></td><td></td><td></td></tr>
            <!--{else}-->
                <!--{foreach from=$pendingSites item=site}-->
                    <tr>
                        <td>
                            <!--{if $site.dateSubmitted}-->
                                <!--{$site.dateSubmitted|date_format:"%Y-%m-%d %H:%M:%S"|escape:'html'}-->
                            <!--{else}-->
                                No certification request created yet
                            <!--{/if}-->
                        </td>
                        <td>
                            <!--{if $site.site_url}-->
                                <a href="<!--{$site.site_url|escape:'html'}-->" target="_blank" rel="noopener noreferrer"><!--{$site.site_url|escape:'html'}--></a>
                            <!--{else}-->
                                N/A
                            <!--{/if}-->
                        </td>
                        <td><!--{$site.primary_admin|default:'N/A'|escape:'html'}--></td>
                        <td><!--{$site.privacy_officer|default:'N/A'|escape:'html'}--></td>
                        <td>
                            <!--{if $site.leaf_secure_record_id}-->
                                <!--{assign var=siteUrl value=$site.site_url|default:''}-->
                                <!--{if $siteUrl != ''}-->
                                    <a href="<!--{$siteUrl|escape:'html'}-->/index.php?a=printview&amp;recordID=<!--{$site.leaf_secure_record_id|escape:'url'}-->" class="buttonNorm" target="_blank" rel="noopener noreferrer" style="text-align: center; font-weight: bold; white-space: normal; display: inline-block; color: inherit; text-decoration: none;">Take Action</a>
                                <!--{else}-->
                                    N/A
                                <!--{/if}-->
                            <!--{else}-->
                                N/A
                            <!--{/if}-->
                        </td>
                    </tr>
                <!--{/foreach}-->
            <!--{/if}-->
        </tbody>
    </table>

    <br />

    <h3>Certified Sites</h3>
    <table class="agenda agenda-dashboard" id="privacy-certified-sites-table" style="width: 100%;">
        <thead>
            <tr>
                <th>Date Approved</th>
                <th>Site URL</th>
                <th>Primary Admin</th>
                <th>Privacy Officer</th>
            </tr>
        </thead>
        <tbody id="privacy-certified-sites-tbody">
            <!--{if $certifiedSites|@count == 0}-->
                <tr><td>No certified sites found.</td><td></td><td></td><td></td></tr>
            <!--{else}-->
                <!--{foreach from=$certifiedSites item=site}-->
                    <tr>
                        <td>
                            <!--{if $site.certifiedAt}-->
                                <!--{$site.certifiedAt|date_format:"%Y-%m-%d %H:%M:%S"|escape:'html'}-->
                            <!--{else}-->
                                N/A
                            <!--{/if}-->
                        </td>
                        <td>
                            <!--{if $site.site_url}-->
                                <a href="<!--{$site.site_url|escape:'html'}-->" target="_blank" rel="noopener noreferrer"><!--{$site.site_url|escape:'html'}--></a>
                            <!--{else}-->
                                N/A
                            <!--{/if}-->
                        </td>
                        <td><!--{$site.primary_admin|default:'N/A'|escape:'html'}--></td>
                        <td><!--{$site.privacy_officer|default:'N/A'|escape:'html'}--></td>
                    </tr>
                <!--{/foreach}-->
            <!--{/if}-->
        </tbody>
    </table>
</div> <!-- close main content -->

<script src="/app/libs/js/LEAF/formQuery.js"></script>
<script>
    var privacyDebugEnabled = (function() {
        try {
            var search = new URLSearchParams(window.location.search || '');
            if (search.get('privacyDebug') === '1') {
                return true;
            }
            return window.localStorage && window.localStorage.getItem('privacyDebug') === '1';
        } catch (err) {
            return false;
        }
    })();

    function privacyDebugLog(message, payload) {
        if (!privacyDebugEnabled) {
            return;
        }
        if (typeof payload === 'undefined') {
            console.log('[PrivacyDebug] ' + message);
            return;
        }
        console.log('[PrivacyDebug] ' + message, payload);
    }

    /**
     * Starter helper for pulling site rows from the Launchpad report-builder site.
     *
     * This function is intentionally not called yet. It is a safe scaffold to wire
     * in once preprod report field IDs are confirmed.
     */
    async function fetchLaunchpadSitesFromReportBuilder(facilityRootDirectory, launchpadSites) {
        // Preprod Launchpad report-builder root URL.
        var launchpadRoot = 'https://' + window.location.host + '/launchpad/';

        // Launchpad report details from preprod query capture.
        var launchpadCategoryID = 'form_68e7f';
        var concurStepActionIndicator = '4';
        var facilityRootDirectoryIndicator = '22';
        var siteNameIndicator = '21';

        if (!facilityRootDirectory) {
            console.warn('fetchLaunchpadSitesFromReportBuilder: facilityRootDirectory is required.');
            return [];
        }

        var query = new LeafFormQuery();
        query.setRootURL(launchpadRoot);
        query.addTerm('categoryID', '=', launchpadCategoryID);
        query.addDataTerm('stepAction', concurStepActionIndicator, '=', 'concur');
        query.addDataTerm('data', facilityRootDirectoryIndicator, '=', facilityRootDirectory);
        query.addTerm('deleted', '=', 0);
        query.sort('recordID', 'DESC');
        query.getData([facilityRootDirectoryIndicator, siteNameIndicator]);
        query.setLimit(50);
        query.setExtraParams('&x-filterData=recordID,title');

        privacyDebugLog('Launchpad query config', {
            launchpadRoot: launchpadRoot,
            launchpadCategoryID: launchpadCategoryID,
            concurStepActionIndicator: concurStepActionIndicator,
            facilityRootDirectoryIndicator: facilityRootDirectoryIndicator,
            siteNameIndicator: siteNameIndicator,
            facilityRootDirectory: facilityRootDirectory
        });

        var response = await query.execute();
        var rows = Object.values(response || {});

        function normalizeSiteKey(value) {
            return String(value || '')
                .trim()
                .toLowerCase()
                .replace(/^\/+/, '')
                .replace(/\//g, '__');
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

        var launchpadLookup = {};
        if (Array.isArray(launchpadSites)) {
            launchpadSites.forEach(function(site) {
                if (!site || !site.site_path) {
                    return;
                }
                var key = normalizeSiteKey(site.site_path);
                launchpadLookup[key] = {
                    site_path: site.site_path,
                    portal_database: site.portal_database || null,
                    orgchart_path: site.orgchart_path || null
                };
            });
        }

        var sites = rows.map(function(row) {
            var siteName = readIndicator(row, siteNameIndicator);
            var normalizedKey = normalizeSiteKey(siteName);
            var mappedSite = launchpadLookup[normalizedKey] || null;
            var inferredSitePath = '/' + String(siteName || '').replace(/^\/+/, '').replace(/__/g, '/');

            return {
                recordID: row.recordID || null,
                title: row.title || null,
                site_name: siteName,
                facility_root_directory: readIndicator(row, facilityRootDirectoryIndicator),
                normalized_site_key: normalizedKey,
                site_path: mappedSite ? mappedSite.site_path : inferredSitePath,
                portal_database: mappedSite ? mappedSite.portal_database : null,
                orgchart_path: mappedSite ? mappedSite.orgchart_path : null
            };
        }).filter(function(site) {
            return !!site.site_name;
        });

        // Preprod diagnostics to verify response shape quickly.
        console.log('Launchpad report rows:', rows.length);
        if (rows.length > 0) {
            console.log('Launchpad sample row keys:', Object.keys(rows[0]));
            console.log('Launchpad sample row:', rows[0]);
        }
        privacyDebugLog('Launchpad mapped sites', {
            mappedCount: sites.length,
            siteNames: sites.map(function(site) {
                return site.site_name;
            })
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
        return new Date(ts * 1000).toLocaleString();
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

        var candidates = [
            normalized,
            normalized + '/LEAF_Request_Portal'
        ];

        // In some deployments the portal lives under an environment prefix (e.g. /Academy/Demo2).
        if (currentTopLevelPrefix && normalized.indexOf(currentTopLevelPrefix + '/') !== 0) {
            var prefixed = currentTopLevelPrefix + normalized;
            candidates.push(prefixed);
            candidates.push(prefixed + '/LEAF_Request_Portal');
        }

        // Some environments use sibling *_Request_Portal path naming.
        if (!/_Request_Portal$/i.test(normalized) && !/\/LEAF_Request_Portal$/i.test(normalized)) {
            candidates.push(normalized + '_Request_Portal');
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

    var portalBaseCache = {};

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
            var probeUrl = 'https://' + window.location.host + candidate + '/api/?a=form/leaf_secure/records';

            try {
                var response = await fetch(probeUrl, {
                    credentials: 'include',
                    cache: 'no-store'
                });

                // 404 usually indicates wrong app root; continue probing.
                if (response.status === 404) {
                    privacyDebugLog('Portal probe 404', {
                        site_path: sitePath,
                        candidate: candidate,
                        probeUrl: probeUrl
                    });
                    continue;
                }

                // If we get a non-404 response, prefer this candidate even if auth blocks.
                portalBaseCache[key] = candidate;
                privacyDebugLog('Portal base path resolved', {
                    site_path: sitePath,
                    resolved: candidate,
                    status: response.status
                });
                return candidate;
            } catch (err) {
                privacyDebugLog('Portal probe failed', {
                    site_path: sitePath,
                    candidate: candidate,
                    error: err && err.message ? err.message : String(err)
                });
            }
        }

        throw new Error('Unable to resolve working portal API path for site: ' + sitePath);
    }

    async function fetchJson(url) {
        var response = await fetch(url, {
            credentials: 'include',
            cache: 'no-store'
        });

        if (!response.ok) {
            throw new Error('Request failed: ' + response.status + ' ' + response.statusText);
        }

        return response.json();
    }

    async function fetchLeafSecureRecords(sitePath) {
        var portalBasePath = await resolvePortalBasePath(sitePath);
        var url = 'https://' + window.location.host + portalBasePath + '/api/?a=form/leaf_secure/records';
        var payload = await fetchJson(url);
        return {
            records: Array.isArray(payload) ? payload : [],
            portalBasePath: portalBasePath
        };
    }

    async function fetchRecordInfo(portalBasePath, recordID) {
        var url = 'https://' + window.location.host + portalBasePath + '/api/?a=form/' + encodeURIComponent(recordID) + '/recordinfo';
        var payload = await fetchJson(url);

        if (Array.isArray(payload) && payload.length > 0) {
            return payload[0];
        }
        if (payload && typeof payload === 'object') {
            return payload;
        }
        return {};
    }

    function readCustomDataValue(payload, recordID, indicatorID) {
        var recordKey = String(recordID);
        var indicatorKey = String(indicatorID);

        function tryRead(node) {
            if (!node || typeof node !== 'object') {
                return null;
            }
            if (node[indicatorKey] != null) {
                return node[indicatorKey];
            }
            if (node['id' + indicatorKey] != null) {
                return node['id' + indicatorKey];
            }
            if (node.data != null && typeof node.data !== 'object') {
                return node.data;
            }
            return null;
        }

        if (Array.isArray(payload)) {
            for (var i = 0; i < payload.length; i += 1) {
                var row = payload[i] || {};
                if (String(row.recordID || '') === recordKey && String(row.indicatorID || '') === indicatorKey) {
                    return row.data || null;
                }
                if (String(row.indicatorID || '') === indicatorKey && row.data != null) {
                    return row.data;
                }
            }
        }

        if (payload && payload[recordKey] != null) {
            var recordBucket = payload[recordKey];
            var fromRecord = tryRead(recordBucket);
            if (fromRecord != null) {
                return fromRecord;
            }
        }

        var fromTop = tryRead(payload);
        if (fromTop != null) {
            return fromTop;
        }

        return null;
    }

    async function fetchLeafSecureCustomData(portalBasePath, recordID) {
        var url = 'https://' + window.location.host + portalBasePath + '/api/?a=form/customData/' + encodeURIComponent(recordID) + '/-1,-4';
        var payload = await fetchJson(url);

        return {
            privacyOfficer: readCustomDataValue(payload, recordID, -1),
            primaryAdmin: readCustomDataValue(payload, recordID, -4)
        };
    }

    async function fetchApprovalTimestamp(portalBasePath, recordID) {
        var query = {
            terms: [
                { id: 'recordID', operator: '=', match: String(recordID), gate: 'AND' },
                { id: 'deleted', operator: '=', match: 0, gate: 'AND' }
            ],
            joins: ['action_history'],
            sort: { column: 'recordID', direction: 'DESC' },
            getData: []
        };

        var url = 'https://' + window.location.host + portalBasePath + '/api/form/query?q=' + encodeURIComponent(JSON.stringify(query));
        var payload = await fetchJson(url);
        var rows = Object.values(payload || {});
        if (!Array.isArray(rows) || rows.length === 0) {
            return null;
        }

        var history = rows[0] && Array.isArray(rows[0].action_history) ? rows[0].action_history : [];
        if (history.length === 0) {
            return null;
        }

        // Prefer explicit approved history row; fallback to approve/concur action types.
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
            privacyDebugLog('Skipping site with empty site_path', site);
            return null;
        }

        privacyDebugLog('Hydrating site', {
            site_path: sitePath,
            site_name: site.site_name || null,
            launchpad_record_id: site.recordID || null
        });

        var recordsResult = await fetchLeafSecureRecords(sitePath);
        var records = recordsResult.records;
        var portalBasePath = recordsResult.portalBasePath;
        if (records.length === 0) {
            privacyDebugLog('No LEAF-Secure records found for site', {
                site_path: sitePath,
                resolved_portal_base_path: portalBasePath
            });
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
        var recordInfo = await fetchRecordInfo(portalBasePath, recordID);
        var customData = await fetchLeafSecureCustomData(portalBasePath, recordID);

        var lastStatus = recordInfo.lastStatus || latestRecord.lastStatus || '';
        var certified = isApprovedStatus(lastStatus);
        var dateApproved = certified ? await fetchApprovalTimestamp(portalBasePath, recordID) : null;

        privacyDebugLog('Hydrated site details', {
            site_path: sitePath,
            resolved_portal_base_path: portalBasePath,
            recordID: recordID,
            lastStatus: lastStatus,
            certified: certified,
            submitted: latestRecord.submitted || null,
            dateApproved: dateApproved
        });

        return {
            site_path: portalBasePath,
            primary_admin: customData.primaryAdmin || 'N/A',
            privacy_officer: customData.privacyOfficer || 'N/A',
            dateSubmitted: Number(latestRecord.submitted || 0) > 0 ? Number(latestRecord.submitted) : null,
            leaf_secure_record_id: recordID,
            certified: certified,
            dateApproved: dateApproved
        };
    }

    function renderPrivacyTables(rows) {
        var pendingBody = document.getElementById('privacy-pending-sites-tbody');
        var certifiedBody = document.getElementById('privacy-certified-sites-tbody');

        if (!pendingBody || !certifiedBody) {
            return;
        }

        var pendingRows = rows.filter(function(row) {
            return row && row.certified !== true;
        });
        var certifiedRows = rows.filter(function(row) {
            return row && row.certified === true;
        });

        if (pendingRows.length === 0) {
            pendingBody.innerHTML = '<tr><td>No pending sites found.</td><td></td><td></td><td></td><td></td></tr>';
        } else {
            pendingBody.innerHTML = pendingRows.map(function(row) {
                var dateSubmittedCell = row.dateSubmitted ? escapeHtml(formatUnixTimestamp(row.dateSubmitted)) : 'No certification request created yet';
                var takeActionCell = row.leaf_secure_record_id
                    ? '<a href="https://' + escapeHtml(window.location.host + row.site_path) + '/index.php?a=printview&amp;recordID=' + encodeURIComponent(row.leaf_secure_record_id) + '" class="buttonNorm" target="_blank" rel="noopener noreferrer" style="text-align: center; font-weight: bold; white-space: normal; display: inline-block; color: inherit; text-decoration: none;">Take Action</a>'
                    : 'N/A';

                return '<tr>'
                    + '<td>' + dateSubmittedCell + '</td>'
                    + '<td>' + renderSiteLink(row.site_path) + '</td>'
                    + '<td>' + escapeHtml(row.primary_admin || 'N/A') + '</td>'
                    + '<td>' + escapeHtml(row.privacy_officer || 'N/A') + '</td>'
                    + '<td>' + takeActionCell + '</td>'
                    + '</tr>';
            }).join('');
        }

        if (certifiedRows.length === 0) {
            certifiedBody.innerHTML = '<tr><td>No certified sites found.</td><td></td><td></td><td></td></tr>';
        } else {
            certifiedBody.innerHTML = certifiedRows.map(function(row) {
                var dateApprovedCell = row.dateApproved ? escapeHtml(formatUnixTimestamp(row.dateApproved)) : 'N/A';
                return '<tr>'
                    + '<td>' + dateApprovedCell + '</td>'
                    + '<td>' + renderSiteLink(row.site_path) + '</td>'
                    + '<td>' + escapeHtml(row.primary_admin || 'N/A') + '</td>'
                    + '<td>' + escapeHtml(row.privacy_officer || 'N/A') + '</td>'
                    + '</tr>';
            }).join('');
        }
    }

    document.addEventListener('DOMContentLoaded', function() {
        var facilityRootDirectory = '<!--{$facilityRootDirectory|default:""|escape:"javascript"}-->';

        privacyDebugLog('Privacy dashboard bootstrap', {
            host: window.location.host,
            pathname: window.location.pathname,
            facilityRootDirectory: facilityRootDirectory,
            debugEnabled: privacyDebugEnabled
        });

        if (typeof LeafFormQuery === 'undefined') {
            console.error('LeafFormQuery is not available.');
            return;
        }

        fetchLaunchpadSitesFromReportBuilder(facilityRootDirectory)
            .then(async function(sites) {
                var hydrated = [];
                for (var i = 0; i < sites.length; i += 1) {
                    try {
                        var siteData = await hydrateSiteDetails(sites[i]);
                        if (siteData !== null) {
                            hydrated.push(siteData);
                        }
                    } catch (err) {
                        console.warn('Site hydration failed:', sites[i], err);
                    }
                }

                var pendingCount = hydrated.filter(function(row) {
                    return row && row.certified !== true;
                }).length;
                var certifiedCount = hydrated.filter(function(row) {
                    return row && row.certified === true;
                }).length;

                privacyDebugLog('Hydration complete', {
                    launchpadSites: sites.length,
                    hydratedSites: hydrated.length,
                    pendingCount: pendingCount,
                    certifiedCount: certifiedCount
                });

                renderPrivacyTables(hydrated);
            })
            .catch(function(error) {
                console.error('Failed to load Launchpad report builder sites:', error);
            });
    });
</script>