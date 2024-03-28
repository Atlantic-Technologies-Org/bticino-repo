/**
*	Autore:			Andrea Borsani
*	Data creazione: 13/01/2014
*	Descrizione:	Trigger che gestisce tutti gli eventi per l'oggetto Z_PortalUser__c
*
**/
trigger PortalUser on Z_PortalUser__c (after delete, after insert, after undelete, 
after update, before delete, before insert, before update) {

	if(Trigger.isDelete && Trigger.isBefore){
		
		PortalUser.BloccaCancellazione(Trigger.oldMap);
		
	}
	
}