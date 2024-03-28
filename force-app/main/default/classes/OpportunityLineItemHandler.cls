public class OpportunityLineItemHandler {

    public static void verifyScontoFinaleCallFuture(List<OpportunityLineItem> triggerNew, Map<Id,OpportunityLineItem> triggerOldMap) {
        //system.debug('processed verifyScontoFinaleCallFuture ' + triggerNew );
        //Set<Id> initialOptyIdSet = new Set<Id>();
        //for(OpportunityLineItem oli : triggerNew){
        //    initialOptyIdSet.add(oli.OpportunityId);
        //}


        //List<Opportunity> optyList = [SELECT Id, OliCreationInProgress__c FROM Opportunity WHERE Id in:initialOptyIdSet];
        //Map<Id,Boolean> idInProgressOptyMap = new Map<Id,Boolean>();
       /* for(Opportunity opty : optyList){
            idInProgressOptyMap.put(opty.Id,opty.OliCreationInProgress__c);
        }*/

        Set<Id> oliIdSet = new Set<Id>();
        Set<Id> optyIdSet = new Set<Id>();
        Boolean isInsert = true;
        if(triggerOldMap!=null){
            isInsert = false;
        }

        List<OpportunityLineItem> firstUpdateOli = new List<OpportunityLineItem> ();
        for(OpportunityLineItem oli : triggerNew){
            OpportunityLineItem oldOli = new OpportunityLineItem();
            if(!isInsert)
             oldOli = triggerOldMap.get(oli.Id);

            system.debug('processed oli ' + oli + ' // ' + oldOli);
            if(oli.CreatoDaWizard__c /*&& !idInProgressOptyMap.get(oli.OpportunityId)*/ && (isInsert || (!isInsert && oli.ScontoFinale__c!=oldOli.ScontoFinale__c))){
                oliIdSet.add(oli.Id);
                optyIdSet.add(oli.OpportunityId);
                OpportunityLineItem newOli = new OpportunityLineItem(Id=oli.Id);
                firstUpdateOli.add(newOli);
            }
        }

        if(optyIdSet.size()>0) {
            List<Z_RigaOfferta__c> verifyRows = [SELECT Id, Z_GruppOfferta__c FROM Z_RigaOfferta__c WHERE Z_Offerta__r.Opportunity__c in:optyIdSet];

            Set<Id> setId = new Set<Id>();
            Set<Id> setIdGruppi = new Set<Id>();
            for (Z_RigaOfferta__c riga : verifyRows) {
                if (!setId.contains(riga.Id))
                    setId.add(riga.Id);
                if (!setIdGruppi.contains(riga.Z_GruppOfferta__c))
                    setIdGruppi.add(riga.Z_GruppOfferta__c);
            }


            Utility__c utilityCS = Utility__c.getInstance();
            Integer limiteCount = Integer.valueOf(utilityCS.LimiteCount__c);
            Integer limiteCountGruppi = Integer.valueOf(utilityCS.LimiteGruppiNegoziazione__c);
            system.debug('Debug4ScontoFinale OpportunityLineItemHandler limiteCount ' + limiteCount + ' ' + setId.size());
            system.debug('Debug4ScontoFinale OpportunityLineItemHandler limiteCountGruppi ' + limiteCountGruppi + ' ' + setIdGruppi.size());
            system.debug('Debug4ScontoFinale OpportunityLineItemHandler VariabiliStatiche.skipForUpdateNegoziazione ' + VariabiliStatiche.skipForUpdateNegoziazione);
            if (oliIdSet.size() > 0) {
                //List<Z_RigaOfferta__c> righeList = new List<Z_RigaOfferta__c> ();
                if (setId.size() > limiteCount || (setIdGruppi.size() > limiteCountGruppi && VariabiliStatiche.skipForUpdateNegoziazione)) {
                    for (OpportunityLineItem oli : firstUpdateOli) {
                        oli.ProcessedByBatchUpdSC__c = true;
                    }
                    //update firstUpdateOli;
                    System.enqueueJob(new QueueClass(optyIdSet, oliIdSet));
                } else {
                    UtilOli.UpdateScontoCommerciale(optyIdSet, oliIdSet);
                }
            }
        }
    }
}