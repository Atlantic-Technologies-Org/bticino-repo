/**
 * Created by Mattia on 19/02/2021.
 */

({
    setProduct : function(component, event, helper){
        var action = component.get('c.getProductGerarchia');

        action.setCallback(this, function(response) {
        var state = response.getState();
        if (state === "SUCCESS") {
            var storeResponse = response.getReturnValue();
            var wrString = JSON.stringify(storeResponse);
            wrString = wrString.replaceAll('children','_children');
            var wrClass = JSON.parse(wrString);
            wrClass.sort((a, b) => (a.nameProduct > b.nameProduct) ? 1 : -1);
            component.set('v.gridData', wrClass);

        } else if (state === "INCOMPLETE") {
            // do something
        } else if (state === "ERROR") {
            let errors = response.getError();
            let message = 'Unknown error'; // Default error message
            // Retrieve the error message sent by the server
            if(errors && Array.isArray(errors) && errors.length > 0)
                message = errors[0].message;



            // 'error', 'warning', 'success', or 'info'.

            console.error(message);
            //$A.get("e.force:closeQuickAction").fire();
        }
        });
        $A.enqueueAction(action);
    }
});