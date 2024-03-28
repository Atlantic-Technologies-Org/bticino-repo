({
	doInit : function(component, event, helper) {

        console.log("sono in doinit");
        
        var action = component.get("c.ApproveAcc");
        action.setParams({accId : component.get("v.recordId")});
        action.setCallback(this, function(response)
                           {
                               var state = response.getState();
                               if (state === "SUCCESS") {
                                   console.log(JSON.stringify(response.getReturnValue()));
                                   
                                   
                                   if (response.getReturnValue() == "") {
                                       //chiudo la modale
                                       $A.get("e.force:closeQuickAction").fire();
                                       console.log("vuoto");
                                   } else {
                                       console.log("pieno");
                                   }
                                   component.set("v.retval", response.getReturnValue());
                                   
                                   //component.set("v.docList", docList);
                                   //component.set("v.countDoc", countdoc);
                                   
                               } else if (state === "ERROR") {
                                   let errors = response.getError();
                                    let message = 'Unknown error'; // Default error message
                                    // Retrieve the error message sent by the server
                                    if(errors && Array.isArray(errors) && errors.length > 0)
                                        message = errors[0].message;


                                    //$A.get("e.force:closeQuickAction").fire();
                                    // 'error', 'warning', 'success', or 'info'.
                                    //helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
                                    console.error(message);
                                    component.set("v.retval", message);
                               }
                               
                           })
        $A.enqueueAction(action);
	} //doinit


})