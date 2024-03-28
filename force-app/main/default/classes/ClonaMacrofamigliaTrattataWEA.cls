/**
 * Created by ftrapani on 09/12/2019.
 */
public with sharing class ClonaMacrofamigliaTrattataWEA {

    @AuraEnabled
    public static List<Z_Macrofamiglia_Fatturata__c> getListMacrofamiglie(Id parameterId){
        List<Z_Macrofamiglia_Fatturata__c> returnList = [SELECT Id, Name, Z_Account__c, Z_Account__r.Name, Z_Macrofamiglia__c, Z_Causale_Resa__c, Z_CdS__c, Z_Codice_FTC__c, Z_Codice_Listino__c, Z_Condizioni_Pagamento__c, Z_Declassificata__c, Z_Descrizione_Causale_Resa__c, Z_FTC_Assegnato__c, Z_FTC_Principale__c, Z_Fatturazione_Centralizzata__c, Z_Fido__c, Z_Stato_MacroFam__c, Z_Sconto_Cassa__c, Z_Settimana_Scadenza_OM__c, Z_Operazione__c, Z_FTC_Completo__c from Z_Macrofamiglia_Fatturata__c WHERE Z_Account__c =: parameterId ORDER BY Name DESC];
        return returnList;
    }

    @AuraEnabled
    public static List<Z_Macrofamiglia_Fatturata__c>  cloneMacrofamiglieList(List<Z_Macrofamiglia_Fatturata__c> selectedRows){
        List<Z_Macrofamiglia_Fatturata__c> clonedRowsList = new List<Z_Macrofamiglia_Fatturata__c>();
        try{

            for(Z_Macrofamiglia_Fatturata__c macro : selectedRows){
                Z_Macrofamiglia_Fatturata__c clonedRow = macro.clone(false);
                clonedRow.Z_Stato_MacroFam__c = false;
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