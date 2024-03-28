/**
 * Created by mmarinelli on 10/09/2020.
 * TestClass: ChiudiFatturaCC_ControllerLightningTest
 */

public with sharing class ChiudiFatturaCC_ControllerLightning {
    @AuraEnabled
    public static Z_FatturaCC__c getFatturaCC(Id idFattura){
        return [SELECT Id, Z_Stato__c FROM Z_FatturaCC__c WHERE Id= :idFattura];
    }
    @AuraEnabled
    public static String chiudiFattura(Id idFattura){
        String ret;
        ret = FatturaCC_Handler.ApproveFattCC(idFattura);
        return ret;
    }
}