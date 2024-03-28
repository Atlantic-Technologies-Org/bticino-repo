/**
 * Created by Gabriele Vitanza on 21/12/2020.
 */

@IsTest
private class invioDocOrdiniDiServizioControllerTest {
    @IsTest
    static void testBehavior() {

        Account accInst = TestMethod_Data.createSimpleAccountInsertRequiredObjects();
        accInst.Name                    = 'test acc';
        accInst.Z_Macrocategoria_BT__c  = Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accInst.Z_MacroCat__c           = Cost.MACROCAT_IQ;
        accInst.Z_Categoria_BT__c       = '100 - INSTALLATORI GENERICI';
        accInst.Z_Stato_Fatt__c         = true;
        accInst.Z_Partita_IVA__c        = 'IT01440980124';
        accInst.Z_Codice_Fiscale__c     = 'GUOTTG55C13I312H';
        insert accInst;

        //Creazione Prodotto
        String prodCode = String.valueOf((Math.random()*10000000));
        List<Product2> listPrd = new List<Product2>();
        Product2 prd = TestMethod_Data.createProdotto('prod name', prodCode, true);

        //Aggiunta prodotto a listino STD ed RR
        Pricebook2 pb2 = TestMethod_Data.createPricebook('test');
        insert pb2;

        //Creazione servizio prodotto per ODS "UM - Contratti"
        Z_ServizioProdotto__c servProd = TestMethod_Data.createServizioProdotto(prd, prd);
        insert servProd;

        //Creazione ODS senza prodotto
        Z_OrdineServizio__c ods = TestMethod_Data.createODS(accInst, 'my type');
        ods.Z_TipoServizio__c   = Cost.ODS_TIPOSERV_UM_CONTRATTI;
        ods.Z_Combo__c          = true;
        ods.Z_Prodotto_BT__c    = prd.Id;
        ods.Z_Servizio__c       = prd.Id;
        insert ods;

        //Creazione custom setting Email__c
        TestMethod_Data.createEmailCustomSetting();

        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put(invioDocOrdiniDiServizioController.paramId, ods.Id);

        invioDocOrdiniDiServizioController idodsc = new invioDocOrdiniDiServizioController();

        //Invio valido
        idodsc.emailText = 'a';
        idodsc.sendEmail();

        Account acc = TestMethod_Data.createSimpleAccountInsertRequiredObjects();
        acc.Name                     = 'test acc 2';
        acc.Z_Macrocategoria_BT__c   = 'CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c            = Cost.MACROCAT_CFI;
        acc.Z_Categoria_BT__c        = 'CFI - CLIENTE FINALE';
        acc.Z_Stato_Fatt__c          = false;
        acc.Z_Partita_IVA__c         = '';
        acc.Z_Codice_Fiscale__c      = 'GUOTTG55C13I312H';
        insert acc;

        Asset imp = TestMethod_Data.createImpiantoNOContratto(accInst, acc);
        insert imp;



        // Creo un altro cliente installatore
        Account acc1 = TestMethod_Data.createSimpleAccountInsertRequiredObjects();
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
        Z_OrdineServizio__c os2 = TestMethod_Data.createODS(acc1, 'my type');
        os2.Z_ClienteInstallatore__c = true;
        os2.Z_TipoServizio__c = Cost.ODS_TIPOSERV_ST_TERZ;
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
        os1.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_EXC;
        os1.Z_Cliente__c = acc1.Id;
        os1.Z_Prodotto_BT__c = prd.Id;//[select Id from Product2 Where IsActive = true limit 1].Id;
        os1.Stato__c = Cost.ODS_BOZZA;
        os1.Z_Serial_Number__c = 'A031990008';
        os1.Z_Servizio__c = prd.Id;
        insert os1;

        Z_RigaOrdineServizio__c ros = new Z_RigaOrdineServizio__c();
        ros.Z_Ordine_di_servizio__c = os1.Id;
        ros.Z_Prodotto__c = prd.Id;
        ros.Z_NoStampa__c = true;
        insert ros;

        // Recupero la pagina
        PageReference pageRef1 = Page.invioDocOrdineDiServizio;
        Test.setCurrentPage(pageRef1);
        ApexPages.currentPage().getParameters().put('id', os1.Id);
        invioDocOrdiniDiServizioController that1 = new invioDocOrdiniDiServizioController ();

        that1.sendEmail();
        that1.addAttachmentDatiPagamento();

        //Creazione file
        ContentVersion cv = new ContentVersion();
        cv.FirstPublishLocationId = os1.Id;
        cv.VersionData = Blob.valueOf('test');
        cv.Title = 'test';
        cv.PathOnClient = 'test';
        insert cv;

        invioDocOrdiniDiServizioController.custFiles cf = new invioDocOrdiniDiServizioController.custFiles(cv);

        // Invio una mail con allegati
        that1.destMail = 'x.y@z.it';
        that1.emailText = 'xxx';
        that1.toCc = 'a.b@z.it';
        that1.oggetto = 'YYY';
        that1.allegatiID.add(cv.Id);
        that1.sendEmail();

        // Aggiungo allegati
        that1.newAttachments.add(cv);
        that1.addAttachment();
        that1.addAttachmentMailOfferta();

        // Cancello allegati
        that1.listCustFiles.add(new invioDocOrdiniDiServizioController.custFiles(cv));
        for(invioDocOrdiniDiServizioController.custFiles custFile: that1.listCustFiles)
            custFile.selected = true;
        that1.removeAttachment();

        // Annulla
        that1.cancel();

        Test.stopTest();


    }

    @IsTest
    static void testBehavior2(){
        Account accInst = TestMethod_Data.createSimpleAccountInsertRequiredObjects();
        accInst.Name                    = 'test acc';
        accInst.Z_Macrocategoria_BT__c  = Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accInst.Z_MacroCat__c           = Cost.MACROCAT_IQ;
        accInst.Z_Categoria_BT__c       = '100 - INSTALLATORI GENERICI';
        accInst.Z_Stato_Fatt__c         = true;
        accInst.Z_Partita_IVA__c        = 'IT01440980124';
        accInst.Z_Codice_Fiscale__c     = 'GUOTTG55C13I312H';
        insert accInst;

        //Creazione Prodotto
        String prodCode = String.valueOf((Math.random()*10000000));
        List<Product2> listPrd = new List<Product2>();
        Product2 prd = TestMethod_Data.createProdotto('prod name', prodCode, true);

        //Aggiunta prodotto a listino STD ed RR
        Pricebook2 pb2 = TestMethod_Data.createPricebook('test');
        insert pb2;

        //Creazione servizio prodotto per ODS "UM - Contratti"
        Z_ServizioProdotto__c servProd = TestMethod_Data.createServizioProdotto(prd, prd);
        insert servProd;

        //Creazione ODS senza prodotto
        Z_OrdineServizio__c ods = TestMethod_Data.createODS(accInst, 'my type');
        ods.Z_TipoServizio__c   = Cost.ODS_TIPOSERV_ST_TERZ;
        ods.Z_Combo__c          = true;
        ods.Z_Prodotto_BT__c    = prd.Id;
        ods.Z_Selezione_Articolo_Servizio__c = 'BT-3543LV';
        ods.Z_Servizio__c       = prd.Id;
        insert ods;

        //Creazione ODS senza prodotto
        Z_OrdineServizio__c ods2 = TestMethod_Data.createODS(accInst, 'my type');
        ods2.Z_TipoServizio__c   = Cost.ODS_TIPOSERV_ST_TERZ;
        ods2.Z_Combo__c          = true;
        ods2.Z_Prodotto_BT__c    = prd.Id;
        ods2.Z_Selezione_Articolo_Servizio__c = 'BT-V/OSPSERV';
        ods2.Z_Servizio__c       = prd.Id;
        insert ods2;


        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put(invioDocOrdiniDiServizioController.paramId, ods.Id);

        //Creazione custom setting Email__c
        TestMethod_Data.createEmailCustomSetting();

        invioDocOrdiniDiServizioController idodsc = new invioDocOrdiniDiServizioController();

        //Invio valido
        idodsc.emailText = 'a';
        idodsc.sendEmail();

        Account acc = TestMethod_Data.createSimpleAccountInsertRequiredObjects();
        acc.Name                     = 'test acc 2';
        acc.Z_Macrocategoria_BT__c   = 'CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c            = Cost.MACROCAT_CFI;
        acc.Z_Categoria_BT__c        = 'CFI - CLIENTE FINALE';
        acc.Z_Stato_Fatt__c          = false;
        acc.Z_Partita_IVA__c         = '';
        acc.Z_Codice_Fiscale__c      = 'GUOTTG55C13I312H';
        insert acc;

        Asset imp = TestMethod_Data.createImpiantoNOContratto(accInst, acc);
        insert imp;



        // Creo un altro cliente installatore
        Account acc1 = TestMethod_Data.createSimpleAccountInsertRequiredObjects();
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

        // Recupero la pagina
        PageReference pageRef1 = Page.invioDocOrdineDiServizio;
        Test.setCurrentPage(pageRef1);
        ApexPages.currentPage().getParameters().put('id', ods.Id);
        invioDocOrdiniDiServizioController that1 = new invioDocOrdiniDiServizioController ();

        that1.sendEmail();
        that1.addAttachmentDatiPagamento();

        //Creazione file
        ContentVersion cv = new ContentVersion();
        cv.FirstPublishLocationId = ods.Id;
        cv.VersionData = Blob.valueOf('test');
        cv.Title = 'test';
        cv.PathOnClient = 'test';
        insert cv;

        invioDocOrdiniDiServizioController.custFiles cf = new invioDocOrdiniDiServizioController.custFiles(cv);

        // Invio una mail con allegati
        that1.destMail = 'x.y@z.it';
        that1.emailText = 'xxx';
        that1.toCc = 'a.b@z.it';
        that1.oggetto = 'YYY';
        that1.allegatiID.add(cv.Id);
        that1.sendEmail();

        // Aggiungo allegati
        that1.newAttachments.add(cv);
        that1.addAttachment();
        that1.addAttachmentMailOfferta();

        // Cancello allegati
        that1.listCustFiles.add(new invioDocOrdiniDiServizioController.custFiles(cv));
        for(invioDocOrdiniDiServizioController.custFiles custFile: that1.listCustFiles)
            custFile.selected = true;
        that1.removeAttachment();

        // Annulla
        that1.cancel();

        Test.stopTest();
    }

}