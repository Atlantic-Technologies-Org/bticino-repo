({
    init : function(component, event, helper) {
        var action = component.get("c.getContactInfo");
        var recordId = component.get("v.recordId");
        action.setParams({contactId : recordId});
        action.setCallback(this, function(data) {
            var state=data.getState();
            if(component.isValid() && state === "SUCCESS"){
            	console.log('getContactInfo callback - ' + JSON.stringify(data.getReturnValue()));
                var nom = data.getReturnValue();
                if(nom.errorMessage){
                    helper.showToastError(nom.errorMessage);
                    var dismissActionPanel = $A.get("e.force:closeQuickAction");
                    dismissActionPanel.fire();
                } else {
                    component.set("v.contactEmail", nom.contactEmail);
                    component.set("v.contactCell", nom.contactCell);
                    component.set("v.contactName", nom.contactName);
                    component.set("v.accountName", nom.accountName);
                    component.set("v.showEmail", (nom.showEmail=="show"));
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
        helper.getCourse(component,'');
    },
    searchCourse : function(component, event, helper) {
		var value = component.get("v.searchValue");
		if(!value || value.length<2)   value='';
        
        helper.getCourse(component,value);
	},
    clear:function(component){
        component.set("v.searchValue","");
        component.set("v.write",false);
    },
    keyup:function(component){        
        component.set("v.write",true);
    },
    showSpinner:function(component){
         var spinner = component.find("spinner");
        $A.util.removeClass(spinner, "slds-hide");
        
    },
    hideSpinner:function(component){
         var spinner = component.find("spinner");
        $A.util.addClass(spinner, "slds-hide");
    }
})