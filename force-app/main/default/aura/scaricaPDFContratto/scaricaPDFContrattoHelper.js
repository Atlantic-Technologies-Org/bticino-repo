/**
 * Created by Gabriele Vitanza on 20/11/2020.
 */

({
    manageCallExceptions : function(component, event, helper, state, response) {
        if (state === "INCOMPLETE") {
            // show the Toast Message
            let toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({title: 'Incomplete', message: 'Error Incomplete', type: 'warning'});
            toastEvent.fire();
        }
        else if (state === "ERROR") {
            let errors = response.getError();
            if (errors) {
                console.error("[HLPR] Error: " + JSON.stringify(errors));
                var errorMessage = '';
                for(let i=0; i<errors.length; i++) {
                    if (errors[i] && errors[i].message) {
                        errorMessage += '\n• ' + errors[i].message;
                    }
                }
                // show the Toast Message
                let toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({title: 'Error', mode: 'sticky', message: errorMessage, type: 'error'});
                toastEvent.fire();
            }
            else {
                console.error("Unknown error");
            }
        }
    }

});