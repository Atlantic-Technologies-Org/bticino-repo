/**
 * Created by ftrapani on 20/01/2020.
 */

global class BatchUpdateIsActiveProduct implements Database.Batchable<sObject> {

    global Set<Id> oliIdSet;

    global BatchUpdateIsActiveProduct(Set<Id> setOlIdFromTrigger) {

        oliIdSet = setOlIdFromTrigger;

    }

    global Database.QueryLocator start(Database.BatchableContext context) {
        //return Database.getQueryLocator([SELECT OpportunityId, OliType__c, ScontoFinale__c FROM OpportunityLineItem WHERE Id in:oliIdSet]);

        return Database.getQueryLocator([SELECT Id, NotActiveProduct__c, isNotActiveProduct4Rollup__c, OpportunityId FROM OpportunityLineItem WHERE Id IN: oliIdSet]);
    }

    global void execute(Database.BatchableContext context, List<sObject> scope) {
        List<OpportunityLineItem> oliList = scope;
        if(oliList.size()>0){
            List<OpportunityLineItem> oliToUpdate = new List<OpportunityLineItem>();
            for(OpportunityLineItem oli : oliList) {
                if(String.isNotBlank(oli.NotActiveProduct__c)){

                    oli.isNotActiveProduct4Rollup__c = true;
                } else {

                    oli.isNotActiveProduct4Rollup__c = false;
                }
                oliToUpdate.add(oli);
                system.debug('updateField4Rollup NotActiveProduct4Rollup__c ' + oli.isNotActiveProduct4Rollup__c);
            }

            Database.SaveResult[] updOliList = Database.update(oliToUpdate, false);
        }
    }

    global void finish(Database.BatchableContext context) {

    }
}