/**
*   Author:         Ettore Scudo
*   Company:        Atlantic Technologies S.P.A. - www.atlantic-technologies.com
*   Creation Date:  06/12/2017
*   Description:    generic trigger on standard object Attachment
*
**/
trigger Attachment on Attachment (after insert, after update) {
    
    if(TriggerUtilities.isDisableForUser()){return;}
    
    AttachmentHandler handler = new AttachmentHandler(Trigger.isExecuting, Trigger.size);
    if(Trigger.isAfter){
        if(Trigger.isInsert){
            handler.onAfterInsert(trigger.new, trigger.newMap);
        }
        if(Trigger.isUpdate){
            handler.onAfterUpdate(trigger.new, trigger.newMap);
        }
    }
}