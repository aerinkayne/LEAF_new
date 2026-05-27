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