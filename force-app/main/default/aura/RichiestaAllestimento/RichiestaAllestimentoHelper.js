({
    showToastInfo: function (component, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Info",
            "type": "info",
            "message": message,
            "duration": 10000
        });
        toastEvent.fire();
    },
    showToastSuccess: function (component, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Success",
            "type": "success",
            "message": message,
            "duration": 10000
        });
        toastEvent.fire();
    },
    showToastWarning: function (component, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Warning",
            "type": "warning",
            "message": message,
            "duration": 10000
        });
        toastEvent.fire();
    },
    showToastError: function (component, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Error",
            "type": "error",
            "message": message,
            "duration": 10000
        });
        toastEvent.fire();
    },
    goToObject: function (component, id) {
        var objId = id;
        console.log("Object Id: " + objId);
        var context = component.get("v.UserContext");
        if (context != undefined) {
            if (context == 'Theme4t' || context == 'Theme4d') {
                console.log('VF in S1 or LEX');
                sforce.one.navigateToSObject(objId);
            } else {
                console.log('VF in Classic');
                window.location.assign('/' + objId);
            }
        } else {
            console.log('standalone Lightning Component');
            var event = $A.get("e.force:navigateToSObject");
            event.setParams({
                "recordId": objId
            });
            event.fire();
        }
    },
    getRichiestaAllestimento: function (component) {
        var helper = this;
        var getRichiestaAllestimento = component.get("c.getRichiestaAllestimento");
        getRichiestaAllestimento.setParams({
            "richiestaAllestimentoId" : component.get("v.recordId")
        });
        getRichiestaAllestimento.setCallback(component, function (a) {
            var state = a.getState();
            if (component.isValid() && state === "SUCCESS") {
                console.log('[RichiestAllestimentoHelper][getRichiestaAllestimento] richiestaAllestimento: ' + JSON.stringify(a.getReturnValue()));
                var richiestaAllestimento = a.getReturnValue();
                component.set("v.richiestaAllestimento", richiestaAllestimento);
                console.log('[RichiestAllestimentoHelper][getRichiestaAllestimento] Allestimenti: ' + JSON.stringify(richiestaAllestimento.AllestimentiPuntoVendita__r));
                if(richiestaAllestimento.AllestimentiPuntoVendita__r != null && richiestaAllestimento.AllestimentiPuntoVendita__r.length > 0){
                    console.log('[RichiestAllestimentoHelper][getRichiestaAllestimento] Setting Allestimenti');
                	component.set("v.allestimenti", richiestaAllestimento.AllestimentiPuntoVendita__r);
                }
            } else if (state === "ERROR") {
                var errors = a.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                        console.log("Error during getRichiestaAllestimento: " + errors[0].message);
                    }
                } else {
                    helper.showToastError(component, "An unknown error has occurred");
                    console.log("Unknown error");
                }
            } else {
                helper.showToastError(component, "The operation was not completed");
                console.log("Operation Incomplete");
            }
        });
        $A.enqueueAction(getRichiestaAllestimento);
    },
    setPuntiVendita: function (component) {
        var helper = this;
        var getPuntiVendita = component.get("c.getPuntiVendita");
        getPuntiVendita.setParams({
            'recordId' : component.get("v.recordId"),
        });
        getPuntiVendita.setCallback(component, function (a) {
            var state = a.getState();
            if (component.isValid() && state === "SUCCESS") {
                console.log('[RichiestAllestimentoHelper][setPuntiVendita] puntiVendita: ' + JSON.stringify(a.getReturnValue()));
                var puntiVendita = a.getReturnValue();
                var richiestaAllestimento = component.get("v.richiestaAllestimento");
                component.set("v.puntiVendita", puntiVendita);
                if(puntiVendita.length > 0 && component.get("v.recordId").startsWith("001")){
                    richiestaAllestimento.Z_PuntoVendita__c = puntiVendita[0].Id;
                    richiestaAllestimento.Z_Account__c = component.get("v.recordId");
                	component.set("v.richiestaAllestimento", richiestaAllestimento);
                } else {
                    helper.getRichiestaAllestimento(component);
                }
            } else if (state === "ERROR") {
                var errors = a.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                        console.log("[RichiestAllestimentoHelper][setPuntiVendita] Error during getPuntiVendita: " + errors[0].message);
                    }
                } else {
                    helper.showToastError(component, "An unknown error has occurred");
                    console.log("[RichiestAllestimentoHelper][setPuntiVendita] Unknown error");
                }
            } else {
                helper.showToastError(component, "The operation was not completed");
                console.log("[RichiestAllestimentoHelper][setPuntiVendita] Operation Incomplete");
            }
        });
        $A.enqueueAction(getPuntiVendita);
    },
    saveRichiestaAllestimento: function (component, callback) {
        console.log("[RichiestAllestimentoHelper][setPuntiVendita] isRichiestaChanged: " + component.get("v.isRichiestaChanged"));
        if(component.get("v.isRichiestaChanged")){
            var helper = this;
            var saveRichiestaAllestimento = component.get("c.saveRichiestaAllestimento");
            saveRichiestaAllestimento.setParams({
                'richiestaAllestimento' : component.get("v.richiestaAllestimento")
            });
            saveRichiestaAllestimento.setCallback(component, function (a) {
                var state = a.getState();
                if (component.isValid() && state === "SUCCESS") {
                    console.log('[RichiestAllestimentoHelper][setPuntiVendita] richiestaAllestimento: ' + JSON.stringify(a.getReturnValue()));
                    component.set("v.isRichiestaChanged", false);
                    var richiestaAllestimento = a.getReturnValue();
                    component.set("v.richiestaAllestimento", richiestaAllestimento);
                    helper.showToastSuccess(component, "Richiesta di allestimento salvata");
                    if(callback)
                        callback();
                } else if (state === "ERROR") {
                    var errors = a.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            helper.showToastError(component, errors[0].message);
                            console.log("[RichiestAllestimentoHelper][setPuntiVendita] Error during saveRichiestaAllestimento: " + errors[0].message);
                        }
                    } else {
                        helper.showToastError(component, "An unknown error has occurred");
                        console.log("[RichiestAllestimentoHelper][setPuntiVendita] Unknown error");
                    }
                } else {
                    helper.showToastError(component, "The operation was not completed");
                    console.log("[RichiestAllestimentoHelper][setPuntiVendita] Operation Incomplete");
                }
            });
            $A.enqueueAction(saveRichiestaAllestimento);
        } else if(callback)
        	callback();
    },
    setTodayDate: function(cmp){
        var today = new Date();
        var monthDigit = today.getMonth() + 1;
        var dateDigit = today.getDate();
        if (monthDigit <= 9) {
            monthDigit = '0' + monthDigit;
        }
        if (dateDigit <= 9) {
            dateDigit = '0' + dateDigit;
        }
    	var richiestaAllestimento = cmp.get("v.richiestaAllestimento");
        richiestaAllestimento.Z_DataRichiesta__c = today.getFullYear() + "-" + monthDigit + "-" + dateDigit;
        console.log('[RichiestaAllestimentoHelper.js][setTodayDate] richiestaAllestimento: ' + JSON.stringify(richiestaAllestimento));
        cmp.set('v.richiestaAllestimento', richiestaAllestimento);
	},
    createAllestimento: function(cmp, allestimento){
    	$A.createComponent(
            "c:NewAllestimento",
            {
                "aura:id" : "newAllestimentoCmp",
                "allestimenti" : cmp.getReference("v.allestimenti"),
                "disableSave" : cmp.getReference("v.disableSave"),
                "richiestaId" : cmp.get("v.richiestaAllestimento").Id,
                "closeModal" : cmp.getReference("c.closeNewAllestimento"),
                "closeModalAndOpenNew" : cmp.getReference("c.closeAndOpenNewAllestimento"),
                "allestimento" : allestimento || {'sobjectType':'Z_AllestimentoPV__c', 'Z_TipologiaAllestimento__c':null}
            },
            function(NewAllestimento, status, errorMessage){
                //Add the new button to the body array
                if (status === "SUCCESS") {
                    var body = cmp.get("v.modalBody");
                    body = NewAllestimento ;
                    cmp.set("v.modalBody", body);
                }
                else if (status === "INCOMPLETE") {
                    console.log("No response from server or client is offline.")
                    // Show offline error
                }
                else if (status === "ERROR") {
                    console.log("Error: " + errorMessage);
                    // Show error message
                }
            }
        );
	},
    clearAllestimento: function(cmp, openNew){
        console.log("[RichiestaAllestimentoHelper.js][clearAllestimento] openNew: " + openNew);
        cmp.find("newAllestimentoCmp").destroy();
        if(openNew)
            this.createAllestimento(cmp);
            
    }
})