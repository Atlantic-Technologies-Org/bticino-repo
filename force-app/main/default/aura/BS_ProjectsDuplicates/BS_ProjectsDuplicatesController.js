({
	doInit : function(component, event, helper) {



		var action = component.get("c.getDuplicates");

		action.setParams({
				recordId : component.get('v.recordId'),

		});
		action.setCallback(this, function(response) {
        	var state = response.getState();
        	if (state === "SUCCESS") {
				var storeResponse = response.getReturnValue();

				//se non trovo prodotti mostro un messaggio not found
				component.set("v.duplicatedProjects", storeResponse);
				console.log(JSON.stringify(storeResponse));
				if (storeResponse.length == 0) {
					component.set("v.Message", 'We found no potential duplicates of this Project');
				} else {
					component.set("v.Message", 'We found '+storeResponse.length+' potential duplicates of this Project');
				}

				/*LECCO Calolziocorte RESIDENZIALE APPARTAMENTI COMPLESSO RESIDENZIALE Nuovo Nuovo Complesso Residenziale VIa Fratelli Calvi*/

				/**END sezione inerente la paginazione**/
			} else if (state === "INCOMPLETE") {
				// do something
        	} else if (state === "ERROR") {
				let errors = response.getError();
				let message = 'Unknown error'; // Default error message
				// Retrieve the error message sent by the server
				if(errors && Array.isArray(errors) && errors.length > 0)
					message = errors[0].message;

				console.error(message);
			}
		});
		$A.enqueueAction(action);
	},

	closeModal:function(component,event,helper){
		var cmpTarget = component.find('Modalbox');
		var cmpBack = component.find('Modalbackdrop');
		$A.util.removeClass(cmpBack,'slds-backdrop--open');
		$A.util.removeClass(cmpTarget, 'slds-fade-in-open');
    	},
	openModal:function(component,event,helper) {
		var cmpTarget = component.find('Modalbox');
		var cmpBack = component.find('Modalbackdrop');
		$A.util.addClass(cmpTarget, 'slds-fade-in-open');
		$A.util.addClass(cmpBack, 'slds-backdrop--open');
	}
})