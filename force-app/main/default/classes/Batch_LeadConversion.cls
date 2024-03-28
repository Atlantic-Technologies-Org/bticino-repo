/**
*	Autore:			Andrea Borsani
*	Data creazione: 20/03/2013
*	Descrizione:	Gestisce la conversione dei lead
*
*	Codice da eseguire dalla console sviluppatore:
*	
	String query  = 'select id '+
					'from Lead '+
					'where isConverted=false '+
					'and 	(Z_Last_WS_MHWeb__c>=2012-01-01T00:00:00.000Z or '+
					'		Z_Last_WS_MHPro__c>=2012-01-01T00:00:00.000Z or '+
					'		Z_Last_WS_CallDate__c>=2012-01-01T00:00:00.000Z)';

	Database.executeBatch(new Batch_LeadConversion(query),1);
*
*
*
**/
global class Batch_LeadConversion implements Database.Batchable<SObject>{

	global String query;
	
	public Batch_LeadConversion(String query){
	 	
	 	this.query = query;
	}
	
	global Database.QueryLocator start(Database.BatchableContext BC){
        
        system.debug(query);
        //system.debug('$$$ uid start '+UserInfo.getUserId());
        return Database.getQueryLocator(query);
	}
	 
	global void execute(Database.BatchableContext info, List<Lead> listLea) { 
		
		system.debug('$$$ listLea '+listLea);
		
		if(listLea.size()==1){
		
			Lead lea = listLea[0];
			
			Database.LeadConvert toConvert = new Database.LeadConvert();
			toConvert.setLeadId(lea.Id);
				
			//Impedisco la generazione della trattativa a seguito della conversione
			toConvert.setDoNotCreateOpportunity(true);
			
			//Recupero lo stato del lead che avrà dopo la conversione
			LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];			
			//Imposto lo stato del lead che assumerà al termine della conversione
			toConvert.setConvertedStatus(convertStatus.MasterLabel);

			//Eseguo la conversione
			VariabiliStatiche.runLeadConversionBatch = true;
			Database.LeadConvertResult lcr = Database.convertLead(toConvert);
			
			//Recupero la region del lead
			Account acc = [select id,Z_Region__c from Account where id=:lcr.getAccountId()];
			
			String roleNameCC = Cost.RUOLO_RM + '-R' + acc.Z_Region__c; 
	        system.debug('$$$ roleNameCC '+roleNameCC);
	        //recuperiamo l'id SF del ruolo
	        UserRole Role = [select id, name
	                           from UserRole
	                    where Name = :roleNameCC limit 1];
	                 
	        //recuperiamo l'id dell'utente con ruolo RM
	        User IdUser = [select id, name
	                         from User
	                        where UserRoleId = :Role.id limit 1];
		                        
	        system.debug('$$$ roleNameCC '+roleNameCC+' - Role '+Role+' - IdUser '+IdUser);
	 
	 		WFCAFGUtilities.stop = false;
			acc = new Account(Id=lcr.getAccountId(),ownerId = IdUser.Id);
			update acc;
	
			WFCAFGUtilities.stop = false;
			Contact con = new Contact(Id= lcr.getContactId(), ownerId= IdUser.Id);
			update con;
			
		}else{
			
			//Invio mail per eseguire il batch per 1 record alla volta
			Messaging.Singleemailmessage email = new Messaging.Singleemailmessage();
			email.setSubject('Conversione Lead Batch_LeadConversion');
			email.setTargetObjectId(UserInfo.getUserId());
			email.setPlainTextBody('E\' necessario che il batch sia eseguito per un solo record alla volta');
			
			//Quando il destinatario è un utente, questo flag deve corrispondere a false
			email.setSaveAsActivity(false);
			
			Messaging.sendEmail(new Messaging.SingleEmailMessage[] { email });
		}
				
	}
	
	global void finish(Database.BatchableContext bc){
		
	}
	
}