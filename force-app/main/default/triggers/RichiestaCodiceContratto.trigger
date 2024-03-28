/**
*  Autore:			Rotatori Riccardo 
*  Data creazione: 	16/02/2016
*  Descrizione:		Gestisce tutti gli eventi relativi all'oggetto Z_RichiestaCodiceContratto__c
*
**/ 
trigger RichiestaCodiceContratto on Z_RichiestaCodiceContratto__c (after delete, after insert, after undelete, after update, 
																	before delete, before insert, before update){
																		
	//10/05/2016 - Rotatori -Modifica applicata così che l’utente vedrà un messaggio anziché la pagina bianca con la segnalazione
	if(Trigger.isAfter){
		
		if(Trigger.isInsert){
			
			Generatore_Codici_Contratto.generaNuoviCodici(Trigger.new);
		}
		
	}else{
		
		
	    if(Trigger.isInsert){
	    
	    	//09/01/2018 - MVitamia - Aggiorno il campo Z_DescServ__c con quello del Metadata	
			Generatore_Codici_Contratto.AggiornaDescrDettaglioServ(Trigger.new, Trigger.oldMap);
			//

            //SLantini::BICSWT-1008 Generazione Codici Contratto
			Generatore_Codici_Contratto.checkCodiceContrattoValues(Trigger.new);
			
		}else
			if(Trigger.isUpdate){
				
				//09/01/2018 - MVitamia - Aggiorno il campo Z_DescServ__c con quello del Metadata	
	        	Generatore_Codici_Contratto.AggiornaDescrDettaglioServ(Trigger.new, Trigger.oldMap);
	        	//
			}
		else
			if(Trigger.isDelete){
				
				//15/11/2016:ABorsani:impedisco cancellazione richieste con codici assegnati
    			Generatore_Codici_Contratto.preventDelete(Trigger.old);
    			//
			}
	}   
}