/**
*	Autore:			Andrea Borsani
*	Data creazione: 14/10/2015
*	Descrizione:	Gestisce tutti gli eventi relativi agli Accordi My Home Ready
*	 			
**/
trigger AccordoMHR on Z_AccordoMHR__c (after delete, after insert, after undelete, 
										after update, before delete, before insert, before update) {

	if(Trigger.isInsert && Trigger.isBefore){
		
		// Calcola il codice dell'accordo
		AccordoMHR.generaCodice(Trigger.new);	
		
		// Recupera il numero di unità abitative presente sul Lavoro
		AccordoMHR.setNumeroUnita(Trigger.new);
		
		// Recupera il numero di unità abitative presente sul Lavoro
		AccordoMHR.setSrlAccount(Trigger.new);
		
	}

}