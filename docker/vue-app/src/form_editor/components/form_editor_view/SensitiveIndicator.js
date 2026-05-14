export default {
    name: 'sensitive-indicator',
    data() {
        return {
            dropdownElID: 'sensitiveTypeSelect',
            newDataElementInputID:'new_data_element_input',
            btnSaveID: 'button_save',
            btnSave: null,
            selectedTypeID: this.savedPrivacyRequestID,
            newDataElementTypeTextInput: '',
            approvedTypeIndicatorID: 44,
        }
    },
    props: {
        savedPrivacyRequestID: {
            type: [ Number, null ],
            required: false
        },
        indicatorID: {
            type: Number,
            required: true
        },
        existingNewDataElementRequest: {
            type: [ Object, null ],
            required: false
        },
    },
    inject: [
        'sortedPrivacyElementRequests',
        'updatePrivacyRequestID',
        'updateNewDataElementTypeTextInput',
        'decodeAndStripHTML',
        'platformPrivacyBaseURL',
        'loadingPhiTypeRequest',
        'markedForArchiveOrDelete'
    ],
    mounted() {
        let saveEl = document.getElementById(this.btnSaveID);
        if(saveEl !== null) {
            this.saveEl = saveEl;
            if(this.selectedTypeID === null) {
                this.saveEl.setAttribute("disabled", true)
            }
        }
    },
    beforeUnmount() {
        this.saveEl?.removeAttribute("disabled");
    },
    computed: {
        sectionStyles() {
            return {
                margin: '1rem 0',
                display: 'flex',
                flexDirection: 'column',
                gap: '1rem',
                maxWidth: '500px',
            }
        },
        existingRequestStatusHTML() {
            let status = '';
            if(this.existingNewDataElementRequest !== null) {
                const requestedType = this.decodeAndStripHTML(this.existingNewDataElementRequest?.s1?.id42 ?? '');
                //not submitted or pending resubmission
                if(this.existingNewDataElementRequest?.stepID === null && this.existingNewDataElementRequest?.submitted === 0) {
                    const recID = this.existingNewDataElementRequest.recordID;
                    const baseURL = this.platformPrivacyBaseURL;
                    const statusText = this.existingNewDataElementRequest?.lastStatus === null ?
                        'Not Submitted' : 'Pending Re-submission';
                    status = `A <a href="${baseURL}index.php?a=view&recordID=${recID}" target="_blank">PHI/PII Data Element Request</a> `;
                    status += `for <b>${requestedType}</b> is <span style="color:#c00;font-weight:bold;">${statusText}</span>`;
                } else {
                    status = `A PHI/PII Type Request for <b>${requestedType}</b> `;
                    //submitted but not at a step / resolved - show pending VA Office
                    if(this.existingNewDataElementRequest?.stepID === null) {
                        status += "is pending VA Privacy Office Approval.<br>";
                    //submitted and at a specific step
                    } else {
                        status += "has been submitted.<br>";
                    }
                }
            }
            return status;
        },
        selectedTypeText() {
            const request = this.sortedPrivacyElementRequests.find(
                r => r.recordID === this.selectedTypeID
            );
            const text = this.decodeAndStripHTML(request?.s1?.['id' + this.approvedTypeIndicatorID] ?? '');
            return text;
        }
    },
    watch: {
        selectedTypeID(newVal, oldVal) {
            this.updatePrivacyRequestID(newVal, this.selectedTypeText);
            if(newVal > 0) {
                this.saveEl?.removeAttribute("disabled");
            }
            if(newVal === 1) {
                this.$nextTick(() => {
                    const inputEl = document.getElementById(this.newDataElementInputID);
                    if(inputEl !== null) {
                        inputEl.scrollIntoView({
                            behavior: "smooth",
                            block: "center",
                            inline: "nearest",
                        });
                        inputEl.focus();
                    }
                });
            }
        },
        newDataElementTypeTextInput(newVal, oldVal) {
            this.updateNewDataElementTypeTextInput(newVal);
        },
        markedForArchiveOrDelete(newVal, oldVal) {
            if(newVal === true) {
                this.saveEl?.removeAttribute("disabled");
            } else {
                if (this.selectedTypeID === null) {
                    this.saveEl.setAttribute("disabled", true);
                }
            }
        }
    },
    template: `<div id="specify_sensitivity_types" :style="sectionStyles" style="margin-bottom:2rem;">
        <div>
            <label :for="dropdownElID">Type of PHI/PII</label>
            <div v-show="selectedTypeID===null && !markedForArchiveOrDelete" class="entry_warning bg-yellow-5" style="margin-bottom:0.5rem;">
                <span role="img" aria-hidden="true" alt="">⚠️</span>
                Selection of PHI/PII Type is required.
            </div>
            <select :id="dropdownElID" v-model.number="selectedTypeID" style="width:100%;" required>
                <option :value="null" disabled>Select Type of PHI/PII</option>
                <option v-for="(rec, idx) in sortedPrivacyElementRequests" :key="'privacy_request_' + rec.recordID" :value="rec.recordID">{{ rec.s1?.['id' + approvedTypeIndicatorID] }}</option>
            </select>
            <div v-if="loadingPhiTypeRequest" :style="sectionStyles"><b>Processing ... </b></div>
            <template v-else>
            <div v-show="this.selectedTypeID===1" :style="sectionStyles">
                <div class="entry_info bg-blue-5v">
                    <span role="img" aria-hidden="true" alt="">ℹ️</span>
                    <div v-if="existingNewDataElementRequest===null">
                        To request a new PHI/PII type, enter a brief description below.<br>
                        A request to have it added will be submitted for you.<br>
                        Leave blank to submit later.<br><br>
                        The <a href="https://leaf.va.gov/#privacy=find_officer" target="_blank">
                        VA Privacy Officer Locator</a>
                        can be used for assistance with privacy-related questions.
                    </div>
                    <template v-else>
                        <div v-html="existingRequestStatusHTML"></div>
                    </template>
                </div>
                <div v-if="existingNewDataElementRequest===null">
                    <label :for="newDataElementInputID">Enter Other PHI/PII Type</label>
                    <input :id="newDataElementInputID" type="text" style="width:100%;" maxlength="100" v-model="newDataElementTypeTextInput">
                </div>
            </div>
            </template>
        </div>
    </div>`
}