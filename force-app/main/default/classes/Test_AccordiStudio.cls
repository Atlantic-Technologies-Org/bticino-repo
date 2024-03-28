@isTest
private class Test_AccordiStudio {
    //RobertoH2o:09/12/2014
    static testMethod void testClassiAS_01() {
    	// Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
    	Util_LavoroCantiere.Block = True;

    	//Creo un utente appartenente a tale region
		User myUser = TestMethod_Data.createUser();

		myUser.ProfileId = UserInfo.getProfileId();

		system.runAs(myUser){
	    	// Creazione Custom Setting per invio email
	    	TestMethod_Data.createEmailCustomSetting();
		}

    	//Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        Account acc = new Account();
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'Acc test';
        acc.Z_Partita_IVA__c = '00182541005';
        acc.Z_Codice_Fiscale__c = '';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Macrocategoria__c='ST';
        insert acc;
        
        //TestMethod_Data.createIncidenze();

    	// Inserisco un progetto che poi vado a ricercare ed un suo clone
        List<RecordType> rt = [SELECT Id FROM RecordType WHERE DeveloperName='ProgettoBozza'];
        Z_Progetto__c prg = TestMethod_Data.createProgetto();
        prg.Trimestre_primo_ordine__c = 'Q3 - 2023';
        prg.RecordTypeId = rt[0].Id;
        prg.Z_Account__c = acc.Id;
        prg.Z_Nazione__c = 'IT';
        prg.Name = 'Prg';
		prg.Z_Stato_dell_Opportunit__c = 'AGGIUDICATA';
        insert prg;
        
		// Inserisco un cliente coinvolto in IN GARA
        Z_Clienti_Coinvolti__c cc1 = new Z_Clienti_Coinvolti__c();
        cc1.Z_Progetto__c = prg.Id;
        cc1.Z_Account__c = acc.Id;
        cc1.Z_Ruolo_Cliente__c = Cost.RUOLO_CLIENTE_IQ_AGGIUDICATARIO;
        insert cc1;

        // Crea i concorrenti per l'inserimento dei risultati
        List<Z_Concorrente_tab__c> lcnc =  TestMethod_Data.createCncRisultati();
        insert lcnc;

        /*Dario Buitta 2023-09-19 Pulizia
        // Inserisco un risultato
        Z_Risultati__c ri = TestMethod_Data.createRisultati( prg , lcnc[0].id);
        insert ri;*/

        test.startTest();

        // Creo Accordo Studio con Pot Ie = 0 e Cliente con ruolo non idoneo
        Z_Accordo_Studio__c acs = new Z_Accordo_Studio__c();
        acs.Z_Progetto__c = prg.id;
        acs.Z_Studio__c = acc.id;
        acs.Z_Percentuale_Pers__c = 2;
        acs.Z_Percentuale_std__c = '3';
        acs.Z_Corr_Max_Er__c = 200;
        acs.Z_Data_Accordo__c = Date.today();
        acs.Z_Stato__c = 'Bozza';
        insert acs;


        
        PageReference pageRef = Page.AccordiStudio_PreviewSkChiusura;
        pageRef.getParameters().put('id', String.valueOf(acs.Id));
        Test.setCurrentPage(pageRef);
        ApexPages.StandardController sc = new ApexPages.StandardController(acs);
        AccordiStudio_PreviewSkChiusura accsPage = new AccordiStudio_PreviewSkChiusura(sc);
        accsPage.cancel();

        //Dario Buitta 2023-09-19 Pulizia
        acs.Z_Stato__c = 'Approvato';
        update acs;
        //ApexPages.StandardController sc2 = new ApexPages.StandardController(acs);
        //AccordiStudio_PreviewSkChiusura accsPage2 = new AccordiStudio_PreviewSkChiusura(sc2);

        PageReference pageRef2 = Page.AccordiStudio_StampaSkChiusura;
        Test.setCurrentPage(pageRef2);
        ApexPages.currentPage().getParameters().put('idacst', acs.Id);
        AccordiStudio_StampaSkChiusura accsPage3 = new AccordiStudio_StampaSkChiusura();



        test.stopTest();
    }
    
    static testMethod void testClassiAS_02() {
    	// Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
    	Util_LavoroCantiere.Block = True;

    	//Creo un utente appartenente a tale region
		User myUser = TestMethod_Data.createUser();

		myUser.ProfileId = UserInfo.getProfileId();

		system.runAs(myUser){
	    	// Creazione Custom Setting per invio email
	    	TestMethod_Data.createEmailCustomSetting();
		}

    	//Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        Account acc = new Account();
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'Acc test';
        acc.Z_Partita_IVA__c = '00182541005';
        acc.Z_Codice_Fiscale__c = '';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Macrocategoria__c='ST';
        insert acc;
        
        //TestMethod_Data.createIncidenze();

    	// Inserisco un progetto che poi vado a ricercare ed un suo clone
        List<RecordType> rt = [SELECT Id FROM RecordType WHERE DeveloperName='ProgettoBozza'];
        Z_Progetto__c prg = TestMethod_Data.createProgetto();
        prg.Trimestre_primo_ordine__c = 'Q3 - 2023';
        prg.RecordTypeId = rt[0].Id;
        prg.Z_Account__c = acc.Id;
        prg.Z_Nazione__c = 'IT';
        prg.Name = 'Prg';
		prg.Z_Stato_dell_Opportunit__c = 'AGGIUDICATA';
        insert prg;
        
		// Inserisco un cliente coinvolto in IN GARA
        Z_Clienti_Coinvolti__c cc1 = new Z_Clienti_Coinvolti__c();
        cc1.Z_Progetto__c = prg.Id;
        cc1.Z_Account__c = acc.Id;
        cc1.Z_Ruolo_Cliente__c = Cost.RUOLO_CLIENTE_IQ_AGGIUDICATARIO;
        insert cc1;

        // Crea i concorrenti per l'inserimento dei risultati
        List<Z_Concorrente_tab__c> lcnc =  TestMethod_Data.createCncRisultati();
        insert lcnc;

        /*Dario Buitta 2023-09-19 Pulizia
        // Inserisco un risultato
        Z_Risultati__c ri = TestMethod_Data.createRisultati( prg , lcnc[0].id);
        insert ri;*/

        test.startTest();

        // Creo Accordo Studio con Pot Ie = 0 e Cliente con ruolo non idoneo
        Z_Accordo_Studio__c acs = new Z_Accordo_Studio__c();
        acs.Z_Progetto__c = prg.id;
        acs.Z_Studio__c = acc.id;
        acs.Z_Percentuale_Pers__c = 2;
        acs.Z_Percentuale_std__c = '3';
        acs.Z_Corr_Max_Er__c = 200;
        acs.Z_Data_Accordo__c = Date.today();
        acs.Z_Stato__c = 'Bozza';
        insert acs;


        
        PageReference pageRef = Page.AccordiStudio_previewDocAs;
        pageRef.getParameters().put('id', String.valueOf(acs.Id));
        Test.setCurrentPage(pageRef);
        ApexPages.StandardController sc = new ApexPages.StandardController(acs);
        AccordiStudio_previewDocAs accsPage = new AccordiStudio_previewDocAs(sc);
        accsPage.cancel();
        test.stopTest();
    }

}