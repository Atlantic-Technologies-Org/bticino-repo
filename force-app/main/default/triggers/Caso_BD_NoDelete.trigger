/*
 * AFranzini: 18.04.2011
 * Trigger che impedisce la cancellazione dei ticket agli utenti dei profili 
 * definiti nell'impostazione personalizzata dei Casi
 */
trigger Caso_BD_NoDelete on Case (before delete) {


    Casi__c cCost = Casi__c.getInstance();
    if(cCost.BloccoCancellazione__c)
    	for(Case tkt: Trigger.Old)
    		tkt.addError('Profilo Utente non abilitato: impossibile cancellare il Ticket!'); 
    		  
 /*
    //27/03/2012:ABorsani: commentata versione precedente per gestione massiva
    
    if(trigger.isDelete) {
        Casi__c cCost = Casi__c.getInstance();
        if(cCost.BloccoCancellazione__c){        	    
           Case caso = Trigger.Old[0];
           caso.addError('Profilo Utente non abilitato: impossibile cancellare il Ticket!'); 
        }
    }
 */
}