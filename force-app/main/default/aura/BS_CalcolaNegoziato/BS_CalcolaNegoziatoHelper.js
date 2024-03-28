({
	calcola : function(component, event, helper) {
		console.log('H: BS_CalcolaNegoziato - calcola');

		var selectedOptyList = component.get('v.selectedOptyList');
		var optyList = component.get('v.optyList');
		var recordId = component.get('v.recordId');
		var optyType = component.get('v.optyType')

		var action = component.get("c.calcolaPrescrittoNegoziato");

		action.setParams({
				recordId : recordId,
				optyType : optyType,
				selectedOptyList : selectedOptyList,
				optyList : optyList
		});
		action.setCallback(this, function(response) {
        	var state = response.getState();
        	if (state === "SUCCESS") {
				var storeResponse = response.getReturnValue();
				component.set("v.potenzialeList", storeResponse);
				

			} else if (state === "INCOMPLETE") {
				// do something
        	} else if (state === "ERROR") {
				let errors = response.getError();
				let message = 'Unknown error'; // Default error message
				// Retrieve the error message sent by the server
				if(errors && Array.isArray(errors) && errors.length > 0)
					message = errors[0].message;

				component.set("v.errorMessage", message);
				console.error(message);
			}
		});
		$A.enqueueAction(action);

	}
})