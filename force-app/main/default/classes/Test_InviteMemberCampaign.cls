/**
 * Created by lsenesi on 4/24/2019.
 */

@IsTest
private class Test_InviteMemberCampaign {

    static testMethod void testBehavior() {
        CampaignMember campaignMember = [SELECT Id FROM CampaignMember LIMIT 1];
        InviteMemberCampaignCtrl.getPermission();
        InviteMemberCampaignCtrl.getEmail(campaignMember.Id);
        InviteMemberCampaignCtrl.checkContact(campaignMember.Id);
        InviteMemberCampaignCtrl.getCampaign(campaignMember.Id);
        InviteMemberCampaignCtrl.checkMemberStatus(campaignMember.Id);
        InviteMemberCampaignCtrl.sendEmail(campaignMember.Id, 'a@a.it');
    }

    @TestSetup
    static void generateData(){
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Nazione__c nazione = TestMethod_Data.createNazione();
        insert nazione;

        Z_Codice_Oggetto__c codOgg = TestMethod_Data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        Server__c servCS = TestMethod_Data.createServerCS();
        insert servCS;

        TestMethod_Data.createCampaignCustomSetting();

        Account acc = TestMethod_Data.createAccount();
        acc.Z_Region__c='01';
        acc.Z_Stato_Fatt__c = true;
        insert acc;

        WFCAFGUtilities.stop = false;

        Lead lead = TestMethod_Data.creaLead();
        insert lead;

        WFCAFGUtilities.stop = false;
        User currentUser = [SELECT Id, Name FROM User WHERE Id =: UserInfo.getUserId()];

        List<Campaign> campaignList = new List<Campaign>();
        for(Integer i=0; i<4; i++){
            Campaign camp = TestMethod_Data.createCampaign();
            camp.Name += String.valueOf(i);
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
        for(Integer i=0; i<4; i++){
            Contact cont = TestMethod_Data.creaContact();
            cont.AccountId = acc.Id;
            cont.LastName = 'test'+ String.valueOf(i);
            cont.Z_MacroCat__c  =  acc.Z_MacroCat__c;
            if (i != 2) {
                cont.Email = 'test@test.it';
            }
            contactList.add(cont);
        }
        insert contactList;

        List<CampaignMember> campaignMemberList = new List<CampaignMember>();

        for(Integer i=0; i<4; i++){
            CampaignMember cm3 = new CampaignMember();
            cm3.CampaignId = campaignList[i].Id;
            cm3.ContactId = contactList[i].Id;
            cm3.Status = 'Invitato';
            cm3.Z_NumeroInviti__c = 1;
            cm3.Z_EV_InvitatoDa__c = currentUser.Id;
            campaignMemberList.add(cm3);
        }
        campaignMemberList[3].ContactId = null;
        campaignMemberList[3].LeadId = lead.Id;
        insert campaignMemberList;
    }
}