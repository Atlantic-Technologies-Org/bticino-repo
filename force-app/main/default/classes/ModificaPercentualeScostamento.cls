/**
 * Created by Mattia on 23/11/2020.
 */

public with sharing class ModificaPercentualeScostamento {

    public class wrTrattativa{
        @AuraEnabled
        public Boolean isTrattativa {get;set;}
        @AuraEnabled
        public Trattativa__c tratt {get;set;}
        @AuraEnabled
        public Boolean visible {get;set;}
        @AuraEnabled
        public Boolean validApprovalProcess {get;set;}
    }

    @AuraEnabled
    public static wrTrattativa verifyTrattativa(Id recordId){
        wrTrattativa wrtrat = new wrTrattativa();
        ProcessInstanceWorkitem piw = [SELECT id,ProcessInstance.TargetObjectId, ActorId, ProcessInstance.ProcessDefinition.DeveloperName FROM ProcessInstanceWorkitem WHERE Id =:recordId];
        SObject sobj = piw.ProcessInstance.TargetObjectId.getSObjectType().newSObject();
        if(sobj instanceof Trattativa__c){
            wrtrat.isTrattativa = true;
            Id trattId = piw.ProcessInstance.TargetObjectId;
            wrtrat.tratt = [SELECT Id, Percentuale_Scostamento__c, Approvatore_1__c, Tipo_Trattativa__c FROM Trattativa__c WHERE Id =:trattId];
            Id userId = UserInfo.getUserId();
            List<Profile> administratorId = [select Id from Profile where Name = 'System Administrator'];
            wrtrat.visible = ((userId==wrtrat.tratt.Approvatore_1__c && userId==piw.ActorId) || (administratorId!=null && administratorId.size()>0 && UserInfo.getProfileId()==administratorId[0].Id) ) && wrtrat.tratt.Tipo_Trattativa__c =='05';
            Utility__c util = Utility__c.getInstance();
            wrtrat.validApprovalProcess = util.ApprovalProcessModificaScostamento__c.contains(piw.ProcessInstance.ProcessDefinition.DeveloperName);
        }else{
            wrtrat.isTrattativa = false;
            wrtrat.visible = false;
            wrtrat.validApprovalProcess = false;
        }

        System.debug(wrtrat);
        return wrtrat;
    }

    @AuraEnabled
    public static void saveTrattiva(Trattativa__c trat){
        update trat;
    }
}