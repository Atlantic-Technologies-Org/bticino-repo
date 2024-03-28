trigger RichiestaReso on Z_RichiestaReso__c (before insert, before update, before delete ) {
    
    RichiestaReso handlerClass = new RichiestaReso();
        if (Trigger.isBefore) {
            if(Trigger.isInsert){
                handlerClass.beforeInsertActions(Trigger.new);
            }
            if(Trigger.isUpdate){
                handlerClass.beforeUpdateActions(Trigger.new, Trigger.oldMap);
            }
            if(Trigger.isDelete){
                handlerClass.beforeDeleteActions(Trigger.old);//BICSWT-870
            }
        }
}