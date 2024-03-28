@isTest
private class Test_AccordiMHR {
    /* *******************************
     * Test delle CLASSI per Accordi *
     * My Home Ready        		 *
     * ***************************** */

    //RobertoH2o:15/01/2016
    static testMethod void testClassiAMHR() {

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

        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        acc.OwnerId = UserInfo.getUserId();
        insert acc;

        //TestMethod_Data.createIncidenze();

    	// Inserisco un progetto che poi vado a ricercare ed un suo clone
        Z_Progetto__c prg = TestMethod_Data.createProgetto(acc , cap, nazione);
        prg.Z_Stato_dell_Opportunit__c = cost.PROGETTO_STATO_IN_PROGETTAZIONE;
        prg.Z_Potenziale_IE__c = 1500;
        prg.Z_Chiusura_Prevista_Progetto__c = date.Today().addDays(30);
        prg.Z_Indirizzo__c = 'Viale Borri';
        prg.Z_Numero_Unit__c = 123;


        // Imposto un tipo accordo non abilitato alla creazione AS
        prg.Z_Accordo_S_Tecnico__c = 'ACCORDO IMMOBILIARE';
        insert prg;

		// Inserisco un cliente coinvolto in IN GARA
        Z_Clienti_Coinvolti__c cc1 = TestMethod_Data.createClienteCoinvoltoAcc( prg, acc );
        cc1.Z_Ruolo_Cliente__c = Cost.RUOLO_CLIENTE_PROGETTO_ESECUTIVO;
        insert cc1;

        // Crea i concorrenti per l'inserimento dei risultati
        //List<Z_Concorrente_tab__c> lcnc =  TestMethod_Data.createCncRisultati();
        //insert lcnc;

        // Inserisco un risultato
        //Z_Risultati__c ri = TestMethod_Data.createRisultati( prg , lcnc[0].id);
        //insert ri;

        test.startTest();

		// Test della pagina vforce CreaDaCliCoinv di creazione Accordo MHR
        test.setCurrentPageReference(new pagereference ('/apex/AccordoMHR_CreaDaCliCoinv'));
        map<string, string> mapparams = apexpages.currentPage().getParameters();
        mapparams.put('idCc', cc1.id);
        mapparams.put('idLv', prg.id);

        AccordoMHR_CreaDaCliCoinv AMHRCDC = new AccordoMHR_CreaDaCliCoinv();
        AMHRCDC.insertAccordo();

        // Imposto un tipo accordo non abilitato alla creazione AS
        prg.Z_Accordo_S_Tecnico__c = 'ACCORDO STUDIO TECNICO';
        prg.Z_Potenziale_IE__c = 15000;

        //Imposto data chiusura prevista minore della data di sistema
        prg.Z_Chiusura_Prevista_Progetto__c = date.newInstance(2001,01,31) ;
        prg.DataConsPrevAbitazioni__c = system.today();
        variabilistatiche.runSuddividiPotenziale = false;
        update prg;


        //Aggiorno il ruolo del cliente IMMOBILIARE
        cc1.Z_Ruolo_Cliente__c = Cost.RUOLO_CLIENTE_IMMOBILIARE;
		update cc1;

		AMHRCDC = new AccordoMHR_CreaDaCliCoinv();
        AMHRCDC.insertAccordo();

        // Creo Accordo MHR
        Z_AccordoMHR__c amhr = new Z_AccordoMHR__c();
        amhr.Z_Progetto__c = prg.id;
        amhr.Z_Account__c = acc.id;
        amhr.Z_Tipo_Accordo__c = 'MyHome';
        amhr.Z_SerieCivile__c = 'Axolute Air';
        amhr.Z_ObblighiBT__c = 'Supporto alla preventivazione;Supporto tecnico alla progettazione;Collaborazione nella promozione dell’immobile;Formazione commerciale;Messa in servizio gratuita;Estensione garanzia;Inserimento nel sito web di BTicino';

        insert amhr;

        // Creo Dotazione MHR
        Z_DotazAccordoMHR__c dmhr = new Z_DotazAccordoMHR__c();
        dmhr.Z_AccordoMHR__c = amhr.id;
        dmhr.Z_Capitolato__c = true;
        dmhr.Z_Predisp__c = false;
        dmhr.Z_Note__c = 'Note DOtazione';
        dmhr.Z_Funzione__c = 'Automazione luci';
        insert dmhr;

        // Creo Contributo MHR
        Z_ContributoMHR__c cmhr = new Z_ContributoMHR__c();
        cmhr.Z_AccordoMHR__c = amhr.id;
        cmhr.Z_Tipo__c = 'Utilizzo del logo';
        cmhr.Z_Note__c = 'Disponibilità dei loghi Bticino My Home Ready';
        cmhr.Z_Importo__c = 12300;
        cmhr.Z_Data__c = Date.newInstance(2016,02,25);
        insert cmhr;


        // Imposto Data chiusura prevista maggiore data di sistema
        prg.Z_Chiusura_Prevista_Progetto__c = date.newInstance(2025,01,31) ;

        update prg;

        AMHRCDC = new AccordoMHR_CreaDaCliCoinv();
        AMHRCDC.insertAccordo();

        // Copertura metodo Back
        AMHRCDC.back();


        // Update per copertura trigger invio EMail e impostazione stato IN APPROVAZIONE per
        //	copertura Preview e stampa non permessa
        AMHRCDC.accMHR = amhr;
        AMHRCDC.accMHR.Z_Stato__c = 'In Approvazione';
        AMHRCDC = new AccordoMHR_CreaDaCliCoinv();
        AMHRCDC.insertAccordo();

        AMHRCDC.accMHR = amhr;
        update AMHRCDC.accMHR ;

        test.stopTest();

         mapparams.clear();

        // Test pagina di Preview con condizioni non valide
        AccordoMHR_previewStampa AMPS = new AccordoMHR_previewStampa(new ApexPages.StandardController (AMHRCDC.accMHR) );


        // Test pagina di Stampa con condizioni non valide
         AccordoMHR_Stampa AMS = new AccordoMHR_Stampa(new ApexPages.StandardController (AMHRCDC.accMHR) );

         // Impostazione stato APPROVATO per copertura Preview e stampa permessa
        AMHRCDC.accMHR.Z_Stato__c = Util_AccordoMHR.STAGE_Acquisito;
        AMHRCDC.accMHR.Z_FirmaAccordo__c = true;
        update  AMHRCDC.accMHR;

        // Test pagina di Preview con condizioni valide
        AMPS = new AccordoMHR_previewStampa(new ApexPages.StandardController (AMHRCDC.accMHR) );

        // Test pagina di Stampa con condizioni valide
        AMS = new AccordoMHR_Stampa(new ApexPages.StandardController (AMHRCDC.accMHR) );

		AccordoMHR_Dettaglio ACMD = new AccordoMHR_Dettaglio(new ApexPages.StandardController (AMHRCDC.accMHR) );

		// Test Metodo Salva
		ACMD.Salva();

		// Test Annulla Approvazione
		AccordoMHR_Dettaglio.AnnullaAppr(ACMD.accMHR.Id);

		// Test Revoca
		AccordoMHR_Dettaglio.Revoca(ACMD.accMHR.Id);

		// Test Ripristina
		AccordoMHR_Dettaglio.Ripristina(ACMD.accMHR.Id);

      	delete amhr;
        AMHRCDC = new AccordoMHR_CreaDaCliCoinv();

    }
}