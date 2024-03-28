/**
 * Created by ftrapani on 09/12/2019.
 */

({
    goToVerifyPermission: function(component, event, helper) {
        var action = component.get('c.verifyPermissionUser');

        action.setCallback(this, function (result) {
            var state = result.getState();
            if (state === "SUCCESS") {
             // console.log(JSON.stringify(result.getReturnValue()));
              component.set('v.permissionDenied',result.getReturnValue());
              if(!result.getReturnValue()){
                  this.verificaCampi(component, event, helper);
              }
            }
            else if (state === "INCOMPLETE") {
                console.log("Operation Incomplete");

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

            }
        });
        $A.enqueueAction(action);
     },

       verificaCampi: function(component, event, helper) {
             var action = component.get('c.popolaRecord');
            action.setParams({
            				idAccount : component.get('v.recordId')});
             action.setCallback(component, function (result) {
                 var state = result.getState();
                 if (state === "SUCCESS") {
                     var myJ = JSON.parse(result.getReturnValue());
                      console.log(myJ.errorMessage);
                      console.log(JSON.stringify(myJ.docWea));
                      component.set('v.newRecord',myJ.docWea);
                        component.set('v.errorMessage',myJ.errorMessage);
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

                 }
             });
             $A.enqueueAction(action);
          },


});