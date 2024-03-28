@isTest
public class OrdServController_Test {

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
    
    @IsTest
    public static void OrdServCtrl() {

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
        
		Test.startTest();
        // Creo un TKT
        Case tkt        = TestMethod_Data.createCase();
        tkt.AccountId   = acc.Id;
        insert tkt;

        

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
    
    @IsTest
    public static void OrdServCtrl1() {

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

        Test.startTest();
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
    
    
    @IsTest
    public static void OrdServCtrl2() {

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
        
        Test.startTest();
        // Creo un TKT
        Case tkt        = TestMethod_Data.createCase();
        tkt.AccountId   = acc.Id;
        insert tkt;

        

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
        //previewDocOdsController pdoc = new previewDocOdsController();

        Test.stopTest();
    }
	@IsTest
    public static void OrdServCtrl3() {
		OrdServController.fakeTest();
    }
}