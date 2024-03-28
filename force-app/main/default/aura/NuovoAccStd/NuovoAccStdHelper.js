({
	getThisCliCoin : function(component, event, helper) {
		//funzione che richiama la classe apex AccordiStudio_NuovoAccStd che contiene la select per il recuepro dei dati
		console.log(component.get('v.showAccStd'));
		//Verifico se è un accordo studio e un accorod immobiliare
		var action;
		if (component.get('v.showAccStd'))
		{
			action = component.get('c.getCliAccStd');
		}		else {
			action = component.get('c.getCliAccImm');
		}
		//richiamo il metodo che sta nella classe
		//var action = component.get('c.getCliAccStd');

		//la action.setParams () serve per impostare i dati da passare al controller lato server
		//progId è il nome che si usa nella classe
		action.setParams({"progId":component.get("v.recordId")});

		//gestione del ritorno della response
		action.setCallback(this, function(response) {
				//il getState mi dice se è andato in success o in errore.
				//QUesta variabile la usiamo per raccogliere lo stato della chiamata (ok o ko)
					var state = response.getState();

					//se è andata a buon fine la chiamata alla classe allora eseguo azioni
					if (state == 'SUCCESS'){
						if(response.getReturnValue().length==0){
							if (component.get('v.showAccStd')){
								component.set('v.errorMessage','Nessun cliente coinvolto idoneo alla creazione di un Accordo Studio');
							}
							else {
								component.set('v.errorMessage','Nessun cliente coinvolto idoneo alla creazione di un Accordo Immobilare');
							}
						} else {
							component.set('v.cliCoinList', response.getReturnValue());
						}

						//per stampare a video il valore degli oggetti è necessario usare console.log (JSON.stringify.....
						console.log(JSON.stringify(response.getReturnValue()));
					} else {
						//non è andata a buon fine
						console.log('ERRORE');
					}
			}
		);
		$A.enqueueAction(action);
	}
})