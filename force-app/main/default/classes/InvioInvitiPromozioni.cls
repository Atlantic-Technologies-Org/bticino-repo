public class InvioInvitiPromozioni {

    //public Id Id { get; set; }
	public CampaignMember member { get; set; }
    public String errorMessage { get; set; }
    public boolean isSuccess;
    //constructor to get the Case record
    public InvioInvitiPromozioni(ApexPages.StandardController controller) {
        member =  (CampaignMember) controller.getRecord();
        isSuccess = false;
    }

    //Method that can is called from the Visual Force page action attribute
    public PageReference GestioneInvito() {
        //Creo membro campagna se non esiste
        UserPermission__c UserPerm = UserPermission__c.getInstance();
        if(!UserPerm.Abilita_Invito_Membri_Campagna__c){
            errorMessage = 'Non hai i permessi per invitare contatti';
            System.debug('Non hai i permessi per invitare contatti');
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,errorMessage));
            return null;
        }
        if(member.ContactId == null){
            errorMessage = 'Il membro campagna non è legato a un nominativo, verificare i dati.';
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,errorMessage));
            return null;
        }
        if(member.Status == 'Iscritto' || member.Status == 'Partecipato'){
            errorMessage = 'Lo stato del membro campagna non permette l\'invito.';
            ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,errorMessage));
            return null;
        }
        Id contactId = member.ContactId;
        Campaign campagna = new Campaign();
        List<Campaign> campaignList = [Select id, name, Z_NomeEmailTemplate__c From Campaign where Id =: member.CampaignId ];
        if(!campaignList.isEmpty())
            campagna = campaignList[0];
        errorMessage = InviaInvito(contactId, campagna);
        if(errorMessage != null){
            if(isSuccess)
                ApexPages.addmessage(new ApexPages.message(ApexPages.severity.CONFIRM,errorMessage));
            else
            	ApexPages.addmessage(new ApexPages.message(ApexPages.severity.ERROR,errorMessage));
            return null;
        }
        else{
            return new PageReference('/'+member.Id); //Returns to the CM page if no error occurs
        }
    }
    
    public String InviaInvito(Id contactId, Campaign campagna){
        string errore;
        List<Emailtemplate> emailTemplateList = [Select Id, name From Emailtemplate where developerName =: campagna.Z_NomeEmailTemplate__c];
        if(emailTemplateList.isEmpty()){
            errore = 'Non è stato selezionato un modello di Email sulla campagna. Compilare il campo Nome Email Template';
            return errore;
        }
        Id emailTemplateId = emailTemplateList[0].Id;
        //List<String> ccSender = new List<String>{userInfo.getUserEmail()};
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        email.templateid = emailTemplateId;
        email.setWhatId(campagna.Id);
        email.targetobjectid = contactId;
        email.setTreatTargetObjectAsRecipient(true);
        //email.setCcAddresses(ccSender);
        List<Messaging.SingleEmailMessage> emailList = new List<Messaging.SingleEmailMessage>{email};
        try {
            Messaging.sendEmail(emailList, true);
        } catch (Exception e) {
            System.debug('Errore nell\' invio mail di invito campagna promozioni: ' +e.getMessage());
            errore = 'Errore nell\' invio mail di invito campagna promozioni';
            return errore;
        }
        member.Z_NumeroInviti__c = member.Z_NumeroInviti__c == null? 1 : member.Z_NumeroInviti__c+1;
        member.Z_EV_DataUltimoInvito__c = datetime.now();
        member.Z_EV_InvitatoDa__c = userInfo.getUserId();
        member.Status = 'Invitato';
        try{
            update member;
        } catch (Exception e) {
            System.debug('Errore nell\' aggiornamento del membro campagna dopo l\'invio della mail per la campagna promozioni: ' +e.getMessage());
            errore = 'Errore nell\' aggiornamento del membro campagna dopo l\'invio della mail per la campagna promozioni';
        }
		errore = 'Invito inviato con successo!';
        isSuccess = true;
        return errore;
    }
    public pagereference back() {
        system.debug('§§§member.Id: '+member.Id);
        PageReference pageRef = new PageReference('/'+member.Id);
        return pageRef;
	}
}