/**
 * Created by Mattia on 15/03/2021.
 */

({
    setUltimaTrat : function(component,event,helper){
        var action = component.get("c.setUltimaTrattativa");
        action.setParams({
            "recordId": component.get("v.recordId")
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if(state === "SUCCESS") {
                var showError = false
                var message = response.getReturnValue();

                if(message != '' && message != null && message != undefined){
                    component.set('v.message',message);
                    component.set('v.type','error');
                    component.set('v.title','Errore');
                    var spinnerDiv = component.find('spinnerDiv');
                    $A.util.addClass(spinnerDiv,'slds-hide');
                    var messageDiv = component.find('messageDiv');
                    $A.util.removeClass(messageDiv,'slds-hide');
                }else{

                    window.location.reload();
                }

            }else{
                var errors = response.getError();
                if(errors) {
                    console.log('error ' + JSON.stringify(errors));
                    component.set('v.message',JSON.stringify(errors));
                    component.set('v.type','error');
                    component.set('v.title','Errore');
                    var spinnerDiv = component.find('spinnerDiv');
                    $A.util.addClass(spinnerDiv,'slds-hide');
                    var messageDiv = component.find('messageDiv');
                    $A.util.removeClass(messageDiv,'slds-hide');
                }
            }
        });
        $A.enqueueAction(action);
    }
});