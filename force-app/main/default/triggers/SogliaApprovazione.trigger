/**
*	Autore:			Andrea Borsani
*	Data creazione: 03/09/2018
*	Descrizione:	Esegue le logiche per l'oggetto Z_Soglia_Approvazione__c
*
**/
trigger SogliaApprovazione on Z_Soglia_Approvazione__c (after delete, after insert, after undelete, after update,
														before delete, before insert, before update) {
    
    if(Trigger.isBefore){
    	
    	if(Trigger.isInsert){
    		
    		SogliaApprovazione_Handler.checkDuplicati(Trigger.new, Trigger.oldMap);
    		
    	}else
			if(Trigger.isUpdate){
				
				SogliaApprovazione_Handler.checkDuplicati(Trigger.new, Trigger.oldMap);
			}
    }
    
}