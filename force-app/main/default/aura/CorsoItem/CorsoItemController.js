({
	sendInv : function(component, event, helper) {
        
        var action = component.get("c.saveInv");
        var recordId = component.get("v.recordId");
        action.setParams({cCorso : JSON.stringify(component.get("v.item")),
                          idNom : recordId,
                          objType : component.get("v.objType"),
                          email : component.get("v.contactEmail"),
                          cellulare : component.get("v.contactCell")
                         });
        
        action.setCallback(this, function(data) {
            var state=data.getState();
            if(component.isValid() && state === "SUCCESS"){
            	console.log('saveInv callback - ' + JSON.stringify(data.getReturnValue()));
                var result = data.getReturnValue();
                if(result.errorMessage){
                    helper.showToastError("Errore", result.errorMessage);
                } else {
                    helper.showToastSuccess("Success", result.message);
                    component.set("v.item", JSON.parse(result.newItem));
                }
            } else if(state === "ERROR"){
                var errors = data.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                		helper.showToastError("Errore",errors[0].message);
                        console.log("Error message: " +
                                 errors[0].message);
                    }
                } else {
                	helper.showToastError("Errore","Si è verificato un errore sconosciuto");
                    console.log("Unknown error");
                }
            } else {
                	helper.showToastError("Errore","L'operazione non è stata completata");
                    console.log("Operation Incomplete");
            }
        });
        $A.enqueueAction(action);
    }
})