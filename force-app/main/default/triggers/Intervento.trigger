/**
*	Autore:			Andrea Borsani
*	Data creazione: 27/01/2015
*	Descrizione:	Gestisce gli automatismi per l'oggetto Z_Intervento__c
*
**/
trigger Intervento on Z_Intervento__c (after delete, after insert, after undelete, 
									   after update, before delete, before insert, before update) {

	if(Trigger.isAfter){
		
		if(Trigger.isInsert || Trigger.isUpdate){
			Intervento.AggiornaCampi(Trigger.new, Trigger.oldMap);
			// Recupera il SN - Ticket 23142 (CRM-1225 - nel modulo PRIMETECH inserire il ws sul serial number)
			Intervento.RecuperaSN(Trigger.new, Trigger.oldMap);			
		}
		
	}else{
		
		
		if(Trigger.isUpdate){
		
			//15/03/2019:ABorsani:spostato dal trigger Intervento_BU_RifiutoApprovazione
			//			 per 22013 - ODS gestiti da Primetech
			Intervento.RifiutoApprovazione(Trigger.new, Trigger.oldMap);
			//
		}
	}
	
}