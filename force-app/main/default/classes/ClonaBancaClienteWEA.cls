/**
 * Created by ftrapani on 09/12/2019.
 */

public with sharing class ClonaBancaClienteWEA {

    @AuraEnabled
    public static List<Z_Banca_Cliente_Fatturabile__c> getListBancaCliente(Id parameterId){
        List<Z_Banca_Cliente_Fatturabile__c> returnList = [SELECT Id, Name, Z_Account__c, Z_ABI__c, Z_CAB__c, Z_CIN__c, Z_Codice_Paese__c, Z_IBAN__c, Z_Numero_Conto__c, Z_CDS__c, Z_Codice_Listino_Estero__c, Z_Stato_Banca__c, Z_Operazione__c, Z_ID_BA__c, Z_ABI_CAB__c from Z_Banca_Cliente_Fatturabile__c WHERE Z_Account__c =: parameterId ORDER BY Name DESC];
        return returnList;
    }

    @AuraEnabled
    public static List<Z_Banca_Cliente_Fatturabile__c>  cloneBancaClienteList(List<Z_Banca_Cliente_Fatturabile__c> selectedRows){
        List<Z_Banca_Cliente_Fatturabile__c> clonedRowsList = new List<Z_Banca_Cliente_Fatturabile__c>();
        try{
            for(Z_Banca_Cliente_Fatturabile__c banca : selectedRows){
                Z_Banca_Cliente_Fatturabile__c clonedRow = banca.clone(false);
                clonedRow.Z_Stato_Banca__c = false;
                clonedRowsList.add(clonedRow);
            }
            insert clonedRowsList;
        } catch (DMLException e ) {
            System.debug('errore ' + e.getMessage());
            String errorMessage = e.getMessage();
            //Integer occurence;
            if (e.getMessage().contains('FIELD_CUSTOM_VALIDATION_EXCEPTION')){
                if(e.getMessage().startsWith('FIELD_CUSTOM_VALIDATION_EXCEPTION')){ errorMessage = errorMessage.mid(0, ((errorMessage.mid(errorMessage.indexOf(('FIELD_CUSTOM_VALIDATION_EXCEPTION,') + 34), errorMessage.length())).lastIndexOf(':'))); }
                else {  errorMessage = (errorMessage.split('FIELD_CUSTOM_VALIDATION_EXCEPTION')[1]).substring(1,errorMessage.length()); }
                System.debug('errore con FIELD_CUSTOM_VALIDATION_EXCEPTION ' + errorMessage);
            } else {
                errorMessage = e.getMessage();
            }

            System.debug('errore ' + errorMessage);
            throw new aurahandledException(errorMessage);

        }

        return clonedRowsList;

    }



}