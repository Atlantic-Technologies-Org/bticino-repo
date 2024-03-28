@isTest
private class Test_Clienti_Coinvolti {

    /* ************************************************ *
     * Test dei TRIGGER dei Clienti Coinvolti - PRG     *
     * ************************************************ */

    //AlbertoF:17.01.2012
    static testMethod void testTriggerCC1() {

        /* Test TRIGGER:
         * ClientiCoinvolti_AI_AU_AD_AUD_Calcola_Region_di_competenza_Progetto
         * ClientiCoinvolti_AI_AU_AD_AUD_Aggiorna_Stato_PRG
         * ClientiCoinvolti_BI_BU_Verifica_Esistenza_Cliente
         * (ClientiCoinvolti_AI_AU_AUD_Aggiorna_Numero_Region)
         *
         * CONDIZIONI:
         * Inserisco un cliente coinvolto inserendo un progetto e lo metto IQ Aggiudicatario
         * Inserisco un altro cliente coinvolto in IN GARA e riporto il progetto in IN GARA cambiando il ruolo all'IQ Aggiudicatario
         */
         // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
    	Util_LavoroCantiere.Block = True;
        // Inserisco un progetto così viene inserito anche il suo cliente coinvolto
        List<Z_Progetto__c> progList = [Select id, name from Z_Progetto__c limit 100];
        system.debug('ES porgList: '+progList);
        Z_Progetto__c nuovoProgetto = TestMethod_Data.createProgetto();
        insert nuovoProgetto;


        // Cambio il ruolo al cliente coinvolto mettendolo IQ Aggiudicatario
        //Z_Clienti_Coinvolti__c cc = [Select Id, Z_Ruolo_Cliente__c From Z_Clienti_Coinvolti__c Where Z_Progetto__c = :nuovoProgetto.Id];
        //cc.Z_Ruolo_Cliente__c = Cost.RUOLO_CLIENTE_IQ_AGGIUDICATARIO;
        //update cc;


        Z_Clienti_Coinvolti__c cc = TestMethod_Data.createClienteCoinvolto(nuovoProgetto);
        cc.Z_Ruolo_Cliente__c = Cost.RUOLO_CLIENTE_IQ_AGGIUDICATARIO;
        insert cc;

        // Riporto lo stato in IN GARA
        test.StartTest();
        cc.Z_Ruolo_Cliente__c = Cost.RUOLO_CLIENTE_IQ_GARA;
        update cc;
        test.StopTest();

    }


    /*
    //AlbertoF:18.01.2012
    static testMethod void testTriggerCC2Bis() {

        /* Test TRIGGER:
         * ClientiCoinvolti_BI_Aggiorna_Venditore_Associato [1]
         *
         * CONDIZIONI:
         * Inserisco un progetto così viene inserito anche il suo cliente coinvolto che ha per titolare un RM
         *
        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
    	Util_LavoroCantiere.Block = True;

        Test.startTest();

        // Inserisco un progetto così viene inserito anche il suo cliente coinvolto
        Z_Progetto__c nuovoProgetto = TestMethod_Data.createProgetto();
        insert nuovoProgetto;

        // Inserisco un cliente coinvolto che ha per titolare un RM
        UserRole uR = [select Id from UserRole where Name like: Cost.RVM_LIKE_QUERY limit 1];

        User usRVM;
        system.runAs(new User(Id=userInfo.getUserId())){

        	usRVM 						= TestMethod_Data.createUser();
        	usRVM.userRoleId 			= ur.Id;
        	usRVM.ProfileId				= userinfo.getProfileId();
        	usRVM.Z_Tipo_Auto__c 		= 'Scheda Carburante';
        	usRVM.Z_Dimissionario__c 	= true;
        	insert usRVM;
        }

        //User u = [select Id from User where IsActive = true and UserRoleId = :uR.Id limit 1];

        Account acc = TestMethod_Data.createAccount();
        acc.OwnerId = usRVM.Id;
        insert acc;

		Z_Clienti_Coinvolti__c cc1 	= TestMethod_Data.createClienteCoinvolto(nuovoProgetto);
		try{

	    	cc1.Z_Ruolo_Cliente__c 		= Cost.RUOLO_CLIENTE_IQ_GARA;
	    	cc1.Z_Account__c 			= acc.Id;
	    	cc1.Z_Utente__c				= usRVM.Id;
	    	insert cc1;

    		system.assert(false);
		}catch(Exception e){

			system.assert(true,'ATTENZIONE: impossibile assegnare il venditore associato perché è un RM e non può essere inserito nel Team Azione.');
		}

        //Ripetizione con copertura altro caso
        ProjectUtilities.createFromProject = true;
        insert cc1;

        Test.stopTest();
    }*/

    static testMethod void testTriggerCC3() {

        /* Test Trigger:
         * ClientiCoinvolti_BI_Aggiorna_Venditore_Associato [2]
         *
         * CONDIZIONI:
         * Inserisco un progetto con cliente avente titolare un RM
         * Inserisco un bando con cliente avente titolare un RM e poi lo inserisco come SEG-KAP
         */

        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
    	Util_LavoroCantiere.Block = True;

        User u1 = TestMethod_Data.createUserBando();

        // Ricavo un cliente il cui titolare sia un RM e dimissionario e ...
        UserRole uR = [select Id from UserRole where Name like: Cost.RVM_LIKE_QUERY limit 1];

        system.runAs(new User(Id=userInfo.getUserId())){

        	User usRVM 				= TestMethod_Data.createUser();
        	usRVM.userRoleId 		= ur.Id;
        	usRVM.ProfileId			= userinfo.getProfileId();
        	usRVM.Z_Tipo_Auto__c 	= 'Scheda Carburante';
        	insert usRVM;
        }

        User u = [select Id, Z_Dimissionario__c from User where IsActive = true and UserRoleId = :uR.Id limit 1];
        u.Z_Dimissionario__c = true;
        update u;

        Test.StartTest();

		System.RunAs(u1){
            Account acc = [select Id from Account where Name = 'Scudo' limit 1];
           // acc.ownerId = UserInfo.getUserId();
            //update acc;
            // ... inserisco un progetto così viene inserito anche il suo cliente coinvolto ma...
            Z_Progetto__c nuovoProgetto1 = TestMethod_Data.createProgetto();
            try {
                // ...inserisco come cliente coinvolto quello con titolare l'RM dimissionario
                nuovoProgetto1.z_account__c = acc.Id;
                insert nuovoProgetto1;
            } catch (Exception e) {
                system.debug('ALB cc - '+e);
            }

            // Inserisco un bando così viene inserito anche il suo cliente coinvolto ma...
            Z_Progetto__c nuovoBando = TestMethod_Data.createBando();
            try {
                // ...inserisco come cliente coinvolto quello con titolare l'RM dimissionario
                nuovoBando.z_account__c = acc.Id;
                insert nuovoBando;
            } catch (Exception e) {
                system.debug('ALB cc - '+e);
            }
		}

        System.RunAs(u1){
            Account acc = [select Id from Account where Name = 'Scudo' limit 1];
            // Inserisco un bando come SEG-KAP così viene inserito anche il suo cliente coinvolto ma...
            Z_Progetto__c nuovoBando1 = TestMethod_Data.createBando();
            try {
                // ...inserisco come cliente coinvolto quello con titolare l'RM dimissionario
                nuovoBando1.z_account__c = acc.Id;
                insert nuovoBando1;
            } catch (Exception e) {
                system.debug('ALB cc - '+e);
            }
        }

        Test.StopTest();

    }
    /*
    static testMethod void testTriggerCC4() {

         Test TRIGGER:
         * ClienteCoinvolti_BD_AUD_Blocca_se_Scheda_Chiusa_o_Sospesa_o_Bando [1]
         *
         * CONDIZIONI
         * Inserisco un progetto e cerco di cancellare e ripristinare un cliente coinvolto quando è sospeso
         *
         // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
    	Util_LavoroCantiere.Block = True;
        // Inserisco un progetto e quindi il suo cliente coinvolto
        Z_Progetto__c nuovoProgetto = TestMethod_Data.createProgetto();
        insert nuovoProgetto;

        // Recupero il cliente coinvolto di riferimento
        Z_Clienti_Coinvolti__c cc0 = [Select Id, Z_Ruolo_Cliente__c, Z_Utente__c, Z_Account__c From Z_Clienti_Coinvolti__c
                                     Where Z_Progetto__c = :nuovoProgetto.Id limit 1];

        // Inserisco un altro cliente coinvolto e...
        UserRole uR = [select Id from UserRole where Name like 'FTC-MKT%' limit 1];
        User u1 = [select Id from User where IsActive = true and Id != :cc0.Z_Utente__c and UserRoleId = :uR.Id limit 1];
        Account acc = [select Id, OwnerId from Account where Name = 'Scudo' limit 1];
        //Account acc = [select Id, OwnerId from Account limit 1];
        Z_Clienti_Coinvolti__c cc = TestMethod_Data.createClienteCoinvoltoAcc(nuovoProgetto,acc);
        insert cc;

        // ... cancello il cliente coinvolto
        delete cc;

        Test.StartTest();

        // Sospendo il progetto
        nuovoProgetto.Z_Stato_dell_Opportunit__c = 'SOSPESA';
        nuovoProgetto.Z_Sospesa_Fino_a__c = Date.Today();
        update nuovoProgetto;

        // Provo a ripristinare il cliente coinvolto cancellato
        try {
            undelete cc;
        } catch (Exception e) {
            system.debug('ALB prg - '+e);
        }

        // Provo a cancellare il cliente coinvolto di riferimento
        Z_Clienti_Coinvolti__c cc1 = [Select Id, Z_Ruolo_Cliente__c From Z_Clienti_Coinvolti__c Where Z_Progetto__c = :nuovoProgetto.Id and Id != :cc.Id limit 1];
        try {
            delete cc1;
        } catch (Exception e) {
            system.debug('ALB prg - '+e);
        }

        Test.StopTest();

    } */
    /*
    static testMethod void testTriggerCC5() {

        /* Test TRIGGER:
         * ClienteCoinvolti_BD_AUD_Blocca_se_Scheda_Chiusa_o_Sospesa_o_Bando [2]
         *
         * CONDIZIONI
         * Inserisco un progetto e cerco di cancellare e ripristinare un cliente coinvolto quando è chiuso o bando

         User u1 = TestMethod_Data.createUserBando();
         // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
    	Util_LavoroCantiere.Block = True;
        // Inserisco un progetto e quindi il suo cliente coinvolto

        Z_Progetto__c nuovoBando;
        System.RunAs(u1){
        Z_Progetto__c nuovoProgetto = TestMethod_Data.createProgetto();
        nuovoProgetto.Z_Tipo_di_Opportunita__c = 'CANTIERE';
        insert nuovoProgetto;

        nuovoProgetto.Z_Blocca_Scheda_Chiusa__c = true;
        update nuovoProgetto;

        // Provo a cancellare il cliente coinvolto di riferimento
        Z_Clienti_Coinvolti__c cc = [Select Id, Z_Ruolo_Cliente__c From Z_Clienti_Coinvolti__c Where Z_Progetto__c = :nuovoProgetto.Id limit 1];
        try {
            delete cc;
        } catch (Exception e) {
            system.debug('ALB prg - '+e);
        }
        }
        Test.StartTest();
		System.RunAs(u1){


        // Inserisco un bando come SEG-KAP e poi provo a cancellare il cliente coinvolto

        //10/09/2013:Disattivata Silvana Baggi
        //User u1 = [select id from User where alias='sbagg'];

            nuovoBando = TestMethod_Data.createBando();
            try {
                insert nuovoBando;
            } catch (Exception e) {
                system.debug('ALB bnd - '+e);
            }
            nuovoBando.OwnerId = UserInfo.GetUserId();
            try{
            	update nuovoBando;
            } catch (Exception e) {
                system.debug('ALB bnd - '+e);
            }
        }
        User u2 = [select id from User where Id = :UserInfo.GetUserId()];
        System.RunAs(u2){
            List<Z_Clienti_Coinvolti__c> ccbList = [Select Id, Z_Ruolo_Cliente__c From Z_Clienti_Coinvolti__c Where Z_Progetto__c = :nuovoBando.Id];
            if(!ccbList.isEmpty())
                delete ccbList;
        }
        Test.StopTest();
    }*/

    // AlbertoF:19.01.2012
    static testMethod void testTriggerCC6() {

        /* Test TRIGGER:
         * ClienteCoinvolti_BU_Controlla_Venditore_Associato
         *
         * CONDIZIONI
         * Inserisco un progetto e cambio il venditore associato al suo cliente coinvolto
         */

        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
    	Util_LavoroCantiere.Block = True;

        // Inserisco un progetto e quindi il suo cliente coinvolto

        Z_Progetto__c nuovoProgetto = TestMethod_Data.createProgetto();
        insert nuovoProgetto;


        Z_Clienti_Coinvolti__c ccInsert = TestMethod_Data.createClienteCoinvolto(nuovoProgetto);
        ccInsert.Z_Ruolo_Cliente__c = Cost.RUOLO_CLIENTE_IQ_AGGIUDICATARIO;
        insert ccInsert;


        // Recupero il cliente coinvolto di riferimento e gli cambio il venditore associato
        Z_Clienti_Coinvolti__c cc = [Select Id, Z_Ruolo_Cliente__c, Z_Utente__c From Z_Clienti_Coinvolti__c
                                     Where Z_Progetto__c = :nuovoProgetto.Id limit 1];
        try {
            User u = [select Id from User where IsActive = true and Id != :cc.Z_Utente__c limit 1];
            cc.Z_Utente__c = u.Id;
            update cc;
        } catch (Exception e) {
            system.debug('ALB cc - '+e);
        }
    }

    static testMethod void testTriggerCC7() {

        /* Test TRIGGER:
         * ClienteCoinvolti_AU_Aggiungi_In_Team_Azione
         *
         * CONDIZIONI
         * Inserisco un progetto e cambio il venditore associato al suo cliente coinvolto
         */

        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
    	Util_LavoroCantiere.Block = True;

        // Inserisco un progetto e quindi il suo cliente coinvolto
        Z_Progetto__c nuovoProgetto = TestMethod_Data.createProgetto();
        insert nuovoProgetto;

        Z_Clienti_Coinvolti__c ccInsert = TestMethod_Data.createClienteCoinvolto(nuovoProgetto);
        ccInsert.Z_Ruolo_Cliente__c = Cost.RUOLO_CLIENTE_IQ_AGGIUDICATARIO;
        insert ccInsert;

        // Recupero il cliente coinvolto di riferimento
        Z_Clienti_Coinvolti__c cc = [Select Id, Z_Ruolo_Cliente__c, Z_Utente__c, Z_Account__c From Z_Clienti_Coinvolti__c
                                     Where Z_Progetto__c = :nuovoProgetto.Id limit 1];

        // Inserisco un altro cliente coinvolto e gli modifico il venditore associato FTC dopo aver reso questo dimissionario
        UserRole uR = [select Id from UserRole where Name like 'FTC-MKT%' limit 1];
        User u1 = [select Id from User where IsActive = true and Id != :cc.Z_Utente__c and UserRoleId = :uR.Id limit 1];
        Account acc = [select Id, OwnerId from Account where  Name = 'Scudo' limit 1];
        Z_Clienti_Coinvolti__c cc1 = TestMethod_Data.createClienteCoinvoltoAcc(nuovoProgetto,acc);
        insert cc1;
        User u = [select Id from User where Id = :cc1.Z_Utente__c];
        u.Z_Dimissionario__c = true;
        update u;

    }

    static testMethod void testTriggerCC8() {

        /* Test TRIGGER:
         * ClienteCoinvolti_AI_AU_Invio_Mail_Avviso_Possibilita_Creazione_Trattative
         *
         * CONDIZIONI
         * Inserisco un progetto e cambio il suo stato in AGGIUDICATA
         */

        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
    	Util_LavoroCantiere.Block = True;

        // Inserisco un progetto e quindi il suo cliente coinvolto
        Z_Progetto__c nuovoProgetto = TestMethod_Data.createProgetto();
        insert nuovoProgetto;

        VariabiliStatiche.runInvioMailAvvisoPossibileCreareTrattative = false;

        nuovoProgetto.Z_stato_dell_opportunit__c='AGGIUDICATA';
        update nuovoProgetto;

        VariabiliStatiche.runInvioMailAvvisoPossibileCreareTrattative = false;

        Z_Clienti_Coinvolti__c ccInsert = TestMethod_Data.createClienteCoinvolto(nuovoProgetto);
        ccInsert.Z_Ruolo_Cliente__c = Cost.RUOLO_CLIENTE_IQ_AGGIUDICATARIO;
        insert ccInsert;

        // Recupero il cliente coinvolto di riferimento
        Z_Clienti_Coinvolti__c cc = [Select Id, Z_Ruolo_Cliente__c, Z_Utente__c, Z_Account__c From Z_Clienti_Coinvolti__c
                                     Where Z_Progetto__c = :nuovoProgetto.Id limit 1];

        // Inserisco un IQ Aggiudicatario
        UserRole uR = [select Id from UserRole where Name like 'FTC-MKT%' limit 1];
        User u1 = [select Id from User where IsActive = true and Id != :cc.Z_Utente__c and UserRoleId = :uR.Id limit 1];

        Account acc = [select Id, OwnerId from Account where Name = 'Scudo' limit 1];
        Z_Clienti_Coinvolti__c cc1 = TestMethod_Data.createClienteCoinvoltoAcc(nuovoProgetto,acc);
        cc1.Z_Ruolo_Cliente__c = 'IQ Aggiudicatario';
        insert cc1;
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
        PRG_RIS__c prgRisCs = TestMethod_Data.createPrgRis();
        insert prgRisCs;
        Account acct = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        acct.name = 'Scudo';
        insert acct;
    }
}