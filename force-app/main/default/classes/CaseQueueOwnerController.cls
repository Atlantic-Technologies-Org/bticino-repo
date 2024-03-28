/**
 * Created by mmarinelli on 22/09/2020.
 * Test Class: CaseQueueOwnerControllerTest
 */

public class CaseQueueOwnerController {
    @AuraEnabled
    public static void saveRecord(Case ticket,String codaId){ticket.OwnerId = codaId;update ticket;}
    @AuraEnabled
    public static Case getCase(String recordId){return [SELECT Id,Z_Caso_Servizio__c,OwnerId FROM Case WHERE Id=:recordId];}
    @AuraEnabled
    public static List<PicklistValuesController.PickListValues> getQueue(String servizio){
        Map<String,String> mapCodaOggetto = new Map<String,String>();
        Map<String,String> mapIdCoda = new Map<String,String>();
        Map<String,String> mapIdOggetto = new Map<String,String>();

        List<PicklistValuesController.PickListValues> resultList = new List<PicklistValuesController.PickListValues>();


        List<CaseServizioCode__mdt> listTot = [SELECT Id,Servizio__c,Oggetto__c,Coda__c FROM CaseServizioCode__mdt WHERE Servizio__c=:servizio];
        for(CaseServizioCode__mdt myCsc : listTot){
            mapCodaOggetto.put(myCsc.Coda__c,myCsc.Oggetto__c);
        }

        List<Group> listQueue = [SELECT Id,Name,DeveloperName FROM Group WHERE Name IN: mapCodaOggetto.keySet() AND Type='Queue'];


        for(Group myGroup : listQueue){
            mapIdCoda.put(myGroup.Id,myGroup.Name);
            //resultList.add(new PicklistValuesController.PicklistValues(myGroup.Id,myGroup.Name));
        }

        for(String myId : mapIdCoda.keySet()){
            if(mapCodaOggetto.containsKey(mapIdCoda.get(myId))){
                resultList.add(new PicklistValuesController.PicklistValues(myId,mapCodaOggetto.get(mapIdCoda.get(myId))));
            }
        }
/*
        for(String myId : mapIdCoda.keySet()){
            if(mapCodaOggetto.containsKey(mapIdCoda.get(myId))){
                mapIdOggetto.put(myId,mapCodaOggetto.get(mapIdCoda.get(myId)));
            }

        }
        for(String myUltimateMapId : mapIdOggetto.keySet()){
            Map<String,String> picklistValue = new Map<String,String>();
            picklistValue.put('value',myUltimateMapId);
            picklistValue.put('label',mapIdOggetto.get(myUltimateMapId));
            resultList.add(picklistValue);
        }

*/
        return resultList;

    }
}