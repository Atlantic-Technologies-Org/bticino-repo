/**
 * Created by mmarinelli on 04/09/2020.
 */

({
    navigatePage1 : function(component, event, helper) {
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({"url": '/apex/SearchContact'});
        urlEvent.fire();
        var utilityAPI = component.find("utilitybar");
        utilityAPI.minimizeUtility();
    },
    navigatePage2 : function(component, event, helper) {
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({"url": '/apex/searchFirst'});
        urlEvent.fire();
        var utilityAPI = component.find("utilitybar");
        utilityAPI.minimizeUtility();
    },
    minimizeUtility : function(component, event, helper) {
        var utilityAPI = component.find("utilitybar");
        utilityAPI.minimizeUtility();
    }

});