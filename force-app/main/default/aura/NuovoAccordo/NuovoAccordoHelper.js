({

	goToCreaHelper : function(component, event, helper) {
		var showAccStd = component.get("v.showAccStd");
        console.log('showAccStd ' + showAccStd);
		if (showAccStd)
		{
			//è a true ed è uno studio
			this.goToHelperSTD(component, event, helper);
		}
		else {
			//è a true ed è una immobiliare
			this.goToHelperIMM(component, event, helper);
		}
	},

goToHelperIMM : function(component, event, helper) {
			var recordId = component.get("v.recordId");
			var cliSel = component.get("v.cliSel");
			var showAccStd = component.get("v.showAccStd");

			console.log ('sono una immobiliare');
			//richiamo il metodo che sta nella classe
			var action = component.get('c.getLinkAccImm');

			//la action.setParams () serve per impostare i dati da passare al controller lato server
			//progId è il nome che si usa nella classe
			action.setParams({"progId":recordId,
												"cliSel":cliSel,
												"isAccStd":showAccStd
											});

			//gestione del ritorno della response
			action.setCallback(this, function(response) {
					//il getState mi dice se è andato in success o in errore.
					//QUesta variabile la usiamo per raccogliere lo stato della chiamata (ok o ko)
						var state = response.getState();

						//se è andata a buon fine la chiamata alla classe allora eseguo azioni
						if (state == 'SUCCESS'){

							//lancio di un URL dietro un pulsante
							var urlEvent = $A.get("e.force:navigateToURL");
									urlEvent.setParams({
										"url":response.getReturnValue()
									});
									urlEvent.fire();

							//per stampare a video il valore degli oggetti è necessario usare console.log (JSON.stringify.....
							console.log(JSON.stringify(response.getReturnValue()));
						} else {
							//non è andata a buon fine
							console.log('ERRORE');
						}
				}
			);
			$A.enqueueAction(action);
		},



			goToHelperSTD : function(component, event, helper) {
						var recordId = component.get("v.recordId");
						var cliSel = component.get("v.cliSel");
						var showAccStd = component.get("v.showAccStd");

						console.log ('sono uno studio progettazione');

						//richiamo il metodo che sta nella classe
						var action = component.get('c.getLinkAccStd');

						//la action.setParams () serve per impostare i dati da passare al controller lato server
						//progId è il nome che si usa nella classe
						action.setParams({"progId":recordId,
															"cliSel":cliSel,
															"isAccStd":showAccStd
														});

						//gestione del ritorno della response
						action.setCallback(this, function(response) {
								//il getState mi dice se è andato in success o in errore.
								//QUesta variabile la usiamo per raccogliere lo stato della chiamata (ok o ko)
									var state = response.getState();

									//se è andata a buon fine la chiamata alla classe allora eseguo azioni
									if (state == 'SUCCESS'){
										var createRecordEvent = $A.get("e.force:createRecord");
										var accStd = response.getReturnValue().accStudio;
										var err = response.getReturnValue().errorMsg;

										if (err != null && err != '' && err != undefined){

											console.log (err);
											component.set("v.errMsg",err);



										}
										else {


											createRecordEvent.setParams({
 														"entityApiName": "Z_Accordo_Studio__c",
														"defaultFieldValues":
																	{
																	 "Z_Studio__c":accStd.Z_Studio__c,
																	 "Z_Data_Accordo__c":accStd.Z_Data_Accordo__c,
																	 "Z_Progetto__c":accStd.Z_Progetto__c,
																	 "Z_Stato__c":accStd.Z_Stato__c,
																	 "Z_Corr_Max_Er__c":accStd.Z_Corr_Max_Er__c,
																	 "Z_Percentuale_std__c":accStd.Z_Percentuale_std__c
	     														},
											});
											createRecordEvent.fire();

											$A.get("e.force:closeQuickAction").fire()

											//per stampare a video il valore degli oggetti è necessario usare console.log (JSON.stringify.....
											console.log(JSON.stringify(response.getReturnValue()));
										}



									} else {
										//non è andata a buon fine
										console.log('ERRORE');
									}
							}
						);
						$A.enqueueAction(action);
}


})