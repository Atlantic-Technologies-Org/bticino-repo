/**
 * Created by lsenesi on 2/25/2019.
 */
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

    retrieveMacrocategoria: function (component) {
        var helper = this;
        var isAvailable = component.get('c.isMacrocategoriaAvailable');

        isAvailable.setParams({
        	'accId': component.get('v.recordId')
        });

        isAvailable.setCallback(component, function (result) {
            var state = result.getState();

            if (component.isValid() && state === "SUCCESS") {
                var macroCategoria = result.getReturnValue();
                console.log('MACROCATEGORIA: ' + macroCategoria);
                component.set("v.bCheckMacrocategoria", macroCategoria);
            } else if (state === "ERROR") {
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                        console.log("Error during bCheckMacrocategoria: " + errors[0].message);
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

        $A.enqueueAction(isAvailable);
    },

    retrieveCodici: function (component) {
        var helper = this;
        var listCodici = component.get('c.retrieveListCodiceEsic');

        listCodici.setParams({
        	'accId': component.get('v.recordId')
        });

        listCodici.setCallback(component, function (result) {
            var state = result.getState();

            if (component.isValid() && state === "SUCCESS") {
                var codiciEsic = result.getReturnValue();
                console.log('CODICIESIC: ' + codiciEsic);
                component.set("v.codiciEsic", codiciEsic);
            } else if (state === "ERROR") {
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                        console.log("Error during codiciEsic: " + errors[0].message);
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

        $A.enqueueAction(listCodici);
    },

    retrieveListCodiciScaduto: function (component) {
        var helper = this;
        var codici = component.get('c.listCodici');

        codici.setParams({
        	'accId': component.get('v.recordId')
        });

        codici.setCallback(component, function (result) {
            var state = result.getState();

            if (component.isValid() && state === "SUCCESS") {
                var codiciEsicWrapper = result.getReturnValue();
                console.log('CODICIESICWRAPPER: ' + codiciEsicWrapper);
                component.set("v.listCodiciWrapper", codiciEsicWrapper);
                codiciEsicWrapper.forEach(function(elem, index){
                    console.log('ELEMENT ' + index + ' = CODICE: ' + elem.codice + ' SCADUTO:' + elem.scaduto);
                })
            } else if (state === "ERROR") {
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                        console.log("Error during codiciEsicWrapper: " + errors[0].message);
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

        $A.enqueueAction(codici);
    }
})