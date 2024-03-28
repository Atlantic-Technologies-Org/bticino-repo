/**
*	Autore:			Andrea Borsani
*	Data creazione: 19/02/2013
*	Descrizione:	Gestice tutti gli eventi per l'oggetto Contact 
*
*	Batch size: 	200 record
*
**/
trigger Contatto on Contact (after delete, after insert, after undelete, 
							after update, before delete, before insert, 
							before update) {

	if(Trigger.isBefore){ //EVENTO BI-BU
		
		if(Trigger.isInsert || Trigger.isUpdate){
			
			//25/05/2017:ABorsani:creato per forzare il primo nominativo inserito come principale
			//			CRM-634-Flag Principale - Impostare a false in fase di creazione contatto
			if(Trigger.isInsert)
				Contatto.checkNominativo(Trigger.new);
			
			Contatto.Normalizza(Trigger.new, Trigger.oldMap);
	
			
			//25/05/2017:ABorsani:spostata logica dal trigger Contact_BI_BU_Valorizza_Campi
			//			CRM-634-Flag Principale - Impostare a false in fase di creazione contatto
			Contatto.ValorizzaCampi(trigger.new, Trigger.oldMap);
			
			// Roberto 11/09/2017
			// In caso di update, se richiesta eliminazione, si verifica che ci sia più di un contatto per il 
			// cliente
			Contatto.CheckNumContatti(trigger.new, Trigger.oldMap);
			
		}else
			if(Trigger.isDelete){
		
				Contatto.checkPortalUser(Trigger.oldMap);
			}		
		
	} //if(Trigger.isBefore)
	
	if (Trigger.isAfter){	// EVENTO AU
		
		if(Trigger.isInsert){
			
			//10/10/2017:ABorsani:spostata logica dal trigger Contact AI_Privacy
			Contatto.PrivacyHandler(Trigger.new, Trigger.oldMap);
			//
			
		}else
			if(Trigger.isUpdate) { 
			
				Contatto.copyEUDataToAccount(Trigger.new, Trigger.oldMap);	
				
				// Roberto 11/09/2017
				// Esegue la cancellazione del nominativo di cui è stata richiesta l'eliminazione
				// in seguito a wf di approvazione
				// 22/09/2017 Roberto Disattivata la chiamata per incompatibilità con la gestione del WF
				//Contatto.EliminaSuRichiesta(Trigger.new, Trigger.oldMap);
				
				//27/11/2018:ABorsani:aggiunto per GDPR - Parte I
				Contatto.PrivacyHandler(Trigger.new, Trigger.oldMap);
				//
			}
	}
	
}