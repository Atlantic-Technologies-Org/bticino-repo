/**
 * Created by Mattia on 07/04/2021.
 */

public with sharing class Batch_BonificaRegione implements Database.Batchable<SObject>, Database.Stateful{

    public Iterable<SObject> start(Database.BatchableContext param1) {
        return Database.getQueryLocator('SELECT id, AccountId,Account.BillingState, Regione__c, CreatedDate from Opportunity where Regione__c = null and AccountId != null ');
    }

    public void execute(Database.BatchableContext param1, List<SObject> optyList) {
        OpportunityHandler.setRegione(optyList);
        System.debug(optyList);
        VariabiliStatiche.skipForAggCheckOpty = true;
        VariabiliStatiche.skipForNegoziazione = true;
        update optyList;
    }

    public void finish(Database.BatchableContext param1) {
    }


}