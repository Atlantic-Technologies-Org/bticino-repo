/**
 * Created by ftrapani on 09/12/2019.
 */

({
    doInit : function(component, event, helper) {
        helper.goToVerifyPermission(component, event, helper);
         //component.set('v.newRecord.Account__c', component.get('v.recordId'));
    },

    handleSuccess: function(component, event) {
    console.log('tutto ok');
    },

      handleError: function(component, event) {
     	//alert('Error Here' +event);
        var eventFields = event.getParam("fields");
    	//console.log(JSON.stringify(eventFields));
     	//console.log(event);
     	var errors = event.getParams();
     	console.log("Error Response", JSON.stringify(errors));

     //	alert(errors[0].detail)
     	component.set('v.stringErrorMessage',JSON.stringify(errors));
     	//stringErrorMessage = stringErrorMessage.substring(0, stringErrorMessage.length - 1)
     },

    handleSubmit: function(component, event, helper) {

    	  component.set('v.disButton',true);
    	  //alert(component.get('v.opty.CloseDate'));
    	   event.preventDefault(); // stop form submission
    	   var eventFields = event.getParam("fields");
            /*console.log('eventFields ' + eventFields);
            console.log('eventFields 2' + JSON.stringify(eventFields));
    	  	var docWEA = component.get('v.newRecord');
    	    docWEA.Z_Tipo_Documenti__c = eventFields["Z_Tipo_Documenti__c"];
    		docWEA.Z_Utente_Inseritore__c = eventFields["Z_Utente_Inseritore__c"];
    		//docWEA.Z_Utente_Inseritore__c = eventFields["Z_Utente_Inseritore__c"];*/

            var docWEAtoSave = component.get('v.docWEAtoSave');
            docWEAtoSave.Z_Tipo_Documenti__c = eventFields["Z_Tipo_Documenti__c"];
            docWEAtoSave.Z_Utente_Inseritore__c = eventFields["Z_Utente_Inseritore__c"];
            docWEAtoSave.Z_ID_BA__c = eventFields["Z_ID_BA__c"];
            docWEAtoSave.Z_ID_MF__c = eventFields["Z_ID_MF__c"];
            docWEAtoSave.Z_ID_DM__c = eventFields["Z_ID_DM__c"];
            docWEAtoSave.Account__c = eventFields["Account__c"];


            //console.log('handleSubmit opty 2 ' + JSON.stringify(docWEAtoSave));

    		 var action = component.get('c.salvaDoc');
     	  	action.setParams({
     	  		docWEA:docWEAtoSave
     	  	});

     	  	action.setCallback(this, function(response) {
     	  		var state = response.getState();
     	  		if (state === "SUCCESS") {
     	  			var storeResponse = response.getReturnValue();
     	  			var navEvt = $A.get("e.force:navigateToSObject");
                        navEvt.setParams({
                          "recordId": storeResponse.Id
                        });
                        navEvt.fire();
     	  			//console.log('storeResponse ' + JSON.stringify(storeResponse));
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
    				component.set('v.errorMessage',message);
     	  		}
     	  	});
     	  	$A.enqueueAction(action);


           console.log('handleSubmit opty 3');
      },



});