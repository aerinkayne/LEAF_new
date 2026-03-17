export default {
    name: 'sensitive-indicator',
    data() {
        return {
            inputElID: `sensitiveTypeSelect`,
            inputLabelID: `sensitiveTypeSelect_label`,
            selectedType: this.savedPrivacyRequestID ?? 0,
            newDataElementType: '',
        }
    },
    props: {
        indicatorSensitive: {
            type: Boolean,
            required: true
        },
        savedPrivacyRequestID: {
            type: Number,
            required: true
        }
    },
    inject: [
        'APIroot',
        'CSRFToken',
        'privacyRequests',
        'LEAFS_lastCertified',
        'indicatorAddedTimestamp',
        'updatePrivacyRequestID',
    ],
    mounted() {
        let elSave = document.querySelector('#leaf-vue-dialog-cancel-save #button_save');
        if(elSave !== null && this.savedPrivacyRequestID === 0) {
            elSave.disabled = true;
        }
    },
    beforeUnmount() {
        let elSave = document.querySelector('#leaf-vue-dialog-cancel-save #button_save');
        if(elSave !== null) {
            elSave.disabled = false;
        }
    },
    computed: {
        /**
         * True if:
         * site is not yet certified,
         * indicator is new or was added after certification,
         * indicator is not senstive (user is trying to update it to sensitive),
         * or other is chosen as the PHI/PII type
         * @returns Boolaen for conditional rendering
         */
        showPrivacyOfficerReview() {
            return this.LEAFS_lastCertified === 0 ||
                this.indAddedAfterLastCertified ||
                !this.indicatorSensitive ||
                this.selectedType === 1
        },
        showNewElementSubmit() {
            return this.newDataElementType.trim().length > 2;
        },
        sectionStyles() {
            return {
                margin: '1rem 0',
                display: 'flex',
                flexDirection: 'column',
                gap: '1rem'
            }
        },
        newDataElementStyles() {
            return {
                display: 'flex',
                justifyContent: 'space-between',
                gap: '1rem'
            }
        },
        /**
         * @returns {Boolean} true if new indicator (0), certified prior to added time, or being updated to sensitive
         */
        indAddedAfterLastCertified() {
            const indTime = this.indicatorAddedTimestamp;
            return indTime === 0 || this.LEAFS_lastCertified < indTime || !this.indicatorSensitive;
        },
    },
    methods: {
        submitDataElementRequest() {
            const privacyElementCategoryID = 'form_3ae23';
            const title = 'Privacy PHI/PII Data Request';
            const url = '/platform/privacy/api/form/new';
            console.log(this.newDataElementType, this.APIroot)
            let formData = new FormData();
            formData.append('CSRFToken', this.CSRFToken);
            formData.append(`num${privacyElementCategoryID}`, 1);
            formData.append('title', title);
        }
    },
    watch: {
        //this needs to be a watch because the save button is part of the modal, not this component
        selectedType(newVal, oldVal) {
            let elSave = document.querySelector('#leaf-vue-dialog-cancel-save #button_save');
            if(elSave !== null) {
                elSave.disabled = newVal <= 1;
                this.updatePrivacyRequestID(this.selectedType);
            }
        }
    },
    template: `<div class="attribute_row" id="specify_sensitivity_types" :style="sectionStyles">
        <div v-if="showPrivacyOfficerReview" class="entry_warning bg-yellow-5">
            <span role="img" aria-hidden="true" alt="">⚠️</span>
            <p v-if="indAddedAfterLastCertified">
                Re/Certification is required.<br>
                Logic for new/edited inds? added/edit needs to be PRIOR to cert.
            </p>
        </div>
        <div class="entry_info bg-blue-5v">
            Specification of PHI/PII type is required
        </div>
        <div>
            TODO: disable if?
            <label :for="inputElID">Type of PHI/PII</label>
            <select :id="inputElID" v-model.number="selectedType">
                <option v-if="selectedType===0" value="0">Select Type of PHI/PII</option>
                <option v-for="(rec, idx) in privacyRequests" :key="'privacy_request_' + rec.recordID" :value="rec.recordID">{{ rec.s1.id1 }}</option>
            </select>
            <div v-show="this.selectedType===1" :style="sectionStyles">
                <div>Some friendly concise instructions ...</div>
                <div :style="newDataElementStyles">
                    <div style="flex-grow:1">
                        <label for="new_data_element_input">Enter Type of PHI/PII</label>
                        <input id="new_data_element_input" type="text" style="width:100%;" v-model="newDataElementType">
                    </div>
                    <button type="button" id="submit_data_element_request" v-show="showNewElementSubmit"
                        @click="submitDataElementRequest" class="btn-confirm" style="align-self:flex-end;">
                        Submit Request
                    </button>
                </div>
            </div>
        </div>
    </div>`
}