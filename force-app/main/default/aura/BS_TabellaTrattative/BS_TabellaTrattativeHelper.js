({
	popolaPicklist : function(component, event, helper){
		//alert('init tabtrat');
		console.log('entro qui');
		var action = component.get('c.picklistTrattativa');
		action.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {

				/*
				returnMapListPicklist.add(tipiTrattativeMap); 0
		        returnMapListPicklist.add(modalitaRecuperoMap); 1
		        returnMapListPicklist.add(describeMotivoSpesaMap); 2
				*/
				var storeResponse = response.getReturnValue();
				//console.log('tab trattative ' + JSON.stringify(storeResponse));
				var tipoTrattativaMap = [];
				console.log('tipi change! 3');
				tipoTrattativaMap.push({value:'noVal',key:'--Seleziona--'});
				for(var key in storeResponse[0]){
					tipoTrattativaMap.push({value:storeResponse[0][key], key:key});
				}
				component.set('v.tipoTrattativaMap', tipoTrattativaMap);

				var modalitaRecuperoMap = [];
				modalitaRecuperoMap.push({value:'noVal',key:'--Seleziona--'});
				for(var key in storeResponse[1]){
					modalitaRecuperoMap.push({value:storeResponse[1][key], key:key});
				}
				component.set('v.modalitaRecuperoMap', modalitaRecuperoMap);

				var motivoSpesaMap = [];
				motivoSpesaMap.push({value:'noVal',key:'--Seleziona--'});
				for(var key in storeResponse[2]){
					motivoSpesaMap.push({value:key, key:storeResponse[2][key]});
				}
				component.set('v.motivoSpesaMap', motivoSpesaMap);

				/*console.log(tipoTrattativaMap);
				console.log(modalitaRecuperoMap);
				console.log(motivoSpesaMap);*/

			} else if (state === "INCOMPLETE") {
				// do something
			} else if (state === "ERROR") {
				let errors = response.getError();
				let message = 'Unknown error'; // Default error message
				// Retrieve the error message sent by the server
				if(errors && Array.isArray(errors) && errors.length > 0)
					message = errors[0].message;

				$A.get("e.force:closeQuickAction").fire();
				// 'error', 'warning', 'success', or 'info'.
				//helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
				console.error(message);
			}
		});
		$A.enqueueAction(action);
	},
    goToMotiviSpesaByRt : function(component, event, helper){
		//alert('init tabtrat');
		console.log('entro qui');
		var action = component.get('c.motiviSpesaByRt');
		action.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {

				var storeResponse = response.getReturnValue();
				console.log('motiviSpesaByRT ' + JSON.stringify(storeResponse));

				component.set('v.motiviSpesaByRT', storeResponse);


			} else if (state === "INCOMPLETE") {
				// do something
			} else if (state === "ERROR") {
				let errors = response.getError();
				let message = 'Unknown error'; // Default error message
				// Retrieve the error message sent by the server
				if(errors && Array.isArray(errors) && errors.length > 0)
					message = errors[0].message;

				$A.get("e.force:closeQuickAction").fire();
				// 'error', 'warning', 'success', or 'info'.
				//helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
				console.error(message);
			}
		});
		$A.enqueueAction(action);
	},


})