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
                maxWidth: '600px',
            }
        },
        existingRequestStatusHTML() {
            let status = '';
            if(this.existingNewDataElementRequest !== null) {
                const requestedType = this.decodeAndStripHTML(this.existingNewDataElementRequest?.s1?.id42 ?? '');
                if(requestedType !== '') {
                    status += `PHI/PII type requested: <b>${requestedType}</b><br><br>`;
                }
                //not submitted or pending resubmission
                if(this.existingNewDataElementRequest?.stepID === null && this.existingNewDataElementRequest?.submitted === 0) {
                    const recID = this.existingNewDataElementRequest.recordID;
                    const baseURL = this.platformPrivacyBaseURL;
                    const statusText = this.existingNewDataElementRequest?.lastStatus === null ?
                        'Not Submitted' : 'Pending Re-submission';
                    status += `Your <a href="${baseURL}index.php?a=view&recordID=${recID}" target="_blank">PHI/PII Data Element Request</a> is <span style="color:#c00;font-weight:bold;">${statusText}</span>`;
                } else {
                    //submitted but not at a step / resolved - show last status
                    if(this.existingNewDataElementRequest?.stepID === null) {
                        status = this.existingNewDataElementRequest.lastStatus;
                    //submitted and at a specific step
                    } else {
                        let stepTitle = this.existingNewDataElementRequest.stepTitle;
                        stepTitle = this.decodeAndStripHTML(stepTitle);
                        status += 'Your request is pending <span style="font-weight:bold;">' + stepTitle + '</span>';
                    }
                }
            }
            return status;
        },
        selectedTypeText() {
            const request = this.sortedPrivacyElementRequests.find(
                r => r.recordID === this.selectedTypeID
            );
            const text = this.decodeAndStripHTML(request?.s1?.id1 ?? '');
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
    template: `<div class="attribute_row" id="specify_sensitivity_types" :style="sectionStyles">
        <div>
            <label :for="dropdownElID">Type of PHI/PII</label>
            <div v-show="selectedTypeID===null && !markedForArchiveOrDelete" class="entry_warning bg-yellow-5" style="margin-bottom:0.5rem;">
                <span role="img" aria-hidden="true" alt="">⚠️</span>
                Selection of PHI/PII Type is required.
            </div>
            <select :id="dropdownElID" v-model.number="selectedTypeID" style="width:100%;" required>
                <option :value="null" disabled>Select Type of PHI/PII</option>
                <option v-for="(rec, idx) in sortedPrivacyElementRequests" :key="'privacy_request_' + rec.recordID" :value="rec.recordID">{{ rec.s1.id1 }}</option>
            </select>
            <div v-show="this.selectedTypeID===1" :style="sectionStyles">
                <div class="entry_info bg-blue-5v">
                    <div v-if="existingNewDataElementRequest===null">
                        To request a new PHI/PII type, enter a brief description below. 
                        After saving you'll be taken to review and submit your request. Leave blank to submit later.<br><br>
                        <span style="font-size:90%;">
                            The <a href="https://leaf.va.gov/#privacy=find_officer" target="_blank">
                            VA Privacy Officer Locator</a>
                            can be used for assistance with privacy-related questions.
                        </span>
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
        </div>
    </div>`
}