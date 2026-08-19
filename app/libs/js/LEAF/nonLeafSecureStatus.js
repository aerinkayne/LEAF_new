if(document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', addPiiWarningNotice);
} else {
    addPiiWarningNotice();
}

function addPiiWarningNotice() {
    let alertEl = document.querySelector('#headerHelp .alert');
    if(alertEl !== null) {
        alertEl.style.display = 'none';
    }
    let bodyEl = document.querySelector('body');
    if(bodyEl !== null) {
        bodyEl.style.position = 'relative';
        let newEl = document.createElement('div');
        newEl.className = 'phi_warning';
        const textnode = document.createTextNode("Do not enter PHI/PII");
        newEl.appendChild(textnode);
        bodyEl.insertBefore(newEl, bodyEl.children[0]);
    }
}