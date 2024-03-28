({
	showToast : function(component, event, helper, messageTitle, message, type ) {

			var toastEvent = $A.get("e.force:showToast");
			toastEvent.setParams({
				"title": messageTitle,
				"message": message,
				"type" : type
			});
			toastEvent.fire();
	  }
})