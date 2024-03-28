({
    checkIfMobile : function(component) {
        var mobileDevice = $A.get("$Browser.isPhone");
        component.set("v.isMobile", mobileDevice);
        console.log("IsMobile --> " + component.get("v.isMobile"));
    },

    getLabels : function(component) {
        var action = component.get("c.getFieldLabels");
        action.setCallback(this, function(response) {
            var state = response.getState();
            //console.log("getLabels Action Callback Status: " + state);
            if (state === "SUCCESS") {
                //console.log("LabelsMap Returned:\n" + JSON.stringify(response.getReturnValue()));
                component.set("v.labels", response.getReturnValue());
            } else {
                var errors = response.getError();
                console.log("Retrieving Failed with state: " + state + "\nerrorMessage: " + errors[0].message);
                console.log(JSON.stringify(errors));
            }
        });
        $A.enqueueAction(action);
    },

    getAvailableRTs : function(component) {
        var action = component.get('c.getAvailablesRecordTypes');
        action.setCallback(this, function(response) {
            var state = response.getState();
            //console.log("getAvailableRTs Action Callback Status: " + state);
            if (state === "SUCCESS") {
                //console.log("Serialized Available RTs Returned:\n" + response.getReturnValue());
                var rtList = JSON.parse(response.getReturnValue());
                //console.log("Available RTs Returned:\n" + JSON.stringify(rtList));
                component.set("v.availableRTs", rtList);
            } else {
                var errors = response.getError();
                console.log("Retrieving Failed with state: " + state + "\nerrorMessage: " + errors[0].message);
                console.log(JSON.stringify(errors));
            }
        });
        $A.enqueueAction(action);
    },

    preliminaryChecks : function(component) {
        var action = component.get("c.isActionAllowed");
        action.setParams({
            "projectId" : component.get("v.recordId")
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            //console.log("Preliminary Action Callback Status: " + state);

            if (state === "SUCCESS") {
                //console.log("Serialized DefaultObject Returned:\n" + response.getReturnValue());
                var defaultObj = JSON.parse(response.getReturnValue());
                this.setDefaultValues(component, defaultObj);
                component.set("v.showForm", true);
                this.hideSpinner(component);
            } else {
                var errors = response.getError();
                console.log("Retrieving Failed with state: " + state + "\nerrorMessage: " + errors[0].message);
                console.log(JSON.stringify(errors));
                component.set("v.errorMessage", errors[0].message);
                component.set("v.showErrorMessage", true);
                this.hideSpinner(component);
            }
        });
        $A.enqueueAction(action);
    },

    setDefaultValues : function(component, defObj) {
        //console.log("DefaultObject:\n" + JSON.stringify(defObj));
        var allestimReq = component.get("v.allestimentoReq");
        allestimReq.OwnerId = defObj.ownerId;
        allestimReq.Progetto__c = defObj.projectId;
        allestimReq.Accordo_Immobiliare__c = defObj.accordoImmobId;
        allestimReq.Z_Account__c = defObj.accountId;
        allestimReq.Nazione__c = defObj.nazioneSpediz;
        allestimReq.Versione__c = defObj.version;
        allestimReq.Z_Stato__c = defObj.status;
        allestimReq.Priorita__c = defObj.priorita;
        component.set("v.defaultValuesObj", defObj);
        component.set("v.allestimentoReq", allestimReq);

        console.log("Richiesta Allestimento with Defaults:\n" + JSON.stringify(component.get("v.allestimentoReq")));
    },

    isValidSection : function(component, currSection) {
        var inputId = "inputSection" + currSection;
        var picklistId = "picklistSection" + currSection;
        var uiInputId = "uiValueSection" + currSection;
        var isInputValid = true;
        var isPicklistValid = true;
        var isUiInputValid = true;

        //Validate Input Fields
        var inputList = component.find(inputId);
        if (inputList && inputList.length > 1) {
            inputList.forEach(function(element) {
                element.reportValidity();
                isInputValid = isInputValid && element.checkValidity();
            });
        } else if (inputList) {
            inputList.reportValidity();
            isInputValid = isInputValid && inputList.checkValidity();
        }
        //console.log("isValidValue after Input Fields --> " + isInputValid);

        //Validate Picklist Components
        var picklistList = component.find(picklistId);
        if (picklistList && picklistList.length > 1) {
            for (let index=0; index < picklistList.length; index++) {
                console.log("Element #" + index + ":\n" + picklistList[index]);
                isPicklistValid = picklistList[index].validateFields() && isPicklistValid;
            }
        } else if (picklistList) {
            isPicklistValid = picklistList.validateFields() && isPicklistValid;
        }
        //console.log("isValidValue after Picklist Components --> " + isPicklistValid);

        //Validate ui:input Components
        var helper = this;
        var uiInputList = component.find(uiInputId);
        if (uiInputList && uiInputList.length > 1) {
            uiInputList.forEach(function(element) {
                isUiInputValid = helper.checkUiFieldValidity(element) && isUiInputValid;
            });
        } else if (uiInputList) {
            isUiInputValid = this.checkUiFieldValidity(uiInputList) && isUiInputValid;
        }
        //console.log("isValidValue after ui:input Fields Components --> " + isUiInputValid);

        return isInputValid && isPicklistValid && isUiInputValid;
    },

    checkUiFieldValidity : function(inputField) {
        var isFieldRequired = inputField.get("v.required");
        var fieldValue = inputField.get("v.value");
        if (isFieldRequired && !fieldValue) {
            inputField.set("v.errors", [{message: $A.get("$Label.c.Error_RequiredField")}]);
            return false;
        } else {
            inputField.set("v.errors", null);
            return true;
        }
    },

    saveRecord : function(component) {
        this.showSpinner(component);
        var action = component.get("c.saveNewAccordo");
        action.setParams({
            "serializedAccordo" : JSON.stringify(component.get("v.allestimentoReq"))
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            //console.log("saveRecord Action Callback Status: " + state);

            if (state === "SUCCESS") {
                //console.log("NewAccordo Id Returned: " + response.getReturnValue());
                var newRecordId = response.getReturnValue();
                this.showToast(component, "success", $A.get("$Label.c.NewRequestCreatedTitle"), $A.get("$Label.c.NewRequestCreatedBody"), "sticky");
                this.goToNewAccordo(component, newRecordId);
            } else {
                var errors = response.getError();
                console.log("Retrieving Failed with state: " + state + "\nerrorMessage: " + errors[0].message);
                console.log(JSON.stringify(errors));
                component.set("v.errorMessage", errors[0].message);
                component.set("v.showForm", false);
                component.set("v.showErrorMessage", true);
                this.hideSpinner(component);
            }
        });
        $A.enqueueAction(action);
    },

    goToNewAccordo : function(component, newRecordId) {
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": newRecordId,
            "slideDevName": "detail"
        });
        navEvt.fire();
    },

    showSpinner : function(component) {
        component.set("v.isSpinner", true);
    },

    hideSpinner : function(component) {
        component.set("v.isSpinner", false);
    },

    closeAction : function(component) {
        var dismissActionPanel = $A.get("e.force:closeQuickAction");
        dismissActionPanel.fire();
    },

    showToast : function(component, variant, header, message, mode) {
        //console.log("Notifying the User with a Toast!\nVariant: " + variant + "\nTitle:" + header + "\nMessage: " + message + "\nMode: " + mode);
        component.find("notifyCmp").showToast({
            "variant" : variant,
            "title": header,
            "message": message,
            "mode": mode
        });
    }
});