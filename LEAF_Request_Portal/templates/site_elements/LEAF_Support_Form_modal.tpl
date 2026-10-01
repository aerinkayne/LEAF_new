<!--{*
    Shared "Request Support" form modal.
    Include this file on any page, then add trigger buttons such as:
    <button type="button" data-action="form-modal"
            data-modal-src="./report.php?a=LEAF_Start_Request&id=form_xxxxx&title=...&iframe=1"
            data-modal-title="...">Request Support</button>
    The data-modal-src must be page-relative (./report.php on portal pages, ../report.php on admin pages).
    Canonical copy: LEAF_Request_Portal/templates/site_elements/. Do not duplicate.
*}-->
<style>
    .supportFormModalOverlay {
        position: fixed;margin-bottom: 10px;
        inset: 0;
        background: rgba(0,0,0,0.82);
        z-index: 1000;
        display: flex;
        align-items: center;
        justify-content: center;
        padding: 24px;
    }
    .supportFormModalOverlay[hidden] {
        display: none;
    }
    .supportModalBox {
        background: #fff;
        width: min(1200px, 95vw);
        height: 88vh;
        max-height: 96vh;
        display: flex;
        flex-direction: column;
        border-radius: 8px;
        overflow: hidden;
    }
    .supportModalHeader {
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 12px;
        padding: 0px 16px;
        border-bottom: 1px solid #d9e8f6;
        flex-shrink: 0;
    }
    .supportModalHeader p {
        margin: 0;
    }
    .supportModalTitle {
        position: absolute;
        width: 1px;
        height: 1px;
        margin: -1px;
        padding: 0;
        overflow: hidden;
        clip: rect(0, 0, 0, 0);
        white-space: nowrap;
        border: 0;
    }
    #supportOpenNewWindow {
        display: inline-flex;
        align-items: center;
        gap: 6px;
        font-size: 1.2em;
        font-weight: bold;
    }
    .supportExtIcon {
        display: inline-block;
        background-color: rgb(26, 68, 128);
        -webkit-mask: url(/app/libs/material_icons/call_made.svg) center / contain no-repeat;
        mask: url(/app/libs/material_icons/call_made.svg) center / contain no-repeat;
    }
    #supportOpenNewWindow .supportExtIcon {
        width: 16px;
        height: 16px;
    }
    .supportFormModalOverlay .supportHomeBtn .supportExtIcon {
        width: 24px;
        height: 24px;
        -webkit-mask: url(/app/libs/material_icons/home.svg) center / contain no-repeat;
        mask: url(/app/libs/material_icons/home.svg) center / contain no-repeat;
    }

    .supportFormModalOverlay #supportOpenNewWindow,
    .supportFormModalOverlay #supportOpenNewWindow:visited,
    .supportFormModalOverlay .supportHomeBtn,
    .supportFormModalOverlay .supportHomeBtn:visited {
        color: #1a4480;
    }

    .supportModalClose {
        position: static;
        width: 32px;
        height: 32px;
        background: transparent;
        color: #3d4551;
        border: none;
        flex-shrink: 0;
        border-radius: 50%;
        cursor: pointer;
    }
    
    button:not(:disabled).supportModalClose:focus {
        outline: none;
    }

    .supportModalClose:hover {
        background: #eff6fb;
        color: #005ea2;
    }

    .supportModalCloseIcon {
        font-size: 1.2rem;
    }
    .supportBanner {
        display: flex;
        flex-flow: row;
        justify-content: flex-end;
        align-items: center;
        background: rgb(217, 232, 246);
        padding: 20px 24px;
        border-bottom: 2px solid rgb(26, 68, 128);
        flex-shrink: 0;
        margin-bottom: 10px;
    }
    .supportBannerArrow {
        width: 32px;
        height: 32px;
        background-color: rgb(26, 68, 128);
        -webkit-mask: url(/app/libs/material_icons/info.svg) center / contain no-repeat;
        mask: url(/app/libs/material_icons/info.svg) center / contain no-repeat;
        flex-shrink: 0;
    }
    .supportBannerText {
        display: flex;
        flex-flow: column;
        justify-content: center;
        align-items: start;
        flex: 0 1 calc(59.36% - 32px);
        margin-left: 8px;
    }
    .supportBannerHeading {
        color: rgb(26, 68, 128);
        font-size: 1.1em;
        font-weight: bold;
    }
    
    .supportFormModalOverlay .supportHomeBtn {
        display: inline-flex;
        align-items: center;
        gap: 4px;
        border: 2px solid rgb(26, 68, 128);
        border-radius: 4px;
        padding: 4px 13px;
        text-decoration: none;
        font-weight: bold;
        white-space: nowrap;
        flex-shrink: 0;
        background: #fff;
    }
    .supportBannerHome {
        /*flex: 0 0 221px;*/
        margin-left: 24px;
    }
    .supportModalFrameWrap {
        flex: 1;
        min-height: 0;
    }
    .supportModalFrameWrap iframe {
        width: 100%;
        height: 100%;
        border: 0;
        display: block;
        margin: 0;
    }
    html.supportModalOpen {
        overflow: hidden;
        scrollbar-gutter: stable;
    }
    @media (max-width: 640px) {
        .supportModalBox {
            max-height: 100vh;
            height: 100vh;
            width: 100vw;
            border-radius: 0;
        }
    }
</style>

<div class="supportFormModalOverlay" id="supportFormModal" role="dialog" aria-modal="true" aria-labelledby="supportFormModalTitle" hidden>
    <div class="supportModalBox">
        <div class="supportModalHeader">
            <p><a id="supportOpenNewWindow" class="closeAfterClick" target="_blank" href=""><span class="supportExtIcon" aria-hidden="true"></span>Open in new tab</a></p>
            <h1 class="supportModalTitle" id="supportFormModalTitle"></h1>
            <button class="supportModalClose" id="supportFormModalClose" aria-label="Close">
                <span class="supportModalCloseIcon" aria-hidden="true">&#10005;</span>
            </button>
        </div>
        <div class="supportBanner">
            <div class="supportBannerArrow" aria-hidden="true"></div>
            <div class="supportBannerText">
                <span class="supportBannerHeading">By submitting this form, you are requesting a direct consultation with the LEAF Support team.</span>
                <span class="supportBannerSub">If you're looking for self-service resources, please visit the LEAF homepage.</span>
            </div>
            <div class="supportBannerHome"><a href="https://leaf.va.gov/launchpad/" class="supportHomeBtn closeAfterClick" target="_blank"><span class="supportExtIcon" aria-hidden="true"></span>Go to LEAF homepage</a></div>
        </div>
        <div class="supportModalFrameWrap">
            <iframe id="supportFormModalFrame" src="" title=""></iframe>
        </div>
    </div>
</div>

<script type="text/javascript">
let formModalTrigger = null;

// Make everything outside the modal inert (unreachable to keyboard/AT) while it is open
function leaf_setBackdropInert(inert) {
    document.querySelectorAll('body > :not(#supportFormModal)').forEach(function(el) {
        el.inert = inert;
    });
}

// Keep Shift+Tab from escaping the modal; forward Tab into the frame is allowed
// (exiting the end of the frame is handled by the frame trap below)
function leaf_supportModalTrapFocus(e) {
    if (e.key !== 'Tab') return;
    var first = document.getElementById("supportOpenNewWindow");
    var frame = document.getElementById("supportFormModalFrame");
    if (e.shiftKey && document.activeElement === first) {
        e.preventDefault();
        frame.focus();
    }
}

// Once the form loads in the iframe, keep focus inside the modal there as well (same-origin)
function leaf_attachFrameFocusTrap() {
    var frame = document.getElementById("supportFormModalFrame");
    if (!frame) return;
    frame.addEventListener('load', function() {
        var doc;
        try {
            doc = frame.contentDocument;
        } catch (err) {
            return; // cross-origin: nothing to trap
        }
        if (!doc) return;
        doc.addEventListener('keydown', function(e) {
            if (e.key !== 'Tab') return;
            var focusables = Array.prototype.filter.call(
                doc.querySelectorAll('a[href], button:not([disabled]), input:not([type="hidden"]), select, textarea, [tabindex]:not([tabindex="-1"])'),
                function(el) { return el.offsetWidth > 0 || el.offsetHeight > 0 || el === doc.activeElement; }
            );
            if (focusables.length === 0) return;
            var first = focusables[0];
            var last = focusables[focusables.length - 1];
            if (!e.shiftKey && doc.activeElement === last) {
                e.preventDefault();
                document.getElementById("supportOpenNewWindow").focus();
            }
            else if (e.shiftKey && doc.activeElement === first) {
                e.preventDefault();
                document.getElementById("supportFormModalClose").focus();
            }
        });
    });
}

// leaf_getSupportSourceURL returns the portal root of the page the modal was launched from, '' if unknown
function leaf_getSupportSourceURL() {
    const endpoints = ['admin', 'api', 'login', 'index.php', 'report.php', 'open.php'];
    try {
        let params = new URLSearchParams(window.location.search);
        let pageURL = params.get('url') || params.get('src') || window.location.href;
        if (!pageURL) return '';
        let u = new URL(pageURL, window.location.origin);
        let segments = u.pathname.split('/').filter(Boolean);
        let idx = segments.findIndex(s => endpoints.indexOf(s) != -1);
        u.search = '';
        u.hash = '';
        if (idx == -1) {
            // no known LEAF endpoint in the path: keep the path as a breadcrumb back to the source
            return u.toString();
        }
        u.pathname = '/' + segments.slice(0, idx).join('/');
        return u.toString();
    } catch(err) {}
    return '';
}

// Open the modal
function leaf_openFormModal(src, title, trigger) {
    var modal = document.getElementById("supportFormModal");
    var frame = document.getElementById("supportFormModalFrame");
    var titleEl = document.getElementById("supportFormModalTitle");
    var openNewWindow = document.getElementById("supportOpenNewWindow");
    if (!modal || !frame || !titleEl) return;
    leaf_closeFormModal(); // Close any existing
    formModalTrigger = trigger || document.activeElement;
    titleEl.textContent = title;
    frame.title = title || "Form";
    var newTabUrl = new URL(src, window.location.href);
    var sourceURL = leaf_getSupportSourceURL();
    if (sourceURL != '') {
        newTabUrl.searchParams.set('url', sourceURL);
    }
    frame.src = newTabUrl.toString();
    newTabUrl.searchParams.delete('iframe');
    openNewWindow.href = newTabUrl.toString();
    modal.removeAttribute("hidden");
    document.documentElement.classList.add("supportModalOpen");
    leaf_setBackdropInert(true);
    var closeBtn = document.getElementById("supportFormModalClose");
    if (closeBtn) closeBtn.focus();
}

// Close the modal
function leaf_closeFormModal() {
    var modal = document.getElementById("supportFormModal");
    var frame = document.getElementById("supportFormModalFrame");
    if (!modal || !frame || modal.hasAttribute("hidden")) return;
    frame.src = "";
    modal.setAttribute("hidden", "");
    leaf_setBackdropInert(false);
    document.documentElement.classList.remove("supportModalOpen");
    if (formModalTrigger) {
        formModalTrigger.focus();
        formModalTrigger = null;
    }
}

document.addEventListener("DOMContentLoaded", function() {
    // Move modal to body so page chrome can be made fully inert while open
    var modal = document.getElementById("supportFormModal");
    if (modal) document.body.appendChild(modal);
    if (modal) modal.addEventListener("keydown", leaf_supportModalTrapFocus);
    leaf_attachFrameFocusTrap();

    // Open modal on trigger click
    document.body.addEventListener("click", function(e) {
        var btn = e.target.closest('[data-action="form-modal"]');
        if (!btn) return;
        e.preventDefault();
        leaf_openFormModal(btn.getAttribute("data-modal-src"),
                      btn.getAttribute("data-modal-title"),
                      btn);
    });

    // Close on X button or clicking backdrop
    var closeBtn = document.getElementById("supportFormModalClose");
    if (closeBtn) closeBtn.addEventListener("click", leaf_closeFormModal);
    if (modal) modal.addEventListener("click", function(e) {
        if (e.target === modal) leaf_closeFormModal();
    });

    document.querySelectorAll('.closeAfterClick').forEach(function(el) {
        el.addEventListener("click", function(e) {
            setTimeout(leaf_closeFormModal, 100);
        });
    });

    // Esc to close
    document.addEventListener("keydown", function(e) {
        var modal = document.getElementById("supportFormModal");
        if (e.key === "Escape" && modal && !modal.hasAttribute("hidden")) {
            leaf_closeFormModal();
        }
    });
});
</script>
