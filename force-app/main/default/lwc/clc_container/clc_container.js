import { LightningElement, api } from 'lwc';

//apex methods
import getSchema from '@salesforce/apex/CLC_Controller.checkRecord';
import forwardToBOapex from '@salesforce/apex/CLC_Controller.forwardToBO';
import convertLeadApex from '@salesforce/apex/CLC_Controller.convertLead';


//TODO:
// 1. Attualmente NON è previsto un campo 'Italy' ma solo il campo standard billingcountrycode (IT) --> se necessario, andrà fatto un metadata di trancodifica.
// 2. Il campo telefono del contatto sembra sempre vuoto. Come da commenti mi sono basato sui campi standard (contact.Phone / contact.MobilePhone)


//(Account.Z_Stato_Fatt__c=false) e/o Account Certificato (Account.JK_Certificato__c=true)
/**
 * 
 * 
 * 
 * TODOS:
 * 1. Togliere Phone ed Email --> OK
 * 2. bottone window.close() per chiudere tab chrome corrente --> OK
 * 3. bottone Inoltro a BO  --> aggiornamento lead su un campo 
 * 4. Mostrare checkbox lead Duplicati_BO__c che se inolto a bo cliccato lo aggiorna a true e non può più fare operazioni
 * 5. Inoltro a BO--> aggiornare lead + case:
 *      Case di inoltro BO
        Z_Caso_Oggetto__c <-- Oggetto
        Z_Caso_Servizio__c <-- Servizio
        Origin                        <-- Case Origin
        Chiuso                       <-- Status
        <account convertito> <-- AccountId
*/
const SELECTED_ACCOUNT_UI_STRUCTURE_BLUEPRINT = [
    {
        label: "Account Name",
        name: "Name",
        type: "text",
        value :undefined,
        objectTarget: 'Account',
        disabled:true,
        required:true,
        isEditable: true,
        index: 1
    },
    {
        label: "Contact First Name",
        name: "FirstName",
        type: "text",
        value:undefined,
        objectTarget: 'Contact',
        disabled:true,
        required:true,
        isEditable: true,
        index: 2
    },
    {
        label: "Contact Last Name",
        name: "LastName",
        type: "text",
        value:undefined,
        objectTarget: 'Contact',
        disabled:true,
        required:true,
        isEditable: true,
        index: 3
    },
    // {
    //     label: "Contact E-mail",
    //     name: "Email",
    //     type: "email",
    //     value:undefined,
    //     objectTarget: 'Contact',
    //     disabled:true,
    //     required:true,
    //     isEditable: true,
    //     index: 4
    // },
    // {
    //     label: "Contact  MobilePhone",
    //     name: "MobilePhone",
    //     type: "text",
    //     value:undefined,
    //     objectTarget: 'Contact',
    //     disabled:true,
    //     required:true,
    //     isEditable: true,
    //     index: 5
    // },
    {
        label: "Account Billing Country",
        name: "BillingCountry",
        type: "text",
        value:undefined,
        objectTarget: 'Account',
        disabled:true,
        required:true,
        isEditable: false,
        index: 6
    },
    {
        label: "Account Billing State",
        name: "BillingState",
        type: "text",
        value:undefined,
        objectTarget: 'Account',
        disabled:true,
        required:true,
        isEditable: false,
        index: 7
    },
    {
        label: "Account Billing City",
        name: "BillingCity",
        type: "text",
        value:undefined,
        objectTarget: 'Account',
        disabled:true,
        required:true,
        isEditable: true,
        index: 8
    },
    {
        label: "Account Billing Street",
        name: "BillingStreet",
        type: "text",
        value:undefined,
        objectTarget: 'Account',
        disabled:true,
        required:true,
        isEditable: true,
        index: 9
    },
    {
        label: "ZIP Code",
        name: "BillingPostalCode",
        type: "text",
        value:undefined,
        objectTarget: 'Account',
        disabled:true,
        required:true,
        isEditable: true,
        index: 10
    }
];
export default class Clc_container extends LightningElement {
    @api recordId;

    isLoading = true;

    output_structure = null;
    mainToggleLabel = 'Scegli un account esistente';
    
    isError = false;
    errorMessage = '';

    currentLead = {};
    outputPreviewAccountStructure = SELECTED_ACCOUNT_UI_STRUCTURE_BLUEPRINT;
    get hasOutputStructure() {
       return this.output_structure; 
    }
    
    selectedAccount = {};
    selectedContact = {};
    _initialized = false;
    connectedCallback() {
        if(!this._initialized){
            try {
                this.getMainSchema(this.recordId);
                this._initialized = true;
    
            } catch(e) {
                console.error(e);
            }
        }
    }

    getMainSchema(recordId){
        getSchema({ recordId : recordId })
            .then((data) =>{
                this.output_structure = data;
                console.log('data is : ' + JSON.stringify(data) );

                if(this.output_structure.isError) {
                    this.isError = true;
                    this.errorMessage = this.output_structure.errorMessage;
                }

                if(this.output_structure.currentLead) {
                    this.currentLead = this.output_structure.currentLead;
                }
            })
            .catch((error) => {
                console.error(error);
            })
            .finally(() => {
                this.hideSpinner();
            });
    }

    showSpinner() {
        this.toggleSpinner(true);
    }

    hideSpinner() {
        this.toggleSpinner(false);
    }

    toggleSpinner(spinnerValue) {
        this.isLoading = spinnerValue;
    }

    buttonsHandler(event) {
        this.showSpinner();
        // event.preventDefault();
        switch (event.currentTarget.dataset.name) {
            case 'accountOriginSelection':
                this.enablePreviewFields(!event.currentTarget.checked);
                this.handleBlurTransition(event.currentTarget.checked);
            break;
            case 'back':
                this.closeTab();
            break;
            case 'forwardToBO':
                this.forwardToBO();
            break;
            case 'convertLead':
                this.checkData();
            break;
        }
    }

    closeTab() {
        window.close();
    }

    get showForwardButton() {
        return Object.keys(this.currentLead).length > 0 && Object.keys(this.selectedAccount).length > 0
    }

    get showActionButtons () {
        if(this.isError === true) {
            return false;
        }
        return true;
    }
    forwardToBO() {
        const currentLead = this.currentLead;
        var accountId = this.selectedAccount.Id; 
        // Object.keys(this.selectedAccount).length > 0 ? this.selectedAccount.Id : ''

        forwardToBOapex({
                currentLead : currentLead, 
                accountId :  accountId
            }
        ).then(result => {

        })
        .catch(error => {
            console.error('Error from Apex:', error);
        }).finally(() => {
            this.hideSpinner();
        });
    }

    handleBlurTransition(isChecked) {
        if (isChecked) {
            this.template.querySelector('.first').classList.add('blur');
            this.mainToggleLabel = 'Crea un nuovo account';
        } else {
            this.template.querySelector('.first').classList.remove('blur');
            this.mainToggleLabel = 'Scegli un account esistente';
        }
        this.hideSpinner();
    }

    enablePreviewFields(inputBool) {
        let tempArray = [];
        for(let i in this.outputPreviewAccountStructure) {
            let objcClone = { ...this.outputPreviewAccountStructure[i] };
            if(objcClone.isEditable) {
                objcClone.disabled = inputBool;
            }
            tempArray.push(objcClone);
        }
        tempArray.sort(function(a, b) {
            return a.index - b.index;
        });
        
        this.outputPreviewAccountStructure = [...tempArray];
    }

    recordSelectionHandler(event) {
        console.log('container event captured! ' + JSON.stringify(event));
        let objectType = event.detail.objectType;

        if(objectType == 'Account') {
            console.log('ELSE  ');
            if(Object.keys(event.detail.selectedRecord).length !== 0 ) {
                try {
                    const selectedAccount = this.output_structure.accounts.find( acc => 
                        acc.Id == event.detail.selectedRecord.Id
                    );
                    console.log('AAAAAAAAA  ' + JSON.stringify(selectedAccount));
                    this.selectedAccount = selectedAccount;
                } catch(ex) {
                    console.error('EXCPOOCOCOI ' + ex.message);
                }
                this.mapFields(objectType, this.selectedAccount, this.selectedContact );
                
            } else {
                console.log('ELSE  ');
                this.selectedAccount = event.detail.selectedRecord; 
                this.whitenAccountAndContactFields();
                return;
            }
        } else if (objectType == 'Contact') {
            this.selectedContact = event.detail.selectedRecord;
            console.log('this.selectedContact is : ' + JSON.stringify(this.selectedContact) );
            if(Object.keys(this.selectedContact).length === 0) {
                this.whitenContactFields();
                return;
            } else {
                this.mapFields(objectType, this.selectedAccount, this.selectedContact );
            }
        }
    }

    whitenContactFields() {
        let accountFields = this.outputPreviewAccountStructure.filter((element) => element.objectTarget == 'Account' );
        let contactFields = this.outputPreviewAccountStructure.filter((element) => element.objectTarget == 'Contact' );

        for(let i in contactFields) {
            contactFields[i].value = null;
        }

        var newArray = [...accountFields, ...contactFields];
        newArray.sort(function(a, b) {
            return a.index - b.index;
        });
        this.outputPreviewAccountStructure = newArray;
        this.selectedContact = {};
    }

    whitenAccountAndContactFields() {
        let accountFields = this.outputPreviewAccountStructure.filter((element) => element.objectTarget == 'Account' );
        let contactFields = this.outputPreviewAccountStructure.filter((element) => element.objectTarget == 'Contact' );

        for(let i in accountFields) {
            accountFields[i].value = null;
        }

        for(let i in contactFields) {
            contactFields[i].value = null;
        }

        var newArray = [...accountFields, ...contactFields];
        newArray.sort(function(a, b) {
            return a.index - b.index;
        });
        this.outputPreviewAccountStructure = newArray;

        this.selectedContact = {};
    }

    mapFields(objectType, selectedAccount, selectedContact) {
        let accountFields = this.outputPreviewAccountStructure.filter((element) => element.objectTarget == 'Account' );
        let contactFields = this.outputPreviewAccountStructure.filter((element) => element.objectTarget == 'Contact' );
        console.log('accountFields is  ' + JSON.stringify(accountFields));
        console.log('contactFields is  ' + JSON.stringify(contactFields));
        try {
            for(let i in accountFields) {
                if(selectedAccount && selectedAccount != {} && selectedAccount[accountFields[i].name]) {
                    accountFields[i].value = selectedAccount[accountFields[i].name];
                } else {
                    continue;
                }
                
            }
        }catch(e){
            console.error(e.message);
        }
        
        
        for(let i in contactFields) {
            if(selectedContact && selectedContact != {} && selectedContact[contactFields[i].name] ) {
                contactFields[i].value = selectedContact[contactFields[i].name];
            } else {
                continue;
            }
        }
        
        var newArray = [...accountFields, ...contactFields];
        newArray.sort(function(a, b) {
            return a.index - b.index;
        });
        this.outputPreviewAccountStructure = newArray;
    
    }

    showInfoMessage = false;
    infoMessage = '';
    checkData() {
        this.showInfoMessage = false;
        const childComponent = this.template.querySelector('c-clc_selected-account');

            const inputElements = childComponent.inputElements;
            var accountInputs = [];
            var contactInputs = [];
            if(inputElements) {
                var atLeastOneElementValid = false;

                inputElements.forEach(inputElement => {
                    console.log(inputElement.dataset.object);
                    if(!inputElement.value ) {
                        atLeastOneElementValid = true;
                    } else {
                        if(inputElement.dataset.object === 'Account') {
                            let tempObj = {};
                            tempObj[inputElement.dataset.name] = inputElement.value;
                            accountInputs.push(tempObj)
                        } else if (inputElement.dataset.object === 'Contact') {
                            let tempObj = {};
                            tempObj[inputElement.dataset.name] = inputElement.value;
                            contactInputs.push(tempObj);
                        }
                    }
                });



                if(atLeastOneElementValid) {
                    this.showInfoMessage = true;
                    this.infoMessage = 'Completare tutti i campi obbligatori per proseguire';
                    this.hideSpinner();
                } else {
                    this.convertLead(accountInputs, contactInputs);
                }
            }

    }

    convertLead(accountInputs, contactInputs) {
        let currentAccount = {};
        for(let i in accountInputs) {
            for(let [field, value] of Object.entries(accountInputs[i])) {
                currentAccount[field] = value;
            }
        }

        let currentContact = {};
        for(let i in contactInputs) {
            for(let [field, value] of Object.entries(contactInputs[i])) {
                currentContact[field] = value;
            }
        }

        console.log('currentAccount is: ' + JSON.stringify(currentAccount) );
        console.log('currentContact is : ' + JSON.stringify(currentContact));
        convertLeadApex({
            //param apex : variabile attributo this.nomevariabile
            currentLead : this.currentLead,
            currentAccount : currentAccount, 
            currentContact : currentContact        
        }
        ).then(result => {
            //Se success, result è il ritorno del metodo
        })
        .catch(error => {
            console.error('Error from Apex:', error);
            this.isError = true;
            this.errorMessage = error; 
        }).finally(() => {
            this.hideSpinner();
        });
    }
}