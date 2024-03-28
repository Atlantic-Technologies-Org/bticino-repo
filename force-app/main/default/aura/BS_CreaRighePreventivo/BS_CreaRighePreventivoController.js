({
	doInit : function(component, event, helper) {
		var calcoloHeight =  screen.height-(screen.height*10/100);
		var screenHeight =  calcoloHeight+'px';
		component.set('v.screenHeight',screenHeight);
	},

	hideSpinner : function (component, event, helper) {
		component.set('v.loaded', true);
	},
 // automatically call when the component is waiting for a response to a server request.
	showSpinner : function (component, event, helper) {
		component.set('v.loaded', false);
	},


	closeAndRefresh: function(component, event, helper) {
		if(component.get('v.viewComponent')==3){
			$A.get("e.force:closeQuickAction").fire();
		}
	},
	goToGeneraGruppoRighe: function(component, event, helper) {
		component.set('v.disabledButton',true);
		component.set('v.loaded', false);
		var recordId = component.get('v.recordId');
		var oProductList = component.get('v.oProductList');
		var selectedGroup = component.get('v.selectedGroup');
		var groupName = component.get('v.groupName');
		var returnError = '';
		component.set('v.returnError','');

		console.log('selectedGroup ' + selectedGroup + ' groupName ' + groupName);
		if(selectedGroup=='new' && (groupName=='' || groupName==undefined || groupName==null)){
			returnError = 'Inserire un nome valido per il gruppo';
			component.set('v.loaded', true);
			component.set('v.disabledButton',false);
		}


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
		console.log('selectedGroup ' + selectedGroup);
		console.log('oProductList ' + JSON.stringify(oProductList));
		if(returnError==''){
			for(var ind in oProductList){
				oProductList[ind].Z_Quantit_confezione__c= oProductList[ind].qtaToSet;
			}
			var action = component.get('c.generaGruppoRighe');
			action.setParams({
				'recordId' : recordId,
				'productList' : oProductList,
				'selectedGroup' : selectedGroup,
				'groupName' : groupName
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
	goToRicercaProdotti : function(component, event, helper) {
		component.set('v.viewComponent',1);
	},
})