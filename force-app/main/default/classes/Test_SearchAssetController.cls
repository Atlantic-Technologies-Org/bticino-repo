/**
 * Created by dgagliardi on 08/01/2021.
 */

@IsTest
private class Test_SearchAssetController {

    public static String accInstName    = 'cliente installatore';
    public static String accFinName     = 'cliente finale';

    static Z_Modello_UPS__c creaModelloUPS(){

        return new Z_Modello_UPS__c(Z_Codice_Modello_UPS__c='0C');
    }

    @TestSetup
    static void testSetup(){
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
        Id standardPricebookId = Test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;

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

        Asset imp2 = TestMethod_Data.createImpiantoNOContratto(accInst, accFin);
        imp2.Name = 'test';
        insert imp2;


        //Creazione Prodotto
        String prodCode = String.valueOf((Math.random()*10000000));
        Product2 prd = TestMethod_Data.createProdotto('prod name', prodCode, true);
        insert prd;

        //Creazione servizio prodotto per ODS "UM - Contratti"
        Z_ServizioProdotto__c servProd = TestMethod_Data.createServizioProdotto(prd, prd);
        insert servProd;

        //Aggiunta prodotto a listino STD ed RR
        Pricebook2 pb2 = TestMethod_Data.createPricebook('test');
        insert pb2;

        //Id stdPBId = Test.getStandardPricebookId();
        PricebookEntry pbe = TestMethod_Data.createPricebookEntry(new Pricebook2(Id=pb2.Id), prd);
        insert pbe;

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
        accNoCRM.Z_MacroCat__c = Cost.MACROCAT_IQ;
        accNoCRM.Z_Macrocategoria__c    = Cost.MACROCAT_CFI;
        accNoCRM.Name                   = 'acc Non a CRM';
        accNoCRM.sede_invio_NC__c = true;
        accNoCRM.Z_Flag_SedeOmaggio__c = true;
        accNoCRM.sede_invio_extrasconto__c = true;

        //Creazione account Bticino
        Account accBT   = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        accBT.Z_MacroCat__c = Cost.MACROCAT_IQ;
        accBT.Name      = 'acc BT';
        accBT.sede_invio_NC__c = true;
        accBT.Z_Flag_SedeOmaggio__c = true;
        accBT.sede_invio_extrasconto__c = true;
        insert new List<Account>{accNoCRM, accBT};
        WFCAFGUtilities.stop = false;

        //Imposto l'id cliente dell'installatore generico e del cliente BT
        accNoCRM.Z_IDCliente__c     = Cost.CLINONACRM;
        accBT.Z_IDCliente__c        = Cost.IDClienteBT;
        update new List<Account>{accNoCRM, accBT};
        WFCAFGUtilities.stop = false;

        Account accTest = [SELECT Id, Z_IDCliente__c, Z_Macrocategoria__c
        FROM Account
        WHERE Id= :accNoCRM.Id];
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
    static void testBehavior() {

        Account acc = [SELECT Id, Z_MacroCat__c
        FROM Account
        WHERE Name=:accInstName];

        Account accFin = [SELECT Id, Z_MacroCat__c
        FROM Account
        WHERE Name=:accFinName];

        Asset imp   = [SELECT Id
        FROM Asset
        WHERE Name = 'IMP prova senza contratto'];

        // Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
        FROM Product2
        WHERE IsActive = TRUE
        LIMIT 1];

        // Recupero la pagina
        PageReference pageRef = Page.searchImpianto;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        SearchAssetController that = new SearchAssetController(new ApexPages.StandardController(new Asset()));

        System.debug('test::');
        Test.startTest();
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
        that.getresultListAsset();
        that.searchPrdServ();
        that.verifSerNumb();
        that.searchSerNumber = 'AQ345RT';
        that.verifSerNumb();
        that.reset();
        that.cancel();

        Test.stopTest();

    }

    @IsTest
    static void Test_SearchAssetController() {

        Account acc = [
                SELECT Id, Z_MacroCat__c, Name, Z_Name_Norm__c, Z_Macrocategoria__c
                FROM Account
                WHERE Name = :accInstName
        ];
        System.debug('$$$ acc ' + acc);

        Account accFin = [
                SELECT Id, Z_MacroCat__c, Name, Z_Name_Norm__c, Z_Macrocategoria__c
                FROM Account
                WHERE Name = :accFinName
        ];
        System.debug('$$$ accFin ' + accFin);

        Asset imp = [
                SELECT Id
                FROM Asset
                WHERE Name = 'IMP prova senza contratto'
        ];

        // Recupero un articolo
        Product2 prd = [
                SELECT Id, ProductCode
                FROM Product2
                WHERE IsActive = TRUE
                LIMIT 1
        ];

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
        that.newContratto.Z_Data_Scadenza__c = Date.today() + 100;
        //Rimuovo la startDate
        that.newContratto.StartDate = null;

        //la creazione del contratto non avviene per mancanza del nome/startdate/intervallo allert
        that.Check(false);

        that.searchCodContratto = 'my Contr';
        that.createNewAsset();
        that.newContratto.Z_Data_Scadenza__c = null;

        //Valorizzo manualmente i seguenti campi
        Asset tmpImp = that.newImpianto;
        tmpImp.Z_Localita_Impianto__c = 'city';
        tmpImp.Z_Indirizzo_Impianto__c = 'ind';
        tmpImp.Z_Provincia_Impianto__c = 'pr';
        tmpImp.Z_CAP_Impianto__c = 'cap';
        tmpImp.Z_Nazione_Impianto__c = 'co';

        //Eccezione inserimento contratto
        that.Check(false);

        //Utente non abilitato alla generazione di impianti
        delete [
                SELECT Id
                FROM UserPermission__c
        ];

        //Copertura metodi per utente non abilitato
        that.createNewAsset();
        that.Check(false);

        Test.stopTest();
    }
}