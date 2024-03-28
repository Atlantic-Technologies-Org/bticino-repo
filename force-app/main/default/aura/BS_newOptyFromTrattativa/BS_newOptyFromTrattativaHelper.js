({
	verifyForm: function (component, event, helper,eventFields) {
		component.set('v.stringErrorMessage','');

		var stringErrorMessage = 'Campi obbligatori:';
		var returnValue = true;
		if(!this.isNotEmpty(eventFields["CloseDate"])){
			stringErrorMessage+= ' Close Date, ';
			returnValue = false;
		}

		if(!this.isNotEmpty(eventFields["Mercato__c"])){
			stringErrorMessage+= ' Mercato,';
			returnValue = false;
		}

		if(!this.isNotEmpty(eventFields["Cantiere_citta__c"])){
			stringErrorMessage+= ' Città,';
			returnValue = false;
		}
		if(!this.isNotEmpty(eventFields["Cantiere_provincia__c"])){
			stringErrorMessage+= ' Provincia,';
			returnValue = false;
		}

		if(!this.isNotEmpty(eventFields["Cantiere_Nazione__c"])){
			stringErrorMessage+= ' Nazione,';
			returnValue = false;
		}

		if(!returnValue){
			component.set('v.stringErrorMessage',stringErrorMessage.substring(0, stringErrorMessage.length - 1));
			component.set('v.disButton',false);
		}

		return returnValue;
	},
	isNotEmpty: function(field){
		if(field!=null && field!='' && field!='undefined' && field!=undefined && field!='noVal' ){
			return true;
		} else {
			return false;
		}
	},

	handleSuccessHelper: function(component, event, helper, idOpty) {
		console.log('handleSuccess opty 1');

	 var navService = component.find("navServiceOpty");
	  var trattativa4Opty = component.get('v.trattativa4Opty');
	  trattativa4Opty.Opportunita__c = idOpty;


		console.log('handleSuccess opty 2');
	  var action = component.get('c.salvaTrattativa');
	  action.setParams({
		  'trattativa':trattativa4Opty
	  });

	  action.setCallback(this, function(response) {
		  var state = response.getState();
		  if (state === "SUCCESS") {
			  var storeResponse = response.getReturnValue();
			  console.log('storeResponse ' + JSON.stringify(storeResponse));
			  var pageReference = {
				  type: 'standard__recordPage',
				  attributes: {
					  "recordId": storeResponse.Id,
					  "objectApiName": "Trattativa__c",
					  "actionName": "view"
				  }
			  }

			 //alert('handleSuccess opty 3');
			  navService.navigate(pageReference);
			  $A.get("e.force:closeQuickAction").fire();


		  } else if (state === "INCOMPLETE") {
			  component.set('v.disButton',false);
			  // do something
		  } else if (state === "ERROR") {
			  component.set('v.disButton',false);
			  let errors = response.getError();
			  let message = 'Unknown error'; // Default error message
			  // Retrieve the error message sent by the server
			  if(errors && Array.isArray(errors) && errors.length > 0)
				  message = errors[0].message;

			  //$A.get("e.force:closeQuickAction").fire();
			  // 'error', 'warning', 'success', or 'info'.
			  //helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
			  console.error(message);
			  component.set('v.stringErrorMessage',message);
		  }
	  });
	  $A.enqueueAction(action);
		console.log('handleSuccess opty 4');

   },
})