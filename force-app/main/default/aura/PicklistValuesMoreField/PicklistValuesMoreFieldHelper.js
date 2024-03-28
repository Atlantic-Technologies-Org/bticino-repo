/**
 * Created by mmarinelli on 17/09/2020.
 */

({
    retrieveProfileName: function(component,event, helper){
        var action = component.get("c.getProfileName");
        action.setParams({});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.profileName", response.getReturnValue());
            }
            else {
                console.log("Failed with state: " + state);
            }
        });
        $A.enqueueAction(action);
    }
});