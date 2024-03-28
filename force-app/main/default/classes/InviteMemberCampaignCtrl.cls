/**
*	Autore:			Lorenzo Senesi
*	Data creazione:	24/04/2019
*	Descrizione:	Controllore componente Lightning per invito nominativi
*					da membro campagna per eventi BT
*
*	Classi di test:	Test_InviteMemberCampaign
*
**/
public class InviteMemberCampaignCtrl {

    public static final String CLASS_NAME = InviteMemberCampaignCtrl.class.getName();

    @AuraEnabled
    public static Boolean getPermission(){
        UserPermission__c userPerm = UserPermission__c.getInstance();
        System.debug('### ' + CLASS_NAME + ' USER PERMISSION: ' + userPerm.Abilita_Invito_Membri_Campagna__c);
        return userPerm.Abilita_Invito_Membri_Campagna__c;
    }

    @AuraEnabled
    public static Boolean checkMemberStatus(Id campaignMemberId){
        CampaignMember campMemb = retrieveCampaignMember(campaignMemberId);
        System.debug('### ' + CLASS_NAME + ' STATUS MEMBER: ' + campMemb.Status);
        return (campMemb.Status == 'Iscritto' || campMemb.Status == 'Partecipato');
    }

    @AuraEnabled
    public static Boolean checkContact(Id campaignMemberId){
        CampaignMember campMemb = retrieveCampaignMember(campaignMemberId);
        System.debug('### ' + CLASS_NAME + ' CONTACT ID: ' + campMemb.ContactId);
        return campMemb.ContactId == null;
    }

    @AuraEnabled
    public static String getCampaign(Id campaignMemberId){
        String campaignName = '';
        CampaignMember campMemb = retrieveCampaignMember(campaignMemberId);
        if (campMemb!= null) {
            campaignName = campMemb.Campaign.Name;
            System.debug('### ' + CLASS_NAME + ' CAMPAIGN NAME: ' + campMemb.Campaign.Name);
        }
        return campaignName;
    }

    @AuraEnabled
    public static String getEmail(Id campaignMemberId){
        String email = '';
        CampaignMember campMemb = retrieveCampaignMember(campaignMemberId);
        if (campMemb!=null) {
            email = campMemb.EmailEventi__c != null ? campMemb.EmailEventi__c : campMemb.Email;
            System.debug('### ' + CLASS_NAME + ' EMAIL: ' + campMemb.Email + ' EMAIL EVENTI: ' + campMemb.EmailEventi__c);
        }
        return email;
    }

    @AuraEnabled
    public static String sendEmail(Id campaignMemberId, String email){
    	
    	String retVal	=	'Ok';
    	
        CampaignMember campMemb = retrieveCampaignMember(campaignMemberId);
        
        Campaign camp = [SELECT Id, Z_NomeEmailTemplate__c
        				FROM	Campaign
        				WHERE	Id = :campMemb.CampaignId];
        				
        List<EmailTemplate> emailTemplateList = [SELECT Id, Name
        										FROM	EmailTemplate
        										WHERE	DeveloperName = :camp.Z_NomeEmailTemplate__c];
        if (emailTemplateList.isEmpty()) {
            return 'No Template';
        }
        
        System.debug('### ' + CLASS_NAME + ' EMAIL TEMPLATE: ' + emailTemplateList[0].Name);

		Savepoint sp =	Database.setSavepoint();
		
		try {
        	
            updateCampaignMember(campMemb, email);
        } catch (Exception e){
        	
        	runRollback(sp);
        	
        	String msgPrefix	=	'Errore nell\' aggiornamento del membro campagna dopo l\'invio della mail per la campagna promozioni';
        	
            System.debug(msgPrefix +': ' +e.getMessage());
            return msgPrefix;
        }

        try {
        	
            createMail(emailTemplateList, email, camp.Id, campMemb);
        } catch (Exception e) {
        	
        	runRollback(sp);
        	
        	String msgPrefix	=	'Errore nell\' invio mail di invito campagna promozioni';
        	
            System.debug(msgPrefix+': ' +e.getMessage());
            return msgPrefix;
        }
        
        return retVal;
    }
    
    static void runRollback(Savepoint sp){
    	
    	if(sp!=null)
			Database.rollback(sp);
    }

	static CampaignMember retrieveCampaignMember(Id campMembId){
    	
        return [SELECT	Id, Email, EmailEventi__c, CampaignId, Campaign.Name, Status, ContactId,
						Z_NumeroInviti__c, Z_EV_DataUltimoInvito__c, Z_EV_InvitatoDa__c,
						Contact.FirstName, Contact.LastName, Contact.AccountId
				FROM	CampaignMember
				WHERE	Id = :campMembId
				FOR UPDATE];
    }

	static void updateCampaignMember(CampaignMember campMemb, String email){
    	
        campMemb.Z_NumeroInviti__c = campMemb.Z_NumeroInviti__c == null ? 1 : campMemb.Z_NumeroInviti__c+1;
        campMemb.Z_EV_DataUltimoInvito__c = Datetime.now();
        campMemb.Z_EV_InvitatoDa__c = UserInfo.getUserId();
        campMemb.Status = 'Invitato';
        
        if (campMemb.EmailEventi__c != email) {
            campMemb.EmailEventi__c = email;
        }
        
        update campMemb;
        System.debug('### ' + CLASS_NAME + ' CAMPAIGN MEMBER UPDATED: ' + campMemb);

    }
    
	static void createMail(List<EmailTemplate> emailTemplateList, String email, Id campId, CampaignMember cm){
    	
		//03/05/2019:ABorsani:aggiunta per invio email a indirizzo desiderato creando contatto fittizio
        //						Ticket 00024268 - Pulsanti invito nominativi/lead
        Contact tmpCon	=	new	Contact(AccountId	= cm.Contact.AccountId,
        								FirstName	= cm.Contact.FirstName,
        								LastName   	= cm.Contact.LastName,
        								Email		= cm.EmailEventi__c,
        								Z_Nominativo_Principale__c	= false,
        								ReferenteEmail__c			= cm.ContactId);
        				
        Database.DMLOptions dml = new Database.DMLOptions();
        dml.DuplicateRuleHeader.allowSave   = true;
        dml.optAllOrNone                    = true;
        WFCAFGUtilities.stop = true;
		Database.insert(tmpCon, dml);
		
		//
    	
        List<String> toAddress = new List<String>();
        toAddress.add(email);
        Id emailTemplateId = emailTemplateList[0].Id;
        
        Messaging.SingleEmailMessage emailToSent = new Messaging.SingleEmailMessage();
        //emailToSent.setToAddresses(toAddress);
        emailToSent.templateId = emailTemplateId;
        emailToSent.setWhatId(campId);
        emailToSent.targetObjectId = tmpCon.Id;
        
        List<Messaging.SingleEmailMessage> emailList = new List<Messaging.SingleEmailMessage>{emailToSent};
        Messaging.sendEmail(emailList, true);
        
        //03/05/2019:ABorsani: spostamento task invio email sul contatto originale per Ticket 00024268 - Pulsanti invito nominativi/lead
        List<Task>	listTask	=	[select id, whoId
        							from	Task
        							where	whoId=:tmpCon.Id];
        												
        for(Task taEmail:	listTask){
        
        	taEmail.whoId	=	cm.ContactId;
        }
        update listTask;
        //
        
        //03/05/2019:ABorsani: cancellazione contatto fittizio per Ticket 00024268 - Pulsanti invito nominativi/lead
        delete tmpCon;
        //
    }
}