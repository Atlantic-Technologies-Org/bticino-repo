/**
 * Created by Mattia on 02/12/2021.
 */

({
    checkTratt : function(component, event, helper) {
        console.log('test');
        var action = component.get('c.checkExistTrattativa');
        var recordId = component.get('v.recordId');
        console.log('test');
        action.setParams({
            'recId'   : recordId
        });
console.log('test');
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {

                var storeResponse = response.getReturnValue();
                component.set('v.showMessage',storeResponse);

            } else if (state === "INCOMPLETE") {
                // do something
            } else if (state === "ERROR") {
                let errors = response.getError();
                let message = 'Unknown error'; // Default error message
                // Retrieve the error message sent by the server
                if(errors && Array.isArray(errors) && errors.length > 0)
                    message = errors[0].message;

                console.error(message);
            }
        });
        $A.enqueueAction(action);
    }
});