/**
*	Autore:         Francesco Galimberti
*	Data creazione: 09/02/2016
*	Descrizione:    Batch per la movimentazione degli elenchi correlati (configurati in un customsettings) dall'account selezionato a quello scartato durante il merge account
*	Classi di test: Test_Batch_MoveChildsMerged
*
**/
global without sharing class Batch_MoveChildsMerged implements Database.Batchable<SObject>, Database.Stateful {

    global List<MergeRelatedList__c>	listOfChilds	{ get; set; }
    
    global String						idAccountTarget { get; set; }
    global String						idAccountSource { get; set; }
    global String						currentObject	{ get; set; }
    global String						currentField	{ get; set; }
    global String						query			{ get; set; }
    global String						messageBody		{ get; set; }
    
    global Integer						numRecord		{ get; set; }
    global Integer						currentIndex	{ get; set; }
    
    global Boolean						isError			{ get; set; }
    global Boolean						isHardCopy		{ get; set; }
    

    global Batch_MoveChildsMerged() {
    	
        if (currentIndex == null) {
            currentIndex = 0;
        }
        
        if (String.isBlank(messageBody)) {
            messageBody = '';
        }
        
        numRecord = 0;
        isError = false;
    }

    global Iterable<SObject> start(Database.BatchableContext bc) {
    	
        MergeRelatedList__c currentFields	= listOfChilds[currentIndex];
        String objectField					= currentFields.Name;
        String[] objectFieldTokens			= objectField.split('#');
        
        if (objectFieldTokens.size() > 1) {
            currentObject = objectFieldTokens[1];
        } else {
            currentObject = currentFields.Name;
        }
        
        currentField = currentFields.Field__c;

        isHardCopy = currentFields.isHardCopy__c;
        
        if (!isHardCopy) {
        	
            query = 'Select id, ' + currentField + ' from ' + currentObject + ' where ' + currentField + '=\'' + idAccountSource + '\'';
            if (currentObject == 'Event') {
                query += ' ALL ROWS';
            }
            
        } else {
        	
            query = ' Select id ';
            
            SObjectType objectType = Schema.getGlobalDescribe().get(currentObject);
            Map<String, Schema.SObjectField> mfields = objectType.getDescribe().fields.getMap();
            
            for (Schema.SObjectField f : mfields.values()) {
                Schema.DescribeFieldResult fieldDesc = f.getDescribe();
                if (fieldDesc.isCreateable()) {
                    query = query + ' ,' + fieldDesc.getName();
                }
            }
            query = query + ' from ' + currentObject + ' where ' + currentField + '=\'' + idAccountSource + '\'';
        }
        
        System.debug('§§§ query: ' + query);
        return Database.query(query);
    }

    global void execute(Database.BatchableContext BC, List<SObject> listObjects) {
    	
        Database.DMLOptions dml = new Database.DMLOptions();
        dml.duplicateRuleHeader.allowSave = true;
        
        SObjectType objectType = Schema.getGlobalDescribe().get(currentObject);
        User currentUser = [SELECT Id, Z_MergingAccount__c FROM User WHERE Id = :UserInfo.getUserId()];
        updateCurrentUser(currentUser, true);
        
        Boolean switchBack = false;
        // EScudo 09/05/18 bypass validation rule while updating
        GestioneParcoClienti__c gpc = GestioneParcoClienti__c.getInstance();
        
        try {
        	
            if (!isHardCopy) {
            	
                for (SObject so : listObjects) {
                    if (so.Id == idAccountTarget && currentField == 'Z_ClienteOriginale__c') {
                        continue;
                    }
                    so.put(currentField, idAccountTarget);
                    if (so instanceof Opportunity) {
                        so.put('Z_BypassCampFilter__c', true);
                    }
                    if (so instanceof Contact) {
                        so.put('Z_Nominativo_Principale__c', false);
                    }
                }
                
                VariabiliStatiche.stopCalloutWsSconti = true;

                if (!gpc.flag_disattiva_trigger_e_reg_conv__c) {
                    gpc.flag_disattiva_trigger_e_reg_conv__c = true;
                    upsert gpc;
                    switchBack = true;
                }
                
                System.debug('gpc.flag_disattiva_trigger_e_reg_conv__c: ' + gpc.flag_disattiva_trigger_e_reg_conv__c);
                
                if (currentObject == 'case' || currentObject == 'contact' || currentObject == 'account') {
                    Database.update(listObjects, dml);
                } else {
                    update listObjects;
                }
                
                if (switchBack) {
                    gpc.flag_disattiva_trigger_e_reg_conv__c = false;
                    upsert gpc;
                }
                
                System.debug('listObjects: ' + listObjects);
                
                if (currentObject == 'Opportunity') {
                    Account aSource = [
                            SELECT Id, OwnerId,Owner.IsActive
                                    FROM Account
                                    WHERE Id = :idAccountSource
                    ];
                    Account aTarget = [
                            SELECT Id, OwnerId,Owner.IsActive
                                    FROM Account
                                    WHERE Id = :idAccountTarget
                    ];

                    if (aSource.OwnerId <> aTarget.OwnerId && aSource.Owner.IsActive) {
                        List<OpportunityTeamMember> otms = new List<OpportunityTeamMember>();
                        for (Opportunity o : (List<Opportunity>) listObjects) {
                            OpportunityTeamMember otm = new OpportunityTeamMember();
                            otm.UserId = aSource.OwnerId;
                            otm.OpportunityId = o.Id;
                            otm.TeamMemberRole = 'FTC Team Azione';
                            otms.add(otm);
                        }
                        insert otms;
                    }
                }
                
            } else {
                List<SObject> newObjects = new List<SObject>();

                for (SObject so : listObjects) {
                    if (so.Id == idAccountTarget) {
                        continue;
                    }
                    SObject soNew = so.clone(false, true, true, true);
                    soNew.put(currentField, idAccountTarget);
                    newObjects.add(soNew);
                }
                VariabiliStatiche.stopCalloutWsSconti = true;
                delete listObjects;
                Database.insert(newObjects, dml);
            }
            
            numRecord = numRecord + listObjects.size();
            updateCurrentUser(currentUser,false);
            
        } catch (Exception e) {
            isError = true;
            messageBody = messageBody + objectType.getDescribe().label + ', CurrentObject: ' + currentObject + ', isHardCopy: ';
            messageBody = messageBody + isHardCopy + ', campo: ' + currentField + ': errore: ' + e.getMessage() + ' \n';
            if (switchBack) {
                gpc.flag_disattiva_trigger_e_reg_conv__c = false;
                upsert gpc;
            }
        }
    }

    global void finish(Database.BatchableContext BC) {
    	
        SObjectType objectType = Schema.getGlobalDescribe().get(currentObject);
        messageBody = messageBody + objectType.getDescribe().label + ': ' + numRecord + '\n';

        AsyncApexJob a = [SELECT Id, Status, NumberOfErrors, JobItemsProcessed,TotalJobItems, CreatedBy.Email
	                      FROM AsyncApexJob
	                      WHERE Id = :BC.getJobId()];
        
        currentIndex++;
        
        if (currentIndex < listOfChilds.size()) {
        	
            Batch_MoveChildsMerged nextBatch = new Batch_MoveChildsMerged();
            
            nextBatch.listOfChilds		= listOfChilds;
            nextBatch.currentIndex		= currentIndex;
            nextBatch.idAccountTarget	= idAccountTarget;
            nextBatch.idAccountSource	= idAccountSource;
            nextBatch.messageBody		= messageBody;
            nextBatch.isError			= isError;
            
            Database.executeBatch(nextBatch);
            
        } else {
        	
            List<Id> vAccountId = new List<Id>();
            vAccountId.add(idAccountSource);
            vAccountId.add(idAccountTarget);
            
            Map<Id, Account> mAccount = new Map<Id, Account>([
                    SELECT Id,Name
                            FROM Account
                            WHERE Id IN:vAccountId
            ]);
            
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[]{
                    a.CreatedBy.Email
            };
            
            Profile SysAdmin = [SELECT Id
	                            FROM Profile
	                            WHERE id=:Cost.PROFILE_ADMIN];
            
            Id SysAdminId = SysAdmin.Id;
            
            Utility__c utility = Utility__c.getInstance(SysAdminId);
            String indirizziUniti = utility.Email_Errori_Merge__c;
            String[] ListaIndirizzi = indirizziUniti.split(',');
            mail.setToAddresses(ListaIndirizzi);

			String subject = 'Data moved from ' + mAccount.get(idAccountSource).Name + ' to ' + mAccount.get(idAccountTarget).Name;

            if (!isError) {
                mail.setSubject(subject);
            } else {
                mail.setSubject(subject + ' with error(s) - account was not deleted');
            }
            
            try {
            	
                Account a2delete = new Account(Id = idAccountSource);
                
                if (!isError) {
                    delete a2delete;
                } else {
                    messageBody = messageBody + 'Cancellazione Account non eseguita, qualche batch è andato in errore. \n';
                }
                
            } catch (Exception e) {
                messageBody = messageBody + 'Errore nella cancellazione Account: ' + e.getMessage();
            }
            
            if (isError) {
                mail.setPlainTextBody(messageBody);
                Messaging.sendEmail(new Messaging.SingleEmailMessage[]{
                        mail
                });
            }
        }
    }

	void updateCurrentUser(User currentUser, Boolean isMerging) {
		
        currentUser.Z_MergingAccount__c = isMerging;
        update currentUser;
    }
}