/**
 * Created by Mattia on 04/01/2021.
 * BICSWT-992
 */

public without sharing class ModificaDaCumulare {
    public class wrTrattativa{
        @AuraEnabled
        public Boolean isTrattativa {get;set;}
        @AuraEnabled
        public Trattativa__c tratt {get;set;}
        @AuraEnabled
        public Boolean visible {get;set;}
        @AuraEnabled
        public String errorMessage {get;set;}

    }

    @AuraEnabled
    public static wrTrattativa verifyTrattativa(Id recordId){
        wrTrattativa wrtrat = new wrTrattativa();
        if(recordId.getSobjectType().newSObject() instanceof Trattativa__c){
            wrtrat.isTrattativa = true;
            wrtrat.tratt = [SELECT Id, Da_cumulare__c,Tipo_Trattativa__c, Modalita_Recupero__c, Fase__c FROM Trattativa__c WHERE Id =:recordId];
            String profileName = [SELECT Name from Profile WHERE Id=:UserInfo.getProfileId()].Name;

            Utility__c util = Utility__c.getInstance();
            List<Profile> administratorId = [select Id from Profile where Name = 'System Administrator'];
            wrtrat.visible = false;
            if (wrtrat.tratt.Fase__c == '05' && wrtrat.tratt.Tipo_Trattativa__c == '06' && (wrtrat.tratt.Modalita_Recupero__c == 'MR04' || wrtrat.tratt.Modalita_Recupero__c == 'MR01')) {
                if (wrtrat.tratt.Modalita_Recupero__c == 'MR01') {
                    List<Z_Codici_Master_Trattative__c> listCodiciCumulo = [SELECT id FROM Z_Codici_Master_Trattative__c WHERE Trattativa__c = :wrtrat.tratt.Id];

                    if (listCodiciCumulo != null && listCodiciCumulo.size() == 0) {
                        wrtrat.visible = (util.ProfiliAbilitatiDaCumulare__c.contains(profileName) || (administratorId!=null && administratorId.size()>0 && UserInfo.getProfileId()==administratorId[0].Id));                    }
                }
                if (wrtrat.tratt.Modalita_Recupero__c == 'MR04' && wrtrat.tratt.Da_cumulare__c) {
                    wrtrat.visible = (util.ProfiliAbilitatiDaCumulare__c.contains(profileName) || (administratorId!=null && administratorId.size()>0 && UserInfo.getProfileId()==administratorId[0].Id));
                }


            }

            if(!wrtrat.visible){
                wrtrat.errorMessage = Label.ModificaDaCumulareNonDisponibiile;
            }

        }else {
            ProcessInstanceWorkitem piw = [SELECT id,ProcessInstance.TargetObjectId, ActorId, ProcessInstance.ProcessDefinition.DeveloperName FROM ProcessInstanceWorkitem WHERE Id = :recordId];
            SObject sobj = piw.ProcessInstance.TargetObjectId.getSObjectType().newSObject();
            if (sobj instanceof Trattativa__c) {
                wrtrat.isTrattativa = true;
                wrtrat.errorMessage = '';
                Id trattId = piw.ProcessInstance.TargetObjectId;
                wrtrat.tratt = [SELECT Id, Da_cumulare__c, Approvatore_1__c, Tipo_Trattativa__c, Modalita_Recupero__c FROM Trattativa__c WHERE Id = :trattId];
                Id userId = UserInfo.getUserId();
                List<Profile> administratorId = [select Id from Profile where Name = 'System Administrator'];
                wrtrat.visible = false;
                if (wrtrat.tratt.Tipo_Trattativa__c == '06' && (wrtrat.tratt.Modalita_Recupero__c == 'MR04' || wrtrat.tratt.Modalita_Recupero__c == 'MR01')) {
                    if (wrtrat.tratt.Modalita_Recupero__c == 'MR01') {
                        List<Z_Codici_Master_Trattative__c> listCodiciCumulo = [SELECT id FROM Z_Codici_Master_Trattative__c WHERE Trattativa__c = :wrtrat.tratt.Id];

                        if (listCodiciCumulo != null && listCodiciCumulo.size() == 0) {
                            wrtrat.visible = ((userId == wrtrat.tratt.Approvatore_1__c && userId == piw.ActorId) || (administratorId != null && administratorId.size() > 0 && UserInfo.getProfileId() == administratorId[0].Id));
                        }
                    }
                    if (wrtrat.tratt.Modalita_Recupero__c == 'MR04' && wrtrat.tratt.Da_cumulare__c) {
                        wrtrat.visible = ((userId == wrtrat.tratt.Approvatore_1__c && userId == piw.ActorId) || (administratorId != null && administratorId.size() > 0 && UserInfo.getProfileId() == administratorId[0].Id));
                    }
                }
            } else {
                wrtrat.isTrattativa = false;
                wrtrat.visible = false; 

            }
        }

        System.debug(wrtrat);
        return wrtrat;
    }

    @AuraEnabled
    public static void saveTrattiva(Trattativa__c trat){
        if (trat.Modalita_Recupero__c == 'MR04' && !trat.Da_cumulare__c && trat.Fase__c == '05') {
            trat.Erogazione_Terminata__c = true;
            trat.Fatturato_Completato__c = true;
        }
        update trat;
    }

}