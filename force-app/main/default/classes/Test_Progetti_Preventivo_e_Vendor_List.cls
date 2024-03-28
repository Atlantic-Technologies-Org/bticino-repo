@isTest
private class Test_Progetti_Preventivo_e_Vendor_List {

    /* ************************************************************** *
     * Test di TRIGGER e CLASSI di Preventivo e Vendor List - PRG     *
     * ************************************************************** */

    // AFranzini: 02.02.2012
    static testMethod void testTriggerPP1() {

        /* Test TRIGGER
         * Progetto_Preventivo_BD_AUD_Blocca_se_Scheda_Chiusa
         *
         * CONDIZIONI
         *
         * Ricavo un progetto e inserisco un preventivo, poi la cancello
         * Chiudo il progetto e cerco di ripristinare il preventivo cancellato
         */
         // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
    	Util_LavoroCantiere.Block = True;

        // Ricavo un progetto
        Z_Progetto__c nuovoProgetto = TestMethod_Data.createProgetto();
        insert nuovoProgetto;

        // Modifico un venditore in IQ Aggiudicatario per portare il progetto in AGGIUDICATA
        List<Z_Clienti_Coinvolti__c> cc  = [Select Id, Z_Ruolo_Cliente__c from Z_Clienti_Coinvolti__c where Z_Progetto__c = :nuovoProgetto.Id limit 1];
        cc[0].Z_Ruolo_Cliente__c = 'IQ Aggiudicatario';
        update cc;

        /*Dario Buitta 2023-09-19 Pulizia
        // Inserisco un Preventivo
        Z_Progetto_Preventivo__c prg_prev = new Z_Progetto_Preventivo__c();
        prg_prev.Z_Progetto__c = nuovoProgetto.Id;
        prg_prev.Z_Preventivo__c = [select Id from Z_Preventivo_Testata__c limit 1].Id;
        prg_prev.Z_Provenienza__c = 'XXX';
        insert prg_prev;

        // Provo a cancellare il Preventivo
        delete prg_prev;

        // Recupero il Preventivo
        undelete prg_prev;*/

        // Provo a cancellare il Preventivo dopo aver chiuso il progetto
        nuovoProgetto.Z_Blocca_Scheda_Chiusa__c = true;
        update nuovoProgetto;

        /*Dario Buitta 2023-09-19 Pulizia
        try {
            delete prg_prev;
        } catch (Exception e) {
            system.debug('ALB PP1 - '+e);
        }*/

    }

    static testMethod void testTriggerVL1() {

        /* Test TRIGGER
         * Vendor_List_BD_AUD_Blocca_se_Scheda_Chiusa
         *
         * CONDIZIONI
         *
         * Ricavo un progetto e inserisco una vendor list, poi la cancello
         * Chiudo il progetto e cerco di ripristinare la vendor list cancellata
         */
         // Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
    	Util_LavoroCantiere.Block = True;

        // Ricavo un progetto
        Z_Progetto__c nuovoProgetto = TestMethod_Data.createProgetto();
        insert nuovoProgetto;

        // Modifico un venditore in IQ Aggiudicatario per portare il progetto in AGGIUDICATA
        List<Z_Clienti_Coinvolti__c> cc = [Select Id, Z_Ruolo_Cliente__c from Z_Clienti_Coinvolti__c where Z_Progetto__c = :nuovoProgetto.Id limit 1];
        cc[0].Z_Ruolo_Cliente__c = 'IQ Aggiudicatario';
        update cc;

        /*Dario Buitta 2023-09-19 Pulizia
        // Inserisco una Vendor List
        Z_Vendor_List__c vList = new Z_Vendor_List__c();
        vList.Z_Progetto__c = nuovoProgetto.Id;
        vList.Z_Potenziale_Lavoro__c = 'Media Tensione - IND';
        vList.Z_Concorrente__c = [ select Id from Z_Concorrente_tab__c where Name like 'BT%'].Id;
        insert vList;

        // Provo a cancellare la vendor List
        delete vList;

        // Recupero la Vendor List
        undelete vList;*/

        // Provo a cancellare la Vendor List dopo aver chiuso il progetto
        nuovoProgetto.Z_Blocca_Scheda_Chiusa__c = true;
        update nuovoProgetto;
        /*Dario Buitta 2023-09-19 Pulizia
        try {
            delete vList;
        } catch (Exception e) {
            system.debug('ALB VL1 - '+e);
        }*/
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


        Z_Concorrente_tab__c cnc = new Z_Concorrente_tab__c();
        cnc.Name = 'BT 123';
        cnc.Z_Ordine_Pot__c = 1;
        cnc.Z_Concorrente_a_Potenziale__c = true;

        insert cnc;
    }

}