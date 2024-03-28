/**
*	Autore:			Andrea Borsani
*	Data creazione: 08/07/2014
*	Descrizione:	Trigger che gestisce tutti gli eventi per l'oggetto Z_Codice_Master__c
*
**/
trigger CodiceMaster on Z_Codice_Master__c (after delete, after insert, after undelete, 
											after update, before delete, before insert, before update) {

	if(Trigger.isAfter && Trigger.isUpdate){	//Evento AU
		
		CodiceMaster.CalcolaPeso(Trigger.new, Trigger.oldMap);
	}
}