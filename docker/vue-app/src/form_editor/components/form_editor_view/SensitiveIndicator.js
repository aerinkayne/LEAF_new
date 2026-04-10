export default {
    name: 'sensitive-indicator',
    data() {
        return {
            dropdownElID: 'sensitiveTypeSelect',
            newDataElementInputID:'new_data_element_input',
            submitElID: 'submit_data_element_request',
            selectedType: this.savedPrivacyRequestID ?? 0,
            newDataElementType: '',
        }
    },
    props: {
        isCurrentlySensitive: {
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
         * @returns Boolaen for conditional rendering
         */
        isNewIndicator() {
            return  this.indicatorAddedTimestamp === 0;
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
    },
    methods: {
        submitDataElementRequest() {
            const portalURL = window.location.href;
            const portalAdminIdx = portalURL.indexOf('/admin/');
            const portalPath = portalURL.slice(0, portalAdminIdx);
            document.getElementById(this.submitElID)?.setAttribute('disabled', true);

            try {
                fetch('/platform/privacy/api/form/new', {
                    method: 'POST',
                    body: new URLSearchParams({
                        CSRFToken: this.CSRFToken,
                        numform_3ae23: 1,
                        title: 'Privacy PHI/PII Data Request',
                        42: this.newDataElementType,
                        45: portalPath,
                    }),
                }).then(response => {
                    if(response.ok) {
                        response.json().then(newRequestID => {
                            if(+newRequestID > 0) {
                                window.open(`/platform/privacy/index.php?a=view&recordID=${newRequestID}`, '_blank');
                            }
                        });
                    } else {
                        throw new Error('error creating new request');
                    }
                }).catch(err => console.error(err));

            } catch(e) {
                console.error(e)
            }
        }
    },
    watch: {
        //needs a watch because the save button is part of the modal, not the content component
        selectedType() {
            let elSave = document.querySelector('#leaf-vue-dialog-cancel-save #button_save');
            if(elSave !== null) {
                elSave.disabled = this.selectedType <= 1;
                this.updatePrivacyRequestID(this.selectedType);
            }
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

        }
    },
    template: `<div class="attribute_row" id="specify_sensitivity_types" :style="sectionStyles">
        <div v-if="isNewIndicator" class="entry_warning bg-yellow-5">
            <span role="img" aria-hidden="true" alt="">⚠️</span>
            LEAF-S Certification will be required.<br>
        </div>
        <div>
            <label :for="dropdownElID">Type of PHI/PII</label>
            <select :id="dropdownElID" v-model.number="selectedType">
                <option v-if="selectedType===0" value="0">Select Type of PHI/PII</option>
                <option v-for="(rec, idx) in privacyRequests" :key="'privacy_request_' + rec.recordID" :value="rec.recordID">{{ rec.s1.id1 }}</option>
            </select>
            <div v-show="this.selectedType===1" :style="sectionStyles">
                <div>Some friendly concise instructions ...</div>
                <div :style="newDataElementStyles">
                    <div style="flex-grow:1">
                        <label :for="newDataElementInputID">Enter Type of PHI/PII</label>
                        <input :id="newDataElementInputID" type="text" style="width:100%;" v-model="newDataElementType">
                    </div>
                    <button type="button" id="submit_data_element_request" v-show="showNewElementSubmit"
                        @click="submitDataElementRequest" class="btn-confirm" style="align-self:flex-end;">
                        Create Request
                    </button>
                </div>
            </div>
        </div>
    </div>`
}