/**
*	Autore:			Andrea Borsani
*	Data creazione: 24/07/2013
*	Descrizione:	trigger che gestisce tutti gli eventi per l'oggetto Z_Segnalazioni_Mercato__c
*
**/
trigger SegnalazioniMercato on Z_Segnalazioni_Mercato__c (
									after delete, after insert, after undelete, 
									after update, before delete, before insert, 
									before update) {

	if(Trigger.isBefore && (Trigger.isInsert || Trigger.isUpdate)){
		
		//05/11/2013:ABorsani:creato metodo
		SegnalazioniMercato.ValorizzaCampi(Trigger.new, Trigger.oldMap);
		
		//13/12/2016:ABorsani:spostato da trigger SegnalazioneMercato_BI_BU_Controllo_Installatore
		SegnalazioniMercato.Controllo_Installatore(Trigger.new, Trigger.oldMap);
	}

	if(Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate)){
		
		//Verifica se il record dovrà essere condiviso manualmente
		SegnalazioniMercato.ManualSharing(Trigger.new, Trigger.oldMap);
		
	} //if(Trigger.isAfter && Trigger.isUpdate)

}