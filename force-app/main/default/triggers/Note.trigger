/**
*   Author:         Ettore Scudo
*   Company:        Atlantic Technologies S.P.A. - www.atlantic-technologies.com
*   Creation Date:  06/12/2017
*   Description:    generic trigger on standard object Note
*
**/
trigger Note on Note (after insert, after update) {
    
    NoteHandler handler = new NoteHandler(Trigger.isExecuting, Trigger.size);
    if(Trigger.isAfter){
        if(Trigger.isInsert){
            handler.onAfterInsert(trigger.new, trigger.newMap);
        }
        if(Trigger.isUpdate){
            handler.onAfterUpdate(trigger.new, trigger.newMap);
        }
    }
}