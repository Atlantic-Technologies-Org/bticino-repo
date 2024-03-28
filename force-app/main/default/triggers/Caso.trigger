/**
*   Author:         Ettore Scudo
*   Company:        Atlantic Technologies S.P.A. - www.atlantic-technologies.com
*   Creation Date:  03/12/2017
*   Description:    generic trigger on standard object Case
*
**/
trigger Caso on Case (before insert, before update, after update) {

if(TriggerUtilities.isDisableForUser()){return;}

    CaseHandler handler = new CaseHandler(Trigger.isExecuting, Trigger.size);

    if(Trigger.isAfter){
        if(Trigger.isUpdate){
            handler.changeParentStatus(Trigger.new,Trigger.oldMap);
            if(CaseHandler.AU1Run){
                handler.onAfterInsert(Trigger.new, Trigger.oldMap);
                CaseHandler.AU1Run = false;
            }

        }
    }

    if(Trigger.isBefore){
        if(Trigger.isUpdate){
            handler.onBeforeUpdate(Trigger.new, Trigger.oldMap);
            handler.aggiornaStatusCambioOwner(Trigger.new, Trigger.oldMap);
            handler.manageProductHieranchy(Trigger.new, Trigger.oldMap);
        }
        if(Trigger.isInsert){
            handler.manageProductHieranchy(Trigger.new, null);
        }
    }
    if(Trigger.isAfter){
        if(Trigger.isInsert){
            handler.onBeforeUpdate(Trigger.new, Trigger.oldMap);
        }
    }
}