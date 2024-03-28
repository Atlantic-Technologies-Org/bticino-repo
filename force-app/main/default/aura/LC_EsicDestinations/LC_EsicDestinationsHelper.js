({
	initRichiestaReso: function (component) {
        var resoId = component.get("v.recordId");
        var action = component.get("c.getRichiestaReso");
        action.setParams({
            resoId: resoId
        });
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (!component.isValid() || state !== "SUCCESS") {
                var errors = action.getError();
                var errorMsg = "ErrorWhileUpdating Reso: ";
                if (errors[0] && errors[0].message)
                    errorMsg += errors[0].message;
                console.log("errorMsg: " + errorMsg);
                console.log("state: " + state);
                console.log("component.isValid(): " + component.isValid());
                component.set("v.errorMessage", "Errore durante l\' inizializzazione della richiesta: contattare l\' amministratore dedl sistema");
                return;
            }
            var responseData = response.getReturnValue();
            var systemErrorMessage = responseData.systemErrorMessage;
            if (!$A.util.isEmpty(systemErrorMessage) && systemErrorMessage != null && systemErrorMessage != '') {
                console.log("EsicDestinations::initRichiestaReso::noData: " + systemErrorMessage);
                var errorMsg = "Errore: " + systemErrorMessage;
                component.set("v.errorMessage", "Errore durante l\' inizializzazione della richiesta: contattare l\' amministratore dedl sistema");
                return;
            }
            if(responseData == null){
            	console.log("EsicDestinations::initRichiestaReso::resoponse: " + responseData);
                component.set("v.errorMessage", "Errore durante l\' inizializzazione della richiesta: contattare l\' amministratore dedl sistema");
            }
            component.set("v.richistaReso", responseData.reso);
   			console.log("reso: " + JSON.stringify(responseData.reso));
            //component.set("v.chosenDestination", component.get("v.richistaReso.Z_CodiceDestinazione__c"));
            
            console.log("before dest");	
            if(responseData.destinations == null || responseData.destinations.length == 0 )
            	component.set("v.errorMessage", 'Non ci sono possibili codici destinazione per il cliente associato.');
            else{
            	var destCodes = responseData.destinations;
            	console.log("destinations: " + JSON.stringify(responseData.destinations));
            	for(var i=0; i<destCodes.length; i++){
            		console.log('element '+i + ' = '+ destCodes[i]);
            	}
            	component.set("v.destinationPicklistOptions", destCodes);
            }
        });
        $A.enqueueAction(action);
       
    },

	updateRichiestaReso: function (component) {

        var destination = component.get("v.chosenDestination");
        var resoId = component.get("v.recordId");
        
        if(destination == '')
        	component.set("v.warningMessage", "Selezionare una destinazione!");
        else{
            
	        var errorMessage = component.get("v.errorMessage");
	        console.log('destination salvataggio: '+destination);
	        var action = component.get("c.updateDestination");
            
	        action.setParams({
	            resoId: resoId,
	            destination: destination
	        });
            
	        action.setCallback(this, function (response) {
                
	            var state = response.getState();
                
	            if (!component.isValid() || state !== "SUCCESS") {
                    
	                var errors = action.getError();
	                var errorMsg = "ErrorWhileUpdating Reso: ";
                    
	                if (errors[0] && errors[0].message)
	                    errorMsg += errors[0].message;
                    
	                console.log("errorMsg: " + errorMsg);
	                console.log("state: " + state);
	                console.log("component.isValid(): " + component.isValid());
	                errorMessage = "Errore durante l\' aggiornamento della richiesta: contattare l\' amministratore del sistema";
                    
                    //07/03/2019:ABorsani:aggiunto per 23870 - anomalia su resi
                    component.set("v.warningMessage", errorMessage);
                    //
                                                            
	                return;
	            }
                
	            var responseData = response.getReturnValue();
                console.log('### updateDestination: responseData'+responseData);
                
	            var systemErrorMessage = responseData;//responseData.systemErrorMessage;
                
	            if (!$A.util.isEmpty(systemErrorMessage) && systemErrorMessage != null && systemErrorMessage != '') {
	                console.log("LC_CustomerScoringRequestHelper::insertScoringRequest::systemErrorMessage: " + systemErrorMessage);
	                var errorMsg = "Errore: " + systemErrorMessage;
	                errorMessage = "Errore durante l\' aggiornamento della richiesta: contattare l\' amministratore del sistema";
                    
                    //07/03/2019:ABorsani:aggiunto per 23870 - anomalia su resi
                    component.set("v.warningMessage", systemErrorMessage);
                    //
                    
	                return;
	            }
                
	            var resultString = responseData;
	            console.log("LC_CustomerScoringRequestHelper::insertScoringRequest::resoId: " + resoId);
	            var event = $A.get('e.force:navigateToSObject');
	            if(!event){
	                var pathArray = location.href.split( '/' );
		            var protocol = pathArray[0];
		            var host = pathArray[2];
		            var url = protocol + '//' + host;
	            	window.location.href = url+'/'+resoId;
	           	}
	            else{
	                event.setParams({
	                "recordId": resoId
	                });
	                event.fire();
	            }
	        });
	        $A.enqueueAction(action);
        }
    },
    handleCancel: function(component){

    	var event = $A.get('e.force:navigateToSObject');
    	var resoId = component.get("v.recordId");
        if(!event){
            var pathArray = location.href.split( '/' );
            var protocol = pathArray[0];
            var host = pathArray[2];
            var url = protocol + '//' + host;
        	window.location.href = url+'/'+resoId;
       	}
        else{
            event.setParams({
            "recordId": resoId
            });

            event.fire();
        }
    }
})