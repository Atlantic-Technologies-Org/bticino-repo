({
	validateAndSaveForm: function(component, event, helper, savenew) {

	   var cc = component.get('v.simpleNewCC');

		// Show error messages if required fields are blank
		var account = component.get("v.simpleNewCC.Z_Account__c");
		var progetto = component.get("v.simpleNewCC.Z_Progetto__c");
		var ruolo = component.get("v.simpleNewCC.Z_Ruolo_Cliente__c");
		var childComponent = component.find("ccField");
		var validationOk = childComponent.validateMethod(account,progetto);
		console.log('validationOk ' + validationOk + ' savenew ' + savenew);
		if(validationOk){
			var action = component.get("c.saveCC");
			action.setParams({
					cc : cc
			});
			action.setCallback(this, function(response) {
	        	var state = response.getState();
	        	if (state === "SUCCESS") {
					var storeResponse = response.getReturnValue();
					var responseMessage = 'Cliente Coinvolto <a herf="/'+storeResponse+'">creato</a>';
					component.set('v.okMessage',storeResponse)
					component.set("v.koMessage", "");
					if(savenew){
						var emptyCC = {"sobjectType":"Z_Clienti_Coinvolti__c","Z_Progetto__c":progetto};
						var emptyUser = {};
						var emptyAcc = {};
						var emptyProj = {};

				   		component.set('v.simpleNewCC',emptyCC);
						component.set('v.selectedUser',emptyUser);
						component.set('v.selectedAccount',emptyAcc);
						component.set('v.selectedProject',emptyProj);
					}
					//this.showToast(storeResponse);
					//alert(JSON.stringify(storeResponse));

				} else if (state === "INCOMPLETE") {
					// do something
	        	} else if (state === "ERROR") {
					let errors = response.getError();
					let message = 'Unknown error'; // Default error message
					// Retrieve the error message sent by the server
					if(errors && Array.isArray(errors) && errors.length > 0)
						message = errors[0].message;

					component.set("v.koMessage", message);
					component.set("v.okMessage", "");
					console.error(message);
				}
			});
			$A.enqueueAction(action);
		}

   },

	showToast : function(idCC) {
		var responseMessage = 'Cliente Coinvolto creato <a herf="/'+idCC+'">creato</a>';
	   var toastEvent = $A.get("e.force:showToast");
	   toastEvent.setParams({
		   title : 'Salvataggio effettuato',
	         message: responseMessage,
	         duration:' 5000',
	         key: 'info_alt',
	         type: 'success',
	         mode: 'pester'
	   });
	   toastEvent.fire();
	},
   initializePicklist: function (component, whatPicklist){
	   var action;
	   var inputsel;
	   if(whatPicklist=='FaseRuolo'){
		   action = component.get("c.getCCFaseRuolo");
		   inputsel = component.find("InputSelectFaseRuoloCliente");
	   } else if(whatPicklist=='RuoloCliente'){
		    action = component.get("c.getCCRuoloCliente");
			inputsel = component.find("InputSelectRuoloCliente");
	   }

	   	var opts=[];
	    action.setCallback(this, function(a) {
			if(whatPicklist=='FaseRuolo'){
				 opts.push({"class": "optionClass", label:"--None--",  value:""});
			}
	        for(var i=0;i< a.getReturnValue().length;i++){
	            opts.push({"class": "optionClass", label: a.getReturnValue()[i], value: a.getReturnValue()[i]});
	        }
	        inputsel.set("v.options", opts);

	    });
	    $A.enqueueAction(action);
   }
})