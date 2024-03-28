/**
*	Autore:			Andrea Borsani
*	Data creazione: 12/06/2017
*	Descrizione:	Gestisce tutti gli eventi relativi al Codice Cliente Bic Esic
*	 			
**/
trigger CodiceClienteBicEsic on Z_Codice_Cliente_Bic_Esic__c (after delete, after insert, after undelete, 
															after update, before delete, before insert,
															before update) {
    
    if(trigger.isAfter){
    	
    	if(trigger.isInsert)
    		CodiceClienteBicEsic.initCodiceCortesia(Trigger.new, Trigger.oldMap);
    	
    	if(trigger.isUpdate)
    		CodiceClienteBicEsic.initCodiceCortesia(Trigger.new, Trigger.oldMap);
    		
    } //if(trigger.isBefore)
    
}