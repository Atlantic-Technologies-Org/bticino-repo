@IsTest
private class Test_Ordini_di_Servizio_Classi {

    /* ****************************************** *
     * Test delle CLASSI degli Ordini di Servizio *
     * ****************************************** */

    //AlbertoF:30.07.2014
    //Copre la classe OrdServController
    static testMethod void OrdServCtrl_DaImpianto() {

        Account acc = [SELECT Id, Z_MacroCat__c
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id
                FROM Asset
                LIMIT 1];

        // Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
                FROM Product2
                WHERE IsActive = TRUE
                LIMIT 1];

        // Recupero la pagina partendo dall'impianto
        PageReference pageRef = Page.creaOrdServizio;
        Test.setCurrentPage(pageRef);

        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put(OrdServController.paramImpId, imp.Id);
        mapParams.put(OrdServController.paramTktId, null);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_OrdineServizio__c());
        OrdServController that = new OrdServController(stdCtrl);
        //Salvataggio bloccato per articolo BT non impostato
        that.Save();

        that = new OrdServController(stdCtrl);
        that.newOrdServizio.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_EXC;
        //Copertura eccezione per SN obbligatorio nel trigger OrdServizio_BI_BU_BD_Controlli_e_Impostazioni
        that.Save();

        Test.startTest();
        Test.setMock(WebServiceMock.class, new Mock_WebService());

        //Specifico SN per eludere regola nel trigger OrdServizio_BI_BU_BD_Controlli_e_Impostazioni
        that.newOrdServizio.Z_Serial_Number__c = 'O31M103773';

        //Copertura logica Z_Stesso_Indirizzo_Richiedente__c
        that.newOrdServizio.Z_Stesso_Indirizzo_Richiedente__c = true;

        //Valorizzo il prodotto che il WS mi restituirà
        Mock_WebService.listProdWsSer.add(prd);

        //Simulo la restituzione di due prodotti anziché uno solo
        Mock_WebService.wsArtSerMoreProdRes = true;
        that.Save();

        //Simulo la restituzione di un solo prodotto
        Mock_WebService.wsArtSerMoreProdRes = false;
        that.Save();

        //Copertura metodi vari
        that.Fatturazione();
        that.cancel();

        //Nuovo accesso alla pagina senza provenire da impianto nè tkt, affinché
        //  Z_Provenienza__c = Cost.ODS_PROVENIENZA_CLIFTC
        mapParams.clear();
        that = new OrdServController(stdCtrl);

        //Copertura caso senza parametri
        that.cancel();

        Test.stopTest();
    }

    //13/09/2016:ABorsani: creato metodo
    static testMethod void OrdServCtrl_DaImpiantoDiversoInd() {

        Account acc = [SELECT Id, Z_MacroCat__c
                FROM Account
                WHERE Name=:accInstName];

        //Rimuovo il flag di indirizzo uguale
        Asset imp   = [SELECT Id, Z_Flag_Stesso_Indirizzo_Proprietario__c
                FROM Asset
                LIMIT 1];

        imp.Z_Flag_Stesso_Indirizzo_Proprietario__c = false;
        update imp;

        // Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
                FROM Product2
                WHERE IsActive = TRUE
                LIMIT 1];

        Test.startTest();

        // Recupero la pagina partendo dall'impianto
        PageReference pageRef = Page.creaOrdServizio;
        Test.setCurrentPage(pageRef);

        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put(OrdServController.paramImpId, imp.Id);
        mapParams.put(OrdServController.paramTktId, null);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_OrdineServizio__c());
        OrdServController that = new OrdServController(stdCtrl);

        Test.stopTest();
    }

    //13/09/2016:ABorsani: creato metodo per copertura generazione ODS da contratto
    static testMethod void OrdServCtrl_DaImpiantoContratto() {

        Account acc = [SELECT Id, Z_MacroCat__c
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id, Name, AccountId
                FROM Asset
                LIMIT 1];

        // Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
                FROM Product2
                WHERE IsActive = TRUE
                LIMIT 1];

        Test.startTest();

        //Creazione contratto
        Contract contr = TestMethod_Data.createContrattoInst(imp, '');
        contr.Z_Serial_Number_UM__c = 'N120C45266';
        insert contr;

        // Recupero la pagina partendo dal contratto DISATTIVO, per copertura codice
        PageReference pageRef = Page.creaOrdServizio;
        Test.setCurrentPage(pageRef);

        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put(OrdServController.paramContrId, contr.Id);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_OrdineServizio__c());
        OrdServController that = new OrdServController(stdCtrl);

        //Attivazione contratto
        contr.Status                = Cost.CONTRACT_STATUS_ATTIVATO;
        contr.Z_Codice_Prodotto__c  = prd.Id;
        contr.Z_Prodotto__c         = prd.Id;
        update contr;

        //Accesso alla pagina con contratto ATTIVO, per copertura codice
        that = new OrdServController(stdCtrl);

        Test.stopTest();
    }

    //Copertura classe OrdServController per "UM - Contratti" per caso senza
    //prodotto servizio
    static testMethod void OrdServCtrl_DaTkt_UMContrNegativo() {

        Account acc = [SELECT Id, Z_MacroCat__c
                FROM Account
                WHERE Name=:accInstName];

        //Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
                FROM Product2
                WHERE IsActive = TRUE
                LIMIT 1];

        //Rimozione servizio prodotto
        delete [SELECT Id
                FROM Z_ServizioProdotto__c];

        Test.startTest();

        // Recupero la pagina partendo dal tkt
        PageReference pageRef = Page.creaOrdServizio;
        Test.setCurrentPage(pageRef);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_OrdineServizio__c());
        OrdServController that = new OrdServController(stdCtrl);

        //Copertura ws estrazione articoli da seriale
        Test.setMock(WebServiceMock.class, new Mock_WebService());
        that.newOrdServizio.Z_Serial_Number__c = 'O31M103773';
        that.newOrdServizio.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_CONTRATTI;

        //Valorizo il prodotto che il WS mi restituirà
        Mock_WebService.listProdWsSer.add(prd);

        //Simulo la restituzione di due prodotti anziché uno solo
        Mock_WebService.wsArtSerMoreProdRes = true;
        that.productsFromSerialNumber();

        //Simulo la restituzione di un solo prodotto
        that.productsFromSerialNumber();

        //Specifico articolo BT valido
        that.newOrdServizio.Z_Selezione_Articolo_Servizio__c = prd.ProductCode;

        //Scorro i servizi
        List<OrdServController.productWrapper> listServ = that.productList;
        //Seleziono i servizi
        for(OrdServController.productWrapper pw: listServ)
            pw.selected     = true;

        //Mancanza servizio prodotto
        that.Save();

        Test.stopTest();
    }

    //Copertura controllore della classe OrdServController
    static testMethod void OrdServCtrl_DaTkt_Contratto(){

        Account acc = [SELECT Id, Z_MacroCat__c
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id, Name, AccountId
                FROM Asset
                LIMIT 1];

        //Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
                FROM Product2
                WHERE IsActive = TRUE
                LIMIT 1];

        //Creazione contratto
        Contract contr = TestMethod_Data.createContrattoInst(imp, Cost.ODS_TIPOSERV_ST_TERZ);
        insert contr;

        //Aggiornamento contratto e prodotto per l'attivazione
        contr.Status = Cost.CONTRACT_STATUS_ATTIVATO;
        contr.Z_Codice_Prodotto__c = prd.Id;
        update contr;

        Test.startTest();

        // Creo un TKT
        Case tkt                    = TestMethod_Data.createCase();
        tkt.AccountId               = acc.Id;
        tkt.Z_Articolo_BT__c        = prd.Id;
        tkt.Z_Codice_Contratto__c   = contr.Name;
        insert tkt;

        // Recupero la pagina partendo dal tkt
        PageReference pageRef = Page.creaOrdServizio;
        Test.setCurrentPage(pageRef);

        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put(OrdServController.paramImpId, null);
        mapParams.put(OrdServController.paramTktId, tkt.Id);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_OrdineServizio__c());
        OrdServController that = new OrdServController(stdCtrl);

        Test.stopTest();
    }

    //Copertura controllore della classe OrdServController
    static testMethod void OrdServCtrl_DaTkt_ArtBT(){

        Account acc = [SELECT Id, Z_MacroCat__c
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id, Name, AccountId
                FROM Asset
                LIMIT 1];

        //Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
                FROM Product2
                WHERE IsActive = TRUE
                LIMIT 1];

        Test.startTest();

        // Creo un TKT
        Case tkt                    = TestMethod_Data.createCase();
        tkt.AccountId               = acc.Id;
        tkt.Z_Articolo_BT__c        = prd.Id;
        insert tkt;

        // Recupero la pagina partendo dal tkt
        PageReference pageRef = Page.creaOrdServizio;
        Test.setCurrentPage(pageRef);

        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put(OrdServController.paramImpId, null);
        mapParams.put(OrdServController.paramTktId, tkt.Id);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_OrdineServizio__c());
        OrdServController that = new OrdServController(stdCtrl);

        Test.stopTest();
    }

    //Copertura classi OrdServController e previewDocOdsController per "UM - Contratti"
    static testMethod void OrdServCtrl_DaTkt_UMContr() {

        Account acc = [SELECT Id, Z_MacroCat__c
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id
                FROM Asset
                LIMIT 1];

        //Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
                FROM Product2
                WHERE IsActive = TRUE
                LIMIT 1];

        // Creo un TKT
        Case tkt        = TestMethod_Data.createCase();
        tkt.AccountId   = acc.Id;
        insert tkt;

        Test.startTest();

        // Recupero la pagina partendo dal tkt
        PageReference pageRef = Page.creaOrdServizio;
        Test.setCurrentPage(pageRef);
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();

        mapParams.put(OrdServController.paramImpId, null);
        mapParams.put(OrdServController.paramTktId, tkt.Id);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_OrdineServizio__c());
        OrdServController that = new OrdServController(stdCtrl);

        //Copertura ws estrazione articoli da seriale
        Test.setMock(WebServiceMock.class, new Mock_WebService());
        that.newOrdServizio.Z_Serial_Number__c = 'O31M103773';
        that.newOrdServizio.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_CONTRATTI;

        //Valorizo il prodotto che il WS mi restituirà
        Mock_WebService.listProdWsSer.add(prd);

        //Simulo la restituzione di due prodotti anziché uno solo
        Mock_WebService.wsArtSerMoreProdRes = true;
        that.productsFromSerialNumber();

        //Simulo la restituzione di un solo prodotto
        Mock_WebService.wsArtSerMoreProdRes = false;
        that.productsFromSerialNumber();

        //Riesecuzione metodo per copertura rimozione prodotti selezionati
        that.productsFromSerialNumber();

        //Copertura mancanza selezione articolo BT per modalità SELART
        that.Save();

        //Specifico articolo BT inesistente
        that.newOrdServizio.Z_Selezione_Articolo_Servizio__c = 'my fake code';
        that.Save();

        //Specifico articolo BT valido
        that.newOrdServizio.Z_Selezione_Articolo_Servizio__c = prd.ProductCode;

        //Servizio NON selezionato
        that.Save();

        //Scorro i servizi
        List<OrdServController.productWrapper> listServ = that.productList;
        //Rimuovo prezzo e li seleziono
        for(OrdServController.productWrapper pw: listServ){
            pw.salesPrice   = null;
            pw.selected     = true;
        }

        //Copertura caso con servizi a prezzi nulli
        that.calcSelectedProduct();
        that.Save();

        //Imposto prezzi valido
        for(OrdServController.productWrapper pw: listServ){
            pw.salesPrice   = 2;
            pw.selected     = true;
        }

        //Chiusura tkt per "UM - Contratti"
        that.calcSelectedProduct();
        that.Save();

        that.getSelectedProducts();

        //Copertura classe previewDocOdsController
        mapParams = ApexPages.currentPage().getParameters();
        mapParams.put('id', that.newOrdServizio.Id);
        previewDocOdsController pdoc = new previewDocOdsController();

        Test.stopTest();
    }

    //Copertura classe OrdServController e previewDocOdsController per "UM - Contratti Assistenza Tecnica"
    static testMethod void OrdServCtrl_DaTkt_UMAssistTecn() {

        Account acc = [SELECT Id, Z_MacroCat__c
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id
                FROM Asset
                LIMIT 1];

        //Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
                FROM Product2
                WHERE IsActive = TRUE
                LIMIT 1];

        // Creo un TKT
        Case tkt        = TestMethod_Data.createCase();
        tkt.AccountId   = acc.Id;
        insert tkt;

        Test.startTest();

        // Recupero la pagina partendo dal tkt
        PageReference pageRef = Page.creaOrdServizio;
        Test.setCurrentPage(pageRef);
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();

        mapParams.put(OrdServController.paramImpId, null);
        mapParams.put(OrdServController.paramTktId, tkt.Id);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_OrdineServizio__c());
        OrdServController that = new OrdServController(stdCtrl);

        //Copertura ws estrazione articoli da seriale
        Test.setMock(WebServiceMock.class, new Mock_WebService());
        that.newOrdServizio.Z_Serial_Number__c = 'O31M103773';

        //Simulo la restituzione di un solo prodotto
        Mock_WebService.listProdWsSer.add(prd);
        that.newOrdServizio.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_ASSTECN;
        that.productsFromSerialNumber();

        //Specifico articolo BT valido
        that.newOrdServizio.Z_Selezione_Articolo_Servizio__c = prd.ProductCode;

        //Chiusura tkt per "UM - Contratti Assistenza Tecnica"
        that.Save();

        //Copertura classe previewDocOdsController
        mapParams = ApexPages.currentPage().getParameters();
        mapParams.put('id', that.newOrdServizio.Id);
        //Per questo ODS manca l'importo
        previewDocOdsController pdoc = new previewDocOdsController();

        //Estrazione riga ods e valorizzazione importo
        List<Z_RigaOrdineServizio__c> listRigaODS = [SELECT Id, Z_Importo__c
                FROM Z_RigaOrdineServizio__c
                WHERE Z_Ordine_di_servizio__c=:that.newOrdServizio.Id];

        listRigaODS[0].Z_Importo__c = 100;
        update listRigaODS;

        //Ripetizione operazione
        pdoc = new previewDocOdsController();

        Test.stopTest();
    }

    //Copertura classe OrdServController e previewDocOdsController per "UM - Messa in Funzione"
    static testMethod void OrdServCtrl_DaTkt_UMMessaFunz() {

        Account acc = [SELECT Id, Z_MacroCat__c
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id
                FROM Asset
                LIMIT 1];

        //Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
                FROM Product2
                WHERE IsActive = TRUE
                LIMIT 1];

        // Creo un TKT
        Case tkt        = TestMethod_Data.createCase();
        tkt.AccountId   = acc.Id;
        insert tkt;

        Test.startTest();

        // Recupero la pagina partendo dal tkt
        PageReference pageRef = Page.creaOrdServizio;
        Test.setCurrentPage(pageRef);
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();

        mapParams.put(OrdServController.paramImpId, null);
        mapParams.put(OrdServController.paramTktId, tkt.Id);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_OrdineServizio__c());
        OrdServController that = new OrdServController(stdCtrl);

        //Copertura ws estrazione articoli da seriale
        Test.setMock(WebServiceMock.class, new Mock_WebService());
        that.newOrdServizio.Z_Serial_Number__c = 'O31M103773';

        //Simulo la restituzione di un solo prodotto
        Mock_WebService.listProdWsSer.add(prd);
        that.newOrdServizio.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_MESINFUNZ;
        that.productsFromSerialNumber();

        //Specifico articolo BT valido
        that.newOrdServizio.Z_Selezione_Articolo_Servizio__c = prd.ProductCode;

        //Chiusura tkt per "UM - Messa in Funzione"
        that.Save();

        //Copertura classe previewDocOdsController
        mapParams = ApexPages.currentPage().getParameters();
        mapParams.put('id', that.newOrdServizio.Id);
        //Per questo ODS manca l'importo
        previewDocOdsController pdoc = new previewDocOdsController();

        //Estrazione riga ods e valorizzazione importo
        List<Z_RigaOrdineServizio__c> listRigaODS = [SELECT Id, Z_Importo__c
                FROM Z_RigaOrdineServizio__c
                WHERE Z_Ordine_di_servizio__c=:that.newOrdServizio.Id];

        listRigaODS[0].Z_Importo__c = 100;
        update listRigaODS;

        //Ripetizione operazione
        pdoc = new previewDocOdsController();

        Test.stopTest();
    }

    //Copertura classe OrdServController per "MH - Intervento CAT"
    static testMethod void OrdServCtrl_DaTkt_MHCAT() {

        Account acc = [SELECT Id, Z_MacroCat__c
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id
                FROM Asset
                LIMIT 1];

        //Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
                FROM Product2
                WHERE IsActive = TRUE
                LIMIT 1];

        // Creo un TKT
        Case tkt        = TestMethod_Data.createCase();
        tkt.AccountId   = acc.Id;
        insert tkt;

        Test.startTest();

        // Recupero la pagina partendo dal tkt
        PageReference pageRef = Page.creaOrdServizio;
        Test.setCurrentPage(pageRef);
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();

        mapParams.put(OrdServController.paramImpId, null);
        mapParams.put(OrdServController.paramTktId, tkt.Id);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_OrdineServizio__c());
        OrdServController that = new OrdServController(stdCtrl);

        //Copertura ws estrazione articoli da seriale
        Test.setMock(WebServiceMock.class, new Mock_WebService());
        that.newOrdServizio.Z_Serial_Number__c = 'O31M103773';

        //Simulo la restituzione di un solo prodotto
        Mock_WebService.listProdWsSer.add(prd);
        that.newOrdServizio.Z_TipoServizio__c = Cost.ODS_TIPOSERV_MH_INTCAT;
        that.productsFromSerialNumber();

        //Chiusura tkt per "MH - Intervento CAT"
        that.Save();

        Test.stopTest();
    }

    //Copertura classe OrdServController e previewDocOdsController per "UM - Exchange"
    static testMethod void OrdServCtrl_DaTkt_UMEXCH() {

        Account acc = [SELECT Id, Z_MacroCat__c
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id
                FROM Asset
                LIMIT 1];

        //Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
                FROM Product2
                WHERE IsActive = TRUE
                LIMIT 1];

        // Creo un TKT
        Case tkt        = TestMethod_Data.createCase();
        tkt.AccountId   = acc.Id;
        insert tkt;

        Test.startTest();

        // Recupero la pagina partendo dal tkt
        PageReference pageRef = Page.creaOrdServizio;
        Test.setCurrentPage(pageRef);
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();

        mapParams.put(OrdServController.paramImpId, null);
        mapParams.put(OrdServController.paramTktId, tkt.Id);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_OrdineServizio__c());
        OrdServController that = new OrdServController(stdCtrl);

        //Copertura ws estrazione articoli da seriale
        Test.setMock(WebServiceMock.class, new Mock_WebService());
        that.newOrdServizio.Z_Serial_Number__c = 'O31M103773';

        //Simulo la restituzione di un solo prodotto
        Mock_WebService.listProdWsSer.add(prd);
        that.newOrdServizio.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_EXC;
        that.productsFromSerialNumber();

        //Chiusura tkt per "UM - Exchange"
        that.Save();

        //Copertura classe previewDocOdsController
        mapParams = ApexPages.currentPage().getParameters();
        mapParams.put('id', that.newOrdServizio.Id);
        //Per questo ODS manca il prodotto sulla riga
        previewDocOdsController pdoc = new previewDocOdsController();

        //Estrazione riga ods e valorizzazione prodotto
        List<Z_RigaOrdineServizio__c> listRigaODS = [SELECT Id, Z_Prodotto__c
                FROM Z_RigaOrdineServizio__c
                WHERE Z_Ordine_di_servizio__c=:that.newOrdServizio.Id];

        listRigaODS[0].Z_Prodotto__c = prd.Id;
        update listRigaODS;

        //Ripetizione operazione
        pdoc = new previewDocOdsController();

        Test.stopTest();
    }

    //Copertura classe OrdServController e previewDocOdsController per "PT - Assistenza tecnica"
    static testMethod void OrdServCtrl_DaTkt_PTAssistTec() {

        Account acc = [SELECT Id, Z_MacroCat__c
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id
                FROM Asset
                LIMIT 1];

        //Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
                FROM Product2
                WHERE IsActive = TRUE
                LIMIT 1];

        // Creo un TKT
        Case tkt        = TestMethod_Data.createCase();
        tkt.AccountId   = acc.Id;
        insert tkt;

        Test.startTest();

        // Recupero la pagina partendo dal tkt
        PageReference pageRef = Page.creaOrdServizio;
        Test.setCurrentPage(pageRef);
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();

        mapParams.put(OrdServController.paramImpId, null);
        mapParams.put(OrdServController.paramTktId, tkt.Id);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_OrdineServizio__c());
        OrdServController that = new OrdServController(stdCtrl);

        //Copertura ws estrazione articoli da seriale
        Test.setMock(WebServiceMock.class, new Mock_WebService());
        that.newOrdServizio.Z_Serial_Number__c = 'O31M103773';

        //Simulo la restituzione di un solo prodotto
        Mock_WebService.listProdWsSer.add(prd);
        that.newOrdServizio.Z_TipoServizio__c = Cost.ODS_TIPOSERV_PTASSTEC;
        that.productsFromSerialNumber();

        //Chiusura tkt per "PT - Assistenza Tecnica"
        that.Save();

        //Copertura classe previewDocOdsController
        mapParams = ApexPages.currentPage().getParameters();
        mapParams.put('id', that.newOrdServizio.Id);

        //Per questo ODS manca il prodotto sulla riga
        previewDocOdsController pdoc = new previewDocOdsController();

        //Estrazione riga ods e valorizzazione prodotto
        List<Z_RigaOrdineServizio__c> listRigaODS = [SELECT Id, Z_Prodotto__c
                FROM Z_RigaOrdineServizio__c
                WHERE Z_Ordine_di_servizio__c=:that.newOrdServizio.Id];

        listRigaODS[0].Z_Prodotto__c = prd.Id;
        update listRigaODS;

        //Ripetizione operazione
        pdoc = new previewDocOdsController();

        //Impostazione flag combo per obbligatorietà
        update new Z_OrdineServizio__c(Id			=	that.newOrdServizio.Id,
                Z_Combo__c	=	true);

        pdoc = new previewDocOdsController();
        System.assert(pdoc.error, 'Atteso errore per obbligatorietà importo contratto e ricambi');

        listRigaODS[0].Z_ImportoContratto__c	=	1;
        listRigaODS[0].Z_Importo_ricambi__c		=	1;
        update listRigaODS;
        //

        pdoc = new previewDocOdsController();
        System.assert(!pdoc.error, 'Nessun errore atteso: verificare all\'interno del codice');

        Test.stopTest();
    }

    //Copertura classe OrdServController e previewDocOdsController per "PT - Messa in funzione"
    static testMethod void OrdServCtrl_DaTkt_PTMessaFunz() {

        Account acc = [SELECT Id, Z_MacroCat__c
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id
                FROM Asset
                LIMIT 1];

        //Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
                FROM Product2
                WHERE IsActive = TRUE
                LIMIT 1];

        // Creo un TKT
        Case tkt        = TestMethod_Data.createCase();
        tkt.AccountId   = acc.Id;
        insert tkt;

        Test.startTest();

        // Recupero la pagina partendo dal tkt
        PageReference pageRef = Page.creaOrdServizio;
        Test.setCurrentPage(pageRef);
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();

        mapParams.put(OrdServController.paramImpId, null);
        mapParams.put(OrdServController.paramTktId, tkt.Id);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_OrdineServizio__c());
        OrdServController that = new OrdServController(stdCtrl);

        //Copertura ws estrazione articoli da seriale
        Test.setMock(WebServiceMock.class, new Mock_WebService());
        that.newOrdServizio.Z_Serial_Number__c = 'O31M103773';

        //Simulo la restituzione di un solo prodotto
        Mock_WebService.listProdWsSer.add(prd);
        that.newOrdServizio.Z_TipoServizio__c = Cost.ODS_TIPOSERV_PTMESSFUNZ;
        that.productsFromSerialNumber();

        //Chiusura tkt per "PT - Messa in funzione"
        that.Save();

        //Copertura classe previewDocOdsController
        mapParams = ApexPages.currentPage().getParameters();
        mapParams.put('id', that.newOrdServizio.Id);

        //Per questo ODS manca il prodotto sulla riga
        previewDocOdsController pdoc = new previewDocOdsController();

        //Estrazione riga ods e valorizzazione prodotto
        List<Z_RigaOrdineServizio__c> listRigaODS = [SELECT Id, Z_Prodotto__c
                FROM Z_RigaOrdineServizio__c
                WHERE Z_Ordine_di_servizio__c=:that.newOrdServizio.Id];

        listRigaODS[0].Z_Prodotto__c = prd.Id;
        update listRigaODS;

        //Ripetizione operazione
        pdoc = new previewDocOdsController();

        //Impostazione flag combo per obbligatorietà
        update new Z_OrdineServizio__c(Id			=	that.newOrdServizio.Id,
                Z_Combo__c	=	true);

        pdoc = new previewDocOdsController();
        System.assert(pdoc.error, 'Atteso errore per obbligatorietà importo contratto e ricambi');

        listRigaODS[0].Z_ImportoContratto__c	=	1;
        listRigaODS[0].Z_Importo_ricambi__c		=	1;
        update listRigaODS;
        //

        pdoc = new previewDocOdsController();
        System.assert(!pdoc.error, 'Nessun errore atteso: verificare all\'interno del codice');

        Test.stopTest();
    }

    //Copertura classe OrdServController e previewDocOdsController per "UM - Sostituzione F.G."
    static testMethod void OrdServCtrl_DaTkt_UMSostFG() {

        Account acc = [SELECT Id, Z_MacroCat__c
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id
                FROM Asset
                LIMIT 1];

        //Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
                FROM Product2
                WHERE IsActive = TRUE
                LIMIT 1];

        // Creo un TKT
        Case tkt        = TestMethod_Data.createCase();
        tkt.AccountId   = acc.Id;
        insert tkt;

        Test.startTest();

        // Recupero la pagina partendo dal tkt
        PageReference pageRef = Page.creaOrdServizio;
        Test.setCurrentPage(pageRef);
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();

        mapParams.put(OrdServController.paramImpId, null);
        mapParams.put(OrdServController.paramTktId, tkt.Id);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_OrdineServizio__c());
        OrdServController that = new OrdServController(stdCtrl);

        //Copertura ws estrazione articoli da seriale
        Test.setMock(WebServiceMock.class, new Mock_WebService());
        that.newOrdServizio.Z_Serial_Number__c = 'O31M103773';

        //Simulo la restituzione di un solo prodotto
        Mock_WebService.listProdWsSer.add(prd);
        that.newOrdServizio.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_SOSTFG;
        that.productsFromSerialNumber();

        //Chiusura tkt per "UM - Sostituzione F.G."
        that.Save();

        //Copertura classe previewDocOdsController
        mapParams = ApexPages.currentPage().getParameters();
        mapParams.put('id', that.newOrdServizio.Id);
        //Per questo ODS manca il prodotto e l'importo
        previewDocOdsController pdoc = new previewDocOdsController();

        //Estrazione riga ods e valorizzazione prodotto e importo
        List<Z_RigaOrdineServizio__c> listRigaODS = [SELECT Id, Z_Prodotto__c, Z_Importo__c
                FROM Z_RigaOrdineServizio__c
                WHERE Z_Ordine_di_servizio__c=:that.newOrdServizio.Id];

        listRigaODS[0].Z_Prodotto__c    = prd.Id;
        listRigaODS[0].Z_Importo__c     = 100;
        update listRigaODS;

        //Ripetizione operazione
        pdoc = new previewDocOdsController();

        Test.stopTest();
    }

    //Copertura classe OrdServController e previewDocOdsController per "UM - Assistenza on Site F.G."
    static testMethod void OrdServCtrl_DaTkt_UMAssFuoriGar() {

        Account acc = [SELECT Id, Z_MacroCat__c
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id
                FROM Asset
                LIMIT 1];

        //Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
                FROM Product2
                WHERE IsActive = TRUE
                LIMIT 1];

        // Creo un TKT
        Case tkt        = TestMethod_Data.createCase();
        tkt.AccountId   = acc.Id;
        insert tkt;

        Test.startTest();

        // Recupero la pagina partendo dal tkt
        PageReference pageRef = Page.creaOrdServizio;
        Test.setCurrentPage(pageRef);
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();

        mapParams.put(OrdServController.paramImpId, null);
        mapParams.put(OrdServController.paramTktId, tkt.Id);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_OrdineServizio__c());
        OrdServController that = new OrdServController(stdCtrl);

        //Copertura ws estrazione articoli da seriale
        Test.setMock(WebServiceMock.class, new Mock_WebService());
        that.newOrdServizio.Z_Serial_Number__c = 'O31M103773';

        //Simulo la restituzione di un solo prodotto
        Mock_WebService.listProdWsSer.add(prd);
        that.newOrdServizio.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_ASSONSITEFG;
        that.productsFromSerialNumber();

        //Chiusura tkt per "UM - Assistenza on Site F.G."
        that.Save();

        //Copertura classe previewDocOdsController
        mapParams = ApexPages.currentPage().getParameters();
        mapParams.put('id', that.newOrdServizio.Id);
        //Per questo ODS manca l'importo
        previewDocOdsController pdoc = new previewDocOdsController();

        //Estrazione riga ods e valorizzazione importo
        List<Z_RigaOrdineServizio__c> listRigaODS = [SELECT Id, Z_Importo__c
                FROM Z_RigaOrdineServizio__c
                WHERE Z_Ordine_di_servizio__c=:that.newOrdServizio.Id];

        listRigaODS[0].Z_Importo__c     = 100;
        update listRigaODS;

        //Ripetizione operazione
        pdoc = new previewDocOdsController();

        Test.stopTest();
    }

    //Copertura classe OrdServController epreviewDocOdsController per "UM - Intervento per Verifica Tecnica"
    static testMethod void OrdServCtrl_DaTkt_UMIntVerTecn() {

        Account acc = [SELECT Id, Z_MacroCat__c
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id
                FROM Asset
                LIMIT 1];

        //Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
                FROM Product2
                WHERE IsActive = TRUE
                LIMIT 1];

        // Creo un TKT
        Case tkt        = TestMethod_Data.createCase();
        tkt.AccountId   = acc.Id;
        insert tkt;

        Test.startTest();

        // Recupero la pagina partendo dal tkt
        PageReference pageRef = Page.creaOrdServizio;
        Test.setCurrentPage(pageRef);
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();

        mapParams.put(OrdServController.paramImpId, null);
        mapParams.put(OrdServController.paramTktId, tkt.Id);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_OrdineServizio__c());
        OrdServController that = new OrdServController(stdCtrl);

        //Copertura ws estrazione articoli da seriale
        Test.setMock(WebServiceMock.class, new Mock_WebService());
        that.newOrdServizio.Z_Serial_Number__c = 'O31M103773';

        //Simulo la restituzione di un solo prodotto
        Mock_WebService.listProdWsSer.add(prd);
        that.newOrdServizio.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_INTVERTECN;
        that.productsFromSerialNumber();

        //Chiusura tkt per "UM - Intervento per Verifica Tecnica"
        that.Save();

        //Copertura classe previewDocOdsController
        mapParams = ApexPages.currentPage().getParameters();
        mapParams.put('id', that.newOrdServizio.Id);
        //Per questo ODS manca l'importo
        previewDocOdsController pdoc = new previewDocOdsController();

        //Estrazione riga ods e valorizzazione importo
        List<Z_RigaOrdineServizio__c> listRigaODS = [SELECT Id, Z_Importo__c
                FROM Z_RigaOrdineServizio__c
                WHERE Z_Ordine_di_servizio__c=:that.newOrdServizio.Id];

        listRigaODS[0].Z_Importo__c     = 100;
        update listRigaODS;

        //Ripetizione operazione
        pdoc = new previewDocOdsController();

        Test.stopTest();
    }

    //Copertura classe OrdServController e previewDocOdsController per "UM - Riparazione"
    static testMethod void OrdServCtrl_DaTkt_UMRipar() {

        Account acc = [SELECT Id, Z_MacroCat__c
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id
                FROM Asset
                LIMIT 1];

        //Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
                FROM Product2
                WHERE IsActive = TRUE
                LIMIT 1];

        // Creo un TKT
        Case tkt        = TestMethod_Data.createCase();
        tkt.AccountId   = acc.Id;
        insert tkt;

        Test.startTest();

        // Recupero la pagina partendo dal tkt
        PageReference pageRef = Page.creaOrdServizio;
        Test.setCurrentPage(pageRef);
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();

        mapParams.put(OrdServController.paramImpId, null);
        mapParams.put(OrdServController.paramTktId, tkt.Id);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_OrdineServizio__c());
        OrdServController that = new OrdServController(stdCtrl);

        //Copertura ws estrazione articoli da seriale
        Test.setMock(WebServiceMock.class, new Mock_WebService());
        that.newOrdServizio.Z_Serial_Number__c = 'O31M103773';

        //Simulo la restituzione di un solo prodotto
        Mock_WebService.listProdWsSer.add(prd);
        that.newOrdServizio.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_RIPARAZ;
        that.productsFromSerialNumber();

        //Chiusura tkt per "UM - Riparazione"
        that.Save();

        //Copertura classe previewDocOdsController
        mapParams = ApexPages.currentPage().getParameters();
        mapParams.put('id', that.newOrdServizio.Id);
        //Per questo ODS manca l'importo
        previewDocOdsController pdoc = new previewDocOdsController();

        //Estrazione riga ods e valorizzazione importo
        List<Z_RigaOrdineServizio__c> listRigaODS = [SELECT Id, Z_Importo__c
                FROM Z_RigaOrdineServizio__c
                WHERE Z_Ordine_di_servizio__c=:that.newOrdServizio.Id];

        listRigaODS[0].Z_Importo__c     = 100;
        update listRigaODS;

        //Ripetizione operazione
        pdoc = new previewDocOdsController();

        Test.stopTest();
    }

    //Copertura classe OrdServController e previewDocOdsController per "UM - Visita di Manutenzione Preventiva"
    static testMethod void OrdServCtrl_DaTkt_UMVistManPrev() {

        Account acc = [SELECT Id, Z_MacroCat__c
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id
                FROM Asset
                LIMIT 1];

        //Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
                FROM Product2
                WHERE IsActive = TRUE
                LIMIT 1];

        // Creo un TKT
        Case tkt        = TestMethod_Data.createCase();
        tkt.AccountId   = acc.Id;
        insert tkt;

        Test.startTest();

        // Recupero la pagina partendo dal tkt
        PageReference pageRef = Page.creaOrdServizio;
        Test.setCurrentPage(pageRef);
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();

        mapParams.put(OrdServController.paramImpId, null);
        mapParams.put(OrdServController.paramTktId, tkt.Id);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_OrdineServizio__c());
        OrdServController that = new OrdServController(stdCtrl);

        //Copertura ws estrazione articoli da seriale
        Test.setMock(WebServiceMock.class, new Mock_WebService());
        that.newOrdServizio.Z_Serial_Number__c = 'O31M103773';

        //Simulo la restituzione di un solo prodotto
        Mock_WebService.listProdWsSer.add(prd);
        that.newOrdServizio.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_VISMANPREV;
        that.productsFromSerialNumber();

        //Chiusura tkt per "UM - Visita di Manutenzione Preventiva"
        that.Save();

        //Copertura classe previewDocOdsController
        mapParams = ApexPages.currentPage().getParameters();
        mapParams.put('id', that.newOrdServizio.Id);
        //Per questo ODS manca l'importo
        previewDocOdsController pdoc = new previewDocOdsController();

        //Estrazione riga ods e valorizzazione importo
        List<Z_RigaOrdineServizio__c> listRigaODS = [SELECT Id, Z_Importo__c
                FROM Z_RigaOrdineServizio__c
                WHERE Z_Ordine_di_servizio__c=:that.newOrdServizio.Id];

        listRigaODS[0].Z_Importo__c     = 100;
        update listRigaODS;

        //Ripetizione operazione
        pdoc = new previewDocOdsController();

        Test.stopTest();
    }

    //Copertura classe OrdServController per "UM - Assistenza On Site in Garanzia"
    static testMethod void OrdServCtrl_DaTkt_UMAssInGar() {

        Account acc = [SELECT Id, Z_MacroCat__c
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id
                FROM Asset
                LIMIT 1];

        //Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
                FROM Product2
                WHERE IsActive = TRUE
                LIMIT 1];

        // Creo un TKT
        Case tkt        = TestMethod_Data.createCase();
        tkt.AccountId   = acc.Id;
        insert tkt;

        Test.startTest();

        // Recupero la pagina partendo dal tkt
        PageReference pageRef = Page.creaOrdServizio;
        Test.setCurrentPage(pageRef);
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();

        mapParams.put(OrdServController.paramImpId, null);
        mapParams.put(OrdServController.paramTktId, tkt.Id);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_OrdineServizio__c());
        OrdServController that = new OrdServController(stdCtrl);

        //Copertura ws estrazione articoli da seriale
        Test.setMock(WebServiceMock.class, new Mock_WebService());
        that.newOrdServizio.Z_Serial_Number__c = 'O31M103773';

        //Simulo la restituzione di un solo prodotto
        Mock_WebService.listProdWsSer.add(prd);
        that.newOrdServizio.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_ASSONSITEGAR;
        that.productsFromSerialNumber();

        //Chiusura tkt per "UM - Assistenza On Site in Garanzia"
        that.Save();

        Test.stopTest();
    }

    //Copertura classe OrdServController per "ST - Terziario"
    static testMethod void OrdServCtrl_DaTkt_STTerz() {

        Account acc = [SELECT Id, Z_MacroCat__c
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id
                FROM Asset
                LIMIT 1];

        //Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
                FROM Product2
                WHERE IsActive = TRUE
                LIMIT 1];

        // Creo un TKT
        Case tkt        = TestMethod_Data.createCase();
        tkt.AccountId   = acc.Id;
        insert tkt;

        Test.startTest();

        // Recupero la pagina partendo dal tkt
        PageReference pageRef = Page.creaOrdServizio;
        Test.setCurrentPage(pageRef);
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();

        mapParams.put(OrdServController.paramImpId, null);
        mapParams.put(OrdServController.paramTktId, tkt.Id);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_OrdineServizio__c());
        OrdServController that = new OrdServController(stdCtrl);

        //Copertura ws estrazione articoli da seriale
        Test.setMock(WebServiceMock.class, new Mock_WebService());
        that.newOrdServizio.Z_Serial_Number__c = 'O31M103773';

        //Simulo la restituzione di un solo prodotto
        Mock_WebService.listProdWsSer.add(prd);
        that.newOrdServizio.Z_TipoServizio__c = Cost.ODS_TIPOSERV_ST_TERZ;
        that.productsFromSerialNumber();

        //Specifico articolo BT valido
        that.newOrdServizio.Z_Selezione_Articolo_Servizio__c = prd.ProductCode;

        //Chiusura tkt per "ST - Terziario"
        that.Save();

        Test.stopTest();
    }

    //25/07/2017:ABorsani:aggiunto per CRM-61:Ods Primetech - possibilità di selezione di quanto spedire
    static testMethod void ODSCombo(){

        Test.startTest();

        //Recupero un articolo
        Product2 prd = [SELECT Id
                FROM Product2
                LIMIT 1];

        //Recupero il cliente installatore
        Account accInst = [SELECT Id
                FROM Account
                WHERE Name = :accInstName];

        //Creazione ODS senza prodotto
        Z_OrdineServizio__c ods = TestMethod_Data.createODS(accInst, Cost.ODS_TIPOSERV_ST_TERZ);
        ods.Z_Combo__c = true;
        ods.Z_Prodotto_BT__c = prd.Id;
        insert ods;

        //Generazione codice fatturazione
        Z_CodiceFatturazione__c codFatt = new Z_CodiceFatturazione__c(Z_OrdineServizio__c=ods.Id, Z_CodiceDestinazione__c='codDest');
        insert codFatt;

        //Forzatura flag NoStampa
        List<Z_RigaOrdineServizio__c> listROS = [SELECT Id, Z_Prodotto__c, Z_NoStampa__c, Z_Articolo_non_fatturabile__c
                FROM Z_RigaOrdineServizio__c
                WHERE Z_Ordine_di_servizio__c = :ods.Id];
        for(Z_RigaOrdineServizio__c rigaODS: listROS)
            rigaODS.Z_NoStampa__c = true;
        update listROS;

        //Accedo alla pagina senza il prodotto sull'ODS
        ApexPages.currentPage().getParameters().put('id', ods.Id);
        previewDocOdsController that = new previewDocOdsController();

        //Copro caso senza codici di fatturazione selezionati
        that = new previewDocOdsController();

        Test.stopTest();
    }

    static testMethod void ODSCombo_NoStampa(){

        Test.startTest();

        //Recupero un articolo
        List<Product2> listPRD = [SELECT Id
                FROM Product2];

        Product2 prd        = listPRD[0],
                prdOther    = listPRD[1];

        //Recupero il cliente installatore
        Account accInst = [SELECT Id
                FROM Account
                WHERE Name = :accInstName];

        //Creazione ODS senza prodotto
        Z_OrdineServizio__c ods = TestMethod_Data.createODS(accInst, 'my type');
        ods.Z_TipoServizio__c   = Cost.ODS_TIPOSERV_UM_SOSTFG;
        ods.Z_Combo__c          = true;
        ods.Z_Servizio__c       = prd.Id;
        ods.Z_Prodotto_BT__c    = prd.Id;
        insert ods;

        //Forzatura flag NoStampa e prezzo
        List<Z_RigaOrdineServizio__c> listROS = [SELECT Id, Z_Prodotto__c, Z_NoStampa__c, Z_Articolo_non_fatturabile__c,
                Z_Importo__c
                FROM Z_RigaOrdineServizio__c
                WHERE Z_Ordine_di_servizio__c = :ods.Id];
        for(Z_RigaOrdineServizio__c rigaODS: listROS){
            rigaODS.Z_NoStampa__c   = true;
            rigaODS.Z_Importo__c    = 10;
        }
        update listROS;

        //Copertura classe invioDocOrdiniDiServizioController
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put(invioDocOrdiniDiServizioController.paramId, ods.Id);

        invioDocOrdiniDiServizioController idodsc = new invioDocOrdiniDiServizioController();

        //Copertura destinatari assenti
        idodsc.destMail = null;
        idodsc.toCc     = null;
        idodsc.sendEmail();

        Test.stopTest();
    }

    static testMethod void ODSCombASSONSITEFG_Stampa(){

        Test.startTest();

        //Recupero un articolo
        Product2 prd = [SELECT Id
                FROM Product2
                LIMIT 1];

        //Recupero il cliente installatore
        Account accInst = [SELECT Id
                FROM Account
                WHERE Name = :accInstName];

        //Creazione ODS senza prodotto
        Z_OrdineServizio__c ods = TestMethod_Data.createODS(accInst, 'my type');
        ods.Z_TipoServizio__c   = Cost.ODS_TIPOSERV_UM_ASSONSITEFG;
        ods.Z_Combo__c          = true;
        ods.Z_Prodotto_BT__c    = prd.Id;
        ods.Z_Servizio__c       = prd.Id;
        insert ods;

        //Forzatura prezzo
        List<Z_RigaOrdineServizio__c> listROS = [SELECT Id, Z_Prodotto__c, Z_NoStampa__c, Z_Articolo_non_fatturabile__c,
                Z_Importo__c
                FROM Z_RigaOrdineServizio__c
                WHERE Z_Ordine_di_servizio__c = :ods.Id];
        for(Z_RigaOrdineServizio__c rigaODS: listROS)
            rigaODS.Z_Importo__c    = 10;

        update listROS;

        //Copertura classe invioDocOrdiniDiServizioController
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put(invioDocOrdiniDiServizioController.paramId, ods.Id);

        invioDocOrdiniDiServizioController idodsc = new invioDocOrdiniDiServizioController();

        //Invio valido
        idodsc.emailText = 'a';
        idodsc.sendEmail();

        Test.stopTest();
    }

    static testMethod void ODSCombSOSTFG_Stampa(){

        Test.startTest();

        //Recupero un articolo
        Product2 prd = [SELECT Id
                FROM Product2
                LIMIT 1];

        //Recupero il cliente installatore
        Account accInst = [SELECT Id
                FROM Account
                WHERE Name = :accInstName];

        //Creazione ODS senza prodotto
        Z_OrdineServizio__c ods = TestMethod_Data.createODS(accInst, 'my type');
        ods.Z_TipoServizio__c   = Cost.ODS_TIPOSERV_UM_SOSTFG;
        ods.Z_Combo__c          = true;
        ods.Z_Prodotto_BT__c    = prd.Id;
        ods.Z_Servizio__c       = prd.Id;
        insert ods;

        //Forzatura prezzo
        List<Z_RigaOrdineServizio__c> listROS = [SELECT Id, Z_Prodotto__c, Z_NoStampa__c, Z_Articolo_non_fatturabile__c,
                Z_Importo__c
                FROM Z_RigaOrdineServizio__c
                WHERE Z_Ordine_di_servizio__c = :ods.Id];
        for(Z_RigaOrdineServizio__c rigaODS: listROS)
            rigaODS.Z_Importo__c    = 10;

        update listROS;

        //Copertura classe invioDocOrdiniDiServizioController
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put(invioDocOrdiniDiServizioController.paramId, ods.Id);

        invioDocOrdiniDiServizioController idodsc = new invioDocOrdiniDiServizioController();

        //Invio valido
        idodsc.emailText = 'a';
        idodsc.sendEmail();

        Test.stopTest();
    }

    static testMethod void ODSCombVISMANPREV_Stampa(){

        Test.startTest();

        //Recupero un articolo
        Product2 prd = [SELECT Id
                FROM Product2
                LIMIT 1];

        //Recupero il cliente installatore
        Account accInst = [SELECT Id
                FROM Account
                WHERE Name = :accInstName];

        //Creazione ODS senza prodotto
        Z_OrdineServizio__c ods = TestMethod_Data.createODS(accInst, 'my type');
        ods.Z_TipoServizio__c   = Cost.ODS_TIPOSERV_UM_VISMANPREV;
        ods.Z_Combo__c          = true;
        ods.Z_Prodotto_BT__c    = prd.Id;
        ods.Z_Servizio__c       = prd.Id;
        insert ods;

        //Forzatura prezzo
        List<Z_RigaOrdineServizio__c> listROS = [SELECT Id, Z_Prodotto__c, Z_NoStampa__c, Z_Articolo_non_fatturabile__c,
                Z_Importo__c
                FROM Z_RigaOrdineServizio__c
                WHERE Z_Ordine_di_servizio__c = :ods.Id];
        for(Z_RigaOrdineServizio__c rigaODS: listROS)
            rigaODS.Z_Importo__c    = 10;

        update listROS;

        //Copertura classe invioDocOrdiniDiServizioController
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put(invioDocOrdiniDiServizioController.paramId, ods.Id);

        invioDocOrdiniDiServizioController idodsc = new invioDocOrdiniDiServizioController();

        //Invio valido
        idodsc.emailText = 'a';
        idodsc.sendEmail();

        Test.stopTest();
    }

    static testMethod void ODSCombASSTECN_Stampa(){

        Test.startTest();

        //Recupero un articolo
        Product2 prd = [SELECT Id
                FROM Product2
                LIMIT 1];

        //Recupero il cliente installatore
        Account accInst = [SELECT Id
                FROM Account
                WHERE Name = :accInstName];

        //Creazione ODS senza prodotto
        Z_OrdineServizio__c ods = TestMethod_Data.createODS(accInst, 'my type');
        ods.Z_TipoServizio__c   = Cost.ODS_TIPOSERV_UM_ASSTECN;
        ods.Z_Combo__c          = true;
        ods.Z_Prodotto_BT__c    = prd.Id;
        ods.Z_Servizio__c       = prd.Id;
        insert ods;

        //Forzatura prezzo
        List<Z_RigaOrdineServizio__c> listROS = [SELECT Id, Z_Prodotto__c, Z_NoStampa__c, Z_Articolo_non_fatturabile__c,
                Z_Importo__c
                FROM Z_RigaOrdineServizio__c
                WHERE Z_Ordine_di_servizio__c = :ods.Id];
        for(Z_RigaOrdineServizio__c rigaODS: listROS)
            rigaODS.Z_Importo__c    = 10;

        update listROS;

        //Copertura classe invioDocOrdiniDiServizioController
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put(invioDocOrdiniDiServizioController.paramId, ods.Id);

        invioDocOrdiniDiServizioController idodsc = new invioDocOrdiniDiServizioController();

        //Invio valido
        idodsc.emailText = 'a';
        idodsc.sendEmail();

        Test.stopTest();
    }

    static testMethod void ODSCombMESINFUNZ_Stampa(){

        Test.startTest();

        //Recupero un articolo
        Product2 prd = [SELECT Id
                FROM Product2
                LIMIT 1];

        //Recupero il cliente installatore
        Account accInst = [SELECT Id
                FROM Account
                WHERE Name = :accInstName];

        //Creazione ODS senza prodotto
        Z_OrdineServizio__c ods = TestMethod_Data.createODS(accInst, 'my type');
        ods.Z_TipoServizio__c   = Cost.ODS_TIPOSERV_UM_MESINFUNZ;
        ods.Z_Combo__c          = true;
        ods.Z_Prodotto_BT__c    = prd.Id;
        ods.Z_Servizio__c       = prd.Id;
        insert ods;

        //Forzatura prezzo
        List<Z_RigaOrdineServizio__c> listROS = [SELECT Id, Z_Prodotto__c, Z_NoStampa__c, Z_Articolo_non_fatturabile__c,
                Z_Importo__c
                FROM Z_RigaOrdineServizio__c
                WHERE Z_Ordine_di_servizio__c = :ods.Id];
        for(Z_RigaOrdineServizio__c rigaODS: listROS)
            rigaODS.Z_Importo__c    = 10;

        update listROS;

        //Copertura classe invioDocOrdiniDiServizioController
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put(invioDocOrdiniDiServizioController.paramId, ods.Id);

        invioDocOrdiniDiServizioController idodsc = new invioDocOrdiniDiServizioController();

        //Invio valido
        idodsc.emailText = 'a';
        idodsc.sendEmail();

        Test.stopTest();
    }

    static testMethod void ODSCombRIPARAZ_Stampa(){

        Test.startTest();

        //Recupero un articolo
        Product2 prd = [SELECT Id
                FROM Product2
                LIMIT 1];

        //Recupero il cliente installatore
        Account accInst = [SELECT Id
                FROM Account
                WHERE Name = :accInstName];

        //Creazione ODS senza prodotto
        Z_OrdineServizio__c ods = TestMethod_Data.createODS(accInst, 'my type');
        ods.Z_TipoServizio__c   = Cost.ODS_TIPOSERV_UM_RIPARAZ;
        ods.Z_Combo__c          = true;
        ods.Z_Prodotto_BT__c    = prd.Id;
        ods.Z_Servizio__c       = prd.Id;
        insert ods;

        //Forzatura prezzo
        List<Z_RigaOrdineServizio__c> listROS = [SELECT Id, Z_Prodotto__c, Z_NoStampa__c, Z_Articolo_non_fatturabile__c,
                Z_Importo__c
                FROM Z_RigaOrdineServizio__c
                WHERE Z_Ordine_di_servizio__c = :ods.Id];
        for(Z_RigaOrdineServizio__c rigaODS: listROS)
            rigaODS.Z_Importo__c    = 10;

        update listROS;

        //Copertura classe invioDocOrdiniDiServizioController
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put(invioDocOrdiniDiServizioController.paramId, ods.Id);

        invioDocOrdiniDiServizioController idodsc = new invioDocOrdiniDiServizioController();

        //Invio valido
        idodsc.emailText = 'a';
        idodsc.sendEmail();

        Test.stopTest();
    }

    static testMethod void ODSCombINTVERTECN_Stampa(){

        Test.startTest();

        //Recupero un articolo
        Product2 prd = [SELECT Id
                FROM Product2
                LIMIT 1];

        //Recupero il cliente installatore
        Account accInst = [SELECT Id
                FROM Account
                WHERE Name = :accInstName];

        //Creazione ODS senza prodotto
        Z_OrdineServizio__c ods = TestMethod_Data.createODS(accInst, 'my type');
        ods.Z_TipoServizio__c   = Cost.ODS_TIPOSERV_UM_INTVERTECN;
        ods.Z_Combo__c          = true;
        ods.Z_Prodotto_BT__c    = prd.Id;
        ods.Z_Servizio__c       = prd.Id;
        insert ods;

        //Forzatura prezzo
        List<Z_RigaOrdineServizio__c> listROS = [SELECT Id, Z_Prodotto__c, Z_NoStampa__c, Z_Articolo_non_fatturabile__c,
                Z_Importo__c
                FROM Z_RigaOrdineServizio__c
                WHERE Z_Ordine_di_servizio__c = :ods.Id];
        for(Z_RigaOrdineServizio__c rigaODS: listROS)
            rigaODS.Z_Importo__c    = 10;

        update listROS;

        //Copertura classe invioDocOrdiniDiServizioController
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put(invioDocOrdiniDiServizioController.paramId, ods.Id);

        invioDocOrdiniDiServizioController idodsc = new invioDocOrdiniDiServizioController();

        //Invio valido
        idodsc.emailText = 'a';
        idodsc.sendEmail();

        Test.stopTest();
    }

    static testMethod void ODSCombEXC_Stampa(){

        Test.startTest();

        //Recupero un articolo
        Product2 prd = [SELECT Id
                FROM Product2
                LIMIT 1];

        //Recupero il cliente installatore
        Account accInst = [SELECT Id
                FROM Account
                WHERE Name = :accInstName];

        //Creazione ODS senza prodotto
        Z_OrdineServizio__c ods = TestMethod_Data.createODS(accInst, 'my type');
        ods.Z_TipoServizio__c   = Cost.ODS_TIPOSERV_UM_EXC;
        ods.Z_Combo__c          = true;
        ods.Z_Prodotto_BT__c    = prd.Id;
        ods.Z_Servizio__c       = prd.Id;
        insert ods;

        //Forzatura prezzo
        List<Z_RigaOrdineServizio__c> listROS = [SELECT Id, Z_Prodotto__c, Z_NoStampa__c, Z_Articolo_non_fatturabile__c,
                Z_Importo__c
                FROM Z_RigaOrdineServizio__c
                WHERE Z_Ordine_di_servizio__c = :ods.Id];
        for(Z_RigaOrdineServizio__c rigaODS: listROS)
            rigaODS.Z_Importo__c    = 10;

        update listROS;

        //Copertura classe invioDocOrdiniDiServizioController
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put(invioDocOrdiniDiServizioController.paramId, ods.Id);

        invioDocOrdiniDiServizioController idodsc = new invioDocOrdiniDiServizioController();

        //Invio valido
        idodsc.emailText = 'a';
        idodsc.sendEmail();

        Test.stopTest();
    }

    static testMethod void ODSCombCONTRATTI_Stampa(){

        Test.startTest();

        //Recupero un articolo
        Product2 prd = [SELECT Id
                FROM Product2
                LIMIT 1];

        //Recupero il cliente installatore
        Account accInst = [SELECT Id
                FROM Account
                WHERE Name = :accInstName];

        //Creazione ODS senza prodotto
        Z_OrdineServizio__c ods = TestMethod_Data.createODS(accInst, 'my type');
        ods.Z_TipoServizio__c   = Cost.ODS_TIPOSERV_UM_CONTRATTI;
        ods.Z_Combo__c          = true;
        ods.Z_Prodotto_BT__c    = prd.Id;
        ods.Z_Servizio__c       = prd.Id;
        insert ods;

        //Forzatura prezzo
        List<Z_RigaOrdineServizio__c> listROS = [SELECT Id, Z_Prodotto__c, Z_NoStampa__c, Z_Articolo_non_fatturabile__c,
                Z_Importo__c
                FROM Z_RigaOrdineServizio__c
                WHERE Z_Ordine_di_servizio__c = :ods.Id];
        for(Z_RigaOrdineServizio__c rigaODS: listROS)
            rigaODS.Z_Importo__c    = 10;

        update listROS;

        //Copertura classe invioDocOrdiniDiServizioController
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put(invioDocOrdiniDiServizioController.paramId, ods.Id);

        invioDocOrdiniDiServizioController idodsc = new invioDocOrdiniDiServizioController();

        //Invio valido
        idodsc.emailText = 'a';
        idodsc.sendEmail();

        Test.stopTest();
    }
    //

    //AlbertoF:30.07.2014
    //Copre classe OrdServizio_Handler
    /*
    static testMethod void testClassiODS_02() {


        Account acc = [select id
                        from Account
                        where name=:accInstName];

        Asset imp   = [select id
                        from Asset
                        limit 1];

        // Recupero un articolo
        Product2 prd = [select Id
                        From Product2
                        Where IsActive = true limit 1];

        // Creo un ODS
        Z_OrdineServizio__c os = new Z_OrdineServizio__c();
        os.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_MESINFUNZ;
        os.Z_Cliente__c = acc.Id;
        os.Z_Serial_Number__c = 'A031990008';
        os.Stato__c = Cost.ODS_BOZZA;
        os.Z_Servizio__c = prd.Id;
        insert os;

        // Modifico lo stato
        os.Stato__c = Cost.ODS_CHIUSO;
        update os;
        OrdServizio_Handler.closeOS(os.Id);
        os.Stato__c = Cost.ODS_ANNULLATO;
        update os;

        // Creo un altro ODS
        Z_OrdineServizio__c os1 = new Z_OrdineServizio__c();
        os1.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_MESINFUNZ;
        os1.Z_Cliente__c = acc.Id;
        os1.Z_Serial_Number__c = 'A031990007';
        os1.Z_Servizio__c = prd.Id;
        os1.Stato__c = Cost.ODS_BOZZA;
        insert os1;

        Test.startTest();

        // Inserisco una riga d'ordine
        Z_RigaOrdineServizio__c ros = new Z_RigaOrdineServizio__c();
        ros.Z_Ordine_di_servizio__c = os1.Id;
        ros.Z_Prodotto__c = prd.Id;
        insert ros;

        OrdServizio_Handler.closeOS(os1.Id);
        os1.Stato__c = Cost.ODS_REGISTRATO;
        try {
            update os1;
        } catch (Exception e) {
            system.debug('ALB upd os1 - '+e);
        }

        try {
            OrdServizio_Handler.closeOS(os1.Id);
            os1.Z_Prodotto_BT__c = prd.Id;
            update os1;
            OrdServizio_Handler.closeOS(os1.Id);
            acc.Z_Stato_Fatt__c = false;
            update acc;
            OrdServizio_Handler.closeOS(os1.Id);

            // Richiamo il metodo per i CAT
            OrdServizio_Handler.closeOSxCat(os1.Id);
        } catch (Exception e) {
            system.debug('ALB upd os1 - '+e);
        }

        Test.stopTest();
    }*/

    //AlbertoF:30.07.2014
    //Copre classi
    //1) invioDocOrdiniDiServizioController
    //2) annullaOrdServizio
    static testMethod void testClassiODS_03() {

        Account acc = [SELECT Id
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id
                FROM Asset
                LIMIT 1];

        // Recupero un articolo
        Product2 prd = [SELECT Id
                FROM Product2
                WHERE IsActive = TRUE LIMIT 1];

        // Creo un ODS e lo associo all'impianto
        Z_OrdineServizio__c os = new Z_OrdineServizio__c();
        os.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_MESINFUNZ;
        os.Z_Cliente__c = acc.Id;
        os.Z_Servizio__c = prd.Id;
        os.Z_Prodotto_BT__c = [SELECT Id FROM Product2 WHERE IsActive = TRUE LIMIT 1].Id;
        os.Stato__c = Cost.ODS_PREVENTIVATO;
        os.Z_Serial_Number__c = 'A031990008';
        os.Z_Impianto__c = imp.Id;
        insert os;

        // Creo un altro cliente installatore
        Account acc1 = TestMethod_Data.createAccount();
        acc1.Name='ACCa1 for invioDocOrdiniDiServizioController ';
        acc1.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc1.Z_MacroCat__c=Cost.MACROCAT_IQ;

        acc1.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc1.Z_Stato_Fatt__c = true;
        acc1.Z_Partita_IVA__c = 'IT01440980124';
        acc1.Z_Codice_Fiscale__c = 'RNTSVB62P25L349M';
        acc1.BillingStreet = 'VIA test77';
        insert acc1;

        Test.startTest();

        // Creo un ODS
        Z_OrdineServizio__c os2 = new Z_OrdineServizio__c();
        os2.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_MESINFUNZ;
        os2.Z_Cliente__c = acc1.Id;
        os2.Z_Serial_Number__c = 'A031990008';
        os2.Stato__c = Cost.ODS_REGISTRATO;
        os2.Z_Servizio__c = prd.Id;
        insert os2;

        // Recupero la pagina
        PageReference pageRef = Page.invioDocOrdineDiServizio;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('id', os2.Id);
        invioDocOrdiniDiServizioController that = new invioDocOrdiniDiServizioController();

        /*
        PageReference pageRef = Page.invioDocOrdineDiServizio;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('id', os2.Id);
        StampaDocOds that = new StampaDocOds();
        */
        that.sendEmail();
        that.cancel();

        // Creo un altro ODS in Bozza
        Z_OrdineServizio__c os1 = new Z_OrdineServizio__c();
        os1.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_MESINFUNZ;
        os1.Z_Cliente__c = acc1.Id;
        os1.Z_Prodotto_BT__c = prd.Id;//[select Id from Product2 Where IsActive = true limit 1].Id;
        os1.Stato__c = Cost.ODS_BOZZA;
        os1.Z_Serial_Number__c = 'A031990008';
        os1.Z_Servizio__c = prd.Id;
        insert os1;

        // Recupero la pagina
        PageReference pageRef1 = Page.invioDocOrdineDiServizio;
        Test.setCurrentPage(pageRef1);
        ApexPages.currentPage().getParameters().put('id', os1.Id);
        invioDocOrdiniDiServizioController that1 = new invioDocOrdiniDiServizioController ();

        that1.sendEmail();

        //Creazione allegato
        Attachment att = TestMethod_Data.createAttachment(os1.Id);
        insert att;

        // Invio una mail con allegati
        that1.destMail = 'x.y@z.it';
        that1.emailText = 'xxx';
        that1.toCc = 'a.b@z.it';
        that1.oggetto = 'YYY';
        that1.allegatiID.add(att.Id);
        that1.sendEmail();

        // Aggiungo allegati
        that1.newAttachments.add(att);
        that1.addAttachment();
        that1.addAttachmentMailOfferta();

        // Cancello allegati
        that1.listCustAtt.add(new invioDocOrdiniDiServizioController.custAttach(att));
        for(invioDocOrdiniDiServizioController.custAttach custAtt: that1.listCustAtt)
            custAtt.selected = true;
        that1.removeAttachment();

        // Annulla
        that1.cancel();

        Test.stopTest();

        // Recupero la pagina per annullare l'Ods
        PageReference pageRef2 = Page.annullaOrdServizio;
        Test.setCurrentPage(pageRef2);
        ApexPages.currentPage().getParameters().put('id', os.Id);
        annullaOrdServizio that2 = new annullaOrdServizio();

        that2.annulla();

    }

    //AlbertoF:30.07.2014
    //Copre classe aperturaIntervCatOdsController
    static testMethod void testClassiODS_04() {

        Account acc = [SELECT Id
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id
                FROM Asset
                LIMIT 1];

        // Recupero un articolo
        Product2 prd = [SELECT Id
                FROM Product2
                WHERE IsActive = TRUE LIMIT 1];

        // Creo un ODS e lo associo all'impianto
        Z_OrdineServizio__c os = new Z_OrdineServizio__c(Z_TipoServizio__c  = Cost.ODS_TIPOSERV_UM_MESINFUNZ,
                Z_Cliente__c        = acc.Id,
                Z_Servizio__c       = prd.Id,
                Stato__c            = Cost.ODS_REGISTRATO,
                Z_Serial_Number__c  = 'A031990008',
                Z_Impianto__c       = imp.Id);
        insert os;

        Test.startTest();

        // Recupero la pagina
        PageReference pageRef = Page.aperturaIntervCatOds;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('id', os.Id);
        aperturaIntervCatOdsController that = new aperturaIntervCatOdsController();

        that.cancel();
        // Save - caso 1
        for(aperturaIntervCatOdsController.customCat cc : that.customCat) {
            cc.selezionato = false;
        }
        that.save();
        // Save - caso 2
        for(aperturaIntervCatOdsController.customCat cc : that.customCat) {
            cc.selezionato = true;
        }
        that.save();
        // Save - caso 3
        Integer cont = 0;
        for(aperturaIntervCatOdsController.customCat cc : that.customCat) {
            if(cont==0 && cont==1)
                cc.selezionato = true;
            else
                    cc.selezionato = false;
            cont++;
        }
        that.save();
        // Save - caso 4
        cont = 0;
        for(aperturaIntervCatOdsController.customCat cc : that.customCat) {
            if(cont==0) {
                cc.selezionato = true;
                cc.email = 'x.y@z.it';
            } else
                    cc.selezionato = false;
            cont++;
        }
        that.save();

        Test.stopTest();
    }

    //AlbertoF:30.07.2014
    //Copre classe invioMailOrdiniDiServizioController
    static testMethod void testClassiODS_05() {

        Account acc = [SELECT Id
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id
                FROM Asset
                LIMIT 1];

        // Recupero un articolo
        Product2 prd = [SELECT Id
                FROM Product2
                WHERE IsActive = TRUE LIMIT 1];

        // Creo un ODS e lo associo all'impianto
        Z_OrdineServizio__c os = new Z_OrdineServizio__c();
        os.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_MESINFUNZ;
        os.Z_Cliente__c = acc.Id;
        os.Z_Servizio__c = prd.Id;
        os.Z_Prodotto_BT__c =prd.Id;// [select Id from Product2 Where IsActive = true limit 1].Id;
        os.Stato__c = Cost.ODS_PREVENTIVATO;
        os.Z_Serial_Number__c = 'A031990008';
        os.Z_Impianto__c = imp.Id;
        insert os;

        Test.startTest();

        // Recupero la pagina
        PageReference pageRef = Page.invioDocOrdineDiServizio;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('id', os.Id);
        invioMailOrdiniDiServizioController that = new invioMailOrdiniDiServizioController();

        //Creazione allegato
        Attachment att = TestMethod_Data.createAttachment(os.Id);
        insert att;

        // Invio una mail con allegati
        that.destMail = 'x.y@z.it';
        that.emailText = 'xxx';
        that.toCc = 'a.b@z.it';
        that.oggetto = 'YYY';
        that.allegatiID.add(att.Id);
        that.sendEmail();

        // Aggiungo allegati
        that.newAttachments.add(att);
        that.addAttachment();

        // Cancello allegati
        that.listCustAtt.add(new invioMailOrdiniDiServizioController.custAttach(att));
        for(invioMailOrdiniDiServizioController.custAttach custAtt: that.listCustAtt)
            custAtt.selected = true;
        that.removeAttachment();

        // Annulla
        that.cancel();

        Test.stopTest();
    }

    //AlbertoF:31.07.2014
    //Copre casi rimanenti previewDocOdsController
    static testMethod void testClassiODS_06() {

        Test.startTest();

        //Recupero un articolo
        Product2 prd = [SELECT Id
                FROM Product2
                LIMIT 1];

        //Recupero il cliente installatore
        Account accInst = [SELECT Id
                FROM Account
                WHERE Name = :accInstName];

        //Creazione ODS senza prodotto
        Z_OrdineServizio__c ods = TestMethod_Data.createODS(accInst, Cost.ODS_TIPOSERV_ST_TERZ);
        insert ods;

        //Accedo alla pagina senza il prodotto sull'ODS
        ApexPages.currentPage().getParameters().put('id', ods.Id);
        previewDocOdsController that = new previewDocOdsController();

        ods.Z_Prodotto_BT__c = prd.Id;

        //Annullo le condizioni di pagamento
        ods.Z_Condizioni_di_Pagamento__c = null;
        update ods;

        //Copro caso senza condizioni di pagamento
        that = new previewDocOdsController();

        //Creazione codici di fatturazione
        //Generazione codice fatturazione
        Z_CodiceFatturazione__c codFatt = new Z_CodiceFatturazione__c(Z_OrdineServizio__c=ods.Id, Z_CodiceDestinazione__c='codDest');
        insert codFatt;

        //Copro caso senza codici di fatturazione selezionati
        that = new previewDocOdsController();

        //Copro metodi rimanenti
        that.cancel();
        that.sendEmail();

        Test.stopTest();
    }

    //AlbertoF:31.07.2014
    //Copre classe inLavorazioneOrdServizio
    static testMethod void testClassiODS_07() {

        Account acc = [SELECT Id
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id
                FROM Asset
                LIMIT 1];

        // Recupero un articolo
        Product2 prd = [SELECT Id
                FROM Product2
                WHERE IsActive = TRUE LIMIT 1];

        Test.startTest();

        // Creo un ODS e lo associo all'impianto
        Z_OrdineServizio__c os = new Z_OrdineServizio__c();
        os.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_MESINFUNZ;
        os.Z_Cliente__c = acc.Id;
        os.Z_Servizio__c = prd.Id;
        os.Stato__c = Cost.ODS_REGISTRATO;
        os.Z_Serial_Number__c = 'A031990008';
        os.Z_Impianto__c = imp.Id;
        insert os;

        // Recupero la pagina
        PageReference pageRef = Page.inLavorazioneOrdServizio;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('id', os.Id);
        inLavorazioneOrdServizio that = new inLavorazioneOrdServizio();

        that.inLavoraz() ;

        Test.stopTest();
    }

    //AlbertoF:31.07.2014
    //Copre classe StampaDocOds
    static testMethod void testClassiODS_08() {

        Test.startTest();

        Account acc = [SELECT Id
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id
                FROM Asset
                LIMIT 1];

        // Recupero un articolo
        Product2 prd = [SELECT Id
                FROM Product2
                WHERE IsActive = TRUE LIMIT 1];

        // Creo un ODS e lo associo all'impianto
        Z_OrdineServizio__c os  = new Z_OrdineServizio__c();
        os.Z_TipoServizio__c    = Cost.ODS_TIPOSERV_UM_MESINFUNZ;
        os.Z_Cliente__c         = acc.Id;
        os.Z_Servizio__c        = prd.Id;
        os.Stato__c             = Cost.ODS_REGISTRATO;
        os.Z_Serial_Number__c   = 'A031990008';
        os.Z_Impianto__c        = imp.Id;
        insert os;

        // Recupero la pagina
        PageReference pageRef = Page.odsUMAccettazSostFG;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put(StampaDocOds.paramIdODS, os.Id);
        StampaDocOds sdoCtrl = new StampaDocOds();

        //Aggiornamento custom setting rimuovendo email
        Email__c emCS = [SELECT Id, EmailAccettODS__c
                FROM Email__c];
        emCS.EmailAccettODS__c = null;
        update emCS;

        try{
            //Copertura eccezione mancanza email
            sdoCtrl = new StampaDocOds();
        }catch(Exception e){}

        //Creazione codice pagamento selezionato
        Z_CodiceFatturazione__c codFatt = new Z_CodiceFatturazione__c(Z_OrdineServizio__c=os.Id,
                Z_CodiceDestinazione__c='codDest',
                Z_Selezionato__c = true,
                Z_DescrizioneCondizionePagamento__c= StampaDocOds.descrPagamAnt);
        insert codFatt;

        //Simulazione condizioni in essere
        os.Z_Condizioni_di_Pagamento__c = Cost.ODS_CONDPAGAM_INESSERE;
        update os;

        emCS.EmailAccettODS__c = 'a@b.com';
        update emCS;
        sdoCtrl = new StampaDocOds();

        //Valorizzazione altra destinazione sui codici di pagamento
        codFatt.Z_AltraDestinazione__c = 'other';
        update codFatt;
        sdoCtrl = new StampaDocOds();

        Test.stopTest();
    }

    //AlbertoF:31.07.2014
    //Copre classe StampaDocOds
    static testMethod void testClassiODS_08_Stampa() {

        Test.startTest();

        Account acc = [SELECT Id
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id
                FROM Asset
                LIMIT 1];

        Contact	con	=	[SELECT	Id
                FROM	Contact
                LIMIT 1];

        // Recupero un articolo
        Product2 prd = [SELECT Id
                FROM Product2
                WHERE IsActive = TRUE LIMIT 1];

        // Creo un ODS e lo associo all'impianto
        List<Z_OrdineServizio__c> listODS = new List<Z_OrdineServizio__c>();

        Z_OrdineServizio__c ods = TestMethod_Data.createODS(acc, 'my type');
        ods.Z_TipoServizio__c   = Cost.ODS_TIPOSERV_UM_SOSTFG;
        ods.Z_Combo__c          = true;
        ods.Z_Servizio__c       = prd.Id;
        ods.Z_Prodotto_BT__c    = prd.Id;
        ods.Z_Contatto__c		= con.Id;
        listODS.add(ods);

        ods = ods.clone(false, false);
        ods.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_CONTRATTI;
        listODS.add(ods);

        ods = ods.clone(false, false);
        ods.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_RIPARAZ;
        ods.Z_Combo__c= true;
        ods.Z_Tipo_Contratto__c = 'CANONE_A';
        listODS.add(ods);

        insert listODS;

        //Creazione servizio selezionato
        Z_ServizioSelezionato__c servSel = new Z_ServizioSelezionato__c(Z_Prezzo_di_Vendita__c=50);
        servSel.Z_Ordine_Servizio__c = listODS[1].Id;
        insert servSel;

        ApexPages.currentPage().getParameters().put(StampaDocOds.paramIdODS, listODS[0].Id);
        StampaDocOds sdoCtrl = new StampaDocOds();

        ApexPages.currentPage().getParameters().put(StampaDocOds.paramIdODS, listODS[1].Id);
        sdoCtrl = new StampaDocOds();

        ApexPages.currentPage().getParameters().put(StampaDocOds.paramIdODS, listODS[2].Id);
        sdoCtrl = new StampaDocOds();

        Test.stopTest();
    }

    //AlbertoF:31.07.2014
    //Copre classeGestioneOdsSerNumbUM
    static testMethod void testClassiODS_09() {

        /* Test CLASSE:
         * GestioneOdsSerNumbUM
         */
        Account acc = [SELECT Id
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id
                FROM Asset
                LIMIT 1];

        // Recupero un articolo
        Product2 prd = [SELECT Id
                FROM Product2
                WHERE IsActive = TRUE LIMIT 1];

        // Creo un ODS non UM e lo associo all'impianto
        Z_OrdineServizio__c os0 = new Z_OrdineServizio__c();
        os0.Z_TipoServizio__c = Cost.ODS_TIPOSERV_MH_INTCAT;
        os0.Z_Cliente__c = acc.Id;
        os0.Z_Servizio__c = prd.Id;
        os0.Stato__c = Cost.ODS_REGISTRATO;
        os0.Z_Impianto__c = imp.Id;
        insert os0;

        // Recupero la pagina
        PageReference pageRef0 = Page.gestioneOdsSerNumbUM;
        Test.setCurrentPage(pageRef0);
        ApexPages.currentPage().getParameters().put('id', os0.Id);
        GestioneOdsSerNumbUM that0 = new GestioneOdsSerNumbUM(new ApexPages.StandardController(new Z_OrdineServizio__c()));

        that0.save();

        Test.startTest();

        // Creo un ODS e lo associo all'impianto
        Z_OrdineServizio__c os = new Z_OrdineServizio__c();
        os.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_MESINFUNZ;
        os.Z_Cliente__c = acc.Id;
        os.Z_Servizio__c = prd.Id;
        os.Stato__c = Cost.ODS_REGISTRATO;
        os.Z_Serial_Number__c = 'A031990008';
        os.Z_Impianto__c = imp.Id;
        insert os;

        // Recupero la pagina
        PageReference pageRef = Page.gestioneOdsSerNumbUM;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('id', os.Id);
        GestioneOdsSerNumbUM that = new GestioneOdsSerNumbUM(new ApexPages.StandardController(new Z_OrdineServizio__c()));

        that.save();
        that.oldSerNumber = '';
        that.save();
        that.oldSerNumber = 'A031990009';
        that.save();

        that.cancel();

        Z_OrdineServizio__c os1 = new Z_OrdineServizio__c();
        os1.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_CONTRATTI;
        os1.Z_Selezione_Articolo_Servizio__c = 'LG-V/CTRMF';
        os1.Z_Cliente__c = acc.Id;
        os1.Z_Servizio__c = prd.Id;
        os1.Stato__c = Cost.ODS_BOZZA;
        os1.Z_Serial_Number__c = 'O31M103773';
        os1.Z_Impianto__c = imp.Id;
        insert os1;

        PageReference pageRef1 = Page.gestioneOdsSerNumbUM;
        Test.setCurrentPage(pageRef1);
        ApexPages.currentPage().getParameters().put('id', os1.Id);
        GestioneOdsSerNumbUM that1 = new GestioneOdsSerNumbUM(new ApexPages.StandardController(new Z_OrdineServizio__c()));

        that1.noServices = true;
        that1.save();

        that1.noServices = false;
        that1.selectedProducts.clear();
        that1.save();

        Product2 prod = new Product2();
        prod.Name = 'PROD';
        prod.ProductCode = 'LG-V/CTRMF';
        insert prod;
        Product2 serv = new Product2();
        serv.Name = 'SERV';
        serv.ProductCode = 'LG-V/CTRMF';
        insert serv;
        Z_ServizioProdotto__c sp = TestMethod_Data.createServizioProdotto(prd, serv);
        insert sp;
        //that1.ods_Orig.Z_Prodotto_BT__c = prod.Id;

        Z_OrdineServizio__c os2 = new Z_OrdineServizio__c();
        os2.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_CONTRATTI;
        os2.Z_Selezione_Articolo_Servizio__c = 'LG-V/CTRMF';
        os2.Z_Cliente__c = acc.Id;
        os2.Z_Servizio__c = serv.Id;
        os2.Stato__c = Cost.ODS_BOZZA;
        os2.Z_Serial_Number__c = 'O31M103773';
        os2.Z_Impianto__c = imp.Id;
        os2.Z_Prodotto_BT__c = prod.Id;
        insert os2;

        PageReference pageRef2 = Page.gestioneOdsSerNumbUM;
        Test.setCurrentPage(pageRef2);
        ApexPages.currentPage().getParameters().put('id', os2.Id);
        GestioneOdsSerNumbUM that2 = new GestioneOdsSerNumbUM(new ApexPages.StandardController(new Z_OrdineServizio__c()));

        that2.noServices = false;
        that2.productsFromSerialNumber();
        that2.save();

        Test.stopTest();
    }

    //Copertura metodo GestioneOdsSerNumbUM.save per ODS
    // di tipo diverso da UM-Contratti
    static testMethod void testClassiODS_09_2() {

        Account acc = [SELECT Id
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id
                FROM Asset
                LIMIT 1];

        // Recupero un articolo
        Product2 prd = [SELECT Id,Name, ProductCode
                FROM Product2
                WHERE IsActive = TRUE LIMIT 1];

        // Creo un ODS non UM e lo associo all'impianto
        Z_OrdineServizio__c os0 = new Z_OrdineServizio__c(  Z_TipoServizio__c   = Cost.ODS_TIPOSERV_MH_INTCAT,
                Z_Cliente__c        = acc.Id,
                Z_Servizio__c       = prd.Id,
                Stato__c            = Cost.ODS_REGISTRATO,
                Z_Impianto__c       = imp.Id);
        insert os0;

        // Recupero la pagina
        PageReference pageRef0 = Page.gestioneOdsSerNumbUM;
        Test.setCurrentPage(pageRef0);
        ApexPages.currentPage().getParameters().put('id', os0.Id);
        GestioneOdsSerNumbUM that0 = new GestioneOdsSerNumbUM(new ApexPages.StandardController(new Z_OrdineServizio__c()));

        Test.startTest();
        Test.setMock(WebServiceMock.class, new Mock_WebService());

        //Simulo la restituzione di due prodotti anziché uno solo
        Mock_WebService.wsArtSerMoreProdRes = true;

        //Valorizo il prodotto che il WS mi restituirà
        Mock_WebService.listProdWsSer.add(prd);

        that0.ods_Orig.Z_Serial_Number__c = 'A031990008';
        that0.save();

        Test.stopTest();
    }

    //Copertura metodo GestioneOdsSerNumbUM.productsFromSerialNumber per ODS
    // di tipo diverso da UM-Contratti
    static testMethod void testClassiODS_09_3() {

        Account acc = [SELECT Id
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id
                FROM Asset
                LIMIT 1];

        // Recupero un articolo
        Product2 prd = [SELECT Id,Name, ProductCode
                FROM Product2
                WHERE IsActive = TRUE LIMIT 1];

        // Creo un ODS non UM e lo associo all'impianto
        Z_OrdineServizio__c os0 = new Z_OrdineServizio__c(  Z_TipoServizio__c   = Cost.ODS_TIPOSERV_MH_INTCAT,
                Z_Cliente__c        = acc.Id,
                Z_Servizio__c       = prd.Id,
                Stato__c            = Cost.ODS_REGISTRATO,
                Z_Impianto__c       = imp.Id);
        insert os0;

        // Recupero la pagina
        PageReference pageRef0 = Page.gestioneOdsSerNumbUM;
        Test.setCurrentPage(pageRef0);
        ApexPages.currentPage().getParameters().put('id', os0.Id);
        GestioneOdsSerNumbUM that0 = new GestioneOdsSerNumbUM(new ApexPages.StandardController(new Z_OrdineServizio__c()));

        Test.startTest();
        Test.setMock(WebServiceMock.class, new Mock_WebService());

        //Simulo la restituzione di due prodotti anziché uno solo
        Mock_WebService.wsArtSerMoreProdRes = true;

        //Valorizo il prodotto che il WS mi restituirà
        Mock_WebService.listProdWsSer.add(prd);

        //Simulo la variazione del SN
        that0.oldSerNumber = 'A031990008';
        that0.productsFromSerialNumber();

        Test.stopTest();
    }

    //Copertura metodi classe GestioneOdsSerNumbUM per ODS di tipo UGUALE a UM-Contratti
    //1) productsFromSerialNumber
    //2) save
    static testMethod void testClassiODS_09_4() {

        Account acc = [SELECT Id
                FROM Account
                WHERE Name=:accInstName];

        Asset imp   = [SELECT Id
                FROM Asset
                LIMIT 1];

        // Recupero un articolo
        Product2 prd = [SELECT Id,Name, ProductCode
                FROM Product2
                WHERE IsActive = TRUE LIMIT 1];

        // Creo un ODS non UM e lo associo all'impianto
        Z_OrdineServizio__c os0 = new Z_OrdineServizio__c(  Z_TipoServizio__c   = Cost.ODS_TIPOSERV_UM_CONTRATTI,
                Z_Cliente__c        = acc.Id,
                Z_Servizio__c       = prd.Id,
                Stato__c            = Cost.ODS_REGISTRATO,
                Z_Impianto__c       = imp.Id,
                Z_Serial_Number__c  = 'A031990007',
                Z_Prodotto_BT__c    = prd.Id);
        insert os0;

        // Recupero la pagina
        PageReference pageRef0 = Page.gestioneOdsSerNumbUM;
        Test.setCurrentPage(pageRef0);
        ApexPages.currentPage().getParameters().put('id', os0.Id);
        GestioneOdsSerNumbUM that0 = new GestioneOdsSerNumbUM(new ApexPages.StandardController(new Z_OrdineServizio__c()));

        //Creazione servizio selezionato per consentire poi la copertura del codice successivo allla callout
        Z_ServizioSelezionato__c servSel = TestMethod_Data.createServizioSelezionato(os0, prd);
        insert servSel;

        Test.startTest();
        Test.setMock(WebServiceMock.class, new Mock_WebService());

        //Simulo la restituzione di due prodotti anziché uno solo
        Mock_WebService.wsArtSerMoreProdRes = true;

        //Valorizo il prodotto che il WS mi restituirà
        Mock_WebService.listProdWsSer.add(prd);

        //Simulo la variazione del SN
        that0.oldSerNumber = 'A031990008';
        that0.productsFromSerialNumber();

        //Ripeto l'operazione senza variare il SN
        that0.oldSerNumber = os0.Z_Serial_Number__c;
        that0.productsFromSerialNumber();

        //Selezione servizi e rimozione prezzo di vendita e tento di salvare
        for(GestioneOdsSerNumbUM.productWrapper pw : that0.getProducts()){
            pw.selected     = true;
            pw.salesPrice   = 0;
        }
        that0.save();

        //Ripristino il prezzo e salvo
        for(GestioneOdsSerNumbUM.productWrapper pw : that0.getProducts())
            pw.salesPrice   = 50;
        that0.save();

        //Svuotamento lista servizi e copertura eccezione callout perché avvenuta DML in precedenza
        that0.oldSerNumber = 'A031990008';
        that0.productsFromSerialNumber();

        Test.stopTest();

    }

    public static String accInstName    = 'cliente installatore';
    public static String accFinName     = 'cliente finale';

    @TestSetup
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

        //Creazione contatto
        Contact con		= TestMethod_Data.creaContact();
        con.AccountId 	= accInst.Id;
        insert con;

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

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(accInst, accFin);
        insert imp;
    
        PRG_RecordTypeID__c prgRT = TestMethod_Data.createPRGRecTypeId();
        insert prgRT;
        
        //Creazione Prodotto
        String prodCode = String.valueOf((Math.random()*10000000));
        List<Product2> listPrd = new List<Product2>();
        Product2 prd, prdTmp;
        for(Integer i=0;i<2;i++){

            prdTmp = TestMethod_Data.createProdotto('prod name '+i, prodCode+i, true);

            if(i==0)
                prd = prdTmp;

            listPrd.add(prdTmp);
        }
        insert listPrd;

        //Creazione servizio prodotto per ODS "UM - Contratti"
        Z_ServizioProdotto__c servProd = TestMethod_Data.createServizioProdotto(prd, prd);
        insert servProd;

        //Aggiunta prodotto a listino STD ed RR
        Id stdPBId = Test.getStandardPricebookId();
        //PricebookEntry pbe = TestMethod_Data.createPricebookEntry(new Pricebook2(Id=stdPBId), prd);
        //insert pbe;

        //Creazione listino RR
        Pricebook2 pbRR = TestMethod_Data.createPricebook(Cost.LISTINO_RR+1);
        insert pbRR;
    
        PricebookEntry pbe = TestMethod_Data.createPricebookEntry(pbRR, prd);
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
        accNoCRM.KYC_FatturatoPotenziale__c = 1000;
        accBT.KYC_FatturatoPotenziale__c = 1000;
        update new List<Account>{accNoCRM, accBT};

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

        eato = TestMethod_Data.createElencoArticoliTipoODS(Cost.ODS_TIPOSERV_PTASSTEC);
        eato.Z_Articolo_per_Tipo_Ods__c = OrdServController.elencoArtODS_NOART;
        listEATO.add(eato);

        eato = TestMethod_Data.createElencoArticoliTipoODS(Cost.ODS_TIPOSERV_PTMESSFUNZ);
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

    }
}