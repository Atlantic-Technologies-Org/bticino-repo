/**
 * Created by mmarinelli on 11/12/2020.
 */

({
    doInit : function(component, event, helper) {
        var evt = $A.get("e.force:navigateToComponent");
        evt.setParams({
            componentDef : "c:ContractCreation",
            componentAttributes: {
                recordId : component.get("v.recordId")
            },
            isredirect: "true"
        });
        evt.fire();
    }
});