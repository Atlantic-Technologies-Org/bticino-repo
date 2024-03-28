/**
*   Autore:         Andrea Borsani
*   Data creazione: 30/10/2017
*   Descrizione:    Per i membri campagna soggetti alla campagna della privacy
*                   via email, avvia le notifiche tramite process builder
*	Classi di test: Test_Lead
*
**/
public class Batch_InvioPrivacy implements Database.batchable<sObject>, Database.AllowsCallouts,
                                            Database.Stateful, Sched_BatchInvioPrivacy.IScheduleDispatched{
    
    public List<Id> listCampMemId;
    public Set<Id> setFailedCampMem = new Set<Id>();

    //Used to throw an exception for test methods
    public static boolean isTestFakeExc= false;

    public void runBatch(SchedulableContext sc){
        
        Database.executeBatch(new Batch_InvioPrivacy());
    }

    public Database.QueryLocator start(Database.BatchableContext BC){ 

        String query = 'select id,CampaignId '+
                        'from CampaignMember '+
                        'where Z_InvioPrivacyBatch__c=true '+
                                (listCampMemId!=null? 'and id in: listCampMemId':'');
        
        system.debug('$$$ query batch '+query);
        system.debug('$$$ listCampMemId '+listCampMemId);
        
        return Database.getQueryLocator(query);
    }
    
    class myException extends Exception {}
    
    public void execute(Database.BatchableContext BC, List<CampaignMember> listCampMem){
        
        Map<Id, CampaignMember> mapCM = new Map<Id, CampaignMember>(listCampMem);
                
        List<CampaignMember> listCampMemUpdRestore = new List<CampaignMember>(),
                            listCampMemUpd = new List<CampaignMember>();
        
        Savepoint sp;
        
        try{
        
            List<CampaignShare> listCampSh = new List<CampaignShare>();
            Set<Id> setCampId = new Set<Id>();
            Id currUserId = UserInfo.getUserId();
            
            for(CampaignMember cm: listCampMem){
                
                //27/11/2018:ABorsani:aggiunto per GDPR - Parte I
                listCampMemUpdRestore.add(new CampaignMember(Id=cm.Id, Z_SendPrivacy__c=false));
                //
                
                listCampMemUpd.add(new CampaignMember(Id=cm.Id, Z_SendPrivacy__c=true));
                
                if(!setCampId.contains(cm.CampaignId))
                    setCampId.add(cm.CampaignId);
                
            } //for(CampaignMember cm   
            
            //Verifico accesso al record da parte dell'utente attuale
            for(UserRecordAccess ura: [Select RecordId, HasReadAccess
                                        From UserRecordAccess
                                        where RecordId in :setCampId and UserId=:currUserId])
                if(ura.HasReadAccess)
                    //Rimozione dal set delle campagne per l'utente in quanto dispone già dell'accesso
                    setCampId.remove(ura.RecordId);
            
            for(Id campId: setCampId)
                listCampSh.add(new CampaignShare(CampaignAccessLevel = 'Read',
                                                    UserOrGroupId= currUserId,
                                                    CampaignId= campId));
                                                    
            //Creazione condivisione campagna
            insert listCampSh;
            
            //UserRecordAccess
            
            sp = Database.setSavepoint();
            
            //27/11/2018:ABorsani:aggiunto per GDPR - Parte I
            update listCampMemUpdRestore;
            //
            
            //Esecuzione regola di flusso per invio privacy con email template
            update listCampMemUpd;
            
            delete listCampSh;
            
            //Used for test methods
            if(isTestFakeExc)
                integer d= 1/0;
            
        }catch(Exception e){
            
            if(sp!=null)
                Database.rollback(sp);
            
            //Rilevamento errori membro campagna in caso di eccezione
            setFailedCampMem.addAll(mapCM.keySet());
            
            system.debug('$$$ '+e);
        }

    }
    
    public void finish(Database.BatchableContext BC){

        system.debug('$$$ finish');
        
        //Detect if an error has been detected to inform user to send PDF
        if(!setFailedCampMem.isEmpty()){
            
            Email__c emCS = Email__c.getOrgDefaults();
            
            //Retrieving email template
            EmailTemplate et = [SELECT Id
                                FROM EmailTemplate
                                WHERE DeveloperName = :emCS.MailErrInvioPrivacy__c];
            Id templateId = et.Id;
            
            List<Messaging.SingleEmailMessage> listMsg = new List<Messaging.SingleEmailMessage>();
            Messaging.SingleEmailMessage email;
            
            Campaign__c campCS = Campaign__c.getOrgDefaults();
            
            for(Id campMemId: setFailedCampMem){
                
                system.debug('$$$ campCS.idUserAlertMail__c '+campCS.idUserAlertMail__c+
                        ' - templateId '+templateId+' - campMemId'+ campMemId);
                
                email = new Messaging.SingleEmailMessage();
                email.setTargetObjectId(campCS.idUserAlertMail__c);
                email.setTemplateId(templateId);
                //E' necessaria la condivisione in lettura, pertanto i dati sono aggiunti in allegato
                //email.setWhatId(campMemId);
                email.setSaveAsActivity(false);
                
                //Aggiunta allegato con membri campagna ai quali non è stata inviata l'informativa
                Messaging.Emailfileattachment attach = new Messaging.Emailfileattachment();
                
                String body = '';
                for(Id cmId: setFailedCampMem)
                    body += (String.isNotBlank(body)? '\n':'')+cmId;
                
                attach.setBody(Blob.valueOf(body));
                attach.setFileName('Elenco membri campagna senza invio informativa privacy.txt');
                attach.setContentType('text/plain');
                
                email.setFileAttachments(new List<Messaging.Emailfileattachment>{attach});
                
                listMsg.add(email);
            }
            
            Messaging.sendEmail(listMsg);
        }
        
    }
    
}