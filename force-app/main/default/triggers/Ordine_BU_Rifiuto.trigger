/**
* 	Autore: Andrea Borsani
*	Data: 08/09/2011
*	Descrizione: Richiama un processo di approvazione fittizio quando l'ordine viene rifiutato
*
*	Batch size: 200 record
**/
trigger Ordine_BU_Rifiuto on Z_Ordine__c (after update) {
		
	Map<Id,Z_Ordine__c> mapOld = Trigger.oldMap;
	
	for(Z_Ordine__c ord : Trigger.new)
		if(ord.Z_Stato__c=='Rifiutato' && mapOld.get(ord.id).Z_Stato__c=='In Approvazione' 
    		&& ord.Z_Rifiuto_Definitivo__c){
    		
	        Approval.ProcessSubmitRequest req1 = new Approval.ProcessSubmitRequest();
			req1.setObjectId(ord.id);
			Approval.ProcessResult result = Approval.process(req1);
	        
	    }
}