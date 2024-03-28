/**
 * Created by Mattia on 16/12/2020.
 */

({
    doInit : function(component, event, helper) {
        helper.visualizeComponent(component, event, helper);
    },

    goToTrattativeITA: function(component, event, helper) {
        console.log('ItemsToApprovePreviewCmp goToTrattativeITA');
        var evt = $A.get("e.force:navigateToComponent");
        evt.setParams({
            componentDef : "c:PuntiVenditaOpportunity",
            componentAttributes: {
                recordId : component.get("v.recordId"),
                completeVisualization : 'true'
            }
        });
        evt.fire();

    },
});