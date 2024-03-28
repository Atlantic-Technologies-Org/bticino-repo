({
    toastDuration : 5000,
	getCourse : function(component, searchText) {
        var action = component.get("c.getPromozioni");
        var recordId = component.get("v.recordId");
        var campType = component.get("v.TypeToFilter");
        //action.setStorable();
        action.setParams({info : searchText,
                          type : campType,
                          idNom : recordId});
        action.setCallback(this, function(data) {
            var state=data.getState();
            if(component.isValid() && state === "SUCCESS"){
        		component.set("v.items", JSON.parse(data.getReturnValue()));
                console.log("Success result: " + data.getReturnValue());
            } else if(state === "ERROR"){
                var errors = response.getError();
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
        this.hideToast();
	},
	hideToast : function() {
        var compEvent = $A.get("e.c:LE_ToastEvent");
        compEvent.setParams({"close" : true,
                             "text": ""});
        compEvent.fire();
    },
	showToastInfo : function(message) {
        var toastEvent = $A.get("e.c:LE_ToastEvent");
        toastEvent.setParams({
            "text": message,
            "type" : "info",
            "duration" : this.toastDuration
        });
        toastEvent.fire();
    },
	showToastSuccess : function(message) {
        var toastEvent = $A.get("e.c:LE_ToastEvent");
        toastEvent.setParams({
            "text": message,
            "type" : "success",
            "duration" : this.toastDuration
        });
        toastEvent.fire();
    },
	showToastWarning : function(message) {
        var toastEvent = $A.get("e.c:LE_ToastEvent");
        toastEvent.setParams({
            "text": message,
            "type" : "warning",
            "duration" : this.toastDuration
        });
        toastEvent.fire();
    },
	showToastError : function(message) {
        console.log("showing error toast");
        var toastEvent = $A.get("e.c:LE_ToastEvent");
        toastEvent.setParams({
            "text": message,
            "type" : "error",
            "duration" : this.toastDuration
        });
        toastEvent.fire();
    },
    goToObject : function(component, id){
       var objId = id;
       console.log("Object Id: " + objId);
       var context = component.get("v.UserContext");
       if(context != undefined) {
            if(context == 'Theme4t' || context == 'Theme4d') {
                console.log('VF in S1 or LEX');
                sforce.one.navigateToSObject(objId);
            } 
            else {
                console.log('VF in Classic');
                window.location.assign('/'+objId);
            }
       } 
       else {
           console.log('standalone Lightning Component');
           var event = $A.get("e.force:navigateToSObject");
           event.setParams({"recordId": objId});
           event.fire();
       }
   }
})