/**
 * Created by mmarinelli on 13/10/2020.
 */

({
    confermaRep : function(component){
        var helper = this;
        var recordId = component.get("v.recordId");
        var getAction = component.get('c.saveCase');
        //component.set("v.bConferma",true);
        getAction.setParams({recordId:recordId});
        getAction.setCallback(component, function (result) {
            var state = result.getState();
            if (component.isValid() && state === "SUCCESS") {
                component.set("v.bConferma",true);
                component.set("v.numResult",result.getReturnValue());
            }
            else if (state === "ERROR") {
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].pageErrors[0].message) {}
                }
                else {
                    console.log("Unknown error");
                }
            }
            else {
                console.log("Operation Incomplete");
            }

        });
        $A.enqueueAction(getAction);
    }

});