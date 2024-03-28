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
        console.log("Params:\n - cCorso: " + JSON.stringify(component.get("v.item")));
        action.setCallback(this, function(response) {
            var state=response.getState();
            if(component.isValid() && state === "SUCCESS"){
        		var result = response.getReturnValue();
                if(result.errorMessage){
                    helper.showToastError("Errore", result.errorMessage);
                } else {
                    helper.showToastSuccess("Success", result.message);
                    component.set("v.item", JSON.parse(result.newItem));
                    console.log("Success result: " + result.newItem);
                }
            } else if(state === "ERROR"){
                var errors = response.getError();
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