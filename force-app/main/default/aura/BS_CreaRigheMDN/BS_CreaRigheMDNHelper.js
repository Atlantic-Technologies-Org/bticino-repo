({
	showToast : function(component, event, helper, messageTitle, message, type ) {
			var toastMode = 'dismissible';
			if(type=='error'){
				toastMode = 'sticky';
			}
			var toastEvent = $A.get("e.force:showToast");
			toastEvent.setParams({
				"title": messageTitle,
				"message": message,
				"type" : type,
				"mode" : toastMode 
			});
			toastEvent.fire();
	  }
})