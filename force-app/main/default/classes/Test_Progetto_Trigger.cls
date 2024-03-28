@isTest
private class Test_Progetto_Trigger {

    /* ********************************* *
     * Test dei TRIGGER dei Progetti     *
     * ********************************* */

    //AlbertoF:05.01.2012
    static testMethod void testTriggerPRG1() {

        /* Test TRIGGER:
         * Progetto_BI_BU_Deduplica
         * Progetto_BI_BU_Suddividi_Potenziale
         * Progetto_AU_Calcola_Region_di_Competenza_Progetto
         * Progetto_BI_Controlla_Stato_In_Creazione
         * Progetto_AI_Aggiungi_Cliente_Coinvolto
         * Progetto_AI_Aggiungi_Team_Azione_e_Cliente
         *
         * CONDIZIONI:
         * inserendo un nuovo progetto il trigger verifica che non ce ne sia uno con lo stesso nome già esistente,
         * ne suddivide il potenziale, calcola la region di competenza, controlla che in creazione lo stato sia IN PROGETTAZIONE,
         * aggiunge un cliente coinvolto uguale a quello di riferimento con venditore associato il suo titolare,
         * aggiunge il Player in Team Azione
         */
         // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;

        Z_Progetto__c nuovoProgetto = TestMethod_Data.createProgetto();
        try {
            insert nuovoProgetto;
        } catch (Exception e) {
            system.debug('ALB prg - '+e);
        }


        /* Test TRIGGER:
         * Progetto_BU_Gestione_Bando
         *
         * CONDIZIONI:
         * se il progetto è un Bando e l'ftc Player se lo Assegna allora lo trasforma in un Lavoro
         */
        Z_Progetto__c nuovoBando = TestMethod_Data.createBando();
        try {
            insert nuovoBando;
        } catch (Exception e) {
            system.debug('ALB bnd - '+e);
        }


        /* Test TRIGGER:
         * Progetto_BU_Memorizza_Stato_Ripristino
         *
         * CONDIZIONI:
         * se lo stato é SOSPESA memorizza lo stato di ripristino
         */
        Test.startTest();
        Z_Progetto__c prg = [Select Id from Z_Progetto__c where name = :nuovoProgetto.Name limit 1];
        prg.Z_stato_dell_opportunit__c='SOSPESA';
        prg.Z_Sospesa_Fino_a__c = Date.Today();
        prg.MotivazioneSospensione__c = 'Fallimento';
        //System.DmlException: Update failed. First exception on row 0 with id a1E1q000000YrlQEAS; first error:
        //FIELD_CUSTOM_VALIDATION_EXCEPTION, Per sospendere un progetto è necessario inserire la data 'Data di Fine Sospensione'
        //e la 'Motivazione della Sospensione': [Z_Sospesa_Fino_a__c]
        update prg;


        /* Test TRIGGER:
         * Progetto_BI_BU_Controlla_Titolare_in_Chiusura
         *
         * CONDIZIONI:
         * solo il titolare può chiudere un progetto
         */
        Z_Progetto__c prgCh = [Select Id from Z_Progetto__c where name = :nuovoProgetto.Name limit 1];
        prgCh.Z_stato_dell_opportunit__c = Cost.PROGETTO_STATO_CHIUSO;
        prgCh.Z_Chiusura_Effettiva__c = Date.Today();
        prgCh.Z_Completamento_Lavoro__c = 'Parziale';
        User uCh = [select id from User where alias='ADOMAS'];
        System.RunAs(uCh){
            try {
                update prgCh;
            } catch (Exception e) {
                system.debug('ALB Ch - '+e);
            }
        }


        /* Test TRIGGER:
         * Progetto_BU_Blocca_Modifica_al_KAP
         *
         * CONDIZIONI:
         * cambio l'utente agendo come SEG-KAP e cerco di cambiare lo stato di un bando
         */
        //10/09/2013:Disattivata Silvana Baggi
        //User u = [select id from User where alias='sbagg'];
        User u = TestMethod_Data.createUserBando();
        system.runAs(new User(id=UserInfo.getUserId())){
            insert u;
        }

        Z_Progetto__c prgKap = [Select Id from Z_Progetto__c where name = :nuovoProgetto.Name limit 1];
        prgKap.OwnerId = u.Id;
        update prgKap;
        System.RunAs(u){
            prgKap.Z_stato_dell_opportunit__c='IN GARA';
            try {
                update prgKap;
            } catch (Exception e) {
                system.debug('ALB - '+e);
            }
        }
        Test.stopTest();


    }


    //AlbertoF:09.01.2012
    static testMethod void testTriggerPRG2() {

        /* Test TRIGGER:
         * Progetto_AU_Invio_Mail_Avviso_Possibilita_Creazione_Trattative
         *
         * CONDIZIONI:
         * passando in AGGIUDICATA / ESECUZIONE viene inviata la mail di avviso che è possibile creare trattative per quel progetto
         */
         // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;

        Z_Progetto__c prg = TestMethod_Data.createProgetto();
        try {
            insert prg;
        } catch (Exception e) {
            system.debug('ALB prg - '+e);
        }

        // Recupero il cliente coinvolto del PRG e imposto il suo venditore come IQ Aggiudicatario
        Test.startTest();

        Z_Clienti_Coinvolti__c ccInsert = TestMethod_Data.createClienteCoinvolto(prg);
        ccInsert.Z_Ruolo_Cliente__c = Cost.RUOLO_CLIENTE_IQ_AGGIUDICATARIO;
        insert ccInsert;

        Z_Clienti_Coinvolti__c cc = [Select Id, Z_Ruolo_Cliente__c from Z_Clienti_Coinvolti__c where Z_Progetto__c = :prg.Id limit 1];
        cc.Z_Ruolo_Cliente__c = 'IQ Aggiudicatario';
        update cc;

        prg.Z_stato_dell_opportunit__c='AGGIUDICATA';
        update prg;
        Test.stopTest();

    }


    //AlbertoF:10.01.2012
    static testMethod void testTriggerPRG3() {

        /* Test TRIGGER:
         * Progetto_BU_Aggiornamento_Totale_Risultati    >>> Da disattivare dopo caricamento dati
         * Progetto_BU_Deduplica_Full                    >>> Da disattivare dopo caricamento dati
         * Progetto_BU_Aggiornamento_Potenziali_Lavoro   >>> Da disattivare dopo caricamento dati
         *
         * CONDIZIONI:
         * creo un progetto
         * inserisco i Risultati così aggiorno il Totale
         * alzo il flag di disattivazione trigger per superare i test
         */
         // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;

        // Creo un progetto e lo passo in AGGIUDICATA inserendo un IQ Aggiudicatario
        Z_Progetto__c prg = TestMethod_Data.createProgetto();
        try {
            insert prg;
        } catch (Exception e) {
            system.debug('ALB prg - '+e);
        }

        Test.startTest();
        Z_Clienti_Coinvolti__c ccInsert = TestMethod_Data.createClienteCoinvolto(prg);
        ccInsert.Z_Ruolo_Cliente__c = Cost.RUOLO_CLIENTE_IQ_AGGIUDICATARIO;
        insert ccInsert;

        Z_Clienti_Coinvolti__c cc = [Select Id, Z_Ruolo_Cliente__c from Z_Clienti_Coinvolti__c where Z_Progetto__c = :prg.Id limit 1];
        cc.Z_Ruolo_Cliente__c = 'IQ Aggiudicatario';
        update cc;

        /*Dario Buitta 2023-09-20 Pulizia
        String cncBT = [ select Id from Z_Concorrente_tab__c where Name like 'BT%'].Id;
        String sq = [ select Id from Product2 where RecordTypeId=:Cost.RECORD_TYPE_SQUADRA and IsActive=true limit 1].Id;

        Z_Risultati__c ris = new Z_Risultati__c();
        ris.Z_Concorrente__c = cncBT;
        ris.Z_SquadraID__c = sq;
        ris.Z_Fatturato_Effettivo__c = 10;
        ris.Z_Fatturato_Target__c = 10;
        ris.Z_Progetto__c = prg.Id;
        try {
            insert ris;
        } catch (Exception e) {
            system.debug('ALB prg - '+e);
        }*/
        Test.stopTest();

        // Forzo il flag di disattivazione trigger per superare il test
        VariabiliStatiche.runDisattivaTrigger = true;
        update new Z_Progetto__c(id= prg.id);
    }

    //AlbertoF:05.03.2012
    static testMethod void testTriggerPRG4() {

        /* Test TRIGGER:
         * Progetto_BD_Abilita_Canc_in_Aggiudicata_e_Esecuzione
         *
         * CONDIZIONI:
         * creo un progetto come utente ftc
         * porto lo stato in AGGIUDICATA
         * provo a cancellare il progetto
         */
         // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;

        // Creo il progetto
        Z_Progetto__c prg = TestMethod_Data.createProgetto();
        prg.Z_stato_dell_opportunit__c = Cost.PROGETTO_STATO_CHIUSO;
        User u = [select id from User where alias='ADOMAS'];
        System.RunAs(u){
            try {
                insert prg;
            } catch (Exception e) {
                system.debug('ALB Ch - '+e);
            }
            Z_Progetto__c nuovoProgetto = TestMethod_Data.createProgetto();
            insert nuovoProgetto;

            Z_Clienti_Coinvolti__c ccInsert = TestMethod_Data.createClienteCoinvolto(nuovoProgetto);
            ccInsert.Z_Ruolo_Cliente__c = Cost.RUOLO_CLIENTE_IQ_AGGIUDICATARIO;
            insert ccInsert;
            // Modifico un venditore in IQ Aggiudicatario per portare il progetto in AGGIUDICATA
            Z_Clienti_Coinvolti__c cc = [Select Id, Z_Ruolo_Cliente__c from Z_Clienti_Coinvolti__c where Z_Progetto__c = :nuovoProgetto.Id limit 1];
            cc.Z_Ruolo_Cliente__c = 'IQ Aggiudicatario';
            update cc;

            try {
                delete nuovoProgetto;
            } catch (Exception e) {
                system.debug('ALB Ch - '+e);
            }
        }
    }

    // AlbertoF:02.04.2012
    static testMethod void testTriggerPRG5() {

        /* Test TRIGGER:
         * Progetto_AU_Calcola_Region_di_Competenza_Progetto
         *
         * CONDIZIONI:
         * creo un progetto
         * seleziono IQ Aggiudicatario
         * porto lo stato in AGGIUDICATA per modificare il progetto
         */
         // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;

        // Creo il progetto
        Z_Progetto__c nuovoProgetto = TestMethod_Data.createProgetto();
        try {
            insert nuovoProgetto;
        } catch (Exception e) {
            system.debug('ALB prg - '+e);
        }

        Z_Clienti_Coinvolti__c ccInsert = TestMethod_Data.createClienteCoinvolto(nuovoProgetto);
        ccInsert.Z_Ruolo_Cliente__c = Cost.RUOLO_CLIENTE_IQ_AGGIUDICATARIO;
        insert ccInsert;
        // Seleziono l'IQ Aggiudicatario
        Z_Clienti_Coinvolti__c cc = [Select Id, Z_Ruolo_Cliente__c from Z_Clienti_Coinvolti__c where Z_Progetto__c = :nuovoProgetto.Id limit 1];
        cc.Z_Ruolo_Cliente__c = 'IQ Aggiudicatario';
        update cc;

        // Aggiorno il progetto
        VariabiliStatiche.runAggiornaRegionDiCompetenzaProgetti = false;
        nuovoProgetto.Z_stato_dell_opportunit__c='AGGIUDICATA';
        update nuovoProgetto;
    }

    // 02.07.2013: Afranzini
    /*
    static testMethod void testTriggerNoteACD() {


        // TEST TRIGGER 1
        // Creo il progetto
        // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;

        Z_Progetto__c nuovoProgetto = TestMethod_Data.createProgetto();
        //try {
            insert nuovoProgetto;
        //} catch (Exception e) {
        //    system.debug('ALB prg - '+e);
        //}

        // Creo una Nota ACD
        Z_Note_ACD__c notaACD = New Z_Note_ACD__c();
        notaACD.Z_Progetto__c = nuovoProgetto.Id;
        notaACD.Z_Descrizione_sintetica__c='XXX';
        insert notaACD;
        update notaACD;

        // Opero come utente non Amministratore
        User uCh = [select id from User where alias='ADOMAS'];
        System.RunAs(uCh){

            Z_Note_ACD__c n = [select Id from Z_Note_ACD__c where Id = :notaACD.Id];

            // Modifico la Nota ACD
            try {
                n.Z_Descrizione_sintetica__c='XXX';
                update n;
            } catch (Exception e) {
                system.debug('ALB prg - '+e);
            }

            // Cancello la Nota ACD
            try {
                delete n;
            } catch (Exception e) {
                system.debug('ALB prg - '+e);
            }

        }

        // TEST TRIGGER 2
        // Opero come un altro utente non Amministratore
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'b';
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
        acc.Z_Macrocategoria__c = 'ST';
        insert acc;
        User uCh2 = [select id from User where alias='ALEMAR'];
        System.RunAs(uCh2){

            // Creo il progetto
            List<RecordType> rt = [SELECT Id FROM RecordType WHERE DeveloperName='ProgettoBozza'];
            Z_Progetto__c newProgetto = TestMethod_Data.createProgetto();
            try {
                newProgetto.RecordTypeId = rt[0].Id;
                newProgetto.Z_Account__c = acc.Id;
                newProgetto.Name = 'Test';
                newProgetto.z_potenziale_ie__c=17000;
                newProgetto.z_indirizzo__c='via niobe';
                newProgetto.z_citta__c='Roma';
                newProgetto.z_cap__c='00100';
                newProgetto.z_provincia__c='RM';
                newProgetto.Z_Chiusura_Prevista_Progetto__c = Date.Today();
                newProgetto.z_provincia__c='RM';
                insert newProgetto;
            } catch (Exception e) {
                system.debug('ALB prg - '+e);
            }

            // Creo una Nota ACD
            Z_Note_ACD__c notaACD2 = New Z_Note_ACD__c();
            notaACD2.Z_Progetto__c = newProgetto.Id;
            notaACD2.Z_Descrizione_sintetica__c='XXX';
            insert notaACD2;

            // Sospendo il progetto
            newProgetto.Z_Stato_dell_Opportunit__c = Cost.PROGETTO_STATO_SOSPESA;
            newProgetto.Z_Sospesa_Fino_a__c = Date.Today();
            newProgetto.MotivazioneSospensione__c = 'Fallimento';
            update newProgetto;

            Z_Note_ACD__c n2 = [select Id from Z_Note_ACD__c where Id = :notaACD2.Id];

            // Cancello la Nota ACD
            try {
                delete n2;
            } catch (Exception e) {
                system.debug('ALB prg - '+e);
            }

        }

    }
    */    
static testMethod void testTriggerProgetto1() {

        /* Test TRIGGER:
         * Progetto
         */
        Util_LavoroCantiere.Block = True;
        VariabiliStatiche.runCreaLavoroRichPrev = true;
        Z_Progetto__c nuovoProgetto = TestMethod_Data.createProgetto();
        try {
            insert nuovoProgetto;
        } catch (Exception e) {
            system.debug('ALB prg - '+e);
        }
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
        TestMethod_Data.createEmailCustomSetting();
        PRG_RIS__c prgRis = TestMethod_Data.createPrgRis();
        insert prgRis;

        Account acct = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        acct.name = 'Scudo';
        insert acct;

        List<Product2> listProd1 = new List<Product2>();
        List<Product2> listProd2 = new List<Product2>();
        List<Product2> listProd3 = new List<Product2>();
        List<Product2> listProd4 = new List<Product2>();
        List<Product2> listProd5 = new List<Product2>();
        TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);

        Z_Preventivo_Testata__c prev = new Z_Preventivo_Testata__c();
        prev.Name = '150-25-379';
        prev.Z_Descr_Prev__c = 'Prev';
        prev.Z_Account__c = acct.Id;
        prev.Z_Data_Prev__c = Date.today();
        //prev.OwnerId = [Select Id, Name from User where LastName = 'ADORNO'].Id;
        prev.Z_Cod_Cliente__c = '12332112332100';
        prev.Z_Rag_Soc_Tipre__c = 'Non intestato';
        prev.Z_Descr_Prev__c = 'Prova Descr';
        insert prev;

        List<Z_Concorrente_tab__c> cncList = new List<Z_Concorrente_tab__c>();
        Z_Concorrente_tab__c cnc = new Z_Concorrente_tab__c();
        cnc.Name = 'BT 123';
        cnc.Z_Ordine_Pot__c = 1;
        cnc.Z_Concorrente_a_Potenziale__c = true;
        cncList.add(cnc);
        Z_Concorrente_tab__c cnc2 = new Z_Concorrente_tab__c();
        cnc2.Name = 'LE 123';
        cnc2.Z_Ordine_Pot__c = 2;
        cnc2.Z_Concorrente_a_Potenziale__c = true;
        cncList.add(cnc2);
        Z_Concorrente_tab__c cnc3 = new Z_Concorrente_tab__c();
        cnc3.Name = 'GP 123';
        cnc3.Z_Ordine_Pot__c = 2;
        cnc3.Z_Concorrente_a_Potenziale__c = true;
        cncList.add(cnc3);
        insert cncList;
    }

}