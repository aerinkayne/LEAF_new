<div style="padding: 1rem; background-color: #fff; border: 1px solid #d9d9d9; border-radius: 4px; margin-bottom: 1rem;">
    <h2 style="margin-top: 0;">Privacy Dashboard</h2>
    <p style="margin-bottom: 0.5rem;">
        LEAF-S Certified Site Report
    </p>
    <p style="margin: 0;">
        This report displays all LEAF-S certified sites mapped to this Nexus orgchart.
    </p>
</div>

<div style="padding: 1rem; background-color: #f7f7f7; border: 1px solid #ddd; border-radius: 4px; margin-bottom: 1rem;">
    <div id="privacy-loading" style="text-align: center; padding: 2rem;">
        <p>Loading certified sites...</p>
    </div>
    <div id="privacy-error" style="display: none; padding: 1rem; background-color: #f8d7da; border: 1px solid #f5c6cb; border-radius: 4px; color: #721c24;">
        <!-- Error message will be inserted here -->
    </div>
    <div id="privacy-content" style="display: none;">
        <table style="width: 100%; border-collapse: collapse;">
            <thead>
                <tr style="background-color: #f0f0f0; border-bottom: 2px solid #999;">
                    <th style="padding: 0.75rem; text-align: left; font-weight: bold; border-right: 1px solid #ddd;">Site Path</th>
                    <th style="padding: 0.75rem; text-align: left; font-weight: bold; border-right: 1px solid #ddd;">Launch Pad ID</th>
                    <th style="padding: 0.75rem; text-align: left; font-weight: bold; border-right: 1px solid #ddd;">Certified</th>
                    <th style="padding: 0.75rem; text-align: left; font-weight: bold;">Certified Date</th>
                </tr>
            </thead>
            <tbody id="privacy-sites-tbody">
                <!-- Rows will be inserted here -->
            </tbody>
        </table>
    </div>
</div>

<script>
document.addEventListener('DOMContentLoaded', function() {
    // Call API to fetch certified sites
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
        var tbody = document.getElementById('privacy-sites-tbody');

        if (data.error) {
            errorDiv.textContent = data.error;
            errorDiv.style.display = 'block';
            loadingDiv.style.display = 'none';
            return;
        }

        if (!Array.isArray(data) || data.length === 0) {
            tbody.innerHTML = '<tr><td colspan="4" style="padding: 1rem; text-align: center; color: #666;">No certified sites found.</td></tr>';
        } else {
            data.forEach(function(site) {
                var row = document.createElement('tr');
                row.style.borderBottom = '1px solid #ddd';

                var certifiedText = site.certified ? 'Yes' : 'No';
                var certifiedColor = site.certified ? '#28a745' : '#6c757d';

                var certDateText = site.certifiedAt ? new Date(site.certifiedAt * 1000).toLocaleString() : 'N/A';

                row.innerHTML = 
                    '<td style="padding: 0.75rem; border-right: 1px solid #ddd;">' + escapeHtml(site.site_path) + '</td>' +
                    '<td style="padding: 0.75rem; border-right: 1px solid #ddd;">' + escapeHtml(site.launchpadID || 'N/A') + '</td>' +
                    '<td style="padding: 0.75rem; border-right: 1px solid #ddd; font-weight: bold; color: ' + certifiedColor + ';">' + certifiedText + '</td>' +
                    '<td style="padding: 0.75rem;">' + certDateText + '</td>';

                tbody.appendChild(row);
            });
        }

        loadingDiv.style.display = 'none';
        contentDiv.style.display = 'block';
    })
    .catch(function(error) {
        var loadingDiv = document.getElementById('privacy-loading');
        var errorDiv = document.getElementById('privacy-error');

        errorDiv.textContent = 'Error loading certified sites: ' + error.message;
        errorDiv.style.display = 'block';
        loadingDiv.style.display = 'none';
    });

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

