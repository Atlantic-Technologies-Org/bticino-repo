import { LightningElement, api, wire } from 'lwc';

// Import apex Methods
import fetchLookupData from '@salesforce/apex/DynamicLookupController.fetchLookupData';
import fetchDefaultRecord from '@salesforce/apex/DynamicLookupController.fetchDefaultRecord';

const DELAY = 300; // dealy apex callout timing in miliseconds  
const DEBUG_PREFIX = 'dynamicLookup - ';
export default class DynamicLookup extends LightningElement {
    //public properties start
    @api idComponent='customLookuplwc'; // it will be the id of the component (used if there are multiple lookup component)

    //INPUT PARAMS
    // id passed as default 
    @api defaultLookupId = '';
    
    // default icon displayed in close to the input(https://www.lightningdesignsystem.com/icons/#site-main-content)
    @api iconName = 'standard:account';
    
    // api name of the lookup Object (the parent API Name)
    @api sObjectApiName = 'Account';
    
    // this attribute show a "*" close to the input
    @api isRequired = false;
    
    // this attribute make the input disabled                   
    @api isDisabled = false;    
    
    // label of the input                   
    @api inputLabel = '';    
    
    // placheholder of the input 
    @api placeholder = '';
    
    // if true perform the query in 'With Sharing' mode
    @api useSharing = false;

    @api customFilters = '';
    //OUTPUT PARAMS

    //output attribute that store the id of the selected record
    @api selectedRecordId = '';

    @api uiDisplayFields = ['Name'];
    @api displayFieldsSeparator = ' - ';
    get uiDisplayFieldsString() {
        let displayFieldsQuery = '';
        for(let i=0; i < this.uiDisplayFields.length; i++) {
            displayFieldsQuery += this.uiDisplayFields[i] + ' ';
            if(i != this.uiDisplayFields.length-1) {
                displayFieldsQuery +=', ';
            }
        }
        console.log('this.uiDisplayFieldsString is : ' + displayFieldsQuery );
        return displayFieldsQuery;
    }
    // uiDisplayFieldsString = '';
    output_displayField;

    lstResult = []; // to store list of returned records   
    hasRecords = true; 
    searchKey=''; // to store input field value    
    isSearchLoading = false; // to control loading spinner  
    delayTimeout;
    selectedRecord = {}; // to store selected lookup record in object formate 

    _initialized = false;

    connectedCallback(){
        try {
            console.log('defaultLookupId is : ' + this.defaultLookupId);
            console.log('customFilters is : ' + this.customFilters);
            if (!this._initialized) {
                // this.formatDisplayFieldsText();
                this._initialized = true;
                this.output_uiField = this.sObjectApiName !== 'Task' && this.sObjectApiName !== 'ServiceAppointment' ? 'Name' : 'Subject';
                if( (this.defaultLookupId != null  && this.defaultLookupId != '' ) && !this.selectedRecordId){
                    
                    let displayFieldsQuery = '';
                    for(let i=0; i<=this.uiDisplayFields.length; i++) {
                        displayFieldsQuery += this.uiDisplayFields[i] + ' ';
                        if(i != this.uiDisplayFields.length-1) {
                            displayFieldsQuery +=', ';
                        }
                    }
                    
                    fetchDefaultRecord({ 'recordId': this.defaultLookupId , 'sObjectApiName' : this.sObjectApiName, 'displayFields': displayFieldsQuery,  'useSharing' : this.useSharing, 'additionalFilters' : this.customFilters })
                    .then((result) => {
                        if(result != null){
                            console.log('result fetchDefaultRecord is: ' + JSON.stringify(result) );
                            this.selectedRecord = result;
                            this.selectedRecordId = result.Id;
                            
                            let identifierField = '';
                            for(let x=0; x<=this.uiDisplayFields.length ; x++) {
                                identifierField += this.selectedRecord[this.uiDisplayFields[x]];
                                if(x== this.uiDisplayFields.length-1) {
                                    identifierField += this.displayFieldsSeparator;
                                }
                            }
                            this.selectedRecord.displayFormat = identifierField
                            
                            this.handleSelectRecordHelper(); // helper function to show/hide lookup result container on UI
                        }
                    })
                    .catch((error) => {
                        console.error(DEBUG_PREFIX + 'exception! \n Error is: ' + error.message);
                        this.error = error;
                        this.selectedRecord = {};
                    });
                }
            }
        } catch(e) {
            console.log(e.message);
        }
        
   }

    @wire(
        fetchLookupData, { searchKey: '$searchKey' , sObjectApiName : '$sObjectApiName', 'displayFields' : '$uiDisplayFieldsString', 'useSharing' :  '$useSharing', additionalFilters : '$customFilters'  }
    )
    searchResult(value) {
        console.log('search result value is : ' + JSON.stringify(value) );
        try {
            const { data, error } = value; // destructure the provisioned value
            this.isSearchLoading = false;
            if (data) {
                this.hasRecords = data.length == 0 ? false : true;
                let tempArray = [];
                for(let i = 0; i < data.length; i++) {
                    let displayFormat = '';
                    for(let x=0; x < this.uiDisplayFields.length; x++ ) {
                        displayFormat += data[i][this.uiDisplayFields[x]];
                        if(x != this.uiDisplayFields.length-1 ) {
                            displayFormat+= this.displayFieldsSeparator;
                        }
                    }
                    let tempObj = Object.assign({}, data[i]);
                    tempObj.displayFormat = displayFormat;
                    tempArray.push(tempObj);
                }
                console.log('this.lstResult is : ' + tempArray) ;
                this.lstResult = [...tempArray];
            }
            else if (error) {
                console.error('(searchResult error---> ' + JSON.stringify(error));
            }
        } catch(e) {
            console.error('searchResult exception: ' + e.message);
        }
    };
        
    // update searchKey property on input field change  
    handleKeyChange(event) {
        try {
            // Debouncing this method: Do not update the reactive property as long as this function is
            // being called within a delay of DELAY. This is to avoid a very large number of Apex method calls.
            this.isSearchLoading = true;
            window.clearTimeout(this.delayTimeout);
            const searchKey = event.target.value;
            this.delayTimeout = setTimeout(() => {
                this.searchKey = searchKey;
            }, DELAY);

            console.log('this.searchKey is : ' + this.searchKey);
        } catch(e) {
            console.log(e.message);
        }
    }
    // method to toggle lookup result section on UI 
    toggleResult(event){
        const lookupInputContainer = this.template.querySelector('.lookupInputContainer');
        console.log('toggleResult lookupInputContainer is : ' + JSON.stringify(lookupInputContainer) );
        const clsList = lookupInputContainer.classList;
        console.log('toggleResult clsList is : ' + JSON.stringify(clsList) );
        const whichEvent = event.target.getAttribute('data-source');
        console.log('toggleResult whichEvent is : ' + JSON.stringify(whichEvent) );
        switch(whichEvent) {
            case 'searchInputField':
                clsList.add('slds-is-open');
                break;
            case 'lookupContainer':
                clsList.remove('slds-is-open');    
            break;                    
        }
    }
    // method to clear selected lookup record  
    handleRemove(){
        this.searchKey = '';    
        this.selectedRecord = {};
        this.lookupUpdatehandler({}); // update value on parent component as well from helper function 
        
        // remove selected pill and display input field again 
        const searchBoxWrapper = this.template.querySelector('.searchBoxWrapper');
            searchBoxWrapper.classList.remove('slds-hide');
            searchBoxWrapper.classList.add('slds-show');
            const pillDiv = this.template.querySelector('.pillDiv');
            pillDiv.classList.remove('slds-show');
            pillDiv.classList.add('slds-hide');
    }
    // method to update selected record from search result 
    handleSelectedRecord(event){   
        try {
            var objId = event.target.getAttribute('data-recid'); // get selected record Id 
            this.selectedRecord = this.lstResult.find(data => data.Id === objId); // find selected record from list 
            this.lookupUpdatehandler(this.selectedRecord); // update value on parent component as well from helper function 
            this.handleSelectRecordHelper(); // helper function to show/hide lookup result container on UI
        } catch(e) {
            console.log('handleSelectedRecord exception: ' + e.message);
        }
    }
    /*COMMON HELPER METHOD STARTED*/
    handleSelectRecordHelper(){
        try {
            // console.log('result fetchDefaultRecord is: ' + JSON.stringify(result) );
            this.template.querySelector('.lookupInputContainer').classList.remove('slds-is-open');
            const searchBoxWrapper = this.template.querySelector('.searchBoxWrapper');
            searchBoxWrapper.classList.remove('slds-show');
            searchBoxWrapper.classList.add('slds-hide');
            const pillDiv = this.template.querySelector('.pillDiv');
            pillDiv.classList.remove('slds-hide');
            pillDiv.classList.add('slds-show');  
        } catch(e) {
            console.log('handleSelectRecordHelper exception: ' + e.message);
        }
    }
    // send selected lookup record to parent component using custom event
    lookupUpdatehandler(selectedRecord){
        try {
            this.selectedRecordId = selectedRecord ? selectedRecord.Id : null;
            const oEvent = new CustomEvent(
                'lookupupdate', {
                    'detail': {
                        id: this.idComponent,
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