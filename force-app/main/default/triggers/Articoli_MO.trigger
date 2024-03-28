/**
*	Autore:			Andrea Borsani
*	Data creazione: 28/09/2012
*	Descrizione:	Trigger che gestisce tutti gli eventi per l'oggetto Z_Articoli_MO__c 
*
**/
trigger Articoli_MO on Z_Articoli_MO__c (after delete, after insert, after undelete, 
										 after update, before delete, before insert, before update) {

	if(Trigger.isInsert && Trigger.isAfter){
	
		System.debug('$$$ !VariabiliStatiche.runSelMO_Articoli '+!VariabiliStatiche.runSelMO_Articoli+
					' - !VariabiliStatiche.runClonazione '+!VariabiliStatiche.runClonazione+
					' - VariabiliStatiche.runSelezioneArticoliMO '+VariabiliStatiche.runSelezioneArticoliMO+
					' - VariabiliStatiche.stopCalloutWsSconti '+VariabiliStatiche.stopCalloutWsSconti);
						
		//Determino lo sconto per gli articoli MO
		if(!VariabiliStatiche.runSelMO_Articoli && !VariabiliStatiche.runClonazione && 
			VariabiliStatiche.runSelezioneArticoliMO && !VariabiliStatiche.stopCalloutWsSconti){
			
			//Invoco il metodo 
			Callout_ArticoliMO.WS_Sconto(Trigger.newMap.keySet());
		}
	} //if(Trigger.isInsert && Trigger.isAfter)
}