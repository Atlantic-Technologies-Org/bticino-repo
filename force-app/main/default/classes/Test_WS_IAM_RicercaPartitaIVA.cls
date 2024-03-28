@isTest
private class Test_WS_IAM_RicercaPartitaIVA {
	static testMethod void ricPIVA()
    {
        //---------------------------------------------1° Test con Piva popolata
        WS_IAM_RicercaPartitaIVA.Request	p	=	new	WS_IAM_RicercaPartitaIVA.Request();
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
        acc5.Z_Partita_IVA__c	=	'IT12215610150';
        insert acc5;
        p.partitaIVA			=	acc5.Z_Partita_IVA__c;	
        WS_IAM_RicercaPartitaIVA.RicercaPartitaIVA(p);
        
        //-------------------------------------------1° Test con Piva popolata
        WS_IAM_RicercaPartitaIVA.Request	p1	=	new	WS_IAM_RicercaPartitaIVA.Request();
        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c zipcode6			= TestMethod_Data.createCAP();
        insert zipcode6;
        Z_Nazione__c nation6 		= TestMethod_data.createNazione();
        insert nation6;
        Z_Codice_Oggetto__c codOgg6 	= TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg6; 
        
        //creo Account
        Account acc6 = TestMethod_Data.createAccountNew(zipcode6.Z_Localit__c, zipcode6.Name, zipcode6.Z_provincia__c);
        acc6.Z_Partita_IVA__c	=	'IT12215610150';
        insert acc6;
        p1.partitaIVA			=	null;	
        WS_IAM_RicercaPartitaIVA.RicercaPartitaIVA(p1);
    }
}