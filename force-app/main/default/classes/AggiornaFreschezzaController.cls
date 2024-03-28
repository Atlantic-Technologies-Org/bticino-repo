/**
 * Created by mmarinelli on 29/09/2020.
 * TestClass: AggiornaFreschezzaControllerTest
 */

global without sharing class AggiornaFreschezzaController {
    @AuraEnabled
    global static void aggiorna(Id recordId){
        String myIdPrefix = String.valueOf(recordId).substring(0,3);
        Case ticket = null;
        Account acc = null;

        if(myIdPrefix=='001'){
            acc = [SELECT Id,Z_Freschezza__c,Z_DataOraFreschezza__c FROM Account WHERE Id=:recordId];
        }
        else if(myIdPrefix=='500'){
            ticket = [SELECT Id,Z_Codice_Cliente__c FROM Case WHERE Id=:recordId];
            if(ticket!=null){acc = [SELECT Z_IDCliente__c, Z_DataOraFreschezza__c, Z_Freschezza__c FROM Account WHERE Z_IDCliente__c =: ticket.Z_Codice_Cliente__c];}
        }
        if(acc!=null){
            acc.Z_DataOraFreschezza__c = Datetime.now();
            acc.Z_Freschezza__c  = '1';
            update acc;
        }
    }

}