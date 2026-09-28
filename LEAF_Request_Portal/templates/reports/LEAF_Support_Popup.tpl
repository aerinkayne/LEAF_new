<style>
    .supportNavBtn {
        display: inline-flex;
        align-items: center;
        gap: 6px;
        padding: 6px 12px;
        font-weight: 500;
        font-size: 0.9rem;
        color: #3d6e1c;
        background: #eaf6e1;
        border: 1px solid #3d6e1c;
        border-radius: 5px;
        cursor: pointer;
        white-space: nowrap;
        transition: background 0.15s;
    }
    .supportNavBtn:hover {
        background: #fff;
    }
    .supportNavBtn:focus-visible {
        outline: 3px solid #005ea2;
        outline-offset: 2px;
    }
    .supportFormModalOverlay {
        position: fixed;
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
        padding: 5px 16px;
        border-bottom: 1px solid #d9e8f6;
        flex-shrink: 0;
    }
    .supportModalTitle {
        font-weight: bold;
        font-size: 1rem;
        color: #1b1b1b;
        margin: 0;
    }
    #supportOpenNewWindow {
        font-size: 1.2em;
        font-weight: bold;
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
    .supportModalClose:hover {
        background: #eff6fb;
        color: #005ea2;
    }
    .supportModalClose:focus-visible {
        outline: 3px solid #005ea2;
        outline-offset: 2px;
    }
    .supportModalCloseIcon {
        font-size: 1.2rem;
    }
    .supportBanner {
        display: flex;
        flex-flow: row;
        justify-content: center;
        align-items: center;
        background: rgb(217, 232, 246);
        padding: 20px 0;
        border-bottom: 2px solid rgb(26, 68, 128);
    }
    .supportBannerArrow svg {
        width: 1.1rem;
        height: 1.1rem;
        vertical-align: middle;
    }
    .supportBannerText {
        display: flex;
        flex-flow: column;
        flex-wrap: wrap;
        justify-content: center;
        align-items: center;
    }
    .supportBannerHeading {
        color: rgb(26, 68, 128);
        font-size: 1.2em;
        font-weight: bold;
        text-align: center;
    }
    .supportBannerSub {
        font-size: 1.1em;
    }
    .supportFormModalOverlay .supportHomeBtn {
        border: 2px solid rgb(26, 68, 128);
        border-radius: 4px;
        padding: 10px 21px;
        margin: 10px 15px;
        text-decoration: none;
        font-weight: bold;
        font-size: 1.2em;
    }
    .supportModalFrameWrap {
        flex: 1;
        min-height: 80vh;
    }
    .supportModalFrameWrap iframe {
        width: 100%;
        height: 100%;
        min-height: 80vh;
        border: 0;
        display: block;
        margin: 10px 15px;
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

<div id="supportPopupContainer">
    <button class="supportNavBtn" id="btn_requestSupport"
            data-action="form-modal"
            data-modal-src="./report.php?a=LEAF_Start_Request&id=form_f5177&title=Consultation+Request+from+Help+Library&iframe=1"
            data-modal-title="Consultation Request from Help Library">
        Request Support
    </button>

    <div class="supportFormModalOverlay" id="supportFormModal" role="dialog" aria-modal="true" aria-labelledby="supportFormModalTitle" hidden>
        <div class="supportModalBox">
            <div class="supportModalHeader">
                <p><a id="supportOpenNewWindow" class="closeAfterClick" target="_blank" href=""><span><img src="/app/libs/material_icons/call_made.svg" alt="" /></span>Open in new tab</a></p>
                <p class="supportModalTitle" id="supportFormModalTitle"></p>
                <button class="supportModalClose" id="supportFormModalClose" aria-label="Close">
                    <span class="supportModalCloseIcon" aria-hidden="true">✕</span>
                </button>
            </div>
            <div class="supportBanner">
                <div class="supportBannerArrow"><img src="/app/libs/material_icons/info.svg" alt="" /> </div>
                <div class="supportBannerText">
                    <span class="supportBannerHeading">By submitting this form, you are requesting a direct consultation with the<br>LEAF Support team.</span>
                    <span class="supportBannerSub">If you're looking for self-service resources, please visit the LEAF homepage.</span>
                </div>
                <div><a href="https://leaf.va.gov/launchpad/" class="supportHomeBtn closeAfterClick" target="_blank"><span><img src="/app/libs/material_icons/call_made.svg" alt="" /></span>Go to LEAF homepage</a></div>
            </div>
            <div class="supportModalFrameWrap">
                <iframe id="supportFormModalFrame" src="" title=""></iframe>
            </div>
        </div>
    </div>
</div>

<script type="text/javascript">
let formModalTrigger = null;

// Open the modal
function openFormModal(src, title, trigger) {
    var modal = document.getElementById("supportFormModal");
    var frame = document.getElementById("supportFormModalFrame");
    var titleEl = document.getElementById("supportFormModalTitle");
    var openNewWindow = document.getElementById("supportOpenNewWindow");
    if (!modal || !frame || !titleEl) return;
    closeFormModal(); // Close any existing
    formModalTrigger = trigger || document.activeElement;
    titleEl.textContent = title;
    frame.title = title || "Form";
    frame.src = src;
    var newTabUrl = new URL(src, window.location.href);
    newTabUrl.searchParams.delete('iframe');
    openNewWindow.href = newTabUrl.toString();
    modal.removeAttribute("hidden");
    document.body.style.overflow = "hidden";
    var closeBtn = document.getElementById("supportFormModalClose");
    if (closeBtn) closeBtn.focus();
}

// Close the modal
function closeFormModal() {
    var modal = document.getElementById("supportFormModal");
    var frame = document.getElementById("supportFormModalFrame");
    if (!modal || !frame || modal.hasAttribute("hidden")) return;
    frame.src = "";
    modal.setAttribute("hidden", "");
    document.body.style.overflow = "";
    if (formModalTrigger) {
        formModalTrigger.focus();
        formModalTrigger = null;
    }
}

document.addEventListener("DOMContentLoaded", function() {
    document.querySelector('title').innerText = 'Support - <!--{$title}-->';

    // Open modal on trigger click
    document.body.addEventListener("click", function(e) {
        var btn = e.target.closest('[data-action="form-modal"]');
        if (!btn) return;
        e.preventDefault();
        openFormModal(btn.getAttribute("data-modal-src"),
                      btn.getAttribute("data-modal-title"),
                      btn);
    });

    // Close on X button or clicking backdrop
    var modal = document.getElementById("supportFormModal");
    var closeBtn = document.getElementById("supportFormModalClose");
    if (closeBtn) closeBtn.addEventListener("click", closeFormModal);
    if (modal) modal.addEventListener("click", function(e) {
        if (e.target === modal) closeFormModal();
    });

    document.querySelectorAll('.closeAfterClick').forEach(function(el) {
        el.addEventListener("click", function(e) {
            setTimeout(closeFormModal, 100);
        });
    });

    // Esc to close
    document.addEventListener("keydown", function(e) {
        var modal = document.getElementById("supportFormModal");
        if (e.key === "Escape" && modal && !modal.hasAttribute("hidden")) {
            closeFormModal();
        }
    });
});
</script>
