<!--{include file="site_elements/generic_simple_xhrDialog.tpl"}-->
<style>
#page_breadcrumbs {
    display: flex;
    align-items: center;
    flex-wrap: wrap;
    gap: .125rem;
}
#menu .buttonNorm {
    color: black;
    width:220px;
    padding: 4px;
    font-size:1rem;
    text-align:left;
    margin-bottom:1rem;
}
#menu .buttonNorm > img {
    width: 30px;
    height: 30px;
}
#menu .buttonNorm:hover, #menu .buttonNorm:focus, #menu .buttonNorm:active, #menu .searchfilter.active {
    color: white;
    background-color: #2372b0;
}
</style>

<script>
function showPreview(recordID) {
	var formData = grid.getDataByRecordID(recordID);
	var title = formData.title;
    var authors = '';
    if(formData.s1.id9 != undefined
        && formData.s1.id9 != '') {
        authors = 'By ' + formData.s1.id9;
    }
    if(formData.s1.id10 != undefined
        && formData.s1.id10 != '') {
        authors += ', ' + formData.s1.id10;
    }
    if(formData.s1.id11 != undefined
        && formData.s1.id11 != '') {
        authors += '<br />' + formData.s1.id11;
    }

	dialog_simple.setTitle('Preview');
	dialog_simple.setContent('<button type="button" id="btn_download" class="buttonNorm" style="float: right"><img src="../dynicons/?img=edit-copy.svg&w=32" alt="" /> Get a copy!</button><div style="font-size: 120%; font-weight: bold">' + title + '</div><div>'+ authors +'</div><br /><br /><div id="preview"></div>');
	dialog_simple.show();

    preview = new LeafPreview('preview');
    preview.setLeafDomain('<!--{$LEAF_DOMAIN}-->');
    preview.load(recordID, 1, 0);

    $('#btn_download').one('click', function() {
        $.ajax({
            type: 'POST',
            url: 'ajaxIndex.php?a=importForm',
            data: { formPacket: JSON.stringify(preview.getRawForm()),
                    formLibraryID: recordID},
            success: function(res) {
                window.location = '?a=form_vue#/forms?formID=' + res;
            },
            error: function(err) {
                console.log(err);
            }
        });
    });
}

function applyFilter(search, btnEl) {
    const filters = [
        '',
        'Administrative',
        'Clinic Profile',
        'Fiscal',
        'Health Informatics',
        'Human Resources',
        'Information Technology',
        'Logistics',
        'Research',
    ];
    const isFilter = filters.some(f => f === search);
    if(isFilter === true && filter_id !== search) {
        filter_id = search;
        document.querySelectorAll('.searchfilter').forEach(el => el.classList.remove('active'));
        btnEl.classList.add('active');
        query.updateDataTerm('data', '3', 'LIKE', '*' + search + '*');
        query.execute();
        announceFilter(search);
    }
}
function announceFilter(id) {
    document.getElementById('filterStatus')?.setAttribute(
        'aria-label', 'Filtering results by ' + id
    );
}
async function getBusLineOptions() {
    const indID = 3;
    const fetchURL = `<!--{$LEAF_DOMAIN}-->LEAF/library/api/formEditor/indicator/${indID}`
    const res = await fetch(fetchURL);
    const busLineIndicator = await res.json();

    let options = busLineIndicator[indID]?.options ?? [];
    options = options.filter(o => o.toLowerCase().trim() !== 'other').toSorted();
    return options;
}
function addBusLineFilters(options = []) {
    let menuEl = document.getElementById('menu');
    if(menuEl !== null) {
        options.forEach(o => {
            if(o.toLowerCase().startsWith('clinic profile')) { //shorten this specific line name
                o = 'Clinic Profile';
            }
            let btn = document.createElement('button');
            btn.classList.add('buttonNorm', 'searchfilter');
            btn.setAttribute('title', o);
            btn.textContent = o;
            btn.addEventListener('click', ()=> applyFilter(o, btn))
            menuEl.appendChild(btn);
        });
    }
}
async function main() {
	dialog_simple = new dialogController('simplexhrDialog', 'simplexhr', 'simpleloadIndicator', 'simplebutton_save', 'simplebutton_cancelchange');
    $('#simplexhrDialog').dialog({ minWidth: ($(window).width() * .78) + 30 });
    const buslineIndicatorOptions = await getBusLineOptions();
    addBusLineFilters(buslineIndicatorOptions);

    query = new LeafFormQuery();
    query.setRootURL('<!--{$LEAF_DOMAIN}-->LEAF/library/');
    query.onSuccess(function(res) {
        data = res;
        let tData = [];
        for(let i in res) {
            tData.push(res[i]);
        }
        tData.sort(function(a, b) {
            if(a.s1.id53 == "Yes" && b.s1.id53 != "Yes") {
                return -1;
            }
            if(a.s1.id53 != "Yes" && b.s1.id53 == "Yes") {
                return 1;
            }
            return 0;
        });


        grid = new LeafFormGrid('forms', { readOnly: true });
        grid.setRootURL('../');
        grid.hideIndex();
        grid.importQueryResult(tData);
        grid.setHeaders([
            {
                name: 'Form', indicatorID: 'form', editable: false, sortable: true,
                callback: function(data, blob) {
                    if(blob[data.index].s1.id53 == "Yes") {
                        $('#' + grid.getPrefixID() + "tbody_tr" + data.recordID).css('background-color', '#ffff99');
                    }
                    $('#'+data.cellContainerID).html('<span style="font-weight: bold; font-size: 100%">' + blob[data.index].title + '</span>');
                }
            },
            {
                name: 'Description', indicatorID: 5, editable: false, sortable: true,
            },
            {
                name: 'Author(s)', indicatorID: 'authors', editable: false, sortable: true,
                callback: function(data, blob) {
                    var authors = '';
                    if(blob[data.index].s1.id9 != undefined
                        && blob[data.index].s1.id9 != '') {
                        authors = blob[data.index].s1.id9;
                    }
                    if(blob[data.index].s1.id10 != undefined
                        && blob[data.index].s1.id10 != '') {
                        authors += ', ' + blob[data.index].s1.id10;
                    }

                    $('#'+data.cellContainerID).html(authors);
                }
            },
            {
                name: 'Workflow Example', indicatorID: 6, editable: false, sortable: false,
                callback: function(data, blob) {
                    if(blob[data.index].s1.id6 != undefined
                            && blob[data.index].s1.id6 != '') {
                        var imageURL = '<!--{$LEAF_DOMAIN}-->LEAF/library/image.php?form=' + blob[data.index].recordID + '&id=6&series=1&file=0';
                        $('#'+data.cellContainerID).html('<img id="workflowImg_'+ blob[data.index].recordID +'" src="'+ imageURL +'" alt="Screenshot of workflow" style="border: 1px solid black; max-width: 150px; cursor: pointer" />');
                        $('#workflowImg_'+ blob[data.index].recordID).on('click', function() {
                            dialog_simple.setTitle(blob[data.index].title + ' (example workflow)');
                            dialog_simple.setContent('<a href="'+ imageURL +'" target="_blank"><img id="workflowImg_'+ blob[data.index].recordID +'" src="'+ imageURL +'" alt="Screenshot of workflow" style="cursor: zoom-in; border: 1px solid black; width: 540px" /></a>');
                            dialog_simple.show();
                        });
                    }
                }
            },
            {
                name: 'Preview', indicatorID: 'preview', editable: false, sortable: false,
                callback: function(data, blob) {
                    $('#'+data.cellContainerID).html('<button type="button" class="buttonNorm" onclick="showPreview('+ blob[data.index].recordID +')" ><img src="../dynicons/?img=edit-find.svg&w=32" alt="" /> Preview</button>');
                }
            }
        ]);

        grid.setPostRenderFunc(function() {
            $('#' + grid.getPrefixID() + 'table > tbody > tr > td').css({
                'border-right': '0px',
                'border-left': '0px',
            });
        });
        grid.renderBody();

    });

    var leafSearch = new LeafFormSearch('searchContainer');
    leafSearch.setJsPath('<!--{$app_js_path}-->');
    leafSearch.setRootURL('../');
    leafSearch.setOrgchartPath('<!--{$orgchartPath}-->');
    leafSearch.setSearchFunc(function(search) {
        query.clearTerms();
        query.importQuery({"terms":[{"id":"categoryID","operator":"=","match":"form_68aa4"},{"id":"dependencyID","indicatorID":"9","operator":"=","match":"1"},{"id":"deleted","operator":"=","match":0}],"getData":["3","5","4","1","9","10","11","6","53"]});
        query.addDataTerm('data', '0', 'LIKE', '*' + search + '*');
        query.execute();
    });

    leafSearch.init();
    $('#' + leafSearch.getPrefixID() + 'advancedSearchButton').css('display', 'none');
}

let filter_id = '';
var query;
var grid;
var preview;
var data;
var dialog_simple;
$(function() {
    main();
});

</script>

<section class="leaf-width-100pct" style="padding: 0 0.5em;">
    <h2 id="page_breadcrumbs">
        <a href="../admin" class="leaf-crumb-link" title="to Admin Home">Admin</a>
        <i class="fas fa-caret-right leaf-crumb-caret"></i>LEAF Library
    </h2>
    <div id="menu" style="float: left; width: 230px">
        <span style="position: absolute; color: transparent" aria-atomic="true" aria-live="assertive" id="filterStatus" role="status"></span>
        <a class="buttonNorm" href="?a=form_vue" style="display: inherit;text-decoration: none" id="backToForm"><img aria-hidden="true" src="<!--{$libsPath}-->/dynicons/svg/system-file-manager.svg" alt="" title="My Forms"> My Forms</a>
        <a class="buttonNorm" href="<!--{$LEAF_DOMAIN}-->LEAF/library/?a=newform" style="display: inherit;text-decoration: none"><img aria-hidden="true" src="<!--{$libsPath}-->/dynicons/svg/list-add.svg" alt="" title="Contribute my Form"> Contribute my Form</a>

        <div class="leaf-marginBot-halfRem">Filter by Business Lines:</div>
        <button type="button" class="buttonNorm searchfilter active" onclick="applyFilter('', this)">
            <img aria-hidden="true" src="<!--{$libsPath}-->/dynicons/svg/Accessories-dictionary.svg" alt="" title="All Business Lines">
            All Business Lines
        </button>

        <button type="button" class="buttonNorm searchfilter" onclick="applyFilter('Administrative', this)">
            <img aria-hidden="true" src="<!--{$libsPath}-->/dynicons/svg/applications-office.svg" alt="" title="Administrative">
            Administrative
        </button>
        <button type="button" class="buttonNorm searchfilter" onclick="applyFilter('Clinic Profile', this)">
            <img aria-hidden="true" src="<!--{$libsPath}-->/dynicons/svg/edit-paste.svg" alt="" title="Clinic Profile">
            Clinic Profile
        </button>
        <button type="button" class="buttonNorm searchfilter" onclick="applyFilter('Fiscal', this)">
            <img aria-hidden="true" src="<!--{$libsPath}-->/dynicons/svg/x-office-spreadsheet.svg" alt="" title="Fiscal">
            Fiscal
        </button>
        <button type="button" class="buttonNorm searchfilter" onclick="applyFilter('Health Informatics', this)">
            <img aria-hidden="true" src="<!--{$libsPath}-->/dynicons/svg/x-office-presentation.svg" alt="" title="Health Informatics">
            Health Informatics
        </button>
        <button type="button" class="buttonNorm searchfilter" onclick="applyFilter('Human Resources', this)">
            <img aria-hidden="true" src="<!--{$libsPath}-->/dynicons/svg/system-users.svg" alt="" title="Human Resources">
            Human Resources
        </button>
        <button type="button" class="buttonNorm searchfilter" onclick="applyFilter('Information Technology', this)">
            <img aria-hidden="true" src="<!--{$libsPath}-->/dynicons/svg/network-idle.svg" alt="" title="Information Technology">
            Information Technology
        </button>
        <button type="button" class="buttonNorm searchfilter" onclick="applyFilter('Logistics', this)">
            <img aria-hidden="true" src="<!--{$libsPath}-->/dynicons/svg/package-x-generic.svg" alt="" title="Logistics">
            Logistics
        </button>
        <button type="button" class="buttonNorm searchfilter" onclick="applyFilter('Research', this)">
            <img aria-hidden="true" src="<!--{$libsPath}-->/dynicons/svg/application-x-executable.svg" alt="" title="Research">
            Research
        </button>
    </div>
    <div id="formEditor_content" style="margin-left: 238px; padding-left: 8px">

        <div class="leaf-marginBot-halfRem leaf-bold">Search Form Library:</div>
        <div id="searchContainer"></div>
        <div id="forms"></div>
    </div>

    <div id="previewShim" style="display: none"></div>

</section>
