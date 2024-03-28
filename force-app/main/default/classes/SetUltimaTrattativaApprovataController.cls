/**
 * Created by Mattia on 15/03/2021.
 */

public with sharing class SetUltimaTrattativaApprovataController {

    @AuraEnabled
    public static String setUltimaTrattativa(String recordId){
        String idProfile = UserInfo.getProfileId();
        String profileName = [SELECT id, Name FROM Profile WHERE Id = :idProfile].Name;
        Utility__c util = Utility__c.getInstance();
        Opportunity opty = [SELECT id, Name, CloseDate, StageName,BloccoCreazioneTrattativa__c, OwnerId, Owner.Z_Coordinatore__c,DataUltimoOrdine__c FROM Opportunity WHERE Id =:recordId];
        System.debug('test opportunity ' + opty);
        if(!util.ProfiliAbilitatiBloccoCreazioneTrat__c.contains(profileName) && opty.OwnerId != UserInfo.getUserId() && opty.Owner.Z_Coordinatore__c != UserInfo.getUserId()){
            return Label.ErroreBloccoCreazioneTrattative;
        }else{

            List<Trattativa__c> listTratt = [SELECT id, Name,Data_Approvazione__c FROM Trattativa__c WHERE Opportunita__c =:recordId and Data_Approvazione__c!= null ORDER BY Data_Approvazione__c desc];

            Boolean modify = false;
            if(!listTratt.isEmpty() && !opty.BloccoCreazioneTrattativa__c){
                opty.BloccoCreazioneTrattativa__c=true;
                //opty.BloccaOpportunity__c=true;//BICSWITCHON POC4 MRicotta Segnalazione $$$
                modify = true;
                if(!opty.StageName.contains('Chius')){
                    opty.CloseDate=System.today();
                    opty.StageName='Chiusa';
                }
            }else if(opty.BloccoCreazioneTrattativa__c){
                return Label.ImpossibileEffettuareBlocco;
            }

            if(modify){
                try{
                    update opty;
                }catch (Exception ex){
                    String error = ex.getMessage();
                    System.debug('Errore ' + error);
                    List<String> listaError = error.split('FIELD_CUSTOM_VALIDATION_EXCEPTION,');
                    String errorShow = listaError[1].replace(': []','');
                    return errorShow;
                }

            }else{
                return Label.NessunaTrattativaPresente;
            }
            return null;
        }
    }
}