/**
*   Autore:         R. Scarcali	
*   Data creazione: 27/11/2015
*   Descrizione:    verifica se ci sono dei membri campagna lockati da troppo tempo e in caso affermativo li unlocka
*
**/

global class Batch_UnlockCampaignMembers implements Database.Batchable<SObject> {

	global Database.Querylocator start(Database.BatchableContext bc) {
		Campaign__c campCS = Campaign__c.getInstance();
		datetime compareDate = datetime.now().addMinutes(- Integer.valueof(campCS.MinutiPrimaDiUnlockCM__c));
 
		system.debug('### compareDate: ' + compareDate);
		return Database.getQueryLocator([SELECT id, Z_Numero_Tentativi__c, LastModifiedDate, Z_Survey_in_Corso__c
										 FROM  CampaignMember 
										 WHERE Z_Survey_in_Corso__c = true AND LastModifiedDate < :compareDate]);
	}
	
	global void execute(Database.BatchableContext BC, List<CampaignMember> lCampaignMembers) {
		
		system.debug('### lCampaignMembers: ' + lCampaignMembers);
		
		for (CampaignMember cm : lCampaignMembers) {
			cm.Z_Survey_in_Corso__c = false;
		}
		
		update(lCampaignMembers);
		
	}
	
    global void finish(Database.BatchableContext BC) {
    	
    }
    
}