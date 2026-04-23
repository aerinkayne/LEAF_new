export default {
    name: 'sensitive-indicator',
    data() {
        return {
            dropdownElID: 'sensitiveTypeSelect',
            newDataElementInputID:'new_data_element_input',
            selectedType: this.savedPrivacyRequestID ?? 0,
            newDataElementType: '',
        }
    },
    props: {
        savedPrivacyRequestID: {
            type: Number,
            required: true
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
        'privacyRequests',
        'updatePrivacyRequestID',
        'updateNewDataElementType',
        'decodeAndStripHTML',
        'platformPrivacyBaseURL',
    ],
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
                    status += 'Your request is <span style="color:#c00;font-weight:bold;">' + statusText + '</span>';
                    status += `<br><a href="${baseURL}index.php?a=view&recordID=${recID}" target="_blank">PHI/PII Data Element Request</a>`;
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
        }
    },
    watch: {
        selectedType() {
            this.updatePrivacyRequestID(this.selectedType);
            if(this.selectedType === 1) {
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
        newDataElementType() {
            this.updateNewDataElementType(this.newDataElementType);
        }
    },
    template: `<div class="attribute_row" id="specify_sensitivity_types" :style="sectionStyles">
        <div>
            <label :for="dropdownElID">Type of PHI/PII</label>
            <select :id="dropdownElID" v-model.number="selectedType" style="width:100%;">
                <option v-if="selectedType===0" value="0">Select Type of PHI/PII</option>
                <option v-for="(rec, idx) in privacyRequests" :key="'privacy_request_' + rec.recordID" :value="rec.recordID">{{ rec.s1.id1 }}</option>
            </select>
            <div v-show="this.selectedType===1" :style="sectionStyles">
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
                    <input :id="newDataElementInputID" type="text" style="width:100%;" maxlength="100" v-model="newDataElementType">
                </div>
            </div>
        </div>
    </div>`
}