trigger DDT on Z_DDT__c (before insert, before update, before delete, after insert, after update, after delete, after undelete) {
	
    if (Trigger.isBefore && Trigger.isUpdate){
        DDT.updContactOnCloseTg(trigger.new,trigger.oldMap);
        
    }
        
}