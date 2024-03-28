//@isTest(SeeAllData=true)
@isTest
private class Test_Impianti_Contratti_Classi {

    /* ********************************** *
     * Test delle CLASSI degli Impianti   *
     * ********************************** */

    static Z_Modello_UPS__c creaModelloUPS(){

        return new Z_Modello_UPS__c(Z_Codice_Modello_UPS__c='0C');
    }

    //AlbertoF:27.08.2013
    static testMethod void testClassiIMPCON_01() {

        /* Test CLASSE:
         * SearchAssetController (prima parte)
         * Score
         */

        /*
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACCa1 for createImpianto';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '1122334455';
        acc.Z_Codice_Fiscale__c = '1122334455';
        acc.BillingStreet = 'VIA test1';
        insert acc;

        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC1 FIN for createImpianto';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        acc.Z_Partita_IVA__c = '';
        acc.Z_Codice_Fiscale__c = '0011223344';
        acc.BillingStreet = 'VIA test1 Fin';
        insert accFin;

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }
        */

        Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();

        // Recupero la pagina
        PageReference pageRef = Page.searchImpianto;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        SearchAssetController that = new SearchAssetController(new ApexPages.StandardController(new Asset()));

        // *** Eseguo i metodi della classe ***

        // Cerco un impianto
        that.lockedAsset.Z_Tipo_Impianto_Sel__c = 'UM - Ups Metasystem';
        that.searchImpianto = '';
        that.searchNameAccount = '';
        that.searchCliFinale = '';
        that.searchLocaImpianto = '';
        that.searchNomeImpianto = '';
        that.searchPIva = '';
        that.searchCodContratto = '';
        that.searchSerNumber = ''; //lenTipoContratto, lenTipoImpianto
        that.search();

        // Creo un impianto
        that.searchNameAccount = 'XXX';
        that.searchCliFinale = 'YYY';
        that.searchNomeImpianto = 'ZZZ';
        that.searchLocaImpianto = 'Varese';
        that.createNewAsset();

        // Inserisco un Impianto
        that.SaveAndNew();
        that.newImpianto.AccountId = acc.Id;
        that.newImpianto.Z_Cliente_Finale__c = accFin.Id;
        that.Save();

        // Inserisco un Impianto + Contratto sbagliato
        //that.newImpianto.Z_Tipo_Contratto__c = 'MH - Canone MyHome';
        that.newContratto.Z_Serial_Number_UM__c = 'N120C45299';
        that.Save();

        // Inserisco un Impianto + Contratto UM giusto senza SN
        //that.newImpianto.Z_Tipo_Contratto__c = 'UM - Monofase';
        that.newContratto.Z_Codice_Prodotto_Manuale__c = 'QW123RE';
        that.Save();

        Test.stopTest();
/*
        // Inserisco un Impianto + Contratto UM giusto con SN e senza cod Prd
        //that.newImpianto.Z_Tipo_Contratto__c = 'UM - Monofase';
        that.newContratto.Z_Serial_Number_UM__c = 'N120C452991';
        that.newContratto.Z_Codice_Prodotto__c = null;
        that.Save();

        Test.StopTest();

        // Inserisco un Impianto + Contratto non UM ma con Cod Prd
        //that.newImpianto.Z_Tipo_Contratto__c = 'MH - Canone MyHome';
        that.newContratto.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        that.Save();

        // Inserisco un Impianto + n Contratto UM giusti
        //that.newImpianto.Z_Tipo_Contratto__c = 'UM - Monofase;UM - Archimod';
        that.newContratto.Z_Codice_Prodotto_Manuale__c = null;
        that.newContratto.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        that.newContratto.Z_Serial_Number_UM__c = 'N120C452992';
        that.Save();

        // Inserisco un Impianto + Contratto UM giusto
        //that.newImpianto.Z_Tipo_Contratto__c = 'UM - Monofase';
        that.newContratto.Z_Codice_Prodotto_Manuale__c = null;
        that.newContratto.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        that.newContratto.Z_Serial_Number_UM__c = 'N120C452993';
        that.newImpianto.Z_Flag_Stesso_Indirizzo_Proprietario__c = true;
        that.Save();
*/
    }

    static testMethod void testClassiIMPCON_01Bis() {

        /* Test CLASSE:
         * SearchAssetController (prima parte)
         * Score
         */

        Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();

        // Recupero la pagina
        PageReference pageRef = Page.searchImpianto;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        SearchAssetController that = new SearchAssetController(new ApexPages.StandardController(new Asset()));

        // *** Eseguo i metodi della classe ***

       /* // Cerco un impianto
        that.lockedAsset.Z_Tipo_Impianto_Sel__c = 'UM - Ups Metasystem';
        that.searchImpianto = '';
        that.searchNameAccount = '';
        that.searchCliFinale = '';
        that.searchLocaImpianto = '';
        that.searchNomeImpianto = '';
        that.searchPIva = '';
        that.searchCodContratto = '';
        that.searchSerNumber = ''; //lenTipoContratto, lenTipoImpianto
        that.search();

        // Creo un impianto
        that.searchNameAccount = 'XXX';
        that.searchCliFinale = 'YYY';
        that.searchNomeImpianto = 'ZZZ';
        that.searchLocaImpianto = 'Varese';
        that.createNewAsset();

        // Inserisco un Impianto
        that.SaveAndNew();
        that.NewImpianto.AccountId = acc.Id;
        that.NewImpianto.Z_Cliente_Finale__c = accFin.Id;
        that.Save();

        // Inserisco un Impianto + Contratto sbagliato
        //that.newImpianto.Z_Tipo_Contratto__c = 'MH - Canone MyHome';
        that.newContratto.Z_Serial_Number_UM__c = 'N120C45299';
        that.Save();*/

        // Creo un impianto
        that.searchNameAccount = 'XXX';
        that.searchCliFinale = 'YYY';
        that.searchNomeImpianto = 'ZZZ';
        that.searchLocaImpianto = 'Varese';
        that.createNewAsset();

        // Inserisco un Impianto + Contratto UM giusto senza SN
        //that.newImpianto.Z_Tipo_Contratto__c = 'UM - Monofase';
        that.newContratto.Z_Codice_Prodotto_Manuale__c = 'QW123RE';
        that.Save();

        // Inserisco un Impianto + Contratto UM giusto con SN e senza cod Prd
        //that.newImpianto.Z_Tipo_Contratto__c = 'UM - Monofase';
        that.newContratto.Z_Serial_Number_UM__c = 'N120C452991';
        that.newContratto.Z_Codice_Prodotto__c = null;
        that.Save();

        //Test.StopTest();

        // Inserisco un Impianto + Contratto non UM ma con Cod Prd
        //that.newImpianto.Z_Tipo_Contratto__c = 'MH - Canone MyHome';
        that.newContratto.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        that.Save();

        // Inserisco un Impianto + n Contratto UM giusti
        //that.newImpianto.Z_Tipo_Contratto__c = 'UM - Monofase;UM - Archimod';
        that.newContratto.Z_Codice_Prodotto_Manuale__c = null;
        that.newContratto.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        that.newContratto.Z_Serial_Number_UM__c = 'N120C452992';
        that.Save();

        // Inserisco un Impianto + Contratto UM giusto
        //that.newImpianto.Z_Tipo_Contratto__c = 'UM - Monofase';
        that.newContratto.Z_Codice_Prodotto_Manuale__c = null;
        that.newContratto.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        that.newContratto.Z_Serial_Number_UM__c = 'N120C452993';
        that.newImpianto.Z_Flag_Stesso_Indirizzo_Proprietario__c = true;
        that.Save();

        Test.stopTest();

    }

    //Copre casi particolare della classe SearchAssetController
    static testMethod void Test_SearchAssetController(){

        Account acc = [select Id, Z_MacroCat__c, Name, Z_Name_Norm__c, Z_Macrocategoria__c
                        from Account
                        where Name=:accInstName];
        System.debug('$$$ acc '+acc);

        Account accFin = [select Id, Z_MacroCat__c, Name, Z_Name_Norm__c, Z_Macrocategoria__c
                        from Account
                        where Name=:accFinName];
        System.debug('$$$ accFin '+accFin);

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();
        Test.setMock(WebServiceMock.class, new Mock_WebService());
        //Valorizzo il prodotto che il WS mi restituirà
        Mock_WebService.listProdWsSer.add(prd);

        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        SearchAssetController that = new SearchAssetController(new ApexPages.StandardController(new Asset()));

        that.flagCreazioneContratto = true;
        //Imposto il nome del cliente
        that.searchNameAccount = accFin.Name;
        that.searchCliFinale = accFin.Name;
        that.searchSerNumber = '1';
        that.createNewAsset();

        //Sepcifico data di scadenza senza intervallo
        that.newContratto.Z_Data_Scadenza__c = Date.today()+100;
        //Rimuovo la startDate
        that.newContratto.StartDate         = null;

        //la creazione del contratto non avviene per mancanza del nome/startdate/intervallo allert
        that.Check(false);

        that.searchCodContratto = 'my Contr';
        that.createNewAsset();
        that.newContratto.Z_Data_Scadenza__c = null;

        //Valorizzo manualmente i seguenti campi
        Asset tmpImp = that.newImpianto;
        tmpImp.Z_Localita_Impianto__c   = 'city';
        tmpImp.Z_Indirizzo_Impianto__c  = 'ind';
        tmpImp.Z_Provincia_Impianto__c  = 'pr';
        tmpImp.Z_CAP_Impianto__c        = 'cap';
        tmpImp.Z_Nazione_Impianto__c    = 'co';

        //Eccezione inserimento contratto
        that.Check(false);

        //Utente non abilitato alla generazione di impianti
        delete [select Id
                from UserPermission__c];

        //Copertura metodi per utente non abilitato
        that.createNewAsset();
        that.Check(false);

        Test.stopTest();
    }

    static testMethod void testClassiIMPCON_02() {

        /* Test CLASSE:
         * SearchAssetController (seconda parte)
         * Score
         */
        /*
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC2 for createImpianto';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '1111122222';
        acc.Z_Codice_Fiscale__c = '1111122222';
        acc.BillingStreet = 'VIA test2';
        insert acc;

        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC2 FIN for createImpianto';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Macrocategoria__c='CFI';
        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        acc.Z_Partita_IVA__c = '';
        acc.Z_Codice_Fiscale__c = '2222211111';
        acc.BillingStreet = 'VIA test2F';
        insert accFin;

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }
        */

        Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();

        // Recupero la pagina
        PageReference pageRef = Page.searchImpianto;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        SearchAssetController that = new SearchAssetController(new ApexPages.StandardController(new Asset()));

        // *** Eseguo i metodi della classe ***

        // Cerco un impianto
        that.lockedAsset.Z_Tipo_Impianto_Sel__c = '';
        that.searchImpianto = '';
        that.searchNameAccount = '';
        that.searchCliFinale = '';
        that.searchLocaImpianto = '';
        that.searchNomeImpianto = '';
        that.searchPIva = '';
        that.searchCodContratto = '';
        that.searchSerNumber = ''; //lenTipoContratto, lenTipoImpianto

        that.searchNameAccount = 'ACC2 for';
        that.searchCliFinale = 'ACC2 FIN';
        that.startIns();

        that.searchNameAccount = '';
        that.searchCliFinale = '';
        that.search();

        that.lockedAsset.Z_Tipo_Impianto_Sel__c = 'UM - Ups Metasystem';
        that.search();

        // Creo un impianto
        that.searchNameAccount = 'XXX';
        that.searchCliFinale = 'YYY';
        that.searchNomeImpianto = 'ZZZ';
        that.searchLocaImpianto = 'Varese';

        that.createNewAsset();

        Test.stopTest();

    }

    static testMethod void testClassiIMPCON_02b() {

        /* Test CLASSE:
         * SearchAssetController (seconda parte)
         * Score
         */

        Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();

        // Recupero la pagina
        PageReference pageRef = Page.searchImpianto;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        SearchAssetController that = new SearchAssetController(new ApexPages.StandardController(new Asset()));

        that.lockedAsset.Z_Tipo_Impianto_Sel__c = '';
        that.searchImpianto = '';
        that.searchNameAccount = '';
        that.searchCliFinale = '';
        that.searchLocaImpianto = '';
        that.searchNomeImpianto = '';
        that.searchPIva = '';
        that.searchCodContratto = '';
        that.searchSerNumber = ''; //lenTipoContratto, lenTipoImpianto
        that.searchNameAccount = 'ACC2 for';
        that.searchCliFinale = 'ACC2 FIN';
        //insert accFin;
        that.startIns();

        // Inserisco un Impianto + Contratto UM giusto
        //that.newImpianto.Z_Tipo_Contratto__c = 'UM - Monofase';
        that.newContratto.Z_Codice_Prodotto_Manuale__c = null;
        that.newContratto.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        that.newContratto.Z_Serial_Number_UM__c = 'N120C452995';
        that.newImpianto.Z_Flag_Stesso_Indirizzo_Proprietario__c = true;
        that.Save();

        // Campi contratto obbligatori
        that.newContratto.Name = 'CCC';
        that.Save();

        that.newContratto.StartDate = Date.today();
        that.Save();

        Test.stopTest();

        that.newContratto.Z_Data_Scadenza__c = Date.today();
        that.Save();
        that.newContratto.Z_Intervallo_di_Allert__c = '15 giorni';
        that.Save();


        /*
        that.newImpianto.Z_Flag_Installatore_Titolare__c = true;
        that.Save();

        that.newImpianto.Z_Flag_Installatore_Titolare__c = false;
        that.newImpianto.Z_Flag_Titolare_Cliente_Finale__c = true;
        that.Save();

        that.newContratto.Name = 'CCC';
        that.newContratto.StartDate = Date.Today();
        that.newContratto.Z_Data_Scadenza__c = Date.Today();
        that.newContratto.Z_Intervallo_di_Allert__c = '15 giorni';
        that.newImpianto.Z_Flag_Installatore_Titolare__c = false;
        that.newImpianto.Z_Flag_Titolare_Cliente_Finale__c = true;
        acc.Z_Stato_Fatt__c = false;
        update acc;

        that.newImpianto.AccountId = acc.Id;
        that.newImpianto.Z_Localita_Impianto__c = 'LLL';
        that.newImpianto.Z_Indirizzo_Impianto__c = 'III';
        that.newImpianto.Z_Provincia_Impianto__c = 'PPP';
        that.newImpianto.Z_CAP_Impianto__c = 'CCC';
        that.Save();
        */

    }

    static testMethod void testClassiIMPCON_02b_2() {

        /* Test CLASSE:
         * SearchAssetController (seconda parte)
         * Score
         */

        Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();

        // Recupero la pagina
        PageReference pageRef = Page.searchImpianto;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        SearchAssetController that = new SearchAssetController(new ApexPages.StandardController(new Asset()));

        that.lockedAsset.Z_Tipo_Impianto_Sel__c = '';
        that.searchImpianto = '';
        that.searchNameAccount = '';
        that.searchCliFinale = '';
        that.searchLocaImpianto = '';
        that.searchNomeImpianto = '';
        that.searchPIva = '';
        that.searchCodContratto = '';
        that.searchSerNumber = ''; //lenTipoContratto, lenTipoImpianto
        that.searchNameAccount = 'ACC2 for';
        that.searchCliFinale = 'ACC2 FIN';
        //insert accFin;
        that.startIns();

        /*// Inserisco un Impianto + Contratto UM giusto
        //that.newImpianto.Z_Tipo_Contratto__c = 'UM - Monofase';
        that.newContratto.Z_Codice_Prodotto_Manuale__c = null;
        that.newContratto.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        that.newContratto.Z_Serial_Number_UM__c = 'N120C452995';
        that.newImpianto.Z_Flag_Stesso_Indirizzo_Proprietario__c = true;
        that.Save();

        // Campi contratto obbligatori
        that.newContratto.Name = 'CCC';
        that.Save();

        that.newContratto.StartDate = Date.Today();
        that.Save();

        Test.StartTest();

        that.newContratto.Z_Data_Scadenza__c = Date.Today();
        that.Save();
        that.newContratto.Z_Intervallo_di_Allert__c = '15 giorni';
        that.Save();

        that.newImpianto.Z_Flag_Installatore_Titolare__c = true;
        that.Save();
        */
        that.newImpianto.Z_Flag_Installatore_Titolare__c = false;
        that.newImpianto.Z_Flag_Titolare_Cliente_Finale__c = true;
        that.Save();

        that.newContratto.Name = 'CCC';
        that.newContratto.StartDate = Date.today();
        that.newContratto.Z_Data_Scadenza__c = Date.today();
        that.newContratto.Z_Intervallo_di_Allert__c = '15 giorni';
        that.newImpianto.Z_Flag_Installatore_Titolare__c = false;
        that.newImpianto.Z_Flag_Titolare_Cliente_Finale__c = true;
        acc.Z_Stato_Fatt__c = false;
        update acc;

        that.newImpianto.AccountId = acc.Id;
        that.newImpianto.Z_Localita_Impianto__c = 'LLL';
        that.newImpianto.Z_Indirizzo_Impianto__c = 'III';
        that.newImpianto.Z_Provincia_Impianto__c = 'PPP';
        that.newImpianto.Z_CAP_Impianto__c = 'CCC';
        that.Save();

        Test.stopTest();
    }

    static testMethod void testClassiIMPCON_02bis() {

        /* Test CLASSE:
         * SearchAssetController (seconda parte - bis)
         * Score
         */

        /*
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC2 for createImpianto (2) bis';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '1111122299';
        acc.Z_Codice_Fiscale__c = '1111122299';
        acc.BillingStreet = 'VIA test2 bis';
        insert acc;

        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC2 FIN for createImpianto (2) bis';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Macrocategoria__c='CFI';
        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        acc.Z_Partita_IVA__c = '';
        acc.Z_Codice_Fiscale__c = '2222211199';
        acc.BillingStreet = 'VIA test2F bis';
        insert accFin;

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }
        */

        Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();

        // Recupero la pagina
        PageReference pageRef = Page.searchImpianto;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        SearchAssetController that = new SearchAssetController(new ApexPages.StandardController(new Asset()));

        // *** Eseguo i metodi della classe ***

        // Cerco un impianto
        that.lockedAsset.Z_Tipo_Impianto_Sel__c = '';
        that.searchImpianto = '';
        that.searchNameAccount = '';
        that.searchCliFinale = '';
        that.searchLocaImpianto = '';
        that.searchNomeImpianto = '';
        that.searchPIva = '';
        that.searchCodContratto = '';
        that.searchSerNumber = ''; //lenTipoContratto, lenTipoImpianto

        that.searchNameAccount = 'ACC2 for';
        that.searchCliFinale = 'ACC2 FIN';
        that.startIns();

        that.searchNameAccount = '';
        that.searchCliFinale = '';
        that.search();

        that.lockedAsset.Z_Tipo_Impianto_Sel__c = 'UM - Ups Metasystem';
        that.search();

        // Creo un impianto
        that.searchNameAccount = 'XXXWWW';
        that.searchCliFinale = 'YYYWWW';
        that.searchNomeImpianto = 'ZZZWWW';
        that.searchLocaImpianto = 'Varese';
        that.createNewAsset();

        // Inserisco un Impianto + Contratto UM giusto
        //that.newImpianto.Z_Tipo_Contratto__c = 'UM - Monofase';
        that.newContratto.Z_Codice_Prodotto_Manuale__c = null;
        that.newContratto.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        that.newContratto.Z_Serial_Number_UM__c = 'N120C99452995';
        that.newImpianto.Z_Flag_Stesso_Indirizzo_Proprietario__c = true;
        that.Save();

        // Verifico il SN
        that.newContratto.Z_Serial_Number_UM__c = 'N12';
        that.Save();
        that.newContratto.Z_Serial_Number_UM__c = '1120C99452995';
        that.Save();
        that.newContratto.Z_Serial_Number_UM__c = 'NN1A012345';
        that.Save();
        that.newContratto.Z_Serial_Number_UM__c = 'N11A0A3345';
        that.Save();
        that.newContratto.Z_Serial_Number_UM__c = 'A03C090040'; // SN corretto e già esistente
        that.Save();

        Test.stopTest();

        // Campi contratto obbligatori
        that.newContratto.Name = 'CCCWWW';
        that.newContratto.StartDate = Date.today();
        that.newContratto.Z_Data_Scadenza__c = Date.today();
        that.newContratto.Z_Intervallo_di_Allert__c = '15 giorni';
        that.Save();

        // Verifiche in base alle tipologie
        that.newImpianto.AccountId = null;
        that.newImpianto.Z_Flag_Installatore_Titolare__c = true;
        that.Save();
        that.newImpianto.AccountId = null;
        //that.newImpianto.Z_Tipo_Impianto_Descr__c = 'UM - Ups Metasystem';
        that.Save();
        /*
        that.newImpianto.AccountId = null;
        that.newImpianto.Z_Tipo_Impianto_Descr__c = 'MH - MyHome';
        that.Save();
        that.newImpianto.AccountId = null;
        that.newImpianto.Z_Tipo_Contratto__c = 'MH - Canone MyHome';
        that.Save();
        that.newImpianto.Z_Tipo_Contratto__c = 'MH - Canone MyHome;MH - Garanzie Estese KIT';
        that.save();
        */
        that.newImpianto.Z_Cliente_Finale__c = null;
        that.Save();

        that.lockedAsset.Z_Tipo_Impianto_Sel__c = null;
        that.search();

        that.searchCodContratto = '111';
        that.search();

        // Altri metodi
        that.getresultListAsset();
        that.searchPrdServ();
        that.verifSerNumb();
        that.searchSerNumber = 'AQ345RT';
        that.verifSerNumb();
        that.reset();

    }

    static testMethod void testClassiIMPCON_03() {

        /* Test CLASSE:
         * SearchAssetController (terza parte)
         * Score
         */

        /*
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC for createImpianto';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '3333344444';
        acc.Z_Codice_Fiscale__c = '3333344444';
        acc.BillingStreet = 'VIA test3';
        insert acc;

        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC FIN for createImpianto';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Macrocategoria__c='CFI';
        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        acc.Z_Partita_IVA__c = '';
        acc.Z_Codice_Fiscale__c = '4444433333';
        acc.BillingStreet = 'VIA test3F';
        insert accFin;

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }
        */

        Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();

        // Recupero la pagina
        PageReference pageRef = Page.searchImpianto;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        SearchAssetController that = new SearchAssetController(new ApexPages.StandardController(new Asset()));

        // *** Eseguo i metodi della classe ***

        // Cerco un impianto
        that.lockedAsset.Z_Tipo_Impianto_Sel__c = '';
        that.searchImpianto = '';
        that.searchNameAccount = '';
        that.searchCliFinale = '';
        that.searchLocaImpianto = '';
        that.searchNomeImpianto = '';
        that.searchPIva = '';
        that.searchCodContratto = '';
        that.searchSerNumber = ''; //lenTipoContratto, lenTipoImpianto

        // Creo un impianto
        that.searchNameAccount = 'XXX';
        that.searchCliFinale = 'YYY';
        that.searchNomeImpianto = 'ZZZ';
        that.searchLocaImpianto = 'Varese';
        that.createNewAsset();

        //Creazione modello UPS
        Z_Modello_UPS__c modUPS = creaModelloUPS();
        insert modUPS;

        // Inserisco un Impianto + Contratto UM giusto
        //that.newImpianto.Z_Tipo_Contratto__c = 'UM - Monofase';
        that.newContratto.Z_Codice_Prodotto_Manuale__c = null;
        that.newContratto.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        that.newContratto.Z_Serial_Number_UM__c = 'N120C452996';
        that.newContratto.Z_Modello_UPS__c = modUPS.Id;//[Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        that.newImpianto.Z_Flag_Stesso_Indirizzo_Proprietario__c = true;
        that.newContratto.Name = 'CCC';
        that.newContratto.StartDate = Date.today();
        that.newContratto.Z_Data_Scadenza__c = Date.today();
        that.newContratto.Z_Intervallo_di_Allert__c = '15 giorni';
        that.newImpianto.Z_Flag_Installatore_Titolare__c = false;
        that.newImpianto.Z_Flag_Titolare_Cliente_Finale__c = true;
        that.Save();

        // Verifiche in base alle tipologie
        that.newImpianto.AccountId = null;
        //that.newImpianto.Z_Tipo_Impianto_Descr__c = 'UM - Ups Metasystem';
        //that.newImpianto.Z_Tipo_Contratto__c = 'UM - Monofase';
        that.Save();
        that.newImpianto.AccountId = null;
        /*
        that.newImpianto.Z_Tipo_Impianto_Descr__c = 'ST - Sistemi Terziari';
        that.newImpianto.Z_Tipo_Contratto__c = 'ST - Commissioning Diretto';
        that.Save();
        that.newImpianto.AccountId = null;
        //that.newImpianto.Z_Tipo_Impianto_Descr__c = 'ZU - Zucchini';
        that.newImpianto.Z_Tipo_Contratto__c = 'ZU - Verifica';
        that.Save();
        that.newImpianto.AccountId = null;
        //that.newImpianto.Z_Tipo_Impianto_Descr__c = 'QU - Quadri';
        that.newImpianto.Z_Tipo_Contratto__c = 'QU - Manutenzione';
        that.Save();
        //that.newImpianto.Z_Tipo_Impianto_Descr__c = 'ST - Sistemi Terziari';
        that.newImpianto.Z_Tipo_Contratto__c = 'UM - Monofase';
        that.Save();
        that.newImpianto.AccountId = null;
        //that.newImpianto.Z_Tipo_Impianto_Descr__c = 'UM - Ups Metasystem';
        that.newImpianto.Z_Tipo_Contratto__c = 'ST - Commissioning Diretto';
        that.Save();
        that.newImpianto.AccountId = null;
        //that.newImpianto.Z_Tipo_Impianto_Descr__c = 'QU - Quadri';
        that.newImpianto.Z_Tipo_Contratto__c = 'ZU - Verifica';
        that.Save();
        that.newImpianto.AccountId = null;
        //that.newImpianto.Z_Tipo_Impianto_Descr__c = 'ZU - Zucchini';
        that.newImpianto.Z_Tipo_Contratto__c = 'QU - Manutenzione';
        that.Save();
        //that.newImpianto.Z_Tipo_Impianto_Descr__c = null;
        that.Save();
        */

        that.newImpianto.AccountId = null;
        //that.newImpianto.Z_Tipo_Impianto_Descr__c = 'UM - Ups Metasystem';
        //that.newImpianto.Z_Tipo_Contratto__c = 'UM - Ups Metasystem';
        that.newContratto.Z_Codice_Prodotto_Manuale__c = 'AQ123ER';
        that.Save();

        that.newImpianto.AccountId = null;
        //that.newImpianto.Z_Tipo_Impianto_Descr__c = 'QU - Quadri';
        //that.newImpianto.Z_Tipo_Contratto__c = null;
        that.newContratto.Z_Codice_Prodotto_Manuale__c = 'AQ123ER';
        that.Save();

        Test.stopTest();

        // Per Score cerco un Impianto per codice Contratto
        that.searchImpianto = '';
        that.searchNameAccount = '';
        that.searchCliFinale = '';
        that.searchLocaImpianto = '';
        that.searchNomeImpianto = '';
        that.searchPIva = '';
        that.searchCodContratto = '001';
        that.searchSerNumber = '';
        that.search();
        that.searchCodContratto = '';
        that.searchSerNumber = 'XX09WW';
        that.search();
        that.searchCodContratto = '001';
        that.searchSerNumber = 'XX09WW';
        that.search();
    }

    //AlbertoF:29.08.2013
    static testMethod void testClassiIMPCON_04() {

        /* Test CLASSE:
         * SelezionePrdServizio
         * ClonaContratto
         */

        /*
        // *** SelezionePrdServizio ***
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC for SelezionePrdServizio';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '0002223336';
        acc.Z_Codice_Fiscale__c = '0002223336';
        acc.BillingStreet = 'VIA test11';
        insert acc;

        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC1 FIN for SelezionePrdServizio';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        acc.Z_Partita_IVA__c = '';
        acc.Z_Codice_Fiscale__c = '2223330003';
        acc.BillingStreet = 'VIA test11 Fin';
        insert accFin;

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }
        */

        Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];


        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = true;
        update imp;

        //Creazione modello UPS
        Z_Modello_UPS__c modUPS = creaModelloUPS();
        insert modUPS;

        Test.startTest();

        // Inserisco un Contratto UM
        Contract con = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con.AccountId = acc.Id;
        con.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con.Z_Serial_Number_UM__c = 'N120C452997';
        con.Z_Modello_UPS__c = modUPS.Id;//[Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        //try {
            insert con;
        //} catch (Exception e) {
        //    system.debug('ALB con - '+e);
        //}

        // Recupero la pagina
        PageReference pageRef = Page.selezionePrdServizio;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('contrCode', con.Id);
        SelezionePrdServizio that = new SelezionePrdServizio();

        // *** ClonaContratto ***
        // CLONAZIONE
        // Inserisco un Contratto UM
        Contract con2 = TestMethod_Data.createContrattoInst(imp, 'UM - Archimod');
        con2.AccountId = acc.Id;
        con2.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con2.Z_Prodotto__c = prd.Id;
        con2.Z_Serial_Number_UM__c = 'N120C452998';
        con2.Z_Modello_UPS__c = modUPS.Id;//[Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        con2.Name = 'Contratto per Clonazione';
        //try {
            insert con2;
        //} catch (Exception e) {
        //    system.debug('ALB imp - '+e);
        //}
        con2.StartDate = Date.today();
        con2.Z_Data_Scadenza__c = Date.today() + 90;
        con2.Z_Intervallo_di_Allert__c = '15 giorni';
        con2.Status = 'Attivato';
        update con2;

        // Inserisco Note e Allegati
        Note n = new Note();
        n.Title = 'xxx';
        n.ParentId = con2.Id;
        insert n;

        //Attachment att = [Select Id, Body From Attachment limit 1];
        Attachment a = new Attachment();
        a.Body = Blob.valueOf('test');
        a.Name = 'yyy';
        a.ParentId = con2.Id;
        insert a;

        // Recupero la pagina
        PageReference pageRef2 = Page.Clona_Contratto;
        Test.setCurrentPage(pageRef2);
        ApexPages.currentPage().getParameters().put('id', con2.Id);
        ApexPages.currentPage().getParameters().put('op', 'cl');
        ClonaContratto thatCl = new ClonaContratto(new ApexPages.StandardController(new Contract()));
        thatCl.clonazione();

        // RINNOVO
        // Inserisco un Contratto UM
        Contract con3 = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con3.AccountId = acc.Id;
        con3.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con3.Z_Prodotto__c = prd.Id;
        con3.Z_Serial_Number_UM__c = 'N120C452999';
        con3.Z_Modello_UPS__c = modUPS.Id;//[Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        con3.Name = 'Contratto per Rinnovo';
        //try {
            insert con3;
        //} catch (Exception e) {
        //    system.debug('ALB imp - '+e);
        //}
        con3.StartDate = Date.today();
        con3.Z_Data_Scadenza__c = Date.today() + 90;
        con3.Z_Intervallo_di_Allert__c = '15 giorni';
        con3.Status = 'Attivato';
        update con3;

        // Inserisco Note e Allegati
        Note nn = new Note();
        nn.Title = 'xxx';
        nn.ParentId = con3.Id;
        insert nn;

        Attachment at = new Attachment();
        at.Body = a.Body;
        at.Name = 'yyy';
        at.ParentId = con3.Id;
        insert at;

        // Recupero la pagina
        PageReference pageRef3 = Page.Clona_Contratto;
        Test.setCurrentPage(pageRef3);
        ApexPages.currentPage().getParameters().put('id', con3.Id);
        ApexPages.currentPage().getParameters().put('op', 'ri');
        ClonaContratto thatRi = new ClonaContratto(new ApexPages.StandardController(new Contract()));
        thatRi.clonazione();
        thatRi.backContratto();

        Test.stopTest();

    }

    //AlbertoF:22.04.2014
    static testMethod void testClassiIMPCON_05() {

        /* Test CLASSE:
         * ContractController
         */

        /*
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC for ContractController';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '5555666677';
        acc.Z_Codice_Fiscale__c = '5555666677';
        acc.BillingStreet = 'VIA test111';
        insert acc;

        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC1 FIN for ContractController';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        acc.Z_Partita_IVA__c = '';
        acc.Z_Codice_Fiscale__c = '9999988888';
        acc.BillingStreet = 'VIA test111 Fin';
        insert accFin;

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }
        */

        Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = true;
        update imp;

        Test.startTest();

        // Recupero la pagina con errore
        PageReference pageRef = Page.creaContratto;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        ContractController that = new ContractController(new ApexPages.StandardController(new Contract()));

        // Recupero la pagina correttamente
        imp.Z_Flag_Installatore_Titolare__c = false;
        imp.Z_Flag_Titolare_Cliente_Finale__c  = true;
        update imp;
        PageReference pageRef2 = Page.creaContratto;
        Test.setCurrentPage(pageRef2);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        ContractController that2 = new ContractController(new ApexPages.StandardController(new Contract()));

        that2.cancel();

        // Imposto le variabili per creare il contratto generando degli errori
        that2.newContratto.Z_Tipologia__c = 'UM - Monofase';
        that2.newContratto.Z_Data_Scadenza__c = null;
        that2.newContratto.Z_Serial_Number_UM__c = null;
        that2.Save();

        //Creazione modello UPS
        Z_Modello_UPS__c modUPS = creaModelloUPS();
        insert modUPS;

        that2.newContratto.Z_Data_Scadenza__c = Date.today() + 90;
        that2.newContratto.Z_Intervallo_di_Allert__c = '15 giorni';
        that2.newContratto.Z_Serial_Number_UM__c = 'N120C4529910';
        that2.newContratto.Z_Modello_UPS__c = modUPS.Id;//[Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        that2.Save();

        that2.newContratto.Z_Data_Scadenza__c = Date.today() + 90;
        that2.newContratto.Z_Intervallo_di_Allert__c = null;
        that2.Save();

        that2.newContratto.Z_Data_Scadenza__c = Date.today() + 90;
        that2.newContratto.Z_Intervallo_di_Allert__c = '15 giorni';
        that2.newContratto.Z_Serial_Number_UM__c = 'N120C4529911';
        that2.Save();

        that2.newContratto.Z_Tipologia__c = 'UM - Monofase';
        that2.newContratto.Z_Codice_Prodotto__c = null;
        that2.Save();

        that2.newContratto.Z_Data_Scadenza__c = Date.today() + 90;
        that2.newContratto.Z_Intervallo_di_Allert__c = '15 giorni';
        that2.newContratto.Z_Serial_Number_UM__c = 'N120C4529912';
        that2.Save();

        that2.newContratto.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        that2.newContratto.Z_Serial_Number_UM__c = null;
        that2.Save();

        that2.newContratto.Z_Data_Scadenza__c = Date.today() + 90;
        that2.newContratto.Z_Intervallo_di_Allert__c = '15 giorni';
        that2.newContratto.Z_Serial_Number_UM__c = 'N120C4529913';
        that2.Save();

        // Inserisco un cliente alternativo come titolare del contratto
        Account accFin2 = TestMethod_Data.createAccount();
        accFin2.Name='ACC2 FIN for ContractController';
        accFin2.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin2.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin2.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin2.Z_Stato_Fatt__c = false;
        accFin2.Z_Partita_IVA__c = '';
        accFin2.Z_Codice_Fiscale__c = '999998888844';
        accFin2.BillingStreet = 'VIA test2 Fin2';
        insert accFin2;

        that2.newContratto.Z_Altro_Cliente_Titolare__c = accFin2.Id;
        that2.Save();

        // Provo ad inserire un contratto UPS per un impianto MH
        Asset imp2 = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
            insert imp2;
        imp2.Z_Cliente_Finale__c = accFin.Id;
        imp2.Z_Flag_Installatore_Titolare__c = false;
        imp2.Z_Flag_Titolare_Cliente_Finale__c  = true;
        //imp2.Z_Tipo_Impianto_Descr__c = 'MH - Myhome';
        update imp2;

        // Recupero la pagina
        PageReference pageRef3 = Page.creaContratto;
        Test.setCurrentPage(pageRef3);
        ApexPages.currentPage().getParameters().put('idImpianto', imp2.Id);
        ContractController that3 = new ContractController(new ApexPages.StandardController(new Contract()));

        // Genero degli errori
        that3.newContratto.Name = null;
        that3.Save();
        that3.newContratto.Name = 'XXX';
        that3.newContratto.StartDate = null;
        that3.Save();
        that3.newContratto.StartDate = Date.today();
        that3.newContratto.AccountId = null;
        that3.Save();
        that3.newContratto.AccountId = accFin2.Id;
        that3.newContratto.Z_Tipologia__c = null;
        that3.Save();

        Test.stopTest();
    }

    static testMethod void testClassiIMPCON_06() {

        /* Test CLASSE:
         * TrasferimentiImpiantiController
         */

        /*
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC for TrasferimentiImpiantiController';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '5656565656';
        acc.Z_Codice_Fiscale__c = '5656565656';
        acc.BillingStreet = 'VIA test1111';
        insert acc;

        // Creo un secondo installatore
        Account acc2 = TestMethod_Data.createAccount();
        acc2.Name='ACC for TrasferimentiImpiantiController 2';
        acc2.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc2.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc2.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc2.Z_Stato_Fatt__c = true;
        acc2.Z_Partita_IVA__c = '9998889997';
        acc2.Z_Codice_Fiscale__c = '9998889997';
        acc2.BillingStreet = 'VIA test2222';
        insert acc2;

        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC1 FIN for TrasferimentiImpiantiController';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        acc.Z_Partita_IVA__c = '';
        acc.Z_Codice_Fiscale__c = '6565656565';
        acc.BillingStreet = 'VIA test1111 Fin';
        insert accFin;

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }*/

        Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = false;
        imp.Z_Flag_Titolare_Cliente_Finale__c  = true;
        update imp;

        Test.startTest();

        // Recupero la pagina
        PageReference pageRef = Page.cambioTitolare_Trasferimento_Impianti;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        TraferimentiImpiantiController that = new TraferimentiImpiantiController(new ApexPages.StandardController(new Z_MH_Trasferimenti_Impianti__c()));

        // Salvo con errore
        that.newTrasfImp.Z_Account_To__c = acc.Id;
        that.newTrasfImp.Z_Account_From__c = acc.Id;
        imp.Status = '1';
        update imp;
        that.Save();

        // Risalvo senza errore
        that.newTrasfImp.Z_Titolare_Account__c = true;
        that.newTrasfImp.Z_Account_To__c = accFin.Id;//acc2.Id;
        that.newTrasfImp.Z_Account_From__c = acc.Id;
        imp.Status = '1';
        update imp;
        that.Save();

        // Completo i metodi
        that.forTest();
        that.cancel();

        Test.stopTest();
    }

    //AlbertoF:02.09.2013
    static testMethod void testClassiIMPCON_07() {


        Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();

        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = false;
        imp.Z_Flag_Titolare_Cliente_Finale__c  = true;
        //imp.Z_Tipo_Impianto_Descr__c = 'MH - MyHome; UM - Ups Metasystem';
        update imp;

        // Inserisco un Contratto UM
        Contract con = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con.AccountId = acc.Id;
        con.Z_Codice_Prodotto__c = prd.Id;
        con.Z_Serial_Number_UM__c = 'N120C4529915';
        con.Status = Cost.CONTRACT_STATUS_BOZZA;
        con.Z_Prodotto__c = prd.Id;
        con.Z_Data_Scadenza__c = Date.today().addDays(40);
        insert con;

        // Recupero la pagina e attivo il contratto prima e dopo aver inserito la data di scadenza
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        ApexPages.currentPage().getParameters().put('id', con.Id);
        Attiva_Contratto that = new Attiva_Contratto(new ApexPages.StandardController(new Contract()));
        that.attivazione();

        // Test CLASSE:
        // ContrattiInScadenzaReport
        // ContrattiManutenzioneReport
        //
        // Recupero la pagina x ContrattiInScadenza
        ContrattiInScadenzaReport cisr = new ContrattiInScadenzaReport();

        // Recupero la pagina x ContrattiManutenzione
        ContrattiManutenzioneReport cmr = new ContrattiManutenzioneReport();

        //Forzatura scadenza contratto
        con.Status = Cost.CONTRACT_STATUS_SCADUTO;
        update con;

        cisr = new ContrattiInScadenzaReport();

        Test.stopTest();
    }

    static testMethod void testClassiIMPCON_08() {

        /* Test CLASSE:
         * DisattivaImpianto
         */

        /*
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC for DisattivaImpianto';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '3636363636';
        acc.Z_Codice_Fiscale__c = '3636363636';
        acc.BillingStreet = 'VIA test11111';
        insert acc;

        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC1 FIN for DisattivaImpianto';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        accFin.Z_Partita_IVA__c = '';
        accFin.Z_Codice_Fiscale__c = '6363636363';
        accFin.BillingStreet = 'VIA test11111 Fin';
        insert accFin;

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }
        */

        Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();

        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = false;
        imp.Z_Flag_Titolare_Cliente_Finale__c  = true;
        update imp;

        // Recupero la pagina
        PageReference pageRef = Page.Disattiva_Impianto;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        DisattivaImpianto that = new DisattivaImpianto(new ApexPages.StandardController(new Asset()));

        that.disattivazione();
        that.backImpianto();

        Test.stopTest();
    }

    static testMethod void testClassiIMPCON_09() {

        /* Test CLASSE:
         * SelezionaFunzioneImpianti
         */

        /*
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC for SelezionaFunzioneImpianti';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '8989898989';
        acc.Z_Codice_Fiscale__c = '8989898989';
        acc.BillingStreet = 'VIA test11111';
        insert acc;

        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC1 FIN for SelezionaFunzioneImpianti';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        acc.Z_Partita_IVA__c = '';
        acc.Z_Codice_Fiscale__c = '9988998899';
        acc.BillingStreet = 'VIA test11111 Fin';
        insert accFin;

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }*/

        Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();

        //imp.Z_Tipo_Impianto_Descr__c = 'MH - MyHome';
        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = false;
        imp.Z_Flag_Titolare_Cliente_Finale__c  = true;
        update imp;

        // Carico una funzione
        Z_MH_Funzionalit__c f = new Z_MH_Funzionalit__c();
        f.Name = 'XXX';
        f.Z_Tipo_Impianto__c = 'MH';
        f.Z_Codice__c = 'YYY';
        insert f;

        // Recupero la pagina
        PageReference pageRef = Page.selezionaFunzioneImpianti;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        ApexPages.currentPage().getParameters().put('tipoImp', 'MH');
        SelezionaFunzioneImpianti that = new SelezionaFunzioneImpianti();
        that.startIns();

        // Seleziono la funzione
        if(that.customFunz!=null){
            for(SelezionaFunzioneImpianti.CustomFunz cf : that.customFunz) {
                cf.selezionato = true;
                cf.funz = f;
            }
        }


        that.save();
        that.cancel();

        Test.stopTest();
    }

    //AlbertoF:04.04.2014
    static testMethod void testClassiIMPCON_10() {

        /* Test CLASSE:
         * Attiva_Contratto
         */
        /*
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC for Attiva_Contratto';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '7778889997';
        acc.Z_Codice_Fiscale__c = '7778889997';
        acc.BillingStreet = 'VIA test111111';
        insert acc;

        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC1 FIN for Attiva_Contratto';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        accFin.Z_Partita_IVA__c = '';
        accFin.Z_Codice_Fiscale__c = '7878898969';
        accFin.BillingStreet = 'VIA test111111 Fin';
        insert accFin;

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }*/

        Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();

        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = false;
        imp.Z_Flag_Titolare_Cliente_Finale__c  = true;
        //imp.Z_Tipo_Impianto_Descr__c = 'MH - MyHome; UM - Ups Metasystem';
        update imp;

        // Inserisco un Contratto UM
        Contract con = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con.AccountId = acc.Id;
        con.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con.Z_Serial_Number_UM__c = 'N120C4529915';
        con.Status = 'Bozza';
        insert con;

        // Recupero la pagina e attivo il contratto prima e dopo aver inserito la data di scadenza
        PageReference pageRef = Page.attivaContratto;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        ApexPages.currentPage().getParameters().put('id', con.Id);
        Attiva_Contratto that = new Attiva_Contratto(new ApexPages.StandardController(new Contract()));
        that.attivazione();
        con.Z_Data_Scadenza__c = Date.today() + 90;
        con.Z_Intervallo_di_Allert__c = '15 giorni';
        con.Status = 'Bozza';
        update con;
        that.attivazione();

        // Gli aggiungo il prodotto
        con.Z_Prodotto__c = prd.Id;//[Select Id From Product2 limit 1].Id;
        update con;
        PageReference pageRef11 = Page.attivaContratto;
        Test.setCurrentPage(pageRef11);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        ApexPages.currentPage().getParameters().put('id', con.Id);
        Attiva_Contratto that11 = new Attiva_Contratto(new ApexPages.StandardController(new Contract()));
        that11.attivazione();

        // Cerco di attivare un contratto già attivato
        that11.attivazione();

        // Inserisco un altro Contratto UM
        Contract con2 = TestMethod_Data.createContrattoInst(imp, 'UM - Promo5');
        con2.AccountId = acc.Id;
        con2.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con2.Z_Serial_Number_UM__c = 'N130C4529915';
        con2.Status = 'Bozza';
        con2.Z_Data_Scadenza__c = Date.today() + 90;
        con2.Z_Intervallo_di_Allert__c = '15 giorni';
        con2.Z_Prodotto__c = prd.Id;//[Select Id From Product2 limit 1].Id;
        con2.Z_Vendita_su_GG__c = true;
        insert con2;

        // Recupero la pagina e attivo il contratto CON2
        PageReference pageRef2 = Page.attivaContratto;
        Test.setCurrentPage(pageRef2);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        ApexPages.currentPage().getParameters().put('id', con2.Id);
        Attiva_Contratto that2 = new Attiva_Contratto(new ApexPages.StandardController(new Contract()));
        that2.attivazione();

        // Inserisco un altro Contratto UM con il cliente NON FATT
        Contract con3 = TestMethod_Data.createContrattoInst(imp, 'UM - Archimod');
        con3.AccountId = acc.Id;
        con3.Z_Codice_Prodotto__c = prd.Id; //[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con3.Z_Serial_Number_UM__c = 'N140C4529915';
        con3.Status = 'Bozza';
        con3.Z_Data_Scadenza__c = Date.today() + 90;
        con3.Z_Intervallo_di_Allert__c = '15 giorni';
        con3.Z_Prodotto__c = prd.Id;//[Select Id From Product2 limit 1].Id;
        con3.Z_Vendita_su_GG__c = true;
        con3.AccountId = [Select Id From Account Where Z_IDCliente__c = :Cost.CLINONACRM and Z_Macrocategoria__c = 'CFI'].Id;
        insert con3;

        // Recupero la pagina e attivo il contratto CON3
        PageReference pageRef3 = Page.attivaContratto;
        Test.setCurrentPage(pageRef3);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        ApexPages.currentPage().getParameters().put('id', con3.Id);
        Attiva_Contratto that3 = new Attiva_Contratto(new ApexPages.StandardController(new Contract()));
        that3.attivazione();

        // Imposto che non sia vendita su GG e poi Recupero la pagina e attivo il contratto CON3
        con3.Z_Vendita_su_GG__c = false;
        update con3;
        PageReference pageRef33 = Page.attivaContratto;
        Test.setCurrentPage(pageRef33);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        ApexPages.currentPage().getParameters().put('id', con3.Id);
        Attiva_Contratto that33 = new Attiva_Contratto(new ApexPages.StandardController(new Contract()));
        that33.attivazione();

        Test.stopTest();
    }

    static testMethod void testClassiIMPCON_10b() {

        /* Test CLASSE:
         * Attiva_Contratto
         */
        /*
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC for Attiva_Contratto';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '7778889997';
        acc.Z_Codice_Fiscale__c = '7778889997';
        acc.BillingStreet = 'VIA test111111';
        insert acc;

        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC1 FIN for Attiva_Contratto';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        accFin.Z_Partita_IVA__c = '';
        accFin.Z_Codice_Fiscale__c = '7878898969';
        accFin.BillingStreet = 'VIA test111111 Fin';
        insert accFin;

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }*/

        Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Account accNoCRM = [Select Id
                            From Account
                            Where Z_IDCliente__c = :Cost.CLINONACRM and
                                    Z_Macrocategoria__c = 'CFI'];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();

        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = false;
        imp.Z_Flag_Titolare_Cliente_Finale__c  = true;
        //imp.Z_Tipo_Impianto_Descr__c = 'MH - MyHome; UM - Ups Metasystem';
        update imp;

        // Creo un nuovo contratto MH con cliente NON FATT con e senza vendita su GG e poi lo attivo
        Contract con4 = TestMethod_Data.createContrattoInst(imp, 'MH - Garanzie Estese Immobiliare');
        con4.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con4.Z_Serial_Number_UM__c = 'N150C4529915';
        con4.Status = 'Bozza';
        con4.Z_Data_Scadenza__c = Date.today() + 90;
        con4.Z_Intervallo_di_Allert__c = '15 giorni';
        con4.Z_Prodotto__c = prd.Id;//[Select Id From Product2 limit 1].Id;
        con4.Z_Vendita_su_GG__c = true;
        con4.AccountId = accNoCRM.Id;
        insert con4;

        PageReference pageRef4 = Page.attivaContratto;
        Test.setCurrentPage(pageRef4);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        ApexPages.currentPage().getParameters().put('id', con4.Id);
        Attiva_Contratto that44 = new Attiva_Contratto(new ApexPages.StandardController(new Contract()));
        that44.attivazione();

        Contract con5 = TestMethod_Data.createContrattoInst(imp, 'MH - Garanzie Estese Immobiliare');
        con5.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con5.Z_Serial_Number_UM__c = 'N160C4529915';
        con5.Status = 'Bozza';
        con5.Z_Data_Scadenza__c = Date.today() + 90;
        con5.Z_Intervallo_di_Allert__c = '15 giorni';
        con5.Z_Prodotto__c = prd.Id;//[Select Id From Product2 limit 1].Id;
        con5.Z_Vendita_su_GG__c = false;
        con5.AccountId = accNoCRM.Id;//[Select Id From Account Where Z_IDCliente__c = :Cost.CLINONACRM and Z_Macrocategoria__c = 'CFI'].ID;
        insert con5;

        PageReference pageRef44 = Page.attivaContratto;
        Test.setCurrentPage(pageRef44);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        ApexPages.currentPage().getParameters().put('id', con5.Id);
        Attiva_Contratto that444 = new Attiva_Contratto(new ApexPages.StandardController(new Contract()));
        that444.attivazione();

        // Lancio il metodo cancel
        that444.cancel();

        Test.stopTest();
    }

    //AlbertoF:04.09.2013
    static testMethod void testClassiIMPCON_11() {

        /* Test CLASSE:
         * SearchFirstController
         */
        Account acc = [select Id, Z_MacroCat__c, Name
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c, Name
                        from Account
                        where Name=:accFinName];

        Account accNoCRM = [Select Id
                            From Account
                            Where Z_IDCliente__c = :Cost.CLINONACRM and
                                    Z_Macrocategoria__c = 'CFI'];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = false;
        imp.Z_Flag_Titolare_Cliente_Finale__c  = true;
        update imp;

        //Creazione modello UPS
        Z_Modello_UPS__c modUPS = creaModelloUPS();
        insert modUPS;

        // Inserisco un Contratto UM
        Contract con = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con.AccountId = acc.Id;
        con.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con.Z_Serial_Number_UM__c = 'N120C4529921';
        con.Z_Modello_UPS__c = modUPS.Id;//[Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        con.Status = 'Bozza';
        con.Z_Data_Scadenza__c = Date.today() + 90;
        con.Z_Intervallo_di_Allert__c = '15 giorni';
        insert con;

        con.Status = 'Bozza';
        con.Z_Nome_Titolare_Impianto__c = 'NNN';
        con.Z_Cognome_Titolare_Impianto__c = 'CCC';
        update con;

        /*
        //Creo un account CFI su cui si effettuerà la ricerca dei duplicati
        Account acc1 = new Account();
        acc1.name = 'Cli to search';
        acc1.Z_Region__c = '01';
        acc1.BillingCountry = 'IT';
        acc1.BillingPostalCode = '21100';
        acc1.BillingState = 'VA';
        acc1.BillingStreet = 'Via XXX';
        acc1.BillingCity = 'Varese';
        acc1.OwnerId = UserInfo.getUserId();
        acc1.Z_Partita_IVA__c = '6665556665';
        acc1.Z_Macrocategoria__c = 'CFI';
        acc1.Z_Stato_Fatt__c = true;
        acc1.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc1.Z_MacroCat__c=Cost.MACROCAT_CFI;

        acc1.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        acc1.RecordTypeId = '012200000009YPY'; // RecordType Anagrafica Base
        acc1.Z_Posta_Elettronica__c = 'e.f@d.it';
        insert acc1;

        //Ripristino il flag
        WFCAFGUtilities.stop = false;

        //Creo un altro account CFI su cui si effettuerà la ricerca dei duplicati
        Account acc2=new Account();
        acc2.name = 'Cli to search 2';
        acc2.Z_Region__c = '01';
        acc2.BillingCountry = 'IT';
        acc2.BillingPostalCode = '21100';
        acc2.BillingState = 'VA';
        acc2.BillingStreet = 'Via XXXwww';
        acc2.BillingCity = 'Varese';
        acc2.OwnerId = UserInfo.getUserId();
        acc2.Z_Partita_IVA__c = '8989898989';
        acc2.Z_Macrocategoria__c = 'CFI';
        acc2.Z_Stato_Fatt__c = true;
        acc2.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc2.Z_MacroCat__c=Cost.MACROCAT_CFI;

        acc2.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        acc2.RecordTypeId = '012200000009YPY'; // RecordType Anagrafica Base
        acc2.Z_Posta_Elettronica__c = 'a.b@c.it';
        insert acc2;
        //Ripristino il flag
        WFCAFGUtilities.stop = false;
        */
        // Recupero la pagina
        PageReference testPage = Page.searchFirst;
        Test.setCurrentPage(testPage);
        ApexPages.currentPage().getParameters().put('idContract', con.Id);
        SearchFirstController sfc = new SearchFirstController(new ApexPages.StandardController(new Account()));

        // Eseguo la ricerca
        sfc.searchName = acc.Name;//'Cli to search';
        sfc.searchBillingStreet = 'Via XXX';
        sfc.search();
        sfc.iswea = 'true';

        Test.startTest();

        // Seleziono un cliente riportandolo sul contratto con e senza WEA
        List<SearchFirstController.CustomAccount> listCustAcc = sfc.getresultListAccounts();
        if(listCustAcc != null && !listCustAcc.isEmpty()){

            for(SearchFirstController.CustomAccount sf : listCustAcc) {
                sfc.selectedCliContract = sf.acc.Id;
                sfc.bindContract();
                sfc.startIns();
                sfc.nom.FirstName = 'AAA';
                sfc.nom.LastName = 'BBB';
                sfc.Save();

                sf.acc.Z_Partita_IVA__c = '0022330022';
                update sf.acc;

                Test.stopTest();
                sfc.selectedCliContract = sf.acc.Id;
                sfc.Save();

                break;
            }

            sfc.iswea = 'false';
            for(SearchFirstController.CustomAccount sf : listCustAcc) {
                sfc.selectedCliContract = sf.acc.Id;
                sfc.bindContract();
                sfc.startIns();
                sfc.nom.FirstName = 'AAA';
                sfc.nom.LastName = 'BBB';
                sfc.Save();
                break;
            }
        }

    }

    //AlbertoF:05.09.2013
    static testMethod void testClassiIMPCON_12() {

        /* Test CLASSE:
         * ModificaProprietarioImpiantoController
         */

        /*
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC for ModificaProprietarioImpiantoController';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '1010101010';
        acc.Z_Codice_Fiscale__c = '1010101010';
        acc.BillingStreet = 'VIA test10';
        insert acc;

        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC1 FIN for ModificaProprietarioImpiantoController';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        acc.Z_Partita_IVA__c = '2020202020';
        acc.Z_Codice_Fiscale__c = '2020202020';
        acc.BillingStreet = 'VIA test20 Fin';
        insert accFin;

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }*/

        Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Account accNoCRM = [Select Id
                            From Account
                            Where Z_IDCliente__c = :Cost.CLINONACRM and
                                    Z_Macrocategoria__c = 'CFI'];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();

        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = false;
        imp.Z_Flag_Titolare_Cliente_Finale__c  = true;
        update imp;

        //Creazione modello UPS
        Z_Modello_UPS__c modUPS = creaModelloUPS();
        insert modUPS;

        // Inserisco un Contratto UM
        Contract con = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con.AccountId = acc.Id;
        con.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con.Z_Serial_Number_UM__c = 'N120C4529922';
        con.Z_Modello_UPS__c = modUPS.Id;//[Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        con.Status = 'Bozza';
        con.Z_Data_Scadenza__c = Date.today() + 90;
        con.Z_Intervallo_di_Allert__c = '15 giorni';
        insert con;

        con.Status = 'Bozza';
        con.Z_Nome_Titolare_Impianto__c = 'NNN';
        con.Z_Cognome_Titolare_Impianto__c = 'CCC';
        update con;

        // Recupero la pagina
        PageReference testPage = Page.modificaProprietarioImpianto;
        Test.setCurrentPage(testPage);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        ModificaProprietarioImpiantoController that = new ModificaProprietarioImpiantoController(new ApexPages.StandardController(new Account()));

        // Eseguo i metodi generando anche gli errori
        that.Save();
        that.assetOrig.Z_Cliente_Finale__c = null;
        update that.assetOrig;

        that.SaveAndNew();
        that.deleteCli();
        that.assetOrig.Z_Flag_Installatore_Titolare__c = true;
        that.assetOrig.Z_Flag_Titolare_Cliente_Finale__c  = false;
        update that.assetOrig;

        that.deleteCli();
        that.cancel();

        Test.stopTest();
    }

    // A.Franzini: 07.04.2014
    static testMethod void testClassiIMPCON_13() {

        /* Test CLASSE:
         * GestioneServizioUM
         */

        /*
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC for GestioneServizioUM';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '1122112211';
        acc.Z_Codice_Fiscale__c = '1122112211';
        acc.BillingStreet = 'VIA test1122';
        insert acc;

        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC1 FIN for GestioneServizioUM';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        acc.Z_Partita_IVA__c = '3322332233';
        acc.Z_Codice_Fiscale__c = '3322332233';
        acc.BillingStreet = 'VIA test3322 Fin';
        insert accFin;

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }*/

        Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Account accNoCRM = [Select Id
                            From Account
                            Where Z_IDCliente__c = :Cost.CLINONACRM and
                                    Z_Macrocategoria__c = 'CFI'];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();

        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = false;
        imp.Z_Flag_Titolare_Cliente_Finale__c  = true;
        //imp.Z_Tipo_Impianto_Descr__c = 'MH - MyHome; UM - Ups Metasystem';
        update imp;

        // Inserisco un Contratto UM
        Contract con = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con.AccountId = acc.Id;
        con.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con.Z_Serial_Number_UM__c = 'N120C4529923';
        con.Z_Prodotto__c = prd.Id;//[Select Id From Product2 limit 1].Id;
        con.Status = 'Bozza';
        con.Z_Data_Scadenza__c = Date.today() + 90;
        con.Z_Intervallo_di_Allert__c = '15 giorni';
        insert con;

        con.Z_Nome_Titolare_Impianto__c = 'NNN';
        con.Z_Cognome_Titolare_Impianto__c = 'CCC';
        update con;

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Contract());

        // Recupero la pagina
        PageReference testPage = Page.gestioneServizioUM;
        Test.setCurrentPage(testPage);
        Map<String,String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put('id', con.Id);
        GestioneServizioUM that = new GestioneServizioUM (stdCtrl);

        // Eseguo i metodi generando anche gli errori
        //that.startins();
        that.save();
        that.old_SerialNumber = 'N150C4529555';
        that.save();
        that.cancel();

        // Recupero la pagina e attivo il contratto, poi salvo
        con.Status = 'Attivato';
        update con;
        that.save();

        // Inserisco un Contratto MH
        Contract con2 = TestMethod_Data.createContrattoInst(imp, 'MH - Myhome');
        con2.AccountId = acc.Id;
        con2.Status = 'Bozza';
        con2.Z_Data_Scadenza__c = Date.today() + 90;
        con2.Z_Intervallo_di_Allert__c = '15 giorni';
        insert con2;

        con2.Status = 'Bozza';
        con2.Z_Nome_Titolare_Impianto__c = 'NNN';
        con2.Z_Cognome_Titolare_Impianto__c = 'CCC';
        update con2;

        // Recupero la pagina
        //PageReference testPage2 = Page.gestioneServizioUM;
        //Test.setCurrentPage(testPage2);
        mapParams.put('id', con2.Id);
        GestioneServizioUM that2 = new GestioneServizioUM (stdCtrl);

        // Eseguo i metodi
        //that2.startins();
        that2.save();

        //Gestione eccezione
        mapParams.clear();
        that2 = new GestioneServizioUM (stdCtrl);

        //Rimozione custom setting
        delete [select Id from UserPermission__c];

        //Copertura classe per utenti non abilitati
        mapParams.put('id', con2.Id);
        that2 = new GestioneServizioUM (stdCtrl);

        Test.stopTest();
    }

    // AFranzini:22.04.2014
    static testMethod void testClassiIMPCON_14() {

        /* Test CLASSE:
         * AssetOnAccount
         */

        /*
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC for AssetOnAccount';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '0000333323';
        acc.Z_Codice_Fiscale__c = '0000333323';
        acc.BillingStreet = 'VIA test33';
        insert acc;

        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC1 FIN for AssetOnAccount';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        acc.Z_Partita_IVA__c = '3333300000';
        acc.Z_Codice_Fiscale__c = '3333300000';
        acc.BillingStreet = 'VIA test33 Fin';
        insert accFin;

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }*/

        Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Account accNoCRM = [Select Id
                            From Account
                            Where Z_IDCliente__c = :Cost.CLINONACRM and
                                    Z_Macrocategoria__c = 'CFI'];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();

        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = false;
        imp.Z_Flag_Titolare_Cliente_Finale__c  = true;
        update imp;

        // Recupero la pagina
        PageReference testPage = Page.AccountImpianti;
        Test.setCurrentPage(testPage);
        AssetOnAccount that = new AssetOnAccount (new ApexPages.StandardController(new Account()));

        // Recupero la pagina passando un cliente non nullo
        AssetOnAccount that2 = new AssetOnAccount (new ApexPages.StandardController(acc));

        // Eseguo i metodi
        that2.nuovo();

        // Recupero la pagina passando un altro cliente coinvolto per quell'impianto
        Account accCC = TestMethod_Data.createAccount();
        accCC.Name='ACCcc for AssetOnAccount';
        accCC.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accCC.Z_MacroCat__c=Cost.MACROCAT_IQ;

        accCC.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        accCC.Z_Stato_Fatt__c = true;
        accCC.Z_Partita_IVA__c = '0000333345';
        accCC.Z_Codice_Fiscale__c = '0000333345';
        accCC.BillingStreet = 'VIA test45';
        insert accCC;

        Z_Altri_Clienti_Coinvolti_Impianto__c acci = new Z_Altri_Clienti_Coinvolti_Impianto__c();
        acci.Z_Impianto__c = imp.Id;
        acci.Z_Funzione__c = 'Non Definita';
        acci.Z_Cliente__c = accCC.Id;
        insert acci;

        AssetOnAccount that3 = new AssetOnAccount (new ApexPages.StandardController(accCC));

        Test.stopTest();
    }

    static testMethod void testClassiIMPCON_15() {

        /* Test CLASSE:
         * Aggiorna_Manutenzione_Contratto
         */
        /*
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC for Aggiorna_Manutenzione_Contratto';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '1313131313';
        acc.Z_Codice_Fiscale__c = '3131313131';
        acc.BillingStreet = 'VIA test13';
        insert acc;

        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC1 FIN for Aggiorna_Manutenzione_Contratto';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        acc.Z_Partita_IVA__c = '1414141414';
        acc.Z_Codice_Fiscale__c = '4141414141';
        acc.BillingStreet = 'VIA test14 Fin';
        insert accFin;

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }*/

        Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Account accNoCRM = [Select Id
                            From Account
                            Where Z_IDCliente__c = :Cost.CLINONACRM and
                                    Z_Macrocategoria__c = 'CFI'];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();

        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = false;
        imp.Z_Flag_Titolare_Cliente_Finale__c  = true;
        update imp;

        //Creazione modello UPS
        Z_Modello_UPS__c modUPS = creaModelloUPS();
        insert modUPS;

        // Inserisco un Contratto UM
        Contract con = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con.AccountId = acc.Id;
        con.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con.Z_Serial_Number_UM__c = 'N120C4529924';
        con.Z_Modello_UPS__c = modUPS.Id;//[Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        con.Status = 'Bozza';
        con.Z_Data_Scadenza__c = Date.today() + 90;
        con.Z_Intervallo_di_Allert__c = '15 giorni';
        insert con;

        con.Status = 'Bozza';
        con.Z_Nome_Titolare_Impianto__c = 'NNN';
        con.Z_Cognome_Titolare_Impianto__c = 'CCC';
        update con;

        // Recupero la pagina
        PageReference testPage = Page.aggiornaManutenzioneContratto;
        Test.setCurrentPage(testPage);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        ApexPages.currentPage().getParameters().put('id', con.Id);
        Aggiorna_Manutenzione_Contratto that = new Aggiorna_Manutenzione_Contratto(new ApexPages.StandardController(new Contract()));

        // Eseguo i metodi
        that.save();
        that.cancel();

        Test.stopTest();
    }

    //AlbertoF:07.04.2014
    static testMethod void testClassiIMPCON_16() {

        /* Test CLASSE:
         * invioMailContrattoController
         */
        /*
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC for invioMailContrattoController ';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '7878787878';
        acc.Z_Codice_Fiscale__c = '7878787878';
        acc.BillingStreet = 'VIA test78';
        insert acc;

        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC1 FIN for invioMailContrattoController ';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        acc.Z_Partita_IVA__c = '8787878787';
        acc.Z_Codice_Fiscale__c = '8787878787';
        acc.BillingStreet = 'VIA test87 Fin';
        insert accFin;

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }*/

        Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Account accNoCRM = [Select Id
                            From Account
                            Where Z_IDCliente__c = :Cost.CLINONACRM and
                                    Z_Macrocategoria__c = 'CFI'];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();

        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = false;
        imp.Z_Flag_Titolare_Cliente_Finale__c  = true;
        update imp;

        // Inserisco un Contratto UM
        Contract con = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con.AccountId = acc.Id;
        con.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con.Z_Serial_Number_UM__c = 'N120C4529925';
        con.Z_Prodotto__c = prd.Id;//[Select Id From Product2 limit 1].Id;
        con.Status = 'Bozza';
        con.Z_Data_Scadenza__c = Date.today() + 90;
        con.Z_Intervallo_di_Allert__c = '15 giorni';
        insert con;

        con.Status = 'Bozza';
        con.Z_Nome_Titolare_Impianto__c = 'NNN';
        con.Z_Cognome_Titolare_Impianto__c = 'CCC';
        update con;

        // Recupero la pagina generica
        PageReference testPage1 = Page.invioMailContratto;
        Test.setCurrentPage(testPage1);
        ApexPages.currentPage().getParameters().put('id', con.Id);
        ApexPages.currentPage().getParameters().put('type', null);
        invioMailContrattoController that1 = new invioMailContrattoController ();
        that1.destGen = 'a.b@c.it';
        that1.sendEmail();

        // Inserisco l'email del Proprieta
        con.Z_Email_Proprietario__c = 'x.y@z.it';
        update con;

        // Recupero la pagina e attivo il contratto
        PageReference pageRefCon = Page.attivaContratto;
        Test.setCurrentPage(pageRefCon);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        ApexPages.currentPage().getParameters().put('id', con.Id);
        Attiva_Contratto thatCon = new Attiva_Contratto(new ApexPages.StandardController(new Contract()));
        thatCon.attivazione();

        // Recupero la pagina SCADENZA
        PageReference testPage2 = Page.invioMailContratto;
        Test.setCurrentPage(testPage2);
        ApexPages.currentPage().getParameters().put('id', con.Id);
        ApexPages.currentPage().getParameters().put('type', 'SCADENZA');
        invioMailContrattoController that2 = new invioMailContrattoController ();
        that2.sendEmail();

        Attachment att = TestMethod_Data.createAttachment(con.Id);
        insert att;

        // Aggiungo un allegato e invio di nuovo
        that2.newAttachments.add(att);
        that2.addAttachment();
        that2.sendEmail();

        // Recupero la pagina SCADUTO
        PageReference testPage3 = Page.invioMailContratto;
        Test.setCurrentPage(testPage3);
        ApexPages.currentPage().getParameters().put('id', con.Id);
        ApexPages.currentPage().getParameters().put('type', 'SCADUTO');
        invioMailContrattoController that3 = new invioMailContrattoController ();
        that3.sendEmail();

        // Aggiungo un allegato e poi lo elimino
        //Attachment att2 = [SELECT Body, Name, ContentType FROM Attachment limit 1];
        that2.newAttachments.add(att);//2);
        that2.addAttachment();
        that2.removeAttachment();

        // Recupero la pagina RINNOVO
        PageReference testPage4 = Page.invioMailContratto;
        Test.setCurrentPage(testPage4);
        ApexPages.currentPage().getParameters().put('id', con.Id);
        ApexPages.currentPage().getParameters().put('type', 'RINNOVO');
        invioMailContrattoController that4 = new invioMailContrattoController ();
        that4.sendEmail();

        // Recupero la pagina RINNOVATO
        PageReference testPage5 = Page.invioMailContratto;
        Test.setCurrentPage(testPage5);
        ApexPages.currentPage().getParameters().put('id', con.Id);
        ApexPages.currentPage().getParameters().put('type', 'RINNOVATO');
        invioMailContrattoController that5 = new invioMailContrattoController ();
        that5.sendEmail();

        that5.cancel();
        that5.cancelEmail();

        Test.stopTest();
    }

    static testMethod void testClassiIMPCON_17() {

        /* Test CLASSE:
         * selMailSegnalazContratto
         * verifSerialNumberController
         * GestioneModelloUPS
         * SelezioneModelloUPS
         */

        /*
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC for selMailSegnalazContratto';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '7979797979';
        acc.Z_Codice_Fiscale__c = '7979797979';
        acc.BillingStreet = 'VIA test79';
        insert acc;

        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC1 FIN for selMailSegnalazContratto';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        acc.Z_Partita_IVA__c = '9797979797';
        acc.Z_Codice_Fiscale__c = '9797979797';
        acc.BillingStreet = 'VIA test97 Fin';
        insert accFin;

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }*/

        Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Account accNoCRM = [Select Id
                            From Account
                            Where Z_IDCliente__c = :Cost.CLINONACRM and
                                    Z_Macrocategoria__c = 'CFI'];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();

        //imp.Z_Tipo_Impianto_Descr__c = 'MH - MyHome; UM - Ups Metasystem';
        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = false;
        imp.Z_Flag_Titolare_Cliente_Finale__c  = true;
        update imp;

        //Creazione modello UPS
        Z_Modello_UPS__c modUPS = creaModelloUPS();
        insert modUPS;

        // Inserisco un Contratto UM
        Contract con = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con.AccountId = acc.Id;
        con.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con.Z_Serial_Number_UM__c = 'N120C4529926';
        con.Z_Modello_UPS__c = modUPS.Id;//[Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        con.Status = 'Bozza';
        con.Z_Data_Scadenza__c = Date.today() + 90;
        con.Z_Intervallo_di_Allert__c = '15 giorni';
        insert con;

        con.Status = 'Bozza';
        con.Z_Nome_Titolare_Impianto__c = 'NNN';
        con.Z_Cognome_Titolare_Impianto__c = 'CCC';
        update con;

        // Recupero la pagina generica
        PageReference testPage = Page.selMailSegnalazContratto;
        Test.setCurrentPage(testPage);
        ApexPages.currentPage().getParameters().put('id', con.Id);
        selMailSegnalazContratto that = new selMailSegnalazContratto(new ApexPages.StandardController(new Contract()));

        that.inviaMailGenerica();
        that.inviaMailScadenza();
        that.inviaMailScaduto();
        that.inviaMailRinnovo();
        that.inviaMailRinnovato();
        that.cancel();

        // Recupero la pagina del serial number
        PageReference testPageSN = Page.verifSerNumber;
        Test.setCurrentPage(testPageSN);
        ApexPages.currentPage().getParameters().put('searchSerNumber', con.Z_Serial_Number_UM__c);
        verifSerNumberController  thatSN = new verifSerNumberController (new ApexPages.StandardController(new Contract()));
        thatSN.cancel();

        // Recupero la pagina di gestione modello UPS
        PageReference testPageModUPS = Page.GestioneModelloUPS;
        Test.setCurrentPage(testPageModUPS);
        ApexPages.currentPage().getParameters().put('id', con.Id);
        GestioneModelloUPS thatModUPS = new GestioneModelloUPS (new ApexPages.StandardController(new Contract()));
        thatModUPS.cancel();
        thatModUPS.save();

        // Inserisco un Contratto MH
        Contract con2 = TestMethod_Data.createContrattoInst(imp, 'MH - Myhome');
        con2.AccountId = acc.Id;
        con2.Status = 'Bozza';
        con2.Z_Data_Scadenza__c = Date.today() + 90;
        con2.Z_Intervallo_di_Allert__c = '15 giorni';
        con2.Status = 'Bozza';
        insert con2;

        PageReference testPageModUPSMH = Page.GestioneModelloUPS;
        Test.setCurrentPage(testPageModUPSMH);
        ApexPages.currentPage().getParameters().put('id', con2.Id);
        GestioneModelloUPS thatModUPSMH = new GestioneModelloUPS (new ApexPages.StandardController(new Contract()));
        thatModUPSMH.save();

        // Selezione modello UPS
        PageReference testPageSelModUPS = Page.SelezioneModelloUPS;
        Test.setCurrentPage(testPageSelModUPS);
        ApexPages.currentPage().getParameters().put('serNum', con.Z_Serial_Number_UM__c);
        SelezioneModelloUPS thatSelModUPS = new SelezioneModelloUPS ();

        Test.stopTest();
    }

    // A.Franzini:23.04.2014
    static testMethod void testClassiIMPCON_18() {

        /* Test CLASSE:
         * insAltroClienteCoinvolto
         */

        /*// Creo un cliente ed un cliente finale
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC for insAltroClienteCoinvolto';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '11122233344';
        acc.Z_Codice_Fiscale__c = '11122233344';
        acc.BillingStreet = 'VIA test CC';
        insert acc;

        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC FIN for insAltroClienteCoinvolto';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        accFin.Z_Partita_IVA__c = '23232323232';
        accFin.Z_Codice_Fiscale__c = '23232323232';
        accFin.BillingStreet = 'VIA testCC Fin';
        insert accFin;

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }*/

        Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Account accNoCRM = [Select Id
                            From Account
                            Where Z_IDCliente__c = :Cost.CLINONACRM and
                                    Z_Macrocategoria__c = 'CFI'];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();

        //imp.Z_Tipo_Impianto_Descr__c = 'MH - MyHome; UM - Ups Metasystem';
        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = false;
        imp.Z_Flag_Titolare_Cliente_Finale__c  = true;
        update imp;

        // Recupero la pagina ed eseguo i metodi
        PageReference testPage = Page.insAltroClienteCoinvolto;
        Test.setCurrentPage(testPage);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        insAltroClienteCoinvolto that = new insAltroClienteCoinvolto(new ApexPages.StandardController(new Z_Altri_Clienti_Coinvolti_Impianto__c()));

        that.Save();
        that.cancel();

        // Inserisco il cliente tra quelli coinvolti
        that.newCliCoinv.Z_Cliente__c = acc.Id;
        that.Save();

        // Inserisco una Funzione
        that.newCliCoinv.Z_Funzione__c = 'INSTALLATORE';
        that.Save();

        // Inserisco il cliente tra quelli coinvolti
        Z_Altri_Clienti_Coinvolti_Impianto__c acci = new Z_Altri_Clienti_Coinvolti_Impianto__c();
        acci.Z_Impianto__c = imp.Id;
        acci.Z_Cliente__c = acc.Id;
        acci.Z_Funzione__c = 'INSTALLATORE';
        insert acci;

        that.Save();

        Test.stopTest();
    }

    // A.Franzini:23.04.2014
    static testMethod void testClassiIMPCON_19() {

        /* Test CLASSE:
         * gestioneDettagliRinnovoContratto
         */
        /*
        // Creo un cliente ed un cliente finale
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC for gestioneDettagliRinnovoContratto';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '11122233355';
        acc.Z_Codice_Fiscale__c = '11122233355';
        acc.BillingStreet = 'VIA test Rinnovo C';
        insert acc;

        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC FIN for gestioneDettagliRinnovoContratto';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        accFin.Z_Partita_IVA__c = '23232323223';
        accFin.Z_Codice_Fiscale__c = '23232323223';
        accFin.BillingStreet = 'VIA test Rinnovo C Fin';
        insert accFin;

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }*/

         Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Account accNoCRM = [Select Id
                            From Account
                            Where Z_IDCliente__c = :Cost.CLINONACRM and
                                    Z_Macrocategoria__c = 'CFI'];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();

        //imp.Z_Tipo_Impianto_Descr__c = 'MH - MyHome; UM - Ups Metasystem';
        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = false;
        imp.Z_Flag_Titolare_Cliente_Finale__c  = true;
        update imp;

        //Creazione modello UPS
        Z_Modello_UPS__c modUPS = creaModelloUPS();
        insert modUPS;

        // Inserisco un contratto UM
        Contract con = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con.AccountId = acc.Id;
        con.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con.Z_Prodotto__c = prd.Id;
        con.Z_Serial_Number_UM__c = 'N120C4529962';
        con.Z_Modello_UPS__c = modUPS.Id;//[Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        con.Status = 'Bozza';
        con.Z_Data_Scadenza__c = Date.today() + 90;
        con.Z_Intervallo_di_Allert__c = '15 giorni';
        insert con;

        con.Status = 'Bozza';
        con.Z_Nome_Titolare_Impianto__c = 'NNN';
        con.Z_Cognome_Titolare_Impianto__c = 'CCC';
        update con;

        // Recupero la pagina ed eseguo i metodi
        PageReference testPage = Page.gestioneDettagliRinnovoContratto;
        Test.setCurrentPage(testPage);
        ApexPages.currentPage().getParameters().put('id', con.Id);
        gestioneDettagliRinnovoContratto that = new gestioneDettagliRinnovoContratto(new ApexPages.StandardController(new Contract()));

        // Alzo il flag di pagamento effettuato
        that.contrOrig.Z_Flag_Pagamento_Effettuato__c = true;
        that.Save();
        that.cancel();

        con.Status = 'Attivato';
        update con;
        that.Save();

        // CESSAZIONE contratto
        // Recupero la pagina ed eseguo i metodi
        PageReference testPage1 = Page.cessa_contratto;
        Test.setCurrentPage(testPage1);
        ApexPages.currentPage().getParameters().put('id', con.Id);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        Cessa_Contratto that1 = new Cessa_Contratto(new ApexPages.StandardController(new Contract()));
        that1.cessazione();
        that1.cancel();

        Test.stopTest();
    }

    //24/01/2017:ABorsani:aggiunto per copertura trigger Contract_BU_Blocca_Modifiche_in_base_allo_Stato on Contract
    static testMethod void testClassiIMPCON_21() {

         Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Account accNoCRM = [Select Id
                            From Account
                            Where Z_IDCliente__c = :Cost.CLINONACRM and
                                    Z_Macrocategoria__c = 'CFI'];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();

        //imp.Z_Tipo_Impianto_Descr__c = 'MH - MyHome; UM - Ups Metasystem';
        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = false;
        imp.Z_Flag_Titolare_Cliente_Finale__c  = true;
        update imp;

        //Creazione modello UPS
        Z_Modello_UPS__c modUPS = creaModelloUPS();
        insert modUPS;

        // Inserisco un contratto UM
        Contract con = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con.AccountId = acc.Id;
        con.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con.Z_Prodotto__c = prd.Id;
        con.Z_Serial_Number_UM__c = 'N120C4529962';
        con.Z_Modello_UPS__c = modUPS.Id;//[Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        con.Status = Cost.CONTRACT_STATUS_BOZZA;
        con.Z_Data_Scadenza__c = Date.today() + 90;
        con.Z_Intervallo_di_Allert__c = '15 giorni';
        con.Z_Nome_Titolare_Impianto__c = 'NNN';
        con.Z_Cognome_Titolare_Impianto__c = 'CCC';
        insert con;

        try{
            con.AccountId = null;
            update con;
        }catch(Exception e){}

        Date dtToday = Date.today();

        //Attivazione contratto
        con.AccountId = acc.Id;
        con.Status = Cost.CONTRACT_STATUS_ATTIVATO;
        update con;

        try{
            con.StartDate = dtToday.addDays(1);
            update con;
        }catch(Exception e){}

        Contract conUpd = createContractToActivate(con);

        try{

            conUpd.Z_Data_Scadenza__c = dtToday.addDays(50);
            update conUpd;
        }catch(Exception e){}

        try{

            conUpd = createContractToActivate(con);
            conUpd.Z_Data_Acquisto__c = dtToday.addDays(10);
            update conUpd;
        }catch(Exception e){}

        try{

            conUpd = createContractToActivate(con);
            conUpd.Z_Serial_Number_UM__c = 'my new SN';
            update conUpd;
        }catch(Exception e){}

        try{

            conUpd = createContractToActivate(con);
            conUpd.Z_Codice_Prodotto__c = null;
            update conUpd;
        }catch(Exception e){}

        try{

            conUpd = createContractToActivate(con);
            conUpd.Z_Flag_Pagamento_Effettuato__c = true;
            update conUpd;
        }catch(Exception e){}

        //Tentativo di disattivazione contratto
        try{
            conUpd = createContractToExpire(con);
            conUpd.Z_Num_Intervento_I_Manut__c = '1';
            update conUpd;
        }catch(Exception e){}


        try{
            conUpd = createContractToExpire(con);
            conUpd.Z_Num_Intervento_II_Manut__c= '2';
            update conUpd;
        }catch(Exception e){}

        try{
            conUpd = createContractToExpire(con);
            conUpd.Z_Data_Prima_Manutenzione__c= dtToday;
            update conUpd;
        }catch(Exception e){}


        try{
            conUpd = createContractToExpire(con);
            conUpd.Z_Data_Seconda_Manutenzione__c= dtToday;
            update conUpd;
        }catch(Exception e){}

        try{
            conUpd = createContractToExpire(con);
            conUpd.Z_Alert_prima_Manutenzione__c= '0';
            update conUpd;
        }catch(Exception e){}

        try{
            conUpd = createContractToExpire(con);
            conUpd.Z_Alert_seconda_Manutenzione__c= '1';
            update conUpd;
        }catch(Exception e){}

        try{
            conUpd = createContractToExpire(con);
            conUpd.Z_Num_Chiamate_Sollecito__c= 10;
            update conUpd;
        }catch(Exception e){}

        try{
            conUpd = createContractToExpire(con);
            conUpd.Z_Fax_Inviato__c= true;
            update conUpd;
        }catch(Exception e){}


        try{
            conUpd = createContractToExpire(con);
            conUpd.Z_Flag_Pagamento_Effettuato__c= true;
            update conUpd;
        }catch(Exception e){}

        try{
            conUpd = createContractToExpire(con);
            conUpd.Z_Trattativa_Rinnovo_Chiusa__c= true;
            update conUpd;
        }catch(Exception e){}


        try{
            conUpd = createContractToExpire(con);
            update conUpd;
        }catch(Exception e){}

        try{
            update new Contract(Id     = con.Id,
                                Status = Cost.CONTRACT_STATUS_CESSATO);
        }catch(Exception e){}

        try{
            update new Contract(Id     = con.Id);
        }catch(Exception e){}

        Test.stopTest();
    }

    //24/01/2017:ABorsani:aggiunto per copertura trigger Contract_BU_Blocca_Modifiche_in_base_allo_Stato on Contract
    static testMethod void testClassiIMPCON_22() {

         Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Account accNoCRM = [Select Id
                            From Account
                            Where Z_IDCliente__c = :Cost.CLINONACRM and
                                    Z_Macrocategoria__c = 'CFI'];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();

        //imp.Z_Tipo_Impianto_Descr__c = 'MH - MyHome; UM - Ups Metasystem';
        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = false;
        imp.Z_Flag_Titolare_Cliente_Finale__c  = true;
        update imp;

        //Creazione modello UPS
        Z_Modello_UPS__c modUPS = creaModelloUPS();
        insert modUPS;

        // Inserisco un contratto UM
        Contract con = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con.AccountId = acc.Id;
        con.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con.Z_Prodotto__c = prd.Id;
        con.Z_Serial_Number_UM__c = 'N120C4529962';
        con.Z_Modello_UPS__c = modUPS.Id;//[Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        con.Status = Cost.CONTRACT_STATUS_BOZZA;
        con.Z_Data_Scadenza__c = Date.today() + 90;
        con.Z_Intervallo_di_Allert__c = '15 giorni';
        con.Z_Nome_Titolare_Impianto__c = 'NNN';
        con.Z_Cognome_Titolare_Impianto__c = 'CCC';
        insert con;

        //Attivazione contratto
        con.Status = Cost.CONTRACT_STATUS_ATTIVATO;
        update con;

        try{
            update new Contract(Id     = con.Id,
                                Status = Cost.CONTRACT_STATUS_CESSATO);
        }catch(Exception e){}

        try{
            update new Contract(Id     = con.Id);
        }catch(Exception e){}

        Test.stopTest();
    }

    //24/01/2017:ABorsani:aggiunto per copertura trigger Contract_BU_Verifiche_per_Attivazione on Contract
    static testMethod void testClassiIMPCON_23() {

         Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Account accNoCRM = [Select Id
                            From Account
                            Where Z_IDCliente__c = :Cost.CLINONACRM and
                                    Z_Macrocategoria__c = 'CFI'];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();

        //imp.Z_Tipo_Impianto_Descr__c = 'MH - MyHome; UM - Ups Metasystem';
        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = false;
        imp.Z_Flag_Titolare_Cliente_Finale__c  = true;
        update imp;

        //Creazione modello UPS
        Z_Modello_UPS__c modUPS = creaModelloUPS();
        insert modUPS;

        // Inserisco un contratto UM
        Contract con = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con.AccountId = acc.Id;
        con.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con.Z_Prodotto__c = prd.Id;
        con.Z_Serial_Number_UM__c = 'N120C4529962';
        con.Z_Modello_UPS__c = modUPS.Id;//[Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        con.Status = Cost.CONTRACT_STATUS_BOZZA;
        con.Z_Data_Scadenza__c = Date.today() + 90;
        con.Z_Intervallo_di_Allert__c = '15 giorni';
        con.Z_Nome_Titolare_Impianto__c = 'NNN';
        con.Z_Cognome_Titolare_Impianto__c = 'CCC';
        insert con;

        Date dtToday = Date.today();

        Contract conUpd;
        //Tentativi attivazione contratto
        try{

            conUpd = createContractToActivate(con);
            conUpd.Name = null;
            update conUpd;
        }catch(Exception e){}

        try{

            conUpd = createContractToActivate(con);
            conUpd.Z_Data_Scadenza__c = null;
            update conUpd;
        }catch(Exception e){}

        try{

            conUpd = createContractToActivate(con);
            conUpd.Z_Data_Scadenza__c = dtToday.addDays(-10);
            update conUpd;
        }catch(Exception e){}

        try{

            conUpd = createContractToActivate(con);
            conUpd.StartDate = null;
            update conUpd;
        }catch(Exception e){}

        try{

            conUpd = createContractToActivate(con);
            conUpd.Z_Codice_Prodotto__c = null;
            update conUpd;
        }catch(Exception e){}

        try{

            conUpd = createContractToActivate(con);
            conUpd.Z_Intervallo_di_Allert__c = null;
            update conUpd;
        }catch(Exception e){}

        try{

            conUpd = createContractToActivate(con);
            conUpd.Z_Intervallo_di_Allert__c = '90';
            conUpd.StartDate = dtToday;
            conUpd.Z_Data_Scadenza__c = dtToday.addDays(50);
            update conUpd;
        }catch(Exception e){}

        try{

            conUpd = createContractToActivate(con);
            conUpd.AccountId = null;
            update conUpd;
        }catch(Exception e){}

        Test.stopTest();
    }

    static Contract createContractToExpire(Contract con){

        return createContractUpd(con, Cost.CONTRACT_STATUS_SCADUTO);
    }

    static Contract createContractToActivate(Contract con){

        return createContractUpd(con, Cost.CONTRACT_STATUS_ATTIVATO);
    }

    static Contract createContractUpd(Contract con, String status){

        return  new Contract(Id    = con.Id,
                            Status = status);
    }


    // A.Franzini: 08.04.2014
    static testMethod void WS_ArticoloBySeriale(){

        /* Test CLASSI WS:
         * WS_ArticoloBySeriale
         * Callout_SerialNumber
         */
        WS_ArticoloBySeriale.SerialiPort serPort = new WS_ArticoloBySeriale.SerialiPort();
        WS_ArticoloBySeriale.getArticoloBySeriale artSer = new WS_ArticoloBySeriale.getArticoloBySeriale();
        WS_ArticoloBySeriale.inputArticoloBySeriale inputArt = new WS_ArticoloBySeriale.inputArticoloBySeriale();
        WS_ArticoloBySeriale.getArticoloBySerialeResponse artResp = new WS_ArticoloBySeriale.getArticoloBySerialeResponse();
        WS_ArticoloBySeriale.outputArticoloBySeriale outputArt = new WS_ArticoloBySeriale.outputArticoloBySeriale();

        // Chiamo il metodo sincrono per i contratti
        String serNumber = 'N12044567';
        Callout_SerialNumber.resultClass retVal = Callout_SerialNumber.WS_getArticolo_Sinc(serNumber);

        /*
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC for selMailSegnalazContratto';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '7979797979';
        acc.Z_Codice_Fiscale__c = '7979797979';
        acc.BillingStreet = 'VIA test79';
        insert acc;

        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC1 FIN for selMailSegnalazContratto';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        acc.Z_Partita_IVA__c = '9797979797';
        acc.Z_Codice_Fiscale__c = '9797979797';
        acc.BillingStreet = 'VIA test97 Fin';
        insert accFin;

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }*/

        Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Account accNoCRM = [Select Id
                            From Account
                            Where Z_IDCliente__c = :Cost.CLINONACRM and
                                    Z_Macrocategoria__c = 'CFI'];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();

        //imp.Z_Tipo_Impianto_Descr__c = 'MH - MyHome; UM - Ups Metasystem';
        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = false;
        imp.Z_Flag_Titolare_Cliente_Finale__c  = true;
        update imp;

        //Creazione modello UPS
        Z_Modello_UPS__c modUPS = creaModelloUPS();
        insert modUPS;

        // Inserisco un Contratto UM
        Contract con = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con.AccountId = acc.Id;
        con.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con.Z_Serial_Number_UM__c = 'N120C4529926';
        con.Z_Modello_UPS__c = modUPS.Id;//[Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        con.Status = 'Bozza';
        con.Z_Data_Scadenza__c = Date.today() + 90;
        con.Z_Intervallo_di_Allert__c = '15 giorni';
        con.Z_Nome_Titolare_Impianto__c = 'NNN';
        con.Z_Cognome_Titolare_Impianto__c = 'CCC';
        insert con;

        // Chiamo il metodo asincrono per i contratti
        Callout_SerialNumber.WS_getArticolo_ASinc_CONTR(serNumber, con.Id);

        // Inserisco un ticket
        Case tkt = new Case();
        Account accTkt = TestMethod_Data.createAccount();
        tkt.Z_Utente_Finale_RagSoc__c = 'Rag_Soc';
        tkt.AccountId = accTkt.Id;
        tkt.Z_Caso_Servizio__c = 'Problema Prodotto';
        tkt.Z_Caso_Oggetto__c = 'ZED BO Prevendita';
        tkt.Status = 'Da Assegnare';
        insert tkt;

        // Chiamo il metodo asincrono per i ticket
        Callout_SerialNumber.WS_getArticolo_ASinc_TKT(serNumber, tkt.Id);

        Test.stopTest();
    }

    // A.Franzini: 27.06.2014
    static testMethod void testClassiIMPCON_20() {

        /* Test CLASSE:
         * SelezionaDispositiviImpianti
         */
       /*  // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC for SelezionaDispositiviImpianti';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = 'IT11111555551';
        acc.Z_Codice_Fiscale__c = '11111555551';
        acc.BillingStreet = 'VIA test123';
        insert acc;

        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC1 FIN for createImpianto';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;

        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        acc.Z_Partita_IVA__c = '';
        acc.Z_Codice_Fiscale__c = '12234569789';
        acc.BillingStreet = 'VIA test123 Fin';
        insert accFin;

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {
            //imp.Z_Tipo_Impianto_Descr__c = 'MH - MyHome';
            insert imp;
        } catch (Exception e) {
            system.debug('ALB imp - '+e);
        }
        */

        Account acc = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accInstName];

        Account accFin = [select Id, Z_MacroCat__c
                        from Account
                        where Name=:accFinName];

        Account accNoCRM = [Select Id
                            From Account
                            Where Z_IDCliente__c = :Cost.CLINONACRM and
                                    Z_Macrocategoria__c = 'CFI'];

        Asset imp   = [select Id, Name, AccountId
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id, ProductCode
                        From Product2
                        Where IsActive = true
                        limit 1];

        Test.startTest();

        // Recupero la pagina per SelezionaDispositiviImpianti con Tipo Impianto scorretto
        PageReference pageRef0 = Page.SelezionaDispositiviImpianti;
        Test.setCurrentPage(pageRef0);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        ApexPages.currentPage().getParameters().put('tipoImp', 'UM');
        SelezionaDispositiviImpianti that0 = new SelezionaDispositiviImpianti();

        // Recupero la pagina per SelezionaDispositiviImpianti
        PageReference pageRef = Page.SelezionaDispositiviImpianti;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        ApexPages.currentPage().getParameters().put('tipoImp', 'MH');
        SelezionaDispositiviImpianti that = new SelezionaDispositiviImpianti();

        // Carico un dispositivo
        Z_Elenco_Dispositivi_Impianti__c d = new Z_Elenco_Dispositivi_Impianti__c();
        d.Name = 'XXX';
        d.Z_Tipo_Impianto__c = 'MH';
        d.Z_Codice__c = 'YYY';
        insert d;

        // Seleziono quel dispositivo - commentato per errore null object
        /*for(SelezionaDispositiviImpianti.CustomDisp dimp : that.CustomDisp) {
            dimp.selezionato = true;
            dimp.quantita = 1;
            dimp.disp = d;
        }*/

        // Applico i metodi
        that.save();
        that.cancel();

        Test.stopTest();
    }

    public static String accInstName    = 'cliente installatore';
    public static String accFinName     = 'cliente finale';

    @testSetup
    static void generateData(){

        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Nazione__c nazione = TestMethod_Data.createNazione();
        insert nazione;

        Z_Codice_Oggetto__c codOgg = TestMethod_Data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        TestMethod_Data.createCampaignCustomSetting();

        //TestMethod_Data.createIncidenze();

        //Creazione cliente installatore
        Account accInst = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        accInst.Name                    = accInstName;
        accInst.Z_Macrocategoria_BT__c  = Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accInst.Z_MacroCat__c           = Cost.MACROCAT_IQ;
        accInst.Z_Categoria_BT__c       = '100 - INSTALLATORI GENERICI';
        accInst.Z_Stato_Fatt__c         = true;
        accInst.Z_Partita_IVA__c        = 'IT01440980124';
        accInst.Z_Codice_Fiscale__c     = 'GUOTTG55C13I312H';
        insert accInst;
        WFCAFGUtilities.stop = false;

        //Creazione cliente finale
        Account accFin = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        accFin.Name                     = accFinName;
        accFin.Z_Macrocategoria_BT__c   = 'CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c            = Cost.MACROCAT_CFI;
        accFin.Z_Categoria_BT__c        = 'CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c          = false;
        accFin.Z_Partita_IVA__c         = '';
        accFin.Z_Codice_Fiscale__c      = 'GUOTTG55C13I312H';
        insert accFin;
        WFCAFGUtilities.stop = false;

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(accInst, accFin);
        insert imp;
    
        PRG_RecordTypeID__c prgRT = TestMethod_Data.createPRGRecTypeId();
        insert prgRT;
        
        //Creazione Prodotto
        String prodCode = String.valueOf((Math.random()*10000000));
        Product2 prd = TestMethod_Data.createProdotto('prod name', prodCode, true);
        insert prd;

        //Creazione servizio prodotto per ODS "UM - Contratti"
        Z_ServizioProdotto__c servProd = TestMethod_Data.createServizioProdotto(prd, prd);
        insert servProd;

        //Aggiunta prodotto a listino STD ed RR
        Id stdPBId = Test.getStandardPricebookId();
        PricebookEntry pbe = TestMethod_Data.createPricebookEntry(new Pricebook2(Id=stdPBId), prd);
//        insert pbe;

        //Creazione listino RR
        Pricebook2 pbRR = TestMethod_Data.createPricebook(Cost.LISTINO_RR+1);
        insert pbRR;

        pbe = TestMethod_Data.createPricebookEntry(pbRR, prd);
        insert pbe;

        //Creazione custom setting Email__c
        TestMethod_Data.createEmailCustomSetting();

        //Creazione custom setting
        Casi__c casiCS = TestMethod_Data.createCasiCustomSetting();

        //Valorizzazione oggetto per chiusura tkt
        String subjTkt = 'subj';
        casiCS.TktOggUMAssOnSiteFG__c   = subjTkt;
        casiCS.TktOggUMContratti__c     = subjTkt;
        casiCS.TktOggUMAssTec__c        = subjTkt;
        casiCS.TktOggUMExchange__c      = subjTkt;
        casiCS.TktOggUMIntVerTec__c     = subjTkt;
        casiCS.TktOggUMMesInFun__c      = subjTkt;
        casiCS.TktOggUMRipar__c         = subjTkt;
        casiCS.TktOggUMSostFG__c        = subjTkt;
        casiCS.TktOggUMVisManPrev__c    = subjTkt;
        casiCS.TktOggMHIntervCAT__c     = subjTkt;
        casiCS.TktOggUMAssistSiteGar__c = subjTkt;
        casiCS.TktOggSTTerz__c          = subjTkt;
        casiCS.TktOggMHEstGar__c        = subjTkt;

        insert casiCS;

        //Creazione account NON a CRM
        Account accNoCRM                = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        accNoCRM.Z_Macrocategoria__c    = Cost.MACROCAT_CFI;
        accNoCRM.Name                   = 'acc Non a CRM';

        //Creazione account Bticino
        Account accBT   = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        accBT.Name      = 'acc BT';
        insert new List<Account>{accNoCRM, accBT};
        WFCAFGUtilities.stop = false;

        //Imposto l'id cliente dell'installatore generico e del cliente BT
        accNoCRM.Z_IDCliente__c     = Cost.CLINONACRM;
        accBT.Z_IDCliente__c        = Cost.IDClienteBT;
        update new List<Account>{accNoCRM, accBT};
        WFCAFGUtilities.stop = false;

        Account accTest = [select Id, Z_IDCliente__c, Z_Macrocategoria__c
                     from Account
                     where Id= :accNoCRM.Id];
        System.debug('$$$ accTest '+accTest);

        //Generazione custom setting per ogni tipo ODS
        List<Elenco_Articoli_per_Tipo_Ods__c> listEATO = new List<Elenco_Articoli_per_Tipo_Ods__c>();

        Elenco_Articoli_per_Tipo_Ods__c eato = TestMethod_Data.createElencoArticoliTipoODS(Cost.ODS_TIPOSERV_MH_INTCAT);
        eato.Z_Articolo_per_Tipo_Ods__c = prd.ProductCode;
        listEATO.add(eato);

        eato = TestMethod_Data.createElencoArticoliTipoODS(Cost.ODS_TIPOSERV_UM_ASSONSITEFG);
        eato.Z_Articolo_per_Tipo_Ods__c = prd.ProductCode;
        listEATO.add(eato);

        eato = TestMethod_Data.createElencoArticoliTipoODS(Cost.ODS_TIPOSERV_UM_ASSONSITEGAR);
        eato.Z_Articolo_per_Tipo_Ods__c = prd.ProductCode;
        listEATO.add(eato);

        eato = TestMethod_Data.createElencoArticoliTipoODS(Cost.ODS_TIPOSERV_UM_ASSTECN);
        eato.Z_Articolo_per_Tipo_Ods__c = OrdServController.elencoArtODS_SELART;
        listEATO.add(eato);

        eato = TestMethod_Data.createElencoArticoliTipoODS(Cost.ODS_TIPOSERV_UM_CONTRATTI);
        eato.Z_Articolo_per_Tipo_Ods__c = OrdServController.elencoArtODS_SELART;
        listEATO.add(eato);

        eato = TestMethod_Data.createElencoArticoliTipoODS(Cost.ODS_TIPOSERV_UM_EXC);
        eato.Z_Articolo_per_Tipo_Ods__c = OrdServController.elencoArtODS_NOART;
        listEATO.add(eato);

        eato = TestMethod_Data.createElencoArticoliTipoODS(Cost.ODS_TIPOSERV_UM_INTVERTECN);
        eato.Z_Articolo_per_Tipo_Ods__c = prd.ProductCode;
        listEATO.add(eato);

        eato = TestMethod_Data.createElencoArticoliTipoODS(Cost.ODS_TIPOSERV_UM_MESINFUNZ);
        eato.Z_Articolo_per_Tipo_Ods__c = OrdServController.elencoArtODS_SELART;
        listEATO.add(eato);

        eato = TestMethod_Data.createElencoArticoliTipoODS(Cost.ODS_TIPOSERV_UM_RIPARAZ);
        eato.Z_Articolo_per_Tipo_Ods__c = prd.ProductCode;
        listEATO.add(eato);

        eato = TestMethod_Data.createElencoArticoliTipoODS(Cost.ODS_TIPOSERV_UM_SOSTFG);
        eato.Z_Articolo_per_Tipo_Ods__c = OrdServController.elencoArtODS_NOART;
        listEATO.add(eato);

        eato = TestMethod_Data.createElencoArticoliTipoODS(Cost.ODS_TIPOSERV_UM_VISMANPREV);
        eato.Z_Articolo_per_Tipo_Ods__c = prd.ProductCode;
        listEATO.add(eato);

        eato = TestMethod_Data.createElencoArticoliTipoODS(Cost.ODS_TIPOSERV_ST_TERZ);
        eato.Z_Articolo_per_Tipo_Ods__c = OrdServController.elencoArtODS_SELART;
        listEATO.add(eato);

        insert listEATO;

        UserPermission__c upCS = TestMethod_Data.createUserPermissionCS();
        upCS.Z_BypassDisattivaTrigger__c = true;
        insert upCS;

        Z_Qualifica_Contatto__c qc = TestMethod_Data.createQualificaContatto('TITOLARE');
        insert qc;

    }

    @IsTest
    public static void insertCS(){

        Id standardPricebookId = Test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;
    }
}