<style>
#content {
    margin: 1rem;
}
p {
    font-size: 1rem;
}
</style>
<script>
function scrubHTML(input) {
    if(input == undefined) {
        return '';
    }
    let t = new DOMParser().parseFromString(input, 'text/html').body;
    while(input != t.textContent) {
        return scrubHTML(t.textContent);
    }
    return t.textContent;
}

// iframeSuffix preserves ?iframe=1 through the redirects below so chromeless pages stay chromeless
const iframeSuffix = new URLSearchParams(window.location.search).get('iframe') == 1 ? '&iframe=1' : '';

// URL_INDICATOR_ID is the data field on this form that records the URL the request originated from
const URL_INDICATOR_ID = 141;

// SUPPORT_FORM_ID / SUPPORT_REQUEST_TITLE identify the LEAF Support consultation workflow this report is tied to
const SUPPORT_FORM_ID = 'form_cea1d';
const SUPPORT_REQUEST_TITLE = 'Consultation Request from Help Library';

// findIncompleteRequest returns the record ID (int) of the current user's incomplete request, or 0 if none
async function findIncompleteRequest(categoryID, requestTitle) {
    let query = new LeafFormQuery();
    query.addTerm('userID', '=', `<!--{$userID|escape:'quotes'}-->`);
    query.addTerm('categoryID', '=', categoryID);
    query.addTerm('title', '=', requestTitle);
    query.addTerm('submitted', '=', 0);
    query.addTerm('deleted', '=', 0);

    let res = await query.execute();
    if(Object.keys(res).length > 0) {
        return Object.keys(res)[0];
    }
    else {
        return 0;
    }
}

// setURLField stores the originating URL on the new record via the url data field
async function setURLField(recordID, sourceURL) {
    console.log(sourceURL);
    if(sourceURL == '') {
        return;
    }
    console.log(recordID, sourceURL);
    let formData = new FormData();
    formData.append('CSRFToken', '<!--{$CSRFToken}-->');
    formData.append(`${URL_INDICATOR_ID}`, sourceURL);
    try {
        await fetch(`api/form/${recordID}`, {
            method: 'POST',
            body: formData
        }).then(function(){console.log('here')});
    } catch(err) {
        console.error('Unable to set URL field: ' + err);
    }
}

async function startNewRequest(categoryID, requestTitle, sourceURL) {
    let formData = new FormData();
    formData.append('CSRFToken', '<!--{$CSRFToken}-->');
    formData.append(`num${categoryID}`, 1);
    formData.append('title', requestTitle);
    let recordID = await fetch('api/form/new', {
        method: 'POST',
        body: formData
    }).then(res => res.json());
    
    if(!isNaN(recordID) && isFinite(recordID) && recordID != 0) {
        await setURLField(recordID, sourceURL);
        window.location = 'index.php?a=view&recordID=' + recordID + iframeSuffix;
    }
    else {
        alert(recordID + '\n\nPlease contact your primary administrator.');
    }
}

async function main() {
    document.querySelector('title').innerText = 'LEAF Support Request';

    const urlParams = new URLSearchParams(window.location.search);
    let categoryID = SUPPORT_FORM_ID;
    let requestTitle = scrubHTML(urlParams.get('title')) || SUPPORT_REQUEST_TITLE;
    let sourceURL = scrubHTML(urlParams.get('url') ?? urlParams.get('src'));

    let incompleteRequestID = await findIncompleteRequest(categoryID, requestTitle);
    if(incompleteRequestID > 0) {
        await setURLField(incompleteRequestID, sourceURL);
        window.location = 'index.php?a=view&recordID=' + incompleteRequestID + iframeSuffix;
    }
    else {
        startNewRequest(categoryID, requestTitle, sourceURL);
    }
}

document.addEventListener('DOMContentLoaded', main);
</script>

