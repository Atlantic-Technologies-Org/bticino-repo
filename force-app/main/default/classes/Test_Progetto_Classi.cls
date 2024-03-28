@isTest()
private class Test_Progetto_Classi {

    /* ********************************** *
     * Test delle CLASSI dei Progetti     *
     * ********************************** */

    //AlbertoF:12.01.2012
    /*
    static testMethod void testClassiPRG0() {

        /* Test CLASSE:
         * searchPRGController
         *
         * CONDIZIONI:
         * cerco un progetto se esiste e poi lo creo, resetto i parametri di ricerca e chiudo



        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;

        Account acc = [select id
                        from account
                        limit 1];

        Z_Cap__c cap = [select id, Z_Localit__c, Name, Z_Provincia__c
                        from Z_Cap__c
                        limit 1];

        Z_Nazione__c nazione = [select id, Name
                                from Z_Nazione__c
                                limit 1];

        Z_Progetto__c prg = [select id, Name
                            from Z_Progetto__c
                            limit 1];

        Z_Progetto__c prgClone = TestMethod_Data.createProgetto(acc,cap, nazione);
        prgClone.name = prg.Name+'1';
        insert prgClone;

        // Recupero la pagina
        PageReference pageRef = Page.searchPRG;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('IdProgetto', prg.Id);
        SearchPRGController that = new SearchPRGController(new ApexPages.StandardController(new Z_Progetto__c()));

        // Imposto i parametri di ricerca tutti vuoti e provo a fare la ricerca
        that.searchPrg = '';
        that.searchNameAccount = '';
        that.searchBillingCity = '';
        that.searchBillingState = '';
        that.searchIDBando = '';
        that.search();

        Test.startTest();

        // Imposto qualche parametro di ricerca non nullo
        that.searchPrg = prg.Name;
        that.searchNameAccount = prg.Name;//[select Name from Account where Id = :prg.Z_Account__c].Name;
        that.searchBillingCity = '';
        that.searchBillingState = '';
        that.searchIDBando = '';

        // Eseguo i metodi della classe
        that.search();
        that.createNewPRG();
        that.alertDuplicate();
        that.origChange();

        that.startIns();
        that.Save();
        that.SaveAndNew();
        that.reset();
        that.cancel();

        Test.stopTest();

    }*/


    //AlbertoF:12.01.2012
    static testMethod void testClassiPRG1() {

        /* Test CLASSE:
         * RipristinaStatoProgetto
         *
         * CONDIZIONI:
         * prendo un progetto SOSPESO e lo ripristino nello stato originale
         */
        // Creo un prg nello stato IN PROGETTAZIONE e lo sospendo
        /*Z_Progetto__c prg = TestMethod_Data.createProgetto();
        try {
            insert prg;
        } catch (Exception e) {
            system.debug('ALB prg - '+e);
        }*/

        Test.startTest();

        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;

        Z_Progetto__c prg = [select id, Name
                            from Z_Progetto__c
                            limit 1];

        prg.Z_Stato_dell_Opportunit__c = 'SOSPESA';
        prg.Z_Sospesa_Fino_a__c = Date.Today();
        prg.MotivazioneSospensione__c = 'Fallimento';
        update prg;

        // Recupero la pagina
        PageReference pageRefSosp = Page.ripristinaStatoProgetto;
        Test.setCurrentPage(pageRefSosp);
        ApexPages.currentPage().getParameters().put('IdProgetto', prg.Id);
        ripristinaStatoProgetto thatSosp = new ripristinaStatoProgetto(new ApexPages.StandardController(new Z_Progetto__c()));

        // Ripristino lo stato originale
        thatSosp.ripristina();

        // Sospendo di nuovo il progetto
        prg.Z_Stato_dell_Opportunit__c = 'SOSPESA';
        prg.MotivazioneSospensione__c = 'Fallimento';
        prg.Z_Sospesa_Fino_a__c = Date.Today();
        update prg;

        // Forzo lo stato di ripristino a SOSPESA per mandare in errore il ripristino
        prg.Z_Stato_di_Ripristino__c = 'SOSPESA';
        try {
            update prg;
        } catch (Exception e) {
            system.debug('ALB prg- '+e);
        }
        thatSosp.ripristina();

        Test.stopTest();
    }

    // 12/01/2012: AFranzini
    static testMethod void testClassiPRG2() {

        /* Test CLASSE:
         * ProgettiCoinvoltoReport
         *
         * CONDIZIONI:
         * creo un progetto in modo che ne sono il titolare e visualizzo il report
         */
        // Inserisco un progetto nello stato IN PROGETTAZIONE
        //Z_Progetto__c prgR = TestMethod_Data.createProgettoBis();
        //try {
        //    insert prgR;
        //} catch (Exception e) {
        //  system.debug('ALB prgR - '+e);
        //}

        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;

        Z_Progetto__c prg = [select id, Name
                            from Z_Progetto__c
                            limit 1];

        // Recupero la pagina
        PageReference pageRef = Page.ProgettiCoinvoltoReport;
        Test.setCurrentPage(pageRef);

        // Visualizzo il progetto in cui sono coinvolto e chiamo il metodo redirectPRG
        ProgettiCoinvoltoReport pcr = new ProgettiCoinvoltoReport();
        pcr.redirectPRG();

        /* Test CLASSE:
         * AccettaBando
         *
         * CONDIZIONI:
         * creo un bando e lo accetto
         *//*Dario Buitta 2023-09-20 Pulizia
        Test.StartTest();

        Account acc = [select id
                        from account
                        limit 1];

        Z_Progetto__c bnd = TestMethod_Data.createBando(acc);

        User currUser = [select id from User where id = :UserInfo.getUserId()];

        //10/09/2013:Disattivata Silvana Baggi
        //User u1 = [select id from User where alias='sbagg'];

        User u1 = TestMethod_Data.createUserBando();
        User usFTC = TestMethod_Data.createUserFTC();

        system.runAs(currUser){

            insert new List<User>{u1, usFTC};
        }

        //10/09/2013:Disattivata Silvana Baggi e sostituito con utente appena creato
        System.RunAs(u1){

            // Inserisco un bando come SEG-KAP
            try {
               insert bnd;
            } catch (Exception e) {
                system.debug('ALB bnd - '+e);
            }
        }

        //Creazione bando inibita perché non accettato
        try{
            insert bnd;
        }catch (Exception e) {
            system.debug('ALB bnd - '+e);
        }

        //Creazione utente FTC
        //User usFTC = [select id from User where alias='ADOMAS'];
        System.RunAs(usFTC){

            // Recupero la pagina e verifico la titolarità
            PageReference pageRefBnd = Page.AccettaBando;
            Test.setCurrentPage(pageRefBnd);
            ApexPages.currentPage().getParameters().put('IdProgetto', bnd.Id);
            AccettaBando thatBnd = new AccettaBando(new ApexPages.StandardController(new Z_Progetto__c()));
            try{
            thatBnd.checkTitolarita();
            } catch(exception exc){
                system.debug('eccezione test: '+exc);
            }
        }

        //Accedo alla pagina come amministratore
        //System.RunAs(user){

            // Recupero la pagina e Accetto
            PageReference pageRefBnd = Page.AccettaBando;
            Test.setCurrentPage(pageRefBnd);
            ApexPages.currentPage().getParameters().put('IdProgetto', bnd.Id);
            AccettaBando thatBnd = new AccettaBando(new ApexPages.StandardController(new Z_Progetto__c()));

            // Accetto
            try{
                thatBnd.accetta();
            }catch(Exception e){

            }
        //}
        Test.StopTest();*/

    }


    // 13/01/2012: AFranzini
    static testMethod void testClassiPRG3() {

        /* Test CLASSE:
         * RifiutaBando
         *
         * CONDIZIONI:
         * creo un bando e lo rifiuto
         */

        //User u1 = TestMethod_Data.createUserBando();

        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;

        Account acc = [select id
                        from account
                        limit 1];

        Z_Progetto__c bnd = TestMethod_Data.createBando(acc);

        User currUser = [select id
                        from User
                        where id = :UserInfo.getUserId()];
         test.startTest();
        //10/09/2013:Disattivata Silvana Baggi
        //User u1 = [select id from User where alias='sbagg'];
        //User u2 = [select id from User where alias='ADOMAS'];

        User u1 = TestMethod_Data.createUserBando();
        User usFTC = TestMethod_Data.createUserFTC();

        system.runAs(currUser){

            insert new List<User>{u1, usFTC};
        }

        System.RunAs(u1){

            // Inserisco un bando come SEG-KAP
            try {
                insert bnd;
            } catch (Exception e) {
                system.debug('ALB bnd - '+e);
            }

            // Recupero la pagina e verifico la titolarità
            PageReference pageRef = Page.RifiutaBando;
            Test.setCurrentPage(pageRef);
            ApexPages.currentPage().getParameters().put('IdProgetto', bnd.Id);
            RifiutaBando rifBnd = new RifiutaBando();

            rifBnd.checkTitolarita();
       }

       System.RunAs(usFTC){//u2){

            // Recupero la pagina e verifico la titolarità
            PageReference pageRef = Page.RifiutaBando;
            Test.setCurrentPage(pageRef);
            ApexPages.currentPage().getParameters().put('IdProgetto', bnd.Id);
            RifiutaBando rifBnd = new RifiutaBando();
            try{
                rifBnd.checkTitolarita();
            } catch(exception exc){
                system.debug('eccezione test: '+exc);
            }
        }

        System.RunAs(currUser){

            // Recupero la pagina e Rifiuto senza specificare il motivo
            PageReference pageRef1 = Page.RifiutaBando;
            Test.setCurrentPage(pageRef1);
            ApexPages.currentPage().getParameters().put('IdProgetto', bnd.Id);
            RifiutaBando rifBnd1 = new RifiutaBando();
            try{
                rifBnd1.save();
            }catch(Exception e){

            }
            // Specifico il motivo del rifiuto e...
            ApexPages.currentPage().getParameters().put('check', 'true');
            bnd.Z_Motivazione_Breve_Rifiuto_Bando__c = 'Progetto già realizzato';
            try {
                update bnd;
            } catch (Exception e) {
                system.debug('ALB updbnd - '+e);
            }

            // ...recupero la pagina e rifiuto
            PageReference pageRef2 = Page.RifiutaBando;
            Test.setCurrentPage(pageRef2);
            ApexPages.currentPage().getParameters().put('IdProgetto', bnd.Id);
            RifiutaBando rifBnd2 = new RifiutaBando();
            try{
                rifBnd2.save();
            }catch(Exception e){

            }

            // Rinuncio
            rifBnd2.cancel();
        }
        test.stopTest();
    }

    /*Dario Buitta 2023-09-20 Pulizia
    // 13/01/2012: AFranzini
    static testMethod void testClassiPRG4() {

        /* Test CLASSE:
         * SelezioneSquadra
         *
         * CONDIZIONI
         * Seleziono un Progetto, lo modifico in AGGIUDICATA ed inserisco un Risultato
         * Eseguo la chiamata dei vari metodi forzando le variabili per ricoprire tutti i casi
         */
        //try {
            // Seleziono un progetto
            //Z_Progetto__c prog_Orig = TestMethod_Data.createProgetto();
            //try {
            //    insert prog_Orig;
            //} catch (Exception e) {
            //    system.debug('ALB prog_Orig - '+e);
            //}
/*Dario Buitta 2023-09-20 Pulizia
            // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
            Util_LavoroCantiere.Block = True;

            Z_Progetto__c prog_Orig = [select id
                                        from Z_Progetto__c
                                        limit 1];

            // Recupero il cliente coinvolto del PRG e imposto il suo venditore come IQ Aggiudicatario
            Test.startTest();

            Z_Clienti_Coinvolti__c ccInsert = TestMethod_Data.createClienteCoinvolto(prog_Orig);
            ccInsert.Z_Ruolo_Cliente__c = Cost.RUOLO_CLIENTE_IQ_AGGIUDICATARIO;
            insert ccInsert;

            Z_Clienti_Coinvolti__c cc = [Select Id, Z_Ruolo_Cliente__c
                                        from Z_Clienti_Coinvolti__c
                                        where Z_Progetto__c = :prog_Orig.Id limit 1];
            cc.Z_Ruolo_Cliente__c = 'IQ Aggiudicatario';
            update cc;
            prog_Orig.Z_stato_dell_opportunit__c='AGGIUDICATA';
            update prog_Orig;

            // Inserisco un risultato
            Z_Concorrente_tab__c cnc = [Select Id, Name, Z_Descrizione__c
                                        from Z_Concorrente_tab__c
                                        //where Name like 'BT -%'
                                        limit 1];

            Product2 sq = [Select Id
                           From Product2
                           Where RecordTypeId=:Cost.RECORD_TYPE_SQUADRA and IsActive=true
                           order by Name limit 1];


            Z_Risultati__c ris = new Z_Risultati__c();
            ris.Z_Concorrente__c = cnc.Id;
            ris.Z_Data_di_Inserimento__c = Date.Today();
            ris.Z_Fatturato_Effettivo__c = 10;
            ris.Z_Fatturato_Target__c = 10;
            ris.Z_Progetto__c = prog_Orig.Id;
            ris.Z_SquadraID__c = sq.Id;
            insert ris;
/*Dario Buitta 2023-09-20 Pulizia
            // Recupero la pagina
            PageReference pageRef = Page.SelezioneSquadra;
            Test.setCurrentPage(pageRef);
            ApexPages.currentPage().getParameters().put('IdProgetto', prog_Orig.Id);
            SelezioneSquadra that = new SelezioneSquadra();

            // Ricavo le squadre
            that.getSquadra();

            // Test Conc null
            Integer cont = 0;
            for(SelezioneSquadra.CustomRisultati curr: that.getCustomRis()) {
                cont++;
                if(cont < 7) {
                    curr.squadra.Z_Selezionato__c = TRUE;
                    curr.risultato.Z_Fatturato_Effettivo__c = 10;
                    curr.risultato.Z_Concorrente__c = null;
                }
            }
            that.saveSquadra(that.getCustomRis());

            // Test Fatt Eff null
            cont = 0;
            for(SelezioneSquadra.CustomRisultati curr: that.getCustomRis()) {
                cont++;
                if(cont < 7) {
                    curr.squadra.Z_Selezionato__c = TRUE;
                    curr.risultato.Z_Fatturato_Effettivo__c = null;
                    curr.risultato.Z_Concorrente__c = cnc.Id;
                }
            }
            that.saveSquadra(that.getCustomRis());

            // Test Fatt Eff < 0
            cont = 0;
            for(SelezioneSquadra.CustomRisultati curr: that.getCustomRis()) {
                cont++;
                if(cont < 7) {
                    curr.squadra.Z_Selezionato__c = TRUE;
                    curr.risultato.Z_Fatturato_Effettivo__c = - 10;
                    curr.risultato.Z_Concorrente__c = cnc.Id;
                }
            }
            that.saveSquadra(that.getCustomRis());

            // Test Fatt Target < 0
            cont = 0;
            for(SelezioneSquadra.CustomRisultati curr: that.getCustomRis()) {
                cont++;
                if(cont < 7) {
                    curr.squadra.Z_Selezionato__c = TRUE;
                    curr.risultato.Z_Fatturato_Effettivo__c = 10;
                    curr.risultato.Z_Fatturato_Target__c = - 10;
                    curr.risultato.Z_Concorrente__c = cnc.Id;
                }
            }
            that.saveSquadra(that.getCustomRis());

            // Test completo
            cont = 0;
            for(SelezioneSquadra.CustomRisultati curr: that.getCustomRis()) {
                cont++;
                if(cont < 7) {
                    curr.squadra.Z_Selezionato__c = TRUE;
                    curr.risultato.Z_Fatturato_Effettivo__c = 10;
                    curr.risultato.Z_Fatturato_Target__c = 10;
                    curr.risultato.Z_Concorrente__c = cnc.Id;
                }
            }
            that.saveSquadra(that.getCustomRis());
            that.save();

            // Test completo con numero di selezioni eccessivo
            for(SelezioneSquadra.CustomRisultati curr: that.getCustomRis()) {
                curr.squadra.Z_Selezionato__c = TRUE;
                curr.risultato.Z_Fatturato_Effettivo__c = 10;
                curr.risultato.Z_Fatturato_Target__c = 10;
                curr.risultato.Z_Concorrente__c = cnc.Id;
            }
            that.saveSquadra(that.getCustomRis());
            Test.stopTest();

            ApexPages.currentPage().getParameters().put('idSquadra', sq.Id);
            that.findSquadre();

            that.cancel();

            // Prendo un utente non titolare e ne verifico i privilegi
            //User u1 = [select id from User where alias='sbagg'];
            User u1 = TestMethod_Data.createUserBando();
            system.runAs(new User(id=UserInfo.getUserId())){
                insert u1;
            }

            System.RunAs(u1){
                that.noOwner();
            }

        //} catch(System.Exception e) {
        //}

    }*/

    // 16/01/2012: AFranzini
    static testMethod void testClassiPRG5() {

        /* Test CLASSE:
         * SospendiProgetto
         *
         * CONDIZIONI
         * Seleziono un Progetto e lo sospendo
         * Eseguo la chiamata dei vari metodi forzando le variabili per ricoprire tutti i casi
         */
        //Z_Progetto__c prog_Orig = TestMethod_Data.createProgetto();
        //try {
        //    insert prog_Orig;
        //} catch (Exception e) {
        //    system.debug('ALB prog_Orig - '+e);
        //}

        Test.startTest();

        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;

        Z_Progetto__c prog_Orig = [select id
                                        from Z_Progetto__c
                                        limit 1];
        // Recupero la pagina
        PageReference pageRef = Page.SospendiProgetto;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('IdProgetto', prog_Orig.Id);
        SospendiProgetto that = new SospendiProgetto(new ApexPages.StandardController(new Z_Progetto__c()));

        // Verifico inserimento data di sospensione e sospendo per entrare in errore
        that.noDateSospension();
        that.sospendi();

        // Sospendo dopo aver inserito la data di sospensione e resettato il flag, poi esco
        that.noSospension = false;
        prog_Orig.Z_Sospesa_Fino_a__c = Date.Today();
        prog_Orig.MotivazioneSospensione__c = 'Fallimento';
        update prog_Orig;
        that.sospendi();
        that.cancel();

        Test.stopTest();

    }


    // 16/01/2012: AFranzini
    static testMethod void testClassiPRG6() {

        /* Test CLASSE:
         * ClonaProgetto
         *
         * CONDIZIONI
         * Seleziono un Progetto
         * Inserisco un Cliente Coinvolto, una Concorrenza per linea di prodotto ed un Team Azione
         * Eseguo la Clonazione
         */
        // Inserisco un progetto che poi vado a ricercare ed un suo clone
        //Z_Progetto__c prog_Orig = TestMethod_Data.createProgetto();
        //try {
        //    insert prog_Orig;
        //} catch (Exception e) {
        //    system.debug('ALB prog_Orig - '+e);
        //}

        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;

        Z_Progetto__c prog_Orig = [select id
                                        from Z_Progetto__c
                                        limit 1];

        // Recupero il cliente coinvolto del PRG e imposto il suo venditore come IQ Aggiudicatario
        Test.startTest();
        Z_Clienti_Coinvolti__c ccInsert = TestMethod_Data.createClienteCoinvolto(prog_Orig);
        ccInsert.Z_Ruolo_Cliente__c = Cost.RUOLO_CLIENTE_IQ_AGGIUDICATARIO;
        insert ccInsert;


        Z_Clienti_Coinvolti__c cc = [Select Id, Z_Ruolo_Cliente__c
                                    from Z_Clienti_Coinvolti__c
                                    where Z_Progetto__c = :prog_Orig.Id limit 1];
        cc.Z_Ruolo_Cliente__c = 'IQ Aggiudicatario';
        update cc;
        prog_Orig.Z_stato_dell_opportunit__c='AGGIUDICATA';
        update prog_Orig;

        // Ricavo un concorrente ed inserisco una VL per quel progetto
        Z_Concorrente_tab__c conc = [select Id
                                    from Z_Concorrente_tab__c
                                    //where Name = 'BT - Bticino'
                                    limit 1];
        /*Dario Buitta 2023-09-19 Pulizia
        Z_Vendor_List__c vl = new Z_Vendor_List__c();
        vl.Z_Progetto__c = prog_Orig.Id;
        vl.Z_Concorrente__c = conc.Id;
        vl.Z_Potenziale_Lavoro__c = 'Bticino Civile';
        insert vl;*/

        // Inserisco un TA
        Z_Team_Azione__c ta = new Z_Team_Azione__c();
        ta.Z_Progetto__c = prog_Orig.Id;
        ta.Z_Utente__c = prog_Orig.CreatedById;
        ta.Z_Ruolo_Venditore__c = 'Team';
        insert ta;

        // Forzo la Clonazione
        PageReference pageRef = Page.Clona_Singolo_Progetto;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('id', prog_Orig.Id);
        ClonaProgetto that = new ClonaProgetto(new ApexPages.StandardController(new Z_Progetto__c()));
        that.clonazione();
        that.backProgetto();

    }

    // 16/01/2012: AFranzini
    static testMethod void testClassiPRG7() {

        Test.startTest();

        /* Test CLASSE:
         * IncongruenzeProgetti
         *
         * CONDIZIONI
         * Seleziono un Progetto
         * Inserisco un utente dimissionario in Team Azione e cambio titolare ad un Cliente Coinvolto
         * Applico i metodi selezionando le incongruenze da correggere
         */
        // Inserisco un progetto
        //Z_Progetto__c prog_Orig = TestMethod_Data.createProgetto();
        //try {
        //    insert prog_Orig;
        //} catch (Exception e) {
        //     system.debug('ALB prog_Orig - '+e);
        //}

        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;

        Z_Progetto__c prog_Orig = [select id
                                        from Z_Progetto__c
                                        limit 1];

        //Creo utente dimissionario
        User usDimiss = TestMethod_Data.createUser();
        usDimiss.ProfileId = UserInfo.getProfileId();
        usDimiss.Z_Dimissionario__c = true;

        //Creo altro utente
        User otherUser = TestMethod_Data.createUser();
        otherUser.ProfileId = UserInfo.getProfileId();

        insert new List<User>{usDimiss, otherUser};

        // Inserisco un TA dimissionario
        Z_Team_Azione__c ta = new Z_Team_Azione__c();
        ta.Z_Progetto__c    = prog_Orig.Id;
        ta.Z_Utente__c      = usDimiss.Id;
        ta.Z_Ruolo_Venditore__c = 'Team';
        insert ta;


        Z_Clienti_Coinvolti__c ccInsert = TestMethod_Data.createClienteCoinvolto(prog_Orig);
        ccInsert.Z_Ruolo_Cliente__c = Cost.RUOLO_CLIENTE_IQ_AGGIUDICATARIO;
        insert ccInsert;
        // Cambio titolare al Cliente Coinvolto
        Z_Clienti_Coinvolti__c cc = [Select Id, Z_Account__c, Z_Titolare_Cliente__c
                                    from Z_Clienti_Coinvolti__c
                                    where Z_Progetto__c = :prog_Orig.Id
                                    limit 1];
        cc.Z_Titolare_Cliente__c = otherUser.Id;
        update cc;

        // Recupero la pagina
        PageReference pageRef = Page.IncongruenzeProgetti;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('id', prog_Orig.Id);
        IncongruenzeProgetti that = new IncongruenzeProgetti(new ApexPages.StandardController(new Z_Progetto__c()));

        // Applico i metodi selezionando le incongruenze da correggere
        that.Owner();
        that.getIncongruenze();
        for(IncongruenzeProgetti.CustomIncongruenze curr: that.getIncongruenze())
            curr.Selezionato = TRUE;
        that.correggiTitolare();

        Test.stopTest();
    }

    // 17/01/2012: AFranzini
    /*static testMethod void testClassiPRG8() {

        /* Test CLASSE:
         * ImportaTrattativa
         *
         * CONDIZIONI
         * Inserisco un Progetto
         * Seleziono una Trattativa e ci carico una riga MDN per squadra e una per gruppo
         * Imposto i parametri necessari ed eseguo la chiamata dei vari metodi
         
        // Seleziono un progetto
        //Z_Progetto__c prog_Orig = TestMethod_Data.createProgetto();
        //try {
        //    insert prog_Orig;
        //} catch (Exception e) {
        //    system.debug('ALB prog_Orig - '+e);
        //}

        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;

        Z_Progetto__c prog_Orig = [select id
                                    from Z_Progetto__c
                                    limit 1];

        // Recupero il cliente coinvolto del PRG e imposto il suo venditore come IQ Aggiudicatario
        Test.startTest();

        Z_Clienti_Coinvolti__c cc = TestMethod_Data.createClienteCoinvolto(prog_Orig);
        cc.Z_Ruolo_Cliente__c = 'IQ Aggiudicatario';
        insert cc;

        prog_Orig.Z_stato_dell_opportunit__c='AGGIUDICATA';
        update prog_Orig;

        // Recupero la pagina
        PageReference pageRef = Page.SelezioneSquadra;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('IdProgetto', prog_Orig.Id);
        ImportaTrattativa that = new ImportaTrattativa();

        // Seleziono una trattativa
        //Account acc = TestMethod_Data.createAccount();
        //acc.Z_Macrocategoria__c = Cost.MACROCAT_GG;
        //insert acc;

        Account acc = [select id
                        from Account
                        where name!=:accInstallname
                        limit 1];

        Opportunity opty = TestMethod_Data.createOptyMo07(acc);
        opty.Z_InsFattCompl__c = TRUE;
        opty.Z_Ris_Progetto__c = TRUE;
        opty.Z_Nome_Prog__c = null;
        insert opty;

        // Inserisco una squadra ed una riga MDN corrispondente
        //Product2 sq = TestMethod_Data.createPrdSquadra();
        //insert sq;

        //18/04/2017:ABorsani:aggiunto campo Z_QtaMinAcq__c per CRM-650: Variazione flusso vs esic trattativa prezzo netto 10
        Product2 sq = [Select Id, Name, ProductCode, RecordTypeId, Z_Costo_produzione__c,
                                Z_CostoPDB__c, Z_Sottogruppo__c, Z_Gruppo__c,Z_Squadra__c,
                                Z_Macrofamiglia__c, Z_Sottogruppo__r.Z_Sconto_listino_GG__c,
                                Z_Sconto_listino_GG__c, Z_Quantit_confezione__c, Z_QtaMinAcq__c
                           From Product2
                           Where RecordTypeId=:Cost.RECORD_TYPE_SQUADRA and IsActive=true
                           order by Name limit 1];

        Z_Righe_MDN__c rigaS = RigheMDN_Manager.createRigaMDN(sq, opty);
        rigaS.Z_Fatt_target_famiglia__c = 100;
        rigaS.Z_Sconto_Base__c = 10;
        rigaS.Z_Sconto__c = 10;
        //rigaS.OwnerId = Userinfo.getUserId();
        insert rigaS;

        // Inserisco un gruppo di un'altra squadra e la riga MDN corrispondente
        Product2 gr = TestMethod_Data.createPrdGruppo();
        insert gr;

        Z_Righe_MDN__c rigaG = RigheMDN_Manager.createRigaMDN(gr, opty);
        rigaG.Z_Fatt_target_famiglia__c = 100;
        rigaG.Z_Sconto_Base__c = 10;
        rigaG.Z_Sconto__c = 10;
        //rigaG.OwnerId = Userinfo.getUserId();
        insert rigaG;

        // Imposto i parametri necessari e richiamo i metodi
        that.idTrattativa = opty.Z_IDtrattativa__c;
        that.descrizione = opty.Name;
        that.customOpp.oppcust.Z_Valido_dal__c = opty.Z_Valido_dal__c;
        that.customOpp.oppcust.Z_Val_al__c = opty.Z_Val_al__c;


        Z_Clienti_Coinvolti__c[] cliCoinv = [Select Z_Account__c
                                            from Z_Clienti_Coinvolti__c
                                            where Z_Progetto__c = :prog_Orig.Id and
                                                Z_Ruolo_Cliente__c = 'IQ Aggiudicatario'
                                            limit 1];
        for(Z_Clienti_Coinvolti__c cc1: cliCoinv) {
            that.customOpp.oppcust.AccountId = cc1.Z_Account__c;
        }
        that.find();
        that.importaTrattativa();

        that.trattativeTrovate.add(opty);
        that.saveAdd();

        that.getTrattativa();
        that.cancel();

        that.customOpp.oppcust.Z_Valido_dal__c = opty.Z_Val_al__c;
        that.customOpp.oppcust.Z_Val_al__c = opty.Z_Valido_dal__c;
        that.find();

        // Richiamo il metodo con un'altra utenza
        //User u1 = [select id from User where alias='ZARMAR'];
        User u1 = TestMethod_Data.createUser();
        u1.ProfileId = TestMethod_Data.getProfileByName('Z_DCI_COMMERCIALE').Id;
        System.RunAs(u1){
            that.noOwner();
        }

        Test.stopTest();
    }*/

    // 02/04/2012: AFranzini
    static testMethod void testClassiPRG9() {

        /* Test CLASSE:
         * selezionaDettagliStampaPRG
         *
         * CONDIZIONI:
         * creo un progetto e lo metto in AGGIUDICATA
         * seleziono la pagina, forzo le scelte e lancio i metodi della classe
         */
        // Creo un progetto e lo metto in AGGIUDICATA
        //Z_Progetto__c prog_Orig = TestMethod_Data.createProgetto();
        //try {
        //    insert prog_Orig;
        //} catch (Exception e) {
        //    system.debug('ALB prg - '+e);
        //}

        Test.startTest();

        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;

        Z_Progetto__c prog_Orig = [select id
                                    from Z_Progetto__c
                                    limit 1];

        Z_Clienti_Coinvolti__c ccInsert = TestMethod_Data.createClienteCoinvolto(prog_Orig);
        ccInsert.Z_Ruolo_Cliente__c = Cost.RUOLO_CLIENTE_IQ_AGGIUDICATARIO;
        insert ccInsert;

        Z_Clienti_Coinvolti__c cc = [Select Id, Z_Ruolo_Cliente__c
                                    from Z_Clienti_Coinvolti__c
                                    where Z_Progetto__c = :prog_Orig.Id
                                    limit 1];
        cc.Z_Ruolo_Cliente__c = 'IQ Aggiudicatario';
        update cc;

        // Seleziono la pagina
        PageReference pageRef = Page.SelezionaDettagliStampaPRG;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('id', prog_Orig.Id);
        SelezionaDettagliStampaPRG that = new SelezionaDettagliStampaPRG(new ApexPages.StandardController(new Z_Progetto__c()));

        that.getElCorr();

        // Forzo le scelte degli elenchi correlati
        for(SelezionaDettagliStampaPRG.elenchiCorrelati curr: that.getElCorr()) curr.flag = true;

        that.print();
        that.cancel();

        Test.stopTest();

    }

    // 02/04/2012: AFranzini
    static testMethod void testClassiPRG10() {

        /* Test CLASSE:
         * PrintPRG
         *
         * CONDIZIONI:
         * creo un progetto e lo metto in AGGIUDICATA
         * creo un risultato, una vendor list e una base offerta
         * seleziono la pagina, forzo le scelte e lancio la stampa
         */
        // Creo un progetto e lo metto in AGGIUDICATA
        //Z_Progetto__c prog_Orig = TestMethod_Data.createProgetto();
        //try {
        //    insert prog_Orig;
        //} catch (Exception e) {
        //    system.debug('ALB prg - '+e);
        ///}

        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;

        Z_Progetto__c prog_Orig = [select id
                                    from Z_Progetto__c
                                    limit 1];

        Test.StartTest();
        Z_Clienti_Coinvolti__c ccInsert = TestMethod_Data.createClienteCoinvolto(prog_Orig);
        ccInsert.Z_Ruolo_Cliente__c = Cost.RUOLO_CLIENTE_IQ_AGGIUDICATARIO;
        insert ccInsert;
        Z_Clienti_Coinvolti__c cc = [Select Id, Z_Ruolo_Cliente__c
                                    from Z_Clienti_Coinvolti__c
                                    where Z_Progetto__c = :prog_Orig.Id
                                    limit 1];
        cc.Z_Ruolo_Cliente__c = 'IQ Aggiudicatario';
        update cc;

        // Inserisco un risultato
        Z_Concorrente_tab__c cnc = [Select Id, Name, Z_Descrizione__c
                                    from Z_Concorrente_tab__c
                                    //where Name like 'BT -%'
                                    limit 1];
        Product2 sq = [Select Id
                       From Product2
                       Where RecordTypeId=:Cost.RECORD_TYPE_SQUADRA and
                            IsActive=true
                       Order by Name
                       limit 1];

        prog_Orig.Z_Stato_dell_Opportunit__c = 'AGGIUDICATA';
        update prog_Orig;

        /*Dario Buitta 2023-09-19 Pulizia
        Z_Risultati__c ris = new Z_Risultati__c();
        ris.Z_Concorrente__c = cnc.Id;
        ris.Z_Data_di_Inserimento__c = Date.Today();
        ris.Z_Fatturato_Effettivo__c = 10;
        ris.Z_Fatturato_Target__c = 10;
        ris.Z_Progetto__c = prog_Orig.Id;
        ris.Z_SquadraID__c = sq.Id;
        insert ris;

        // Ricavo un concorrente ed inserisco una VL per quel progetto
        Z_Vendor_List__c vl = new Z_Vendor_List__c();
        vl.Z_Progetto__c = prog_Orig.Id;
        vl.Z_Concorrente__c = cnc.Id;
        vl.Z_Potenziale_Lavoro__c = 'Bticino Civile';
        insert vl;*/
        Test.StopTest();

        // Inserisco una Base Offerta
        Z_Base_Offerta__c bo = new Z_Base_Offerta__c();
        bo.Z_Progetto__c = prog_Orig.Id;
        bo.Z_Prodotto__c = sq.Id;
        bo.Z_Valore_Potenziale__c = 100;
        insert bo;

        // Roberto 15/05/2017 per aumentare copertura classe PrintPrg
        // Inserisco due utenti diversi in Team FTC
        UserRole uR = [select Id from UserRole where Name like 'FTC-MKT%' limit 1];
        User u = [select Id from User where IsActive = true and UserRoleId = :uR.Id limit 1];
        Z_Team_Azione__c ta = new Z_Team_Azione__c();
        ta.Z_Utente__c = u.Id;
        ta.Z_Ruolo_Venditore__c = 'TEAM';
        ta.Z_Progetto__c = prog_Orig.Id;
        insert ta;

        /*Dario Buitta 2023-09-19 Pulizia
        // Roberto 15/05/2017 per aumentare copertura classe PrintPrg
        // Inserisco un contributo come utente del Team e poi provo a cancellarlo da non titolare
        Z_Contributi_Team_Azione__c contributo = new Z_Contributi_Team_Azione__c();
        System.RunAs(u){
            contributo.Z_Progetto__c = prog_Orig.Id;
            contributo.Z_Descrizione_sintetica_contributo__c = 'XXX';
            contributo.Z_Descrizione_estesa_contributo__c = 'YYY';
            insert contributo;
        }*/

        // Seleziono la pagina
        PageReference pageRef = Page.PrintPRG;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('idPRG', prog_Orig.Id);
        ApexPages.currentPage().getParameters().put('pVL', '1');
        ApexPages.currentPage().getParameters().put('BaseOff', '1');
        ApexPages.currentPage().getParameters().put('PrevFatt', '1');
        ApexPages.currentPage().getParameters().put('Ris', '1');
        ApexPages.currentPage().getParameters().put('Prev', '1');
        ApexPages.currentPage().getParameters().put('Note', '1');

        ApexPages.StandardController sc = new ApexPages.standardController(prog_Orig);
        PrintPRG that = new PrintPRG(sc);
    }

    // 05/04/2012: AFranzini
    static testMethod void testClassiPRG11() {

        Test.startTest();
        /* Test CLASSE:
         * ProjectUtilities
         *
         * CONDIZIONI:
         * creo un progetto e lo metto in AGGIUDICATA
         * chiamo i metodi con i parametri necessari
         * creo una trattativa
         * chiamo il metodo
         */
                 // Creo un progetto e lo metto in AGGIUDICATA
        //Z_Progetto__c nuovoProgetto = TestMethod_Data.createProgetto();
        //try {
        //    insert nuovoProgetto;
        //} catch (Exception e) {
        //    system.debug('ALB prg - '+e);
        //}

        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;

        Z_Progetto__c prog_Orig = [select id, Name
                                    from Z_Progetto__c
                                    limit 1];

        Z_Clienti_Coinvolti__c ccInsert = TestMethod_Data.createClienteCoinvolto(prog_Orig);
        ccInsert.Z_Ruolo_Cliente__c = Cost.RUOLO_CLIENTE_IQ_AGGIUDICATARIO;
        insert ccInsert;

        Z_Clienti_Coinvolti__c cc = [Select Id, Z_Ruolo_Cliente__c
                                    from Z_Clienti_Coinvolti__c
                                    where Z_Progetto__c = :prog_Orig.Id
                                    limit 1];
        cc.Z_Ruolo_Cliente__c = 'IQ Aggiudicatario';
        update cc;

        /* 25/10/2012:ABorsani: commentato per rilascio
        // Inserisco un utente nel Team Azione diverso dal titolare
        String Profile = [Select Id, Name from Profile Where Name like 'Z_FTC_MKT'].Id;
        Z_Team_Azione__c ta = new Z_Team_Azione__c();
        ta.Z_Progetto__c = nuovoProgetto.Id;
        ta.Z_Utente__c = [Select Id
                            from User
                            Where IsActive= true and
                                    Z_Dimissionario__c = false and
                                    ProfileId = :Profile and
                                    Id <> :prog_Orig.OwnerId
                            limit 1].Id;
        insert ta;
        */

        //Generazione nuove utente da aggiungere nel team azione
        User otherUser = TestMethod_Data.createUser();
        otherUser.ProfileId = UserInfo.getProfileId();

        system.runAs(new User(id=UserInfo.getUserId())){
            insert new List<User>{otherUser};
        }

        //Copertura metodo ProjectUtilities.generaTeamAzione
        insert ProjectUtilities.generaTeamAzione(prog_Orig.Id, otherUser.Id, 'mio ruolo');

        // Recupero la lista dei Team Azione che mi serve come parametro
        List<Z_Team_Azione__c> listTA = [Select Id, Z_Utente__c
                                        from Z_Team_Azione__c
                                        Where Z_Progetto__c = :prog_Orig.Id];

        system.debug('$$$ listTA '+listTA);
        List<Id> lId = new List<Id>();
        for(Z_Team_Azione__c lta : listTA)
            lId.add(lta.Id);

        // Chiamo i metodi

        //Copertura lavoro non trovato
        ProjectUtilities.NotificaTeamAzione(new Z_Progetto__c(),lId);

        //Copertura caso con progetto valido ma senza altri destinatari oltre al titolare
        ProjectUtilities.NotificaTeamAzione(prog_Orig,new List<Id>{lId[0]});

        //Caso invio mail con successo
        ProjectUtilities.NotificaTeamAzione(prog_Orig,lId);

        //Caso trattativa inesistente
        ProjectUtilities.NotificaOpportunit(new Opportunity());

        //Estrazione trattativa
        Opportunity opp = [select id, Name, Z_IdProg__c, OwnerId
                            from Opportunity
                            limit 1];

        //Caso trattativa senza lavoro
        ProjectUtilities.NotificaOpportunit(opp);

        //Caso trattativa valida
        opp.OwnerId     = UserInfo.getUserId();
        opp.Z_IdProg__c = prog_Orig.Id;
        ProjectUtilities.NotificaOpportunit(opp);

        ProjectUtilities.VerificaDataSospensioneProgetto(prog_Orig.Id);

        /* 25/10/2012:ABorsani: commentato per rilascio
        // Creo una trattativa
        Account acc = TestMethod_Data.createAccount();
        acc.Z_Macrocategoria__c=Cost.MACROCAT_GG;
        insert acc;
        Opportunity opp = TestMethod_Data.createOptyMo07(acc);
        opp.Z_IdProg__c = [select Id from Z_Progetto__c where Z_Stato_dell_Opportunit__c = 'AGGIUDICATA' limit 1].Id;
        opp.Z_Sede_Invio_Materiale_Omaggio__c= acc.Id;
        String Profile2 = [Select Id, Name from Profile Where Name like 'Z_FTC_GG'].Id;
        opp.OwnerId = [Select Id from User Where IsActive= true and Z_Dimissionario__c = false and ProfileId = :Profile2 limit 1].Id;
        insert opp;

        // Chiamo il metodo
        ProjectUtilities.NotificaOpportunit(opp); */

        Test.stopTest();
    }
/*Dario Buitta 2023-09-19 Pulizia
    //02.07.2013: AFranzini
    static testMethod void testClasseCreaNoteACDController() {

        /* Test CLASSE:
         * creaNoteACDController
         *
         * CONDIZIONI:
         * cerco un progetto
         *//*Dario Buitta 2023-09-19 Pulizia

        Test.startTest();

        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;

        // Inserisco un progetto che poi vado a ricercare ed un suo clone
        //Z_Progetto__c prog_Orig = TestMethod_Data.createProgetto();
        //try {
        //    insert prog_Orig;
        //} catch (Exception e) {
        //    system.debug('ALB prg - '+e);
        //}

        Z_Progetto__c prog_Orig = [select id
                                    from Z_Progetto__c
                                    limit 1];

        // Recupero la pagina delle NOTE ACD
        PageReference pageRef = Page.creaNoteACD;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('idPrg', prog_Orig.Id);
        creaNoteACDController that = new creaNoteACDController(new ApexPages.StandardController(new Z_Progetto__c()));

        that.startIns();
        that.save();
        that.cancel();
        that.errorNote=true;
        that.cancel();

        Test.stopTest();
    }*/

    /*---------------------------------------------------------------------------------*/
    // TEST METHOD della CLASSE
    /*---------------------------------------------------------------------------------*/
    /*
     * CONDIZIONI
     * Inserisco un Progetto tipo LAVORO ed un corrispondente Team Azione
     * Eseguo la Visualizzazione dei Contributi TA
     *
     */
    public static testmethod void metodoTest()
    {

        Test.startTest();

        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;

        //try {

            // Inserisco un progetto ad hoc forzando che sia un LAVORO
            //Account a = [select id from Account where Z_IDCliente__c = '1052682-001' limit 1];  //9999-000


            // Inserisco un progetto che poi vado a ricercare ed un suo clone
            //Z_Progetto__c prog_Orig= TestMethod_Data.createProgetto();
            //try {
            //    insert prog_Orig;
            //} catch (Exception e) {
            //    system.debug('ALB prg - '+e);
            //}

            Z_Progetto__c prog_Orig = [select id
                                    from Z_Progetto__c
                                    limit 1];

        /*   Z_Progetto__c prog_Orig = new Z_Progetto__c();
            prog_Orig.z_account__c= a.Id;
            prog_Orig.name= 'ZZ_Prova_TA';
            prog_Orig.z_tipo_di_opportunita__c=cost.TIPO_PROGETTO_LAVORO;
            prog_Orig.z_stato_dell_opportunit__c='IN GARA';
            prog_Orig.z_apertura_effettiva_del_progetto__c=Date.today();
            prog_Orig.z_mercato__c='TERZIARIO';
            prog_Orig.z_settore_di_mercato__c='STRUTTURE SPORTIVE';
            prog_Orig.z_potenziale_ie__c=17000;
            prog_Orig.z_indirizzo__c='via non so';
            prog_Orig.z_citta__c='Varese';
            prog_Orig.z_cap__c='21100';
            prog_Orig.z_provincia__c='VA';
            prog_Orig.z_nazione__c='Italia';
            prog_Orig.Z_Categoria_Lavoro__c = 'STADIO';
            prog_Orig.Z_Fonte_Opportunita__c = 'BANDO';
            prog_Orig.Z_Tipo_Lavoro__c = 'Nuovo';
            prog_Orig.Z_RegionCompetenza__c = 'R01';
            insert prog_Orig;
          */

            User us = TestMethod_Data.createUser();
            us.ProfileId = UserInfo.getProfileId();
            insert us;

            // Inserisco un TA
            Z_Team_Azione__c ta = new Z_Team_Azione__c();
            ta.Z_Progetto__c    = prog_Orig.Id;
            ta.Z_Utente__c      = us.Id;
            ta.Z_Ruolo_Venditore__c = 'Team';
            insert ta;

        /*Dario Buitta 2023-09-19 Pulizia
            // Forzo la Visualizzazione dei ContributiTA
            PageReference pageRef = Page.ContributiTA;
            Test.setCurrentPage(pageRef);
            ApexPages.currentPage().getParameters().put('IdProgetto', prog_Orig.Id);
            ContributiTA_Manager that = new ContributiTA_Manager(new ApexPages.StandardController(new Z_Progetto__c()));
            that.loadProgetto();
            that.loadContributiTA();
            that.cancel();*/

        //} catch(System.Exception e) {
        //}

        Test.stopTest();
    }

    static String accInstallname = 'acc Install';

    @testSetup
    static void generateData(){

        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;

        //Creazione Account
        //Creazione nazione
        Z_Nazione__c nazione = TestMethod_Data.createNazione();
        insert nazione;

        Z_CAP__c cap    = TestMethod_Data.createCAP();
        insert cap;

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        TestMethod_Data.createCampaignCustomSetting();

        //Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        //insert acc;
        List<Account> listAcc = new List<Account>();
        //Account acc = TestMethod_Data.createAccount();
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        listAcc.add(acc);

        //Account installatore generico
        Account accInstall= acc.clone(false,false);
        accInstall.Name                     = accInstallname;
        accInstall.Z_IDCliente__c           = Cost.CLINONACRM;
        accInstall.Z_Macrocategoria_BT__c   = Cost.MACROCAT_CFI+ ' - ';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accInstall.Z_MacroCat__c            =   Cost.MACROCAT_CFI;
        accInstall.Z_Categoria_BT__c        = Cost.MACROCAT_CFI;
        listAcc.add(accInstall);
        insert listAcc;
        WFCAFGUtilities.stop = false;

        //TestMethod_Data.createIncidenze();

        Z_Progetto__c prg = TestMethod_Data.createProgetto(acc,cap, nazione);
        insert prg;

        PRG_RIS__c prgRis = TestMethod_Data.createPrgRis();
        insert prgRis;

        //Creazione prodotti
        TestMethod_Data.creaGerarchia();

        //Creazione concorrenti
        List<Z_Concorrente_tab__c> listConc = TestMethod_Data.createCncRisultati();
        insert listConc;

        //Creazione trattativa
        List<Opportunity> listOpp = new List<Opportunity>();

        Opportunity opp05NC;

        //Definizione trattativa 05 Nota Credito
        opp05NC = TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_05, Cost.STAGE_NAME_BOZZA,
                                                                Cost.CANALE_SELLOUT, Cost.FAMIGLIA, Cost.MR02);
        opp05NC.AccountId = acc.Id;
        opp05NC.Z_GGRiferimento__c = acc.Id;
        listOpp.add(opp05NC);
        insert listOpp;
    }

}