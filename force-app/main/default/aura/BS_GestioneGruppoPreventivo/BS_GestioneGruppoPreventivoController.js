({
	doInit : function(component, event, helper) {

		var recordId = component.get('v.recordId');
		var action = component.get('c.getGruppiPreventivo');
		action.setParams({
			'recordId' : recordId
		});
		action.setCallback(this, function(response) {
        	var state = response.getState();
        	if (state === "SUCCESS") {
				var storeResponse = response.getReturnValue();
				component.set("v.gruppoOffertaList", storeResponse);
				var options = component.get('v.options');
				if(storeResponse.length==1){
					var oneGroup = {'label':storeResponse[0].Name,
									'value':storeResponse[0].Id};
					options.push(oneGroup);
					component.set('v.options',options);
					component.set('v.selectedGroup',storeResponse[0].Id)
				} else if(storeResponse.length>1){

					for(var ind in storeResponse){
						var currentGroup = {'label':storeResponse[ind].Name,
											'value':storeResponse[ind].Id};
						options.push(currentGroup);
					}
					component.set('v.options',options);
				}

				console.log(JSON.stringify('gruppi preventivo: '+ JSON.stringify(storeResponse)));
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

	}
})