/**
 * Created by Mattia on 23/11/2020.
 */

({
    doInit : function(component, event, helper) {
        helper.visualizeComponent(component, event, helper);
    },

    goToSaveScostamento : function(component, event, helper) {
        helper.saveScostamento(component, event, helper);
    },

});