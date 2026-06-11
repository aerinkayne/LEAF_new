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
    <p>This report separates pending sites from certified sites mapped to this Nexus orgchart.</p>

    <div id="pageloadIndicator" role="status" aria-live="polite" aria-busy="true">
        <div style="text-align: center; font-size: 24px; font-weight: bold; background-color: white; padding: 16px;">
            Loading... <img src="images/largespinner.gif" alt="" />
            <div id="pageloadStatusText" style="font-size: 16px; font-weight: normal; margin-top: 8px;"></div>
        </div>
    </div>

    <div id="privacy-dashboard-results">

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
    </div>
</div> <!-- close main content -->

<script src="/app/libs/js/LEAF/formQuery.js"></script>
<script>
    /**
     * Pulls site rows from the Launchpad report-builder source.
     */
    async function fetchLaunchpadSitesFromReportBuilder(facilityRootDirectory) {
        // Preprod Launchpad report-builder root URL.
        var launchpadRoot = 'https://' + window.location.host + '/launchpad/';
        var debugPrefix = 'Privacy Dashboard debug:';

        // Launchpad query constraints.
        var concurStepActionIndicator = '4';
        var currentStatusMatch = 'Launchpad:Site is Online';
        var statusValueCandidates = [
            'Launchpad:Site is Online',
            'Site is Online',
            'Online'
        ];

        if (!facilityRootDirectory) {
            console.warn('fetchLaunchpadSitesFromReportBuilder: facilityRootDirectory is empty; proceeding with category-only fallbacks for diagnostics.');
        }

        // Resolve category and indicator IDs dynamically per environment.
        var launchpadCategoryID = null;
        var legacyLaunchpadCategoryID = 'form_68e7f';
        var facilityRootDirectoryIndicator = null;
        var siteNameIndicator = null;
        var resolvedFacilityRootDirectoryValue = null;
        var facilityRootCandidates = buildFacilityRootCandidates(facilityRootDirectory);

        console.info(debugPrefix, 'initial inputs', {
            launchpadRoot: launchpadRoot,
            facilityRootDirectory: facilityRootDirectory,
            facilityRootCandidates: facilityRootCandidates,
            legacyLaunchpadCategoryID: legacyLaunchpadCategoryID,
            concurStepActionIndicator: concurStepActionIndicator,
            currentStatusMatch: currentStatusMatch,
            statusValueCandidates: statusValueCandidates
        });

        function buildFacilityRootCandidates(inputValue) {
            var raw = String(inputValue || '').trim();
            if (!raw) {
                return [];
            }

            var withoutLeadingSlash = raw.replace(/^\/+/, '');
            var withoutTrailingSlash = withoutLeadingSlash.replace(/\/+$/, '');

            var candidates = [
                raw,
                withoutLeadingSlash,
                withoutTrailingSlash,
                '/' + withoutLeadingSlash,
                '/' + withoutTrailingSlash,
                withoutLeadingSlash + '/',
                withoutTrailingSlash + '/'
            ];

            var deduped = [];
            var seen = {};
            for (var i = 0; i < candidates.length; i += 1) {
                var candidate = String(candidates[i] || '').trim();
                if (!candidate || seen[candidate]) {
                    continue;
                }
                seen[candidate] = true;
                deduped.push(candidate);
            }

            return deduped;
        }

        try {
            var indicatorsResp = await fetch(launchpadRoot + 'api/form/indicator/list?x-filterData=categoryID,categoryName,indicatorID,name');
            var indicatorCatalog = await indicatorsResp.json();

            if (Array.isArray(indicatorCatalog) && indicatorCatalog.length > 0) {
                function normalizeName(value) {
                    return String(value || '').trim().toLowerCase();
                }

                function hasTokens(name, tokens) {
                    var n = normalizeName(name);
                    return tokens.every(function(t) {
                        return n.indexOf(String(t).toLowerCase()) !== -1;
                    });
                }

                function findIndicator(indicators, matcher) {
                    for (var i = 0; i < indicators.length; i += 1) {
                        if (matcher(indicators[i])) {
                            return indicators[i];
                        }
                    }
                    return null;
                }

                var categoryMap = {};
                for (var c = 0; c < indicatorCatalog.length; c += 1) {
                    var catalogItem = indicatorCatalog[c] || {};
                    var categoryID = String(catalogItem.categoryID || '');
                    if (!categoryID) {
                        continue;
                    }

                    if (!categoryMap[categoryID]) {
                        categoryMap[categoryID] = {
                            categoryID: categoryID,
                            categoryName: String(catalogItem.categoryName || ''),
                            indicators: []
                        };
                    }

                    categoryMap[categoryID].indicators.push(catalogItem);
                }

                var categories = Object.keys(categoryMap).map(function(categoryID) {
                    return categoryMap[categoryID];
                });

                function rankCategory(category) {
                    var categoryName = normalizeName(category && category.categoryName);
                    if (categoryName === 'a. technical setup launchpad') {
                        return 0;
                    }
                    if (hasTokens(categoryName, ['technical', 'setup', 'launchpad'])) {
                        return 1;
                    }
                    if (categoryName === 'launchpad') {
                        return 2;
                    }
                    if (categoryName.indexOf('launchpad') !== -1) {
                        return 3;
                    }
                    if (String(category && category.categoryID || '') === String(legacyLaunchpadCategoryID)) {
                        return 4;
                    }
                    return 10;
                }

                categories.sort(function(a, b) {
                    var rankDiff = rankCategory(a) - rankCategory(b);
                    if (rankDiff !== 0) {
                        return rankDiff;
                    }
                    return String(a.categoryID).localeCompare(String(b.categoryID));
                });

                console.info(debugPrefix, 'category candidates', categories.map(function(category) {
                    return {
                        categoryID: category.categoryID,
                        categoryName: category.categoryName,
                        rank: rankCategory(category),
                        indicatorCount: (category.indicators || []).length
                    };
                }).slice(0, 20));

                function indicatorLooksLikeFacilityRoot(indicator) {
                    var n = normalizeName(indicator && indicator.name);
                    return hasTokens(n, ['facility', 'root'])
                        || hasTokens(n, ['facility', 'root', 'directory'])
                        || n.indexOf('facilityroot') !== -1;
                }

                function indicatorLooksLikeSiteName(indicator) {
                    var n = normalizeName(indicator && indicator.name);
                    return hasTokens(n, ['site', 'name'])
                        || hasTokens(n, ['site', 'title'])
                        || n === 'site';
                }

                var facilityInd = null;
                var siteNameInd = null;
                var categoryWithAnyRows = null;
                for (var x = 0; x < categories.length; x += 1) {
                    var scopedIndicators = categories[x].indicators;
                    var candidateFacilityInd = findIndicator(scopedIndicators, indicatorLooksLikeFacilityRoot);
                    var candidateSiteNameInd = findIndicator(scopedIndicators, indicatorLooksLikeSiteName);

                    console.info(debugPrefix, 'category probe', {
                        categoryID: categories[x].categoryID,
                        categoryName: categories[x].categoryName,
                        facilityMatch: candidateFacilityInd ? { id: candidateFacilityInd.indicatorID, name: candidateFacilityInd.name } : null,
                        siteNameMatch: candidateSiteNameInd ? { id: candidateSiteNameInd.indicatorID, name: candidateSiteNameInd.name } : null
                    });

                    if (candidateFacilityInd && candidateSiteNameInd) {
                        var candidateCategoryID = String(categories[x].categoryID);

                        var categoryProbe = new LeafFormQuery();
                        categoryProbe.setRootURL(launchpadRoot);
                        categoryProbe.addTerm('categoryID', '=', candidateCategoryID);
                        categoryProbe.addTerm('deleted', '=', 0);
                        categoryProbe.setLimit(1);
                        categoryProbe.setExtraParams('&x-filterData=recordID');
                        var categoryProbeRows = await categoryProbe.execute();
                        var categoryProbeCount = Object.keys(categoryProbeRows || {}).length;

                        var facilityProbeMatch = false;
                        if (facilityRootCandidates.length > 0) {
                            for (var fp = 0; fp < facilityRootCandidates.length; fp += 1) {
                                var candidateFacilityRoot = facilityRootCandidates[fp];
                                var facilityProbe = new LeafFormQuery();
                                facilityProbe.setRootURL(launchpadRoot);
                                facilityProbe.addTerm('categoryID', '=', candidateCategoryID);
                                facilityProbe.addDataTerm('data', String(candidateFacilityInd.indicatorID), '=', candidateFacilityRoot);
                                facilityProbe.addTerm('deleted', '=', 0);
                                facilityProbe.setLimit(1);
                                facilityProbe.setExtraParams('&x-filterData=recordID');
                                var facilityProbeRows = await facilityProbe.execute();
                                if (Object.keys(facilityProbeRows || {}).length > 0) {
                                    facilityProbeMatch = true;
                                    break;
                                }
                            }
                        }

                        console.info(debugPrefix, 'category data probe', {
                            categoryID: candidateCategoryID,
                            categoryName: categories[x].categoryName,
                            anyRows: categoryProbeCount > 0,
                            facilityProbeMatch: facilityProbeMatch,
                            facilityIndicator: candidateFacilityInd ? { id: candidateFacilityInd.indicatorID, name: candidateFacilityInd.name } : null,
                            siteIndicator: candidateSiteNameInd ? { id: candidateSiteNameInd.indicatorID, name: candidateSiteNameInd.name } : null
                        });

                        if (facilityProbeMatch) {
                            launchpadCategoryID = candidateCategoryID;
                            facilityInd = candidateFacilityInd;
                            siteNameInd = candidateSiteNameInd;
                            break;
                        }

                        if (!categoryWithAnyRows && categoryProbeCount > 0) {
                            categoryWithAnyRows = {
                                categoryID: candidateCategoryID,
                                facilityInd: candidateFacilityInd,
                                siteNameInd: candidateSiteNameInd
                            };
                        }
                    }
                }

                if ((!facilityInd || !siteNameInd) && categoryWithAnyRows) {
                    launchpadCategoryID = categoryWithAnyRows.categoryID;
                    facilityInd = categoryWithAnyRows.facilityInd;
                    siteNameInd = categoryWithAnyRows.siteNameInd;
                    console.warn(debugPrefix, 'no category matched facility probes; using first category with records', {
                        categoryID: launchpadCategoryID,
                        facilityIndicatorID: facilityInd ? facilityInd.indicatorID : null,
                        siteIndicatorID: siteNameInd ? siteNameInd.indicatorID : null
                    });
                }

                if (facilityInd && siteNameInd) {
                    facilityRootDirectoryIndicator = String(facilityInd.indicatorID);
                    siteNameIndicator = String(siteNameInd.indicatorID);

                    console.info(debugPrefix, 'resolved indicators', {
                        launchpadCategoryID: launchpadCategoryID,
                        launchpadCategoryName: categories.find(function(category) { return String(category.categoryID) === String(launchpadCategoryID); })
                            ? categories.find(function(category) { return String(category.categoryID) === String(launchpadCategoryID); }).categoryName
                            : null,
                        facilityRootDirectoryIndicator: facilityRootDirectoryIndicator,
                        facilityRootDirectoryIndicatorName: facilityInd.name,
                        siteNameIndicator: siteNameIndicator,
                        siteNameIndicatorName: siteNameInd.name
                    });

                    for (var f = 0; f < facilityRootCandidates.length; f += 1) {
                        var probeFacilityRoot = facilityRootCandidates[f];

                        var probe = new LeafFormQuery();
                        probe.setRootURL(launchpadRoot);
                        probe.addTerm('categoryID', '=', launchpadCategoryID);
                        probe.addDataTerm('stepAction', concurStepActionIndicator, '=', 'concur');
                        probe.addDataTerm('data', facilityRootDirectoryIndicator, '=', probeFacilityRoot);
                        probe.join('status');
                        probe.addTerm('stepTitle', '=', currentStatusMatch);
                        probe.addTerm('deleted', '=', 0);
                        probe.setLimit(1);
                        probe.setExtraParams('&x-filterData=recordID');

                        var probeRows = await probe.execute();
                        var probeCount = Object.keys(probeRows || {}).length;
                        console.info(debugPrefix, 'facility probe result', {
                            probeFacilityRoot: probeFacilityRoot,
                            rowCount: probeCount
                        });
                        if (probeRows && Object.keys(probeRows).length > 0) {
                            resolvedFacilityRootDirectoryValue = probeFacilityRoot;
                            break;
                        }
                    }

                    if (!resolvedFacilityRootDirectoryValue) {
                        console.warn(debugPrefix, 'no facility probe candidate matched; falling back to raw facilityRootDirectory', {
                            facilityRootDirectory: facilityRootDirectory,
                            facilityRootCandidates: facilityRootCandidates
                        });
                    }
                }
            }
        } catch (err) {
            console.warn('Unable to dynamically resolve Launchpad indicators:', err);
        }

        if (!launchpadCategoryID || !facilityRootDirectoryIndicator || !siteNameIndicator) {
            console.error('Unable to resolve Launchpad category and required indicators for Privacy Dashboard query.');
            return [];
        }

        if (resolvedFacilityRootDirectoryValue && resolvedFacilityRootDirectoryValue !== facilityRootDirectory) {
            console.info('Privacy Dashboard: using normalized facility root directory filter value:', resolvedFacilityRootDirectoryValue);
        }

        var facilityRootFilterValue = resolvedFacilityRootDirectoryValue || facilityRootDirectory;

        console.info(debugPrefix, 'query base params', {
            launchpadCategoryID: launchpadCategoryID,
            facilityRootDirectoryIndicator: facilityRootDirectoryIndicator,
            siteNameIndicator: siteNameIndicator,
            facilityRootFilterValue: facilityRootFilterValue,
            currentStatusMatch: currentStatusMatch,
            statusValueCandidates: statusValueCandidates
        });

        function buildLaunchpadQuery(options) {
            var q = new LeafFormQuery();
            q.setRootURL(launchpadRoot);
            q.addTerm('categoryID', '=', launchpadCategoryID);

            if (options.includeStepAction) {
                q.addDataTerm('stepAction', concurStepActionIndicator, '=', 'concur');
            }

            if (options.includeFacilityFilter && facilityRootFilterValue) {
                q.addDataTerm('data', facilityRootDirectoryIndicator, '=', facilityRootFilterValue);
            }

            if (options.includeStatusMatch) {
                q.join('status');
                q.addTerm('stepTitle', '=', options.statusMatchValue || currentStatusMatch);
            }

            q.addTerm('deleted', '=', 0);
            q.getData([facilityRootDirectoryIndicator, siteNameIndicator]);
            q.setLimit(options.limit || 100);
            q.setExtraParams('&x-filterData=recordID,title');
            return q;
        }

        var queryStrategies = [
            {
                name: 'strict',
                includeStepAction: true,
                includeFacilityFilter: true,
                includeStatusMatch: true,
                statusMatchValue: statusValueCandidates[0],
                limit: 100
            },
            {
                name: 'strict-alt-status-1',
                includeStepAction: true,
                includeFacilityFilter: true,
                includeStatusMatch: true,
                statusMatchValue: statusValueCandidates[1],
                limit: 100
            },
            {
                name: 'strict-alt-status-2',
                includeStepAction: true,
                includeFacilityFilter: true,
                includeStatusMatch: true,
                statusMatchValue: statusValueCandidates[2],
                limit: 100
            },
            {
                name: 'no-status-filter',
                includeStepAction: true,
                includeFacilityFilter: true,
                includeStatusMatch: false,
                limit: 150
            },
            {
                name: 'no-step-action-and-facility',
                includeStepAction: false,
                includeFacilityFilter: true,
                includeStatusMatch: false,
                limit: 200
            },
            {
                name: 'category-only',
                includeStepAction: false,
                includeFacilityFilter: false,
                includeStatusMatch: false,
                limit: 400
            }
        ];

        var rows = [];
        var strategyUsed = null;
        var strategyDebug = [];

        console.info(debugPrefix, 'query fallback order', queryStrategies.map(function(strategy) {
            return {
                name: strategy.name,
                includeStepAction: strategy.includeStepAction,
                includeFacilityFilter: strategy.includeFacilityFilter,
                includeStatusMatch: strategy.includeStatusMatch,
                statusMatchValue: strategy.statusMatchValue || null,
                limit: strategy.limit
            };
        }));

        for (var s = 0; s < queryStrategies.length; s += 1) {
            var strategy = queryStrategies[s];
            var strategyResponse = await buildLaunchpadQuery(strategy).execute();
            var strategyRows = Object.values(strategyResponse || {});
            strategyDebug.push({
                name: strategy.name,
                includeStepAction: strategy.includeStepAction,
                includeFacilityFilter: strategy.includeFacilityFilter,
                includeStatusMatch: strategy.includeStatusMatch,
                statusMatchValue: strategy.statusMatchValue || null,
                limit: strategy.limit,
                rowCount: strategyRows.length
            });

            console.info(debugPrefix, 'strategy result', {
                name: strategy.name,
                rowCount: strategyRows.length,
                sampleRows: strategyRows.slice(0, 3).map(summarizeRowForDebug),
                filters: {
                    stepAction: strategy.includeStepAction ? concurStepActionIndicator : null,
                    status: strategy.includeStatusMatch ? (strategy.statusMatchValue || currentStatusMatch) : null,
                    facilityFilter: strategy.includeFacilityFilter ? facilityRootFilterValue : null,
                    categoryID: launchpadCategoryID
                }
            });

            if (strategyRows.length > 0) {
                rows = strategyRows;
                strategyUsed = strategy.name;
                break;
            }
        }

        console.info(debugPrefix, 'query strategy results', {
            strategyUsed: strategyUsed,
            strategies: strategyDebug
        });

        if (!strategyUsed) {
            console.warn(debugPrefix, 'all query strategies returned 0 rows', {
                launchpadCategoryID: launchpadCategoryID,
                facilityRootFilterValue: facilityRootFilterValue,
                currentStatusMatch: currentStatusMatch,
                statusValueCandidates: statusValueCandidates,
                concurStepActionIndicator: concurStepActionIndicator
            });
        }

        function normalizeSiteKey(value) {
            return String(value || '')
                .trim()
                .toLowerCase()
                .replace(/^\/+/, '')
                .replace(/\//g, '__');
        }

        function normalizeFacilityRoot(value) {
            return String(value || '')
                .trim()
                .toLowerCase()
                .replace(/^\/+/, '')
                .replace(/\/+$/, '');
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

        function summarizeRowForDebug(row) {
            return {
                recordID: row && row.recordID ? row.recordID : null,
                title: row && row.title ? row.title : null,
                status: row && row.status && row.status.stepTitle ? row.status.stepTitle : null,
                stepAction: row && row.s1 && row.s1.stepAction ? row.s1.stepAction : null,
                facilityRoot: readIndicator(row, facilityRootDirectoryIndicator),
                siteName: readIndicator(row, siteNameIndicator)
            };
        }

        var filteredRows = rows;
        if (strategyUsed === 'category-only' && facilityRootCandidates.length > 0) {
            var candidateMap = {};
            for (var rc = 0; rc < facilityRootCandidates.length; rc += 1) {
                candidateMap[normalizeFacilityRoot(facilityRootCandidates[rc])] = true;
            }

            filteredRows = rows.filter(function(row) {
                var rowFacility = readIndicator(row, facilityRootDirectoryIndicator);
                return !!candidateMap[normalizeFacilityRoot(rowFacility)];
            });

            console.info(debugPrefix, 'category-only post-filter', {
                preFilterRows: rows.length,
                postFilterRows: filteredRows.length,
                facilityRootCandidates: facilityRootCandidates
            });
        }

        var sites = filteredRows.map(function(row) {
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

        console.info(debugPrefix, 'final mapped sites', {
            rawRows: rows.length,
            filteredRows: filteredRows.length,
            mappedSites: sites.length,
            sampleSites: sites.slice(0, 5)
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

    function buildLeafSecureQuery(sitePath, limit) {
        var query = new LeafFormQuery();
        query.setRootURL('https://' + window.location.host + ensureLeadingSlash(sitePath) + '/');
        query.addTerm('categoryID', '=', 'leaf_secure');
        query.addTerm('deleted', '=', 0);
        query.join('action_history');
        query.getData([-1, -4]);
        query.setLimit(limit || 25);
        query.setExtraParams('&x-filterData=recordID,submitted,lastStatus,title,action_history.time,action_history.actionTextPasttense,action_history.actionType');
        return query;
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

            try {
                var probeQuery = buildLeafSecureQuery(candidate, 1);
                await probeQuery.execute();
                portalBaseCache[key] = candidate;
                return candidate;
            } catch (err) {
                // Continue trying other candidate paths.
            }
        }

        throw new Error('Unable to resolve working portal API path for site: ' + sitePath);
    }

    async function fetchLeafSecureRecords(sitePath) {
        var portalBasePath = await resolvePortalBasePath(sitePath);
        var query = buildLeafSecureQuery(portalBasePath, 25);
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