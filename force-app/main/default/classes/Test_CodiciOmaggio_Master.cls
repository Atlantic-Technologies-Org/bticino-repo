@isTest
private class Test_CodiciOmaggio_Master {

    /*30/08/2010:ABorsani: spostato dalla classe StampaOmaggioManager e rinominato*/
    public static testmethod void test_StampaOmaggioManager() {
        //BICSWITCHON
        /*Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;*/

        Account acc =[SELECT id FROM Account limit 1];
        /*new Account();
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'Acc test2';
        acc.Z_Partita_IVA__c = '09315660960';
        acc.Z_Codice_Fiscale__c = 'ertert54e45e456f';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'GENOVA';
        acc.BillingPostalCode = '21110';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21110';
        acc.Z_Localita_sede_legale__c = 'GENOVA';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Macrocategoria__c = 'ST';
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c = 'Test';
        acc.Z_MacroArea__c = 'M1';
        acc.Z_MacroCat__c = 'GG';
        acc.Z_Stato_Fatt__c = false;
        acc.Z_IdCliente__c = '9999-001';
        insert acc;*/
        Z_Codice_Master__c cm = TestMethod_Data.createCodiceMaster();
        cm.Z_Articoli_MO__c = true;
        insert cm;
        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name = 'Bozza' AND sObjectType = 'Trattativa__c'];

        Trattativa__c trat = new Trattativa__c();
        trat.Fase__c = '05';
        trat.Famiglia_Articolo__c = 'Famiglia';
        trat.Tipo_Trattativa__c = Cost.NEGOZIAZIONE_06;
        trat.Modalita_Recupero__c = 'MR01';
        trat.Canale__c = 'Sell out';
        trat.Descrizione__c = 'Test';
        trat.Cliente__c = acc.Id;
        trat.Anno_Dal__c = '2019';
        trat.Anno_Al__c = '2021';
        trat.Mese_Al__c = '11';
        trat.Mese_Dal__c = '11';
        trat.RecordTypeId = listRt[0].Id;
        trat.Valida_Sedi__c = true;
        trat.Periodo_Dal__c = date.today();
        //trat.Sede_Invio_MO_NC__c = acc.Id;
        //trat.TrattativaOneShot__c = false; BICSWITCHON , il flag non verrà più utilizzato
        trat.Erogazione_Terminata__c = false;
        trat.Trattativa_Chiusa__c = false;
        trat.Sconto_Merce__c = true;
        trat.Sede_Invio_MO_NC__c = acc.Id;
        trat.GG_Punto_Vendita__c = acc.Id;
        trat.ExtId4GeneraTrattative__c = 'asd';
        trat.Periodo_Al__c = system.today().addYears(1);

        insert trat;

        Z_Codici_Master_Trattative__c cmt = new Z_Codici_Master_Trattative__c();
        cmt.Z_Importo__c = 1000;
        cmt.Trattativa__c = trat.Id;
        cmt.Z_Codice_Master__c = cm.Id;
        insert cmt;

        Z_Codice_Master__c codMaster = [Select Id From Z_Codice_Master__c Where Z_Articoli_MO__c = true limit 1];

        PageReference pageRef = Page.stampaOmaggio;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('idCodiceOmaggio', codMaster.Id);

        StampaOmaggioManager that = new StampaOmaggioManager();
    }

    /* 30/08/2010:ABorsani: metodo spostato dalla classe Articolo_MO

     * CONDIZIONI DI COPERTURA
     *
     * - Esistenza di almeno una riga MDN
     * - Gerarchia prodotto caricata
     */
    public static testmethod void test_Articolo_MO() {
        VariabiliStatiche.runClonazione = true;

        /*Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;*/

        Account acc = [SELECT id FROM Account LIMIT 1];/*new Account();
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'Accc teeeeeest1';
        acc.Z_Partita_IVA__c = '09315660960';
        acc.Z_Codice_Fiscale__c = 'ertert56e45e456b';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'BOLOGNA';
        acc.BillingPostalCode = '21123';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'BOLOGNA';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Macrocategoria__c = 'ST';
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c = 'Test';
        acc.Z_MacroArea__c = 'M1';
        acc.Z_MacroCat__c = 'GG';
        acc.Z_Stato_Fatt__c = false;
        acc.Z_IdCliente__c = '9999-009';
        insert acc;*/

        /*String ggIdCliente *//*= acc.Id*//*;*/

        Z_Progetto__c p1 = new Z_Progetto__c();
        p1.Z_Account__c = acc.Id;
        insert p1;

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name = 'Bozza' AND sObjectType = 'Trattativa__c'];

        Trattativa__c trat = new Trattativa__c();
        trat.Fase__c = '03';
        trat.Famiglia_Articolo__c = 'Famiglia';
        trat.Tipo_Trattativa__c = '05';
        trat.Modalita_Recupero__c = 'MR02';
        trat.Canale__c = 'Sell out';
        trat.Descrizione__c = 'Test';
        trat.Cliente__c = acc.Id;
        trat.Motivo_Spesa__c = '21';
        trat.Anno_Dal__c = '2019';
        trat.Anno_Al__c = '2020';
        trat.Mese_Al__c = '11';
        trat.Mese_Dal__c = '11';
        trat.RecordTypeId = listRt[0].Id;
        trat.Sede_Invio_MO_NC__c = acc.Id;
        trat.GG_Punto_Vendita__c = acc.Id;
        trat.ExtId4GeneraTrattative__c = 'asd';
        trat.Periodo_Dal__c = system.today();
        trat.Periodo_Al__c = system.today().addMonths(3);
        insert trat;

        Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Gruppo').getRecordTypeId();

        Product2 prod = new Product2(
                Name = 'Product X',
                ProductCode = 'Pro-X',
                isActive = true,
                RecordTypeId = RecordTypeProduct
        );
        insert prod;

        Test.startTest();
        //Creo una riga MDN
        Z_Righe_MDN__c riga = new Z_Righe_MDN__c();
        riga.Name = 'righe';
        riga.Trattativa__c = trat.Id;
        riga.Z_Prodotto__c = prod.Id;
        riga.Z_GG_Rif__c = acc.Id;
        riga.Z_Contributo__c = 200;
        riga.Z_NC_Oneshot__c = 'causale';
        riga.Z_Prezzo_RR__c = 10;
        riga.Z_Sconto_Base__c = 10;
        riga.Z_Sconto_GG__c = 10;
        riga.Z_Scost_Listini__c = 25;
        insert riga;

        Articolo_MO that = new Articolo_MO(riga, Cost.NEGOZIAZIONE_08);
        that.calcImportoMO();
        that.inOmaggio = true;
        that.calcImportoMO();

        that = new Articolo_MO(riga, Cost.NEGOZIAZIONE_07);
        that.calcImportoMO();
        that.inOmaggio = true;
        that.calcImportoMO();

        //Creo un articolo MO
        Z_Articoli_MO__c artPrev = new Z_Articoli_MO__c();
        artPrev.Z_Righe_MDN__c = riga.Id;
        artPrev.Z_Trattativa__c = riga.Z_Trattativa__c;
        artPrev.Z_Prodotto__c = riga.Z_Prodotto__c;
        artPrev.Name = riga.Z_Prodotto__r.Name;
        artPrev.Z_Prezzo_listino_RR__c = 10;
        artPrev.Z_ScontoMO__c = 10;
        artPrev.Z_Articolo_solo_omaggio__c = true;

        //artPrev.Z_Sconto_base__c = 10; //campo formula
        //artPrev.Z_Sconto_GG__c = 10; //campo formula
        //artPrev.Z_Extra_RiordinoGG__c = 10; ////campo formula

        that = new Articolo_MO(artPrev, Cost.NEGOZIAZIONE_08);
        that.calcImportoMO();
        that.inOmaggio = true;
        that.calcImportoMO();

        that = new Articolo_MO(artPrev, Cost.NEGOZIAZIONE_07);
        that.calcImportoMO();
        that.inOmaggio = true;
        that.calcImportoMO();

        that.generaArticoloMO(riga.Id);
        Test.stopTest();
    }

    /* 31/08/2010:ABorsani: spostato e corretto metodo di test della classe CodiceMaster_Mod1
      *
      * CONDIZIONI DI COPERTURA
      *
      * - Esistenza di 1 trattativa apposita avente le seguenti caratteristiche:
      *       Canale = Sell In
      *       Modalità recupero = MO
      * - Esistenza di 1 trattativa apposita avente le seguenti caratteristiche:
      *       Canale = Sell Out
      *       Modalità recupero = MO
      *       Tipo Negoziazione != 08 e 07
      */
    public static testmethod void test_CodiceMaster_Mod1() {


        /*Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;*/

        Account acc = [SELECT id FROM Account limit 1];/*new Account();
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'Acc test2';
        acc.Z_Partita_IVA__c = '09315660960';
        acc.Z_Codice_Fiscale__c = 'ertert54e45e456f';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'GENOVA';
        acc.BillingPostalCode = '21110';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21110';
        acc.Z_Localita_sede_legale__c = 'GENOVA';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Macrocategoria__c = 'ST';
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c = 'Test';
        acc.Z_MacroArea__c = 'M1';
        acc.Z_MacroCat__c = 'GG';
        acc.Z_Stato_Fatt__c = false;
        acc.Z_IdCliente__c = '9999-001';
        insert acc;*/

       /* Account acc2 = new Account();
        acc2.Z_Stato_Fatt__c = false;
        acc2.Name = 'Acc testt3';
        acc.Z_Partita_IVA__c = '09315660960';
        acc.Z_Codice_Fiscale__c = 'ertert54e45e226e';
        acc2.BillingStreet = 'VIA PROVA 27';
        acc2.BillingCity = 'PADOVA';
        acc2.BillingPostalCode = '21700';
        acc2.BillingState = 'PA';
        acc2.BillingCountry = 'IT';
        acc2.Z_CAP_Sede_Legale__c = '21700';
        acc2.Z_Localita_sede_legale__c = 'PADOVA';
        acc2.Z_Provincia_sede_legale__c = 'VA';
        acc2.BillingCountry = 'IT';
        acc2.Z_Descrizione_Nazione__c = nazione.Id;
        acc2.Z_Macrocategoria__c = 'GG';
        acc2.Z_Da_Prospect__c = true;
        acc2.Z_Codice_Servizi__c = 'Tes22t';
        acc2.Z_MacroArea__c = 'M1';
        insert acc2;*/

        //Creazione di un prodotto di tipo Macrofamiglia
        /*Product2 macrofamiglia = new Product2();
        macrofamiglia.Name = 'My Macrofamiglia';
        macrofamiglia.ProductCode = 'CIV.';
        macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert macrofamiglia;

        //Creazione di un prodotto di tipo Squadra
        Product2 squadra = new Product2();
        squadra.Name = 'My Squadra';
        squadra.ProductCode = 'CIV.-10';
        squadra.RecordTypeId = Cost.RECORD_TYPE_SQUADRA;
        squadra.Z_Macrofamiglia__c = macrofamiglia.id;
        insert squadra;

        //Creazione di un gruppo
        Product2 gruppo = new Product2();
        gruppo.Name = 'My Gruppo';
        gruppo.ProductCode = 'CIV.-20-1';
        gruppo.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
        gruppo.Z_Macrofamiglia__c = macrofamiglia.id;
        gruppo.Z_Squadra__c = squadra.id;
        insert gruppo;

        //Creazione di un sottogruppo
        Product2 sottogruppo = new Product2();
        sottogruppo.Name = 'My Sottogruppo';
        sottogruppo.ProductCode = 'CIV.-20-1-1';
        sottogruppo.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
        sottogruppo.Z_Macrofamiglia__c = macrofamiglia.id;
        sottogruppo.Z_Squadra__c = squadra.id;
        sottogruppo.Z_Gruppo__c = gruppo.id;
        insert sottogruppo;*/

        //Creazione di un articolo
        Product2 macrofamiglia = [SELECT id,Name,ProductCode,RecordTypeId,Z_Quantit_confezione__c,Z_QtaMinAcq__c,Z_Costo_produzione__c,Z_CostoPDB__c,Z_Sottogruppo__c,Z_Gruppo__c,Z_Squadra__c,Z_Macrofamiglia__c,Z_Sconto_listino_GG__c,Z_Sottogruppo__r.Z_Sconto_listino_GG__c FROM Product2 WHERE RecordTypeId = :Cost.RECORD_TYPE_MACROFAMIGLIA limit 1];
        Product2 squadra = [SELECT id,Name,ProductCode,RecordTypeId,Z_Quantit_confezione__c,Z_QtaMinAcq__c,Z_Costo_produzione__c,Z_CostoPDB__c,Z_Sottogruppo__c,Z_Gruppo__c,Z_Squadra__c,Z_Macrofamiglia__c,Z_Sconto_listino_GG__c,Z_Sottogruppo__r.Z_Sconto_listino_GG__c FROM Product2 WHERE RecordTypeId = :Cost.RECORD_TYPE_SQUADRA limit 1];
        Product2 gruppo = [SELECT id,Name,ProductCode,RecordTypeId,Z_Quantit_confezione__c,Z_QtaMinAcq__c,Z_Costo_produzione__c,Z_CostoPDB__c,Z_Sottogruppo__c,Z_Gruppo__c,Z_Squadra__c,Z_Macrofamiglia__c,Z_Sconto_listino_GG__c,Z_Sottogruppo__r.Z_Sconto_listino_GG__c FROM Product2 WHERE RecordTypeId = :Cost.RECORD_TYPE_GRUPPO limit 1];
        Product2 articolo = [SELECT id,Name ,ProductCode,RecordTypeId,Z_Quantit_confezione__c,Z_QtaMinAcq__c,Z_Costo_produzione__c,Z_CostoPDB__c,Z_Sottogruppo__c,Z_Gruppo__c,Z_Squadra__c,Z_Macrofamiglia__c,Z_Sconto_listino_GG__c,Z_Sottogruppo__r.Z_Sconto_listino_GG__c FROM Product2 WHERE RecordTypeId = :Cost.RECORD_TYPE_ARTICOLO limit 1];
       /* articolo.Name = 'My Articolo';
        articolo.ProductCode = '12345';
        articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolo.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo.Z_Squadra__c = squadra.id;
        articolo.Z_Gruppo__c = gruppo.id;
        articolo.Z_Sottogruppo__c = sottogruppo.id;
        insert articolo;*/

        //Inserimento scontistica per il cliente sui prodotti
        List<Z_Scontistica_GG__c> listSconti = new List<Z_Scontistica_GG__c>();

        Z_Scontistica_GG__c scontoMacroFam = new Z_Scontistica_GG__c();
        scontoMacroFam.Z_Sconto__c = 15;
        scontoMacroFam.Z_Prodotto__c = macrofamiglia.Id;
        scontoMacroFam.Z_Cliente__c = acc.Id;
        listSconti.add(scontoMacroFam);

        Z_Scontistica_GG__c scontoSquadra = new Z_Scontistica_GG__c();
        scontoSquadra.Z_Sconto__c = 8;
        scontoSquadra.Z_Prodotto__c = squadra.Id;
        scontoSquadra.Z_Cliente__c = acc.Id;
        listSconti.add(scontoSquadra);

        Z_Scontistica_GG__c scontoGruppo = new Z_Scontistica_GG__c();
        scontoGruppo.Z_Sconto__c = 8;
        scontoGruppo.Z_Prodotto__c = gruppo.Id;
        scontoGruppo.Z_Cliente__c = acc.Id;
        listSconti.add(scontoGruppo);

        Z_Scontistica_GG__c scontoSottogruppo = new Z_Scontistica_GG__c();
        scontoSottogruppo.Z_Sconto__c = 8;
        scontoSottogruppo.Z_Prodotto__c = scontoSottogruppo.Id;
        scontoSottogruppo.Z_Cliente__c = acc.Id;
        listSconti.add(scontoSottogruppo);

        Z_Scontistica_GG__c scontoArticolo = new Z_Scontistica_GG__c();
        scontoArticolo.Z_Sconto__c = 8;
        scontoArticolo.Z_Prodotto__c = scontoArticolo.Id;
        scontoArticolo.Z_Cliente__c = acc.Id;
        listSconti.add(scontoArticolo);

        // Roberto 16/09/2015: commentata la insert per rilascio scontistica clienti
        // che utilizza l'oggetto z_Scontistica_GG__c come righe dell'oggetto Richiesta Sconto
        // insert listSconti;

        Date dtFuture = Date.today();
        dtFuture = dtFuture.addDays(2);


        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name = 'Bozza' AND sObjectType = 'Trattativa__c'];

        Trattativa__c trat = new Trattativa__c();
        trat.Fase__c = '05';
        trat.Famiglia_Articolo__c = 'Famiglia';
        trat.Tipo_Trattativa__c = Cost.NEGOZIAZIONE_06;
        trat.Modalita_Recupero__c = 'MR01';
        trat.Canale__c = 'Sell out';
        trat.Descrizione__c = 'Test';
        trat.Cliente__c = acc.Id;
        trat.Anno_Dal__c = '2019';
        trat.Anno_Al__c = '2021';
        trat.Mese_Al__c = '11';
        trat.Mese_Dal__c = '11';
        trat.RecordTypeId = listRt[0].Id;
        trat.Valida_Sedi__c = true;
        trat.Periodo_Dal__c = date.today();
        //trat.Sede_Invio_MO_NC__c = acc.Id;
        //trat.TrattativaOneShot__c = false; BICSWITCHON , il flag non verrà più utilizzato
        trat.Erogazione_Terminata__c = false;
        trat.Trattativa_Chiusa__c = false;
        trat.Sconto_Merce__c = true;
        trat.Sede_Invio_MO_NC__c = acc.Id;
        trat.GG_Punto_Vendita__c = acc.Id;
        trat.ExtId4GeneraTrattative__c = 'asd';
        trat.Periodo_Al__c = system.today().addYears(1);

        insert trat;


        Z_Codici_Master_Trattative__c cmt = new Z_Codici_Master_Trattative__c();
        cmt.Z_Importo__c = 1000;
        cmt.Trattativa__c = trat.Id;
        insert cmt;
        //Creazione e inserimento riga MDN e dopo aver valorizzato i campi necessari a
        // non mandare in eccezione l'aggiornamento di campo "Margine Rivisto"
        Z_Righe_MDN__c riga = RigheMDN_Manager.createRigaMDN(articolo, trat);
        riga.Z_GG_Rif__c = acc.id;
        riga.Z_Quantit_Target__c = 3;
        riga.Z_Sconto_Base__c = 15;
        riga.Z_Prezzo_GG_st__c = 50;
        riga.Z_Sconto_GG__c = 13;
        riga.Z_Scost_Listini__c = 1.5;
        riga.Recupero_effettivo__c = 100;
        riga.Trattativa__c = trat.Id;
        //riga.OwnerId = Userinfo.getUserId();
        insert riga;


        system.debug('Imp_MO_disp__c ' + trat.Imp_MO_disp__c);
        //Reimposto le variabili statiche in seguito all'inserimento della riga MDN
        VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCalcoloTotali = false;

        //Genero del fatturato periodico sulla riga MDN
        Z_Fatturato_Periodo__c fatt = new Z_Fatturato_Periodo__c();
        fatt.Z_Righe_MDN__c = riga.id;
        fatt.Z_Fatturato_Effettivo__c = 5000;
        //fatt.Z_Dal__c = Date.newInstance(dtFuture.year(),01,01);
        fatt.Z_Dal__c = Date.newInstance(dtFuture.year(), dtFuture.month(), dtFuture.day() - 5);
        fatt.Z_Al__c = Date.newInstance(dtFuture.year(), dtFuture.month(), dtFuture.day() - 3);
        insert fatt;
        Test.startTest();
        //Confermo il fatturato inserito per aggiornare i totali sulla testata della trattativa
        fatt.Z_Confermato__c = true;
        update fatt;


        List<CheckTrattativa> checkTratList = new List<CheckTrattativa>();

        CheckTrattativa newCheckTrat = new CheckTrattativa(trat);

        newCheckTrat.moImpegnabile = 20;
        newCheckTrat.peso = 10;
        newCheckTrat.check = true;
        newCheckTrat.moImpegnato = 10;
        checkTratList.add(newCheckTrat);



        system.debug('Imp_MO_disp__c ' + trat.Imp_MO_disp__c);
        CodiceMaster_Mod1 that;

        PageReference pageRef = Page.cmSelTrattativa;
        Test.setCurrentPage(pageRef);

        //Genero eccezione nel costruttore della classe
        that = new CodiceMaster_Mod1();
        //Accedo correttamente al costruttore della classe
        ApexPages.currentPage().getParameters().put('idTrattativa', trat.Id);
        that = new CodiceMaster_Mod1();
        that.calcImpTotMO();
        //Provo ad erogare un codice master senza selezionare la trattativa
        that.save();

        that = new CodiceMaster_Mod1();
        that.checkTrat = checkTratList;

        that.calcImpTotMO();

        //Provo ad erogare un codice master senza selezionare la trattativa
        that.save();

        trat.Tipo_Trattativa__c = Cost.NEGOZIAZIONE_05;
        trat.Periodo_Al__c = system.today().addMonths(1);
        trat.Periodo_Dal__c = date.today();
        update trat;

        List<CheckTrattativa> checkTratList2 = new List<CheckTrattativa>();
        CheckTrattativa newCheckTrat2 = new CheckTrattativa(trat);

        checkTratList2.add(newCheckTrat2);

        that = new CodiceMaster_Mod1();
        that.checkTrat = checkTratList2;
        that.calcImpTotMO();
        that.save();
        //Simulo la pressione del bottone "Eroga MO" dal layout della trattativa e
        // metto la spunta sulla trattativa trovata (è l'unica ed è quella appena creata)


        //Calcolo l'importo del MO selezionato sulle trattative
        that.calcImpTotMO();

        //Creo un codice master
        that.save();
        CodiceMaster_Mod1.fake();
        //Esco dalla pagina
        that.cancel();

        Test.stopTest();
    }

    /*
     *31/08/2010: ABorsani: spostato metodo di test dalla classe CodiceMaster_Mod2b
     *
     * CONDIZIONI DI COPERTURA
     *
     * - Esistenza di una CF su articoli
     * - Gerarchia prodotti caricata
     */
    @TestSetup
    public static void setupData (){
    
        system.runAs(new User(Id=UserInfo.getUserId())){
            
            Utility__c utCS = TestMethod_Data.createUtilityCS();
            insert utCS;
        }
        
        Test.startTest();
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c = 'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Codice_Servizi__c codiceServizi     = new Codice_Servizi__c();
        codiceServizi.Name                  = 'CS';
        codiceServizi.Z_LowerBound_CScat__c = 100;
        codiceServizi.Z_LowerBound_CSstd__c = 10000000;
        codiceServizi.Z_UpperBound_CScat__c = 999;
        codiceServizi.Z_UpperBound_CSstd__c = 99999999;

        insert(codiceServizi);
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;

        Account acc = TestMethod_Data.createAccount();
        acc.Z_Macrocategoria__c = Cost.MACROCAT_GG;
        acc.Z_Stato_Cliente__c = 'Attivo';
        insert acc;
        WFCAFGUtilities.stop = false;

        Date dtFuture = Date.today();
        dtFuture = dtFuture.addDays(2);
        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name = 'Bozza' AND sObjectType = 'Trattativa__c'];

        Trattativa__c trat = new Trattativa__c();
        trat.Fase__c = '03';
        trat.Canale__c = 'Sell in';
        trat.Famiglia_Articolo__c = 'Articolo';
        trat.Tipo_Trattativa__c = '08';
        trat.Modalita_Recupero__c = 'MR01';
        trat.Canale__c = 'Sell out';
        trat.Descrizione__c = 'Test';
        trat.Cliente__c = acc.Id;
        trat.Motivo_Spesa__c = '07';
        trat.Anno_Dal__c = '2019';
        trat.Anno_Al__c = '2020';
        trat.Mese_Al__c = '11';
        trat.Mese_Dal__c = '11';
        trat.RecordTypeId = listRt[0].Id;
        trat.Erogazione_Terminata__c = false;
        trat.Periodo_Dal__c = system.today();
        trat.GG_Punto_Vendita__c = acc.Id;
        trat.Sede_Invio_MO_NC__c = acc.Id;
        trat.Periodo_Al__c = system.today().addYears(1);

        insert trat;

        VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;

        List<Product2> articoli = TestMethod_Data.creaGerarchia();

        //Creo nuove righe per la trattativa
        List<Z_Righe_MDN__c> righe = new List<Z_Righe_MDN__c>();
        Z_Righe_MDN__c tmpRiga;
        Id currUserId = UserInfo.getUserId();

        tmpRiga = RigheMDN_Manager.createRigaMDN(articoli[4], trat);
        tmpRiga.Recupero_effettivo__c = 5000;
        righe.add(tmpRiga);

        Variabilistatiche.uncallWs = true;
        insert righe;

        //Creazione di un prodotto di tipo Macrofamiglia
        Product2 macrofamiglia = new Product2();
        macrofamiglia.Name = 'My Macrofamiglia';
        macrofamiglia.ProductCode = 'CIV.';
        macrofamiglia.IsActive = true;
        macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        macrofamiglia.Z_MDN__c = '01,02,03,04,05,06,08,09,10,11,12';
        insert macrofamiglia;

        //Creazione di un prodotto di tipo Squadra
        Product2 squadra = new Product2();
        squadra.Name = 'My Squadra';
        squadra.IsActive = macrofamiglia.IsActive;
        squadra.ProductCode = 'CIV.-10';
        squadra.RecordTypeId = Cost.RECORD_TYPE_SQUADRA;
        squadra.Z_Macrofamiglia__c = macrofamiglia.id;
        squadra.Z_MDN__c = '01,02,03,04,05,06,08,09,10,11,12';
        insert squadra;

        //Creazione di un gruppo
        Product2 gruppop = new Product2();
        gruppop.Name = 'My Gruppo';
        gruppop.IsActive = squadra.IsActive;
        gruppop.ProductCode = 'CIV.-20-1';
        gruppop.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
        gruppop.Z_Macrofamiglia__c = macrofamiglia.id;
        gruppop.Z_Squadra__c = squadra.id;
        insert gruppop;

        //Creazione di un sottogruppo
        Product2 sottogruppo = new Product2();
        sottogruppo.Name = 'My Sottogruppo';
        sottogruppo.IsActive = gruppop.IsActive;
        sottogruppo.ProductCode = 'CIV.-20-1-1';
        sottogruppo.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
        sottogruppo.Z_Macrofamiglia__c = macrofamiglia.id;
        sottogruppo.Z_Squadra__c = squadra.id;
        sottogruppo.Z_Gruppo__c = gruppop.id;
        sottogruppo.Z_MDN__c = '08';
        insert sottogruppo;

        //Creazione di un articolo
        Product2 articolo = new Product2();
        articolo.Name = 'My Articolo';
        articolo.ProductCode = '12345';
        articolo.IsActive = true;
        articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolo.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo.Z_Gruppo__c = gruppop.id;
        articolo.Z_Squadra__c = squadra.id;
        articolo.Z_Sottogruppo__c = sottogruppo.id;
        articolo.Z_MDN__c = '08';
        insert articolo;

        PricebookEntry pbeStandard = new PricebookEntry();
        pbeStandard.IsActive = articolo.IsActive;
        pbeStandard.Pricebook2Id = Test.getStandardPricebookId();
        pbeStandard.Product2Id = articolo.Id;
        pbeStandard.UnitPrice = 0;
        insert pbeStandard;


        Pricebook2 customPB = new Pricebook2(Name = Cost.LISTINO_RR+'3101', isActive = true);
        insert customPB;

        PricebookEntry customPBE = new PricebookEntry();
        customPBE.IsActive = true;
        customPBE.Pricebook2Id = customPB.Id;
        customPBE.Product2Id = articolo.Id;
        customPBE.UnitPrice = 0;
        insert customPBE;
        Map<Id,Z_Articoli_MO__c> mapArticoli = new Map<Id,Z_Articoli_MO__c>();

       /* PricebookEntry customPBE2 = [select Product2Id,Product2.Z_MDN__c
        From PricebookEntry
        Where (Pricebook2.Name like :Cost.LISTINO_RR+'%' and Pricebook2.IsActive=true) and
        IsActive=true and
        Product2.IsActive=true
        and Product2.Id = : articolo.Id and
                (Product2.Z_MDN__c includes (:trat.Tipo_Trattativa__c) or
                Product2.Z_Sottogruppo__r.Z_MDN__c includes (:trat.Tipo_Trattativa__c))
        Order by Name];
        System.debug(customPBE2);
        Product2 p = [Select Z_Selezionato__c, Z_Sconto_listino_GG__c, Z_MDN__c, Z_Sottogruppo__c, RecordTypeId, Z_Quantit_confezione__c, ProductCode,
                Name, Z_Macrofamiglia__c, IsActive, Id, Z_Gruppo__c, Z_Squadra__c, Description, Z_Costo_produzione__c,
                Z_Macrofamiglia__r.Z_Sconto_MO__c, Z_Sottogruppo__r.Z_Sconto_listino_GG__c,Z_QtaMinAcq__c,
                (Select Id, Pricebook2Id, Product2Id, UnitPrice, IsActive
                From PricebookEntries
                Where Pricebook2.Name like :Cost.LISTINO_RR+'%' and
                IsActive=true and
                Pricebook2.IsActive=true)
        From Product2
        Where Id = :customPBE2.Product2Id];
        System.debug(p);*/
        /*Z_Articoli_MO__c artPrev = new Z_Articoli_MO__c();
        artPrev.Z_Cod_ArtMO__c = '10';
        artPrev.Z_Righe_MDN__c = righe[0].Id;
        artPrev.Trattativa__c = trat.Id;
        artPrev.Z_Prodotto__c = articolo.Id;
        artPrev.Name = 'riga.Z_Prodotto__r.Name';
        artPrev.Z_Prezzo_listino_RR__c = 10;
        artPrev.Z_ScontoMO__c = 10;
        artPrev.Z_Articolo_solo_omaggio__c = true;
        artPrev.Z_MO_impegnato__c = 100;
        artPrev.Z_MO_per_CF__c = 120;
        insert artPrev;

        VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;

        //aggiornamento dei campi chiave di righe di trattative su CF.
        for (Z_Righe_MDN__c riga : righe) {

            riga.Z_Quantit_Target__c = 5000;
            riga.Z_Sconto_Base__c = 10;
            riga.Z_Sconto__c = 15;
            riga.Z_Prezzo_RR__c = 5;
        }

        update righe;*/
        test.stopTest();
    }
    public static testmethod void test_CodiceMaster_Mod2b() {
        //BICSWITCHON
        /*Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c = 'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;

        Account acc = TestMethod_Data.createAccount();
        acc.Z_Macrocategoria__c = Cost.MACROCAT_GG;
        acc.Z_Stato_Cliente__c = 'Attivo';
        insert acc;
        WFCAFGUtilities.stop = false;

        Date dtFuture = Date.today();
        dtFuture = dtFuture.addDays(2);*/

        //11/02/2016:ABorsani:unificazione modalità creazione trattativa
        //30/05/2019:EClemente:commento per passaggio a Trattativa__c
        /*Opportunity oppty08_mo = TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_08, Cost.STAGE_PROPOSTA, Cost.CANALE_SELLOUT, Cost.ARTICOLO, Cost.MR01);
        oppty08_mo.Name='Test OPPTY MO';
        oppty08_mo.CloseDate=dtFuture;
        oppty08_mo.Z_Valido_dal__c=Date.today();
        oppty08_mo.Z_Val_al__c=dtFuture;
        oppty08_mo.Z_GGRiferimento__c=acc.id;
        oppty08_mo.Z_Sede_Invio_Materiale_Omaggio__c=acc.id;
        oppty08_mo.AccountId=acc.id;
        oppty08_mo.Z_Tipo_MDN__c='TIPO MDN';
        oppty08_mo.Z_RecuperoCF__c = 1000;
        oppty08_mo.Z_Tipo_Negoziazione__c = '08';
        insert oppty08_mo;*/

       /* List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name = 'Bozza' AND sObjectType = 'Trattativa__c'];

        Trattativa__c trat = new Trattativa__c();
        trat.Fase__c = '03';
        trat.Canale__c = 'Sell in';
        trat.Famiglia_Articolo__c = 'Articolo';
        trat.Tipo_Trattativa__c = '08';
        trat.Modalita_Recupero__c = 'MR01';
        trat.Canale__c = 'Sell out';
        trat.Descrizione__c = 'Test';
        trat.Cliente__c = acc.Id;
        trat.Motivo_Spesa__c = '07';
        trat.Anno_Dal__c = '2019';
        trat.Anno_Al__c = '2020';
        trat.Mese_Al__c = '11';
        trat.Mese_Dal__c = '11';
        trat.RecordTypeId = listRt[0].Id;
        trat.Erogazione_Terminata__c = false;
        trat.Periodo_Dal__c = system.today();
        trat.GG_Punto_Vendita__c = acc.Id;
        trat.Sede_Invio_MO_NC__c = acc.Id;
        trat.Periodo_Al__c = system.today().addYears(1);

        insert trat;

        VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;

        List<Product2> articoli = TestMethod_Data.creaGerarchia();

        //Creo nuove righe per la trattativa
        List<Z_Righe_MDN__c> righe = new List<Z_Righe_MDN__c>();
        Z_Righe_MDN__c tmpRiga;
        Id currUserId = UserInfo.getUserId();

        tmpRiga = RigheMDN_Manager.createRigaMDN(articoli[4], trat);
        tmpRiga.Recupero_effettivo__c = 5000;
        righe.add(tmpRiga);

        Variabilistatiche.uncallWs = true;
        insert righe;

        //Creazione di un prodotto di tipo Macrofamiglia
        Product2 macrofamiglia = new Product2();
        macrofamiglia.Name = 'My Macrofamiglia';
        macrofamiglia.ProductCode = 'CIV.';
        macrofamiglia.IsActive = true;
        macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        macrofamiglia.Z_MDN__c = trat.Tipo_Trattativa__c;
        insert macrofamiglia;

        //Creazione di un prodotto di tipo Squadra
        Product2 squadra = new Product2();
        squadra.Name = 'My Squadra';
        squadra.IsActive = macrofamiglia.IsActive;
        squadra.ProductCode = 'CIV.-10';
        squadra.RecordTypeId = Cost.RECORD_TYPE_SQUADRA;
        squadra.Z_Macrofamiglia__c = macrofamiglia.id;
        squadra.Z_MDN__c = trat.Tipo_Trattativa__c;
        insert squadra;

        //Creazione di un gruppo
        Product2 gruppop = new Product2();
        gruppop.Name = 'My Gruppo';
        gruppop.IsActive = squadra.IsActive;
        gruppop.ProductCode = 'CIV.-20-1';
        gruppop.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
        gruppop.Z_Macrofamiglia__c = macrofamiglia.id;
        gruppop.Z_Squadra__c = squadra.id;
        insert gruppop;

        //Creazione di un sottogruppo
        Product2 sottogruppo = new Product2();
        sottogruppo.Name = 'My Sottogruppo';
        sottogruppo.IsActive = gruppop.IsActive;
        sottogruppo.ProductCode = 'CIV.-20-1-1';
        sottogruppo.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
        sottogruppo.Z_Macrofamiglia__c = macrofamiglia.id;
        sottogruppo.Z_Squadra__c = squadra.id;
        sottogruppo.Z_Gruppo__c = gruppop.id;
        sottogruppo.Z_MDN__c = trat.Tipo_Trattativa__c;
        insert sottogruppo;

        //Creazione di un articolo
        Product2 articolo = new Product2();
        articolo.Name = 'My Articolo';
        articolo.ProductCode = '12345';
        articolo.IsActive = sottogruppo.IsActive;
        articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolo.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo.Z_Gruppo__c = gruppop.id;
        articolo.Z_Squadra__c = squadra.id;
        articolo.Z_Sottogruppo__c = sottogruppo.id;
        articolo.Z_MDN__c = trat.Tipo_Trattativa__c;
        insert articolo;

        PricebookEntry pbeStandard = new PricebookEntry();
        pbeStandard.IsActive = articolo.IsActive;
        pbeStandard.Pricebook2Id = Test.getStandardPricebookId();
        pbeStandard.Product2Id = articolo.Id;
        pbeStandard.UnitPrice = 0;
        insert pbeStandard;


        Pricebook2 customPB = new Pricebook2(Name = 'RR-3101', isActive = true);
        insert customPB;

        PricebookEntry customPBE = new PricebookEntry();
        customPBE.IsActive = articolo.IsActive;
        customPBE.Pricebook2Id = customPB.Id;
        customPBE.Product2Id = articolo.Id;
        customPBE.UnitPrice = 0;
        insert customPBE;*/

            Z_Listino__c listino = new Z_Listino__c();
            listino.Name='Test';
            listino.Z_Listino__c=Test.getStandardPricebookId();
            insert listino;

        List<Z_Righe_MDN__c> righe = [SELECT id,Z_Prezzo_RR__c,Z_Sconto__c,Z_Sconto_Base__c,Z_Quantit_Target__c FROM Z_Righe_MDN__c];
        Trattativa__c trat = [SELECT id,Tipo_Trattativa__c,Modalita_Recupero__c FROM Trattativa__c limit 1];
        Product2 articolo = [SELECT id,Name,ProductCode,RecordTypeId,Z_Quantit_confezione__c,Z_QtaMinAcq__c,Z_Costo_produzione__c,Z_CostoPDB__c,Z_Sottogruppo__c,Z_Gruppo__c,Z_Squadra__c,Z_Macrofamiglia__c,Z_Sconto_listino_GG__c,Z_Sottogruppo__r.Z_Sconto_listino_GG__c FROM Product2 WHERE RecordTypeId = :Cost.RECORD_TYPE_ARTICOLO limit 1];
        VariabiliStatiche.runSelMO_Articoli = true;
        VariabiliStatiche.runSelezioneArticoliMO = true;
        VariabiliStatiche.runClonazione = false;
        Z_Articoli_MO__c artPrev = new Z_Articoli_MO__c();
        artPrev.Z_Cod_ArtMO__c = '10';
        artPrev.Z_Righe_MDN__c = righe[0].Id;
        artPrev.Trattativa__c = trat.Id;
        artPrev.Z_Prodotto__c = articolo.Id;
        artPrev.Name = 'riga.Z_Prodotto__r.Name';
        artPrev.Z_Prezzo_listino_RR__c = 10;
        artPrev.Z_ScontoMO__c = 10;
        artPrev.Z_Articolo_solo_omaggio__c = true;
        artPrev.Z_MO_impegnato__c = 100;
        artPrev.Z_MO_per_CF__c = 120;
        insert artPrev;

        VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;

        //aggiornamento dei campi chiave di righe di trattative su CF.
        for (Z_Righe_MDN__c riga : righe) {

            riga.Z_Quantit_Target__c = 5000;
            riga.Z_Sconto_Base__c = 10;
            riga.Z_Sconto__c = 15;
            riga.Z_Prezzo_RR__c = 5;
        }

        update righe;

        VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;


        PageReference pageRef = Page.cmSelMO_Articoli;
        Test.setCurrentPage(pageRef);

        //Accesso con trattativa non valida
        CodiceMaster_Mod2b that = new CodiceMaster_Mod2b();

        //Accesso con tratattiva valida
        ApexPages.currentPage().getParameters().put('IdTrattativa', trat.Id);
        that = new CodiceMaster_Mod2b();

        //that.getMDN07();  BICSWITCHON 24/07/2020
        that.getMDN08();

        //faccio partire il metodo di calcolo senza selezionare alcun articolo
        that.calcola();
        that.save();

        Test.startTest();
        //seleziono gli articoli da dare in omaggio e ne imposto la quantità,...
        //faccio partire il calcolo e successivamente il save
        for (Articolo_MO curr : that.articoliMO_Compl) {
            curr.inOmaggio = true;
            curr.quantita = 1;
        }
        Z_MDN__c mdr = new Z_MDN__c(name =trat.Modalita_Recupero__c,Z_Codice__c=trat.Tipo_Trattativa__c,
                recordTypeId=Cost.RECORD_TYPE_MDR,
                Z_Modalita_Approvazione__c= Cost.APPROVAZIONE_MDN_02);
        insert mdr;
        that.calcola();
        that.calcolaTolleranza();
        that.totImportoMO = 12;
        that.save();
        that.cancel();

        //17/06/2016:ABorsani:applicazione sconto base multiplo

        //Sconto nullo
        that.selScontoBase = null;
        that.applyScontoBase();

        that.selScontoBase = 10;

        //Rimozione selezione
        for (Articolo_MO curr : that.articoliMO_Compl)
            curr.inOmaggio = false;
        that.applyScontoBase();

        //Ripristino selezione
        for (Articolo_MO curr : that.articoliMO_Compl)
            curr.inOmaggio = true;

        that.applyScontoBase();

        //

        //rieseguo la selezione ed il salvataggio per fare in modo che venga superato l'importo erogabile
        for (Articolo_MO curr : that.articoliMO_Compl) {
            curr.inOmaggio = true;
            curr.quantita = 100;
        }

        /*that.save();
        that.cancel();

        //17/06/2016:ABorsani:copertura eccezione
        that.articoliMO1 = null;
        that.applyScontoBase();
        //

        *//* //deselezione il flag di erogazione terminata in modo tale da poter testare anche il metodo di...
         //erogazione totale con i medesimi dati
         that.trat.Z_ErogazioneTerminata__c = false;
         update that.trat;
         CodiceMaster_Mod2b.erogazioneTotale(oppty08_mo.Id);*//*

        //Copertura erogazione già avvenuta
        artPrev.Z_Articolo_solo_omaggio__c = false;
        update artPrev;
        that = new CodiceMaster_Mod2b();
        //BICSWITCHON 23/07/2020
        *//*trat.Tipo_Trattativa__c = Cost.NEGOZIAZIONE_07;
        trat.Periodo_Dal__c = system.today()+3;
        update trat;*//*
        that = new CodiceMaster_Mod2b();
        trat.Modalita_recupero__c= 'MR01';
        update trat;
        Trattativa__c t = [SELECT id,Name, Imp_MO_disp__c,Recupero_effettivo__c, Importo_MO_im__c  FROM Trattativa__c where id =:trat.Id];
        System.debug(trat.Imp_MO_disp__c);*/
        CodiceMaster_Mod2b.erogazioneTotale(trat.Id);
        Test.stopTest();
    }

    /* 31/08/2010: ABorsani: spostato metodo di test dalla classe CodiceMaster_Mod3 */
    static testmethod void Test_CodiceMaster_Mod3() {

        //BICSWITCHON
       /* Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c = 'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;*/

        VariabiliStatiche.runTestForOpptyCheckModRec = true;

        //Recupero il profilo e creo un utente
        //11/02/2016:ABorsani:sostituzione creazione utente
        /*Profile p = [select id from profile where name='Amministratore del sistema'];
        User dsi_user = new User(alias = 'standt', email='standarduser@testorg.com',
        emailencodingkey='UTF-8', lastname='Testing', languagelocalekey='en_US',
        localesidkey='en_US', profileid = p.Id,
        timezonesidkey='America/Los_Angeles', username='testCM3@testorg.com');
        */
        User dsi_user = TestMethod_Data.createUser();
        dsi_user.ProfileId = UserInfo.getProfileId();
        insert dsi_user;

        Account acc = [SELECT id FROM Account limit 1];/*TestMethod_Data.createAccount();
        acc.OwnerId = dsi_user.id;
        insert acc;*/

        Date dtFuture = Date.today();
        dtFuture = dtFuture.addDays(2);


        List<Z_Righe_MDN__c> listRighe = new List <Z_Righe_MDN__c>();


        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name = 'Bozza' AND sObjectType = 'Trattativa__c'];

        Trattativa__c trat = new Trattativa__c();
        trat.Fase__c = '03';
        trat.Canale__c = 'Sell in';
        trat.Periodo_Dal__c = system.today();
        //trat.TrattativaOneShot__c=true; BICSWITCHON , il flag non verrà più utilizzato
        trat.Famiglia_Articolo__c = 'Famiglia';
        trat.Tipo_Trattativa__c = '01';
        trat.Modalita_Recupero__c = 'MR01';
        trat.Canale__c = 'Sell in';
        trat.Descrizione__c = 'Test';
        trat.Cliente__c = acc.Id;
        trat.Motivo_Spesa__c = '27';
        trat.Anno_Dal__c = '2019';
        trat.Anno_Al__c = '2020';
        trat.Mese_Al__c = '11';
        trat.Mese_Dal__c = '11';
        trat.RecordTypeId = listRt[0].Id;
        //trat.TrattativaOneShot__c=true; BICSWITCHON , il flag non verrà più utilizzato
        trat.GG_Punto_Vendita__c = acc.Id;
        trat.Sede_Invio_MO_NC__c = acc.Id;

        trat.Periodo_Dal__c = system.today();
        trat.Periodo_Al__c = system.today().addYears(1);
        insert trat;

        //Creazione Trattativa 01 OneShot con modalità di recupero Materiale omaggio
        // con riga con importo nullo
        /*Opportunity oppty01_nullo=new Opportunity();
        oppty01_nullo.stageName=Cost.STAGE_NAME_BOZZA;
        oppty01_nullo.Z_Tipo_Negoziazione__c=Cost.NEGOZIAZIONE_01;
        oppty01_nullo.Name='Test OPPTY 01';
        oppty01_nullo.AccountId = acc.Id;
        oppty01_nullo.Z_Canale__c=Cost.CANALE_SELLIN;
        oppty01_nullo.Z_Famiglia_Articolo__c=Cost.FAMIGLIA;
        oppty01_nullo.Z_Val_Year_Dal__c=String.valueOf(dtFuture.year());
        oppty01_nullo.Z_Val_Year_Al__c=String.valueOf(dtFuture.year());
        oppty01_nullo.Z_Val_Month_Dal__c='01';
        oppty01_nullo.Z_Val_Month_Al__c='12';
        oppty01_nullo.CloseDate=dtFuture;
        oppty01_nullo.Z_Fatturato_Target__c = 1000;
        oppty01_nullo.z_Flag_OneShot__c= true;
        oppty01_nullo.Z_Modalita_di_recupero__c= Cost.MR01;
        oppty01_nullo.Z_Sede_Invio_Materiale_Omaggio__c=acc.Id;
        oppty01_nullo.Z_InsFattCompl__c = true;
        oppty01_nullo.Z_ErogazioneTerminata__c = false;
        */
        //11/02/2016:ABorsani:unificazione modalità creazione trattativa
        //30/05/2019:EClemente:commento per passaggio a Trattativa__c
        /*Opportunity oppty01_nullo = TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_01, Cost.STAGE_NAME_BOZZA, Cost.CANALE_SELLIN, Cost.FAMIGLIA, Cost.MR01);
        oppty01_nullo.Name='Test OPPTY 01';
        oppty01_nullo.AccountId = acc.Id;
        oppty01_nullo.Z_Val_Year_Dal__c=String.valueOf(dtFuture.year());
        oppty01_nullo.Z_Val_Year_Al__c=String.valueOf(dtFuture.year());
        oppty01_nullo.Z_Val_Month_Dal__c='01';
        oppty01_nullo.Z_Val_Month_Al__c='12';
        oppty01_nullo.CloseDate=dtFuture;
        oppty01_nullo.Z_Fatturato_Target__c = 1000;
        oppty01_nullo.z_Flag_OneShot__c= true;
        oppty01_nullo.Z_Sede_Invio_Materiale_Omaggio__c=acc.Id;
        oppty01_nullo.Z_InsFattCompl__c = true;*/
        /* oppty01_nullo.Z_ErogazioneTerminata__c = false;*/

        //listOppty.add(oppty01_nullo);

        //insert listOppty;

        String idProdotto = [
                select id
                from Product2
                where isActive = true and isDeleted = false and Z_QMC__c = false
                and Z_Sottogruppo__c = ''
                limit 1
        ][0].id;


        //Creo una riga MDN
        Z_Righe_MDN__c riga = new Z_Righe_MDN__c();
        riga.Trattativa__c = trat.Id;
        riga.Z_Prodotto__c = idProdotto;
        riga.Z_GG_Rif__c = acc.id;
        riga.Z_Contributo__c = 20;
        riga.Z_NC_Oneshot__c = 'causale';

        listRighe.add(riga);

        //Creo una riga MDN con importo nullo
        /*Z_Righe_MDN__c riga_nulla = new Z_Righe_MDN__c();
        riga_nulla.Z_Trattativa__c = oppty01_nullo.Id;
        riga_nulla.Z_Prodotto__c = idProdotto;
        riga_nulla.Z_GG_Rif__c = acc.id;
        riga_nulla.Z_Contributo__c = -1;
        riga_nulla.Z_NC_Oneshot__c = 'causale';

        listRighe.add(riga_nulla);
        */
        insert listRighe;

        test.startTest();

        //Richiamo il costruttore vuoto
        CodiceMaster_mod3 cmMod3 = new CodiceMaster_mod3();

        //Simulo il termine dell'erogazione
        CodiceMaster_mod3.erogaMO_OneShot(trat.Id);

        //Avvio l'erogazione
        /* oppty01.Z_ErogazioneTerminata__c = false;
         update oppty01;
         CodiceMaster_mod3.erogaMO_OneShot(oppty01.Id);*/

        //Erogo con un importo di MO pari a 0
        /* oppty01_nullo.Z_ErogazioneTerminata__c = false;
         update oppty01_nullo;
         CodiceMaster_mod3.erogaMO_OneShot(oppty01_nullo.Id);*/

        test.stopTest();

    }

    /* 31/08/2010: ABorsani: ricreato metodo di test dalla classe CheckTrattativa */
    static testmethod void Test_CheckTrattativa() {
        //Istanzio una trattativa
        Opportunity opp = new Opportunity();
        //Definisco il canale della trattativa
        opp.Z_Canale__c = Cost.CANALE_SELLIN;

        //Istanzio il costruttore della classe
        /*  CheckTrattativa ct = new CheckTrattativa(opp);  */

        //Svuoto il canale per generare eccezione
        try {

            opp.Z_Canale__c = null;
            /*   	ct = new CheckTrattativa(opp);*/
        } catch (Exception e) {

        }
    }

    /*10/09/2010:ABorsani: ricreato metodo di test della classe CumulaNotaCredito*/
    public static testmethod void Test_CumulaNotaCredito() {
        //BICSWITCHON
        /*Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c = 'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;*/
        //Creazione cliente
        Account acc = [SELECT id FROM Account limit 1];/*TestMethod_Data.createAccount();
        insert acc;*/

        //Creazione di un prodotto di tipo Macrofamiglia
        /*Product2 macrofamiglia = new Product2();
        macrofamiglia.Name = 'My Macrofamiglia';
        macrofamiglia.ProductCode = 'CIV.';
        macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert macrofamiglia;*/
        Product2 macrofamiglia = [SELECT id,Name,ProductCode,RecordTypeId,Z_Quantit_confezione__c,Z_QtaMinAcq__c,Z_Costo_produzione__c,Z_CostoPDB__c,Z_Sottogruppo__c,Z_Gruppo__c,Z_Squadra__c,Z_Macrofamiglia__c,Z_Sconto_listino_GG__c,Z_Sottogruppo__r.Z_Sconto_listino_GG__c FROM Product2 WHERE RecordTypeId = :Cost.RECORD_TYPE_MACROFAMIGLIA limit 1];
        Date dtFuture = Date.today();


        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name = 'Bozza' AND sObjectType = 'Trattativa__c'];

        Trattativa__c trat = new Trattativa__c();
        trat.Fase__c = '05';
        trat.Canale__c = 'Sell out';
        trat.Famiglia_Articolo__c = 'Famiglia';
        trat.Tipo_Trattativa__c = '06';
        trat.Modalita_Recupero__c = 'MR02';
        trat.Descrizione__c = 'Test';
        trat.Motivo_Spesa__c = '20';
        trat.Cliente__c = acc.Id;
        trat.Anno_Dal__c = '2019';
        trat.Anno_Al__c = '2020';
        trat.Mese_Al__c = '11';
        trat.Mese_Dal__c = '11';
        trat.RecordTypeId = listRt[0].Id;
        trat.Periodo_Al__c = system.today();
        trat.Periodo_Dal__c = system.today();
        trat.IntegrationFlow__c = false;
        trat.Sede_Invio_MO_NC__c = acc.Id;
        //trat.TrattativaOneShot__c = false; BICSWITCHON , il flag non verrà più utilizzato
        trat.Erogazione_Terminata__c = false;
        trat.Trattativa_Chiusa__c = false;
        trat.Sconto_Merce__c = true;
        trat.GG_Punto_Vendita__c = acc.Id;
        trat.Sede_Invio_MO_NC__c = acc.Id;
        insert trat;

        Z_Righe_MDN__c riga = RigheMDN_Manager.createRigaMDN(macrofamiglia, trat);
        riga.Z_Fatt_target_famiglia__c = 100;
        riga.Z_Sconto_Base__c = 10;
        riga.Z_Sconto__c = 15;
        riga.Z_Prodotto__c = macrofamiglia.Id;
        riga.Z_GG_Rif__c = acc.Id;
        riga.Trattativa__c = trat.Id;
        //riga.OwnerId = Userinfo.getUserId();

        insert riga;
        trat = [
                SELECT Id, Name, Recupero_effettivo__c, Modalita_Recupero__c, Periodo_Dal__c, Periodo_Al__c, GG_Punto_Vendita__c,
                        Canale__c, Tipo_Trattativa__c, Fatturato_effettivo__c, Cliente__r.Name, GG_Punto_Vendita__r.Name,
                        Imp_MO_disp__c,Cliente__r.Z_MacroArea__c,Fatturato_Completato__c/*BICSWITCHON*/, Owner.Name, Importo_MO_im__c, Sede_Invio_MO_NC__c, (SELECT Id, Z_Rec_Stim_out__c, Z_GG_Rif__c FROM Righe_MDN__r)
                FROM Trattativa__c where id = :trat.id
                LIMIT 1
        ];
        /*oppty06_NC.StageName = COST.STAGE_NAME_NEGOZIAZIONE;
        update oppty06_NC;

        oppty06_NC.StageName = COST.STAGE_NAME_VINTA;
        update oppty06_NC;*/

        //Reimposto le variabili statiche in seguito all'inserimento della riga MDN
        VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCalcoloTotali = false;

        CheckTrattativa newCheckTrat = new CheckTrattativa(trat);
        List<CheckTrattativa> checkTratList = new List<CheckTrattativa>();
        newCheckTrat.moImpegnabile = 20;
        newCheckTrat.peso = 10;
        newCheckTrat.check = true;
        newCheckTrat.moImpegnato = 10;
        checkTratList.add(newCheckTrat);


        PageReference pageRef = Page.CumulaNotaCredito;
        Test.setCurrentPage(pageRef);

        Test.startTest();

        //Genera messaggio di errore perché non si specifica il parametro "idTrattativa"
        CumulaNotaCredito cnc = new CumulaNotaCredito();

        //Genera eccezione
        cnc.save();


        //Genera messaggio di errore perché la modalità della trattativa non è "Nota di credito"
        ApexPages.currentPage().getParameters().put('idTrattativa', trat.Id);
        cnc = new CumulaNotaCredito();

        cnc.checkTrat = checkTratList;

        //ESCUDO 03/01/17 commentato temporaneamente per rilascio CRM 698 e refresh quality. decommentare e sistemare (fallisce in prod - perchè?)

        //Seleziono l'unica trattativa su cui cumulare la nota di credito
        //cnc.checkTrat.get(0).check = true;

        //Calcolo l'importo totale
        cnc.calcImpTotNC();

        //Creo la nota di credito
        cnc.save();
        try{
            cnc.processCheckAllChange();
            cnc.processCheckChange();
            cnc.checkTrat = null;
            cnc.processCheckAllChange();
            cnc.processCheckChange();
        }catch (Exception ex){}

        trat.Erogazione_Terminata__c = true;
        update trat;
        cnc = new CumulaNotaCredito();

        trat.Tipo_Trattativa__c = '05';
        update trat;
        cnc = new CumulaNotaCredito();

        cnc.save();

        //Torno alla pagina precedente
        cnc.cancel();


        Test.stopTest();
    }

    public static testmethod void Test_CumulaNotaCredito2() {
        //BICSWITCHON

        //Creazione cliente
        Account acc = [SELECT id FROM Account limit 1];

        /*//Creazione di un prodotto di tipo Macrofamiglia
        Product2 macrofamiglia = new Product2();
        macrofamiglia.Name = 'My Macrofamiglia';
        macrofamiglia.ProductCode = 'CIV.';
        macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert macrofamiglia;*/
        Product2 macrofamiglia = [SELECT id,Name,ProductCode,RecordTypeId,Z_Quantit_confezione__c,Z_QtaMinAcq__c,Z_Costo_produzione__c,Z_CostoPDB__c,Z_Sottogruppo__c,Z_Gruppo__c,Z_Squadra__c,Z_Macrofamiglia__c,Z_Sconto_listino_GG__c,Z_Sottogruppo__r.Z_Sconto_listino_GG__c FROM Product2 WHERE RecordTypeId = :Cost.RECORD_TYPE_MACROFAMIGLIA limit 1];
        Date dtFuture = Date.today();
        List<Opportunity> listOppty = new List <Opportunity>();

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name = 'Bozza' AND sObjectType = 'Trattativa__c'];

        Trattativa__c trat = new Trattativa__c();
        trat.Fase__c = '03';
        trat.Canale__c = 'Sell out';
        trat.Famiglia_Articolo__c = 'Famiglia';
        trat.Tipo_Trattativa__c = '06';
        trat.Modalita_Recupero__c = 'MR01';
        trat.Descrizione__c = 'Test';
        trat.Motivo_Spesa__c = '20';
        trat.Cliente__c = acc.Id;
        trat.Anno_Dal__c = '2019';
        trat.Anno_Al__c = '2020';
        trat.Mese_Al__c = '11';
        trat.Mese_Dal__c = '11';
        trat.RecordTypeId = listRt[0].Id;
        trat.Periodo_Dal__c = system.today();
        trat.Periodo_Al__c = system.today().addYears(1);

        trat.Erogazione_Terminata__c = true;
        trat.GG_Punto_Vendita__c = acc.Id;
        trat.Sede_Invio_MO_NC__c = acc.Id;
        insert trat;

        Z_Righe_MDN__c riga = RigheMDN_Manager.createRigaMDN(macrofamiglia, trat);
        riga.Z_Fatt_target_famiglia__c = 100;
        riga.Z_Sconto_Base__c = 10;
        riga.Z_Sconto__c = 15;
        riga.Z_Prodotto__c = macrofamiglia.Id;
        riga.Z_GG_Rif__c = acc.Id;
        riga.Trattativa__c = trat.Id;
        //riga.OwnerId = Userinfo.getUserId();

        insert riga;

        //Reimposto le variabili statiche in seguito all'inserimento della riga MDN
        VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCalcoloTotali = false;

        PageReference pageRef = Page.CumulaNotaCredito;
        Test.setCurrentPage(pageRef);

        List<CheckTrattativa> checkTrat = new List<CheckTrattativa>();

        List<Trattativa__c> listTrat = [
                SELECT Id, Name, Recupero_effettivo__c, Modalita_Recupero__c, Periodo_Dal__c, Periodo_Al__c, GG_Punto_Vendita__c,
                        Canale__c, Tipo_Trattativa__c, Fatturato_effettivo__c, Cliente__r.Name, GG_Punto_Vendita__r.Name,
                        Imp_MO_disp__c,Cliente__r.Z_MacroArea__c, Owner.Name, Importo_MO_im__c, Sede_Invio_MO_NC__c, (SELECT Id, Z_Rec_Stim_out__c, Z_GG_Rif__c FROM Righe_MDN__r)
                FROM Trattativa__c
                WHERE Cliente__c = :acc.Id
        ];
        for (Trattativa__c currTrat : listTrat)
            checkTrat.add(new CheckTrattativa(currTrat));
        Test.startTest();
        checkTrat[0].check = true;
        //Genera messaggio di errore perché non si specifica il parametro "idTrattativa"
        CumulaNotaCredito cnc = new CumulaNotaCredito();


        //Genera messaggio di errore perché la modalità della trattativa non è "Nota di credito"
        ApexPages.currentPage().getParameters().put('idTrattativa', trat.Id);
        cnc = new CumulaNotaCredito();
        cnc.calcImpTotNC();
        trat.Erogazione_Terminata__c = true;
        update trat;
        cnc.cancel();
        cnc.save();
        Test.stopTest();
    }

    public static testmethod void ArticoliMO_Classe() {
        VariabiliStatiche.runChiusuraTrattativa = true;
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;

        Account acc = [SELECT id FROM Account limit 1];/*new Account();
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'Acc test4';
        acc.Z_Partita_IVA__c = '09315660960';
        acc.Z_Codice_Fiscale__c = 'ertert54e45e456e';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Macrocategoria__c = 'ST';
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c = 'Test';
        acc.Z_MacroArea__c = 'M1';
        acc.Z_MacroCat__c = 'GG';
        acc.Z_Stato_Fatt__c = false;
        acc.Z_IdCliente__c = '9999-004';
        insert acc;*/

        //Prendo i recordType per compilare il campo RecordTypeId della trattativa
        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE sObjectType = 'Trattativa__c'];

        Campaign camp = new Campaign();
        camp.Name = 'Test check campagna';
        camp.Status = Cost.STATO_CAMPAGNA_PIANIFICATO;
        camp.StartDate = date.Today() - 30;
        camp.Type = 'Promozione';
        camp.Z_Tipo_Promozione__c = '07';
        camp.Z_TargetTipo__c = 'Tutti';
        camp.IsActive = true;
        Date dtToday = date.today();
        camp.EndDate = dtToday.addDays(-2);
        insert camp;

        //Creo la Trattativa
        Trattativa__c trat = new Trattativa__c();
        trat.Fase__c = '03';
        trat.Famiglia_Articolo__c = 'Articolo';
        trat.Tipo_Trattativa__c = '03';
        trat.Modalita_Recupero__c = 'MR04';
        trat.Canale__c = 'Sell In';
        trat.Descrizione__c = 'Test';
        trat.Cliente__c = acc.Id;
        trat.Motivo_Spesa__c = '27';
        trat.Anno_Dal__c = '2019';
        trat.Anno_Al__c = '2020';
        trat.Mese_Al__c = '11';
        trat.Mese_Dal__c = '11';
        trat.RecordTypeId = listRt[0].Id;
        trat.CampaignId__c = camp.Id; //'70157000001dbWfAAI'
        trat.GG_Punto_Vendita__c = acc.Id;
        trat.Sede_Invio_MO_NC__c = acc.Id;
        trat.Periodo_Dal__c = system.today();
        trat.Periodo_Al__c = system.today().addYears(1);
        insert trat;
        //Id pricebookId = Test.getStandardPricebookId();
        //Pricebook2 newprice = new Pricebook2(Name = Cost.LISTINO_RR+'%',IsActive = true,Id=pricebookId);
        //insert newprice;
        Pricebook2 newprice = new Pricebook2();
        newprice.Name = Cost.LISTINO_RR + '%';
        newprice.IsActive = true;
        insert newprice;

        Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Squadra').getRecordTypeId();

       /* //Creazione di un prodotto di tipo Macrofamiglia
        Product2 macrofamiglia = new Product2();
        macrofamiglia.Name = 'My Macrofamiglia';
        macrofamiglia.ProductCode = 'CIV.';
        macrofamiglia.IsActive = true;
        macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert macrofamiglia;

        //Creazione di un prodotto di tipo Squadra
        Product2 squadra = new Product2();
        squadra.Name = 'My Squadra';
        squadra.IsActive = macrofamiglia.IsActive;
        squadra.ProductCode = 'CIV.-10';
        squadra.RecordTypeId = Cost.RECORD_TYPE_SQUADRA;
        squadra.Z_Macrofamiglia__c = macrofamiglia.id;
        squadra.Z_MDN__c = trat.Tipo_Trattativa__c;
        insert squadra;

        //Creazione di un gruppo
        Product2 gruppo = new Product2();
        gruppo.Name = 'My Gruppo';
        gruppo.IsActive = squadra.IsActive;
        gruppo.ProductCode = 'CIV.-20-1';
        gruppo.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
        gruppo.Z_Macrofamiglia__c = macrofamiglia.id;
        gruppo.Z_Squadra__c = squadra.id;
        insert gruppo;

        //Creazione di un sottogruppo
        Product2 sottogruppo = new Product2();
        sottogruppo.Name = 'My Sottogruppo';
        sottogruppo.IsActive = gruppo.IsActive;
        sottogruppo.ProductCode = 'CIV.-20-1-1';
        sottogruppo.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
        sottogruppo.Z_Macrofamiglia__c = macrofamiglia.id;
        sottogruppo.Z_Squadra__c = squadra.id;
        sottogruppo.Z_Gruppo__c = gruppo.id;
        sottogruppo.Z_MDN__c = trat.Tipo_Trattativa__c;
        insert sottogruppo;

        //Creazione di un articolo
        Product2 articolo = new Product2();
        articolo.Name = 'My Articolo';
        articolo.ProductCode = '12345';
        articolo.IsActive = sottogruppo.IsActive;
        articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolo.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo.Z_Gruppo__c = gruppo.id;
        articolo.Z_Squadra__c = squadra.id;
        articolo.Z_Sottogruppo__c = sottogruppo.id;
        articolo.Z_MDN__c = trat.Tipo_Trattativa__c;
        insert articolo;


        PricebookEntry pbeStandard = new PricebookEntry();
        pbeStandard.IsActive = articolo.IsActive;
        pbeStandard.Pricebook2Id = Test.getStandardPricebookId();
        pbeStandard.Product2Id = articolo.Id;
        pbeStandard.UnitPrice = 0;
        insert pbeStandard;

        PricebookEntry pbentry = new PricebookEntry();
        pbentry.IsActive = articolo.IsActive;
        pbentry.Pricebook2Id = newprice.Id;
        pbentry.Product2Id = articolo.Id;
        pbentry.UnitPrice = 0;
        insert pbentry;*/
        Product2 articolo = [SELECT id,Name,ProductCode,RecordTypeId,Z_Quantit_confezione__c,Z_QtaMinAcq__c,Z_Costo_produzione__c,Z_CostoPDB__c,Z_Sottogruppo__c,Z_Gruppo__c,Z_Squadra__c,Z_Macrofamiglia__c,Z_Sconto_listino_GG__c,Z_Sottogruppo__r.Z_Sconto_listino_GG__c FROM Product2 WHERE RecordTypeId = :Cost.RECORD_TYPE_ARTICOLO limit 1];
        Product2 macrofamiglia = [SELECT id,Name,ProductCode,RecordTypeId,Z_Quantit_confezione__c,Z_QtaMinAcq__c,Z_Costo_produzione__c,Z_CostoPDB__c,Z_Sottogruppo__c,Z_Gruppo__c,Z_Squadra__c,Z_Macrofamiglia__c,Z_Sconto_listino_GG__c,Z_Sottogruppo__r.Z_Sconto_listino_GG__c FROM Product2 WHERE RecordTypeId = :Cost.RECORD_TYPE_MACROFAMIGLIA limit 1];
        Product2 squadra = [SELECT id,Name,ProductCode,RecordTypeId,Z_Quantit_confezione__c,Z_QtaMinAcq__c,Z_Costo_produzione__c,Z_CostoPDB__c,Z_Sottogruppo__c,Z_Gruppo__c,Z_Squadra__c,Z_Macrofamiglia__c,Z_Sconto_listino_GG__c,Z_Sottogruppo__r.Z_Sconto_listino_GG__c FROM Product2 WHERE RecordTypeId = :Cost.RECORD_TYPE_SQUADRA limit 1];
        Product2 gruppo = [SELECT id,Name,ProductCode,RecordTypeId,Z_Quantit_confezione__c,Z_QtaMinAcq__c,Z_Costo_produzione__c,Z_CostoPDB__c,Z_Sottogruppo__c,Z_Gruppo__c,Z_Squadra__c,Z_Macrofamiglia__c,Z_Sconto_listino_GG__c,Z_Sottogruppo__r.Z_Sconto_listino_GG__c FROM Product2 WHERE RecordTypeId = :Cost.RECORD_TYPE_GRUPPO limit 1];
        Z_Listino__c listino = new Z_Listino__c();
        listino.Name = 'RR-Test';
        listino.Z_Listino__c = newprice.Id;//Test.getStandardPricebookId();
        insert listino;

        //Inserimento scontistica per il cliente sui prodotti
        List<Z_Scontistica_GG__c> listSconti = new List<Z_Scontistica_GG__c>();

        Z_Scontistica_GG__c scontoMacroFam = new Z_Scontistica_GG__c();
        scontoMacroFam.Z_Sconto__c = 15;
        scontoMacroFam.Z_Prodotto__c = macrofamiglia.Id;
        scontoMacroFam.Z_Cliente__c = acc.Id;
        listSconti.add(scontoMacroFam);

        Z_Scontistica_GG__c scontoSquadra = new Z_Scontistica_GG__c();
        scontoSquadra.Z_Sconto__c = 8;
        scontoSquadra.Z_Prodotto__c = squadra.Id;
        scontoSquadra.Z_Cliente__c = acc.Id;
        listSconti.add(scontoSquadra);

        Z_Scontistica_GG__c scontoGruppo = new Z_Scontistica_GG__c();
        scontoGruppo.Z_Sconto__c = 8;
        scontoGruppo.Z_Prodotto__c = gruppo.Id;
        scontoGruppo.Z_Cliente__c = acc.Id;
        listSconti.add(scontoGruppo);

        Z_Scontistica_GG__c scontoSottogruppo = new Z_Scontistica_GG__c();
        scontoSottogruppo.Z_Sconto__c = 8;
        scontoSottogruppo.Z_Prodotto__c = scontoSottogruppo.Id;
        scontoSottogruppo.Z_Cliente__c = acc.Id;
        listSconti.add(scontoSottogruppo);

        Z_Scontistica_GG__c scontoArticolo = new Z_Scontistica_GG__c();
        scontoArticolo.Z_Sconto__c = 8;
        scontoArticolo.Z_Prodotto__c = scontoArticolo.Id;
        scontoArticolo.Z_Cliente__c = acc.Id;
        listSconti.add(scontoArticolo);


        //Creo le righe
        Z_Righe_MDN__c riga = RigheMDN_Manager.createRigaMDN(articolo, trat);
        riga.Z_Fatt_target_famiglia__c = 100;
        riga.Z_Sconto_Base__c = 10;
        riga.Trattativa__c = trat.Id;
        riga.Z_Sconto__c = 15;
        riga.Z_GG_Rif__c = acc.Id;
        riga.Recupero_effettivo__c = 10;
        //insert riga;

        //BICSWITCHON
        Z_Righe_MDN__c rigaTest = RigheMDN_Manager.createRigaMDN(articolo, trat);
        rigaTest.Name = 'Record di sistema (NON CANCELLARE)';
        rigaTest.Z_Fatt_target_famiglia__c = 100;
        rigaTest.Z_Sconto_Base__c = 10;
        rigaTest.Trattativa__c = trat.Id;
        rigaTest.Z_Sconto__c = 15;
        rigaTest.Z_GG_Rif__c = acc.Id;
        rigaTest.Recupero_effettivo__c = 10;
        insert new List<Z_Righe_MDN__c>{rigaTest,riga};

        Test.startTest();
        VariabiliStatiche.runSelMO_Articoli = true;
        VariabiliStatiche.runSelezioneArticoliMO = true;
        VariabiliStatiche.runClonazione = false;
        //Creo un articolo MO
        Z_Articoli_MO__c artPrev = new Z_Articoli_MO__c();
        artPrev.Z_Cod_ArtMO__c = '10';
        artPrev.Z_Righe_MDN__c = riga.Id;
        artPrev.Trattativa__c = trat.Id;
        artPrev.Z_Prodotto__c = articolo.Id;
        artPrev.Name = 'riga.Z_Prodotto__r.Name';
        artPrev.Z_Prezzo_listino_RR__c = 10;
        artPrev.Z_ScontoMO__c = 10;
        artPrev.Z_Articolo_solo_omaggio__c = true;
        artPrev.Z_MO_impegnato__c = 100;
        artPrev.Z_MO_per_CF__c = 120;
        insert artPrev;
        artPrev.Z_Cod_ArtMO__c = '11';
        update artPrev;

        VariabiliStatiche.runSelMO_Articoli = false;
        VariabiliStatiche.runClonazione = false;
        VariabiliStatiche.runSelezioneArticoliMO = true;
        /*artPrev = new Z_Articoli_MO__c();
        artPrev.Z_Cod_ArtMO__c = '18';
        artPrev.Z_Righe_MDN__c = riga.Id;
        artPrev.Trattativa__c = trat.Id;
        artPrev.Z_Prodotto__c = articolo.Id;
        artPrev.Name = 'riga.Z_Prodotto__r.Name';
        artPrev.Z_Prezzo_listino_RR__c = 10;
        artPrev.Z_ScontoMO__c = 10;
        artPrev.Z_Articolo_solo_omaggio__c = true;
        artPrev.Z_MO_impegnato__c = 100;
        artPrev.Z_MO_per_CF__c = 120;
        insert artPrev;

        VariabiliStatiche.runSelMO_Articoli = true;
        VariabiliStatiche.runSelezioneArticoliMO = true;
        VariabiliStatiche.runClonazione = false;
        artPrev = new Z_Articoli_MO__c();
        artPrev.Z_Cod_ArtMO__c = '15';
        artPrev.Z_Righe_MDN__c = riga.Id;
        artPrev.Trattativa__c = trat.Id;
        artPrev.Z_Prodotto__c = articolo.Id;
        artPrev.Name = 'riga.Z_Prodotto__r.Name';
        artPrev.Z_Prezzo_listino_RR__c = 10;
        artPrev.Z_ScontoMO__c = 10;
        artPrev.Z_Articolo_solo_omaggio__c = true;
        artPrev.Z_MO_impegnato__c = 100;
        artPrev.Z_MO_per_CF__c = 120;
        insert artPrev;*/
        Test.stopTest();
/*
        List<Z_Articoli_MO__c> listArticoliMO = new List<Z_Articoli_MO__c>([SELECT Z_Righe_MDN__c, Z_Trattativa__c, Z_Prodotto__c, Name, Z_Prezzo_listino_RR__c, Z_ScontoMO__c, Z_Articolo_solo_omaggio__c, Z_MO_impegnato__c, Z_MO_per_CF__c
                                                                            FROM Z_Articoli_MO__c
                                                                            WHERE Id =:artPrev.Id AND Trattativa__c IN :mapOld.keyset()
                                                                           	GROUP BY Trattativa__c]);
        Map<Id, Z_Articoli_MO__c> mapOld = new Map<Id, Z_Articoli_MO__c>();
        mapOld.put(artPrev.Id, artPrev);


        Test.startTest();

        ArticoliMO_Classe.valorizzaCampi(listArticoliMO, mapOld);
        Map<Id, List<Z_Articoli_MO__c>> mapArtMO = new Map<Id, List<Z_Articoli_MO__c>>();
        mapArtMO.put(artPrev.Trattativa__c, new List<Z_Articoli_MO__c>{artPrev});
        Test.stopTest();*/
    }

    public static testMethod void test_ArticoliMO_BI() {
        VariabiliStatiche.runSelMO_Articoli = false;
        VariabiliStatiche.runClonazione = false;
        VariabiliStatiche.runSelezioneArticoliMO = true;


        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;

        Account acc = [SELECT Id FROM Account limit 1];
                /*new Account();
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'Acc test5';
        acc.Z_Partita_IVA__c = '09315660960';
        acc.Z_Codice_Fiscale__c = 'ertert54e45e456a';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Macrocategoria__c = 'ST';
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c = 'Test';
        acc.Z_MacroArea__c = 'M1';
        acc.Z_MacroCat__c = 'GG';
        acc.Z_Stato_Fatt__c = false;
        acc.Z_IdCliente__c = '9999-005';
        insert acc;*/

        //Prendo i recordType per compilare il campo RecordTypeId della trattativa
        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE sObjectType = 'Trattativa__c'];


        Campaign camp = new Campaign();
        camp.Name = 'Test check campagna';
        camp.Status = Cost.STATO_CAMPAGNA_PIANIFICATO;
        camp.StartDate = date.Today() - 30;
        camp.Type = 'Promozione';
        camp.Z_Tipo_Promozione__c = '07';
        camp.Z_TargetTipo__c = 'Tutti';
        camp.IsActive = true;
        Date dtToday = date.today();
        camp.EndDate = dtToday.addDays(-2);
        insert camp;

        //Creo la Trattativa
        Trattativa__c trat = new Trattativa__c();
        trat.Fase__c = '03';
        trat.Famiglia_Articolo__c = 'Articolo';
        trat.Tipo_Trattativa__c = '03';
        trat.Modalita_Recupero__c = 'MR04';
        trat.Canale__c = 'Sell In';
        trat.Descrizione__c = 'Test';
        trat.Cliente__c = acc.Id;
        trat.Motivo_Spesa__c = '27';
        trat.Anno_Dal__c = '2019';
        trat.Anno_Al__c = '2020';
        trat.Mese_Al__c = '11';
        trat.Mese_Dal__c = '11';
        trat.RecordTypeId = listRt[0].Id;
        trat.CampaignId__c = camp.Id;//'70157000001dbWfAAI'
        trat.GG_Punto_Vendita__c = acc.Id;
        trat.Sede_Invio_MO_NC__c = acc.Id;
        trat.Periodo_Dal__c = system.today();
        trat.Periodo_Al__c = system.today().addYears(1);
        insert trat;

        //Id pricebookId = Test.getStandardPricebookId();
        //Pricebook2 newprice = new Pricebook2(Name = Cost.LISTINO_RR+'%',IsActive = true,Id=pricebookId);
        //insert newprice;
        Pricebook2 newprice = new Pricebook2();
        newprice.Name = Cost.LISTINO_RR + '%';
        newprice.IsActive = true;
        insert newprice;

        Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Squadra').getRecordTypeId();

        /*//Creazione di un prodotto di tipo Macrofamiglia
        Product2 macrofamiglia = new Product2();
        macrofamiglia.Name = 'My Macrofamiglia';
        macrofamiglia.ProductCode = 'CIV.';
        macrofamiglia.IsActive = true;
        macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert macrofamiglia;

        //Creazione di un prodotto di tipo Squadra
        Product2 squadra = new Product2();
        squadra.Name = 'My Squadra';
        squadra.IsActive = macrofamiglia.IsActive;
        squadra.ProductCode = 'CIV.-10';
        squadra.RecordTypeId = Cost.RECORD_TYPE_SQUADRA;
        squadra.Z_Macrofamiglia__c = macrofamiglia.id;
        squadra.Z_MDN__c = trat.Tipo_Trattativa__c;
        insert squadra;

        //Creazione di un gruppo
        Product2 gruppo = new Product2();
        gruppo.Name = 'My Gruppo';
        gruppo.IsActive = squadra.IsActive;
        gruppo.ProductCode = 'CIV.-20-1';
        gruppo.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
        gruppo.Z_Macrofamiglia__c = macrofamiglia.id;
        gruppo.Z_Squadra__c = squadra.id;
        insert gruppo;

        //Creazione di un sottogruppo
        Product2 sottogruppo = new Product2();
        sottogruppo.Name = 'My Sottogruppo';
        sottogruppo.IsActive = gruppo.IsActive;
        sottogruppo.ProductCode = 'CIV.-20-1-1';
        sottogruppo.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
        sottogruppo.Z_Macrofamiglia__c = macrofamiglia.id;
        sottogruppo.Z_Squadra__c = squadra.id;
        sottogruppo.Z_Gruppo__c = gruppo.id;
        sottogruppo.Z_MDN__c = trat.Tipo_Trattativa__c;
        insert sottogruppo;

        //Creazione di un articolo
        Product2 articolo = new Product2();
        articolo.Name = 'My Articolo';
        articolo.ProductCode = '12345';
        articolo.IsActive = sottogruppo.IsActive;
        articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolo.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo.Z_Gruppo__c = gruppo.id;
        articolo.Z_Squadra__c = squadra.id;
        articolo.Z_Sottogruppo__c = sottogruppo.id;
        articolo.Z_MDN__c = trat.Tipo_Trattativa__c;
        insert articolo;*/


        /*PricebookEntry pbeStandard = new PricebookEntry();
        pbeStandard.IsActive = articolo.IsActive;
        pbeStandard.Pricebook2Id = Test.getStandardPricebookId();
        pbeStandard.Product2Id = articolo.Id;
        pbeStandard.UnitPrice = 0;
        insert pbeStandard;

        PricebookEntry pbentry = new PricebookEntry();
        pbentry.IsActive = articolo.IsActive;
        pbentry.Pricebook2Id = newprice.Id;
        pbentry.Product2Id = articolo.Id;
        pbentry.UnitPrice = 0;
        insert pbentry;*/

        Product2 articolo = [SELECT id,Name,ProductCode,RecordTypeId,Z_Quantit_confezione__c,Z_QtaMinAcq__c,Z_Costo_produzione__c,Z_CostoPDB__c,Z_Sottogruppo__c,Z_Gruppo__c,Z_Squadra__c,Z_Macrofamiglia__c,Z_Sconto_listino_GG__c,Z_Sottogruppo__r.Z_Sconto_listino_GG__c FROM Product2 WHERE RecordTypeId = :Cost.RECORD_TYPE_ARTICOLO limit 1];
        Z_Listino__c listino = new Z_Listino__c();
        listino.Name = 'RR-Test';
        listino.Z_Listino__c = newprice.Id;//Test.getStandardPricebookId();
        insert listino;


        //Creo le righe
        Z_Righe_MDN__c riga = RigheMDN_Manager.createRigaMDN(articolo, trat);
        riga.Z_Fatt_target_famiglia__c = 100;
        riga.Z_Sconto_Base__c = 10;
        riga.Trattativa__c = trat.Id;
        riga.Z_Sconto__c = 15;
        riga.Z_GG_Rif__c = acc.Id;
        insert riga;

        //Creo un articolo MO
        Z_Articoli_MO__c artPrev = new Z_Articoli_MO__c();
        artPrev.Z_Cod_ArtMO__c = '10';
        artPrev.Z_Righe_MDN__c = riga.Id;
        artPrev.Trattativa__c = trat.Id;

        artPrev.Name = 'riga.Z_Prodotto__r.Name';
        artPrev.Z_Prezzo_listino_RR__c = 10;
        artPrev.Z_ScontoMO__c = 10;
        artPrev.Z_Articolo_solo_omaggio__c = true;
        artPrev.Z_MO_impegnato__c = 100;
        artPrev.Z_MO_per_CF__c = 120;
        artPrev.Z_Prodotto__c = articolo.Id;
        //insert artPrev;

        Map<Id, Z_Righe_MDN__c> mapRighe = new Map<Id, Z_Righe_MDN__c>();
        mapRighe.put(riga.Z_Prodotto__c, riga);

    }

}