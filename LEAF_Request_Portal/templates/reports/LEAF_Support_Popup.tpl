<style>
    :root {
  --nav-accent: #005ea2;
  --nav-hover-bg: #eff6fb;
  --nav-panel-bd: #d9e8f6;
  --nav-muted: #3d4551;
  --nav-text: #1b1b1b;
  --nav-r: 5px;
  --nav-r-lg: 8px;
}
.lp-modal .homeLeafBtn{
    border: 2px solid rgb(26, 68, 128);
    border-radius: 4px;
    padding: 10px 21px;
    margin: 10px 15px;
    text-decoration:none;
    font-weight: bold;
    }
    
    
/* Modal overlay */
.lp-modal {
  position: fixed;
  inset: 0;
  background: rgba(0,0,0,0.82);
  z-index: 1000;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 24px;
}
.lp-modal[hidden] { display: none; }

/* Modal box for form (white, not black) */
.modal-box--form {
  background: #fff;
  width: min(1200px, 95vw);
  max-height: 96vh;
  display: flex;
  flex-direction: column;
  border-radius: var(--nav-r-lg);
  overflow: hidden;
}

/* Header row with title and X */
.modal-hd {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  padding: 5px 16px;
  border-bottom: 1px solid var(--nav-panel-bd);
  flex-shrink: 0;
}
.modal-hd-title {
  font-weight: bold;
  font-size: 1rem;
  color: var(--nav-text);
  margin: 0;
}

/* Close ("X") button */
.modal-close--inline {
  position: static;
  width: 32px;
  height: 32px;
  background: transparent;
  color: var(--nav-muted);
  border: none;
  flex-shrink: 0;
  border-radius: 50%;
  cursor: pointer;
}
.modal-close--inline:hover {
  background: var(--nav-hover-bg);
  color: var(--nav-accent);
}
.modal-close--inline:focus-visible {
  outline: 3px solid var(--nav-accent);
  outline-offset: 2px;
}

/* Frame area */
.modal-frame-wrap {
  flex: 1;
  min-height: 80vh;
}
.modal-frame-wrap iframe {
  width: 100%;
  height: 100%;
  min-height: 80vh;
  border: 0;
  display: block;
}

/* Responsive for mobile */
@media (max-width: 640px) {
  .modal-box--form {
    max-height: 100vh;
    height: 100vh;
    width: 100vw;
    border-radius: 0;
  }
}
    /**
    Button Nav link style
    */
    
    .lp-nav-support-btn {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  padding: 6px 12px;
  font-weight: 500;
  font-size: 0.9rem;
  color: #3d6e1c;
  background: #eaf6e1;
  border: 1px solid #3d6e1c;
  border-radius: var(--nav-r);
  cursor: pointer;
  white-space: nowrap;
  transition: background 0.15s;
}
.lp-nav-support-btn:hover { background: #fff; }
.lp-nav-support-btn:focus-visible {
  outline: 3px solid var(--nav-accent);
  outline-offset: 2px;
}
    .material-symbols-outlined svg {
  width: 1.1rem;
  height: 1.1rem;
  vertical-align: middle;
}

    
</style>

https://leaf.va.gov/platform/support/report.php?a=LEAF_Start_Request&id=form_ba7de&title=Consultation+Request+from+Help+Library&iframe=1
<button class="lp-nav-support-btn"
        data-action="form-modal"
        data-modal-src="https://leaf-preprod.va.gov/Academy/Demo1/report.php?a=LEAF_Start_Request&id=form_b2f15&title=Consultation+Request+from+Help+Library&iframe=1">
  Request Support
</button>

<div class="lp-modal" id="lpFormModal" role="dialog" aria-modal="true" aria-labelledby="lpFormModalTitle" hidden>
  <div class="modal-box modal-box--form">
    <div class="modal-hd">
        <p><a id="lpOpenNewWindow" class="closeafterclick" target="_blank" href=""  style="    font-size: 1.2em;font-weight: bold;">Open in new tab</a></p>
        <p class="modal-hd-title" id="lpFormModalTitle"></p>
        
        <button class="modal-close modal-close--inline" id="lpFormModalClose" aria-label="Close">
        <span class="material-symbols-outlined" aria-hidden="true" style="font-size:1.2rem;">✕</span>
      </button>
    </div>
      <div class=""
             style="display:flex; flex-flow:row;    justify-content: center;
    align-items: center; background: rgb(217, 232, 246); padding: 20px 0; border-bottom: 2px solid  rgb(26, 68, 128);">
          <div class="arrow-upward material-symbols-outlined"><svg viewBox="0 -960 960 960" fill="currentColor"><path d="M440-160v-487L216-423l-56-57 320-320 320 320-56 57-224-224v487h-80Z"/></svg></div>
          <div style="display: flex; flex-flow:column; flex-wrap:wrap;     justify-content: center;
    align-items: center;">
            <span style="color: rgb(26, 68, 128);
    font-size: 1.2em;
    font-weight: bold;
    text-align: center;">By submitting this form, you are requesting a direct consultation with the<br>LEAF Support team.</span>
            <span style="font-size: 1.1em;">If you're looking for self-service resources, please visit the LEAF homepage.</span>
          </div>
          <div><a href="https://leaf.va.gov/launchpad/" class="homeLeafBtn closeafterclick" target="_blank" style="font-size: 1.2em;">Go to LEAF homepage</a></div>
        </div>
    <div class="modal-frame-wrap">
      <iframe id="lpFormModalFrame" src="" data-src="" title="" style="width:100%;min-height:80vh;border:none;    margin: 10px 15px;"></iframe>
    </div>
  </div>
</div>
<div id="iconGallery"></div>

<script type="text/javascript">

(function() {
    
  var formModalTrigger = null;

  // Ensure the modal exists
  function ensureFormModal() {
    if (document.getElementById("lpFormModal")) return;
    // If not present, inject the markup (see HTML above)
    // ...but if you're using the markup above, this is not needed.
  }

  // Open the modal
  function openFormModal(src, title, trigger) {
    ensureFormModal();
    var modal = document.getElementById("lpFormModal");
    var frame = document.getElementById("lpFormModalFrame");
    var titleEl = document.getElementById("lpFormModalTitle");
    var openNewWindow = document.getElementById("lpOpenNewWindow")
    if (!modal || !frame || !titleEl) return;
    closeFormModal(); // Close any existing
    formModalTrigger = trigger || document.activeElement;
    titleEl.textContent = title;
    frame.title = title || "Form";
    frame.src = src;
      openNewWindow.href = src;
    modal.removeAttribute("hidden");
    document.body.style.overflow = "hidden";
    var closeBtn = document.getElementById("lpFormModalClose");
    if (closeBtn) closeBtn.focus();
  }

  // Close the modal
  function closeFormModal() {
    var modal = document.getElementById("lpFormModal");
    var frame = document.getElementById("lpFormModalFrame");
    if (!modal || !frame || modal.hasAttribute("hidden")) return;
    frame.src = "";
    modal.setAttribute("hidden", "");
    document.body.style.overflow = "";
    if (formModalTrigger) {
      formModalTrigger.focus();
      formModalTrigger = null;
    }
  }

  // Attach event handlers (one time after DOM is ready)
  document.addEventListener("DOMContentLoaded", function() {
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
    var modal = document.getElementById("lpFormModal");
    var closeBtn = document.getElementById("lpFormModalClose");
    if (closeBtn) closeBtn.addEventListener("click", closeFormModal);
    if (modal) modal.addEventListener("click", function(e) {
      if (e.target === modal) closeFormModal();
    });
            
document.querySelectorAll('.closeafterclick').forEach(function(el) {
  el.addEventListener("click", function(e) {
    setTimeout(closeFormModal, 100);
  });
});
      
    // Esc to close
    document.addEventListener("keydown", function(e) {
      var modal = document.getElementById("lpFormModal");
      if (e.key === "Escape" && modal && !modal.hasAttribute("hidden")) {
        closeFormModal();
      }
    });
  });
})();
    
      /* â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
     ICON LIBRARY
     Inline Material Symbols, sourced once and reused everywhere below â€”
     full markup per occurrence, no <use>/sprite, no per-icon request.
  â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€ */
  var ICON_SVG = {
    bar_chart:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M640-160v-280h160v280H640Zm-240 0v-640h160v640H400Zm-240 0v-440h160v440H160Z"/></svg>',
    play_circle:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="m380-300 280-180-280-180v360ZM480-80q-83 0-156-31.5T197-197q-54-54-85.5-127T80-480q0-83 31.5-156T197-763q54-54 127-85.5T480-880q83 0 156 31.5T763-763q54 54 85.5 127T880-480q0 83-31.5 156T763-197q-54 54-127 85.5T480-80Z"/></svg>',
    route:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M360-120q-66 0-113-47t-47-113v-327q-35-13-57.5-43.5T120-720q0-50 35-85t85-35q50 0 85 35t35 85q0 39-22.5 69.5T280-607v327q0 33 23.5 56.5T360-200q33 0 56.5-23.5T440-280v-400q0-66 47-113t113-47q66 0 113 47t47 113v327q35 13 57.5 43.5T840-240q0 50-35 85t-85 35q-50 0-85-35t-35-85q0-39 22.5-70t57.5-43v-327q0-33-23.5-56.5T600-760q-33 0-56.5 23.5T520-680v400q0 66-47 113t-113 47Z"/></svg>',
    library_books:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M400-400h160v-80H400v80Zm0-120h320v-80H400v80Zm0-120h320v-80H400v80Zm-80 400q-33 0-56.5-23.5T240-320v-480q0-33 23.5-56.5T320-880h480q33 0 56.5 23.5T880-800v480q0 33-23.5 56.5T800-240H320ZM160-80q-33 0-56.5-23.5T80-160v-560h80v560h560v80H160Z"/></svg>',
    description:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M320-240h320v-80H320v80Zm0-160h320v-80H320v80ZM240-80q-33 0-56.5-23.5T160-160v-640q0-33 23.5-56.5T240-880h320l240 240v480q0 33-23.5 56.5T720-80H240Zm280-520h200L520-800v200Z"/></svg>',
    cases:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M120-80q-33 0-56.5-23.5T40-160v-440h80v440h680v80H120Zm160-160q-33 0-56.5-23.5T200-320v-440h200v-80q0-33 23.5-56.5T480-920h160q33 0 56.5 23.5T720-840v80h200v440q0 33-23.5 56.5T840-240H280Zm200-520h160v-80H480v80Z"/></svg>',
    cable:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M200-120q-17 0-28.5-11.5T160-160v-40h-40v-160q0-17 11.5-28.5T160-400h40v-280q0-66 47-113t113-47q66 0 113 47t47 113v400q0 33 23.5 56.5T600-200q33 0 56.5-23.5T680-280v-280h-40q-17 0-28.5-11.5T600-600v-160h40v-40q0-17 11.5-28.5T680-840h80q17 0 28.5 11.5T800-800v40h40v160q0 17-11.5 28.5T800-560h-40v280q0 66-47 113t-113 47q-66 0-113-47t-47-113v-400q0-33-23.5-56.5T360-760q-33 0-56.5 23.5T280-680v280h40q17 0 28.5 11.5T360-360v160h-40v40q0 17-11.5 28.5T280-120h-80Z"/></svg>',
    location_on:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M480-480q33 0 56.5-23.5T560-560q0-33-23.5-56.5T480-640q-33 0-56.5 23.5T400-560q0 33 23.5 56.5T480-480Zm0 400Q319-217 239.5-334.5T160-552q0-150 96.5-239T480-880q127 0 223.5 89T800-552q0 100-79.5 217.5T480-80Z"/></svg>',
    record_voice_over:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="m798-322-62-62q44-41 69-97t25-119q0-63-25-118t-69-96l62-64q56 53 89 125t33 153q0 81-33 153t-89 125ZM670-450l-64-64q18-17 29-38.5t11-47.5q0-26-11-47.5T606-686l64-64q32 29 50 67.5t18 82.5q0 44-18 82.5T670-450Zm-310 10q-66 0-113-47t-47-113q0-66 47-113t113-47q66 0 113 47t47 113q0 66-47 113t-113 47ZM40-120v-112q0-33 17-62t47-44q51-26 115-44t141-18q77 0 141 18t115 44q30 15 47 44t17 62v112H40Z"/></svg>',
    lightbulb:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M480-80q-33 0-56.5-23.5T400-160h160q0 33-23.5 56.5T480-80ZM320-200v-80h320v80H320Zm10-120q-69-41-109.5-110T180-580q0-125 87.5-212.5T480-880q125 0 212.5 87.5T780-580q0 81-40.5 150T630-320H330Z"/></svg>',
    privacy_tip:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M440-280h80v-240h-80v240Zm40-320q17 0 28.5-11.5T520-640q0-17-11.5-28.5T480-680q-17 0-28.5 11.5T440-640q0 17 11.5 28.5T480-600Zm0 520q-139-35-229.5-159.5T160-516v-244l320-120 320 120v244q0 152-90.5 276.5T480-80Z"/></svg>',
    menu_book:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M560-564v-68q33-14 67.5-21t72.5-7q26 0 51 4t49 10v64q-24-9-48.5-13.5T700-600q-38 0-73 9.5T560-564Zm0 220v-68q33-14 67.5-21t72.5-7q26 0 51 4t49 10v64q-24-9-48.5-13.5T700-380q-38 0-73 9t-67 27Zm0-110v-68q33-14 67.5-21t72.5-7q26 0 51 4t49 10v64q-24-9-48.5-13.5T700-490q-38 0-73 9.5T560-454Zm-40 176q44-21 88.5-31.5T700-320q36 0 70.5 6t69.5 18v-396q-33-14-68.5-21t-71.5-7q-47 0-93 12t-87 36v394Zm-40 118q-48-38-104-59t-116-21q-42 0-82.5 11T100-198q-21 11-40.5-1T40-234v-482q0-11 5.5-21T62-752q47-23 96.5-35.5T260-800q58 0 113.5 15T480-740q51-30 106.5-45T700-800q52 0 101.5 12.5T898-752q11 5 16.5 15t5.5 21v482q0 23-19.5 35t-40.5 1q-37-20-77.5-31T700-240q-60 0-116 21t-104 59Z"/></svg>',
    article:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M180-120q-24 0-42-18t-18-42v-600q0-24 18-42t42-18h600q24 0 42 18t18 42v600q0 24-18 42t-42 18H180Zm97-159h275v-60H277v60Zm0-171h406v-60H277v60Zm0-171h406v-60H277v60Z"/></svg>',
    school:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M840-280v-276L480-360 40-600l440-240 440 240v320h-80ZM480-120 200-272v-200l280 152 280-152v200L480-120Z"/></svg>',
    quiz: '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M560-360q17 0 29.5-12.5T602-402q0-17-12.5-29.5T560-444q-17 0-29.5 12.5T518-402q0 17 12.5 29.5T560-360Zm-30-128h60q0-29 6-42.5t28-35.5q30-30 40-48.5t10-43.5q0-45-31.5-73.5T560-760q-41 0-71.5 23T446-676l54 22q9-25 24.5-37.5T560-704q24 0 39 13.5t15 36.5q0 14-8 26.5T578-596q-33 29-40.5 45.5T530-488ZM320-240q-33 0-56.5-23.5T240-320v-480q0-33 23.5-56.5T320-880h480q33 0 56.5 23.5T880-800v480q0 33-23.5 56.5T800-240H320ZM160-80q-33 0-56.5-23.5T80-160v-560h80v560h560v80H160Z"/></svg>',
    arrow_drop_down:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M480-360 280-560h400L480-360Z"/></svg>',
    lock: '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M240-80q-33 0-56.5-23.5T160-160v-400q0-33 23.5-56.5T240-640h40v-80q0-83 58.5-141.5T480-920q83 0 141.5 58.5T680-720v80h40q33 0 56.5 23.5T800-560v400q0 33-23.5 56.5T720-80H240Zm240-200q33 0 56.5-23.5T560-360q0-33-23.5-56.5T480-440q-33 0-56.5 23.5T400-360q0 33 23.5 56.5T480-280ZM360-640h240v-80q0-50-35-85t-85-35q-50 0-85 35t-35 85v80Z"/></svg>',
    sync: '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M160-160v-80h110l-16-14q-49-49-71.5-106.5T160-478q0-111 66.5-197.5T400-790v84q-72 26-116 88.5T240-478q0 45 17 87.5t53 78.5l10 10v-98h80v240H160Zm400-10v-84q72-26 116-88.5T720-482q0-45-17-87.5T650-648l-10-10v98h-80v-240h240v80H690l16 14q49 49 71.5 106.5T800-482q0 111-66.5 197.5T560-170Z"/></svg>',
    groups:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M0-240v-63q0-43 44-70t116-27q13 0 25 .5t23 2.5q-14 21-21 44t-7 48v65H0Zm240 0v-65q0-32 17.5-58.5T307-410q32-20 76.5-30t96.5-10q53 0 97.5 10t76.5 30q32 20 49 46.5t17 58.5v65H240Zm540 0v-65q0-26-6.5-49T754-397q11-2 22.5-2.5t23.5-.5q72 0 116 26.5t44 70.5v63H780ZM160-440q-33 0-56.5-23.5T80-520q0-34 23.5-57t56.5-23q34 0 57 23t23 57q0 33-23 56.5T160-440Zm640 0q-33 0-56.5-23.5T720-520q0-34 23.5-57t56.5-23q34 0 57 23t23 57q0 33-23 56.5T800-440Zm-320-40q-50 0-85-35t-35-85q0-51 35-85.5t85-34.5q51 0 85.5 34.5T600-600q0 50-34.5 85T480-480Z"/></svg>',
    link_off:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="m770-302-60-62q40-11 65-42.5t25-73.5q0-50-35-85t-85-35H520v-80h160q83 0 141.5 58.5T880-480q0 57-29.5 105T770-302ZM634-440l-80-80h86v80h-6ZM792-56 56-792l56-56 736 736-56 56ZM440-280H280q-83 0-141.5-58.5T80-480q0-69 42-123t108-71l74 74h-24q-50 0-85 35t-35 85q0 50 35 85t85 35h160v80ZM320-440v-80h65l79 80H320Z"/></svg>',
    cloud_off:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M792-56 686-160H260q-92 0-156-64T40-380q0-77 47.5-137T210-594q3-8 6-15.5t6-16.5L56-792l56-56 736 736-56 56Zm72-154L322-751q35-24 74.5-36.5T480-800q117 0 198.5 81.5T760-520q69 8 114.5 59.5T920-340q0 39-15 72.5T864-210Z"/></svg>',
    bug_report:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M480-120q-65 0-120.5-32T272-240H160v-80h84q-3-20-3.5-40t-.5-40h-80v-80h80q0-20 .5-40t3.5-40h-84v-80h112q14-23 31.5-43t40.5-35l-64-66 56-56 86 86q28-9 57-9t57 9l88-86 56 56-66 66q23 15 41.5 34.5T688-640h112v80h-84q3 20 3.5 40t.5 40h80v80h-80q0 20-.5 40t-3.5 40h84v80H688q-32 56-87.5 88T480-120Zm-80-200h160v-80H400v80Zm0-160h160v-80H400v80Z"/></svg>',
    close:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="m256-200-56-56 224-224-224-224 56-56 224 224 224-224 56 56-224 224 224 224-56 56-224-224-224 224Z"/></svg>',
    wrong_location:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M480-480q33 0 56.5-23.5T560-560q0-33-23.5-56.5T480-640q-33 0-56.5 23.5T400-560q0 33 23.5 56.5T480-480Zm0 400Q319-217 239.5-334.5T160-552q0-150 96.5-239T480-880q17 0 35 2t35 4l96 96-84 84 113 113 84-84 31 32q4 20 7 40t3 41q0 100-79.5 217.5T480-80Zm195-558-56-56 84-84-84-84 56-56 84 84 84-84 56 56-84 84 84 84-56 56-84-84-84 84Z"/></svg>',
    home: '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M160-120v-480l320-240 320 240v480H560v-280H400v280H160Z"/></svg>',
    refresh:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M480-160q-134 0-227-93t-93-227q0-134 93-227t227-93q69 0 132 28.5T720-690v-110h80v280H520v-80h168q-32-56-87.5-88T480-720q-100 0-170 70t-70 170q0 100 70 170t170 70q77 0 139-44t87-116h84q-28 106-114 173t-196 67Z"/></svg>',
    open_in_new:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M200-120q-33 0-56.5-23.5T120-200v-560q0-33 23.5-56.5T200-840h280v80H200v560h560v-280h80v280q0 33-23.5 56.5T760-120H200Zm188-212-56-56 372-372H560v-80h280v280h-80v-144L388-332Z"/></svg>',
    arrow_upward:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M440-160v-487L216-423l-56-57 320-320 320 320-56 57-224-224v487h-80Z"/></svg>',
    diversity_3:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M40-160v-160q0-34 23.5-57t56.5-23h131q20 0 38 10t29 27q29 39 71.5 61t90.5 22q49 0 91.5-22t70.5-61q13-17 30.5-27t36.5-10h131q34 0 57 23t23 57v160H640v-91q-35 25-75.5 38T480-200q-43 0-84-13.5T320-252v92H40Zm440-160q-38 0-72-17.5T351-386q-17-25-42.5-39.5T253-440q22-37 93-58.5T480-520q63 0 134 21.5t93 58.5q-29 0-55 14.5T609-386q-22 32-56 49t-73 17ZM160-440q-50 0-85-35t-35-85q0-51 35-85.5t85-34.5q51 0 85.5 34.5T280-560q0 50-34.5 85T160-440Zm640 0q-50 0-85-35t-35-85q0-51 35-85.5t85-34.5q51 0 85.5 34.5T920-560q0 50-34.5 85T800-440ZM480-560q-50 0-85-35t-35-85q0-51 35-85.5t85-34.5q51 0 85.5 34.5T600-680q0 50-34.5 85T480-560Z"/></svg>',
    co_present:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M840-120v-640H120v320H40v-320q0-33 23.5-56.5T120-840h720q33 0 56.5 23.5T920-760v560q0 33-23.5 56.5T840-120ZM360-400q-66 0-113-47t-47-113q0-66 47-113t113-47q66 0 113 47t47 113q0 66-47 113t-113 47ZM40-80v-112q0-34 17.5-62.5T104-298q62-31 126-46.5T360-360q66 0 130 15.5T616-298q29 15 46.5 43.5T680-192v112H40Z"/></svg>',
    account_balance:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M200-280v-280h80v280h-80Zm240 0v-280h80v280h-80ZM80-120v-80h800v80H80Zm600-160v-280h80v280h-80ZM80-640v-80l400-200 400 200v80H80Z"/></svg>',
    support:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="m480-80-10-120h-10q-142 0-241-99t-99-241q0-142 99-241t241-99q71 0 132.5 26.5t108 73q46.5 46.5 73 108T800-540q0 75-24.5 144t-67 128q-42.5 59-101 107T480-80Zm-21-241q17 0 29-12t12-29q0-17-12-29t-29-12q-17 0-29 12t-12 29q0 17 12 29t29 12Zm-29-127h60q0-30 6-42t38-44q18-18 30-39t12-45q0-51-34.5-76.5T460-720q-44 0-74 24.5T344-636l56 22q5-17 19-33.5t41-16.5q27 0 40.5 15t13.5 33q0 17-10 30.5T480-558q-35 30-42.5 47.5T430-448Z"/></svg>',
    /* Material Symbols (Filled) "add_comment" â€” download/upload this
       exact icon in the icon library if it isn't there yet. */
    add_comment:
      '<svg viewBox="0 -960 960 960" fill="currentColor"><path d="M800-680v-80h-80v-80h80v-80h80v80h80v80h-80v80h-80ZM620-520q25 0 42.5-17.5T680-580q0-25-17.5-42.5T620-640q-25 0-42.5 17.5T560-580q0 25 17.5 42.5T620-520Zm-280 0q25 0 42.5-17.5T400-580q0-25-17.5-42.5T340-640q-25 0-42.5 17.5T280-580q0 25 17.5 42.5T340-520Zm263.5 221.5Q659-337 684-400H276q25 63 80.5 101.5T480-260q68 0 123.5-38.5ZM480-80q-83 0-156-31.5T197-197q-54-54-85.5-127T80-480q0-83 31.5-156T197-763q54-54 127-85.5T480-880q43 0 83 8.5t77 24.5v167h80v80h142q9 29 13.5 58.5T880-480q0 83-31.5 156T763-197q-54 54-127 85.5T480-80Z"/></svg>',
  };
    
    const gallery = document.getElementById("iconGallery");
gallery.style.display = "flex";
gallery.style.flexWrap = "wrap";
gallery.style.gap = "16px";
gallery.style.marginTop = "20px";

for (const [name, svg] of Object.entries(ICON_SVG)) {
    const iconDiv = document.createElement("div");
    iconDiv.style.display = "flex";
    iconDiv.style.flexDirection = "column";
    iconDiv.style.alignItems = "center";
    iconDiv.style.width = "96px";
    iconDiv.style.justifyContent = "center";
    iconDiv.innerHTML = `
        <div style="height:48px;width:48px;display:flex;align-items:center;justify-content:center;">${svg}</div>
        <div style="margin-top:6px;font-size:13px;word-break:break-all;text-align:center;">${name}</div>
    `;
    // Optionally, style the svg a bit larger
    const svgEl = iconDiv.querySelector('svg');
    if (svgEl) {
        svgEl.style.width = "38px";
        svgEl.style.height = "38px";
    }
    gallery.appendChild(iconDiv);
}
    
</script>