/**
 * Created by ftrapani on 07/01/2021.
 */

global class Batch_BonificaOli implements Database.Batchable<SObject>, Database.Stateful {
    global Database.Querylocator start(Database.BatchableContext bc) {
        String query = 'SELECT Id, OliByRows__c, OliByRows2__c,OliByPrev__c FROM OpportunityLineItem where CreatoDaWizard__c=true';
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext bc, List<OpportunityLineItem> oliList){

        Map<Id,List<String> > oliRowsMap = new Map<Id,List<String>>();
        Set<String> idSet = new Set<String>();
        List<OpportunityLineItem> processedOli = new List<OpportunityLineItem>();
        for(OpportunityLineItem oli : oliList){
            System.Debug('Batch_BonificaOli oli.OliByPrev__c '+ oli.OliByPrev__c);
            if(String.isBlank(oli.OliByPrev__c)){
                List<String> righePreventivoList = new List<String>();
                System.Debug('Batch_BonificaOli oli.OliByRows__c '+ oli.OliByRows__c);
                if(String.isNotBlank(oli.OliByRows__c)){
                    righePreventivoList = (oli.OliByRows__c.split('-'));
                    if(String.isNotBlank(oli.OliByRows2__c)){
                        righePreventivoList.addAll(oli.OliByRows2__c.split('-'));
                    }
                    idSet.addAll(righePreventivoList);
                    oliRowsMap.put(oli.Id,righePreventivoList);
                    processedOli.add(oli);
                }
                System.Debug('Batch_BonificaOli righePreventivoList '+ righePreventivoList);
                System.Debug('Batch_BonificaOli oliRowsMap '+ oliRowsMap);
            }

        }

        System.Debug('Batch_BonificaOli idSet '+ idSet);
        System.Debug('Batch_BonificaOli oliRowsMap '+ oliRowsMap);

        Map<Id,Id> rowPrevMap = new Map<Id,Id>();
        if(oliRowsMap.values()!=null){
            for(Z_RigaOfferta__c riga  : [SELECT Z_Offerta__c FROM Z_RigaOfferta__c WHERE Id in:idSet]){
                rowPrevMap.put(riga.Id,riga.Z_Offerta__c);
            }
        }
        if(rowPrevMap.size()>0){
            List<OpportunityLineItem> oliToUpdate = new List<OpportunityLineItem>();
            for(OpportunityLineItem oli : processedOli){

                String oliByPrev = '';
                for(Id rowId : oliRowsMap.get(oli.Id)){
                    if(!oliByPrev.contains(rowPrevMap.get(rowId)+'-')){
                        oliByPrev=rowPrevMap.get(rowId)+'-';
                    }

                }
                if(String.isNotBlank(oliByPrev)){
                    oli.OliByPrev__c = oliByPrev;
                    oliToUpdate.add(oli);
                }
            }

            if(oliToUpdate.size()>0){
                update oliToUpdate;
            }
        }

    }

    global void finish(Database.BatchableContext bc){}
}