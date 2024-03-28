global class ActionEmailConversation implements Messaging.InboundEmailHandler {
    
    final Integer BYTES_IN_MB = 1048576;
	final Integer MAX_ATTACH_SIZE_MB = 25;
    
	public void AddAttachments (Messaging.InboundEmail email , Id ParentId, Id ownerId ) {
    // Save attachments, if any as files on the Action

        System.debug('ActionEmailConversation::AddAttachments::Begin');
        System.debug('*** AddAttachments ParentId: ' + ParentId  );
        List<String> bigAttachNames = new List<String>();
        if (email.textAttachments !=null ) { 
            System.debug('*** AddAttachments email.textAttachments  size: '  + email.textAttachments.size());
            for (Messaging.InboundEmail.TextAttachment tAttachment : email.textAttachments) {
                
/*
                Attachment attach = new Attachment();
                attach.Name = tAttachment.fileName;
                attach.Body = Blob.valueOf(tAttachment.body);
*/
                Decimal size = tAttachment.body.length()/BYTES_IN_MB;
				String base64body = EncodingUtil.base64Encode(Blob.valueOf(tAttachment.body));
                System.debug('attac size in Megabytes: ' + size);
                if(size < MAX_ATTACH_SIZE_MB){
                    saveTheFile(ParentId, tAttachment.fileName, base64body, ownerId);
                }  
                else{
                    System.debug('attac size too large, in Megabytes: ' + size);
                }   
            }
        }
        if (email.binaryAttachments !=null) {
            System.debug('*** AddAttachments email.binaryAttachments '  );        
            for (Messaging.InboundEmail.BinaryAttachment bAttachment : email.binaryAttachments) {
                /*
                Attachment attach = new Attachment();
                attach.Name = bAttachment.fileName;
                attach.Body = bAttachment.body;
*/
                Decimal size = bAttachment.body.size()/BYTES_IN_MB;
                System.debug('attac size in Megabytes: '+ size);
                String base64body = EncodingUtil.base64Encode(bAttachment.body);
                if(size < MAX_ATTACH_SIZE_MB){
					saveTheFile(ParentId, bAttachment.fileName, base64body, ownerId);
                }  
                else{
                    //handle attachment too large
                    System.debug('attac size too large, in Megabytes: ' + size);
                }
            }
        }
        System.debug('ActionEmailConversation::AddAttachments::End');
    }
    
    public static void saveTheFile(Id parentActionId, String fileName, String base64Data, Id ownerId) { 
        
        System.debug('ActionEmailConversation::saveTheFile::Begin');
        base64Data = EncodingUtil.urlDecode(base64Data, 'UTF-8');
        
        ContentVersion cv = new ContentVersion();
        cv.ContentLocation = 'S';
        //cv.ContentDocumentId = contentDocumentId;
        cv.FirstPublishLocationId = parentActionId; //viene pubblicato direttamente sotto il rec
        cv.VersionData = EncodingUtil.base64Decode(base64Data);
        cv.Title = fileName;
        cv.PathOnClient = fileName;
        cv.OwnerId = ownerId;
        try{
        	insert cv;
        }catch(Exception ex){
        	System.debug('error creating content version: '+ex);         
        }
        
        //***This DEBUG statement must return an Id for the rest of the code to work***
        System.debug('contentDocumentId='+cv.ContentDocumentId);               
/*        EScudo, not needed with FirstPublishLocationId on contentVersion
        List<ContentDocumentLink> cdlList = new List<ContentDocumentLink>();
        Id contentDocId = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id =: cv.Id].ContentDocumentId;
        ContentDocumentLink cdl = new ContentDocumentLink();
        cdl.ContentDocumentId = contentDocId;
        cdl.LinkedEntityId = parentActionId;
        cdl.ShareType = 'V';
        cdlList.add(cdl);

        ContentDocumentLink cdlOwner = new ContentDocumentLink();
        cdlOwner.ContentDocumentId = contentDocId;
        cdlOwner.LinkedEntityId = ownerId;
        cdlOwner.ShareType = 'C';
        cdlList.add(cdlOwner);
        System.debug('cdlOwner: '+cdlOwner);

        try{
        	insert cdlList;
        }catch(exception ex){
        	System.debug('error creating content document link: '+ex);         
        }
*/
        System.debug('ActionEmailConversation::saveTheFile::End');
    }
    
    global Messaging.InboundEmailResult handleInboundEmail(Messaging.InboundEmail email, Messaging.InboundEnvelope envelope) {
		
		Messaging.InboundEmailResult result = new Messaging.InboundEmailResult();
        System.debug('§§§email: '+email);
        String emailSubject = email.subject;
        Integer index = emailSubject.indexOfIgnoreCase('ref#');
		Integer length = emailSubject.length();
		String actionReference = emailSubject.right(length - (index + 4)).substringBefore(']').trim();
		System.debug('test index: '+index);
        System.debug('test reference: '+actionReference);
        List<Action__c> actionRecordList = [SELECT Id, Name, Case__c, Case__r.OwnerId, Case__r.Owner.Email FROM Action__c WHERE SolutioActionName__c =: actionReference ];
        if(actionRecordList.isEmpty()){
           System.debug('error: no action found');
			result.success = false;
			return result;     
        }
        else{
            try {
                
                Action__c action = actionRecordList[0];
 				
                Task newTask = new Task();
                newTask.Subject = emailSubject;
                newTask.ActivityDate = Date.today();
                newTask.TaskSubtype = 'Email';
                newTask.Status = 'Completed';
                newTask.Description = 'To: ';
                newTask.Description += (email.toAddresses != null && !email.toAddresses.isEmpty()) ? email.toAddresses[0] +'\r\n' : '';
                newTask.Description += (email.plainTextBody != null && email.plainTextBody.length() > 32000) ? 'Body: ' + email.plainTextBody.substring(0, 32000) : 'Body: ' + email.plainTextBody;
                newTask.WhatId = action.Id;
                newTask.OwnerId = action.Case__r.OwnerId;
                System.debug('§§§owner id'+ action.Case__r.OwnerId);
                insert newTask;
                System.debug('newTask: '+ newTask);
                //EScudo, 29/07/19 enable after lightning switch
                //EmailMessage currentEmailMessage = createEmailMessageFromInboundEmail(email, action.Id, action.Case__r.OwnerId);
                //system.debug('currentEmailMessage. '+currentEmailMessage);
                AddAttachments(email, action.Id, action.Case__r.OwnerId);

                //GNapoli::[Ticket#00171913] Notifications for Italian CRM
                sendEmailToOwner(email, action, actionReference);
            }
            catch (Exception e) {
                System.debug('error: '+ e);
                result.success = false;
                return result;
            }
            
            result.success = true;
            return result;
        }
	}

    private static void sendEmailToOwner(Messaging.InboundEmail email, Action__c action, String actionReference){

        System.debug('ActionEmailConversation - sendEmailToOwner - email: ' + JSON.serialize(email));
        System.debug('ActionEmailConversation - sendEmailToOwner - actionReference: ' + actionReference);

        Messaging.SingleEmailMessage emailToSend = new Messaging.SingleEmailMessage();

        List<String> toAddresses = new List<String>{action.Case__r.Owner.Email};

        EmailTemplate template = [
                SELECT Id, Subject, Markup
                FROM EmailTemplate
                WHERE DeveloperName = 'InboundEmail'
        ];

        Messaging.SingleEmailMessage fakeEmail = sendFakeEmail(template, action);

        System.debug('ActionEmailConversation - sendEmailToOwner - fakeEmail.getPlainTextBody(): ' + fakeEmail.getHtmlBody());
        String body = fakeEmail.getHtmlBody();
        System.debug('ActionEmailConversation - sendEmailToOwner - body: ' + body);
        System.debug('ActionEmailConversation - sendEmailToOwner - toAddresses: ' + toAddresses);

        emailToSend.toAddresses = toAddresses;
        emailToSend.subject = fakeEmail.getSubject();
        emailToSend.htmlBody = body;
        emailToSend.saveAsActivity = false;
        if (email.textAttachments != null || email.binaryAttachments != null) {
            emailToSend.fileAttachments = getAttachments(email);
        }
        Messaging.sendEmail(new Messaging.SingleEmailMessage[]{
                emailToSend
        });
    }

    private static List<Messaging.EmailFileAttachment> getAttachments(Messaging.InboundEmail email){

        List<Messaging.EmailFileAttachment> attachments = new List<Messaging.EmailFileAttachment>();

        if(email.textAttachments != null) {
            for(Messaging.InboundEmail.TextAttachment textAttch : email.textAttachments){

                Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
                attachment.body = Blob.valueOf(textAttch.body);
                attachment.fileName = textAttch.fileName;
                attachments.add(attachment);
            }
        }

        if(email.binaryAttachments != null){
            for(Messaging.InboundEmail.BinaryAttachment binaryAttch : email.binaryAttachments){

                Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
                attachment.body = binaryAttch.body;
                attachment.fileName = binaryAttch.fileName;
                attachments.add(attachment);
            }
        }

        return attachments;
    }

    static Messaging.SingleEmailMessage sendFakeEmail(EmailTemplate emTempl, Action__c action){

        Savepoint sp = Database.setSavepoint();
        Messaging.SingleEmailMessage mail;

        try{

            mail = new Messaging.SingleEmailMessage();

            //Query random contact for set parameters
            Id contactIdFakeSend = [
                    SELECT Id
                    FROM Contact
                    WHERE Email != NULL LIMIT 1
            ].Id;

            mail.setTargetObjectId(contactIdFakeSend);
            mail.setWhatId(action.Id);
            mail.setTemplateId(emTempl.Id);

            //Sending fake email for merge template fields
            Messaging.sendEmail(new Messaging.SingleEmailMessage[] {mail});

            //Rollback for undo sendEmail
            Database.rollback(sp);

        }catch(Exception ex){

            System.debug('ActionEmailConversation - sendFakeEmail - Exception: ' + ex + ' line: ' + ex.getLineNumber());

            if(sp != null){
                Database.rollback(sp);
            }
        }

        return mail;
    }
/*	
	private EmailMessage createEmailMessageFromInboundEmail(Messaging.InboundEmail email, String actionId, string ownerId) {
		EmailMessage newEmail = new EmailMessage(
			FromAddress = email.fromAddress,
			FromName = email.fromName,
			ToAddress = (email.toAddresses != null && !email.toAddresses.isEmpty()) ? email.toAddresses[0] : null,
			Subject = email.subject,
			TextBody = (email.plainTextBody != null && email.plainTextBody.length() > 32000) ? email.plainTextBody.Substring(0, 32000) : email.plainTextBody,
			HtmlBody = (email.htmlBody != null && email.htmlBody.length() > 32000) ? email.htmlBody.Substring(0, 32000) : email.htmlBody,
			RelatedToId = actionId,
			CcAddress = ( email.ccAddresses != null && !email.ccAddresses.isEmpty()) ? String.join(email.ccAddresses,';') : null ,
			Status = '1' //read
		);
        try{
			insert newEmail;
            system.debug('activity id: ' + newEmail.ActivityId);
            List<Task> emailTask = [Select Id, ownerId from Task where Id =: newEmail.ActivityId];
            if(!emailTask.isEmpty()){
                emailTask[0].OwnerId = ownerId;
                update emailTask[0];
            }
        }
        catch(exception exc){
            system.debug('emailMessage not inserted, error: '+exc);
        }
		return newEmail;
	}
*/
}