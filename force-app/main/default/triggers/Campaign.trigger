/* 
*  Author:          Ettore Scudo 
*  Created date:  	26/03/18
*  Description:     generic trigger on campaign objects, apex logic in class CampaignHandler
*/
trigger Campaign on Campaign ( before insert, after insert, before update, after update ) {

    CampaignHandler handler = new CampaignHandler(Trigger.isExecuting, Trigger.size);
    
    if(Trigger.isBefore) {
        if(Trigger.isInsert)
            handler.onBeforeInsert(Trigger.new, Trigger.newMap);
        if(Trigger.isUpdate)
            handler.onBeforeUpdate(Trigger.new, Trigger.oldMap);
    }
 	if(Trigger.isAfter) {
        if(Trigger.isInsert)
            handler.onAfterInsert(Trigger.new, Trigger.newMap);
    }
}