@isTest
public class Test_InvioInvitiPromozioni {

    static testmethod void test_InvioInvitiPromozioni(){
    	
    	Test.startTest();
    	
        UserPermission__c UserPerm = new UserPermission__c();
        UserPerm.Abilita_Invito_Membri_Campagna__c = true;
        insert UserPerm;
        
        PageReference pageRef = Page.InvioInvitiPromozioni;
        Test.setCurrentPage(pageRef);    
        List<CampaignMember> cmList = [Select	Id, name, ContactId, Status, CampaignId, Z_EV_InvitatoDa__c,
        										Z_EV_DataUltimoInvito__c, Z_NumeroInviti__c
                             			From	CampaignMember]; 
                                
        for(CampaignMember cm: cmList){
            ApexPages.standardController controller = new ApexPages.standardController(cm);      
            InvioInvitiPromozioni pag = new InvioInvitiPromozioni(controller); 
            pag.GestioneInvito();
            pag.Back();
       }
       
       delete UserPerm;
       ApexPages.standardController controller = new ApexPages.standardController(cmList[0]);
       InvioInvitiPromozioni pag = new InvioInvitiPromozioni(controller);
       pag.GestioneInvito();
       pag.Back();
       
       Test.stopTest();
    }
    
    // da qui, per classe InvitoCampagneServerController
    static testmethod void test_InvitoCampagneGetContact(){
    	
    	Test.startTest();
    	
        List<Contact> contList = [Select	Id
        							from	Contact
        							where	email != null];
        							
        Id contId = contList[0].Id;
        Id cont3Id = contList[1].Id;
        
        List<CampaignMember> campMembList = [Select id, name, campaignId, contactId 
                                             from CampaignMember
                                             where contactId =: cont3Id or contactId =: contId ];
        
        InvitoCampagneServerController.getContactInfo(contId);
        UserPermission__c UserPerm = new UserPermission__c();
        UserPerm.Abilita_Invito_Membri_Campagna__c = true;
        insert UserPerm;
        
        InvitoCampagneServerController.getContactInfo(contId);
                
        String json2 = InvitoCampagneServerController.getPromozioni('Test','Promozione',contId);
        String json = InvitoCampagneServerController.getPromozioni('Test','Promozione',cont3Id);
        system.debug('°°°°json: '+json);
        
        //InvitoCampagneServerController.CustomPromo cp = InvitoCampagneServerController.getCustomPromo(campMembList, camp);
        InvitoCampagneServerController.sendInv(json, cont3Id, '','');
        InvitoCampagneServerController.sendInv(json2, contId, '','');
        
        Test.stopTest();
    }
    
    @testSetup
    static void setupData(){
        
        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;
        
        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;
        
        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
    
		Server__c servCS = TestMethod_Data.createServerCS();
   		insert servCS;
    
		//Creazione custom setting per escludere campagna privacy contatto
		TestMethod_Data.createCampaignCustomSetting();
        
        Account acc = TestMethod_Data.createAccount();
	    acc.Z_Region__c='01';
	    acc.Z_Stato_Fatt__c = true;
	    insert acc;
        
	    WFCAFGUtilities.stop = false;
        
        Lead lead = TestMethod_Data.creaLead();
	    insert lead;
        
        WFCAFGUtilities.stop = false;
        User currentUser = [Select id, name from user where id =: userInfo.getUserId()];
        
        List<Campaign> campaignList = new List<Campaign>();
        for(integer i=0; i<4; i++){
            Campaign camp = TestMethod_Data.createCampaign();
            camp.name += String.valueOf(i);
            camp.Z_NomeEmailTemplate__c = 'Invio_Survey';
            camp.IsActive = true;
            camp.StartDate = Date.today().addDays(-10);
            camp.EndDate = Date.today().addDays(10);
            camp.Status = 'Aperta';
            camp.Z_TargetTipo__c ='Tutti';
            camp.Type = 'Promozione';
            campaignList.add(camp);
        }
        campaignList[1].Name = 'Atlantic';
        campaignList[3].Z_NomeEmailTemplate__c = '';
        insert campaignList;
        
        WFCAFGUtilities.stop = false;
        
        List<Contact> contactList = new List<Contact>();
        for(integer i=0; i<4; i++){
            Contact cont = TestMethod_Data.creaContact();
            cont.AccountId = acc.Id;
            cont.LastName = 'test'+ String.valueOf(i);
            cont.Z_MacroCat__c  =  acc.Z_MacroCat__c;
            if(i != 2)
                cont.email = 'test@test.it';
            contactList.add(cont);
        }
        insert contactList;
        
        List<CampaignMember> campaignMemberList = New List<CampaignMember>();
        
        for(integer i=0; i<4; i++){
            CampaignMember cm3 = new CampaignMember();
            cm3.campaignId = campaignList[i].Id;
            cm3.ContactId = contactList[i].Id;
            cm3.Status = 'Invitato';
            cm3.Z_NumeroInviti__c = 1;
            cm3.Z_EV_InvitatoDa__c = currentUser.Id;
            campaignMemberList.add(cm3);
        }
        campaignMemberList[3].contactId = null;
        campaignMemberList[3].leadId = lead.Id;
        insert campaignMemberList;

    }
}