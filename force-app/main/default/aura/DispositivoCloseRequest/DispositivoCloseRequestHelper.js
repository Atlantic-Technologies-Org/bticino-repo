({
    preliminaryChecks : function(component) {
        var action = component.get("c.isActionAllowed");
        action.setParams({
            "reqId" : component.get("v.recordId")
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            //console.log("Preliminary Action Callback Status: " + state);

            if (state === "SUCCESS") {
                component.set("v.showQuestion", true);
            } else {
                var errors = response.getError();
                console.log("Retrieving Failed with state: " + state + "\nerrorMessage: " + errors[0].message);
                console.log(JSON.stringify(errors));
                component.set("v.errorMessage", errors[0].message);
                component.set("v.showErrorMessage", true);
            }
            this.hideSpinner(component);
        });
        $A.enqueueAction(action);
    },

    refreshRichiesta : function(component, newRecordId) {
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": JSON.parse(JSON.stringify(newRecordId)),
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