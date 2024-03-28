global without sharing class Batch_MergedContactRelatedLists implements Database.Batchable<sObject>, Database.Stateful
{
    //Autore:         Francesco Galimberti
    //Data creazione: 09/02/2016
    //Descrizione:    Batch per la movimentazione degli elenchi correlati (inseriti in un custom metadata type) dal contact selezionato 
    //a quello scartato durante il merge Contact
	global List<Merge_Contact_Related_List__mdt> listOfChilds{get;set;}
	global String	 idContactTarget{get;set;}
	global String	 idContactSource{get;set;}
	global String	 currentObject{get;set;}
	global String	 currentField{get;set;}
	global integer	 currentIndex{get;set;}
	global boolean	 isHardCopy{get;set;}
	global String	query{get;set;}
	global String messageBody{get;set;}
	global Integer numRecord{get;set;}
	global boolean isError{get;set;}
	global List<Stato_Membro_campagna_per_Tipo__mdt> listOfCampaignMemberStatus;
	global Map<String, Integer> campaignMemberStatusBySortOrder;

	global Batch_MergedContactRelatedLists()
	{
		if(currentIndex==null)
			currentIndex=0;
		if(messageBody==null)
			messageBody='';
		numRecord = 0;
		isError = false;
		listOfCampaignMemberStatus = [select id, Stato_Membro_Campagna__c, Sort_Order__c
										from Stato_Membro_campagna_per_Tipo__mdt 
										where TipoCampagna__r.developername = 'Promozione'];
		campaignMemberStatusBySortOrder = new Map<String, Integer>();
		for(Stato_Membro_campagna_per_Tipo__mdt status: listOfCampaignMemberStatus){
			campaignMemberStatusBySortOrder.put(status.Stato_Membro_Campagna__c, status.Sort_Order__c.intValue());
		}
	}
	
	global Iterable<sObject> start(Database.BatchableContext bc) 
	{
		Merge_Contact_Related_List__mdt currentFields = listOfChilds[currentIndex];
		String objectField = currentFields.Object__c;
		String[] objectFieldTokens = objectField.split('#');
		if(objectFieldTokens.size()>1)
			currentObject = objectFieldTokens[1];
		else
			currentObject = currentFields.Object__c;
		currentField = currentFields.Field__c;

		isHardCopy = currentFields.isHardCopy__c; 
		if(!isHardCopy)
		{
			query = 'Select id, '+currentField+' from '+currentObject+' where '+currentField+'=\''+idContactSource+'\'';
		}
		else
		{
			query = ' Select id ';
			SObjectType objectType = Schema.getGlobalDescribe().get(currentObject);
			Map<String,Schema.SObjectField> mfields = objectType.getDescribe().fields.getMap();
			for(Schema.SObjectField f: mfields.values())
			{
				Schema.DescribeFieldResult fieldDesc = f.getDescribe();
				if(fieldDesc.isCreateable())
				{
					query = query +' ,'+fieldDesc.getName();
				}
			}
			query = query +' from '+currentObject+' where '+currentField+'=\''+idContactSource+'\'';
		}
		system.debug('§§§ query: '+query);
		return Database.query(query);
	}

	global void execute(Database.BatchableContext BC, list<sObject> listObjects)
	{
        Database.DMLOptions dml = new Database.DMLOptions(); 
		dml.DuplicateRuleHeader.AllowSave = true;
		SObjectType objectType = Schema.getGlobalDescribe().get(currentObject);
		// string sLabel = Schema.getGlobalDescribe().get(currentObject).getDescribe().fields.get(currentField).getDescribe().getLabel();

		GestioneParcoClienti__c gpc = GestioneParcoClienti__c.getInstance();
		try
		{
			if(!isHardCopy)
			{
				for(Sobject so: listObjects)
				{
                    if(so.Id == idContactTarget && currentField == 'Z_ClienteOriginale__c')
						continue;
					so.put(currentField,idContactTarget);
				}
					VariabiliStatiche.stopCalloutWsSconti = true;

				if (!gpc.flag_disattiva_trigger_e_reg_conv__c) {
					gpc.flag_disattiva_trigger_e_reg_conv__c = true;
					upsert gpc;
				}

					if(currentObject == 'case' || currentObject == 'contact' || currentObject == 'account') {
						List<Database.SaveResult> saveResult = Database.update(listObjects, dml);
						for (Database.SaveResult saveResult2 : saveResult) {
							System.debug('### SAVERESULT: ' + saveResult2);
						}
					} else {
						update listObjects;
					}
                	system.debug('listObjects: ' + listObjects);

					gpc.flag_disattiva_trigger_e_reg_conv__c = false;
					upsert gpc;

				
			}
			else
			{
				List<Sobject> newObjects = new List<Sobject>();

				//EScudo, 11/07/2018: gestione campaign Member
				List<CampaignMember> campMembersToUpdate = new List<CampaignMember>();
				List<CampaignMember> exisitingCampMembers = new List<CampaignMember>();
				if(currentObject == 'campaignMember'){
					exisitingCampMembers = [Select id, CampaignId, ContactId, status 
																	from CampaignMember where ContactId =: idContactTarget];
				}
				for(Sobject so: listObjects)
				{
					if(so.Id == idContactTarget)
						continue;
					Sobject soNew = so.clone(false,true,true,true);
					soNew.put(currentField,idContactTarget);
					newObjects.add(soNew);
					for(CampaignMember campMemb: exisitingCampMembers){
						if(campMemb.CampaignId == (String)so.get(Schema.CampaignMember.CampaignId)){
							String newStatus = (String)so.get(Schema.CampaignMember.Status);
							String existingStatus = campMemb.Status;
							Integer newStatusOrder = 0;
							Integer existingStatusOrder = 0;
							if(campaignMemberStatusBySortOrder.containsKey(newStatus))
								newStatusOrder = campaignMemberStatusBySortOrder.get(newStatus);
							if(campaignMemberStatusBySortOrder.containsKey(existingStatus))
								existingStatusOrder = campaignMemberStatusBySortOrder.get(existingStatus);	
							if(newStatusOrder > existingStatusOrder){
								campMemb.Status = newStatus;
								campMembersToUpdate.add(campMemb);
							}
						}
					}
				}
				VariabiliStatiche.stopCalloutWsSconti = true;
                VariabiliStatiche.runDeleteCampaignMember = false;
				delete listObjects;
                Database.insert(newObjects, dml);
                if(!campMembersToUpdate.isEmpty())
                	update campMembersToUpdate;
			}
			numRecord = numRecord+listObjects.size();
		}
		catch(exception e)
		{
			System.debug('EXCEPTION: ' + e.getMessage() + ' LINE: ' + e.getLineNumber());
			isError = true;
			messageBody = messageBody + objectType.getDescribe().Label+', CurrentObject: ' +currentObject + ', isHardCopy: ' + isHardCopy;
			messageBody = messageBody + ', campo: '+currentField+': errore: '+ e.getMessage() + ' \n';
		}
	}
	
	global void finish(Database.BatchableContext BC)
	{
		SObjectType objectType = Schema.getGlobalDescribe().get(currentObject);
		messageBody = messageBody+objectType.getDescribe().Label+': '+numRecord+'\n';

		AsyncApexJob a = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed,TotalJobItems, CreatedBy.Email
		FROM AsyncApexJob WHERE Id =:BC.getJobId()];
		currentIndex++;
		if(currentIndex < listOfChilds.size())
		{
			Batch_MergedContactRelatedLists nextBatch = new Batch_MergedContactRelatedLists();
			nextBatch.listOfChilds = listOfChilds;
			nextBatch.currentIndex = currentIndex;
			nextBatch.idContactTarget = idContactTarget;
			nextBatch.idContactSource = idContactSource;
			nextBatch.messageBody=messageBody;
			nextBatch.isError = isError;
			Database.executeBatch(nextBatch);
		}
		else
		{
			List<Id> vContactId = new List<Id>();
			vContactId.add(idContactSource);
			vContactId.add(idContactTarget);
			Map<Id,Contact> mContact = new map<id,Contact>([Select id,name from Contact where id IN: vContactId]);
			Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
			String[] toAddresses = new String[] {a.CreatedBy.Email};
			profile SysAdmin = [select id from Profile where name='Amministratore del sistema' OR name = 'System Administrator'];
			Id SysAdminId = SysAdmin.Id;
			Utility__c utility = Utility__c.getInstance(SysAdminId);
			string indirizziUniti = Utility.Email_Errori_merge__c;
			String[] ListaIndirizzi = indirizziUniti.split(',');
			mail.setToAddresses(ListaIndirizzi);

			if(!isError)
			{
				mail.setSubject('Data moved from ' + mContact.get(idContactSource).Name+' to '+mContact.get(idContactTarget).Name);
			}
			else
			{
				mail.setSubject('Data moved from ' + mContact.get(idContactSource).Name+' to '
					+mContact.get(idContactTarget).Name + ' with error(s) - Contact was not deleted');
			}
			try
			{  
				Contact con2delete = new Contact(id=idContactSource);
				if(!isError)
				{
					delete con2delete;
				}
				else
				{
				messageBody = messageBody + 'Cancellazione Contact non eseguita, qualche batch è andato in errore. \n';
				}
			}
			catch(exception e)
			{
				messageBody = messageBody + 'Errore nella cancellazione Contact: ' + e.getMessage();
			}
            if(isError){
				mail.setPlainTextBody(messageBody); 
				Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
            }
		}
	}
}