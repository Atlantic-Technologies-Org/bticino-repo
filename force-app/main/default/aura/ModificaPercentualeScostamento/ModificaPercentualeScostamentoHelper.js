/**
 * Created by Mattia on 23/11/2020.
 */

({
    visualizeComponent : function(component, event, helper){
        console.log('test');
        var action = component.get("c.verifyTrattativa");
        action.setParams({"recordId": component.get("v.recordId")});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if(state === "SUCCESS") {
                var wrTrat = response.getReturnValue();
                var renderizeCard = false;
                if(wrTrat.visible==true && wrTrat.isTrattativa==true && wrTrat.validApprovalProcess == true){
                    component.set('v.renderizeCard',true);
                    component.set('v.trattativa', wrTrat.tratt);
                }else{
                    component.set('v.renderizeCard',false);
                }
            }else{
                var errors = response.getError();
                if(errors) {
                  console.log('error ' + JSON.stringify(errors));
                }
            }
        });
        $A.enqueueAction(action);
    },

    saveScostamento : function(component, event, helper){
        console.log('test');
        var action = component.get("c.saveTrattiva");
        action.setParams({"trat": component.get("v.trattativa")});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if(state === "SUCCESS") {
                var storeResponse = response.getReturnValue();
                this.showToast(component, event, helper, storeResponse, 'Scostamento salvato', 'success');
            }else{
                var errors = response.getError();
                if(errors) {
                    this.showToast(component, event, helper, 'Errore!', JSON.stringify(errors), 'error');
                    console.log('error ' + JSON.stringify(errors));
                }
            }
        });
        $A.enqueueAction(action);
    },
    showToast : function(component, event, helper, messageTitle, message, type ) {

        var toastEvent = $A.get("e.force:showToast");
    	toastEvent.setParams({
    		"title": messageTitle,
    		"message": message,
    		"type" : type
    	});
    	toastEvent.fire();
    }
});