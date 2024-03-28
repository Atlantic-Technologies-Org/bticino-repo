({
    initMethod : function(component, event, helper) {
        helper.preliminaryChecks(component);
        //console.log("NewAccordoPannelloCartello Component Initializated!");
    },

    closeTheAction : function(component, event, helper) {
        helper.closeAction(component);
    },

    approvalAction : function(component, event, helper) {
        helper.showSpinner(component);
        var action = component.get("c.approvalFromApex");
        action.setParams({
            "reqId" : component.get("v.recordId")
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            //console.log("changeOwner Action Callback Status: " + state);

            if (state === "SUCCESS") {
                //console.log("Account Id Returned: " + response.getReturnValue());
                var newRecordId = response.getReturnValue();
                helper.showToast(component, "success", $A.get("$Label.c.DispApprovalSuccessTitle"), $A.get("$Label.c.DispApprovalSuccessBody"), "sticky");
                helper.refreshRichiesta(component, newRecordId);
            } else {
                var errors = response.getError();
                console.log("Retrieving Failed with state: " + state + "\nerrorMessage: " + errors[0].message);
                console.log(JSON.stringify(errors));
                component.set("v.errorMessage", errors[0].message);
                component.set("v.showQuestion", false);
                component.set("v.showErrorMessage", true);
                helper.hideSpinner(component);
            }
        });
        $A.enqueueAction(action);
    }
});