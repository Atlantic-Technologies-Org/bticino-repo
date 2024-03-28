/**
*   Autore:         Andrea Borsani
*   Data creazione: 26/09/2013
*   Descrizione:    Invia le mail da inoltrare agli utenti del portale che si sono registrati
*
**/
global class Batch_CodaEmail implements Database.Batchable<SObject>, Sched_CodaEmail.IScheduleDispatched{

	//Metodo dell'interfaccia "IScheduleDispatched" presente classe schedulata
	global void runBatch(SchedulableContext sc){
		
		database.executebatch(new Batch_CodaEmail());
	}

    global Database.Querylocator start(Database.BatchableContext bc){
            
        return Database.getQueryLocator([select id,Z_Email__c,Z_Lead__c,Z_Contact__c, Z_TipoMail__c
                                        from Z_CodaMail__c
                                        where Z_DaSpedire__c=true and Z_Inviata__c=false]);

    }
    
    global void execute(Database.BatchableContext bc, List<Z_CodaMail__c> listCM){
        
        List<Messaging.SingleEmailMessage> listMail = new List<Messaging.SingleEmailMessage>();
        Messaging.SingleEmailMessage mail;
        
        //Recupero nome utente e password
        Set<Id> setLeadId = new Set<Id>();
        Set<Id> setContactId = new Set<Id>();
        
        for(Z_CodaMail__c cm:listCM)
        	if(cm.Z_Lead__c!=null)
        		setLeadId.add(cm.Z_Lead__c);
        	else
        		if(cm.Z_Contact__c!=null)
        			setContactId.add(cm.Z_Contact__c);
        	
        Map<Id,Lead> mapLea;
        Map<Id,Contact> mapCon = new Map<Id,Contact>();
        
        if(!setLeadId.isEmpty())
        	mapLea = new Map<Id,Lead>([select id,Z_PasswordTmp__c 
        							   from Lead 
        							   where id in :setLeadId]);
        else
        	mapLea = new Map<Id,Lead>();
        
        if(!setContactId.isEmpty())
        	mapCon = new Map<Id,Contact>([select id,Z_PasswordTmp__c 
        							   from Contact 
        							   where id in :setContactId]);
        else
        	mapCon = new Map<Id,Contact>();
		        
		String body ='';
		String subject = '';
		Utility__c utCS = Utility__c.getInstance();
		
		//08/02/2016:ABorsani: le mail saranno inviate con l'indirizzo globale
		Id orgWideEmailId;
		List<OrgWideEmailAddress> listOWEA = [Select Id
                                              From OrgWideEmailAddress 
                                              where address=:utCS.Z_OrgWideEmailAddress__c];
        if(!listOWEA.isEmpty())
            orgWideEmailId = listOWEA[0].Id;
		//
		
        for(Z_CodaMail__c cm: listCM){
            String userid = String.isBlank(cm.Z_Lead__c)?cm.Z_Contact__c:cm.Z_Lead__c;
            boolean isLead = !String.isBlank(cm.Z_Lead__c);
            
            mail = new Messaging.SingleEmailMessage();
            mail.setOrgWideEmailAddressId(orgWideEmailId);
                        
            if (cm.Z_TipoMail__c=='reg') {
            	
            	//subject  = 'Conferma Registrazione Portale';
            	//body = 'Di seguito le credenziali per accedere all\'ambiente\n\n'+
            	//	'Link: '+utCS.Z_SiteDomainURL__c+'/'+utCs.Z_SiteConfPage__c+'?userid='+userid;
            	
            	if(isLead)
           			mail.setTemplateId(IAM_UserRegistration.getEmailTemplate(utCS.Z_TemplNewUserLead__c));
           		else
           			mail.setTemplateId(IAM_UserRegistration.getEmailTemplate(utCS.Z_TemplNewUserContact__c));	
            	
            } else if (cm.Z_TipoMail__c=='forgot') {
            	
            	/*
            	subject = 'Nuova Password Accesso Portale';
            	body = 'Di seguito la password generata in automatico dal sistema: '+cm.Z_Password__c;
            	*/
            	if(isLead)
           			mail.setTemplateId(IAM_UserRegistration.getEmailTemplate(utCS.Z_TemplNewPwdLead__c));
           		else
           			mail.setTemplateId(IAM_UserRegistration.getEmailTemplate(utCS.Z_TemplNewPwdContact__c));
            	
            	
            } else if (cm.Z_TipoMail__c=='delete') {
            	
            	//subject = 'Conferma Richiesta di Cancellazione';
            	//body = 'Cancellazione effettuata correttamente'; //TODO
            	
            	if(isLead)
           			mail.setTemplateId(IAM_UserRegistration.getEmailTemplate(utCS.Z_TemplDelUserLead__c));
           		else
           			mail.setTemplateId(IAM_UserRegistration.getEmailTemplate(utCS.Z_TemplDelUserContact__c));
            	
            } else {
            	
            	if(isLead)
           			mail.setTemplateId(IAM_UserRegistration.getEmailTemplate(utCS.Z_TemplNewEmailLead__c));
           		else
           			mail.setTemplateId(IAM_UserRegistration.getEmailTemplate(utCS.Z_TemplNewEmailContact__c));
            	
            }  
                      
            mail.setTargetObjectId(userid);
            //mail.setToAddresses(new String[] {cm.Z_Email__c});
            //mail.setSubject('Conferma Registrazione Portale');
            /*          		
            if(cm.Z_Lead__c!=null)
            	body += mapLea.get(cm.Z_Lead__c).Z_PasswordTmp__c;
            else
            	if(cm.Z_Contact__c!=null)
            		body += mapCon.get(cm.Z_Contact__c).Z_PasswordTmp__c;
            */
            //body += '\n\nDistinti saluti';            
            //mail.setPlainTextBody(body);
            listMail.add(mail);
        }
        
        //In questo modo le mail che si possono inviare prima di raggiungere il limite vengono spedite
        Messaging.SendEmailResult[] results = Messaging.sendEmail(listMail,false);
        integer i=0;
        
        List<Z_CodaMail__c> listCMUpd = new List<Z_CodaMail__c>();
        Z_CodaMail__c tmpCM;
        
        List<Contact> 	listCon = new List<Contact>();
        List<Lead> 		listLea = new List<Lead>();
        Set<Id> setCon = new Set<Id>();
        Set<Id> setLea = new Set<Id>();
        
        DateTime dtNow = DateTime.now();
        
        for(Messaging.SendEmailResult ser: results){
            
            if(!ser.isSuccess()){
                //
                List<Messaging.SendEmailError> listErrs = ser.getErrors();
                for(Messaging.SendEmailError see: listErrs){
                //    
                //    if(see.getStatusCode()==StatusCode.SINGLE_EMAIL_LIMIT_EXCEEDED){
                //        
                //        system.debug('$$$ raggiunto limite giornaliero');
                //    }
                
                		system.debug('$$$ impossibile invio email: '+see.getMessage());
                }
                //
                 
            }else{
            	
            	tmpCM =listCM[i];
            	
            	//07/11/2013:ABorsani: annullamento campo pwd
                listCMUpd.add(new Z_CodaMail__c(id=tmpCM.id, Z_Inviata__c=true, Z_PwdTmpChiaro__c=null));
                
                //07/11/2013:ABorsani: annullamento campo pwd
                if(tmpCM.Z_Lead__c!=null && !setLea.contains(tmpCM.Z_Lead__c)){
                	listLea.add(new Lead(Id=tmpCM.Z_Lead__c, Z_AttesaConfermaUserName__c = true, Z_DataInvioMailReg__c = dtNow, Z_PwdTmpChiaro__c=null));
                	setLea.add(tmpCM.Z_Lead__c);
                }else
                	if(tmpCM.Z_Contact__c!=null && !setCon.add(tmpCM.Z_Contact__c)){
                		listCon.add(new Contact(Id=tmpCM.Z_Contact__c, Z_AttesaConfermaUserName__c = true, Z_DataInvioMailReg__c = dtNow, Z_PwdTmpChiaro__c=null));
                		setCon.add(tmpCM.Z_Contact__c);
                	}     
            }  
             i++;   
        } //for(Messaging.SendEmailResult ser:

        if(!listCMUpd.isEmpty())
            update listCMUpd;
            
        if(!listLea.isEmpty())
        	update listLea;
        	
        if(!listCon.isEmpty())
        	update listCon;
        
    }
    
    global void finish(Database.BatchableContext bc){
        
    }
    
}