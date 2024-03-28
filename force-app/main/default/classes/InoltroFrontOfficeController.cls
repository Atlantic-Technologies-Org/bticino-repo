/**
 * Created by mmarinelli on 30/10/2020.
 */

global class InoltroFrontOfficeController {
    @AuraEnabled
    public static String getUserId(){
        return UserInfo.getUserId();
    }
    @AuraEnabled
    public static Case getCase(String recordId){ 
        return [SELECT Id,Z_Esigenza_Cliente__c,OwnerId,Tipo__c,Sistemi__c,StatoPrev__c FROM Case WHERE Id=:recordId];
    }
    @AuraEnabled
    public static void clonaRecordApex(String recordId,String codaId,String esiCli, Boolean statoPrev){

        Case originalCasePre =  [SELECT Id,Tipo__c,Z_Caso_Servizio__c,Sistemi__c, Quantita__c FROM Case WHERE Id =:recordId];

        List<Id> idToClone = new List<Id>();
        idToClone.add(recordId);
        List<Case> sObjectsCloned = cloneHelper.methodClone('Case', idToClone);

        List<RecordType> rt = [SELECT Id FROM RecordType WHERE DeveloperName ='Caso_TipoRecord_GestioneTkt' AND SobjectType='Case' AND IsActive=true];

        Case clonedCase = sObjectsCloned[0];
        clonedCase.OwnerId = codaId;
        clonedCase.Status = 'Da Assegnare';
        clonedCase.ParentId = recordId;
        clonedCase.Z_Esigenza_Cliente__c = esiCli;
        clonedCase.statoPrev__c = statoPrev;
        clonedCase.Origin = 'BT STC';
        clonedCase.Z_Utente_Finale_RagSoc__c = 'Ticket inoltrato da BO';
        clonedCase.AccountId = null;
        clonedCase.Z_NumQuadriLoc__c = originalCasePre.Quantita__c;
        if(originalCasePre.Tipo__c == 'My Home' && originalCasePre.Sistemi__c == 'Videocifonia'){clonedCase.Z_Caso_Servizio__c='Preventivi Video';}
        else if(originalCasePre.Tipo__c == 'My Home' && originalCasePre.Sistemi__c != 'Videocifonia'){clonedCase.Z_Caso_Servizio__c='Preventivi My Home';}
        else if(originalCasePre.Tipo__c == 'Quadri'){clonedCase.Z_Caso_Servizio__c='Preventivi Quadri';}
        if(!rt.isEmpty()){clonedCase.RecordTypeId = rt[0].Id;}
        insert clonedCase;
        
        
        Case originalCase = [SELECT Id,Status,Z_Esigenza_Cliente__c FROM Case WHERE Id=:recordId];
        originalCase.Status = 'Inoltra a FO';
        originalCase.Z_Esigenza_Cliente__c = esiCli;
        update originalCase;

       
        clonedCase.AccountId = null;
        update clonedCase;
        //ticket.OwnerId = codaId;update ticket;
    }
    @AuraEnabled
    public static List<PicklistValuesController.PickListValues> getQueue(String tipoCaso,String sistemi) {
        Map<String,String> mapCodaOggetto = new Map<String,String>();
        Map<String,String> mapIdCoda = new Map<String,String>();
        Map<String,String> mapIdOggetto = new Map<String,String>();

        System.debug('tipoCaso: ' + tipoCaso);
        System.debug('sistemi: ' + sistemi);
        
        List<PicklistValuesController.PickListValues> resultList = new List<PicklistValuesController.PickListValues>();

        List<CaseServizioCode__mdt> listTot = new List<CaseServizioCode__mdt>();
        if(tipoCaso=='My Home' && sistemi=='Videocitofonia'){
            listTot = [SELECT Id,Servizio__c,Oggetto__c,Coda__c FROM CaseServizioCode__mdt WHERE Oggetto__c = 'FO Preventivazione Videocitofonia'];
        }
        else if(tipoCaso=='My Home' && sistemi!='Videocitofonia'){
            listTot = [SELECT Id,Servizio__c,Oggetto__c,Coda__c FROM CaseServizioCode__mdt WHERE Oggetto__c = 'FO Preventivazione My Home'];
        }
        else if(tipoCaso=='Quadri'){
            listTot = [SELECT Id,Servizio__c,Oggetto__c,Coda__c FROM CaseServizioCode__mdt WHERE Oggetto__c = 'FO Preventivazione Quadri/Automazione'];
        }
        //List<CaseServizioCode__mdt> listTot = [SELECT Id,Servizio__c,Oggetto__c,Coda__c FROM CaseServizioCode__mdt];
        for(CaseServizioCode__mdt myCsc : listTot){
            mapCodaOggetto.put(myCsc.Coda__c,myCsc.Oggetto__c);
        }

        List<Group> listQueue = [SELECT Id,Name,DeveloperName FROM Group WHERE Name IN: mapCodaOggetto.keySet() AND Type='Queue'];


        for(Group myGroup : listQueue){
            mapIdCoda.put(myGroup.Id,myGroup.Name);
            //resultList.add(new PicklistValuesController.PicklistValues(myGroup.Id,myGroup.Name));
        }
        System.debug('mapIdCoda: ' + mapIdCoda);

        for(String myId : mapIdCoda.keySet()){
            if(mapCodaOggetto.containsKey(mapIdCoda.get(myId))){
                resultList.add(new PicklistValuesController.PicklistValues(myId,mapCodaOggetto.get(mapIdCoda.get(myId))));
            }
        }
        System.debug('resultList: ' + resultList);
        return resultList;
    }
}