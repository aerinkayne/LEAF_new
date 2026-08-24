var LeafSecureReviewDialog = function(domId) {
    const prefixID = 'LeafSecureReviewDialog' + Math.floor(Math.random()*1000) + '_';
    const previewPath = './js/LeafPreview.js';
    const previewID = 'leafsFormPreview';
    let leafPreview = null;
    let formPreviews = {};
    let restoreNonSensitiveOnPreviewClose = false;
    let sensitiveFieldsCache = [];
    let latestApprovedSubmittedTime = null;
    let isCurrentLeafSecureCompleted = false;
    let statusContextLoaded = false;
    const EMPTY_STATUS_CONTEXT = {
        latestApprovedSubmittedTime: null,
        isCurrentLeafSecureCompleted: false
    };
    const asteriskMarkerHtml = '<span aria-hidden="true" style="font-size:22px; font-weight:700; color:#b00; line-height:1; vertical-align:middle; margin-right:6px;">*</span>';
    const toSafeIdSegment = (val) => String(val ?? '').replace(/[^A-Za-z0-9_-]/g, '_');
    const sanitizeForHtml = (val) => {
        const html = String(val ?? '');
        if (window.DOMPurify && typeof window.DOMPurify.sanitize === 'function') {
            return window.DOMPurify.sanitize(html);
        }
        const div = document.createElement('div');
        div.textContent = html;
        return div.innerHTML;
    };
    const parseTimestampMs = (val) => {
        if (val === null || val === undefined || val === '') {
            return null;
        }

        if (typeof val === 'number' && Number.isFinite(val)) {
            return val;
        }

        const raw = String(val).trim();

        // API values like "YYYY-MM-DD HH:mm:ss GMT" parse correctly as-is.
        let parsedTime = Date.parse(raw);
        if (!Number.isNaN(parsedTime)) {
            return parsedTime;
        }

        // Fallback for variants by converting to ISO-like UTC format.
        const normalized = raw
            .replace(' GMT', 'Z')
            .replace(' ', 'T');
        parsedTime = Date.parse(normalized);
        return Number.isNaN(parsedTime) ? null : parsedTime;
    };
    const fetchLeafSecureStatusContext = () => new Promise((resolve) => {
        if (typeof LeafFormQuery === 'undefined') {
            resolve(EMPTY_STATUS_CONTEXT);
            return;
        }

        let didResolve = false;
        const resolveOnce = (val) => {
            if (!didResolve) {
                didResolve = true;
                resolve(val);
            }
        };

        // Fail open: keep table functional even if query endpoint is unavailable.
        const fallbackTimeout = window.setTimeout(() => {
            resolveOnce(EMPTY_STATUS_CONTEXT);
        }, 5000);
        const query = new LeafFormQuery();
        query.setRootURL('./');
        query.addTerm('categoryID', '=', 'leaf_secure');
        query.join('action_history');
        query.onSuccess((data) => {
            window.clearTimeout(fallbackTimeout);
            const currentRecordID = (typeof recordID !== 'undefined') ? parseInt(recordID, 10) : null;
            let mostRecentApprovedTime = 0;
            let mostRecentSubmittedTime = 0;
            let currentRecordCompleted = false;

            for (const recID in data) {
                const row = data[recID] ?? {};
                const history = Array.isArray(row.action_history) ? row.action_history : [];
                const isCurrentRecord = currentRecordID !== null && parseInt(recID, 10) === currentRecordID;
                const submittedTime = parseInt(row.submitted ?? 0, 10);
                const deletedTime = parseInt(row.deleted ?? 0, 10);
                const lastStatus = String(row.lastStatus ?? '').trim().toLowerCase();
                if (submittedTime > mostRecentSubmittedTime) {
                    mostRecentSubmittedTime = submittedTime;
                }
                if (isCurrentRecord) {
                    // Use current record state; historical approvals alone should not mark it completed.
                    currentRecordCompleted = submittedTime > 0
                        && deletedTime === 0
                        && lastStatus === 'approved';
                }

                for (const entry of history) {
                    const actionType = String(entry.actionType ?? '').trim().toLowerCase();
                    const actionLabel = String(entry.actionTextPasttense ?? entry.description ?? '').trim().toLowerCase();
                    const isApprovedAction = actionType === 'approve' || actionLabel === 'approved';
                    if (!isApprovedAction) {
                        continue;
                    }
                    const entryTime = parseInt(entry.time ?? 0, 10);
                    if (entryTime > mostRecentApprovedTime) {
                        mostRecentApprovedTime = entryTime;
                    }
                }
            }

            if (mostRecentApprovedTime === 0 && mostRecentSubmittedTime > 0) {
                mostRecentApprovedTime = mostRecentSubmittedTime;
            }

            resolveOnce({
                latestApprovedSubmittedTime: mostRecentApprovedTime > 0 ? mostRecentApprovedTime * 1000 : null,
                isCurrentLeafSecureCompleted: currentRecordCompleted
            });
        });
        query.execute()
            .catch(() => {
                window.clearTimeout(fallbackTimeout);
                resolveOnce(EMPTY_STATUS_CONTEXT);
            });
    });
    const shouldHighlightSensitiveRow = (field) => {
        // Avoid transient/stale row markers while baseline context is still loading.
        if (!statusContextLoaded) {
            return false;
        }

        if (isCurrentLeafSecureCompleted) {
            return false;
        }

        if (String(field?.is_sensitive ?? '') !== '1') {
            return false;
        }

        const sensitiveTimeMs = parseTimestampMs(field?.timeAdded);
        if (sensitiveTimeMs === null) {
            return false;
        }

        // If no prior approved+submitted LEAF-S request exists, all sensitive rows are pending first submission.
        if (latestApprovedSubmittedTime === null) {
            return true;
        }

        return sensitiveTimeMs > latestApprovedSubmittedTime;
    };
    const updateSensitiveLegend = () => {
        const legendEl = document.getElementById(prefixID + 'sensitiveLegend');
        if (!legendEl) {
            return;
        }

        if (!statusContextLoaded) {
            legendEl.style.display = 'block';
            legendEl.textContent = 'Determining new rows since last LEAF Secure request completed...';
            return;
        }

        if (isCurrentLeafSecureCompleted) {
            legendEl.style.display = 'none';
            legendEl.innerHTML = '';
            return;
        }

        let qualifyingCount = 0;
        for (const field of sensitiveFieldsCache) {
            if (shouldHighlightSensitiveRow(field)) {
                qualifyingCount++;
            }
        }

        if (qualifyingCount === 0) {
            legendEl.style.display = 'none';
            legendEl.innerHTML = '';
            return;
        }

        legendEl.style.display = 'block';
        const rowWord = qualifyingCount === 1 ? 'row' : 'rows';
        legendEl.innerHTML = asteriskMarkerHtml + ' - ' + qualifyingCount + ' new ' + rowWord + ' added since last LEAF Secure request completed.';
    };

    $('#' + domId).html('<div id="'+ prefixID +'sensitiveFields">Loading field list for review...</div>'
                + '<div id="'+ prefixID +'nonSensitiveFields"></div>');

    let pendingSensitiveFields = null;
    let pendingStatusContext = null;

    // Build the sensitive grid only once both the indicator list and LEAF-S status
    // context are available, so row highlighting is always computed from final state.
    const maybeBuildSensitiveGrid = () => {
        if (pendingSensitiveFields === null || pendingStatusContext === null) {
            return;
        }
        latestApprovedSubmittedTime = pendingStatusContext.latestApprovedSubmittedTime;
        isCurrentLeafSecureCompleted = pendingStatusContext.isCurrentLeafSecureCompleted;
        statusContextLoaded = true;
        sensitiveFieldsCache = pendingSensitiveFields.slice();
        buildSensitiveGrid(pendingSensitiveFields);
        updateSensitiveLegend();
    };

    // --- Single API call to fetch full dataset ---
    const fetchFullDataset = () => new Promise((resolve, reject) => {
        const currentRecordID = (typeof recordID !== 'undefined') ? recordID : null;
        if (!currentRecordID) {
            reject(new Error('No recordID available'));
            return;
        }

        $.ajax({
            type: 'GET',
            url: './api/form/' + currentRecordID + '/data',
            cache: false,
            timeout: 10000
        })
        .done((res) => resolve(res))
        .fail(reject);
    });

    // --- Extract sensitive/non-sensitive fields from the full dataset ---
    const processFullDataset = (dataset) => {
        var sensitiveFields = [];
        var nonSensitiveFields = [];
        // The -9 entry contains the snapshot of form fields (sensitive fields data)
        if (dataset && dataset['-9'] && dataset['-9']['1']) {
            const rawValue = dataset['-9']['1'].value || '';
            if (rawValue) {
                try {
                    const parsed = JSON.parse(rawValue.replace(/<br\s*\/?>/gi, '').replace(/&quot;/g, '"')
.trim());
                    sensitiveFields = Array.isArray(parsed) ? parsed : [parsed];
                } catch (e) {
                    console.warn('Failed to parse -9 value:', e);
                }
            }
        }

        // Extract all non-sensitive fields from the dataset (excluding leaf_* categories)
        if (dataset) {
            for (const indicatorKey in dataset) {
                const seriesObj = dataset[indicatorKey];
                for (const seriesKey in seriesObj) {
                    const item = seriesObj[seriesKey];
                    if (item.is_sensitive != '1' && item.categoryID && item.categoryID.indexOf('leaf_') == -1) {
                        var temp = item;
                        temp.recordID = item.indicatorID;
                        nonSensitiveFields.push(temp);
                    }
                }
            }
        }

        return { sensitiveFields, nonSensitiveFields };
    };

    // --- Deduplicated non-sensitive modal creation ---
    const createNonSensitiveModal = (nonSensitiveFields) => {
        const linkID = prefixID + 'viewNonSensitiveLink';
        $('#' + prefixID + 'nonSensitiveFields').html(
            '<div class="leaf-nonsens-link-spacer"></div>' +
            '<a href="#" id="' + linkID + '" style="font-size:20px;">View Non-Sensitive Fields</a>'
        );
        $('#' + linkID).on('click', function(e) {
            e.preventDefault();
            $('#leafNonSensitiveModal, #leafNonSensitiveModalOverlay').remove();
            const overlay = $('<div id="leafNonSensitiveModalOverlay"></div>');
            const modal = $('<div id="leafNonSensitiveModal" class="ui-dialog ui-widget ui-widget-content ui-corner-all"></div>');
            const header = $('<div class="leaf-nonsens-header"></div>');
            const xBtn = $('<button type="button" class="leaf-nonsens-close-x" aria-label="Close" tabindex="0">×</button>');
            xBtn.on('click', function() { modal.remove(); overlay.remove(); });
            const title = $('<h2>Non-Sensitive Fields</h2>');
            header.append(title, xBtn);
            const closeBtn = $('<button type="button" class="buttonNorm leaf-nonsens-close-btn">Close</button>');
            closeBtn.on('click', function() { modal.remove(); overlay.remove(); });
            const popupPrefix = 'LeafFormGridPopup_' + Math.floor(Math.random() * 1000) + '_';
            const gridDivID = popupPrefix + 'nonSensitiveFields';
            const gridDiv = $('<div class="leaf-nonsens-grid"></div>').attr('id', gridDivID);
            const rowCount = nonSensitiveFields.length;
            const rowCountDiv = $('<div class="leaf-nonsens-row-count">Showing ' + rowCount + ' Non-Sensitive Fields</div>');
            modal.append(header, rowCountDiv, gridDiv, closeBtn);
            $('body').append(overlay, modal);
            buildNonSensitiveGrid(nonSensitiveFields, gridDivID);
        });
    };

    // --- Ultimate fallback: pull directly from indicator list API ---
    const fetchFromIndicatorList = () => new Promise((resolve, reject) => {
        $.ajax({
            type: 'GET',
            url: 'api/form/indicator/list',
            cache: false
        })
        .done((res) => {
            var sensitiveFields = [];
            var nonSensitiveFields = [];
            for (const item of res) {
                var temp = item;
                temp.recordID = item.indicatorID;
                if (item.is_sensitive == '1') {
                    sensitiveFields.push(temp);
                } else {
                    if (item.categoryID.indexOf('leaf_') == -1) {
                        nonSensitiveFields.push(temp);
                    }
                }
            }
            resolve({ sensitiveFields, nonSensitiveFields });
        })
        .fail(reject);
    });

    // --- Textarea fallback handler ---
    const handleTextareaFallback = () => new Promise((resolve) => {
        const el = document.getElementById(textareaID);
        const cachedValue = el && el.value && el.value.trim() ? el.value.trim() : '';

        if (cachedValue) {
            try {
                pendingSensitiveFields = JSON.parse(cachedValue.replace(/<br\s*\/?>/gi, '').trim());
                maybeBuildSensitiveGrid();
                console.log('LEAF Secure: loaded sensitive fields from cached textarea.');
                resolve({ sensitiveFields: pendingSensitiveFields, nonSensitiveFields: [] });
                return;
            } catch (e) {
                console.warn('Failed to parse cached sensitive fields:', e);
            }
        }

        // Textarea had nothing — ultimate fallback: indicator list API
        fetchFromIndicatorList()
            .then((result) => {
                if (result.sensitiveFields.length > 0) {
                    const serialized = JSON.stringify(result.sensitiveFields, null, 2);
                    const safe = typeof DOMPurify !== 'undefined' && DOMPurify.sanitize
                        ? DOMPurify.sanitize(serialized)
                        : serialized;
                    const el = document.getElementById(textareaID);
                    if (el) {
                        el.value = safe;
                    }
                    pendingSensitiveFields = result.sensitiveFields;
                    maybeBuildSensitiveGrid();
                } else {
                    $('#' + prefixID + 'sensitiveFields').html('<h2>No sensitive field data available.</h2>');
                    $('#' + prefixID + 'nonSensitiveFields').html('');
                }
                if (result.nonSensitiveFields.length > 0) {
                    createNonSensitiveModal(result.nonSensitiveFields);
                } else {
                    $('#' + prefixID + 'nonSensitiveFields').html('');
                }
                resolve(result);
            })
            .catch(err => {
                console.error('Error loading from indicator list:', err);
                $('#' + prefixID + 'sensitiveFields').html('<h2>No sensitive field data available.</h2>');
                $('#' + prefixID + 'nonSensitiveFields').html('');
                resolve({ sensitiveFields: [], nonSensitiveFields: [] });
            });
    });

    // --- Main data resolution flow ---
    const textareaID = '-9';

    fetchFullDataset().then((dataset) => {
        const { sensitiveFields, nonSensitiveFields } = processFullDataset(dataset);

        if (sensitiveFields.length > 0) {
            const serialized = JSON.stringify(sensitiveFields, null, 2);
            const safe = typeof DOMPurify !== 'undefined' && DOMPurify.sanitize
                ? DOMPurify.sanitize(serialized)
                : serialized;
            const el = document.getElementById(textareaID);
            if (el) {
                el.value = safe;
            }
            pendingSensitiveFields = sensitiveFields;
            maybeBuildSensitiveGrid();
        } else {
            // No data from API — fall back to textarea
            const el = document.getElementById(textareaID);
            const cachedValue = el && el.value && el.value.trim() ? el.value.trim() : '';

            if (cachedValue) {
                try {
                    pendingSensitiveFields = JSON.parse(cachedValue.replace(/<br\s*\/?>/gi, '').trim());
                    maybeBuildSensitiveGrid();
                    console.log('LEAF Secure: loaded sensitive fields from cached textarea.');
                } catch (e) {
                    console.warn('Failed to parse cached sensitive fields:', e);
                }
            }

            if (!pendingSensitiveFields) {
                // Textarea had nothing — ultimate fallback: indicator list API
                fetchFromIndicatorList()
                    .then((result) => {
                        if (result.sensitiveFields.length > 0) {
                            const serialized = JSON.stringify(result.sensitiveFields, null, 2);
                            const safe = typeof DOMPurify !== 'undefined' && DOMPurify.sanitize
                                ? DOMPurify.sanitize(serialized)
                                : serialized;
                            const el = document.getElementById(textareaID);
                            if (el) {
                                el.value = safe;
                            }
                            pendingSensitiveFields = result.sensitiveFields;
                            maybeBuildSensitiveGrid();
                        } else {
                            $('#' + prefixID + 'sensitiveFields').html('<h2>No sensitive field data available.</h2>');
                            $('#' + prefixID + 'nonSensitiveFields').html('');
                        }
                        if (result.nonSensitiveFields.length > 0) {
                            createNonSensitiveModal(result.nonSensitiveFields);
                        } else {
                            $('#' + prefixID + 'nonSensitiveFields').html('');
                        }
                    })
                    .catch(err => {
                        console.error('Error loading from indicator list:', err);
                        $('#' + prefixID + 'sensitiveFields').html('<h2>No sensitive field data available.</h2>');
                        $('#' + prefixID + 'nonSensitiveFields').html('');
                    });
            }
        }

        if (nonSensitiveFields.length > 0) {
            createNonSensitiveModal(nonSensitiveFields);
        } else {
            $('#' + prefixID + 'nonSensitiveFields').html('');
        }
    }).catch(err => {
        console.error('Error fetching dataset:', err);
        // API failed — fall back to textarea, which will cascade to indicator list if needed
        handleTextareaFallback();
    });
    // Fetch LEAF-S status context; build the sensitive grid once both sources are ready.
    fetchLeafSecureStatusContext().then(function(statusContext) {
        pendingStatusContext = statusContext;
        maybeBuildSensitiveGrid();
    }).catch(err => {
        console.error('Error fetching LEAF-S approval time:', err);
        pendingStatusContext = EMPTY_STATUS_CONTEXT;
        maybeBuildSensitiveGrid();
    });

    const buildFormPreview = async (formName, formTree = []) => {
        if(typeof dialog_message !== 'undefined' && typeof dialog_message.show === 'function') {
            //fetch leafpreview file and init if needed
            if (leafPreview === null) {
                await new Promise((resolve, reject) => {
                    let scriptTag = document.createElement('script');
                    scriptTag.setAttribute('src', previewPath);
                    scriptTag.onload = () => {
                        try {
                            leafPreview = new LeafPreview(previewID);
                            resolve(1);
                        } catch (e) {
                            reject(e);
                        }
                    }
                    document.body.appendChild(scriptTag);
                });
            }
            let buffer = `<div id="leafsFormPreview" style="max-width:600px;">`;
            formTree.forEach((page, idx) => {
                buffer += leafPreview.renderSection(page, idx === 0);
            });
            buffer += "</div>";
            dialog_message.setTitle(formName);
            dialog_message.setContent(buffer);
            Array.from(document.querySelectorAll('.card')).forEach(c => c.style.fontSize = '14px');
            Array.from(document.querySelectorAll('.card .sensitiveIndicator')).forEach(
                el => {
                    el.innerHTML = '<span role="img" aria-hidden="true" alt="">🔒</span>Sensitive';
                    el.style.color = '#58585b';
                    el.style.border = '1px solid #58585b80';
                    el.style.backgroundColor = '#FEFFD2';
                    el.style.disabled = 'inline-block';
                    el.style.padding = '2px 4px 2px 0';
                }
            );
            const nonsensModal = document.getElementById('leafNonSensitiveModal');
            const nonsensOverlay = document.getElementById('leafNonSensitiveModalOverlay');
            restoreNonSensitiveOnPreviewClose = !!(nonsensModal && nonsensOverlay);
            if (restoreNonSensitiveOnPreviewClose) {
                nonsensModal.style.display = 'none';
                nonsensOverlay.style.display = 'none';
            }

            // Restore non-sensitive modal when the preview dialog is closed.
            // Look up DOM elements at close time because the modal is recreated.
            if (dialog_message && !dialog_message._leafPatched) {
                const origHide = dialog_message.hide.bind(dialog_message);
                dialog_message.hide = function() {
                    if (restoreNonSensitiveOnPreviewClose) {
                        const modalToRestore = document.getElementById('leafNonSensitiveModal');
                        const overlayToRestore = document.getElementById('leafNonSensitiveModalOverlay');
                        if (modalToRestore) {
                            modalToRestore.style.display = '';
                            modalToRestore.style.zIndex = 9999;
                            if (typeof modalToRestore.focus === 'function') {
                                modalToRestore.focus();
                            }
                        }
                        if (overlayToRestore) {
                            overlayToRestore.style.display = '';
                            overlayToRestore.style.zIndex = 9998;
                        }
                        restoreNonSensitiveOnPreviewClose = false;
                    }
                    return origHide();
                };
                dialog_message._leafPatched = true;
            }
            dialog_message.setSaveHandler(() => {
                dialog_message.clearDialog();
                dialog_message.hide();
            });
            dialog_message.show();
        }
    }
    const makeScopedPreviewFormListener = (catID, formName) => () => {
        if (typeof formPreviews[catID] !== 'undefined') {
            buildFormPreview(formName, formPreviews[catID]);
        } else {
            fetch(`./api/form/category?id=${catID}`)
            .then(res => res.json())
            .then(data => {
                if(data.length > 0 && data[0].categoryID) {
                    formPreviews[data[0].categoryID] = data;
                }
                buildFormPreview(formName, data);
            }).catch(err => console.log(err));
        }
    }
    function buildSensitiveGrid(sensitiveFields) {
        let gridSensitive = new LeafFormGrid(prefixID +'sensitiveFields');
        gridSensitive.hideIndex();
        gridSensitive.setData(sensitiveFields);
        gridSensitive.setDataBlob(sensitiveFields);
        gridSensitive.setHeaders([
        {name: 'Form', indicatorID: 'formName', editable: false, callback: function(data, blob) {
            const formConfig = gridSensitive.getDataByIndex(data.index);
            const formName = formConfig.categoryName;
            const showAsterisk = shouldHighlightSensitiveRow(formConfig);
            const safeFormName = sanitizeForHtml(formName);
            const markedFormHtml = showAsterisk
                ? asteriskMarkerHtml + safeFormName
                : safeFormName;

            // only display the form name on the edit view
            if (domId === 'leafSecureDialogContentPrint') {
                const formID = formConfig.categoryID;
                const listener = makeScopedPreviewFormListener(formID, formName);
                const btnID = `print_${toSafeIdSegment(formID)}_${data.index}`;
                const container = document.createElement('div');
                container.className = 'leaf-form-preview-row';
                const labelSpan = document.createElement('span');
                labelSpan.innerHTML = markedFormHtml;
                const previewBtn = document.createElement('button');
                previewBtn.type = 'button';
                previewBtn.className = 'buttonNorm';
                previewBtn.id = btnID;
                previewBtn.textContent = 'Preview Form';
                container.append(labelSpan, previewBtn);
                const cellContainer = document.getElementById(data.cellContainerID);
                if (cellContainer) {
                    cellContainer.innerHTML = '';
                    cellContainer.appendChild(container);
                }
                document.getElementById(btnID)?.addEventListener('click', listener);
            } else {
                const cellContainer = document.getElementById(data.cellContainerID);
                if (cellContainer) {
                    cellContainer.innerHTML = markedFormHtml;
                }
            }
        }},
        {name: 'Field Name', indicatorID: 'fieldName', editable: false, callback: function(data, blob) {
            const fieldConfig = gridSensitive.getDataByIndex(data.index);
            const cellContainer = document.getElementById(data.cellContainerID);
            if (cellContainer) {
                cellContainer.innerHTML = sanitizeForHtml(fieldConfig.name);
                cellContainer.style.fontSize = '14px';
            }
        }}
        ]);
        gridSensitive.sort('fieldName', 'desc');
        gridSensitive.renderBody();
        $('#'+ prefixID +'sensitiveFields').prepend('<h2>The following fields have been marked as sensitive.</h2>'
                                                + '<p>Sensitive fields automatically enable and enforce "Need to know" data restrictions in this system.</p>'
                                                + '<p id="' + prefixID + 'sensitiveLegend" style="display:none; font-size: 12px; color: #444; margin: 6px 0;"></p>');
        return gridSensitive;
    }

    function buildNonSensitiveGrid(nonSensitiveFields, gridDivID) {
        var gridNonSensitive = new LeafFormGrid(gridDivID);
        gridNonSensitive.hideIndex();
        gridNonSensitive.setData(nonSensitiveFields);
        gridNonSensitive.setDataBlob(nonSensitiveFields);
        gridNonSensitive.setHeaders([
            {name: 'Form', indicatorID: 'formName', editable: false, callback: function(data, blob) {
                const formConfig = gridNonSensitive.getDataByIndex(data.index);
                const formName = formConfig.categoryName;
                if (domId === 'leafSecureDialogContentPrint') {
                    const formID = formConfig.categoryID;
                    const listener = makeScopedPreviewFormListener(formID, formName);
                    const btnID = `print_${toSafeIdSegment(formID)}_${data.index}`;
                    const container = $('<div class="leaf-form-preview-row"></div>');
                    container.append(document.createTextNode(String(formName ?? '')));
                    container.append($('<button type="button" class="buttonNorm">Preview Form</button>').attr('id', btnID));
                    $('#' + data.cellContainerID).empty().append(container);
                    document.getElementById(btnID)?.addEventListener('click', listener);
                } else {
                    $('#' + data.cellContainerID).html(sanitizeForHtml(formName));
                }
            }},
            {name: 'Field Name', indicatorID: 'fieldName', editable: false, callback: function(data, blob) {
                $('#' + data.cellContainerID).html(sanitizeForHtml(gridNonSensitive.getDataByIndex(data.index).name));
                $('#' + data.cellContainerID).css('font-size', '14px');
            }}
        ]);
        gridNonSensitive.sort('fieldName', 'desc');
        gridNonSensitive.renderBody();
        $('#' + gridDivID).prepend('<br /><h2 style="color:#c00;">Please verify the remaining fields are not sensitive.</h2>');
    }

    const validateInput = () => {
        let inputEl = document.getElementById('-2');
        
        let buttons = Array.from(document.querySelectorAll('button'));
        let elLeafFormButtonSave = buttons.find(button => button.textContent.trim() === "Save Change")
        if(inputEl !== null) {
            const val = inputEl?.value ?? '';
            if(val.length < 25) {
                elLeafFormButtonSave.disabled = true;
            } else {
                elLeafFormButtonSave.disabled = false;
            }
        }
    }    
    const elJustifyInput = document.getElementById('-2');
    // for now we will remove the wysiwyg editor as a variable.
    $('#-2').trumbowyg('destroy');
    $('#textarea_format_button_-2').hide();
    if(elJustifyInput !== null) {
        
        validateInput();
        elJustifyInput.removeEventListener('input', validateInput);
        elJustifyInput.addEventListener('input', validateInput);
    }

    function validateForm() {

      let validresponse = false;
      if (textArea.value.length < minLength) {
        // Display error message
        errorMessage.textContent = `Please provide a more detailed justification. Minimum ${minLength} characters required. `;
        $('.nextQuestion').off('click');
        $('.nextQuestion').on('click',function() {
            $('#-2_required').addClass('input-required-error');
        });

        validresponse = false;

      } else {
        errorMessage.textContent = ""; //Clear the error message if valid.
        $('#-2_required').removeClass('input-required-error');

        $('.nextQuestion').off('click');
        $('.nextQuestion').on('click',function() {
            form.dialog().indicateBusy();
            form.setPostModifyCallback(function() {
                getNext();
                updateProgress(true);
            });
            form.dialog().clickSave();
        });
        validresponse = true;

      }

      return validresponse;
    }

    $('.nextQuestion').off('click');
    
    // Optional: Real-time character count and feedback (improves user experience)
    const textArea = document.getElementById('-2');
    const errorMessage = document.getElementById('-2_required'); //Element to display character count
    const minLength = 25;
    if(textArea !== null) {
        validateForm();

        textArea?.addEventListener('input', function() {
            validateForm();
        });
    }

};
