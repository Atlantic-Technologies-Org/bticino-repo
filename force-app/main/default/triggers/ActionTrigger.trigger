trigger ActionTrigger on Action__c (before update) {
    if(Trigger.isUpdate){
        if(Trigger.isBefore){
            ActionHandler.sendToSolutio(trigger.New, trigger.OldMap);
        }
    }
}