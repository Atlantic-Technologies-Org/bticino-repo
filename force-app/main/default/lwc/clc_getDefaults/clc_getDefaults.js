import { LightningElement, api } from 'lwc';

//contact table
const columns = [
   { label: 'Name', fieldName: 'Name', type: 'text' }
];

export default class Clc_getDefaults extends LightningElement {
    @api accountsWhereCondition = '';
    @api accountList = [];
    
    uiDisplayFields = ['Name', 'BillingPostalCode', 'BillingCity', 'BillingState'];

    selectedAccount = {};
    selectedContact = {};
    get accountSelected() {
        return this.selectedAccount !== undefined && this.selectedAccount !== null && Object.keys(this.selectedAccount).length !== 0  ;
    }

    handleAccountUpdate(event) {
        this.selectedAccount = event.detail.selectedRecord;
        console.log('getDefaults selected account : ' + JSON.stringify(this.selectedAccount) );
        this.selectedAccountEvent(this.selectedAccount);

        if(this.selectedAccount) {
            this.setContactTable(event.detail.selectedRecord.Id);
        } else {
            this.dataContacts = [];
        }
    }

    dataContacts = [];
    columnsContacts = columns;
    setContactTable(selectedRecordId) {
        const selectedAccount = this.accountList.filter( acc => 
            acc.Id == selectedRecordId
        );
        if(selectedAccount[0] && selectedAccount[0].Contacts) {
            this.dataContacts = selectedAccount[0].Contacts;
        }
    }

    handleContactSelection(event) {
        var selectedRows = event.detail.selectedRows;
        if(selectedRows && selectedRows.length) {
            const selectedContact = this.dataContacts.find( cont => 
                cont.Id == selectedRows[0].Id
            );

            this.selectedContact = selectedContact;
        } else {
            this.selectedContact = {};
        }
        this.selectedContactEvent(this.selectedContact);
    }

    get showContactTable() {
        return this.togglerNewContact && this.accountSelected;
    }

    togglerNewContact = true;
    buttonsHandler(event) {
        switch (event.currentTarget.dataset.name) {
            case 'contactOriginSelection':
                this.selectedContact = {};
                this.selectedContactEvent(this.selectedContact);
                this.togglerNewContact = event.currentTarget.checked;
            break;
        }
    }

    changeContactFields(event) {
        const currentField = event.currentTarget.dataset.name;
        this.selectedContact[currentField] = event.target.value;
        console.log('defaults lwc. contact is : ' + JSON.stringify(this.selectedContact) )
        this.selectedContactEvent(this.selectedContact);
    }

    selectedAccountEvent(selectedAccount) {
        this.selectedRecordEvent(selectedAccount, 'Account');
    }

    selectedContactEvent(selectedContact) {
        this.selectedRecordEvent(selectedContact, 'Contact');
    }

    selectedRecordEvent(selectedRecord, objectType){
        try {
            const eventName = 'selected'+objectType.toLowerCase();
            const oEvent = new CustomEvent(
                eventName, {
                    'detail': {
                        objectType: objectType,
                        selectedRecord: selectedRecord
                    }
                }
            );
            this.dispatchEvent(oEvent);
        } catch(e) {
            console.log('lookupUpdatehandler exception: ' + e.message);
        }
        
    }
}