trigger RichiestaAllestimento on Z_RichiestaAllestimento__c (after delete) {
    system.debug('[Trigger][RichiestaAllestimento]');
    if(Trigger.isAfter){
    	system.debug('[Trigger][RichiestaAllestimento] isAfter');
        if(Trigger.isDelete){
    		system.debug('[Trigger][RichiestaAllestimento] isDelete');
            RichiestaAllestimentoHandler.onAfterDelete(Trigger.oldMap);
        }
    }
}