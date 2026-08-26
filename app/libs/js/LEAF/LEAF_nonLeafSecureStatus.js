if(document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', leaf_addPiiWarningNotice);
} else {
    leaf_addPiiWarningNotice();
}

function leaf_addPiiWarningNotice() {
    let alertEl = document.querySelector('#headerHelp .alert');
    if(alertEl !== null) {
        alertEl.style.display = 'none';
    }
    let bodyEl = document.querySelector('body');
    if(bodyEl !== null) {
        const styles = "display:block;background-color:#d00d2d;padding:3px 6px;color:#fff;font-family:sans-serif;letter-spacing:0.5px;width:100%;";
        const htmlContent = `<div class="phi_warning" style="${styles}">Do not enter PHI/PII</div>`;

        bodyEl.insertAdjacentHTML('afterbegin', htmlContent)
    }
}