({
    toastDuration : 5000,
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
    },
})