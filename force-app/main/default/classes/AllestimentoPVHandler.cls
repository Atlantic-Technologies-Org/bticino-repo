public class AllestimentoPVHandler {
	public static void onAfterDelete(Map<Id, Z_AllestimentoPV__c> triggerOldMap){
        system.debug('[AllestimentoPVHandler][onAfterDelete] '+JSON.serialize(triggerOldMap));
        deleteChildRecords(triggerOldMap);
    }
    
    private static void deleteChildRecords(Map<Id, Z_AllestimentoPV__c> allestMap){
        system.debug('[AllestimentoPVHandler][deleteChildRecords] allestMap: ' + JSON.serialize(allestMap));
        List<Z_ProdottoAllestimento__c> prodotti2del = [SELECT Id, Name FROM Z_ProdottoAllestimento__c WHERE Z_AllestimentoPuntoVendita__c=null OR Z_AllestimentoPuntoVendita__c IN :allestMap.keySet()];
        system.debug('[AllestimentoPVHandler][deleteChildRecords] prodotti2del: '+JSON.serialize(prodotti2del));
        delete prodotti2del;
    }
}