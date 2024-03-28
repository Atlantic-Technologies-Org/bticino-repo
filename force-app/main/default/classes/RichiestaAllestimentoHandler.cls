public class RichiestaAllestimentoHandler {
	public static void onAfterDelete(Map<Id, Z_RichiestaAllestimento__c> triggerOldMap){
        system.debug('[RichiestaAllestimentoHandler][onAfterDelete] '+JSON.serialize(triggerOldMap));
        deleteChildRecords(triggerOldMap);
    }
    
    private static void deleteChildRecords(Map<Id, Z_RichiestaAllestimento__c> raMap){
        system.debug('[RichiestaAllestimentoHandler][deleteChildRecords] raMap: ' + JSON.serialize(raMap));
        List<Z_ProdottoAllestimento__c> prodotti2del = [SELECT Id, Name FROM Z_ProdottoAllestimento__c WHERE Z_AllestimentoPuntoVendita__c=null];
        system.debug('[RichiestaAllestimentoHandler][deleteChildRecords] prodotti2del: '+JSON.serialize(prodotti2del));
        delete prodotti2del;
    }
}