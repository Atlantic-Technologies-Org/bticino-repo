trigger AllestimentoPV on Z_AllestimentoPV__c (after delete) {
    system.debug('[Trigger][AllestimentoPV]');
    if(Trigger.isAfter){
    	system.debug('[Trigger][AllestimentoPV] isAfter');
        if(Trigger.isDelete){
    		system.debug('[Trigger][AllestimentoPV] isDelete');
            AllestimentoPVHandler.onAfterDelete(Trigger.oldMap);
        }
    }
}