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
</style>

<div id="supportPopupContainer">
    <button class="supportNavBtn" id="btn_requestSupport"
            data-action="form-modal"
            data-modal-src="./report.php?a=LEAF_Start_Request&id=form_18414&title=Consultation+Request+from+Help+Library&iframe=1"
            data-modal-title="Consultation Request from Help Library">
        Request Support
    </button>
</div>

<!--{include file="site_elements/LEAF_Support_Form_modal.tpl"}-->

<script type="text/javascript">
document.addEventListener("DOMContentLoaded", function() {
    document.querySelector('title').innerText = 'Support - <!--{$title}-->';
});
</script>
