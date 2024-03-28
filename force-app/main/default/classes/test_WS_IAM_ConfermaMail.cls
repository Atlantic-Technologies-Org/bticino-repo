@isTest
private class test_WS_IAM_ConfermaMail
{  
    static testMethod void testMyWebSvc()
    {
        Test.startTest();
        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap 					= TestMethod_Data.createCAP();
        insert cap;
        Z_Nazione__c nazione 			= TestMethod_data.createNazione();
        insert nazione;
        Z_Codice_Oggetto__c codOgg 	= TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        Codice_Servizi__c codServCS 	= TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
        TestMethod_Data.createCampaignCustomSetting();
        //*********************************Caso in cui l'id del nominativo non è NULL è un CONTACT
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert acc;
        Contact c 				= 	TestMethod_Data.creaContact();
        c.AccountId				=	acc.Id;
        c.Z_MacroCat__c			=	Cost.MACROCAT_GG;
        insert c;
        Z_PortalUser__c pu 	= TestMethod_data.createPortalUser(c.Id,null);
        insert	pu;
        WS_IAM_ConfermaMail.AnagRequest act = new WS_IAM_ConfermaMail.AnagRequest(pu.Z_Contatto__c);
        WS_IAM_ConfermaMail.ConfermaMail(act);
        //*********************************Caso in cui l'id del nominativo non è NULL è un CONTACT ma non è presente nel Portal User
        Account acc1 = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert acc1;
        Contact c1 				= 	TestMethod_Data.creaContact();
        c1.AccountId				=	acc1.Id;
        c1.LastName				=	'LastName1';
        c1.Z_MacroCat__c			=	Cost.MACROCAT_GG;
        insert c1;
        WS_IAM_ConfermaMail.AnagRequest act1 = new WS_IAM_ConfermaMail.AnagRequest(c1.Id);
        WS_IAM_ConfermaMail.ConfermaMail(act1);
        //*********************************Caso in cui l'id del nominativo è NULL
        String idNominativo2	=	null;
        WS_IAM_ConfermaMail.AnagRequest act2 = new WS_IAM_ConfermaMail.AnagRequest(idNominativo2);
        WS_IAM_ConfermaMail.ConfermaMail(act2);
        
        //*********************************Caso in cui l'id del nominativo è un numero
        String idNominativo3	=	'ciao';
        WS_IAM_ConfermaMail.AnagRequest act3 = new WS_IAM_ConfermaMail.AnagRequest(idNominativo3);
        WS_IAM_ConfermaMail.ConfermaMail(act3);
        
        //*********************************Caso in cui l'id del nominativo non è NULL è un LEAD
        /*Lead l 				= TestMethod_Data.creaLead();
insert l;
//WFCAFGUtilities.stop = false;
Z_PortalUser__c pu2	= TestMethod_data.createPortalUser(null,l.Id);
pu2.Z_Login__c = 'test.u1@user.com';

insert	pu2;
//WFCAFGUtilities.stop = false;
WS_IAM_ConfermaMail.AnagRequest act4 = new WS_IAM_ConfermaMail.AnagRequest(pu2.Z_Lead__c);
WS_IAM_ConfermaMail.ConfermaMail(act4);*/
        //*********************************Caso in cui l'id del nominativo non è NULL è un LEAD ma non è presente nel Portal_User
        Lead l1 				= TestMethod_Data.creaLead();
        insert l1;
        //WFCAFGUtilities.stop = false;
        WS_IAM_ConfermaMail.AnagRequest act5 = new WS_IAM_ConfermaMail.AnagRequest(l1.Id);
        WS_IAM_ConfermaMail.ConfermaMail(act5);
        Test.stopTest();
    }
    static testMethod void testMyWebSvc1()
    {
        Test.startTest();
        Campaign__c camp = new Campaign__c();
        camp.Name='Test';
        camp.NomeEmail__c='TestEmail';
        camp.NomeCartaceo__c='TestCart';
        insert camp;
        

	    String year 			= String.valueOf(Date.today().year());
	    String campagnaEmail 	= camp.NomeEmail__c + ' - ' + year;
	    String campagnaCartaceo = camp.NomeCartaceo__c + ' - ' + year;
		
        Campaign campagna = new Campaign();
        campagna.Name = campagnaEmail; insert campagna;
		
        Campaign campagna1 = new Campaign();
        campagna1.Name = campagnaCartaceo; insert campagna1;
        
        Lead l = TestMethod_Data.creaLead();
        insert l;
        //WFCAFGUtilities.stop = false;
        Z_PortalUser__c pu2	= TestMethod_data.createPortalUser(null,l.Id);
        pu2.Z_Login__c = 'test.u1@user.com';
        
        insert	pu2;
        //WFCAFGUtilities.stop = false;
        WS_IAM_ConfermaMail.AnagRequest act4 = new WS_IAM_ConfermaMail.AnagRequest(pu2.Z_Lead__c);
        WS_IAM_ConfermaMail.ConfermaMail(act4);
        Test.stopTest();
        
    }  
    
}