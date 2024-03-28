@isTest
private class Test_UtilPreventivo {

    static testMethod void UtilPreventivo_unit1() {

        Id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;

        Opportunity opp = TestMethod_Data.createOptyNew('Negoziazione', 'Sell out', 'Famiglia');
        opp.StageName= 'Qualifica';
        opp.Stato__c = 'Vendita';
        insert opp;

        Pricebook2 newprice = new Pricebook2();
        newprice.Name = Cost.LISTINO_RR+'%';
        newprice.IsActive = true;
        insert newprice;
        
        Z_Listino__c listino = new Z_Listino__c();
        listino.Name='RR-Test';
        listino.Z_Inizio_Validita__c = Date.Today().addDays(-7);
        listino.Z_Listino__c=newprice.Id;
        insert listino;
        
        //Estensione
        Pricebook2 newprice2 = new Pricebook2();
        newprice2.Name = 'Fornitori';/* Cost.LISTINO_RR+'%'+System.currentTimeMillis(); */
        newprice2.IsActive = true;
        insert newprice2;
        
        Z_Listino__c listino2 = new Z_Listino__c();
        listino2.Name='GG-Test2';
        listino2.Z_Inizio_Validita__c = Date.Today().addDays(-7);
        listino2.Z_Catalogo_Estero__c = false;
        listino2.Z_Listino__c=newprice2.Id;
        insert listino2;
        
        Z_Offerta__c off = new Z_Offerta__c();
        off.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
        off.Name = System.currentTimeMillis()+'-001';
        off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
        off.Z_Normativa__c='Test';
        off.Opportunity__c = opp.Id;
        off.Z_Listino__c = listino.Id;
        off.Z_ListinoGG__c = listino2.Id;
        insert off;

		Product2 pp = new Product2();
        pp.RecordTypeId=Cost.RECORD_TYPE_MACROFAMIGLIA; //padre
        pp.Name='Prodotto Padre Test';
        pp.Z_MDN__c='01;03;09';
        pp.ProductCode = 'BT-QMTA16ABL';
        pp.Z_Quantit_confezione__c = 1;
        pp.Z_NON_BT_LG__c = false;
        pp.isActive = true;
        insert pp;

        Product2 p = new Product2();
        p.Z_Macrofamiglia__c=pp.id;
        p.RecordTypeId=Cost.RECORD_TYPE_SQUADRA; //figlio
        p.Name='Prodotto Figlio Test';
        p.ProductCode = 'LG-401441';
        p.Z_Quantit_confezione__c = 1;
        p.Z_NON_BT_LG__c = false;
        pp.isActive = true;
        insert p;
        List<Product2> productList = new List<Product2>();
        productList.add(pp);
        productList.add(p);

        PricebookEntry pbeStandardp = new PricebookEntry();
        pbeStandardp.IsActive = p.IsActive;
        pbeStandardp.Pricebook2Id = Test.getStandardPricebookId();
        pbeStandardp.Product2Id = p.Id;
        pbeStandardp.UnitPrice = 0;
        //insert pbeStandardp;

        PricebookEntry pbeStandard = new PricebookEntry();
        pbeStandard.IsActive = pp.IsActive;
        pbeStandard.Pricebook2Id = Test.getStandardPricebookId();
        pbeStandard.Product2Id = pp.Id;
        pbeStandard.UnitPrice = 0;
        //insert pbeStandard;

        PricebookEntry pbeStandardPadre = new PricebookEntry();
        pbeStandardPadre.IsActive = pp.IsActive;
        pbeStandardPadre.Pricebook2Id = newprice2.Id;//Test.getStandardPricebookId();
        pbeStandardPadre.Product2Id = pp.Id;
        pbeStandardPadre.UnitPrice = 1;
        insert pbeStandardPadre;

        Z_PriceBookEntry__c pbeExtensionGG = new Z_PriceBookEntry__c();
        pbeExtensionGG.Prodotto__c = pp.Id;
        pbeExtensionGG.Z_Listino__c = listino2.Id;
        pbeExtensionGG.Z_PrezzoVariabile__c = 1;
        pbeExtensionGG.Z_PriceBookEntryId__c = listino2.Id;
        insert pbeExtensionGG;
        
        Pricebook2 customPB = new Pricebook2(Name='GG-3101', isActive=true);
        insert customPB;

        PricebookEntry customPBE = new PricebookEntry();
        customPBE.IsActive = p.IsActive;
        customPBE.Pricebook2Id = customPB.Id;
        customPBE.Product2Id = p.Id;
        customPBE.UnitPrice = 0;
        insert customPBE;

        PricebookEntry customPBEPAdre = new PricebookEntry();
        customPBEPAdre.IsActive = pp.IsActive;
        customPBEPAdre.Pricebook2Id = customPB.Id;
        customPBEPAdre.Product2Id = pp.Id;
        customPBEPAdre.UnitPrice = 1;
        insert customPBEPAdre;

        
        
        Prodotto__c prodCS = TestMethod_Data.createProdottoCustomSetting(p);

		BS_CreaRighePreventivoController.generaGruppoRighe(off.Id, productList, 'new', 'Test_groupName');


        
        
	}

    static testMethod void UtilPreventivo_unit1b() {

        Id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;

        Opportunity opp = TestMethod_Data.createOptyNew('Negoziazione', 'Sell out', 'Famiglia');
        opp.StageName= 'Qualifica';
        opp.Stato__c = 'Vendita';
        insert opp;

        Pricebook2 newprice = new Pricebook2();
        newprice.Name = Cost.LISTINO_RR+'%';
        newprice.IsActive = true;
        insert newprice;

        Z_Listino__c listino = new Z_Listino__c();
        listino.Name='RR-Test';
        listino.Z_Inizio_Validita__c = Date.Today().addDays(-7);
        listino.Z_Listino__c=newprice.Id;
        insert listino;

        //Estensione
        Pricebook2 newprice2 = new Pricebook2();
        newprice2.Name = 'Fornitori';/* Cost.LISTINO_RR+'%'+System.currentTimeMillis(); */
        newprice2.IsActive = true;
        insert newprice2;

        Z_Listino__c listino2 = new Z_Listino__c();
        listino2.Name='GG-Test2';
        listino2.Z_Inizio_Validita__c = Date.Today().addDays(-7);
        listino2.Z_Catalogo_Estero__c = false;
        listino2.Z_Listino__c=newprice2.Id;
        insert listino2;

        Z_Offerta__c off = new Z_Offerta__c();
        off.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
        off.Name = System.currentTimeMillis()+'-001';
        off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
        off.Z_Normativa__c='Test';
        off.Opportunity__c = opp.Id;
        off.Z_Listino__c = listino.Id;
        off.Z_ListinoGG__c = listino2.Id;
        insert off;

        Product2 pp = new Product2();
        pp.RecordTypeId=Cost.RECORD_TYPE_MACROFAMIGLIA; //padre
        pp.Name='Prodotto Padre Test';
        pp.Z_MDN__c='01;03;09';
        pp.ProductCode = 'BT-QMTA16ABL';
        pp.Z_Quantit_confezione__c = 1;
        pp.Z_NON_BT_LG__c = true;
        pp.isActive = true;
        insert pp;

        Product2 p = new Product2();
        p.Z_Macrofamiglia__c=pp.id;
        p.RecordTypeId=Cost.RECORD_TYPE_SQUADRA; //figlio
        p.Name='Prodotto Figlio Test';
        p.ProductCode = 'LG-401441';
        p.Z_Quantit_confezione__c = 1;
        p.Z_NON_BT_LG__c = false;
        pp.isActive = true;
        insert p;
        List<Product2> productList = new List<Product2>();
        productList.add(pp);
        productList.add(p);

        PricebookEntry pbeStandardp = new PricebookEntry();
        pbeStandardp.IsActive = p.IsActive;
        pbeStandardp.Pricebook2Id = Test.getStandardPricebookId();
        pbeStandardp.Product2Id = p.Id;
        pbeStandardp.UnitPrice = 0;
        //insert pbeStandardp;

        PricebookEntry pbeStandard = new PricebookEntry();
        pbeStandard.IsActive = pp.IsActive;
        pbeStandard.Pricebook2Id = Test.getStandardPricebookId();
        pbeStandard.Product2Id = pp.Id;
        pbeStandard.UnitPrice = 0;
        //insert pbeStandard;

        PricebookEntry pbeStandardPadre = new PricebookEntry();
        pbeStandardPadre.IsActive = pp.IsActive;
        pbeStandardPadre.Pricebook2Id = newprice2.Id;//Test.getStandardPricebookId();
        pbeStandardPadre.Product2Id = pp.Id;
        pbeStandardPadre.UnitPrice = 1;
        insert pbeStandardPadre;

        Z_PriceBookEntry__c pbeExtensionGG = new Z_PriceBookEntry__c();
        pbeExtensionGG.Prodotto__c = pp.Id;
        pbeExtensionGG.Z_Listino__c = listino2.Id;
        pbeExtensionGG.Z_PrezzoVariabile__c = 1;
        pbeExtensionGG.Z_PriceBookEntryId__c = listino2.Id;
        insert pbeExtensionGG;

        Pricebook2 customPB = new Pricebook2(Name='GG-3101', isActive=true);
        insert customPB;

        PricebookEntry customPBE = new PricebookEntry();
        customPBE.IsActive = p.IsActive;
        customPBE.Pricebook2Id = customPB.Id;
        customPBE.Product2Id = p.Id;
        customPBE.UnitPrice = 0;
        insert customPBE;

        PricebookEntry customPBEPAdre = new PricebookEntry();
        customPBEPAdre.IsActive = pp.IsActive;
        customPBEPAdre.Pricebook2Id = customPB.Id;
        customPBEPAdre.Product2Id = pp.Id;
        customPBEPAdre.UnitPrice = 1;
        insert customPBEPAdre;



        Prodotto__c prodCS = TestMethod_Data.createProdottoCustomSetting(p);



        BS_CreaRighePreventivoController.generaGruppoRighe(off.Id, productList, 'new', 'Test_groupName');


    }


    static testMethod void UtilPreventivo_unit1_2() {

        Id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;

        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;
        
        Prodotto__c prodCs = Prodotto__c.getInstance();
        prodCS.Z_ListFornitori__c = 'RR-';
        insert prodCs;
                
        Pricebook2 newprice = new Pricebook2();
        newprice.Name = prodCS.Z_ListFornitori__c;
        newprice.IsActive = true;
        insert newprice;
        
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
        
        Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.AccountId=acc.Id;
        opp.DaAssegnare__c=true;
        opp.StageName='Negoziazione';
        opp.CloseDate= date.today().addYears(1);
        opp.StageName= 'Qualifica';
        opp.Stato__c = 'Vendita';
        insert opp;
        
        Product2 prod1 = new Product2();
        prod1.Name='prod1';
        prod1.ProductCode = 'xxy';
        prod1.Description = 'desc';
        prod1.IsActive=true;
        insert prod1;
        
        PricebookEntry pbe = new PricebookEntry();
        pbe.IsActive = prod1.IsActive;
        pbe.Pricebook2Id = Test.getStandardPricebookId();
        pbe.Product2Id = prod1.Id;
        pbe.UnitPrice = 0;
        //insert pbe;
        
        PricebookEntry pbe1 = new PricebookEntry();
        pbe1.IsActive = prod1.IsActive;
        pbe1.Pricebook2Id = newprice.Id;
        pbe1.Product2Id = prod1.Id;
        pbe1.UnitPrice = 0;
        insert pbe1;

        Z_Listino__c listino = new Z_Listino__c();
        listino.Name=Cost.Listino_GG;
        listino.Z_Listino__c=Test.getStandardPricebookId();
        insert listino;
        
        Z_Listino__c listino1 = new Z_Listino__c();
        listino1.Name='RR-Test';
        listino1.Z_Listino__c=listino.Id;//Test.getStandardPricebookId();
        insert listino1;
        
        Z_Offerta__c off = new Z_Offerta__c();
        off.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
        off.Name = System.currentTimeMillis()+'-001';
        off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
        off.Z_Normativa__c='Test';
        off.Z_Listino__c = listino.Id;
        off.Z_Preventivista__c  = UserInfo.getUserId();
        off.Opportunity__c = opp.Id;
        insert off;      
        
        Z_Gruppo_offerta__c gruppo = new Z_Gruppo_offerta__c();
        gruppo.Name = 'Test';
        gruppo.Z_Offerta__c=off.Id;
        gruppo.Z_QuadroMontatoCablato__c=true;
        gruppo.Z_Quantita__c=1;
        insert gruppo;
       
        
        Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Squadra').getRecordTypeId();
        
        //Creazione di un prodotto di tipo Macrofamiglia
        Product2 macrofamiglia = new Product2();
        macrofamiglia.Name = 'My Macrofamiglia';
        macrofamiglia.ProductCode = 'CIV.';
        macrofamiglia.IsActive = true;
        macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        macrofamiglia.Z_MDN__c = '07';
        insert macrofamiglia;
        
        //Creazione di un prodotto di tipo Squadra
        Product2 squadra = new Product2();
        squadra.Name = 'My Squadra';
        squadra.IsActive = macrofamiglia.IsActive;
        squadra.ProductCode = 'CIV.-10';
        squadra.RecordTypeId = Cost.RECORD_TYPE_SQUADRA;
        squadra.Z_Macrofamiglia__c = macrofamiglia.id;
        squadra.Z_MDN__c = '07';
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
        sottogruppo.Z_MDN__c = '07';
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
        articolo.Z_MDN__c = '07';
        insert articolo;

        Z_RigaOfferta__c riga = new Z_RigaOfferta__c();
		riga.Z_GruppOfferta__c = gruppo.Id;
        riga.Z_Offerta__c=off.Id;
        riga.Z_Prodotto__c=articolo.Id;
        riga.Z_NON_BT_LG__c='No';
        riga.Z_Quantity__c=2;
        riga.Z_PrezzoCommerciale__c=10;
        riga.Z_PrezzoVendita__c=10;
        riga.Z_MargineMedioGG__c=0.3;
        riga.Z_QtaMinAcq__c=1;
        riga.Z_ScontoCommerciale__c=0.3;
        riga.Z_NonFornibile__c=true;
        riga.Z_DimA__c=1;
        riga.Z_DimB__c=1;
        riga.Z_DimC__c=1;
        riga.Z_DimU__c=1;
        insert riga;
        
        Test.startTest();
        RestRequest request = new RestRequest();
		request.requestUri ='https://quality.cs88.my.salesforce.com/services/apexrest/Preventivo/v1';
        request.httpMethod = 'POST';
        request.addHeader('Content-Type', 'application/json');
        request.requestBody = Blob.valueOf('{"opportunityId":"'+opp.Id+'","ownerId":"'+UserInfo.getUserId()+'","tipo":"Generico","preventivoId":"","sistemaOrigine":"PSE","creaNegoziazione":false,"stato":"In Lavorazione","gruppiOfferta":[{"nomeGruppoOfferta":"CRT01","descrizione":"CRT 01","righePreventivo":[{"prodotto":"'+prod1.ProductCode+'","quantita":1,"prezzoMinimo":true,"prezzo":123.2454}]}]}');//'+off.Id+'
		RestContext.request = request;
        RestContext.response = new RestResponse();
        RestPreventivoService.doPost();
        
        Test.stopTest();
        
    }
    
    
}