({
	doInit : function(component, event, helper) {
		var calcoloHeight =  screen.height-(screen.height*10/100);
		var screenHeight =  calcoloHeight+'px';
		component.set('v.screenHeight',screenHeight);
		var recordId = component.get('v.recordId');
		var action = component.get('c.verificaIsFamiglia');
		action.setParams({
			'recordId' : recordId
		});
		action.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var storeResponse = response.getReturnValue();

				component.set('v.isFamiglia',storeResponse);

				//component.set('v.viewComponent',3);
			} else if (state === "INCOMPLETE") {

				// do something
			} else if (state === "ERROR") {

				let errors = response.getError();
				let message = 'Unknown error'; // Default error message
				// Retrieve the error message sent by the server
				if(errors && Array.isArray(errors) && errors.length > 0)
					message = errors[0].message;

				// 'error', 'warning', 'success', or 'info'.
				helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministratore del sistema', 'error');
				console.error(message);
			}
		});
		$A.enqueueAction(action);
	},

	goToVerifyProducts: function(component, event, helper) {
		component.set('v.loaded', false);
		component.set('v.rigaPresente','');
		var recordId = component.get('v.recordId');
		var oProductList = component.get('v.oProductList');
		var action = component.get('c.verifyProducts');
		action.setParams({
			'recordId' : recordId,
			'productList' : oProductList
		});
		action.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var storeResponse = response.getReturnValue();
				console.log('store ' + storeResponse);


				if(storeResponse!=''){
					component.set('v.rigaPresente','Su questa trattativa sono già presenti righe per i prodotti: ' + storeResponse+'.');
				} else {
					component.set('v.viewComponent',2);
					component.set('v.from1to2',true);
				}
				component.set('v.loaded', true);
				component.set('v.verifyProducts', false);

				//component.set('v.viewComponent',3);
			} else if (state === "INCOMPLETE") {
				component.set('v.disabledButton',false);
				component.set('v.loaded', true);
				// do something
			} else if (state === "ERROR") {
				component.set('v.disabledButton',false);
				component.set('v.loaded', true);
				let errors = response.getError();
				let message = 'Unknown error'; // Default error message
				// Retrieve the error message sent by the server
				if(errors && Array.isArray(errors) && errors.length > 0)
					message = errors[0].message;

				$A.get("e.force:closeQuickAction").fire();
				// 'error', 'warning', 'success', or 'info'.
				helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministratore del sistema', 'error');
				console.error(message);
			}
		});
		$A.enqueueAction(action);
	},

	goToCreaRigheMDN: function(component, event, helper) {
		component.set('v.disabledButton',true);
		component.set('v.loaded', false);
		var recordId = component.get('v.recordId');
		var oProductList = component.get('v.oProductList');
		var returnError = '';
		component.set('v.returnError','');
		for(var ind in oProductList){
			if(oProductList[ind].qtaToSet==0){
				returnError = 'Inserire una quantità maggiore di 0';
				component.set('v.loaded', true);
				component.set('v.disabledButton',false);
				break;
			}
		}

		component.set('v.returnError',returnError);
		console.log('recordId ' + recordId);
		console.log('oProductList ' + JSON.stringify(oProductList));
		if(returnError==''){
			for(var ind in oProductList){
				console.log('prod ' + JSON.stringify(oProductList[ind]));
				oProductList[ind].Z_QtaMinAcq__c= oProductList[ind].Z_Quantit_confezione__c;
				oProductList[ind].Z_Quantit_confezione__c= oProductList[ind].qtaToSet;
			}
			var action = component.get('c.creaRigheMDN');
			action.setParams({
				'recordId' : recordId,
				'productList' : oProductList
			});
			action.setCallback(this, function(response) {
	        	var state = response.getState();
	        	if (state === "SUCCESS") {
					var storeResponse = response.getReturnValue();
					$A.get('e.force:refreshView').fire();
					$A.get("e.force:closeQuickAction").fire();
					// 'error', 'warning', 'success', or 'info'.
					if(storeResponse.includes('errore')){
						helper.showToast(component, event, helper, 'Attenzione!', storeResponse, 'error');
					} else {
						helper.showToast(component, event, helper, 'Complimenti', storeResponse, 'success');
					}

					component.set('v.disabledButton',false);
					component.set('v.loaded', true);
					//component.set('v.viewComponent',3);
				} else if (state === "INCOMPLETE") {
					component.set('v.disabledButton',false);
					component.set('v.loaded', true);
					// do something
	        	} else if (state === "ERROR") {
					component.set('v.disabledButton',false);
					component.set('v.loaded', true);
					let errors = response.getError();
					let message = 'Unknown error'; // Default error message
					// Retrieve the error message sent by the server
					if(errors && Array.isArray(errors) && errors.length > 0)
						message = errors[0].message;

					$A.get("e.force:closeQuickAction").fire();
					// 'error', 'warning', 'success', or 'info'.
					helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministratore del sistema', 'error');
					console.error(message);
				}
			});
			$A.enqueueAction(action);
		}
	},
})