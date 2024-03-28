/**
 * Created by ftrapani on 09/12/2019.
 */

({
    doInit : function(component, event, helper) {
        helper.retrieveRecords(component, event, helper);
    },
    overRender : function(component,event,helper){
        helper.responsiveCSSBS(component, event, helper);
    },
     clona : function(component,event,helper){
        helper.cloneRows(component, event, helper);
    },
});