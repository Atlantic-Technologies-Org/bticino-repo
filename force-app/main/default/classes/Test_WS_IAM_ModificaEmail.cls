@isTest
private class Test_WS_IAM_ModificaEmail {
    static testMethod void testModificaEmail()
    {
        //************************Modifica Mail Contact
        WS_IAM_ModificaEmail.Request	r1	=	new	WS_IAM_ModificaEmail.Request();
        //r1.portaleId	=	'a1u8E000000HjDEQA0';
        r1.login		=	'riccardo.rotatori3@gmail.com';
        
        //Creo Portal
        Z_Portale__c			p	=	new	Z_Portale__c();
        p.Z_Attivo__c				=	true;
        //p.Z_Portale_Principale__c	=	'a1u8E0000004CCDQA2';
        p.Z_URL_Principale__c = true;
        insert p;
        r1.portaleId				=	p.Id;
        
        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c zipcode5			= TestMethod_Data.createCAP();
        insert zipcode5;
        Z_Nazione__c nation5 		= TestMethod_data.createNazione();
        insert nation5;
        Z_Codice_Oggetto__c codOgg5 	= TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg5;
      	Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
        TestMethod_Data.createCampaignCustomSetting(); 
        //creo Account
        Account acc5 = TestMethod_Data.createAccountNew(zipcode5.Z_Localit__c, zipcode5.Name, zipcode5.Z_provincia__c);
        insert acc5;
        //Creo Contact
        Contact c5 				= 	TestMethod_Data.creaContact();
        c5.AccountId			=	acc5.Id;
        c5.Z_MacroCat__c		=	Cost.MACROCAT_GG;
        c5.Z_Newsletter__c		=	'N';
        insert c5;
        
        //Creo Portal User
        Z_PortalUser__c	pu1	=	new	Z_PortalUser__c();
        pu1.Z_Login__c		=	r1.login;
        pu1.Z_Contatto__c		=	c5.Id;
        pu1.Z_Lead__c			=	null;
        insert pu1;
		
		WS_IAM_ModificaEmail.ModificaEmail(r1);
        
        //************************Modifica Mail Lead
        WS_IAM_ModificaEmail.Request	r2	=	new	WS_IAM_ModificaEmail.Request();
        //r2.portaleId	=	'a1u8E000000HjDEQA0';
        r2.login		=	'riccardo.rotatori@gmail.com';
        
        //Creo Portal
        Z_Portale__c			p1	=	new	Z_Portale__c();
        p1.Z_Attivo__c				=	true;
        //p1.Z_Portale_Principale__c	=	'a1u8E0000004CCDQA2';
        p1.Z_URL_Principale__c = true;
        insert p1;
        r2.portaleId				=	p1.Id;
        //Creo Lead
        Lead l6 				=	TestMethod_Data.creaLead();
        l6.Email				=	r2.login;
      	insert l6;
        
        //Creo Portal User
        Z_PortalUser__c	pu2		=	new	Z_PortalUser__c();
        pu2.Z_Login__c			=	r2.login;
        pu2.Z_Contatto__c		=	null;
        pu2.Z_Lead__c			=	l6.Id;
        insert pu2;	
        
        WS_IAM_ModificaEmail.ModificaEmail(r2);
        
        //************************Modifica Mail no Contact e no Lead
        WS_IAM_ModificaEmail.Request	r3	=	new	WS_IAM_ModificaEmail.Request();
        r3.login		=	'riccardo.rotatori1@gmail.com';
        
        //Creo Portal
        Z_Portale__c			p2	=	new	Z_Portale__c();
        p2.Z_Attivo__c				=	true;
        //p2.Z_Portale_Principale__c	=	'a1u8E0000004CCDQA2';
        p2.Z_URL_Principale__c = true;
        insert p2;
        r3.portaleId				=	p2.Id;
        
        //Creo Portal User
        Z_PortalUser__c	pu3		=	new	Z_PortalUser__c();
        pu3.Z_Login__c			=	r3.login;
        pu3.Z_Contatto__c		=	null;
        pu3.Z_Lead__c			=	null;
        insert pu3;
        
        WS_IAM_ModificaEmail.ModificaEmail(r3);
        
        //************************Modifica Mail Portal NULL
        WS_IAM_ModificaEmail.Request	r4	=	new	WS_IAM_ModificaEmail.Request();
        r4.login		=	'riccardo.rotatori1@gmail.com';
        
        //Creo Portal
        Z_Portale__c			p3	=	new	Z_Portale__c();
        p3.Z_Attivo__c				=	true;
        //p3.Z_Portale_Principale__c	=	'a1u8E0000004CCDQA2';
        p3.Z_URL_Principale__c = true;
        insert p3;
        r4.portaleId				=	null;
        
        //Creo Portal User
        Z_PortalUser__c	pu4		=	new	Z_PortalUser__c();
        pu4.Z_Login__c			=	'rrotatori@gmail.com';
        insert pu4;
                
        WS_IAM_ModificaEmail.ModificaEmail(r4);
        
        //************************Modifica Mail Portal User NULL
        WS_IAM_ModificaEmail.Request	r5	=	new	WS_IAM_ModificaEmail.Request();
        r5.login		=	'rrotatori8@gmail.com';
        
        //Creo Portal
        Z_Portale__c			p4	=	new	Z_Portale__c();
        p4.Z_Attivo__c				=	true;
        //p4.Z_Portale_Principale__c	=	'a1u8E0000004CCDQA2';
        p4.Z_URL_Principale__c = true;
        insert p4;
        r5.portaleId				=	p4.Id;
        
        //Creo Portal User
        Z_PortalUser__c	pu5		=	new	Z_PortalUser__c();
        pu5.Z_Login__c			=	'rrotatori7@gmail.com';
        insert pu5;
        
                
        WS_IAM_ModificaEmail.ModificaEmail(r5);
    }
}