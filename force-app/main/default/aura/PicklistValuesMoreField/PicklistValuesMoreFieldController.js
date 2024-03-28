/**
 * Created by mmarinelli on 11/09/2020.
 */

({
    doInit : function(component, event, helper) {
        //helper.retrieveProfileName(component,event, helper);
        if(component.get("v.sObjectName") && component.get("v.listFieldString") && component.get("v.listLabelString")){
            var strAPI = component.get("v.listFieldString");
            component.set("v.listField",strAPI.split(";"));
            var strLabel = component.get("v.listLabelString");
            component.set("v.listLabel",strLabel.split(";"));
            component.set("v.fieldNumber",strAPI.split(";").length);
            console.log('###MIRKO::'+component.get("v.listExcludedString"))
            if(component.get("v.listExcludedString")){
                console.log('###MIRKO::CI SIAMO')
                var excludedAPI = component.get("v.listExcludedString");
                component.set("v.listAPIExcluded",excludedAPI.split(";"));
                console.log('###MIRKO::'+component.get("v.listAPIExcluded"))

            }
        }
    }
});