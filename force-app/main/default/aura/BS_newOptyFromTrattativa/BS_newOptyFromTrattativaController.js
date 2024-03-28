({
	doInit : function(component, event, helper) {
		var action = component.get('c.recuperaRecordtypeSpeedOpty');
		action.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var storeResponse = response.getReturnValue();
				//console.log('storeResponse ' + JSON.stringify(storeResponse));
				component.set('v.speedRt',storeResponse)

			} else if (state === "INCOMPLETE") {
				// do something
			} else if (state === "ERROR") {
				let errors = response.getError();
				let message = 'Unknown error'; // Default error message
				// Retrieve the error message sent by the server
				if(errors && Array.isArray(errors) && errors.length > 0)
					message = errors[0].message;

				//$A.get("e.force:closeQuickAction").fire();
				// 'error', 'warning', 'success', or 'info'.
				//helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
				component.set('v.stringErrorMessage',message);
				console.error(message);
			}
		});
		$A.enqueueAction(action);



	},
	goToTrattativa: function(component, event, helper) {
		component.set('v.step',1);
   },
	closeAction: function(component, event, helper) {
		$A.get("e.force:closeQuickAction").fire();
   },

    onLoadDoNothing: function(component, event, helper) {

        var trattativa4Opty = component.get('v.trattativa4Opty');
        console.log('doInit ttopty ' + trattativa4Opty.Periodo_Al__c);

        var formattedDate = new Date(trattativa4Opty.Periodo_Al__c);

		var meseAlStringValue = String(formattedDate.getMonth());
		var dayAlStringValue =  String(formattedDate.getDate());

		if((formattedDate.getMonth()+1)<10){
			meseAlStringValue = '0'+String(formattedDate.getMonth()+1);
		}

		if(formattedDate.getDate()<10){
			dayAlStringValue = '0'+String(formattedDate.getDate());
		}



        var formattedDateString =  formattedDate.getFullYear()+ '-' + meseAlStringValue + '-'+dayAlStringValue;



        component.set('v.opty.CloseDate',formattedDateString);
		console.log('doInit closedate ' +  component.get('v.opty.CloseDate'));
        //var myCloseDate = component.find("closeDateInput");
        //component.find("closeDateInput").set("v.value",formattedDateString);
   },

   goToChangeDate:  function(component, event, helper) {

	   var mercato = component.find('mercato').get('v.value');
	    console.log('cambio mercato ' + mercato);
	   if(mercato!='noVal'){
		  var trattativa4Opty = component.get('v.trattativa4Opty');

		//component.find("closeDateInput").set("v.value",formattedDateBefore);
		//component.find("closeDateInput").set("v.value",formattedDateAfter);
	   }

   },

	changeDate:  function(component, event, helper) {

		console.log('data cambiata ' + component.find("closeDateInput").get("v.value"));

	},

	clickSubmit:  function(component, event, helper) {

		console.log('clickSubmit data cambiata ' + component.find("closeDateInput").get("v.value"));

		var formattedDate = new Date(component.get('v.opty.CloseDate'));
		/*var formattedDateBefore =  new Date();
		var formattedDateAfter = formattedDate.getFullYear() + '-' + (formattedDate.getMonth() + 1) + '-' + formattedDate.getDate();*/

		//var formattedCloseDateString = component.get('v.opty.CloseDate');
		//component.set('v.opty.CloseDate',formattedDateBefore);
		component.set('v.opty.CloseDate',formattedDate.toISOString());
	},


   handleSubmit: function(component, event, helper) {
       console.log('handleSubmit opty 1');
	  component.set('v.disButton',true);
	  //alert(component.get('v.opty.CloseDate'));
	   event.preventDefault(); // stop form submission
	   var eventFields = event.getParam("fields");
	   eventFields["RecordTypeId"] = component.get('v.speedRt');
       eventFields["CloseDate"] = new Date(component.get('v.opty.CloseDate'));
	  	var opty = component.get('v.opty');
	    opty.RecordTypeId = component.get('v.speedRt');
		opty.Name = eventFields["Name"];
		opty.StageName = eventFields["StageName"];
		opty.AccountId = component.get('v.trattativa4Opty.Cliente__c');
		opty.Mercato__c = eventFields["Mercato__c"];
		opty.Cantiere_citta__c = eventFields["Cantiere_citta__c"];
		opty.Cantiere_provincia__c =  eventFields["Cantiere_provincia__c"];
		opty.Cantiere_Nazione__c =  eventFields["Cantiere_Nazione__c"];


      var trattativa4Opty = component.get('v.trattativa4Opty');
      // console.log('handleSubmit trattativa4Opty ' + JSON.stringify(trattativa4Opty));
	   if(helper.isNotEmpty(trattativa4Opty.Sede_Invio_MO_NC__c)){
		   opty.Z_Sede_Invio_Materiale_Omaggio__c = trattativa4Opty.Sede_Invio_MO_NC__c;

	   }

		console.log('handleSubmit opty 2 ' + JSON.stringify(opty));

 		var isValidForm = helper.verifyForm(component, event, helper,eventFields);
	   if(isValidForm){
		   var action = component.get('c.salvaOpty');
 	  	action.setParams({
 	  		'opty':opty
 	  	});

 	  	action.setCallback(this, function(response) {
 	  		var state = response.getState();
 	  		if (state === "SUCCESS") {
 	  			var storeResponse = response.getReturnValue();
 	  			console.log('storeResponse ' + JSON.stringify(storeResponse));
 	  			helper.handleSuccessHelper(component, event, helper, storeResponse.Id);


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
	   }

       console.log('handleSubmit opty 3');
  },

   handleError: function(component, event) {
 	//alert('Error Here' +event);
       var eventFields = event.getParam("fields");
	console.log(JSON.stringify(eventFields));
 	console.log(event);
 	var errors = event.getParams();
 	console.log("Error Response", JSON.stringify(errors));

 //	alert(errors[0].detail)
 	component.set('v.stringErrorMessage',JSON.stringify(errors));
 	//stringErrorMessage = stringErrorMessage.substring(0, stringErrorMessage.length - 1)
 },


   handleSuccess: function(component, event, helper) {
       console.log('handleSuccess opty 1');
	var newOpty = event.getParams().response;
    var navService = component.find("navServiceOpty");
	var trattativa4Opty = component.get('v.trattativa4Opty');
	trattativa4Opty.Opportunita__c = newOpty.id;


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

              console.log('handleSuccess opty 3');
		    navService.navigate(pageReference);
			$A.get("e.force:closeQuickAction").fire();


		} else if (state === "INCOMPLETE") {
			// do something
		} else if (state === "ERROR") {
			let errors = response.getError();
			let message = 'Unknown error'; // Default error message
			// Retrieve the error message sent by the server
			if(errors && Array.isArray(errors) && errors.length > 0)
				message = errors[0].message;

			//$A.get("e.force:closeQuickAction").fire();
			// 'error', 'warning', 'success', or 'info'.
			//helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
			component.set('v.stringErrorMessage',message);

			console.error(message);
		}
	});
	$A.enqueueAction(action);
	  console.log('handleSuccess opty 4');
  },
})