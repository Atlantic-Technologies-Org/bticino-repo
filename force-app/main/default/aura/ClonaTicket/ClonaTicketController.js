/**
 * Created by dgagliardi on 03/12/2020.
 */

({
    doInit : function(component, event, helper){
        var recordId = component.get('v.recordId');
        var action = component.get("c.clonaTicketStd");
        action.setParams({
            recordId:recordId
        });
        action.setCallback(this, function(a) {
            var state = a.getState();
            console.log("STATE::"+state);
            if (state === "SUCCESS") {

                var recId = a.getReturnValue();
                window.open('/'+ recId, '_self');

            }
            else if (state === "ERROR") {
                var errors = a.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " +
                                 errors[0].message);
                        component.set('v.errMsg', errors[0].message);
                    }
                }
            }
            else {
                console.log("BO");
            }
        });
        $A.enqueueAction(action);
    }
});