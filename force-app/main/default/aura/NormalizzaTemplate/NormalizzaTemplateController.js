/**
 * Created by mmarinelli on 21/09/2020.
 */

({
    init : function (component) {
        var action = component.get("c.norm");
        action.setParams({});
        action.setCallback(this, function(a) {
            var state = a.getState();
            console.log("STATE::"+state);
            if (state === "SUCCESS") {
                console.log("SUCCESS::");

            }
            else if (state === "ERROR") {
                console.log("ERROR::");
            }
            else {
                console.log("BO");
            }

        });
        $A.enqueueAction(action);

    },
    chiudi : function(component){
        var dismissActionPanel = $A.get("e.force:closeQuickAction");
        dismissActionPanel.fire();
    }
});