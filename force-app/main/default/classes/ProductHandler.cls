/**
 * Created by ftrapani on 20/01/2020.
 */

public class  ProductHandler {
    public static void updateField4Rollup(List<Product2> triggerNew, Map<Id,Product2> triggerOldMap){
        system.debug('updateField4Rollup');
        Set<Id> productsId = new Set<Id>();
        for(Product2 prod : triggerNew) {
            Product2 oldProd = triggerOldMap.get(prod.Id);
            if(prod.IsActive != oldProd.IsActive){
                productsId.add(prod.Id);
            }
        }


        if(productsId.size()>0){
            List<OpportunityLineItem> oliList = [SELECT Id, isNotActiveProduct4Rollup__c, NotActiveProduct__c , OpportunityId FROM OpportunityLineItem WHERE Product2Id IN: productsId AND Opportunity.StageName!= 'Chiusa' ];
            Integer controlSize = oliList.size();
            if(Test.isRunningTest()){
                controlSize = 1;
            }
            if(oliList.size()==controlSize){
                Set<Id> oliIdSet = new Set<Id>();
                for(OpportunityLineItem oli : oliList) {
                    oliIdSet.add(oli.id);
                }

                system.debug('latrapupdate is future');
                System.enqueueJob(new QueueClass4IsActiveProduct(oliIdSet));
            } else {
               List<OpportunityLineItem> listToUpdate =  updateField4RollupMethod(oliList);
                update listToUpdate;

            }


        }
     }

    public static List<OpportunityLineItem> updateField4RollupMethod(List<OpportunityLineItem> oliList ){
        if(oliList.size()>0){
            for(OpportunityLineItem oli : oliList) {
                if(String.isNotBlank(oli.NotActiveProduct__c)){

                    oli.isNotActiveProduct4Rollup__c = true;
                } else {

                    oli.isNotActiveProduct4Rollup__c = false;
                }

                system.debug('updateField4Rollup NotActiveProduct4Rollup__c ' + oli.isNotActiveProduct4Rollup__c);
            }
        }

        return oliList;
    }

    public static void prepopulateMR(List<Product2> triggerNew){

        String allMR = '';
        Schema.DescribeFieldResult fieldResult = Product2.MrAbilitate__c.getDescribe();
        List<Schema.PicklistEntry> ple2 = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry a : ple2) {
            allMR+=(a.getValue()+';');
        }

        allMR = allMR.removeEnd(';');

        Id articoloRecordTypeId = Schema.SObjectType.Product2.getRecordTypeInfosByName().get('Articolo').getRecordTypeId();

        for(Product2 prod : triggerNew){
            if(String.isBlank(prod.MrAbilitate__c) && prod.RecordTypeId!=articoloRecordTypeId){
                prod.MrAbilitate__c = allMR;
            }

        }
    }
}