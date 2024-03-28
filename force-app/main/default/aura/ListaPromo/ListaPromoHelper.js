({
    toastDuration : 5000,
	getCourse : function(component, searchText) {
        var action = component.get("c.getPromozioni");
        var recordId = component.get("v.recordId");
        //action.setStorable();
        action.setParams({info : searchText,
                          idNom : recordId,
                          objType : 'Contact'});
        action.setCallback(this, function(data) {
            var state=data.getState();
            if(component.isValid() && state === "SUCCESS"){
        		component.set("v.items", JSON.parse(data.getReturnValue()));
                console.log("Success result: " + data.getReturnValue());
            } else if(state === "ERROR"){
                var errors = data.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                		this.showToastError("Errore",errors[0].message);
                        console.log("Error message: " +
                                 errors[0].message);
                    }
                } else {
                	this.showToastError("Errore","Si è verificato un errore sconosciuto");
                    console.log("Unknown error");
                }
            } else {
                	this.showToastError("Errore","L'operazione non è stata completata");
                    console.log("Operation Incomplete");
            }
        });
        $A.enqueueAction(action);
	},
	showToastInfo : function(title, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "message": message,
            "key" : "info",
            "type" : "info",
            "duration" : this.toastDuration
        });
        toastEvent.fire();
    },
	showToastSuccess : function(title, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "message": message,
            "key" : "success",
            "type" : "success",
            "duration" : this.toastDuration
        });
        toastEvent.fire();
    },
	showToastWarning : function(title, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "message": message,
            "key" : "warning",
            "type" : "warning",
            "duration" : this.toastDuration
        });
        toastEvent.fire();
    },
	showToastError : function(title, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": title,
            "message": message,
            "key" : "error",
            "type" : "error",
            "duration" : this.toastDuration
        });
        toastEvent.fire();
    }
})