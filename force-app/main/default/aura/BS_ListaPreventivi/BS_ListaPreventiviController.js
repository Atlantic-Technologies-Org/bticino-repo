({
	doInit: function(component, evt, helper) {

	   var recordId = component.get('v.recordId');
		var action = component.get('c.preventiviList');
		action.setParams({
			'recordId' : recordId
		});
		action.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var storeResponse = response.getReturnValue();

				var action2 = component.get('c.checkTrattativa');
                		action2.setParams({
                			'preventiviList' : storeResponse,
                			'opportunityId' : recordId
                		});
                		action2.setCallback(this, function(response2) {
                			var state2 = response2.getState();
                			if (state2 === "SUCCESS") {
                				var mapTrattative = response2.getReturnValue();
                				console.log('mapTrattative ' + JSON.stringify(mapTrattative));

                				var selecetedPrevs = [];
                				for(var ind in storeResponse){
                					storeResponse[ind].defaultCheck = storeResponse[ind].Sincronizzato__c;
                					var requiredPrev = false;
                					for(var idPrev in mapTrattative){
                					    if(idPrev==storeResponse[ind].Id){
                					        requiredPrev = mapTrattative[idPrev];
                					        break;
                                        }
                                    }
                					//console.log('mapTrattative.get(storeResponse[ind].Id) ' + mapTrattative.get(storeResponse[ind].Id));
                					storeResponse[ind].requiredPrev = requiredPrev;
                					console.log('storeResponse[ind].requiredPrev' + storeResponse[ind].requiredPrev);
                					if(storeResponse[ind].Sincronizzato__c){
                					    selecetedPrevs.push(storeResponse[ind]);
                                    }
                                    if(storeResponse[ind].Moltiplicatore__c==null || storeResponse[ind].Moltiplicatore__c==undefined || storeResponse[ind].Moltiplicatore__c== ''){
                                        storeResponse[ind].Moltiplicatore__c=1;
                                    }

                				}

                				//BICSWITCHON POC 4 aggiunto controllo per opty cliente è possibile negoziare i preventivi solo per articolo
                                var optyRT = component.get('v.opty.RecordTypeDevName__c');
                                var preventiviToUpdate = [];
                                var famArtTemplateTO = component.get('v.FamArtTemplateTO');
                                 var promoKitTemplateTO = component.get('v.promoKitTemplateTO');
                                 var soloArticoli = false;

                                if(storeResponse!=null && storeResponse.length>0 && (optyRT.includes('Cliente') || (optyRT.includes('Promo') && famArtTemplateTO=='Articolo' && !promoKitTemplateTO) ) ){
                                    for(var ind in storeResponse){
                                        storeResponse[ind].NegoziatoAdArticoli__c = true;
                                        preventiviToUpdate.push(storeResponse[ind]);
                                        soloArticoli = true;
                                    }
                                    component.set('v.preventiviList',preventiviToUpdate);
                                } else {
                                    component.set('v.preventiviList',storeResponse);
                                }

                                component.set('v.soloArticoli',soloArticoli);

                                //component.set('v.preventiviList',storeResponse); //BICSWITCHON POC 4 aggiunto controllo per opty cliente
                				component.set('v.preventiviSelezionatiList',selecetedPrevs);
                				//console.log('mydeb selecetedPrevs ' + JSON.stringify(selecetedPrevs));
                				var verifyOliInProgress = false;
                				for(var ind in storeResponse){
                					if(storeResponse[ind].OliCreationInProgress__c){
                						verifyOliInProgress = true;
                						break;
                					}
                				}
                				component.set('v.verifyOliInProgress',verifyOliInProgress);
                				if(storeResponse.length==0){
                					component.set('v.goToGestisciRighe',true);
                				}
                				component.set('v.loaded',true);
                			} else if (state2 === "INCOMPLETE") {
                				// do something
                				component.set('v.loaded',true);
                			} else if (state2 === "ERROR") {
                				let errors = response.getError();
                				let message = 'Unknown error'; // Default error message
                				// Retrieve the error message sent by the server
                				if(errors && Array.isArray(errors) && errors.length > 0)
                					message = errors[0].message;

                				//alert(message);
                				//$A.get("e.force:closeQuickAction").fire();
                				// 'error', 'warning', 'success', or 'info'.
                				//helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
                				console.error(message);
                				component.set('v.loaded',true);
                			}
                		});
                		$A.enqueueAction(action2);





				/*console.log('storeResponse ' + JSON.stringify(storeResponse));

				var selecetedPrevs = [];
				for(var ind in storeResponse){
					storeResponse[ind].defaultCheck = storeResponse[ind].Sincronizzato__c;
					if(storeResponse[ind].Sincronizzato__c){
					    selecetedPrevs.push(storeResponse[ind]);
                    }
                    if(storeResponse[ind].Moltiplicatore__c==null || storeResponse[ind].Moltiplicatore__c==undefined || storeResponse[ind].Moltiplicatore__c== ''){
                        storeResponse[ind].Moltiplicatore__c=1;
                    }

				}

				//BICSWITCHON POC 4 aggiunto controllo per opty cliente è possibile negoziare i preventivi solo per articolo
                var optyRT = component.get('v.opty.RecordTypeName__c');
                var preventiviToUpdate = [];
                var famArtTemplateTO = component.get('v.FamArtTemplateTO');
                 var promoKitTemplateTO = component.get('v.promoKitTemplateTO');
                 var soloArticoli = false;

                if(storeResponse!=null && storeResponse.length>0 && (optyRT.includes('Cliente') || (optyRT.includes('Promo') && famArtTemplateTO=='Articolo' && !promoKitTemplateTO) ) ){
                    for(var ind in storeResponse){
                        storeResponse[ind].NegoziatoAdArticoli__c = true;
                        preventiviToUpdate.push(storeResponse[ind]);
                        soloArticoli = true;
                    }
                    component.set('v.preventiviList',preventiviToUpdate);
                } else {
                    component.set('v.preventiviList',storeResponse);
                }

                component.set('v.soloArticoli',soloArticoli);

                //component.set('v.preventiviList',storeResponse); //BICSWITCHON POC 4 aggiunto controllo per opty cliente
				component.set('v.preventiviSelezionatiList',selecetedPrevs);
				//console.log('mydeb selecetedPrevs ' + JSON.stringify(selecetedPrevs));
				var verifyOliInProgress = false;
				for(var ind in storeResponse){
					if(storeResponse[ind].OliCreationInProgress__c){
						verifyOliInProgress = true;
						break;
					}
				}
				component.set('v.verifyOliInProgress',verifyOliInProgress);
				if(storeResponse.length==0){
					component.set('v.goToGestisciRighe',true);
				}
				component.set('v.loaded',true);*/
			} else if (state === "INCOMPLETE") {
				// do something
				component.set('v.loaded',true);
			} else if (state === "ERROR") {
				let errors = response.getError();
				let message = 'Unknown error'; // Default error message
				// Retrieve the error message sent by the server
				if(errors && Array.isArray(errors) && errors.length > 0)
					message = errors[0].message;

				//alert(message);
				//$A.get("e.force:closeQuickAction").fire();
				// 'error', 'warning', 'success', or 'info'.
				//helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
				console.error(message);
				component.set('v.loaded',true);
			}
			//BICSWITCHON POC4
			console.log('testiamo opty');
            var opty = component.get('v.opty');
            console.log('testiamo opty ' + JSON.stringify(opty));
            if(opty!= null && opty != undefined){
                component.set('v.optyPassed',true);
            }
		});
		$A.enqueueAction(action);
   },
   preventiviSelezionatiList: function(component, event, helper){ // function richiamata dalle azioni sulle checkboxes della lista
	   //console.log('change');
	   var selectedRows = [], checkboxes = component.find("checkbox");
	   if(!checkboxes) {   // Find returns zero values when there's no items
		   checkboxes = [];
	   } else if(!checkboxes.length) { // Find returns a normal object with one item
		   checkboxes = [checkboxes];
	   }
	   checkboxes
	   .filter(checkbox => checkbox.get("v.value"))    // Get only checked boxes
	   .forEach(checkbox => selectedRows.push(checkbox.get("v.name")));   // And get the labels

	   //console.log('mydeb mychecks ' + JSON.stringify(selectedRows));
	   component.set('v.preventiviSelezionatiList',selectedRows);
	},
	overRender : function(component,event,helper){
 	   helper.responsiveCSSBS(component, event, helper);

    },
   // BICSWITCHON
   checkMoltiplicatore : function(component, event, helper){
        var listaprev = component.get('v.preventiviSelezionatiList');
        var countMoltiicatoriNull = 0;
        for(var x in listaprev){
            console.log('prev' + JSON.stringify(listaprev[x]));
            if(listaprev[x].Moltiplicatore__c == null || listaprev[x].Moltiplicatore__c == '' || listaprev[x].Moltiplicatore__c <= 0 ){
                console.log();
                countMoltiicatoriNull++;
                component.set('v.moltiplicatoriNull',true);
            }
        }
        if(countMoltiicatoriNull == 0){
            component.set('v.moltiplicatoriNull',false);
        }
   }

})