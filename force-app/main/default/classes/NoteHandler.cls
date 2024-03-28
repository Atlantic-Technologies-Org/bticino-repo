/**
*   Author:         Ettore Scudo
*   Company:        Atlantic Technologies S.P.A. - www.atlantic-technologies.com
*   Creation Date:  06/12/2017
*   Description:    Trigger Handler for trigger Note
*
**/
public class NoteHandler {

    private Boolean m_isExecuting = false;
    private Integer m_size=0;
    
    public NoteHandler(boolean isExecuting,Integer size){
        m_isExecuting = isExecuting;
        m_size=size;
    }
    public void onAfterInsert(list<Note> triggerNew, Map<Id, Note> triggerNewMap){
        system.debug('Note::onAfterInsert::triggerNew: '+triggerNew);
        notificaOwnerSegnalazione(triggerNew, triggerNewMap);
    }
    public void onAfterUpdate(list<Note> triggerNew, Map<Id, Note> triggerNewMap){
        system.debug('Note::onAfterUpdate::triggerNew: '+triggerNew);
        notificaOwnerSegnalazione(triggerNew, triggerNewMap);
    }
    public static void notificaOwnerSegnalazione(List<Note> newNotes, Map<Id, Note> newNotesMap){
        system.debug('NoteHandler::notificaOwnerSegnalazione::start');
        Set<Id> segnalazioniIds = new Set<Id>();
        for(Note nota: newNotes){
        	if(nota.parentId != null && nota.parentId.getSobjectType() == Schema.Z_Segnalazioni_Mercato__c.SObjectType)
                segnalazioniIds.add(nota.parentId);
        }
        if(!segnalazioniIds.isEmpty())
        	sendEmailSegnalazione(segnalazioniIds);
    }
    //chiamato anche da trigger Attachment
    public static void sendEmailSegnalazione(set<Id> segnalazioniIds){
		Z_Segnalazioni_Mercato__c[]  segnalazioniList = [Select Id, Name, Z_SM_TipoSegn__c, Z_SM_CodProd__c, Z_SM_DescrProb__c,
                                                         OwnerId, Owner.Email, CreatedById, CreatedBy.Email, 
                                                         (SELECT Id, Title, body, createddate FROM Notes order by createddate desc limit 1),
                                                         (SELECT Id, Name, createddate FROM Attachments  order by createddate desc limit 1)
                                                         from Z_Segnalazioni_Mercato__c where Id in: segnalazioniIds];
        Map<Id, Z_Segnalazioni_Mercato__c> SegnalazioniMap = new Map<Id, Z_Segnalazioni_Mercato__c>(segnalazioniList);
        List<Messaging.SingleEmailMessage> messagesToSend = new List<Messaging.SingleEmailMessage>();
        for(Id segnId: SegnalazioniMap.keySet()){
            Z_Segnalazioni_Mercato__c segnalazione = SegnalazioniMap.get(segnId);
            Note nota = new Note();
            if(!segnalazione.Notes.isEmpty())
            	nota = segnalazione.Notes[0];
            Attachment attach = new Attachment();
            if(!segnalazione.Attachments.isEmpty())
            	attach = segnalazione.Attachments[0];
            Messaging.SingleEmailMessage  mail = new Messaging.SingleEmailMessage();
            if(segnalazione.Owner.Email == null && segnalazione.CreatedBy.Email == null)
                continue;
            if(segnalazione.OwnerId.getSobjectType() == Schema.User.SObjectType && segnalazione.Owner.Email != null){
                mail.setTargetObjectId(segnalazione.OwnerId);
            }
            else{
                mail.setTargetObjectId(segnalazione.CreatedById);
            }
            mail.setSubject('Nuova nota aggiunta alla segnalazione '+ segnalazione.Name);
            String mailBody = 'Gentile utente, \r\n\r\nalla sua segnalazione di mercato numero '+segnalazione.Name+
                ' è stata aggiunta o modificata una nota o un allegato.\r\n\r\nDettagli segnalazione: \r\n';
            mailbody += segnalazione.Z_SM_TipoSegn__c == null? '': 'Tipo: '+segnalazione.Z_SM_TipoSegn__c;
            mailbody += segnalazione.Z_SM_CodProd__c == null? '': '\r\nCodice prodotto: '+segnalazione.Z_SM_CodProd__c;
            mailbody += segnalazione.Z_SM_DescrProb__c == null? '': '\r\nDescrizione problema: '+segnalazione.Z_SM_DescrProb__c;
            if(nota.CreatedDate > attach.createdDate){
                mailbody += nota.title == null? '': '\r\nTitolo nota: '+nota.title;
                mailbody += nota.body == null? '': '\r\nCorpo nota (multi-linea): '+nota.body;
            }
            else
                mailbody += attach.name == null? '': '\r\nTitolo allegato: '+attach.name;
            
            mailbody += '\r\n\r\n\r\nBuona giornata.';
            mail.setPlainTextBody(mailBody);
            mail.saveAsActivity = false;
            messagesToSend.add(mail);
        }
        if(!messagesToSend.isEmpty())
        	Messaging.sendEmail(messagesToSend);        
    }
}