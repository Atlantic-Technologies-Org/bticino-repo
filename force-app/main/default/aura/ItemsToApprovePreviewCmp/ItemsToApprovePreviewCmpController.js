({
    doInit : function(component, event, helper) {
        //console.log('ItemsToApprovePreviewCmp doInit');
        helper.loadItemsToApproveList(component, event, helper);
    },

    goToTrattativeITA: function(component, event, helper) {
        console.log('ItemsToApprovePreviewCmp goToTrattativeITA');
        var evt = $A.get("e.force:navigateToComponent");
        evt.setParams({
            componentDef : "c:ItemsToApproveCmp"
            /*componentAttributes: {
                itaWrapperTrattativeList : component.get("v.itaWrapperTrattativeList")
            }*/
        });
        evt.fire();

    },

    goToAllITA: function(component, event, helper) {
        console.log('ItemsToApprovePreviewCmp goToAllITA');
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({
            "url": "/lightning/o/ProcessInstanceWorkitem/list?filterName=00B20000003jXnlEAE"
        });
        urlEvent.fire();
    },

});