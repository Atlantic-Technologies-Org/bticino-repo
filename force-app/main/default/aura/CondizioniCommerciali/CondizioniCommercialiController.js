/**
 * Created by MRicotta on 18/12/2020.
 */

({
    doInit : function(component, event, helper) {
        helper.visualizeComponent(component, event, helper);
    },

    goToAllInfo: function(component, event, helper) {
        console.log('ItemsToApprovePreviewCmp goToTrattativeITA');
        var evt = $A.get("e.force:navigateToComponent");
        evt.setParams({
            componentDef : "c:CondizioniCommerciali",
            componentAttributes: {
                recordId : component.get("v.recordId"),
                completeVisualization : 'true'
            }
        });
        evt.fire();

    },
    goToOpty : function(component, event, helper) {
        console.log('ItemsToApprovePreviewCmp goToTrattativeITA');
        var sObjectEvent = $A.get("e.force:navigateToSObject");
        sObjectEvent.setParams({
            "recordId": component.get("v.recordId")
        })
        sObjectEvent.fire();

    },
});