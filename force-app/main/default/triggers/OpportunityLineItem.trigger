//Test Class: TEST_OpportunityLineItem
trigger OpportunityLineItem on OpportunityLineItem (after insert, after update) {
    if(Trigger.isAfter){
        if(Trigger.isUpdate){
            OpportunityLineItemHandler.verifyScontoFinaleCallFuture(Trigger.new,Trigger.oldMap);
        }
        if(Trigger.isInsert){
            OpportunityLineItemHandler.verifyScontoFinaleCallFuture(Trigger.new,null);
            /*
            if(VariabiliStatiche.skipForUpsertOli){
                Set<Id> initialOptyIdSet = new Set<Id>();
                Set<Id> initialOliIdSet = new Set<Id>();
                for(OpportunityLineItem oli : trigger.New){
                    initialOptyIdSet.add(oli.OpportunityId);
                    initialOliIdSet.add(oli.Id);
                }
                OpportunityLineItemHandler.verifyScontoFinaleAlwaysFuture(initialOptyIdSet,initialOliIdSet);
            } else {
                OpportunityLineItemHandler.verifyScontoFinaleCallFuture(Trigger.new,null);
            }*/

        }
    }
}