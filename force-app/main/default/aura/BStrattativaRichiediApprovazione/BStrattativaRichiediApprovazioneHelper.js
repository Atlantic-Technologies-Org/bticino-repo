({
    showToastInfo: function (component, message) {
        var helper = this;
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
        var helper = this;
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
        var helper = this;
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
        var helper = this;
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Error",
            "type": "error",
            "message": message,
            "duration": 10000
        });
        toastEvent.fire();
    },
	loadComponent: function (component) {
        console.log('MIRKO START loadComponent');
        var getProdottiDisattivatiAction = component.get('c.getTrattativa');
		var helper = this;
		var idParameter = component.get("v.recordId");
		getProdottiDisattivatiAction.setParams({parameterId:idParameter});
        
        getProdottiDisattivatiAction.setCallback(component, function (result) {
            var state = result.getState();
            console.log('MIRKO loadComponent state::'+state+' - component.isValid()::'+component.isValid());
            if (component.isValid() && state === "SUCCESS") {
                var getTratt = result.getReturnValue();
                component.set("v.trattativa",getTratt);
                console.log('MIRKO loadComponent getTratt.ProdottiDisabilitati__c::'+getTratt.ProdottiDisabilitati__c);
                if(getTratt.ProdottiDisabilitati__c != 0){
                    component.set("v.pageNumber", -1);
                }
                else{
                    console.log('MIRKO loadComponent START helper.approve');
                    helper.approve(component);
                    console.log('MIRKO loadComponent END helper.approve');
                }
                
            } else if (state === "ERROR") {
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                        console.log("Error during getTrattativa: " + errors[0].message);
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

        $A.enqueueAction(getProdottiDisattivatiAction);
        console.log('MIRKO END loadComponent');
	},
    approve: function(component){
        console.log('MIRKO approve START');
        var approvaAction = component.get('c.approva');
		var helper = this;
		var idParameter = component.get("v.trattativa");
		approvaAction.setParams({tratt:idParameter});
        approvaAction.setCallback(component, function (result) {
            var state = result.getState();
            console.log('MIRKO approve state::'+state+' - component.isValid()::'+component.isValid());
            if (component.isValid() && state === "SUCCESS") {
                var sError = result.getReturnValue();
                component.set("v.errMsg",sError);
                console.log('##mirko::sError::'+sError);                
                if(sError != ''){
                    component.set("v.pageNumber", -1);
                }
                
                else{
                    console.log('##mirko::else::');
                    $A.get('e.force:refreshView').fire();
                    var dismissActionPanel = $A.get("e.force:closeQuickAction");
                    dismissActionPanel.fire();
                    console.log('##mirko::else::fine');
                }
                
                
            } else if (state === "ERROR") {
                var errors = result.getError();
                console.log("Error during approva: " + errors);
                console.log("Error during approva: " + JSON.stringify(errors));
                console.log("ERRORMESSAGE::"+errors[0].pageErrors[0].message);
                component.set("v.pageNumber", -1);
                component.set("v.errMsg",errors[0].pageErrors[0].message);
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                        console.log("Error during approva: " + errors[0].message);
                    }
                } 
                else {
                    helper.showToastError(component, "An unknown error has occurred");
                    console.log("Unknown error");
                }
            } 
            else {
                helper.showToastError(component, "The operation was not completed");
                console.log("Operation Incomplete");
            }
        });

        $A.enqueueAction(approvaAction);        
    }
})