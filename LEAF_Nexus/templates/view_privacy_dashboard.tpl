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

    <div id="privacy-loading" style="text-align: center; padding: 2rem;">
        <p>Loading site certification data...</p>
    </div>
    <div id="privacy-error" style="display: none; color: red;">
        <!-- Error message will be inserted here -->
    </div>
    <div id="privacy-content" style="display: none;">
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
                <!-- Pending rows will be inserted here -->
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
                <!-- Certified rows will be inserted here -->
            </tbody>
        </table>
    </div>
</div> <!-- close main content -->

<script>
document.addEventListener('DOMContentLoaded', function() {
    // Call API to fetch site certification data
    fetch('./api/privacy/sites', {
        method: 'GET',
        headers: {
            'Accept': 'application/json'
        }
    })
    .then(function(response) {
        if (!response.ok) {
            throw new Error('API request failed with status ' + response.status);
        }
        return response.json();
    })
    .then(function(data) {
        var loadingDiv = document.getElementById('privacy-loading');
        var errorDiv = document.getElementById('privacy-error');
        var contentDiv = document.getElementById('privacy-content');
        var pendingTbody = document.getElementById('privacy-pending-sites-tbody');
        var certifiedTbody = document.getElementById('privacy-certified-sites-tbody');

        if (data.error) {
            errorDiv.textContent = data.error;
            errorDiv.style.display = 'block';
            loadingDiv.style.display = 'none';
            return;
        }

        var pendingSites = Array.isArray(data.pendingSites) ? data.pendingSites : [];
        var certifiedSites = Array.isArray(data.certifiedSites) ? data.certifiedSites : [];

        renderPendingRows(pendingTbody, pendingSites);
        renderCertifiedRows(certifiedTbody, certifiedSites);

        loadingDiv.style.display = 'none';
        contentDiv.style.display = 'block';
    })
    .catch(function(error) {
        var loadingDiv = document.getElementById('privacy-loading');
        var errorDiv = document.getElementById('privacy-error');

        errorDiv.textContent = 'Error loading site certification data: ' + error.message;
        errorDiv.style.display = 'block';
        loadingDiv.style.display = 'none';
    });

    function renderPendingRows(tbody, sites) {
        if (sites.length === 0) {
            tbody.innerHTML = '<tr><td>No pending sites found.</td><td></td><td></td><td></td><td></td></tr>';
            return;
        }

        sites.forEach(function(site) {
            var row = document.createElement('tr');

            var dateSubmittedText = site.dateSubmitted
                ? new Date(site.dateSubmitted * 1000).toLocaleString()
                : 'No certification request created yet';
            var siteUrlCellHtml = buildSiteUrlCellHtml(site.site_url);

            var takeActionCellHtml = buildTakeActionCellHtml(site);

            row.innerHTML =
                '<td>' + escapeHtml(dateSubmittedText) + '</td>' +
                '<td>' + siteUrlCellHtml + '</td>' +
                '<td>' + escapeHtml(site.primary_admin || 'N/A') + '</td>' +
                '<td>' + escapeHtml(site.privacy_officer || 'N/A') + '</td>' +
                '<td>' + takeActionCellHtml + '</td>';

            tbody.appendChild(row);
        });
    }

    function renderCertifiedRows(tbody, sites) {
        if (sites.length === 0) {
            tbody.innerHTML = '<tr><td>No certified sites found.</td><td></td><td></td><td></td></tr>';
            return;
        }

        sites.forEach(function(site) {
            var row = document.createElement('tr');

            var dateApprovedText = site.certifiedAt ? new Date(site.certifiedAt * 1000).toLocaleString() : 'N/A';
            var siteUrlCellHtml = buildSiteUrlCellHtml(site.site_url);

            row.innerHTML =
                '<td>' + escapeHtml(dateApprovedText) + '</td>' +
                '<td>' + siteUrlCellHtml + '</td>' +
                '<td>' + escapeHtml(site.primary_admin || 'N/A') + '</td>' +
                '<td>' + escapeHtml(site.privacy_officer || 'N/A') + '</td>';

            tbody.appendChild(row);
        });
    }

    function formatLaunchpadId(launchpadId) {
        return launchpadId === null || typeof launchpadId === 'undefined' || launchpadId === ''
            ? 'N/A'
            : String(launchpadId);
    }

    function buildTakeActionCellHtml(site) {
        if (!site.leaf_secure_record_id) {
            return 'N/A';
        }

        var siteUrl = site.site_url;
        if (!siteUrl) {
            return 'N/A';
        }

        var trimmedUrl = String(siteUrl).trim();
        if (trimmedUrl === '') {
            return 'N/A';
        }

        var baseHref;
        if (/^https?:\/\//i.test(trimmedUrl)) {
            baseHref = trimmedUrl.replace(/\/?$/, '/');
        } else {
            var path = trimmedUrl.replace(/^\/\//, '/').replace(/^(?!\/)/, '/');
            baseHref = window.location.origin + path.replace(/\/?$/, '/');
        }

        var href = baseHref + 'index.php?a=printview&recordID=' + encodeURIComponent(site.leaf_secure_record_id);
        return '<a href=\"' + escapeHtml(href) + '\" class=\"buttonNorm\" target=\"_blank\" rel=\"noopener noreferrer\" style=\"text-align: center; font-weight: bold; white-space: normal; display: inline-block; color: inherit; text-decoration: none;\">Take Action</a>';
    }

    function buildSiteUrlCellHtml(siteUrl) {
        if (!siteUrl) {
            return 'N/A';
        }

        var trimmedUrl = String(siteUrl).trim();
        if (trimmedUrl === '') {
            return 'N/A';
        }

        var href;
        if (/^https?:\/\//i.test(trimmedUrl)) {
            href = trimmedUrl;
        } else {
            var path = trimmedUrl.replace(/^\/\//, '/').replace(/^(?!\/)/, '/');
            href = window.location.origin + path;
        }

        return '<a href="' + escapeHtml(href) + '" target="_blank" rel="noopener noreferrer">' + escapeHtml(trimmedUrl) + '</a>';
    }

    // Helper function to escape HTML characters
    function escapeHtml(text) {
        if (!text) return '';
        var map = {
            '&': '&amp;',
            '<': '&lt;',
            '>': '&gt;',
            '"': '&quot;',
            "'": '&#039;'
        };
        return text.replace(/[&<>"']/g, function(m) { return map[m]; });
    }
});
</script>

