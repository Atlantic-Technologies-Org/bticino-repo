/**
*   Author:         Ettore Scudo
*   Company:        Atlantic Technologies S.P.A. - www.atlantic-technologies.com
*   Creation Date:  06/12/2017
*   Description:    Trigger Handler for trigger Attachment
*
**/
public class AttachmentHandler {

    private Boolean m_isExecuting = false;
    private Integer m_size=0;
    
    public AttachmentHandler(boolean isExecuting,Integer size){
        m_isExecuting = isExecuting;
        m_size=size;
    }
    public void onAfterInsert(list<Attachment> triggerNew, Map<Id, Attachment> triggerNewMap){
        system.debug('Attachment::onAfterInsert::triggerNew: '+triggerNew);
        notificaOwnerSegnalazione(triggerNew, triggerNewMap);
    }
    public void onAfterUpdate(list<Attachment> triggerNew, Map<Id, Attachment> triggerNewMap){
        system.debug('Attachment::onAfterUpdate::triggerNew: '+triggerNew);
        notificaOwnerSegnalazione(triggerNew, triggerNewMap);
    }
    public static void notificaOwnerSegnalazione(List<Attachment> newAttachments, Map<Id, Attachment> newAttachmentsMap){
        system.debug('AttachmentHandler::notificaOwnerSegnalazione::start');
        Set<Id> segnalazioniIds = new Set<Id>();
        for(Attachment attach: newAttachments){
        	if(attach.parentId != null && attach.parentId.getSobjectType() == Schema.Z_Segnalazioni_Mercato__c.SObjectType)
                segnalazioniIds.add(attach.parentId);
        }
        if(!segnalazioniIds.isEmpty())
        	NoteHandler.sendEmailSegnalazione(segnalazioniIds);
    }
    
}