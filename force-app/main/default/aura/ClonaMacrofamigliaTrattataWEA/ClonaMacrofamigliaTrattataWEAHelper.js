/**
 * Created by ftrapani on 09/12/2019.
 */

({  responsiveCSSBS : function(component, event, helper) {
        var responsiveTableBS = document.querySelector('[aria-label="responsiveTableMacrofamigliaT"]');
        console.log(responsiveTableBS);
        console.log(JSON.stringify(responsiveTableBS));
        $A.util.addClass(responsiveTableBS, 'slds-table');
        $A.util.addClass(responsiveTableBS, 'slds-table_bordered');
        $A.util.addClass(responsiveTableBS, 'slds-table_fixed-layout');
        $A.util.addClass(responsiveTableBS, 'slds-max-medium-table_stacked-horizontal');
        $A.util.addClass(responsiveTableBS, 'slds-m-vertical_small');
        $A.util.addClass(responsiveTableBS, 'slds-wrap');
        var isMobile = $A.get("$Browser.isPhone");

        if(!isMobile){
            var dynamicTruncates = document.querySelectorAll('[aria-label="dynamicTruncate"]');

            for (var i = 0; i < dynamicTruncates.length; i++) {
                $A.util.addClass(dynamicTruncates[i], 'slds-truncate');
            }
        }
    },
    retrieveRecords: function(component, event, helper) {
       var action = component.get('c.getListMacrofamiglie');
       var recId = component.get('v.recordId');
       //console.log('record ID = ' +recId );
       action.setParams({parameterId : recId});
       action.setCallback(component, function (result) {
           var state = result.getState();
           if (state === "SUCCESS") {
               //console.log(JSON.stringify(result.getReturnValue()));
               component.set("v.macrofamiglieList", result.getReturnValue());
               var lista = component.get("v.macrofamiglieList");
               if(lista.length < 1){
                   component.set("v.messaggioErrore","Il cliente non ha Macrofamiglie Trattate da clonare.");
               }
           }
           else if (state === "INCOMPLETE") {
               console.log("Operation Incomplete");
           }
           else if(state === "ERROR"){
               var errors = result.getError();
               console.log("Operation Error::"+JSON.stringify(errors));
           }
       });
       $A.enqueueAction(action);
    },
    cloneRows: function(component, event, helper) {
        var action = component.get('c.cloneMacrofamiglieList');
        component.set('v.cloning',true);
        action.setParams({selectedRows : component.get('v.selectedRigheList')});
        action.setCallback(component, function (result) {
            var state = result.getState();
            if (state === "SUCCESS") {
               $A.get("e.force:closeQuickAction").fire();
               $A.get('e.force:refreshView').fire();

            }
            else if (state === "INCOMPLETE") {
                console.log("Operation Incomplete");
                 component.set('v.cloning',false);
            }
            else if(state === "ERROR"){
                let errors = response.getError();
                let message = 'Unknown error'; // Default error message
                // Retrieve the error message sent by the server
                if(errors && Array.isArray(errors) && errors.length > 0)
                    message = errors[0].message;

                //$A.get("e.force:closeQuickAction").fire();
                // 'error', 'warning', 'success', or 'info'.
                //helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
                console.error(message);
                component.set('v.cloning',false);
                component.set('v.messaggioErrore',message);
            }
        });
        $A.enqueueAction(action);
     },
});