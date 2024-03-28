({
	callDisponibilitaMagazzinoWS : function(component, event, helper) {
		var productList = component.get('v.oProductList');
        var arrayProdQta = [];
		for (var i = 0; i < productList.length; i++) {
			var singleMatch = productList[i].Id+'-'+productList[i].qtaToSet;
			arrayProdQta.push(singleMatch);
		}

		var action = component.get("c.callWSDisponibilitaMagazzino");
		action.setParams({
			productList : productList,
            arrayProdQta: arrayProdQta
		});
		action.setCallback(this, function(response) {
        	var state = response.getState();

        	if (state === "SUCCESS") {
				console.log('success');
				var storeResponse = response.getReturnValue();

				console.log('storeResponse ' + JSON.stringify(storeResponse));
				component.set("v.resultFromWsList", storeResponse);
				//component.set("v.resultFromWsList", productList);
				//component.set('v.from1to2',false);
				component.set('v.viewComponent',3);
			} else if (state === "INCOMPLETE") {
				console.log('incomplete');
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
})