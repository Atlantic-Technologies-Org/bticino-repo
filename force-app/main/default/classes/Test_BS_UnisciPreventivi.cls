@isTest
private class Test_BS_UnisciPreventivi{

    @testSetup
    static void csCreator(){
        Utility__c utCS = Utility__c.getInstance();
        utCS.AreeCompetenzaOwnerTrattativa__c = 'M1;M2;M3;M4';
        insert utCS;
        
        Z_Cap__c cap = new Z_Cap__c(Name='00000',Z_Provincia__c='MI',
                                    RGeo_Soglie__c = 'LOMBARDIA OVEST');
        insert cap;
        Id pricebookId = Test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c();
        cs.StandardPricebookID__c=pricebookId;
        insert cs;
        /*BICSWITCHON aggiungere HW*/
        UserPermission__c userper = new UserPermission__c();
        userper.Z_BypassDisattivaTrigger__c = true;
        insert userper;

        Pricebook2 newprice = new Pricebook2();
        newprice.Name = Cost.LISTINO_RR+'%';
        newprice.IsActive = true;
        insert newprice;
        Test.startTest();
        Opportunity opp = TestMethod_Data.createOptyNew2('Qualifica', 'Sell out', 'Famiglia');
        opp.Pricebook2Id = pricebookId;
        opp.Regione__c = 'LOMBARDIA OVEST';
        opp.Cantiere_provincia__c = 'MI';
        opp.Stato__c = 'Vendita';
        Account acc = [SELECT Id, Z_MacroCat__c, Z_Stato_Fatt__c, Z_IdCliente__c, Z_Partita_IVA__c, Z_Codice_Fiscale__c FROM Account Where Id =: opp.AccountId];

        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '10991860155';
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
        acc.Z_MacroCat__c = 'GG';
        acc.Z_Stato_Fatt__c=false;
        acc.Z_IdCliente__c='9999-000';
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        update acc;

        //opp.Cantiere_Nazione__c = 'IT';
        insert opp;

        Z_Listino__c listino = new Z_Listino__c();
        listino.Name='RR-Test';
        listino.Z_Listino__c=newprice.Id;//pricebookId;
        insert listino;


        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE sObjectType='Trattativa__c'];
        Id rtId = Schema.SObjectType.Trattativa__c.getRecordTypeInfosByName().get('Bozza').getRecordTypeId();

        //Creo la Trattativa
        Trattativa__c trat = new Trattativa__c();
        trat.Fase__c = '03';
        trat.Famiglia_Articolo__c='Articolo';
        trat.Tipo_Trattativa__c = '03';
        trat.Modalita_Recupero__c='MR04';
        trat.Canale__c='Sell In';
        trat.Descrizione__c='Test';
        trat.Cliente__c= acc.Id;
        trat.Motivo_Spesa__c='27';
        trat.Anno_Dal__c='2019';
        trat.Anno_Al__c='2020';
        trat.Mese_Al__c='11';
        trat.Mese_Dal__c='11';
        trat.RecordTypeId=rtId;
        trat.GG_Punto_Vendita__c = acc.Id;
        trat.Sede_Invio_MO_NC__c = acc.Id;
        trat.Opportunita__c = opp.Id;

        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        trat.Periodo_Dal__c = dtFrom;
        trat.Periodo_Al__c = dtTo;

        insert trat;
        Test.stopTest();
    }

    static testMethod void BS_UnisciPreventiviMethod1(){

        Utility__c utCS = Utility__c.getInstance();
        utCS.NegoziazioneReportLink__c = 'testName';

        Id pricebookId = Test.getStandardPricebookId();

        /*Pricebook2 newprice = new Pricebook2();
        newprice.Name = Cost.LISTINO_RR+'%';
        newprice.IsActive = true;
        insert newprice;

        Opportunity opp = TestMethod_Data.createOptyNew2('Qualifica', 'Sell out', 'Famiglia');
        opp.Pricebook2Id = pricebookId;

        Account acc = [SELECT Id, Z_MacroCat__c, Z_Stato_Fatt__c, Z_IdCliente__c, Z_Partita_IVA__c, Z_Codice_Fiscale__c FROM Account Where Id =: opp.AccountId];

        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '10991860155';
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
        acc.Z_MacroCat__c = 'GG';
        acc.Z_Stato_Fatt__c=false;
        acc.Z_IdCliente__c='9999-000';
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        update acc;

        //opp.Cantiere_Nazione__c = 'IT';
        insert opp;

        Z_Listino__c listino = new Z_Listino__c();
        listino.Name='RR-Test';
        listino.Z_Listino__c=newprice.Id;//pricebookId;
        insert listino;*/
        Opportunity opp = [SELECT Id FROM Opportunity limit 1];
        Trattativa__c trat = [SELECT Id, Tipo_Trattativa__c, Fase__c FROM Trattativa__c limit 1];

        Z_Offerta__c off = new Z_Offerta__c();
        off.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
        off.Name = System.currentTimeMillis()+'-001';
        off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
        off.Z_Normativa__c='Test';
        off.Opportunity__c = opp.Id;
        insert off;



       /* List<RecordType> listRt = [SELECT Id FROM RecordType WHERE sObjectType='Trattativa__c'];

        //Creo la Trattativa
        Trattativa__c trat = new Trattativa__c()F;
        trat.Fase__c = '03';
        trat.Famiglia_Articolo__c='Articolo';
        trat.Tipo_Trattativa__c = '03';
        trat.Modalita_Recupero__c='MR04';
        trat.Canale__c='Sell In';
        trat.Descrizione__c='Test';
        trat.Cliente__c= acc.Id;
        trat.Motivo_Spesa__c='27';
        trat.Anno_Dal__c='2019';
        trat.Anno_Al__c='2020';
        trat.Mese_Al__c='11';
        trat.Mese_Dal__c='11';
        trat.RecordTypeId=listRt[0].Id;
        trat.GG_Punto_Vendita__c = acc.Id;
        trat.Sede_Invio_MO_NC__c = acc.Id;

        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        trat.Periodo_Dal__c = dtFrom;
        trat.Periodo_Al__c = dtTo;

        insert trat;*/

        Z_Gruppo_offerta__c gruppo = new Z_Gruppo_offerta__c();
        gruppo.Name = 'Test';
        gruppo.Z_Offerta__c=off.Id;
        gruppo.Z_QuadroMontatoCablato__c=false;
        gruppo.Z_Quantita__c=1;
        insert gruppo;

        Z_Gruppo_offerta__c gruppo2 = new Z_Gruppo_offerta__c();
        gruppo2.Name = 'Test2';
        gruppo2.Z_Offerta__c=off.Id;
        gruppo2.Z_QuadroMontatoCablato__c=true;
        gruppo2.Z_Quantita__c=1;
        insert gruppo2;

        /*
        Z_Gruppo_offerta__c gruppo2 = new Z_Gruppo_offerta__c();
        gruppo2.Name = 'Test2';
        gruppo2.Z_Offerta__c=off.Id;
        gruppo2.Z_Quantita__c=1;
        insert gruppo2;
        */


        Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Squadra').getRecordTypeId();

        //Creazione di un prodotto di tipo Macrofamiglia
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
        sottogruppo.FamigliaNegoziazione__c = gruppop.Id;
        //insert sottogruppo;

        //Creazione di un gruppo
        Product2 prodotto2 = new Product2();
        prodotto2.Name = 'SICUREZZA';
        prodotto2.IsActive = squadra.IsActive;
        prodotto2.ProductCode = 'CIV.-20-1';
        prodotto2.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
        prodotto2.Z_Macrofamiglia__c = macrofamiglia.id;
        prodotto2.Z_Squadra__c = squadra.id;
        //insert prodotto2;
        insert new List<Product2>{sottogruppo,prodotto2};

        //Creazione di un sottogruppo
        Product2 articolo2 = new Product2();
        articolo2.Name = 'My Sottogruppoe';
        articolo2.IsActive = gruppop.IsActive;
        articolo2.ProductCode = 'CIV.-20-1-1';
        articolo2.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
        articolo2.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo2.Z_Squadra__c = squadra.id;
        articolo2.Z_Gruppo__c = gruppop.id;
        articolo2.Z_MDN__c = trat.Tipo_Trattativa__c;
        articolo2.FamigliaNegoziazione__c = prodotto2.Id;
        //insert articolo2;

        //Creazione di un articolo
        Product2 articolo = new Product2();
        articolo.Name = 'My Articolo';
        articolo.ProductCode = '12345';
        articolo.IsActive = sottogruppo.IsActive;
        //articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO; //BICSWITCHON
        articolo.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo.Z_Gruppo__c = gruppop.id;
        articolo.Z_Squadra__c = squadra.id;
        articolo.Z_Sottogruppo__c = sottogruppo.id;
        articolo.Z_MDN__c = trat.Tipo_Trattativa__c;

        //insert articolo;

        //Creazione di un articolo
        Product2 articolocs = new Product2();
        articolocs.Name = 'My Articolos';
        articolocs.ProductCode = '78907';
        articolocs.IsActive = sottogruppo.IsActive;
        articolocs.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolocs.Z_Macrofamiglia__c = macrofamiglia.id;
        articolocs.Z_Gruppo__c = gruppop.id;
        articolocs.Z_Squadra__c = squadra.id;
        articolocs.Z_Sottogruppo__c = sottogruppo.id;
        articolocs.Z_MDN__c = trat.Tipo_Trattativa__c;

        //insert articolocs;
        insert new List<Product2>{articolo2,articolo,articolocs};
        utCS.IdQMC__c = articolocs.Id;
        update utCS;

        List<PricebookEntry> pblist = new List<PricebookEntry>();

        PricebookEntry pbeCS = new PricebookEntry();
        pbeCS.IsActive = articolocs.IsActive;
        pbeCS.Pricebook2Id = pricebookId;
        pbeCS.Product2Id = articolocs.Id;
        pbeCS.UnitPrice = 0;
        pblist.add(pbeCS);
        //BICSWITCHON
        /*PricebookEntry pbeStandard = new PricebookEntry();
        pbeStandard.IsActive = articolo.IsActive;
        pbeStandard.Pricebook2Id = pricebookId;
        pbeStandard.Product2Id =String.valueOf(articolo.Id).substring(0, 15);
        pbeStandard.UnitPrice = 0;
        pblist.add(pbeStandard);

        PricebookEntry pbeStandard1 = new PricebookEntry();
        pbeStandard1.IsActive = gruppop.IsActive;
        pbeStandard1.Pricebook2Id = pricebookId;
        pbeStandard1.Product2Id = String.valueOf(gruppop.Id).substring(0, 15);
        pbeStandard1.UnitPrice = 0;
        pblist.add(pbeStandard1);

        PricebookEntry pbeStandard2 = new PricebookEntry();
        pbeStandard2.IsActive = macrofamiglia.IsActive;
        pbeStandard2.Pricebook2Id = pricebookId;
        pbeStandard2.Product2Id = String.valueOf(macrofamiglia.Id).substring(0, 15);
        pbeStandard2.UnitPrice = 0;
        pblist.add(pbeStandard2);

        PricebookEntry pbeStandard3 = new PricebookEntry();
        pbeStandard3.IsActive = sottogruppo.IsActive;
        pbeStandard3.Pricebook2Id = pricebookId;
        pbeStandard3.Product2Id = String.valueOf(sottogruppo.Id).substring(0, 15);
        pbeStandard3.UnitPrice = 0;
        pblist.add(pbeStandard3);

        PricebookEntry pbeStandard4 = new PricebookEntry();
        pbeStandard4.IsActive = squadra.IsActive;
        pbeStandard4.Pricebook2Id = pricebookId;
        pbeStandard4.Product2Id = String.valueOf(squadra.Id).substring(0, 15);
        pbeStandard4.UnitPrice = 0;

        pblist.add(pbeStandard4);*/
        insert pblist;

        // Create a custom price book
        Pricebook2 customPB = new Pricebook2(Name='Custom Pricebook', isActive=true);
        insert customPB;

        // 2. Insert a price book entry with a custom price.
        List<PricebookEntry> customList = new List<PricebookEntry>();
        PricebookEntry customPrice = new PricebookEntry(
                Pricebook2Id = customPB.Id, Product2Id = articolo.Id,
                UnitPrice = 12000, IsActive = true);
        customList.add(customPrice);

        //BICSWITCHON
        /*PricebookEntry customPrices = new PricebookEntry(
                Pricebook2Id = customPB.Id, Product2Id = squadra.Id,
                UnitPrice = 12000, IsActive = true);
        customList.add(customPrices);
        PricebookEntry customPriceg = new PricebookEntry(
                Pricebook2Id = customPB.Id, Product2Id = gruppop.Id,
                UnitPrice = 12000, IsActive = true);
        customList.add(customPriceg);
        PricebookEntry customPricesot = new PricebookEntry(
                Pricebook2Id = customPB.Id, Product2Id = sottogruppo.Id,
                UnitPrice = 12000, IsActive = true);
        customList.add(customPricesot);
        PricebookEntry customPricemacro = new PricebookEntry(
                Pricebook2Id = customPB.Id, Product2Id = macrofamiglia.Id,
                UnitPrice = 12000, IsActive = true);
        customList.add(customPricemacro);
        PricebookEntry customPricecs = new PricebookEntry(
                Pricebook2Id = customPB.Id, Product2Id = articolocs.Id,
                UnitPrice = 12000, IsActive = true);
        customList.add(customPricecs);*/


        insert customList;

        Campaign camp = TestMethod_Data.createCampaign();
        camp.Name = 'myname 1';


        insert camp;
        /*
        SELECT Id, Product2Id, Product2.Z_ScontoGGMedio__c, Product2.Z_Sconto_listino_GG__c, Product2.Z_Squadra__c, Product2.Z_Squadra__r.ProductCode, Product2.Z_Macrofamiglia__c, Product2.Z_Macrofamiglia__r.ProductCode,Product2.ProductCode,Product2.Name FROM PricebookEntry WHERE Product2Id IN: productsId AND Pricebook2Id = :opty.Pricebook2Id
        */
        /*PricebookEntry pbentry = new PricebookEntry();
        pbentry.IsActive = gruppop.IsActive;
        pbentry.Pricebook2Id = newprice.Id;
        pbentry.Product2Id = gruppop.Id;
        pbentry.UnitPrice = 0;
        insert pbentry;*/
        List<Z_RigaOfferta__c> righeList = new List<Z_RigaOfferta__c>();
        Z_RigaOfferta__c riga = new Z_RigaOfferta__c();
        riga.Promozione__c = camp.id;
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
        riga.Z_PrezzoListinoFisso__c = 100;
        riga.Z_PrezzoUnitarioVariabile__c = 100;
        riga.Canvass__c	= false;
        riga.Importato__c	= false;
        riga.PrezzoMinimo__c	= false;
        riga.Prezzo_Netto__c	= false;
        riga.recuperaPL__c	= false;
        riga.Z_AumentoCostoNONBT__c	= 10.0;
        riga.Z_CostoManodoperaSTC__c	= 37.0;
        riga.Z_CostoManodopera__c	= 37.0;
        riga.Z_CostoUdM__c	= 0.0;
        riga.Z_Costo__c	= 0.63;
        riga.Z_ElaborazioneRisolutore__c	= false;
        riga.Z_ListinoGG_Fisso__c	= 8.0;
        riga.Z_ListinoGG_Var__c	= 0.0;
        riga.Z_Maggiorazione__c	= false;
        riga.Z_Marchio__c=	'LG';
        riga.Z_MargineMedioGG__c	= 0.0;
        riga.Z_NON_BT_LG__c	= 'No';
        riga.Z_NoPrezzoListinoGG__c	= false;
        riga.Z_NoPrezzoListino__c	= false;
        riga.Z_ProductFamily__c= 	'1';
        riga.Z_QMC_AumentoBT1__c= 	43.0;
        riga.Z_QMC_AumentoBT2__c= 	0.0;
        riga.Z_QMC_AumentoLG1__c= 	43.0;
        riga.Z_QMC_AumentoLG2__c= 	0.0;
        riga.Z_QMC_AumentoMontaggio1__c	= 43.0;
        riga.Z_QMC_AumentoMontaggio2__c= 	10.0;
        riga.Z_QMC_AumentoNONBT1__c= 	80.0;
        riga.Z_QMC_AumentoNONBT2__c= 	0.0;
        riga.Z_QMC_ScontoBT1__c= 	45.0;
        riga.Z_QMC_ScontoBT2__c=	0.0;
        riga.Z_QMC_ScontoBT3__c=	0.0;
        riga.Z_QMC_ScontoLG1__c=	35.0;
        riga.Z_QMC_ScontoLG2__c=	0.0;
        riga.Z_QMC_ScontoLG3__c=	0.0;
        riga.Z_QtaMinAcq__c	= 1;
        riga.Z_ScontoBase__c=	40.0;
        riga.Z_ScontoMedioGG__c=	51.0;
        riga.Z_Sconto__c=	58.82;
        riga.Z_TempoMontaggio__c	=0.0;
        righeList.add(riga);

        Z_rigaOfferta__c rigaa = new Z_rigaOfferta__c();
        rigaa.Promozione__c = camp.id;
        rigaa.Z_GruppOfferta__c = gruppo.Id;
        rigaa.Z_Offerta__c=off.Id;
        rigaa.Z_Prodotto__c=articolo2.Id;
        rigaa.Z_NON_BT_LG__c='No';
        rigaa.Z_Quantity__c=2;
        rigaa.Z_PrezzoCommerciale__c=10;
        rigaa.Z_PrezzoVendita__c=10;
        rigaa.Z_MargineMedioGG__c=0.3;
        rigaa.Z_QtaMinAcq__c=1;
        rigaa.Z_ScontoCommerciale__c=0.3;
        rigaa.Z_NonFornibile__c=true;
        rigaa.Z_DimA__c=1;
        rigaa.Z_DimB__c=1;
        rigaa.Z_DimC__c=1;
        rigaa.Z_DimU__c=1;
        rigaa.Z_PrezzoListinoFisso__c = 100;
        rigaa.Z_PrezzoUnitarioVariabile__c = 100;
        rigaa.Canvass__c	= false;
        rigaa.Importato__c	= false;
        rigaa.PrezzoMinimo__c	= false;
        rigaa.Prezzo_Netto__c	= false;
        rigaa.recuperaPL__c	= false;
        rigaa.Z_AumentoCostoNONBT__c	= 10.0;
        rigaa.Z_CostoManodoperaSTC__c	= 37.0;
        rigaa.Z_CostoManodopera__c	= 37.0;
        rigaa.Z_CostoUdM__c	= 0.0;
        rigaa.Z_Costo__c	= 0.63;
        rigaa.Z_ElaborazioneRisolutore__c	= false;
        rigaa.Z_ListinoGG_Fisso__c	= 8.0;
        rigaa.Z_ListinoGG_Var__c	= 0.0;
        rigaa.Z_Maggiorazione__c	= false;
        rigaa.Z_Marchio__c=	'LG';
        rigaa.Z_MargineMedioGG__c	= 0.0;
        rigaa.Z_NON_BT_LG__c	= 'No';
        rigaa.Z_NoPrezzoListinoGG__c	= false;
        rigaa.Z_NoPrezzoListino__c	= false;
        rigaa.Z_ProductFamily__c= 	'1';
        rigaa.Z_QMC_AumentoBT1__c= 	43.0;
        rigaa.Z_QMC_AumentoBT2__c= 	0.0;
        rigaa.Z_QMC_AumentoLG1__c= 	43.0;
        rigaa.Z_QMC_AumentoLG2__c= 	0.0;
        rigaa.Z_QMC_AumentoMontaggio1__c	= 43.0;
        rigaa.Z_QMC_AumentoMontaggio2__c= 	10.0;
        rigaa.Z_QMC_AumentoNONBT1__c= 	80.0;
        rigaa.Z_QMC_AumentoNONBT2__c= 	0.0;
        rigaa.Z_QMC_ScontoBT1__c= 	45.0;
        rigaa.Z_QMC_ScontoBT2__c=	0.0;
        rigaa.Z_QMC_ScontoBT3__c=	0.0;
        rigaa.Z_QMC_ScontoLG1__c=	35.0;
        rigaa.Z_QMC_ScontoLG2__c=	0.0;
        rigaa.Z_QMC_ScontoLG3__c=	0.0;
        rigaa.Z_QtaMinAcq__c	= 1;
        rigaa.Z_ScontoBase__c=	40.0;
        rigaa.Z_ScontoMedioGG__c=	51.0;
        rigaa.Z_Sconto__c=	58.82;
        rigaa.Z_TempoMontaggio__c	=0.0;
        righeList.add(rigaa);

        Z_RigaOfferta__c riga1 = new Z_RigaOfferta__c();
        riga1.Promozione__c = camp.id;
        riga1.Z_GruppOfferta__c = gruppo.Id;
        riga1.Z_Offerta__c=off.Id;
        riga1.Z_Prodotto__c=articolo.Id;
        riga1.Z_NON_BT_LG__c='No';
        riga1.Z_Quantity__c=2;
        riga1.Z_PrezzoCommerciale__c=10;
        riga1.Z_PrezzoVendita__c=10;
        riga1.Z_MargineMedioGG__c=0.3;
        riga1.Z_QtaMinAcq__c=1;
        riga1.Z_ScontoCommerciale__c=0.3;
        riga1.Z_NonFornibile__c=true;
        riga1.Z_DimA__c=1;
        riga1.Z_DimB__c=1;
        riga1.Z_DimC__c=1;
        riga1.Z_DimU__c=1;
        riga1.Z_PrezzoListinoFisso__c = 100;
        riga1.Z_PrezzoUnitarioVariabile__c = 100;
        riga1.Canvass__c	= false;
        riga1.Importato__c	= false;
        riga1.PrezzoMinimo__c	= false;
        riga1.Prezzo_Netto__c	= false;
        riga1.recuperaPL__c	= false;
        riga1.Z_AumentoCostoNONBT__c	= 10.0;
        riga1.Z_CostoManodoperaSTC__c	= 37.0;
        riga1.Z_CostoManodopera__c	= 37.0;
        riga1.Z_CostoUdM__c	= 0.0;
        riga1.Z_Costo__c	= 0.63;
        riga1.Z_ElaborazioneRisolutore__c	= false;
        riga1.Z_ListinoGG_Fisso__c	= 8.0;
        riga1.Z_ListinoGG_Var__c	= 0.0;
        riga1.Z_Maggiorazione__c	= false;
        riga1.Z_Marchio__c=	'LG';
        riga1.Z_MargineMedioGG__c	= 0.0;
        riga1.Z_NON_BT_LG__c	= 'No';
        riga1.Z_NoPrezzoListinoGG__c	= false;
        riga1.Z_NoPrezzoListino__c	= false;
        riga1.Z_ProductFamily__c= 	'1';
        riga1.Z_QMC_AumentoBT1__c= 	43.0;
        riga1.Z_QMC_AumentoBT2__c= 	0.0;
        riga1.Z_QMC_AumentoLG1__c= 	43.0;
        riga1.Z_QMC_AumentoLG2__c= 	0.0;
        riga1.Z_QMC_AumentoMontaggio1__c	= 43.0;
        riga1.Z_QMC_AumentoMontaggio2__c= 	10.0;
        riga1.Z_QMC_AumentoNONBT1__c= 	80.0;
        riga1.Z_QMC_AumentoNONBT2__c= 	0.0;
        riga1.Z_QMC_ScontoBT1__c= 	45.0;
        riga1.Z_QMC_ScontoBT2__c=	0.0;
        riga1.Z_QMC_ScontoBT3__c=	0.0;
        riga1.Z_QMC_ScontoLG1__c=	35.0;
        riga1.Z_QMC_ScontoLG2__c=	0.0;
        riga1.Z_QMC_ScontoLG3__c=	0.0;
        riga1.Z_QtaMinAcq__c	= 1;
        riga1.Z_ScontoBase__c=	40.0;
        riga1.Z_ScontoMedioGG__c=	51.0;
        riga1.Z_Sconto__c=	58.82;
        riga1.Z_TempoMontaggio__c	=0.0;
        righeList.add(riga1);

        Z_RigaOfferta__c riga2 = new Z_RigaOfferta__c();
        riga2.Promozione__c = camp.id;
        riga2.Z_GruppOfferta__c = gruppo.Id;
        riga2.Z_Offerta__c=off.Id;
        riga2.Z_Prodotto__c=articolo.Id;
        riga2.Z_NON_BT_LG__c='No';
        riga2.Z_Quantity__c=2;
        riga2.Z_PrezzoCommerciale__c=10;
        riga2.Z_PrezzoVendita__c=10;
        riga2.Z_MargineMedioGG__c=0.3;
        riga2.Z_QtaMinAcq__c=1;
        riga2.Z_ScontoCommerciale__c=0.3;
        riga2.Z_NonFornibile__c=true;
        riga2.Z_DimA__c=1;
        riga2.Z_DimB__c=1;
        riga2.Z_DimC__c=1;
        riga2.Z_DimU__c=1;
        riga2.Z_PrezzoListinoFisso__c = 100;
        riga2.Z_PrezzoUnitarioVariabile__c = 100;
        riga2.Canvass__c	= false;
        riga2.Importato__c	= false;
        riga2.PrezzoMinimo__c	= false;
        riga2.Prezzo_Netto__c	= true;
        riga2.recuperaPL__c	= false;
        riga2.Z_AumentoCostoNONBT__c	= 10.0;
        riga2.Z_CostoManodoperaSTC__c	= 37.0;
        riga2.Z_CostoManodopera__c	= 37.0;
        riga2.Z_CostoUdM__c	= 0.0;
        riga2.Z_Costo__c	= 0.63;
        riga2.Z_ElaborazioneRisolutore__c	= false;
        riga2.Z_ListinoGG_Fisso__c	= 8.0;
        riga2.Z_ListinoGG_Var__c	= 0.0;
        riga2.Z_Maggiorazione__c	= false;
        riga2.Z_Marchio__c=	'LG';
        riga2.Z_MargineMedioGG__c	= 0.0;
        riga2.Z_NON_BT_LG__c	= 'No';
        riga2.Z_NoPrezzoListinoGG__c	= false;
        riga2.Z_NoPrezzoListino__c	= false;
        riga2.Z_ProductFamily__c= 	'1';
        riga2.Z_QMC_AumentoBT1__c= 	43.0;
        riga2.Z_QMC_AumentoBT2__c= 	0.0;
        riga2.Z_QMC_AumentoLG1__c= 	43.0;
        riga2.Z_QMC_AumentoLG2__c= 	0.0;
        riga2.Z_QMC_AumentoMontaggio1__c	= 43.0;
        riga2.Z_QMC_AumentoMontaggio2__c= 	10.0;
        riga2.Z_QMC_AumentoNONBT1__c= 	80.0;
        riga2.Z_QMC_AumentoNONBT2__c= 	0.0;
        riga2.Z_QMC_ScontoBT1__c= 	45.0;
        riga2.Z_QMC_ScontoBT2__c=	0.0;
        riga2.Z_QMC_ScontoBT3__c=	0.0;
        riga2.Z_QMC_ScontoLG1__c=	35.0;
        riga2.Z_QMC_ScontoLG2__c=	0.0;
        riga2.Z_QMC_ScontoLG3__c=	0.0;
        riga2.Z_QtaMinAcq__c	= 1;
        riga2.Z_ScontoBase__c=	40.0;
        riga2.Z_ScontoMedioGG__c=	51.0;
        riga2.Z_Sconto__c=	58.82;
        riga2.Z_TempoMontaggio__c	=0.0;
        righeList.add(riga2);

        Z_RigaOfferta__c riga3 = new Z_RigaOfferta__c();
        riga3.Promozione__c = camp.id;
        riga3.Z_GruppOfferta__c = gruppo2.Id;
        riga3.Z_Offerta__c=off.Id;
        riga3.Z_Prodotto__c=articolo.Id;
        riga3.Z_NON_BT_LG__c='No';
        riga3.Z_Quantity__c=2;
        riga3.Z_PrezzoCommerciale__c=10;
        riga3.Z_PrezzoVendita__c=10;
        riga3.Z_MargineMedioGG__c=0.3;
        riga3.Z_QtaMinAcq__c=1;
        riga3.Z_ScontoCommerciale__c=0.3;
        riga3.Z_NonFornibile__c=true;
        riga3.Z_DimA__c=1;
        riga3.Z_DimB__c=1;
        riga3.Z_DimC__c=1;
        riga3.Z_DimU__c=1;
        riga3.Z_PrezzoListinoFisso__c = 100;
        riga3.Z_PrezzoUnitarioVariabile__c = 100;
        riga3.Canvass__c	= false;
        riga3.Importato__c	= false;
        riga3.PrezzoMinimo__c	= false;
        riga3.Prezzo_Netto__c	= false;
        riga3.recuperaPL__c	= false;
        riga3.Z_AumentoCostoNONBT__c	= 10.0;
        riga3.Z_CostoManodoperaSTC__c	= 37.0;
        riga3.Z_CostoManodopera__c	= 37.0;
        riga3.Z_CostoUdM__c	= 0.0;
        riga3.Z_Costo__c	= 0.63;
        riga3.Z_ElaborazioneRisolutore__c	= false;
        riga3.Z_ListinoGG_Fisso__c	= 8.0;
        riga3.Z_ListinoGG_Var__c	= 0.0;
        riga3.Z_Maggiorazione__c	= false;
        riga3.Z_Marchio__c=	'LG';
        riga3.Z_MargineMedioGG__c	= 0.0;
        riga3.Z_NON_BT_LG__c	= 'No';
        riga3.Z_NoPrezzoListinoGG__c	= false;
        riga3.Z_NoPrezzoListino__c	= false;
        riga3.Z_ProductFamily__c= 	'1';
        riga3.Z_QMC_AumentoBT1__c= 	43.0;
        riga3.Z_QMC_AumentoBT2__c= 	0.0;
        riga3.Z_QMC_AumentoLG1__c= 	43.0;
        riga3.Z_QMC_AumentoLG2__c= 	0.0;
        riga3.Z_QMC_AumentoMontaggio1__c	= 43.0;
        riga3.Z_QMC_AumentoMontaggio2__c= 	10.0;
        riga3.Z_QMC_AumentoNONBT1__c= 	80.0;
        riga3.Z_QMC_AumentoNONBT2__c= 	0.0;
        riga3.Z_QMC_ScontoBT1__c= 	45.0;
        riga3.Z_QMC_ScontoBT2__c=	0.0;
        riga3.Z_QMC_ScontoBT3__c=	0.0;
        riga3.Z_QMC_ScontoLG1__c=	35.0;
        riga3.Z_QMC_ScontoLG2__c=	0.0;
        riga3.Z_QMC_ScontoLG3__c=	0.0;
        riga3.Z_QtaMinAcq__c	= 1;
        riga3.Z_ScontoBase__c=	40.0;
        riga3.Z_ScontoMedioGG__c=	51.0;
        riga3.Z_Sconto__c=	58.82;
        riga3.Z_TempoMontaggio__c	=0.0;
        righeList.add(riga3);

        insert righeList;

        //29/11/2016:ABorsani:bypassa controllo embargo nazione
        //Test_RichiestaPrev.prepareNation();

        User us = TestMethod_Data.createUser();
        us.ProfileId = UserInfo.getProfileId();

        system.runAs(us){

            //Creazione custom setting Richiesta Preventivo
            TestMethod_Data.createRichPrevCustomSetting();
        }

        List<Z_Gruppo_offerta__c> listGrp 	= new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOff	= [SELECT Prezzo_Netto__c, Z_PrezzoListino__c, Z_TotaleListino__c, Z_TotaleVendita__c, Id, Name, Z_GruppOfferta__r.Z_QuadroMontatoCablato__c, Canvass__c, Z_CodiceProdotto__c, Z_Offerta__r.Name,  Z_Offerta__r.NegoziatoAdArticoli__c, Z_Offerta__r.Z_Prezzo_Minimo__c, Z_Prodotto__r.Name, Z_Prodotto__c, Z_Offerta__c, Promozione__c, Z_Quantity__c, FamigliaNegoziazioneSottogruppo__c, Promozione__r.Prezzo_Netto__c, Promozione__r.Prezzo_Netto_GG__c, Promozione__r.Extra_Promo__c, MacroFamigliaName__c, Z_Offerta__r.Opportunity__r.Area__c, PrezzoPromo__c, Z_PrezzoVendita__c, Z_ListinoGG__c, /*Z_GruppOfferta__r.Z_QDR__c,*/ GeneratedOliType__c/*, Z_Offerta__r.Opportunity__r.Vendita_Diretta__c BICSWITCHON aggiungere HW*/,Z_Offerta__r.Opportunity__r.Abilitazione_Canale__c FROM Z_RigaOfferta__c  WHERE id in  :righeList];


        List<Z_Offerta__c> offList =[SELECT Name, Z_NomeUnivoco__c, Z_Preventivista__c, NegoziatoAdArticoli__c, Z_Preventivista__r.Name, Z_Stato__c, Sincronizzato__c, OliCreationInProgress__c, (SELECT id from Righe_offerta__r) FROM Z_Offerta__c where id = :off.Id];


        List<ConfigurationObject__c> configurazioniList = new List<ConfigurationObject__c>();


        ConfigurationObject__c confObject4 = new ConfigurationObject__c();
        confObject4.Macrofamiglia__c= 'CIV.';
        confObject4.Area__c = 'M1';
        confObject4.ScontoBase__c =  10;
        confObject4.ScontoMedioGG__c =  10;


        configurazioniList.add(confObject4);

        insert configurazioniList;



        Opportunity opty = [SELECT Id, OliCreationInProgress__c, Account.Z_IDCliente__c, Abilitazione_Canale__c, /*Vendita_Diretta__c, BICSWITCHON aggiungere HW*/ Area__c, Pricebook2Id FROM Opportunity WHERE Id = :opp.Id LIMIT 1];

        BS_UnisciPreventivi.initialOliList(opty.Id);
        BS_UnisciPreventivi.retrieveReportLink();
        List<Z_Offerta__c> preventiviList = BS_UnisciPreventivi.preventiviList(opty.Id);
        List<Z_RigaOfferta__c> verifyCanvass = BS_UnisciPreventivi.verifyCanvass(preventiviList);

        // verifyCanvass

        List<Integer> countOLI = BS_UnisciPreventivi.countOLI(preventiviList);

        List<OpportunityLineItem> oliList = BS_UnisciPreventivi.oliCreationCore(preventiviList, verifyCanvass, false, opty.Id,false);

        //BICSWITCHON
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Z_Codice_Cliente_Bic_Esic__c';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;
        Account acc = [SELECT id FROM Account LIMIT 1];
     Test.startTest();
        Z_Codice_Cliente_Bic_Esic__c listBicEsic = new Z_Codice_Cliente_Bic_Esic__c();
        listBicEsic.Id_Account__c = acc.Id;
        listBicEsic.Z_Codice_Cliente_Bic__c = '111111-001';
        listBicEsic.Z_Codice_Cliente_Esic__c = '1111-001';
        listBicEsic.Z_Flag_Obsoleto_Esic__c = false;
        listBicEsic.Z_Canale__c	 = 'HW';
        listBicEsic.Z_Sigla__c = 'HVD';
        insert listBicEsic;

        opty = [SELECT Id,Name,Codice_Opportunita__c, OliCreationInProgress__c, Account.Z_IDCliente__c, Abilitazione_Canale__c,Regione__c,CondizioneFissaCampagna__c, /*Vendita_Diretta__c, BICSWITCHON aggiungere HW*/ Area__c, Pricebook2Id,RecordTypeName__c,RecordTypeDevName__c FROM Opportunity WHERE Id = :opp.Id LIMIT 1];

        oliList[0].Canale_di_Vendita__c='HW';
        List<BS_UnisciPreventivi.OliWrapper> calculateOli = BS_UnisciPreventivi.calculateOli(oliList, opty, JSON.serialize(oliList) );

        BS_UnisciPreventivi.saveOliList(preventiviList, oliList, opty.Id, true);

        BS_UnisciPreventivi.saveOliList(preventiviList, oliList, opty.Id, true);
        /*opty.Vendita_Diretta__c = true;BICSWITCHON aggiungere HW*/

        Set<Id> oliListset = new set<id>();
        for(Opportunitylineitem olis: oliList){
            oliListset.add(olis.Id);
        }

        List<OpportunityLineItem> oliListQ = [SELECT Id,validHW__c, Product2Id, Product2.Name, Quantity, Promozione__c, Promozione__r.Name, PrezzoNetto__c, UnitPrice, PrezzoPreventivista__c, PrezzoMinimo__c, ScontoPromo__c, ScontoBase__c, ScontoFinale__c, NettoIQ__c, ScontoExtra__c, Recupero__c, ListinoGG__c, PrezzoPromozione__c, CostoGGAnagraficaPromo__c, CreatoDaWizard__c, MargineGG__c, Canvass__c, validVD__c,/* Opportunity.Vendita_Diretta__c, BICSWITCHON aggiungere HW*/OpportunityId,Opportunity.Abilitazione_Canale__c, OliType__c, TotaleTrasformazione__c,  PricebookEntryId, Product2.RecordType.Name, ScontoVD1__c FROM OpportunityLineItem WHERE ID in :oliListset];



        //BS_UnisciPreventivi.upsertOli(oliListQ, opty);

        BS_UnisciPreventivi.popolaScontoBase(articolo,opty);


        //bicswitchon

        /*BS_UnisciPreventivi.calculateOli(oliListQ, opty);*/



        OpportunityLineItem opply = new OpportunityLineItem();
        opply.OliType__c = 'NoPrezzoNetto';
        opply.OpportunityId = opty.Id;
        opply.Product2Id = articolo.id;
        opply.CreatoDaWizard__c = true;
        opply.Quantity = 1;
        opply.UnitPrice = 0;
        opply.ListinoGG__c = 0;
        opply.PrezzoMinimo__c = false;
        opply.PricebookEntryId = pbeCS.Id;
        opply.PrezzoPreventivista__c = 0;
        opply.ScontoPromo__c = 0;
        opply.FasciaGG__c = 10;
        opply.ScontoMedioGG__c = 10;
        opply.OliByPrev__c = preventiviList[0].Id+'-';
        /*insert opply;*/

        OpportunityLineItem opply1 = new OpportunityLineItem();
        opply1.OliType__c = 'NoPrezzoNetto';
        opply1.OpportunityId = opty.Id;
        opply1.Product2Id = articolo.id;
        opply1.CreatoDaWizard__c = true;
        opply1.Quantity = 1;
        opply1.UnitPrice = 0;
        opply1.ListinoGG__c = 0;
        opply1.PrezzoMinimo__c = false;
        opply1.PricebookEntryId = pbeCS.Id;
        opply1.PrezzoPreventivista__c = 0;
        opply1.ScontoPromo__c = 0;
        opply1.FasciaGG__c = 10;
        opply1.ScontoMedioGG__c = 10;
        opply1.OliByPrev__c = preventiviList[0].Id+'-';
        /*insert opply1;*/
        insert new List<OpportunityLineItem>{opply,opply1};
        BS_UnisciPreventivi.deleteOli(opply1.Id);


        BS_UnisciPreventivi.verifyCanvass(offList);
        //BS_UnisciPreventivi.oliCreation(offList, listRigaOff, false, opp.Id);


        List<OpportunityLineItem> oliList2 = BS_UnisciPreventivi.oliCreation(preventiviList, verifyCanvass, true, opty.Id,false);

//        List<OpportunityLineItem> oliListTest = BS_UnisciPreventivi.oliCreation(preventiviList, verifyCanvass, false, opty.Id,false);//BICSWITCHON

        //BS_UnisciPreventivi.ricalcolaScontiVd(oliListQ, prodIdSquadraProductCode,opty);
        //List<OpportunityLineItem> oliList3 = BS_UnisciPreventivi.oliCreation(preventiviList, verifyCanvass, false, opty.Id);
        //
        //BS_UnisciPreventivi.calculateOli
        Test.stopTest();
        BS_UnisciPreventivi.saveOliList(preventiviList,oliList2,  opty.Id, false);
        //BS_UnisciPreventivi.returnRows(opty.Id);
        //BS_UnisciPreventivi.miniFakeMeth();





    }

    static testMethod void BS_UnisciPreventiviMethod2(){

        Utility__c utCS = Utility__c.getInstance();
        utCS.NegoziazioneReportLink__c = 'testName';

        Id pricebookId = Test.getStandardPricebookId();

        /*Pricebook2 newprice = new Pricebook2();
        newprice.Name = Cost.LISTINO_RR+'%';
        newprice.IsActive = true;
        insert newprice;

        Opportunity opp = TestMethod_Data.createOptyNew2('Qualifica', 'Sell out', 'Famiglia');
        opp.Pricebook2Id = pricebookId;

        Account acc = [SELECT Id, Z_MacroCat__c, Z_Stato_Fatt__c, Z_IdCliente__c, Z_Partita_IVA__c, Z_Codice_Fiscale__c FROM Account Where Id =: opp.AccountId];

        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '10991860155';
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
        acc.Z_MacroCat__c = 'GG';
        acc.Z_Stato_Fatt__c=false;
        acc.Z_IdCliente__c='9999-000';
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        update acc;

        //opp.Cantiere_Nazione__c = 'IT';
        insert opp;

        Z_Listino__c listino = new Z_Listino__c();
        listino.Name='RR-Test';
        listino.Z_Listino__c=newprice.Id;//pricebookId;
        insert listino;*/
        Opportunity opp = [SELECT Id,QtaKitTemplateTO__c FROM Opportunity limit 1];
        Trattativa__c trat = [SELECT Id, Tipo_Trattativa__c FROM Trattativa__c limit 1];

        Z_Offerta__c off = new Z_Offerta__c();
        off.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
        off.Name = System.currentTimeMillis()+'-001';
        off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
        off.Z_Normativa__c='Test';
        off.Opportunity__c = opp.Id;
        off.NegoziatoAdArticoli__c = true;
        insert off;



        /*List<RecordType> listRt = [SELECT Id FROM RecordType WHERE sObjectType='Trattativa__c'];

        //Creo la Trattativa
        Trattativa__c trat = new Trattativa__c();
        trat.Fase__c = '03';
        trat.Famiglia_Articolo__c='Articolo';
        trat.Tipo_Trattativa__c = '03';
        trat.Modalita_Recupero__c='MR04';
        trat.Canale__c='Sell In';
        trat.Descrizione__c='Test';
        trat.Cliente__c= acc.Id;
        trat.Motivo_Spesa__c='27';
        trat.Anno_Dal__c='2019';
        trat.Anno_Al__c='2020';
        trat.Mese_Al__c='11';
        trat.Mese_Dal__c='11';
        trat.RecordTypeId=listRt[0].Id;
        trat.GG_Punto_Vendita__c = acc.Id;
        trat.Sede_Invio_MO_NC__c = acc.Id;


        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        trat.Periodo_Dal__c = dtFrom;
        trat.Periodo_Al__c = dtTo;


        insert trat;*/

        Z_Gruppo_offerta__c gruppo = new Z_Gruppo_offerta__c();
        gruppo.Name = 'Test';
        gruppo.Z_Offerta__c=off.Id;
        gruppo.Z_QuadroMontatoCablato__c=false;
        gruppo.Z_Quantita__c=1;
        insert gruppo;

        Z_Gruppo_offerta__c gruppo2 = new Z_Gruppo_offerta__c();
        gruppo2.Name = 'Test2';
        gruppo2.Z_Offerta__c=off.Id;
        gruppo2.Z_QuadroMontatoCablato__c=true;
        gruppo2.Z_Quantita__c=1;
        insert gruppo2;




        Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Squadra').getRecordTypeId();

        //Creazione di un prodotto di tipo Macrofamiglia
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
        sottogruppo.FamigliaNegoziazione__c = gruppop.Id;
        insert sottogruppo;



        //Creazione di un gruppo
        Product2 prodotto2 = new Product2();
        prodotto2.Name = 'SICUREZZA';
        prodotto2.IsActive = squadra.IsActive;
        prodotto2.ProductCode = 'CIV.-20-1';
        prodotto2.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
        prodotto2.Z_Macrofamiglia__c = macrofamiglia.id;
        prodotto2.Z_Squadra__c = squadra.id;
        insert prodotto2;

        //Creazione di un sottogruppo
        Product2 articolo2 = new Product2();
        articolo2.Name = 'My Sottogruppoe';
        articolo2.IsActive = gruppop.IsActive;
        articolo2.ProductCode = 'CIV.-20-1-1';
        articolo2.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
        articolo2.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo2.Z_Squadra__c = squadra.id;
        articolo2.Z_Gruppo__c = gruppop.id;
        articolo2.Z_MDN__c = trat.Tipo_Trattativa__c;
        articolo2.FamigliaNegoziazione__c = prodotto2.Id;
        insert articolo2;

        //Creazione di un articolo
        Product2 articolo = new Product2();
        articolo.Name = 'Laptop X200';
        articolo.ProductCode = '12345';
        articolo.IsActive = sottogruppo.IsActive;
        /*articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;*///BICSWITCHON
        articolo.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo.Z_Gruppo__c = gruppop.id;
        articolo.Z_Squadra__c = squadra.id;
        articolo.Z_Sottogruppo__c = sottogruppo.id;
        articolo.Z_MDN__c = trat.Tipo_Trattativa__c;
        articolo.Family = 'Hardware';
        insert articolo;

        //Creazione di un articolo
        Product2 articolocs = new Product2();
        articolocs.Name = 'My Articolos';
        articolocs.ProductCode = '78907';
        articolocs.IsActive = sottogruppo.IsActive;
        articolocs.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolocs.Z_Macrofamiglia__c = macrofamiglia.id;
        articolocs.Z_Gruppo__c = gruppop.id;
        articolocs.Z_Squadra__c = squadra.id;
        articolocs.Z_Sottogruppo__c = sottogruppo.id;
        articolocs.Z_MDN__c = trat.Tipo_Trattativa__c;

        insert articolocs;

        utCS.IdQMC__c = articolocs.Id;
        update utCS;

        List<PricebookEntry> pblist = new List<PricebookEntry>();

        PricebookEntry pbeCS = new PricebookEntry();
        pbeCS.IsActive = articolocs.IsActive;
        pbeCS.Pricebook2Id = pricebookId;
        pbeCS.Product2Id = articolocs.Id;
        pbeCS.UnitPrice = 0;
        pblist.add(pbeCS);

        //BICSWITCHON
/*
        PricebookEntry pbeStandard = new PricebookEntry();
        pbeStandard.IsActive = articolo.IsActive;
        pbeStandard.Pricebook2Id = pricebookId;
        pbeStandard.Product2Id =String.valueOf(articolo.Id).substring(0, 15);
        pbeStandard.UnitPrice = 0;
        pblist.add(pbeStandard);

        PricebookEntry pbeStandard1 = new PricebookEntry();
        pbeStandard1.IsActive = gruppop.IsActive;
        pbeStandard1.Pricebook2Id = pricebookId;
        pbeStandard1.Product2Id = String.valueOf(gruppop.Id).substring(0, 15);
        pbeStandard1.UnitPrice = 0;
        pblist.add(pbeStandard1);

        PricebookEntry pbeStandard2 = new PricebookEntry();
        pbeStandard2.IsActive = macrofamiglia.IsActive;
        pbeStandard2.Pricebook2Id = pricebookId;
        pbeStandard2.Product2Id = String.valueOf(macrofamiglia.Id).substring(0, 15);
        pbeStandard2.UnitPrice = 0;
        pblist.add(pbeStandard2);

        PricebookEntry pbeStandard3 = new PricebookEntry();
        pbeStandard3.IsActive = sottogruppo.IsActive;
        pbeStandard3.Pricebook2Id = pricebookId;
        pbeStandard3.Product2Id = String.valueOf(sottogruppo.Id).substring(0, 15);
        pbeStandard3.UnitPrice = 0;
        pblist.add(pbeStandard3);

        PricebookEntry pbeStandard4 = new PricebookEntry();
        pbeStandard4.IsActive = squadra.IsActive;
        pbeStandard4.Pricebook2Id = pricebookId;
        pbeStandard4.Product2Id = String.valueOf(squadra.Id).substring(0, 15);
        pbeStandard4.UnitPrice = 0;

        pblist.add(pbeStandard4);*/
        insert pblist;

        // Create a custom price book
        Pricebook2 customPB = new Pricebook2(Name='GG-3101', isActive=true);
        insert customPB;

        // 2. Insert a price book entry with a custom price.
        List<PricebookEntry> customList = new List<PricebookEntry>();
        PricebookEntry customPrice = new PricebookEntry(
                Pricebook2Id = customPB.Id, Product2Id = articolo.Id,
                UnitPrice = 12000, IsActive = true);
        insert customPrice;
        /*customList.add(customPrice);*/

        //BICSWITCHON
        /*PricebookEntry customPrices = new PricebookEntry(
                Pricebook2Id = customPB.Id, Product2Id = squadra.Id,
                UnitPrice = 12000, IsActive = true);
        customList.add(customPrices);
        PricebookEntry customPriceg = new PricebookEntry(
                Pricebook2Id = customPB.Id, Product2Id = gruppop.Id,
                UnitPrice = 12000, IsActive = true);
        customList.add(customPriceg);
        PricebookEntry customPricesot = new PricebookEntry(
                Pricebook2Id = customPB.Id, Product2Id = sottogruppo.Id,
                UnitPrice = 12000, IsActive = true);
        customList.add(customPricesot);
        PricebookEntry customPricemacro = new PricebookEntry(
                Pricebook2Id = customPB.Id, Product2Id = macrofamiglia.Id,
                UnitPrice = 12000, IsActive = true);
        customList.add(customPricemacro);
        PricebookEntry customPricecs = new PricebookEntry(
                Pricebook2Id = customPB.Id, Product2Id = articolocs.Id,
                UnitPrice = 12000, IsActive = true);
        customList.add(customPricecs);*/
/*

        insert customList;*/

        Campaign camp = TestMethod_Data.createCampaign();
        camp.Name = 'myname 1';


        insert camp;

        List<Z_RigaOfferta__c> righeList = new List<Z_RigaOfferta__c>();
        Z_RigaOfferta__c riga = new Z_RigaOfferta__c();
        riga.Promozione__c = camp.id;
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
        riga.Z_PrezzoListinoFisso__c = 100;
        riga.Z_PrezzoUnitarioVariabile__c = 100;
        riga.Canvass__c	= false;
        riga.Importato__c	= false;
        riga.PrezzoMinimo__c	= false;
        riga.Prezzo_Netto__c	= false;
        riga.recuperaPL__c	= false;
        riga.Z_AumentoCostoNONBT__c	= 10.0;
        riga.Z_CostoManodoperaSTC__c	= 37.0;
        riga.Z_CostoManodopera__c	= 37.0;
        riga.Z_CostoUdM__c	= 0.0;
        riga.Z_Costo__c	= 0.63;
        riga.Z_ElaborazioneRisolutore__c	= false;
        riga.Z_ListinoGG_Fisso__c	= 8.0;
        riga.Z_ListinoGG_Var__c	= 0.0;
        riga.Z_Maggiorazione__c	= false;
        riga.Z_Marchio__c=	'LG';
        riga.Z_MargineMedioGG__c	= 0.0;
        riga.Z_NON_BT_LG__c	= 'No';
        riga.Z_NoPrezzoListinoGG__c	= false;
        riga.Z_NoPrezzoListino__c	= false;
        riga.Z_ProductFamily__c= 	'1';
        riga.Z_QMC_AumentoBT1__c= 	43.0;
        riga.Z_QMC_AumentoBT2__c= 	0.0;
        riga.Z_QMC_AumentoLG1__c= 	43.0;
        riga.Z_QMC_AumentoLG2__c= 	0.0;
        riga.Z_QMC_AumentoMontaggio1__c	= 43.0;
        riga.Z_QMC_AumentoMontaggio2__c= 	10.0;
        riga.Z_QMC_AumentoNONBT1__c= 	80.0;
        riga.Z_QMC_AumentoNONBT2__c= 	0.0;
        riga.Z_QMC_ScontoBT1__c= 	45.0;
        riga.Z_QMC_ScontoBT2__c=	0.0;
        riga.Z_QMC_ScontoBT3__c=	0.0;
        riga.Z_QMC_ScontoLG1__c=	35.0;
        riga.Z_QMC_ScontoLG2__c=	0.0;
        riga.Z_QMC_ScontoLG3__c=	0.0;
        riga.Z_QtaMinAcq__c	= 1;
        riga.Z_ScontoBase__c=	40.0;
        riga.Z_ScontoMedioGG__c=	51.0;
        riga.Z_Sconto__c=	58.82;
        riga.Z_TempoMontaggio__c	=0.0;
        righeList.add(riga);

        Z_rigaOfferta__c rigaa = new Z_rigaOfferta__c();
        rigaa.Promozione__c = camp.id;
        rigaa.Z_GruppOfferta__c = gruppo.Id;
        rigaa.Z_Offerta__c=off.Id;
        rigaa.Z_Prodotto__c=articolo2.Id;
        rigaa.Z_NON_BT_LG__c='No';
        rigaa.Z_Quantity__c=2;
        rigaa.Z_PrezzoCommerciale__c=10;
        rigaa.Z_PrezzoVendita__c=10;
        rigaa.Z_MargineMedioGG__c=0.3;
        rigaa.Z_QtaMinAcq__c=1;
        rigaa.Z_ScontoCommerciale__c=0.3;
        rigaa.Z_NonFornibile__c=true;
        rigaa.Z_DimA__c=1;
        rigaa.Z_DimB__c=1;
        rigaa.Z_DimC__c=1;
        rigaa.Z_DimU__c=1;
        rigaa.Z_PrezzoListinoFisso__c = 100;
        rigaa.Z_PrezzoUnitarioVariabile__c = 100;
        rigaa.Canvass__c	= false;
        rigaa.Importato__c	= false;
        rigaa.PrezzoMinimo__c	= false;
        rigaa.Prezzo_Netto__c	= false;
        rigaa.recuperaPL__c	= false;
        rigaa.Z_AumentoCostoNONBT__c	= 10.0;
        rigaa.Z_CostoManodoperaSTC__c	= 37.0;
        rigaa.Z_CostoManodopera__c	= 37.0;
        rigaa.Z_CostoUdM__c	= 0.0;
        rigaa.Z_Costo__c	= 0.63;
        rigaa.Z_ElaborazioneRisolutore__c	= false;
        rigaa.Z_ListinoGG_Fisso__c	= 8.0;
        rigaa.Z_ListinoGG_Var__c	= 0.0;
        rigaa.Z_Maggiorazione__c	= false;
        rigaa.Z_Marchio__c=	'LG';
        rigaa.Z_MargineMedioGG__c	= 0.0;
        rigaa.Z_NON_BT_LG__c	= 'No';
        rigaa.Z_NoPrezzoListinoGG__c	= false;
        rigaa.Z_NoPrezzoListino__c	= false;
        rigaa.Z_ProductFamily__c= 	'1';
        rigaa.Z_QMC_AumentoBT1__c= 	43.0;
        rigaa.Z_QMC_AumentoBT2__c= 	0.0;
        rigaa.Z_QMC_AumentoLG1__c= 	43.0;
        rigaa.Z_QMC_AumentoLG2__c= 	0.0;
        rigaa.Z_QMC_AumentoMontaggio1__c	= 43.0;
        rigaa.Z_QMC_AumentoMontaggio2__c= 	10.0;
        rigaa.Z_QMC_AumentoNONBT1__c= 	80.0;
        rigaa.Z_QMC_AumentoNONBT2__c= 	0.0;
        rigaa.Z_QMC_ScontoBT1__c= 	45.0;
        rigaa.Z_QMC_ScontoBT2__c=	0.0;
        rigaa.Z_QMC_ScontoBT3__c=	0.0;
        rigaa.Z_QMC_ScontoLG1__c=	35.0;
        rigaa.Z_QMC_ScontoLG2__c=	0.0;
        rigaa.Z_QMC_ScontoLG3__c=	0.0;
        rigaa.Z_QtaMinAcq__c	= 1;
        rigaa.Z_ScontoBase__c=	40.0;
        rigaa.Z_ScontoMedioGG__c=	51.0;
        rigaa.Z_Sconto__c=	58.82;
        rigaa.Z_TempoMontaggio__c	=0.0;
        righeList.add(rigaa);

        Z_RigaOfferta__c riga1 = new Z_RigaOfferta__c();
        riga1.Promozione__c = camp.id;
        riga1.Z_GruppOfferta__c = gruppo.Id;
        riga1.Z_Offerta__c=off.Id;
        riga1.Z_Prodotto__c=articolo.Id;
        riga1.Z_NON_BT_LG__c='No';
        riga1.Z_Quantity__c=2;
        riga1.Z_PrezzoCommerciale__c=10;
        riga1.Z_PrezzoVendita__c=10;
        riga1.Z_MargineMedioGG__c=0.3;
        riga1.Z_QtaMinAcq__c=1;
        riga1.Z_ScontoCommerciale__c=0.3;
        riga1.Z_NonFornibile__c=true;
        riga1.Z_DimA__c=1;
        riga1.Z_DimB__c=1;
        riga1.Z_DimC__c=1;
        riga1.Z_DimU__c=1;
        riga1.Z_PrezzoListinoFisso__c = 100;
        riga1.Z_PrezzoUnitarioVariabile__c = 100;
        riga1.Canvass__c	= false;
        riga1.Importato__c	= false;
        riga1.PrezzoMinimo__c	= false;
        riga1.Prezzo_Netto__c	= false;
        riga1.recuperaPL__c	= false;
        riga1.Z_AumentoCostoNONBT__c	= 10.0;
        riga1.Z_CostoManodoperaSTC__c	= 37.0;
        riga1.Z_CostoManodopera__c	= 37.0;
        riga1.Z_CostoUdM__c	= 0.0;
        riga1.Z_Costo__c	= 0.63;
        riga1.Z_ElaborazioneRisolutore__c	= false;
        riga1.Z_ListinoGG_Fisso__c	= 8.0;
        riga1.Z_ListinoGG_Var__c	= 0.0;
        riga1.Z_Maggiorazione__c	= false;
        riga1.Z_Marchio__c=	'LG';
        riga1.Z_MargineMedioGG__c	= 0.0;
        riga1.Z_NON_BT_LG__c	= 'No';
        riga1.Z_NoPrezzoListinoGG__c	= false;
        riga1.Z_NoPrezzoListino__c	= false;
        riga1.Z_ProductFamily__c= 	'1';
        riga1.Z_QMC_AumentoBT1__c= 	43.0;
        riga1.Z_QMC_AumentoBT2__c= 	0.0;
        riga1.Z_QMC_AumentoLG1__c= 	43.0;
        riga1.Z_QMC_AumentoLG2__c= 	0.0;
        riga1.Z_QMC_AumentoMontaggio1__c	= 43.0;
        riga1.Z_QMC_AumentoMontaggio2__c= 	10.0;
        riga1.Z_QMC_AumentoNONBT1__c= 	80.0;
        riga1.Z_QMC_AumentoNONBT2__c= 	0.0;
        riga1.Z_QMC_ScontoBT1__c= 	45.0;
        riga1.Z_QMC_ScontoBT2__c=	0.0;
        riga1.Z_QMC_ScontoBT3__c=	0.0;
        riga1.Z_QMC_ScontoLG1__c=	35.0;
        riga1.Z_QMC_ScontoLG2__c=	0.0;
        riga1.Z_QMC_ScontoLG3__c=	0.0;
        riga1.Z_QtaMinAcq__c	= 1;
        riga1.Z_ScontoBase__c=	40.0;
        riga1.Z_ScontoMedioGG__c=	51.0;
        riga1.Z_Sconto__c=	58.82;
        riga1.Z_TempoMontaggio__c	=0.0;
        righeList.add(riga1);

        Z_RigaOfferta__c riga2 = new Z_RigaOfferta__c();
        riga2.Promozione__c = camp.id;
        riga2.Z_GruppOfferta__c = gruppo.Id;
        riga2.Z_Offerta__c=off.Id;
        riga2.Z_Prodotto__c=articolo.Id;
        riga2.Z_NON_BT_LG__c='No';
        riga2.Z_Quantity__c=2;
        riga2.Z_PrezzoCommerciale__c=10;
        riga2.Z_PrezzoVendita__c=10;
        riga2.Z_MargineMedioGG__c=0.3;
        riga2.Z_QtaMinAcq__c=1;
        riga2.Z_ScontoCommerciale__c=0.3;
        riga2.Z_NonFornibile__c=true;
        riga2.Z_DimA__c=1;
        riga2.Z_DimB__c=1;
        riga2.Z_DimC__c=1;
        riga2.Z_DimU__c=1;
        riga2.Z_PrezzoListinoFisso__c = 100;
        riga2.Z_PrezzoUnitarioVariabile__c = 100;
        riga2.Canvass__c	= false;
        riga2.Importato__c	= false;
        riga2.PrezzoMinimo__c	= false;
        riga2.Prezzo_Netto__c	= true;
        riga2.recuperaPL__c	= false;
        riga2.Z_AumentoCostoNONBT__c	= 10.0;
        riga2.Z_CostoManodoperaSTC__c	= 37.0;
        riga2.Z_CostoManodopera__c	= 37.0;
        riga2.Z_CostoUdM__c	= 0.0;
        riga2.Z_Costo__c	= 0.63;
        riga2.Z_ElaborazioneRisolutore__c	= false;
        riga2.Z_ListinoGG_Fisso__c	= 8.0;
        riga2.Z_ListinoGG_Var__c	= 0.0;
        riga2.Z_Maggiorazione__c	= false;
        riga2.Z_Marchio__c=	'LG';
        riga2.Z_MargineMedioGG__c	= 0.0;
        riga2.Z_NON_BT_LG__c	= 'No';
        riga2.Z_NoPrezzoListinoGG__c	= false;
        riga2.Z_NoPrezzoListino__c	= false;
        riga2.Z_ProductFamily__c= 	'1';
        riga2.Z_QMC_AumentoBT1__c= 	43.0;
        riga2.Z_QMC_AumentoBT2__c= 	0.0;
        riga2.Z_QMC_AumentoLG1__c= 	43.0;
        riga2.Z_QMC_AumentoLG2__c= 	0.0;
        riga2.Z_QMC_AumentoMontaggio1__c	= 43.0;
        riga2.Z_QMC_AumentoMontaggio2__c= 	10.0;
        riga2.Z_QMC_AumentoNONBT1__c= 	80.0;
        riga2.Z_QMC_AumentoNONBT2__c= 	0.0;
        riga2.Z_QMC_ScontoBT1__c= 	45.0;
        riga2.Z_QMC_ScontoBT2__c=	0.0;
        riga2.Z_QMC_ScontoBT3__c=	0.0;
        riga2.Z_QMC_ScontoLG1__c=	35.0;
        riga2.Z_QMC_ScontoLG2__c=	0.0;
        riga2.Z_QMC_ScontoLG3__c=	0.0;
        riga2.Z_QtaMinAcq__c	= 1;
        riga2.Z_ScontoBase__c=	40.0;
        riga2.Z_ScontoMedioGG__c=	51.0;
        riga2.Z_Sconto__c=	58.82;
        riga2.Z_TempoMontaggio__c	=0.0;
        righeList.add(riga2);

        Z_RigaOfferta__c riga3 = new Z_RigaOfferta__c();
        riga3.Promozione__c = camp.id;
        riga3.Z_GruppOfferta__c = gruppo2.Id;
        riga3.Z_Offerta__c=off.Id;
        riga3.Z_Prodotto__c=articolo.Id;
        riga3.Z_NON_BT_LG__c='No';
        riga3.Z_Quantity__c=2;
        riga3.Z_PrezzoCommerciale__c=10;
        riga3.Z_PrezzoVendita__c=10;
        riga3.Z_MargineMedioGG__c=0.3;
        riga3.Z_QtaMinAcq__c=1;
        riga3.Z_ScontoCommerciale__c=0.3;
        riga3.Z_NonFornibile__c=true;
        riga3.Z_DimA__c=1;
        riga3.Z_DimB__c=1;
        riga3.Z_DimC__c=1;
        riga3.Z_DimU__c=1;
        riga3.Z_PrezzoListinoFisso__c = 100;
        riga3.Z_PrezzoUnitarioVariabile__c = 100;
        riga3.Canvass__c	= false;
        riga3.Importato__c	= false;
        riga3.PrezzoMinimo__c	= false;
        riga3.Prezzo_Netto__c	= false;
        riga3.recuperaPL__c	= false;
        riga3.Z_AumentoCostoNONBT__c	= 10.0;
        riga3.Z_CostoManodoperaSTC__c	= 37.0;
        riga3.Z_CostoManodopera__c	= 37.0;
        riga3.Z_CostoUdM__c	= 0.0;
        riga3.Z_Costo__c	= 0.63;
        riga3.Z_ElaborazioneRisolutore__c	= false;
        riga3.Z_ListinoGG_Fisso__c	= 8.0;
        riga3.Z_ListinoGG_Var__c	= 0.0;
        riga3.Z_Maggiorazione__c	= false;
        riga3.Z_Marchio__c=	'LG';
        riga3.Z_MargineMedioGG__c	= 0.0;
        riga3.Z_NON_BT_LG__c	= 'No';
        riga3.Z_NoPrezzoListinoGG__c	= false;
        riga3.Z_NoPrezzoListino__c	= false;
        riga3.Z_ProductFamily__c= 	'1';
        riga3.Z_QMC_AumentoBT1__c= 	43.0;
        riga3.Z_QMC_AumentoBT2__c= 	0.0;
        riga3.Z_QMC_AumentoLG1__c= 	43.0;
        riga3.Z_QMC_AumentoLG2__c= 	0.0;
        riga3.Z_QMC_AumentoMontaggio1__c	= 43.0;
        riga3.Z_QMC_AumentoMontaggio2__c= 	10.0;
        riga3.Z_QMC_AumentoNONBT1__c= 	80.0;
        riga3.Z_QMC_AumentoNONBT2__c= 	0.0;
        riga3.Z_QMC_ScontoBT1__c= 	45.0;
        riga3.Z_QMC_ScontoBT2__c=	0.0;
        riga3.Z_QMC_ScontoBT3__c=	0.0;
        riga3.Z_QMC_ScontoLG1__c=	35.0;
        riga3.Z_QMC_ScontoLG2__c=	0.0;
        riga3.Z_QMC_ScontoLG3__c=	0.0;
        riga3.Z_QtaMinAcq__c	= 1;
        riga3.Z_ScontoBase__c=	40.0;
        riga3.Z_ScontoMedioGG__c=	51.0;
        riga3.Z_Sconto__c=	58.82;
        riga3.Z_TempoMontaggio__c	=0.0;
        righeList.add(riga3);

        insert righeList;

        //29/11/2016:ABorsani:bypassa controllo embargo nazione
        //Test_RichiestaPrev.prepareNation();

        User us = TestMethod_Data.createUser();
        us.ProfileId = UserInfo.getProfileId();

        system.runAs(us){

            //Creazione custom setting Richiesta Preventivo
            TestMethod_Data.createRichPrevCustomSetting();
        }

        List<Z_Gruppo_offerta__c> listGrp 	= new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOff	= [SELECT Prezzo_Netto__c, Z_PrezzoListino__c, Z_TotaleListino__c, Z_TotaleVendita__c, Id, Name, Z_GruppOfferta__r.Z_QuadroMontatoCablato__c, Canvass__c, Z_CodiceProdotto__c, Z_Offerta__r.Name,  Z_Offerta__r.NegoziatoAdArticoli__c, Z_Offerta__r.Z_Prezzo_Minimo__c, Z_Prodotto__r.Name, Z_Prodotto__c, Z_Offerta__c, Promozione__c, Z_Quantity__c, FamigliaNegoziazioneSottogruppo__c, Promozione__r.Prezzo_Netto__c, Promozione__r.Prezzo_Netto_GG__c, Promozione__r.Extra_Promo__c, MacroFamigliaName__c, Z_Offerta__r.Opportunity__r.Area__c, PrezzoPromo__c, Z_PrezzoVendita__c, Z_ListinoGG__c, GeneratedOliType__c/*, Z_Offerta__r.Opportunity__r.Vendita_Diretta__c BICSWITCHON aggiungere HW*/,Z_Offerta__r.Opportunity__r.Abilitazione_Canale__c FROM Z_RigaOfferta__c  WHERE id in  :righeList];


        List<Z_Offerta__c> offList =[SELECT Name, Z_NomeUnivoco__c, Z_Preventivista__c, NegoziatoAdArticoli__c, Z_Preventivista__r.Name, Z_Stato__c, Sincronizzato__c, OliCreationInProgress__c, (SELECT id from Righe_offerta__r) FROM Z_Offerta__c where id = :off.Id];


        List<ConfigurationObject__c> configurazioniList = new List<ConfigurationObject__c>();


        ConfigurationObject__c confObject4 = new ConfigurationObject__c();
        confObject4.Macrofamiglia__c= 'CIV.';
        confObject4.Area__c = 'M1';
        confObject4.ScontoBase__c =  10;
        confObject4.ScontoMedioGG__c =  10;


        configurazioniList.add(confObject4);

        insert configurazioniList;



        Opportunity opty = [SELECT Id, OliCreationInProgress__c, Account.Z_IDCliente__c, Abilitazione_Canale__c,Regione__c,QtaKitTemplateTO__c/*, Vendita_Diretta__c BICSWITCHON aggiungere HW*/, Area__c, Pricebook2Id,RecordTypeName__c,RecordTypeDevName__c FROM Opportunity WHERE Id = :opp.Id LIMIT 1];

        BS_UnisciPreventivi.initialOliList(opty.Id);
        BS_UnisciPreventivi.retrieveReportLink();

        List<Z_Offerta__c> preventiviList = BS_UnisciPreventivi.preventiviList(opty.Id);
        List<Z_RigaOfferta__c> verifyCanvass = BS_UnisciPreventivi.verifyCanvass(preventiviList);

        // verifyCanvass

        List<Integer> countOLI = BS_UnisciPreventivi.countOLI(preventiviList);

        List<OpportunityLineItem> oliList = BS_UnisciPreventivi.oliCreationCore(preventiviList, verifyCanvass, false, opty.Id,false);


        List<BS_UnisciPreventivi.OliWrapper> calculateOli = BS_UnisciPreventivi.calculateOli(oliList, opty, JSON.serialize(oliList));
     Test.startTest();
        BS_UnisciPreventivi.saveOliList(preventiviList, oliList, opty.Id, true);

        BS_UnisciPreventivi.saveOliList(preventiviList, oliList, opty.Id, true);
        /*opty.Vendita_Diretta__c = true; BICSWITCHON aggiungere HW*/

        Set<Id> oliListset = new set<id>();
        for(Opportunitylineitem olis: oliList){
            oliListset.add(olis.Id);
        }

        List<OpportunityLineItem> oliListQ = [SELECT Id, Product2Id, Product2.Name, Quantity, Promozione__c,Canale_di_Vendita__c, Promozione__r.Name, PrezzoNetto__c, UnitPrice, PrezzoPreventivista__c, PrezzoMinimo__c, ScontoPromo__c, ScontoBase__c, ScontoFinale__c, NettoIQ__c, ScontoExtra__c, Recupero__c, ListinoGG__c, PrezzoPromozione__c, CostoGGAnagraficaPromo__c, CreatoDaWizard__c, MargineGG__c, Canvass__c, validVD__c, validHW__c,Opportunity.Abilitazione_Canale__c,/*Opportunity.Vendita_Diretta__c, BICSWITCHON aggiungere HW*/ OliType__c, TotaleTrasformazione__c,  PricebookEntryId, Product2.RecordType.Name, ScontoVD1__c FROM OpportunityLineItem WHERE ID in :oliListset];


        BS_UnisciPreventivi.upsertOli(oliListQ, opty);

        BS_UnisciPreventivi.popolaScontoBase(articolo,opty);
        BS_UnisciPreventivi.calculateOli(oliListQ, opty, JSON.serialize(oliListQ));



        OpportunityLineItem opply = new OpportunityLineItem();
        opply.OliType__c = 'NoPrezzoNetto';
        opply.OpportunityId = opty.Id;
        opply.Product2Id = articolo.id;
        opply.CreatoDaWizard__c = true;
        opply.Quantity = 1;
        opply.UnitPrice = 0;
        opply.ListinoGG__c = 0;
        opply.PrezzoMinimo__c = false;
        opply.PricebookEntryId = pbeCS.Id;
        opply.PrezzoPreventivista__c = 0;
        opply.ScontoPromo__c = 0;
        opply.FasciaGG__c = 10;
        opply.ScontoMedioGG__c = 10;
        /*insert opply;*/

        OpportunityLineItem opply1 = new OpportunityLineItem();
        opply1.OliType__c = 'NoPrezzoNetto';
        opply1.OpportunityId = opty.Id;
        opply1.Product2Id = articolo.id;
        opply1.CreatoDaWizard__c = true;
        opply1.Quantity = 1;
        opply1.UnitPrice = 0;
        opply1.ListinoGG__c = 0;
        opply1.PrezzoMinimo__c = false;
        opply1.PricebookEntryId = pbeCS.Id;
        opply1.PrezzoPreventivista__c = 0;
        opply1.ScontoPromo__c = 0;
        opply1.FasciaGG__c = 10;
        opply1.ScontoMedioGG__c = 10;
        /*insert opply1;*/
        insert new List<OpportunityLineItem>{opply,opply1};

        BS_UnisciPreventivi.deleteOli(opply1.Id);

        BS_UnisciPreventivi.verifyCanvass(offList);
        //BS_UnisciPreventivi.oliCreation(offList, listRigaOff, false, opp.Id);


        List<OpportunityLineItem> oliList2 = BS_UnisciPreventivi.oliCreation(preventiviList, verifyCanvass, true, opty.Id,false);

        //BS_UnisciPreventivi.ricalcolaScontiVd(oliListQ, prodIdSquadraProductCode,opty);
        //List<OpportunityLineItem> oliList3 = BS_UnisciPreventivi.oliCreation(preventiviList, verifyCanvass, false, opty.Id);
        //
        //BS_UnisciPreventivi.calculateOli
        BS_UnisciPreventivi.saveOliList(preventiviList,oliList2,  opty.Id, false);
        //BS_UnisciPreventivi.returnRows(opty.Id);
        Test.stopTest();


    }

    static testMethod void BS_UnisciPreventiviMethod3() {
     Utility__c utCS = Utility__c.getInstance();
     utCS.NegoziazioneReportLink__c = 'testName';

     Id pricebookId = Test.getStandardPricebookId();

     Opportunity opp = [SELECT Id FROM Opportunity limit 1];
     Trattativa__c trat = [SELECT Id, Tipo_Trattativa__c,Opportunita__c FROM Trattativa__c limit 1];

     Z_Offerta__c off = new Z_Offerta__c();
     off.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
     off.Name = System.currentTimeMillis()+'-001';
     off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
     off.Z_Normativa__c='Test';
     off.Opportunity__c = opp.Id;
     insert off;





     Z_Gruppo_offerta__c gruppo = new Z_Gruppo_offerta__c();
     gruppo.Name = 'Test';
     gruppo.Z_Offerta__c=off.Id;
     gruppo.Z_QuadroMontatoCablato__c=false;
     gruppo.Z_Quantita__c=1;
     insert gruppo;

     Z_Gruppo_offerta__c gruppo2 = new Z_Gruppo_offerta__c();
     gruppo2.Name = 'Test2';
     gruppo2.Z_Offerta__c=off.Id;
     gruppo2.Z_QuadroMontatoCablato__c=true;
     gruppo2.Z_Quantita__c=1;
     insert gruppo2;

     //Creazione di un prodotto di tipo Macrofamiglia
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
     sottogruppo.FamigliaNegoziazione__c = gruppop.Id;
     //insert sottogruppo;



     //Creazione di un gruppo
     Product2 prodotto2 = new Product2();
     prodotto2.Name = 'SICUREZZA';
     prodotto2.IsActive = squadra.IsActive;
     prodotto2.ProductCode = 'CIV.-20-1';
     prodotto2.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
     prodotto2.Z_Macrofamiglia__c = macrofamiglia.id;
     prodotto2.Z_Squadra__c = squadra.id;
     //insert prodotto2;
     insert new List<Product2>{sottogruppo,prodotto2};

     //Creazione di un sottogruppo
     Product2 articolo2 = new Product2();
     articolo2.Name = 'My Sottogruppoe';
     articolo2.IsActive = gruppop.IsActive;
     articolo2.ProductCode = 'CIV.-20-1-1';
     articolo2.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
     articolo2.Z_Macrofamiglia__c = macrofamiglia.id;
     articolo2.Z_Squadra__c = squadra.id;
     articolo2.Z_Gruppo__c = gruppop.id;
     articolo2.Z_MDN__c = trat.Tipo_Trattativa__c;
     articolo2.FamigliaNegoziazione__c = prodotto2.Id;
     //insert articolo2;

     //Creazione di un articolo
     Product2 articolo = new Product2();
     articolo.Name = 'My Articolo';
     articolo.ProductCode = '12345';
     articolo.IsActive = sottogruppo.IsActive;
     //articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO; //BICSWITCHON
     articolo.Z_Macrofamiglia__c = macrofamiglia.id;
     articolo.Z_Gruppo__c = gruppop.id;
     articolo.Z_Squadra__c = squadra.id;
     articolo.Z_Sottogruppo__c = sottogruppo.id;
     articolo.Z_MDN__c = trat.Tipo_Trattativa__c;

     //insert articolo;

     //Creazione di un articolo
     Product2 articolocs = new Product2();
     articolocs.Name = 'My Articolos';
     articolocs.ProductCode = '78907';
     articolocs.IsActive = sottogruppo.IsActive;
     articolocs.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
     articolocs.Z_Macrofamiglia__c = macrofamiglia.id;
     articolocs.Z_Gruppo__c = gruppop.id;
     articolocs.Z_Squadra__c = squadra.id;
     articolocs.Z_Sottogruppo__c = sottogruppo.id;
     articolocs.Z_MDN__c = trat.Tipo_Trattativa__c;

     //insert articolocs;
     insert new List<Product2>{articolo2,articolo,articolocs};
     utCS.IdQMC__c = articolocs.Id;
     update utCS;

     List<PricebookEntry> pblist = new List<PricebookEntry>();

     PricebookEntry pbeCS = new PricebookEntry();
     pbeCS.IsActive = articolocs.IsActive;
     pbeCS.Pricebook2Id = pricebookId;
     pbeCS.Product2Id = articolocs.Id;
     pbeCS.UnitPrice = 0;
     pblist.add(pbeCS);

     insert pblist;

     // Create a custom price book
     Pricebook2 customPB = new Pricebook2(Name='Custom Pricebook', isActive=true);
     insert customPB;

     // 2. Insert a price book entry with a custom price.
     List<PricebookEntry> customList = new List<PricebookEntry>();
     PricebookEntry customPrice = new PricebookEntry(
             Pricebook2Id = customPB.Id, Product2Id = articolo.Id,
             UnitPrice = 12000, IsActive = true);
     customList.add(customPrice);



     insert customList;

     Campaign camp = TestMethod_Data.createCampaign();
     camp.Name = 'myname 1';


     insert camp;

     List<Z_RigaOfferta__c> righeList = new List<Z_RigaOfferta__c>();
     Z_RigaOfferta__c riga = new Z_RigaOfferta__c();
     riga.Promozione__c = camp.id;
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
     riga.Z_PrezzoListinoFisso__c = 100;
     riga.Z_PrezzoUnitarioVariabile__c = 100;
     riga.Canvass__c	= false;
     riga.Importato__c	= false;
     riga.PrezzoMinimo__c	= false;
     riga.Prezzo_Netto__c	= false;
     riga.recuperaPL__c	= false;
     riga.Z_AumentoCostoNONBT__c	= 10.0;
     riga.Z_CostoManodoperaSTC__c	= 37.0;
     riga.Z_CostoManodopera__c	= 37.0;
     riga.Z_CostoUdM__c	= 0.0;
     riga.Z_Costo__c	= 0.63;
     riga.Z_ElaborazioneRisolutore__c	= false;
     riga.Z_ListinoGG_Fisso__c	= 8.0;
     riga.Z_ListinoGG_Var__c	= 0.0;
     riga.Z_Maggiorazione__c	= false;
     riga.Z_Marchio__c=	'LG';
     riga.Z_MargineMedioGG__c	= 0.0;
     riga.Z_NON_BT_LG__c	= 'No';
     riga.Z_NoPrezzoListinoGG__c	= false;
     riga.Z_NoPrezzoListino__c	= false;
     riga.Z_ProductFamily__c= 	'1';
     riga.Z_QMC_AumentoBT1__c= 	43.0;
     riga.Z_QMC_AumentoBT2__c= 	0.0;
     riga.Z_QMC_AumentoLG1__c= 	43.0;
     riga.Z_QMC_AumentoLG2__c= 	0.0;
     riga.Z_QMC_AumentoMontaggio1__c	= 43.0;
     riga.Z_QMC_AumentoMontaggio2__c= 	10.0;
     riga.Z_QMC_AumentoNONBT1__c= 	80.0;
     riga.Z_QMC_AumentoNONBT2__c= 	0.0;
     riga.Z_QMC_ScontoBT1__c= 	45.0;
     riga.Z_QMC_ScontoBT2__c=	0.0;
     riga.Z_QMC_ScontoBT3__c=	0.0;
     riga.Z_QMC_ScontoLG1__c=	35.0;
     riga.Z_QMC_ScontoLG2__c=	0.0;
     riga.Z_QMC_ScontoLG3__c=	0.0;
     riga.Z_QtaMinAcq__c	= 1;
     riga.Z_ScontoBase__c=	40.0;
     riga.Z_ScontoMedioGG__c=	51.0;
     riga.Z_Sconto__c=	58.82;
     riga.Z_TempoMontaggio__c	=0.0;
     righeList.add(riga);

     Z_rigaOfferta__c rigaa = new Z_rigaOfferta__c();
     rigaa.Promozione__c = camp.id;
     rigaa.Z_GruppOfferta__c = gruppo.Id;
     rigaa.Z_Offerta__c=off.Id;
     rigaa.Z_Prodotto__c=articolo2.Id;
     rigaa.Z_NON_BT_LG__c='No';
     rigaa.Z_Quantity__c=2;
     rigaa.Z_PrezzoCommerciale__c=10;
     rigaa.Z_PrezzoVendita__c=10;
     rigaa.Z_MargineMedioGG__c=0.3;
     rigaa.Z_QtaMinAcq__c=1;
     rigaa.Z_ScontoCommerciale__c=0.3;
     rigaa.Z_NonFornibile__c=true;
     rigaa.Z_DimA__c=1;
     rigaa.Z_DimB__c=1;
     rigaa.Z_DimC__c=1;
     rigaa.Z_DimU__c=1;
     rigaa.Z_PrezzoListinoFisso__c = 100;
     rigaa.Z_PrezzoUnitarioVariabile__c = 100;
     rigaa.Canvass__c	= false;
     rigaa.Importato__c	= false;
     rigaa.PrezzoMinimo__c	= false;
     rigaa.Prezzo_Netto__c	= false;
     rigaa.recuperaPL__c	= false;
     rigaa.Z_AumentoCostoNONBT__c	= 10.0;
     rigaa.Z_CostoManodoperaSTC__c	= 37.0;
     rigaa.Z_CostoManodopera__c	= 37.0;
     rigaa.Z_CostoUdM__c	= 0.0;
     rigaa.Z_Costo__c	= 0.63;
     rigaa.Z_ElaborazioneRisolutore__c	= false;
     rigaa.Z_ListinoGG_Fisso__c	= 8.0;
     rigaa.Z_ListinoGG_Var__c	= 0.0;
     rigaa.Z_Maggiorazione__c	= false;
     rigaa.Z_Marchio__c=	'LG';
     rigaa.Z_MargineMedioGG__c	= 0.0;
     rigaa.Z_NON_BT_LG__c	= 'No';
     rigaa.Z_NoPrezzoListinoGG__c	= false;
     rigaa.Z_NoPrezzoListino__c	= false;
     rigaa.Z_ProductFamily__c= 	'1';
     rigaa.Z_QMC_AumentoBT1__c= 	43.0;
     rigaa.Z_QMC_AumentoBT2__c= 	0.0;
     rigaa.Z_QMC_AumentoLG1__c= 	43.0;
     rigaa.Z_QMC_AumentoLG2__c= 	0.0;
     rigaa.Z_QMC_AumentoMontaggio1__c	= 43.0;
     rigaa.Z_QMC_AumentoMontaggio2__c= 	10.0;
     rigaa.Z_QMC_AumentoNONBT1__c= 	80.0;
     rigaa.Z_QMC_AumentoNONBT2__c= 	0.0;
     rigaa.Z_QMC_ScontoBT1__c= 	45.0;
     rigaa.Z_QMC_ScontoBT2__c=	0.0;
     rigaa.Z_QMC_ScontoBT3__c=	0.0;
     rigaa.Z_QMC_ScontoLG1__c=	35.0;
     rigaa.Z_QMC_ScontoLG2__c=	0.0;
     rigaa.Z_QMC_ScontoLG3__c=	0.0;
     rigaa.Z_QtaMinAcq__c	= 1;
     rigaa.Z_ScontoBase__c=	40.0;
     rigaa.Z_ScontoMedioGG__c=	51.0;
     rigaa.Z_Sconto__c=	58.82;
     rigaa.Z_TempoMontaggio__c	=0.0;
     righeList.add(rigaa);

     Z_RigaOfferta__c riga1 = new Z_RigaOfferta__c();
     riga1.Promozione__c = camp.id;
     riga1.Z_GruppOfferta__c = gruppo.Id;
     riga1.Z_Offerta__c=off.Id;
     riga1.Z_Prodotto__c=articolo.Id;
     riga1.Z_NON_BT_LG__c='No';
     riga1.Z_Quantity__c=2;
     riga1.Z_PrezzoCommerciale__c=10;
     riga1.Z_PrezzoVendita__c=10;
     riga1.Z_MargineMedioGG__c=0.3;
     riga1.Z_QtaMinAcq__c=1;
     riga1.Z_ScontoCommerciale__c=0.3;
     riga1.Z_NonFornibile__c=true;
     riga1.Z_DimA__c=1;
     riga1.Z_DimB__c=1;
     riga1.Z_DimC__c=1;
     riga1.Z_DimU__c=1;
     riga1.Z_PrezzoListinoFisso__c = 100;
     riga1.Z_PrezzoUnitarioVariabile__c = 100;
     riga1.Canvass__c	= false;
     riga1.Importato__c	= false;
     riga1.PrezzoMinimo__c	= false;
     riga1.Prezzo_Netto__c	= false;
     riga1.recuperaPL__c	= false;
     riga1.Z_AumentoCostoNONBT__c	= 10.0;
     riga1.Z_CostoManodoperaSTC__c	= 37.0;
     riga1.Z_CostoManodopera__c	= 37.0;
     riga1.Z_CostoUdM__c	= 0.0;
     riga1.Z_Costo__c	= 0.63;
     riga1.Z_ElaborazioneRisolutore__c	= false;
     riga1.Z_ListinoGG_Fisso__c	= 8.0;
     riga1.Z_ListinoGG_Var__c	= 0.0;
     riga1.Z_Maggiorazione__c	= false;
     riga1.Z_Marchio__c=	'LG';
     riga1.Z_MargineMedioGG__c	= 0.0;
     riga1.Z_NON_BT_LG__c	= 'No';
     riga1.Z_NoPrezzoListinoGG__c	= false;
     riga1.Z_NoPrezzoListino__c	= false;
     riga1.Z_ProductFamily__c= 	'1';
     riga1.Z_QMC_AumentoBT1__c= 	43.0;
     riga1.Z_QMC_AumentoBT2__c= 	0.0;
     riga1.Z_QMC_AumentoLG1__c= 	43.0;
     riga1.Z_QMC_AumentoLG2__c= 	0.0;
     riga1.Z_QMC_AumentoMontaggio1__c	= 43.0;
     riga1.Z_QMC_AumentoMontaggio2__c= 	10.0;
     riga1.Z_QMC_AumentoNONBT1__c= 	80.0;
     riga1.Z_QMC_AumentoNONBT2__c= 	0.0;
     riga1.Z_QMC_ScontoBT1__c= 	45.0;
     riga1.Z_QMC_ScontoBT2__c=	0.0;
     riga1.Z_QMC_ScontoBT3__c=	0.0;
     riga1.Z_QMC_ScontoLG1__c=	35.0;
     riga1.Z_QMC_ScontoLG2__c=	0.0;
     riga1.Z_QMC_ScontoLG3__c=	0.0;
     riga1.Z_QtaMinAcq__c	= 1;
     riga1.Z_ScontoBase__c=	40.0;
     riga1.Z_ScontoMedioGG__c=	51.0;
     riga1.Z_Sconto__c=	58.82;
     riga1.Z_TempoMontaggio__c	=0.0;
     righeList.add(riga1);

     Z_RigaOfferta__c riga2 = new Z_RigaOfferta__c();
     riga2.Promozione__c = camp.id;
     riga2.Z_GruppOfferta__c = gruppo.Id;
     riga2.Z_Offerta__c=off.Id;
     riga2.Z_Prodotto__c=articolo.Id;
     riga2.Z_NON_BT_LG__c='No';
     riga2.Z_Quantity__c=2;
     riga2.Z_PrezzoCommerciale__c=10;
     riga2.Z_PrezzoVendita__c=10;
     riga2.Z_MargineMedioGG__c=0.3;
     riga2.Z_QtaMinAcq__c=1;
     riga2.Z_ScontoCommerciale__c=0.3;
     riga2.Z_NonFornibile__c=true;
     riga2.Z_DimA__c=1;
     riga2.Z_DimB__c=1;
     riga2.Z_DimC__c=1;
     riga2.Z_DimU__c=1;
     riga2.Z_PrezzoListinoFisso__c = 100;
     riga2.Z_PrezzoUnitarioVariabile__c = 100;
     riga2.Canvass__c	= false;
     riga2.Importato__c	= false;
     riga2.PrezzoMinimo__c	= false;
     riga2.Prezzo_Netto__c	= true;
     riga2.recuperaPL__c	= false;
     riga2.Z_AumentoCostoNONBT__c	= 10.0;
     riga2.Z_CostoManodoperaSTC__c	= 37.0;
     riga2.Z_CostoManodopera__c	= 37.0;
     riga2.Z_CostoUdM__c	= 0.0;
     riga2.Z_Costo__c	= 0.63;
     riga2.Z_ElaborazioneRisolutore__c	= false;
     riga2.Z_ListinoGG_Fisso__c	= 8.0;
     riga2.Z_ListinoGG_Var__c	= 0.0;
     riga2.Z_Maggiorazione__c	= false;
     riga2.Z_Marchio__c=	'LG';
     riga2.Z_MargineMedioGG__c	= 0.0;
     riga2.Z_NON_BT_LG__c	= 'No';
     riga2.Z_NoPrezzoListinoGG__c	= false;
     riga2.Z_NoPrezzoListino__c	= false;
     riga2.Z_ProductFamily__c= 	'1';
     riga2.Z_QMC_AumentoBT1__c= 	43.0;
     riga2.Z_QMC_AumentoBT2__c= 	0.0;
     riga2.Z_QMC_AumentoLG1__c= 	43.0;
     riga2.Z_QMC_AumentoLG2__c= 	0.0;
     riga2.Z_QMC_AumentoMontaggio1__c	= 43.0;
     riga2.Z_QMC_AumentoMontaggio2__c= 	10.0;
     riga2.Z_QMC_AumentoNONBT1__c= 	80.0;
     riga2.Z_QMC_AumentoNONBT2__c= 	0.0;
     riga2.Z_QMC_ScontoBT1__c= 	45.0;
     riga2.Z_QMC_ScontoBT2__c=	0.0;
     riga2.Z_QMC_ScontoBT3__c=	0.0;
     riga2.Z_QMC_ScontoLG1__c=	35.0;
     riga2.Z_QMC_ScontoLG2__c=	0.0;
     riga2.Z_QMC_ScontoLG3__c=	0.0;
     riga2.Z_QtaMinAcq__c	= 1;
     riga2.Z_ScontoBase__c=	40.0;
     riga2.Z_ScontoMedioGG__c=	51.0;
     riga2.Z_Sconto__c=	58.82;
     riga2.Z_TempoMontaggio__c	=0.0;
     righeList.add(riga2);

     Z_RigaOfferta__c riga3 = new Z_RigaOfferta__c();
     riga3.Promozione__c = camp.id;
     riga3.Z_GruppOfferta__c = gruppo2.Id;
     riga3.Z_Offerta__c=off.Id;
     riga3.Z_Prodotto__c=articolo.Id;
     riga3.Z_NON_BT_LG__c='No';
     riga3.Z_Quantity__c=2;
     riga3.Z_PrezzoCommerciale__c=10;
     riga3.Z_PrezzoVendita__c=10;
     riga3.Z_MargineMedioGG__c=0.3;
     riga3.Z_QtaMinAcq__c=1;
     riga3.Z_ScontoCommerciale__c=0.3;
     riga3.Z_NonFornibile__c=true;
     riga3.Z_DimA__c=1;
     riga3.Z_DimB__c=1;
     riga3.Z_DimC__c=1;
     riga3.Z_DimU__c=1;
     riga3.Z_PrezzoListinoFisso__c = 100;
     riga3.Z_PrezzoUnitarioVariabile__c = 100;
     riga3.Canvass__c	= false;
     riga3.Importato__c	= false;
     riga3.PrezzoMinimo__c	= false;
     riga3.Prezzo_Netto__c	= false;
     riga3.recuperaPL__c	= false;
     riga3.Z_AumentoCostoNONBT__c	= 10.0;
     riga3.Z_CostoManodoperaSTC__c	= 37.0;
     riga3.Z_CostoManodopera__c	= 37.0;
     riga3.Z_CostoUdM__c	= 0.0;
     riga3.Z_Costo__c	= 0.63;
     riga3.Z_ElaborazioneRisolutore__c	= false;
     riga3.Z_ListinoGG_Fisso__c	= 8.0;
     riga3.Z_ListinoGG_Var__c	= 0.0;
     riga3.Z_Maggiorazione__c	= false;
     riga3.Z_Marchio__c=	'LG';
     riga3.Z_MargineMedioGG__c	= 0.0;
     riga3.Z_NON_BT_LG__c	= 'No';
     riga3.Z_NoPrezzoListinoGG__c	= false;
     riga3.Z_NoPrezzoListino__c	= false;
     riga3.Z_ProductFamily__c= 	'1';
     riga3.Z_QMC_AumentoBT1__c= 	43.0;
     riga3.Z_QMC_AumentoBT2__c= 	0.0;
     riga3.Z_QMC_AumentoLG1__c= 	43.0;
     riga3.Z_QMC_AumentoLG2__c= 	0.0;
     riga3.Z_QMC_AumentoMontaggio1__c	= 43.0;
     riga3.Z_QMC_AumentoMontaggio2__c= 	10.0;
     riga3.Z_QMC_AumentoNONBT1__c= 	80.0;
     riga3.Z_QMC_AumentoNONBT2__c= 	0.0;
     riga3.Z_QMC_ScontoBT1__c= 	45.0;
     riga3.Z_QMC_ScontoBT2__c=	0.0;
     riga3.Z_QMC_ScontoBT3__c=	0.0;
     riga3.Z_QMC_ScontoLG1__c=	35.0;
     riga3.Z_QMC_ScontoLG2__c=	0.0;
     riga3.Z_QMC_ScontoLG3__c=	0.0;
     riga3.Z_QtaMinAcq__c	= 1;
     riga3.Z_ScontoBase__c=	40.0;
     riga3.Z_ScontoMedioGG__c=	51.0;
     riga3.Z_Sconto__c=	58.82;
     riga3.Z_TempoMontaggio__c	=0.0;
     righeList.add(riga3);

     insert righeList;

     User us = TestMethod_Data.createUser();
     us.ProfileId = UserInfo.getProfileId();

     system.runAs(us){

      //Creazione custom setting Richiesta Preventivo
      TestMethod_Data.createRichPrevCustomSetting();
     }

     List<Z_Gruppo_offerta__c> listGrp 	= new List<Z_Gruppo_offerta__c>();
     List<Z_RigaOfferta__c> listRigaOff	= [SELECT Prezzo_Netto__c, Z_PrezzoListino__c, Z_TotaleListino__c, Z_TotaleVendita__c, Id, Name, Z_GruppOfferta__r.Z_QuadroMontatoCablato__c, Canvass__c, Z_CodiceProdotto__c, Z_Offerta__r.Name,  Z_Offerta__r.NegoziatoAdArticoli__c, Z_Offerta__r.Z_Prezzo_Minimo__c, Z_Prodotto__r.Name, Z_Prodotto__c, Z_Offerta__c, Promozione__c, Z_Quantity__c, FamigliaNegoziazioneSottogruppo__c, Promozione__r.Prezzo_Netto__c, Promozione__r.Prezzo_Netto_GG__c, Promozione__r.Extra_Promo__c, MacroFamigliaName__c, Z_Offerta__r.Opportunity__r.Area__c, PrezzoPromo__c, Z_PrezzoVendita__c, Z_ListinoGG__c, /*Z_GruppOfferta__r.Z_QDR__c,*/ GeneratedOliType__c/*, Z_Offerta__r.Opportunity__r.Vendita_Diretta__c BICSWITCHON aggiungere HW*/,Z_Offerta__r.Opportunity__r.Abilitazione_Canale__c FROM Z_RigaOfferta__c  WHERE id in  :righeList];


     List<Z_Offerta__c> offList =[SELECT Name, Z_NomeUnivoco__c, Z_Preventivista__c, NegoziatoAdArticoli__c, Z_Preventivista__r.Name, Z_Stato__c, Sincronizzato__c, OliCreationInProgress__c, (SELECT id from Righe_offerta__r) FROM Z_Offerta__c where id = :off.Id];


     List<ConfigurationObject__c> configurazioniList = new List<ConfigurationObject__c>();


     ConfigurationObject__c confObject4 = new ConfigurationObject__c();
     confObject4.Macrofamiglia__c= 'CIV.';
     confObject4.Area__c = 'M1';
     confObject4.ScontoBase__c =  10;
     confObject4.ScontoMedioGG__c =  10;


     configurazioniList.add(confObject4);

     insert configurazioniList;



     Opportunity opty = [SELECT Id, OliCreationInProgress__c, Account.Z_IDCliente__c, Abilitazione_Canale__c, /*Vendita_Diretta__c, BICSWITCHON aggiungere HW*/ Area__c, Pricebook2Id FROM Opportunity WHERE Id = :opp.Id LIMIT 1];

     BS_UnisciPreventivi.initialOliList(opty.Id);
     BS_UnisciPreventivi.retrieveReportLink();
     List<Z_Offerta__c> preventiviList = BS_UnisciPreventivi.preventiviList(opty.Id);
     List<Z_RigaOfferta__c> verifyCanvass = BS_UnisciPreventivi.verifyCanvass(preventiviList);

     // verifyCanvass

     List<Integer> countOLI = BS_UnisciPreventivi.countOLI(preventiviList);

     List<OpportunityLineItem> oliList = BS_UnisciPreventivi.oliCreationCore(preventiviList, verifyCanvass, false, opty.Id,false);

     //BICSWITCHON
     Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
     co.Z_Oggetto__c =  'Z_Codice_Cliente_Bic_Esic__c';
     co.Z_Ultimo_Utilizzato__c = 23;
     insert co;
     Account acc = [SELECT id FROM Account LIMIT 1];
     Test.startTest();
     Z_Codice_Cliente_Bic_Esic__c listBicEsic = new Z_Codice_Cliente_Bic_Esic__c();
     listBicEsic.Id_Account__c = acc.Id;
     listBicEsic.Z_Codice_Cliente_Bic__c = '111111-001';
     listBicEsic.Z_Codice_Cliente_Esic__c = '1111-001';
     listBicEsic.Z_Flag_Obsoleto_Esic__c = false;
     listBicEsic.Z_Canale__c	 = 'HW';
     listBicEsic.Z_Sigla__c = 'HVD';
     insert listBicEsic;

     opty = [SELECT Id,Name,Codice_Opportunita__c, OliCreationInProgress__c, Account.Z_IDCliente__c, Abilitazione_Canale__c,Regione__c,CondizioneFissaCampagna__c, /*Vendita_Diretta__c, BICSWITCHON aggiungere HW*/ Area__c, Pricebook2Id,RecordTypeDevName__c,RecordTypeName__c FROM Opportunity WHERE Id = :opp.Id LIMIT 1];

     oliList[0].Canale_di_Vendita__c='HW';
/*
     List<BS_UnisciPreventivi.OliWrapper> calculateOli = BS_UnisciPreventivi.calculateOli(oliList, opty);
*/

     BS_UnisciPreventivi.saveOliList(preventiviList, oliList, opty.Id, true);

/*
     BS_UnisciPreventivi.saveOliList(preventiviList, oliList, opty.Id, true);
*/
     /*opty.Vendita_Diretta__c = true;BICSWITCHON aggiungere HW*/

     Set<Id> oliListset = new set<id>();
     for(Opportunitylineitem olis: oliList){
      oliListset.add(olis.Id);
     }

/*
     List<OpportunityLineItem> oliListQ = [SELECT Id,validHW__c, Product2Id, Product2.Name, Quantity, Promozione__c, Promozione__r.Name, PrezzoNetto__c, UnitPrice, PrezzoPreventivista__c, PrezzoMinimo__c, ScontoPromo__c, ScontoBase__c, ScontoFinale__c, NettoIQ__c, ScontoExtra__c, Recupero__c, ListinoGG__c, PrezzoPromozione__c, CostoGGAnagraficaPromo__c, CreatoDaWizard__c, MargineGG__c, Canvass__c, validVD__c,*/
/* Opportunity.Vendita_Diretta__c, BICSWITCHON aggiungere HW*//*
OpportunityId,Opportunity.Abilitazione_Canale__c, OliType__c, TotaleTrasformazione__c,  PricebookEntryId, Product2.RecordType.Name, ScontoVD1__c FROM OpportunityLineItem WHERE ID in :oliListset];
*/

     BS_UnisciPreventivi.popolaScontoBase(articolo,opty);



     OpportunityLineItem opply = new OpportunityLineItem();
     opply.OliType__c = 'NoPrezzoNetto';
     opply.OpportunityId = opty.Id;
     opply.Product2Id = articolo.id;
     opply.CreatoDaWizard__c = true;
     opply.Quantity = 1;
     opply.UnitPrice = 0;
     opply.ListinoGG__c = 0;
     opply.PrezzoMinimo__c = false;
     opply.PricebookEntryId = pbeCS.Id;
     opply.PrezzoPreventivista__c = 0;
     opply.ScontoPromo__c = 0;
     opply.FasciaGG__c = 10;
     opply.ScontoMedioGG__c = 10;
     opply.OliByPrev__c = '-';
     insert opply;
     Z_Righe_MDN__c Rmdn = new Z_Righe_MDN__c();
     Rmdn.Name = 'Test';
     Rmdn.Trattativa__c = trat.Id;
     Rmdn.Z_Prodotto__c =articolo.Id;
     Rmdn.PesoFatturatoTarget__c = opply.Id+'|1';
     Test.stopTest();
    /* insert Rmdn;

     BS_UnisciPreventivi.verifyCanvass(offList);

     List<OpportunityLineItem> oliList2 = BS_UnisciPreventivi.oliCreation(preventiviList, verifyCanvass, true, opty.Id,false);

     *//*List<OpportunityLineItem> oliLista = BS_UnisciPreventivi.saveOliList(preventiviList,oliList2,  opty.Id, false);*//*
     List<OpportunityLineItem> listaoli = [SELECT Id, Product2Id, Product2.Name, Quantity, Promozione__c,Canale_di_Vendita__c, OpportunityId,Promozione__r.Name, PrezzoNetto__c, UnitPrice, PrezzoPreventivista__c, PrezzoMinimo__c, ScontoPromo__c, ScontoBase__c, ScontoFinale__c, NettoIQ__c, ScontoExtra__c, Recupero__c, ListinoGG__c, PrezzoPromozione__c, CostoGGAnagraficaPromo__c, CreatoDaWizard__c, MargineGG__c, Canvass__c, validVD__c, validHW__c,Opportunity.Abilitazione_Canale__c,*//*Opportunity.Vendita_Diretta__c, BICSWITCHON aggiungere HW*//* OliType__c, TotaleTrasformazione__c,  PricebookEntryId, Product2.RecordType.Name, ScontoVD1__c FROM OpportunityLineItem ];

     Map<Id,List<OpportunityLineItem>> oliMap = new Map<Id, List<OpportunityLineItem>>();
     oliMap.put(opty.Id,listaoli);


     BS_UnisciPreventivi.getCanali('VD/HW');
     BS_UnisciPreventivi.oliFromRigheMDN(trat.Opportunita__c);
*/



    }

    static testMethod void BS_UnisciPreventiviMethod4() {
     Utility__c utCS = Utility__c.getInstance();
     utCS.NegoziazioneReportLink__c = 'testName';

     Id pricebookId = Test.getStandardPricebookId();

     /*Pricebook2 newprice = new Pricebook2();
     newprice.Name = Cost.LISTINO_RR+'%';
     newprice.IsActive = true;
     insert newprice;

     Opportunity opp = TestMethod_Data.createOptyNew2('Qualifica', 'Sell out', 'Famiglia');
     opp.Pricebook2Id = pricebookId;

     Account acc = [SELECT Id, Z_MacroCat__c, Z_Stato_Fatt__c, Z_IdCliente__c, Z_Partita_IVA__c, Z_Codice_Fiscale__c FROM Account Where Id =: opp.AccountId];

     acc.Z_Da_Prospect__c = true;
     acc.Z_Codice_Servizi__c= '12345';
     acc.Name = 'b';
     acc.Z_Partita_IVA__c = '10991860155';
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
     acc.Z_MacroCat__c = 'GG';
     acc.Z_Stato_Fatt__c=false;
     acc.Z_IdCliente__c='9999-000';
     acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
     acc.sede_invio_NC__c = true;//BICSWITCHON
     acc.sede_invio_extrasconto__c = true;//BICSWITCHON
     update acc;

     //opp.Cantiere_Nazione__c = 'IT';
     insert opp;

     Z_Listino__c listino = new Z_Listino__c();
     listino.Name='RR-Test';
     listino.Z_Listino__c=newprice.Id;//pricebookId;
     insert listino;*/
     Opportunity opp = [SELECT Id,RecordTypeDevName__c,Area__c,AccountId FROM Opportunity limit 1];
     Trattativa__c trat = [SELECT Id, Tipo_Trattativa__c, Fase__c FROM Trattativa__c limit 1];

     Z_Offerta__c off = new Z_Offerta__c();
     off.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
     off.Name = System.currentTimeMillis()+'-001';
     off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
     off.Z_Normativa__c='Test';
     off.Opportunity__c = opp.Id;
     insert off;



     /* List<RecordType> listRt = [SELECT Id FROM RecordType WHERE sObjectType='Trattativa__c'];

      //Creo la Trattativa
      Trattativa__c trat = new Trattativa__c()F;
      trat.Fase__c = '03';
      trat.Famiglia_Articolo__c='Articolo';
      trat.Tipo_Trattativa__c = '03';
      trat.Modalita_Recupero__c='MR04';
      trat.Canale__c='Sell In';
      trat.Descrizione__c='Test';
      trat.Cliente__c= acc.Id;
      trat.Motivo_Spesa__c='27';
      trat.Anno_Dal__c='2019';
      trat.Anno_Al__c='2020';
      trat.Mese_Al__c='11';
      trat.Mese_Dal__c='11';
      trat.RecordTypeId=listRt[0].Id;
      trat.GG_Punto_Vendita__c = acc.Id;
      trat.Sede_Invio_MO_NC__c = acc.Id;

      Date dtToday 	= Date.today();
      Date dtFrom		= dtToday.addDays(-3);
      Date dtTo		= dtToday.addDays(10);
      trat.Periodo_Dal__c = dtFrom;
      trat.Periodo_Al__c = dtTo;

      insert trat;*/

     Z_Gruppo_offerta__c gruppo = new Z_Gruppo_offerta__c();
     gruppo.Name = 'Test';
     gruppo.Z_Offerta__c=off.Id;
     gruppo.Z_QuadroMontatoCablato__c=false;
     gruppo.Z_Quantita__c=1;
     insert gruppo;

     Z_Gruppo_offerta__c gruppo2 = new Z_Gruppo_offerta__c();
     gruppo2.Name = 'Test2';
     gruppo2.Z_Offerta__c=off.Id;
     gruppo2.Z_QuadroMontatoCablato__c=true;
     gruppo2.Z_Quantita__c=1;
     insert gruppo2;

     /*
     Z_Gruppo_offerta__c gruppo2 = new Z_Gruppo_offerta__c();
     gruppo2.Name = 'Test2';
     gruppo2.Z_Offerta__c=off.Id;
     gruppo2.Z_Quantita__c=1;
     insert gruppo2;
     */


     Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Squadra').getRecordTypeId();

     //Creazione di un prodotto di tipo Macrofamiglia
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
     sottogruppo.FamigliaNegoziazione__c = gruppop.Id;
     //insert sottogruppo;



     //Creazione di un gruppo
     Product2 prodotto2 = new Product2();
     prodotto2.Name = 'SICUREZZA';
     prodotto2.IsActive = squadra.IsActive;
     prodotto2.ProductCode = 'CIV.-20-1';
     prodotto2.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
     prodotto2.Z_Macrofamiglia__c = macrofamiglia.id;
     prodotto2.Z_Squadra__c = squadra.id;
     //insert prodotto2;
     insert new List<Product2>{sottogruppo,prodotto2};
     //Creazione di un sottogruppo
     Product2 articolo2 = new Product2();
     articolo2.Name = 'My Sottogruppoe';
     articolo2.IsActive = gruppop.IsActive;
     articolo2.ProductCode = 'CIV.-20-1-1';
     articolo2.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
     articolo2.Z_Macrofamiglia__c = macrofamiglia.id;
     articolo2.Z_Squadra__c = squadra.id;
     articolo2.Z_Gruppo__c = gruppop.id;
     articolo2.Z_MDN__c = trat.Tipo_Trattativa__c;
     articolo2.FamigliaNegoziazione__c = prodotto2.Id;
     //insert articolo2;

     //Creazione di un articolo
     Product2 articolo = new Product2();
     articolo.Name = 'My Articolo';
     articolo.ProductCode = '12345';
     articolo.IsActive = sottogruppo.IsActive;
     //articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO; //BICSWITCHON
     articolo.Z_Macrofamiglia__c = macrofamiglia.id;
     articolo.Z_Gruppo__c = gruppop.id;
     articolo.Z_Squadra__c = squadra.id;
     articolo.Z_Sottogruppo__c = sottogruppo.id;
     articolo.Z_MDN__c = trat.Tipo_Trattativa__c;

     //insert articolo;

     //Creazione di un articolo
     Product2 articolocs = new Product2();
     articolocs.Name = 'My Articolos';
     articolocs.ProductCode = '78907';
     articolocs.IsActive = sottogruppo.IsActive;
     articolocs.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
     articolocs.Z_Macrofamiglia__c = macrofamiglia.id;
     articolocs.Z_Gruppo__c = gruppop.id;
     articolocs.Z_Squadra__c = squadra.id;
     articolocs.Z_Sottogruppo__c = sottogruppo.id;
     articolocs.Z_MDN__c = trat.Tipo_Trattativa__c;

     //insert articolocs;
     insert new List<Product2>{articolo2,articolo,articolocs};
     utCS.IdQMC__c = articolocs.Id;
     update utCS;

     List<PricebookEntry> pblist = new List<PricebookEntry>();

     PricebookEntry pbeCS = new PricebookEntry();
     pbeCS.IsActive = articolocs.IsActive;
     pbeCS.Pricebook2Id = pricebookId;
     pbeCS.Product2Id = articolocs.Id;
     pbeCS.UnitPrice = 0;
     pblist.add(pbeCS);
     //BICSWITCHON
     /*PricebookEntry pbeStandard = new PricebookEntry();
     pbeStandard.IsActive = articolo.IsActive;
     pbeStandard.Pricebook2Id = pricebookId;
     pbeStandard.Product2Id =String.valueOf(articolo.Id).substring(0, 15);
     pbeStandard.UnitPrice = 0;
     pblist.add(pbeStandard);

     PricebookEntry pbeStandard1 = new PricebookEntry();
     pbeStandard1.IsActive = gruppop.IsActive;
     pbeStandard1.Pricebook2Id = pricebookId;
     pbeStandard1.Product2Id = String.valueOf(gruppop.Id).substring(0, 15);
     pbeStandard1.UnitPrice = 0;
     pblist.add(pbeStandard1);

     PricebookEntry pbeStandard2 = new PricebookEntry();
     pbeStandard2.IsActive = macrofamiglia.IsActive;
     pbeStandard2.Pricebook2Id = pricebookId;
     pbeStandard2.Product2Id = String.valueOf(macrofamiglia.Id).substring(0, 15);
     pbeStandard2.UnitPrice = 0;
     pblist.add(pbeStandard2);

     PricebookEntry pbeStandard3 = new PricebookEntry();
     pbeStandard3.IsActive = sottogruppo.IsActive;
     pbeStandard3.Pricebook2Id = pricebookId;
     pbeStandard3.Product2Id = String.valueOf(sottogruppo.Id).substring(0, 15);
     pbeStandard3.UnitPrice = 0;
     pblist.add(pbeStandard3);

     PricebookEntry pbeStandard4 = new PricebookEntry();
     pbeStandard4.IsActive = squadra.IsActive;
     pbeStandard4.Pricebook2Id = pricebookId;
     pbeStandard4.Product2Id = String.valueOf(squadra.Id).substring(0, 15);
     pbeStandard4.UnitPrice = 0;

     pblist.add(pbeStandard4);*/
     insert pblist;

     // Create a custom price book
     Pricebook2 customPB = new Pricebook2(Name='Custom Pricebook', isActive=true);
     insert customPB;

     // 2. Insert a price book entry with a custom price.
     List<PricebookEntry> customList = new List<PricebookEntry>();
     PricebookEntry customPrice = new PricebookEntry(
             Pricebook2Id = customPB.Id, Product2Id = articolo.Id,
             UnitPrice = 12000, IsActive = true);
     customList.add(customPrice);

     //BICSWITCHON
     /*PricebookEntry customPrices = new PricebookEntry(
             Pricebook2Id = customPB.Id, Product2Id = squadra.Id,
             UnitPrice = 12000, IsActive = true);
     customList.add(customPrices);
     PricebookEntry customPriceg = new PricebookEntry(
             Pricebook2Id = customPB.Id, Product2Id = gruppop.Id,
             UnitPrice = 12000, IsActive = true);
     customList.add(customPriceg);
     PricebookEntry customPricesot = new PricebookEntry(
             Pricebook2Id = customPB.Id, Product2Id = sottogruppo.Id,
             UnitPrice = 12000, IsActive = true);
     customList.add(customPricesot);
     PricebookEntry customPricemacro = new PricebookEntry(
             Pricebook2Id = customPB.Id, Product2Id = macrofamiglia.Id,
             UnitPrice = 12000, IsActive = true);
     customList.add(customPricemacro);
     PricebookEntry customPricecs = new PricebookEntry(
             Pricebook2Id = customPB.Id, Product2Id = articolocs.Id,
             UnitPrice = 12000, IsActive = true);
     customList.add(customPricecs);*/


     insert customList;

     Campaign camp = TestMethod_Data.createCampaign();
     camp.Name = 'myname 1';


     insert camp;
     /*
     SELECT Id, Product2Id, Product2.Z_ScontoGGMedio__c, Product2.Z_Sconto_listino_GG__c, Product2.Z_Squadra__c, Product2.Z_Squadra__r.ProductCode, Product2.Z_Macrofamiglia__c, Product2.Z_Macrofamiglia__r.ProductCode,Product2.ProductCode,Product2.Name FROM PricebookEntry WHERE Product2Id IN: productsId AND Pricebook2Id = :opty.Pricebook2Id
     */
     /*PricebookEntry pbentry = new PricebookEntry();
     pbentry.IsActive = gruppop.IsActive;
     pbentry.Pricebook2Id = newprice.Id;
     pbentry.Product2Id = gruppop.Id;
     pbentry.UnitPrice = 0;
     insert pbentry;*/
     List<Z_RigaOfferta__c> righeList = new List<Z_RigaOfferta__c>();
     Z_RigaOfferta__c riga = new Z_RigaOfferta__c();
     riga.Promozione__c = camp.id;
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
     riga.Z_PrezzoListinoFisso__c = 100;
     riga.Z_PrezzoUnitarioVariabile__c = 100;
     riga.Canvass__c	= false;
     riga.Importato__c	= false;
     riga.PrezzoMinimo__c	= false;
     riga.Prezzo_Netto__c	= false;
     riga.recuperaPL__c	= false;
     riga.Z_AumentoCostoNONBT__c	= 10.0;
     riga.Z_CostoManodoperaSTC__c	= 37.0;
     riga.Z_CostoManodopera__c	= 37.0;
     riga.Z_CostoUdM__c	= 0.0;
     riga.Z_Costo__c	= 0.63;
     riga.Z_ElaborazioneRisolutore__c	= false;
     riga.Z_ListinoGG_Fisso__c	= 8.0;
     riga.Z_ListinoGG_Var__c	= 0.0;
     riga.Z_Maggiorazione__c	= false;
     riga.Z_Marchio__c=	'LG';
     riga.Z_MargineMedioGG__c	= 0.0;
     riga.Z_NON_BT_LG__c	= 'No';
     riga.Z_NoPrezzoListinoGG__c	= false;
     riga.Z_NoPrezzoListino__c	= false;
     riga.Z_ProductFamily__c= 	'1';
     riga.Z_QMC_AumentoBT1__c= 	43.0;
     riga.Z_QMC_AumentoBT2__c= 	0.0;
     riga.Z_QMC_AumentoLG1__c= 	43.0;
     riga.Z_QMC_AumentoLG2__c= 	0.0;
     riga.Z_QMC_AumentoMontaggio1__c	= 43.0;
     riga.Z_QMC_AumentoMontaggio2__c= 	10.0;
     riga.Z_QMC_AumentoNONBT1__c= 	80.0;
     riga.Z_QMC_AumentoNONBT2__c= 	0.0;
     riga.Z_QMC_ScontoBT1__c= 	45.0;
     riga.Z_QMC_ScontoBT2__c=	0.0;
     riga.Z_QMC_ScontoBT3__c=	0.0;
     riga.Z_QMC_ScontoLG1__c=	35.0;
     riga.Z_QMC_ScontoLG2__c=	0.0;
     riga.Z_QMC_ScontoLG3__c=	0.0;
     riga.Z_QtaMinAcq__c	= 1;
     riga.Z_ScontoBase__c=	40.0;
     riga.Z_ScontoMedioGG__c=	51.0;
     riga.Z_Sconto__c=	58.82;
     riga.Z_TempoMontaggio__c	=0.0;
     righeList.add(riga);

     Z_rigaOfferta__c rigaa = new Z_rigaOfferta__c();
     rigaa.Promozione__c = camp.id;
     rigaa.Z_GruppOfferta__c = gruppo.Id;
     rigaa.Z_Offerta__c=off.Id;
     rigaa.Z_Prodotto__c=articolo2.Id;
     rigaa.Z_NON_BT_LG__c='No';
     rigaa.Z_Quantity__c=2;
     rigaa.Z_PrezzoCommerciale__c=10;
     rigaa.Z_PrezzoVendita__c=10;
     rigaa.Z_MargineMedioGG__c=0.3;
     rigaa.Z_QtaMinAcq__c=1;
     rigaa.Z_ScontoCommerciale__c=0.3;
     rigaa.Z_NonFornibile__c=true;
     rigaa.Z_DimA__c=1;
     rigaa.Z_DimB__c=1;
     rigaa.Z_DimC__c=1;
     rigaa.Z_DimU__c=1;
     rigaa.Z_PrezzoListinoFisso__c = 100;
     rigaa.Z_PrezzoUnitarioVariabile__c = 100;
     rigaa.Canvass__c	= false;
     rigaa.Importato__c	= false;
     rigaa.PrezzoMinimo__c	= false;
     rigaa.Prezzo_Netto__c	= false;
     rigaa.recuperaPL__c	= false;
     rigaa.Z_AumentoCostoNONBT__c	= 10.0;
     rigaa.Z_CostoManodoperaSTC__c	= 37.0;
     rigaa.Z_CostoManodopera__c	= 37.0;
     rigaa.Z_CostoUdM__c	= 0.0;
     rigaa.Z_Costo__c	= 0.63;
     rigaa.Z_ElaborazioneRisolutore__c	= false;
     rigaa.Z_ListinoGG_Fisso__c	= 8.0;
     rigaa.Z_ListinoGG_Var__c	= 0.0;
     rigaa.Z_Maggiorazione__c	= false;
     rigaa.Z_Marchio__c=	'LG';
     rigaa.Z_MargineMedioGG__c	= 0.0;
     rigaa.Z_NON_BT_LG__c	= 'No';
     rigaa.Z_NoPrezzoListinoGG__c	= false;
     rigaa.Z_NoPrezzoListino__c	= false;
     rigaa.Z_ProductFamily__c= 	'1';
     rigaa.Z_QMC_AumentoBT1__c= 	43.0;
     rigaa.Z_QMC_AumentoBT2__c= 	0.0;
     rigaa.Z_QMC_AumentoLG1__c= 	43.0;
     rigaa.Z_QMC_AumentoLG2__c= 	0.0;
     rigaa.Z_QMC_AumentoMontaggio1__c	= 43.0;
     rigaa.Z_QMC_AumentoMontaggio2__c= 	10.0;
     rigaa.Z_QMC_AumentoNONBT1__c= 	80.0;
     rigaa.Z_QMC_AumentoNONBT2__c= 	0.0;
     rigaa.Z_QMC_ScontoBT1__c= 	45.0;
     rigaa.Z_QMC_ScontoBT2__c=	0.0;
     rigaa.Z_QMC_ScontoBT3__c=	0.0;
     rigaa.Z_QMC_ScontoLG1__c=	35.0;
     rigaa.Z_QMC_ScontoLG2__c=	0.0;
     rigaa.Z_QMC_ScontoLG3__c=	0.0;
     rigaa.Z_QtaMinAcq__c	= 1;
     rigaa.Z_ScontoBase__c=	40.0;
     rigaa.Z_ScontoMedioGG__c=	51.0;
     rigaa.Z_Sconto__c=	58.82;
     rigaa.Z_TempoMontaggio__c	=0.0;
     righeList.add(rigaa);

     Z_RigaOfferta__c riga1 = new Z_RigaOfferta__c();
     riga1.Promozione__c = camp.id;
     riga1.Z_GruppOfferta__c = gruppo.Id;
     riga1.Z_Offerta__c=off.Id;
     riga1.Z_Prodotto__c=articolo.Id;
     riga1.Z_NON_BT_LG__c='No';
     riga1.Z_Quantity__c=2;
     riga1.Z_PrezzoCommerciale__c=10;
     riga1.Z_PrezzoVendita__c=10;
     riga1.Z_MargineMedioGG__c=0.3;
     riga1.Z_QtaMinAcq__c=1;
     riga1.Z_ScontoCommerciale__c=0.3;
     riga1.Z_NonFornibile__c=true;
     riga1.Z_DimA__c=1;
     riga1.Z_DimB__c=1;
     riga1.Z_DimC__c=1;
     riga1.Z_DimU__c=1;
     riga1.Z_PrezzoListinoFisso__c = 100;
     riga1.Z_PrezzoUnitarioVariabile__c = 100;
     riga1.Canvass__c	= false;
     riga1.Importato__c	= false;
     riga1.PrezzoMinimo__c	= false;
     riga1.Prezzo_Netto__c	= false;
     riga1.recuperaPL__c	= false;
     riga1.Z_AumentoCostoNONBT__c	= 10.0;
     riga1.Z_CostoManodoperaSTC__c	= 37.0;
     riga1.Z_CostoManodopera__c	= 37.0;
     riga1.Z_CostoUdM__c	= 0.0;
     riga1.Z_Costo__c	= 0.63;
     riga1.Z_ElaborazioneRisolutore__c	= false;
     riga1.Z_ListinoGG_Fisso__c	= 8.0;
     riga1.Z_ListinoGG_Var__c	= 0.0;
     riga1.Z_Maggiorazione__c	= false;
     riga1.Z_Marchio__c=	'LG';
     riga1.Z_MargineMedioGG__c	= 0.0;
     riga1.Z_NON_BT_LG__c	= 'No';
     riga1.Z_NoPrezzoListinoGG__c	= false;
     riga1.Z_NoPrezzoListino__c	= false;
     riga1.Z_ProductFamily__c= 	'1';
     riga1.Z_QMC_AumentoBT1__c= 	43.0;
     riga1.Z_QMC_AumentoBT2__c= 	0.0;
     riga1.Z_QMC_AumentoLG1__c= 	43.0;
     riga1.Z_QMC_AumentoLG2__c= 	0.0;
     riga1.Z_QMC_AumentoMontaggio1__c	= 43.0;
     riga1.Z_QMC_AumentoMontaggio2__c= 	10.0;
     riga1.Z_QMC_AumentoNONBT1__c= 	80.0;
     riga1.Z_QMC_AumentoNONBT2__c= 	0.0;
     riga1.Z_QMC_ScontoBT1__c= 	45.0;
     riga1.Z_QMC_ScontoBT2__c=	0.0;
     riga1.Z_QMC_ScontoBT3__c=	0.0;
     riga1.Z_QMC_ScontoLG1__c=	35.0;
     riga1.Z_QMC_ScontoLG2__c=	0.0;
     riga1.Z_QMC_ScontoLG3__c=	0.0;
     riga1.Z_QtaMinAcq__c	= 1;
     riga1.Z_ScontoBase__c=	40.0;
     riga1.Z_ScontoMedioGG__c=	51.0;
     riga1.Z_Sconto__c=	58.82;
     riga1.Z_TempoMontaggio__c	=0.0;
     righeList.add(riga1);

     Z_RigaOfferta__c riga2 = new Z_RigaOfferta__c();
     riga2.Promozione__c = camp.id;
     riga2.Z_GruppOfferta__c = gruppo.Id;
     riga2.Z_Offerta__c=off.Id;
     riga2.Z_Prodotto__c=articolo.Id;
     riga2.Z_NON_BT_LG__c='No';
     riga2.Z_Quantity__c=2;
     riga2.Z_PrezzoCommerciale__c=10;
     riga2.Z_PrezzoVendita__c=10;
     riga2.Z_MargineMedioGG__c=0.3;
     riga2.Z_QtaMinAcq__c=1;
     riga2.Z_ScontoCommerciale__c=0.3;
     riga2.Z_NonFornibile__c=true;
     riga2.Z_DimA__c=1;
     riga2.Z_DimB__c=1;
     riga2.Z_DimC__c=1;
     riga2.Z_DimU__c=1;
     riga2.Z_PrezzoListinoFisso__c = 100;
     riga2.Z_PrezzoUnitarioVariabile__c = 100;
     riga2.Canvass__c	= false;
     riga2.Importato__c	= false;
     riga2.PrezzoMinimo__c	= false;
     riga2.Prezzo_Netto__c	= true;
     riga2.recuperaPL__c	= false;
     riga2.Z_AumentoCostoNONBT__c	= 10.0;
     riga2.Z_CostoManodoperaSTC__c	= 37.0;
     riga2.Z_CostoManodopera__c	= 37.0;
     riga2.Z_CostoUdM__c	= 0.0;
     riga2.Z_Costo__c	= 0.63;
     riga2.Z_ElaborazioneRisolutore__c	= false;
     riga2.Z_ListinoGG_Fisso__c	= 8.0;
     riga2.Z_ListinoGG_Var__c	= 0.0;
     riga2.Z_Maggiorazione__c	= false;
     riga2.Z_Marchio__c=	'LG';
     riga2.Z_MargineMedioGG__c	= 0.0;
     riga2.Z_NON_BT_LG__c	= 'No';
     riga2.Z_NoPrezzoListinoGG__c	= false;
     riga2.Z_NoPrezzoListino__c	= false;
     riga2.Z_ProductFamily__c= 	'1';
     riga2.Z_QMC_AumentoBT1__c= 	43.0;
     riga2.Z_QMC_AumentoBT2__c= 	0.0;
     riga2.Z_QMC_AumentoLG1__c= 	43.0;
     riga2.Z_QMC_AumentoLG2__c= 	0.0;
     riga2.Z_QMC_AumentoMontaggio1__c	= 43.0;
     riga2.Z_QMC_AumentoMontaggio2__c= 	10.0;
     riga2.Z_QMC_AumentoNONBT1__c= 	80.0;
     riga2.Z_QMC_AumentoNONBT2__c= 	0.0;
     riga2.Z_QMC_ScontoBT1__c= 	45.0;
     riga2.Z_QMC_ScontoBT2__c=	0.0;
     riga2.Z_QMC_ScontoBT3__c=	0.0;
     riga2.Z_QMC_ScontoLG1__c=	35.0;
     riga2.Z_QMC_ScontoLG2__c=	0.0;
     riga2.Z_QMC_ScontoLG3__c=	0.0;
     riga2.Z_QtaMinAcq__c	= 1;
     riga2.Z_ScontoBase__c=	40.0;
     riga2.Z_ScontoMedioGG__c=	51.0;
     riga2.Z_Sconto__c=	58.82;
     riga2.Z_TempoMontaggio__c	=0.0;
     righeList.add(riga2);

     Z_RigaOfferta__c riga3 = new Z_RigaOfferta__c();
     riga3.Promozione__c = camp.id;
     riga3.Z_GruppOfferta__c = gruppo2.Id;
     riga3.Z_Offerta__c=off.Id;
     riga3.Z_Prodotto__c=articolo.Id;
     riga3.Z_NON_BT_LG__c='No';
     riga3.Z_Quantity__c=2;
     riga3.Z_PrezzoCommerciale__c=10;
     riga3.Z_PrezzoVendita__c=10;
     riga3.Z_MargineMedioGG__c=0.3;
     riga3.Z_QtaMinAcq__c=1;
     riga3.Z_ScontoCommerciale__c=0.3;
     riga3.Z_NonFornibile__c=true;
     riga3.Z_DimA__c=1;
     riga3.Z_DimB__c=1;
     riga3.Z_DimC__c=1;
     riga3.Z_DimU__c=1;
     riga3.Z_PrezzoListinoFisso__c = 100;
     riga3.Z_PrezzoUnitarioVariabile__c = 100;
     riga3.Canvass__c	= false;
     riga3.Importato__c	= false;
     riga3.PrezzoMinimo__c	= false;
     riga3.Prezzo_Netto__c	= false;
     riga3.recuperaPL__c	= false;
     riga3.Z_AumentoCostoNONBT__c	= 10.0;
     riga3.Z_CostoManodoperaSTC__c	= 37.0;
     riga3.Z_CostoManodopera__c	= 37.0;
     riga3.Z_CostoUdM__c	= 0.0;
     riga3.Z_Costo__c	= 0.63;
     riga3.Z_ElaborazioneRisolutore__c	= false;
     riga3.Z_ListinoGG_Fisso__c	= 8.0;
     riga3.Z_ListinoGG_Var__c	= 0.0;
     riga3.Z_Maggiorazione__c	= false;
     riga3.Z_Marchio__c=	'LG';
     riga3.Z_MargineMedioGG__c	= 0.0;
     riga3.Z_NON_BT_LG__c	= 'No';
     riga3.Z_NoPrezzoListinoGG__c	= false;
     riga3.Z_NoPrezzoListino__c	= false;
     riga3.Z_ProductFamily__c= 	'1';
     riga3.Z_QMC_AumentoBT1__c= 	43.0;
     riga3.Z_QMC_AumentoBT2__c= 	0.0;
     riga3.Z_QMC_AumentoLG1__c= 	43.0;
     riga3.Z_QMC_AumentoLG2__c= 	0.0;
     riga3.Z_QMC_AumentoMontaggio1__c	= 43.0;
     riga3.Z_QMC_AumentoMontaggio2__c= 	10.0;
     riga3.Z_QMC_AumentoNONBT1__c= 	80.0;
     riga3.Z_QMC_AumentoNONBT2__c= 	0.0;
     riga3.Z_QMC_ScontoBT1__c= 	45.0;
     riga3.Z_QMC_ScontoBT2__c=	0.0;
     riga3.Z_QMC_ScontoBT3__c=	0.0;
     riga3.Z_QMC_ScontoLG1__c=	35.0;
     riga3.Z_QMC_ScontoLG2__c=	0.0;
     riga3.Z_QMC_ScontoLG3__c=	0.0;
     riga3.Z_QtaMinAcq__c	= 1;
     riga3.Z_ScontoBase__c=	40.0;
     riga3.Z_ScontoMedioGG__c=	51.0;
     riga3.Z_Sconto__c=	58.82;
     riga3.Z_TempoMontaggio__c	=0.0;
     righeList.add(riga3);

     insert righeList;

     //29/11/2016:ABorsani:bypassa controllo embargo nazione
     //Test_RichiestaPrev.prepareNation();

     User us = TestMethod_Data.createUser();
     us.ProfileId = UserInfo.getProfileId();

     system.runAs(us){

      //Creazione custom setting Richiesta Preventivo
      TestMethod_Data.createRichPrevCustomSetting();
     }

     List<Z_Gruppo_offerta__c> listGrp 	= new List<Z_Gruppo_offerta__c>();
     List<Z_RigaOfferta__c> listRigaOff	= [SELECT Prezzo_Netto__c, Z_PrezzoListino__c, Z_TotaleListino__c, Z_TotaleVendita__c, Id, Name, Z_GruppOfferta__r.Z_QuadroMontatoCablato__c, Canvass__c, Z_CodiceProdotto__c, Z_Offerta__r.Name,  Z_Offerta__r.NegoziatoAdArticoli__c, Z_Offerta__r.Z_Prezzo_Minimo__c, Z_Prodotto__r.Name, Z_Prodotto__c, Z_Offerta__c, Promozione__c, Z_Quantity__c, FamigliaNegoziazioneSottogruppo__c, Promozione__r.Prezzo_Netto__c, Promozione__r.Prezzo_Netto_GG__c, Promozione__r.Extra_Promo__c, MacroFamigliaName__c, Z_Offerta__r.Opportunity__r.Area__c, PrezzoPromo__c, Z_PrezzoVendita__c, Z_ListinoGG__c, /*Z_GruppOfferta__r.Z_QDR__c,*/ GeneratedOliType__c/*, Z_Offerta__r.Opportunity__r.Vendita_Diretta__c BICSWITCHON aggiungere HW*/,Z_Offerta__r.Opportunity__r.Abilitazione_Canale__c FROM Z_RigaOfferta__c  WHERE id in  :righeList];


     List<Z_Offerta__c> offList =[SELECT Name, Z_NomeUnivoco__c, Z_Preventivista__c, NegoziatoAdArticoli__c, Z_Preventivista__r.Name, Z_Stato__c, Sincronizzato__c, OliCreationInProgress__c, (SELECT id from Righe_offerta__r) FROM Z_Offerta__c where id = :off.Id];


     List<ConfigurationObject__c> configurazioniList = new List<ConfigurationObject__c>();


     ConfigurationObject__c confObject4 = new ConfigurationObject__c();
     confObject4.Macrofamiglia__c= 'CIV.';
     confObject4.Area__c = 'M1';
     confObject4.ScontoBase__c =  10;
     confObject4.ScontoMedioGG__c =  10;


     configurazioniList.add(confObject4);

     insert configurazioniList;



     Opportunity opty = [SELECT Id, OliCreationInProgress__c, Account.Z_IDCliente__c, Abilitazione_Canale__c, /*Vendita_Diretta__c, BICSWITCHON aggiungere HW*/ Area__c, Pricebook2Id FROM Opportunity WHERE Id = :opp.Id LIMIT 1];

     BS_UnisciPreventivi.initialOliList(opty.Id);
     BS_UnisciPreventivi.retrieveReportLink();
     List<Z_Offerta__c> preventiviList = BS_UnisciPreventivi.preventiviList(opty.Id);
     List<Z_RigaOfferta__c> verifyCanvass = BS_UnisciPreventivi.verifyCanvass(preventiviList);

     // verifyCanvass

     //List<Integer> countOLI = BS_UnisciPreventivi.countOLI(preventiviList);

     List<OpportunityLineItem> oliList = BS_UnisciPreventivi.oliCreationCore(preventiviList, verifyCanvass, false, opty.Id,false);

     //BICSWITCHON
     Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
     co.Z_Oggetto__c =  'Z_Codice_Cliente_Bic_Esic__c';
     co.Z_Ultimo_Utilizzato__c = 23;
     insert co;
     Account acc = [SELECT id FROM Account LIMIT 1];
     Test.startTest();
     Z_Codice_Cliente_Bic_Esic__c listBicEsic = new Z_Codice_Cliente_Bic_Esic__c();
     listBicEsic.Id_Account__c = acc.Id;
     listBicEsic.Z_Codice_Cliente_Bic__c = '111111-001';
     listBicEsic.Z_Codice_Cliente_Esic__c = '1111-001';
     listBicEsic.Z_Flag_Obsoleto_Esic__c = false;
     listBicEsic.Z_Canale__c	 = 'HW';
     listBicEsic.Z_Sigla__c = 'HVD';
     insert listBicEsic;

     opty = [SELECT Id,Name,Codice_Opportunita__c, OliCreationInProgress__c, Account.Z_IDCliente__c, Abilitazione_Canale__c,Regione__c,CondizioneFissaCampagna__c, /*Vendita_Diretta__c, BICSWITCHON aggiungere HW*/ Area__c, Pricebook2Id,RecordTypeName__c,RecordTypeDevName__c FROM Opportunity WHERE Id = :opp.Id LIMIT 1];

     oliList[0].Canale_di_Vendita__c='HW';
     List<BS_UnisciPreventivi.OliWrapper> calculateOli = BS_UnisciPreventivi.calculateOli(oliList, opty, JSON.serialize(oliList));

     BS_UnisciPreventivi.saveOliList(preventiviList, oliList, opty.Id, true);

     //BS_UnisciPreventivi.saveOliList(preventiviList, oliList, opty.Id, true);
     /*opty.Vendita_Diretta__c = true;BICSWITCHON aggiungere HW*/

     Set<Id> oliListset = new set<id>();
     for(Opportunitylineitem olis: oliList){
      oliListset.add(olis.Id);
     }

     List<OpportunityLineItem> oliListQ = [SELECT Id,validHW__c, Product2Id, Product2.Name, Quantity, Promozione__c, Promozione__r.Name, PrezzoNetto__c, UnitPrice, PrezzoPreventivista__c, PrezzoMinimo__c, ScontoPromo__c, ScontoBase__c, ScontoFinale__c, NettoIQ__c, ScontoExtra__c, Recupero__c, ListinoGG__c, PrezzoPromozione__c, CostoGGAnagraficaPromo__c, CreatoDaWizard__c, MargineGG__c, Canvass__c, validVD__c,/* Opportunity.Vendita_Diretta__c, BICSWITCHON aggiungere HW*/OpportunityId,Opportunity.Abilitazione_Canale__c, OliType__c, TotaleTrasformazione__c,  PricebookEntryId, Product2.RecordType.Name, ScontoVD1__c FROM OpportunityLineItem WHERE ID in :oliListset];



     //BS_UnisciPreventivi.upsertOli(oliListQ, opty);

     BS_UnisciPreventivi.popolaScontoBase(articolo,opty);


     //bicswitchon

     /*BS_UnisciPreventivi.calculateOli(oliListQ, opty);*/



     OpportunityLineItem opply = new OpportunityLineItem();
     opply.OliType__c = 'NoPrezzoNetto';
     opply.OpportunityId = opty.Id;
     opply.Product2Id = articolo.id;
     opply.CreatoDaWizard__c = true;
     opply.Quantity = 1;
     opply.UnitPrice = 0;
     opply.ListinoGG__c = 0;
     opply.PrezzoMinimo__c = false;
     opply.PricebookEntryId = pbeCS.Id;
     opply.PrezzoPreventivista__c = 0;
     opply.ScontoPromo__c = 0;
     opply.FasciaGG__c = 10;
     opply.ScontoMedioGG__c = 10;
     opply.OliByPrev__c = preventiviList[0].Id+'-';
     /*insert opply;*/

     OpportunityLineItem opply1 = new OpportunityLineItem();
     opply1.OliType__c = 'NoPrezzoNetto';
     opply1.OpportunityId = opty.Id;
     opply1.Product2Id = articolo.id;
     opply1.CreatoDaWizard__c = true;
     opply1.Quantity = 1;
     opply1.UnitPrice = 0;
     opply1.ListinoGG__c = 0;
     opply1.PrezzoMinimo__c = false;
     opply1.PricebookEntryId = pbeCS.Id;
     opply1.PrezzoPreventivista__c = 0;
     opply1.ScontoPromo__c = 0;
     opply1.FasciaGG__c = 10;
     opply1.ScontoMedioGG__c = 10;
     opply1.OliByPrev__c = preventiviList[0].Id+'-';
     /*insert opply1;*/
     insert new List<OpportunityLineItem>{opply,opply1};

     trat = [SELECT Id, Tipo_Trattativa__c, Fase__c FROM Trattativa__c limit 1];
     System.debug('trattativa 1 '+ trat);
     Z_Righe_MDN__c Rmdn = new Z_Righe_MDN__c();
     Rmdn.Name = 'Test';
     Rmdn.Trattativa__c = trat.Id;
     Rmdn.PesoFatturatoTarget__c = trat.Id+'|1;';
     Test.stopTest();
     insert Rmdn;
     BS_UnisciPreventivi.checkTrattativa(preventiviList,opty.Id);

     List<Id> idsProd = new List<Id>();
     idsProd.add(macrofamiglia.Id);
     idsProd.add(articolocs.Id);
     idsProd.add(articolo.Id);
     idsProd.add(articolo2.Id);
     idsProd.add(prodotto2.Id);
     idsProd.add(sottogruppo.Id);
     idsProd.add(gruppop.Id);
     idsProd.add(squadra.Id);
     BS_UnisciPreventivi.popolaScontoBaseGerarchia(idsProd,opp);
    }

    static testMethod void BS_UnisciPreventiviMethod5() {
        Utility__c utCS = Utility__c.getInstance();
        utCS.NegoziazioneReportLink__c = 'testName';

        Id pricebookId = Test.getStandardPricebookId();

        Opportunity opp = [SELECT Id,RecordTypeDevName__c,Area__c,AccountId FROM Opportunity limit 1];
        Trattativa__c trat = [SELECT Id, Tipo_Trattativa__c, Fase__c FROM Trattativa__c limit 1];

        Z_Offerta__c off = new Z_Offerta__c();
        off.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
        off.Name = System.currentTimeMillis()+'-001';
        off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
        off.Z_Normativa__c='Test';
        off.Opportunity__c = opp.Id;
        insert off;

        Z_Gruppo_offerta__c gruppo = new Z_Gruppo_offerta__c();
        gruppo.Name = 'Test';
        gruppo.Z_Offerta__c=off.Id;
        gruppo.Z_QuadroMontatoCablato__c=false;
        gruppo.Z_Quantita__c=1;
        insert gruppo;

        Z_Gruppo_offerta__c gruppo2 = new Z_Gruppo_offerta__c();
        gruppo2.Name = 'Test2';
        gruppo2.Z_Offerta__c=off.Id;
        gruppo2.Z_QuadroMontatoCablato__c=true;
        gruppo2.Z_Quantita__c=1;
        insert gruppo2;

        Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Squadra').getRecordTypeId();

        //Creazione di un prodotto di tipo Macrofamiglia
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
        sottogruppo.FamigliaNegoziazione__c = gruppop.Id;
        insert sottogruppo;



        //Creazione di un gruppo
        Product2 prodotto2 = new Product2();
        prodotto2.Name = 'SICUREZZA';
        prodotto2.IsActive = squadra.IsActive;
        prodotto2.ProductCode = 'CIV.-20-1';
        prodotto2.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
        prodotto2.Z_Macrofamiglia__c = macrofamiglia.id;
        prodotto2.Z_Squadra__c = squadra.id;
        insert prodotto2;

        //Creazione di un sottogruppo
        Product2 articolo2 = new Product2();
        articolo2.Name = 'My Sottogruppoe';
        articolo2.IsActive = gruppop.IsActive;
        articolo2.ProductCode = 'CIV.-20-1-1';
        articolo2.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
        articolo2.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo2.Z_Squadra__c = squadra.id;
        articolo2.Z_Gruppo__c = gruppop.id;
        articolo2.Z_MDN__c = trat.Tipo_Trattativa__c;
        articolo2.FamigliaNegoziazione__c = prodotto2.Id;
        insert articolo2;

        //Creazione di un articolo
        Product2 articolo = new Product2();
        articolo.Name = 'My Articolo';
        articolo.ProductCode = '12345';
        articolo.IsActive = sottogruppo.IsActive;
        //articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO; //BICSWITCHON
        articolo.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo.Z_Gruppo__c = gruppop.id;
        articolo.Z_Squadra__c = squadra.id;
        articolo.Z_Sottogruppo__c = sottogruppo.id;
        articolo.Z_MDN__c = trat.Tipo_Trattativa__c;

        insert articolo;

        //Creazione di un articolo
        Product2 articolocs = new Product2();
        articolocs.Name = 'My Articolos';
        articolocs.ProductCode = '78907';
        articolocs.IsActive = sottogruppo.IsActive;
        articolocs.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolocs.Z_Macrofamiglia__c = macrofamiglia.id;
        articolocs.Z_Gruppo__c = gruppop.id;
        articolocs.Z_Squadra__c = squadra.id;
        articolocs.Z_Sottogruppo__c = sottogruppo.id;
        articolocs.Z_MDN__c = trat.Tipo_Trattativa__c;

        insert articolocs;

        utCS.IdQMC__c = articolocs.Id;
        update utCS;

        List<PricebookEntry> pblist = new List<PricebookEntry>();

        PricebookEntry pbeCS = new PricebookEntry();
        pbeCS.IsActive = articolocs.IsActive;
        pbeCS.Pricebook2Id = pricebookId;
        pbeCS.Product2Id = articolocs.Id;
        pbeCS.UnitPrice = 0;
        pblist.add(pbeCS);
        insert pblist;

        // Create a custom price book
        Pricebook2 customPB = new Pricebook2(Name='Custom Pricebook', isActive=true);
        insert customPB;

        // 2. Insert a price book entry with a custom price.
        List<PricebookEntry> customList = new List<PricebookEntry>();
        PricebookEntry customPrice = new PricebookEntry(
                Pricebook2Id = customPB.Id, Product2Id = articolo.Id,
                UnitPrice = 12000, IsActive = true);
        customList.add(customPrice);

        insert customList;

        Campaign camp = TestMethod_Data.createCampaign();
        camp.Name = 'myname 1';
        insert camp;

        List<Z_RigaOfferta__c> righeList = new List<Z_RigaOfferta__c>();
        Z_RigaOfferta__c riga = new Z_RigaOfferta__c();
        riga.Promozione__c = camp.id;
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
        riga.Z_PrezzoListinoFisso__c = 100;
        riga.Z_PrezzoUnitarioVariabile__c = 100;
        riga.Canvass__c	= true;
        riga.Importato__c	= false;
        riga.PrezzoMinimo__c	= false;
        riga.Prezzo_Netto__c	= false;
        riga.recuperaPL__c	= false;
        riga.Z_AumentoCostoNONBT__c	= 10.0;
        riga.Z_CostoManodoperaSTC__c	= 37.0;
        riga.Z_CostoManodopera__c	= 37.0;
        riga.Z_CostoUdM__c	= 0.0;
        riga.Z_Costo__c	= 0.63;
        riga.Z_ElaborazioneRisolutore__c	= false;
        riga.Z_ListinoGG_Fisso__c	= 8.0;
        riga.Z_ListinoGG_Var__c	= 0.0;
        riga.Z_Maggiorazione__c	= false;
        riga.Z_Marchio__c=	'LG';
        riga.Z_MargineMedioGG__c	= 0.0;
        riga.Z_NON_BT_LG__c	= 'No';
        riga.Z_NoPrezzoListinoGG__c	= false;
        riga.Z_NoPrezzoListino__c	= false;
        riga.Z_ProductFamily__c= 	'1';
        riga.Z_QMC_AumentoBT1__c= 	43.0;
        riga.Z_QMC_AumentoBT2__c= 	0.0;
        riga.Z_QMC_AumentoLG1__c= 	43.0;
        riga.Z_QMC_AumentoLG2__c= 	0.0;
        riga.Z_QMC_AumentoMontaggio1__c	= 43.0;
        riga.Z_QMC_AumentoMontaggio2__c= 	10.0;
        riga.Z_QMC_AumentoNONBT1__c= 	80.0;
        riga.Z_QMC_AumentoNONBT2__c= 	0.0;
        riga.Z_QMC_ScontoBT1__c= 	45.0;
        riga.Z_QMC_ScontoBT2__c=	0.0;
        riga.Z_QMC_ScontoBT3__c=	0.0;
        riga.Z_QMC_ScontoLG1__c=	35.0;
        riga.Z_QMC_ScontoLG2__c=	0.0;
        riga.Z_QMC_ScontoLG3__c=	0.0;
        riga.Z_QtaMinAcq__c	= 1;
        riga.Z_ScontoBase__c=	40.0;
        riga.Z_ScontoMedioGG__c=	51.0;
        riga.Z_Sconto__c=	58.82;
        riga.Z_TempoMontaggio__c	=0.0;
        righeList.add(riga);

        Z_rigaOfferta__c rigaa = new Z_rigaOfferta__c();
        rigaa.Promozione__c = camp.id;
        rigaa.Z_GruppOfferta__c = gruppo.Id;
        rigaa.Z_Offerta__c=off.Id;
        rigaa.Z_Prodotto__c=articolo2.Id;
        rigaa.Z_NON_BT_LG__c='No';
        rigaa.Z_Quantity__c=2;
        rigaa.Z_PrezzoCommerciale__c=10;
        rigaa.Z_PrezzoVendita__c=10;
        rigaa.Z_MargineMedioGG__c=0.3;
        rigaa.Z_QtaMinAcq__c=1;
        rigaa.Z_ScontoCommerciale__c=0.3;
        rigaa.Z_NonFornibile__c=true;
        rigaa.Z_DimA__c=1;
        rigaa.Z_DimB__c=1;
        rigaa.Z_DimC__c=1;
        rigaa.Z_DimU__c=1;
        rigaa.Z_PrezzoListinoFisso__c = 100;
        rigaa.Z_PrezzoUnitarioVariabile__c = 100;
        rigaa.Canvass__c	= true;
        rigaa.Importato__c	= false;
        rigaa.PrezzoMinimo__c	= false;
        rigaa.Prezzo_Netto__c	= false;
        rigaa.recuperaPL__c	= false;
        rigaa.Z_AumentoCostoNONBT__c	= 10.0;
        rigaa.Z_CostoManodoperaSTC__c	= 37.0;
        rigaa.Z_CostoManodopera__c	= 37.0;
        rigaa.Z_CostoUdM__c	= 0.0;
        rigaa.Z_Costo__c	= 0.63;
        rigaa.Z_ElaborazioneRisolutore__c	= false;
        rigaa.Z_ListinoGG_Fisso__c	= 8.0;
        rigaa.Z_ListinoGG_Var__c	= 0.0;
        rigaa.Z_Maggiorazione__c	= false;
        rigaa.Z_Marchio__c=	'LG';
        rigaa.Z_MargineMedioGG__c	= 0.0;
        rigaa.Z_NON_BT_LG__c	= 'No';
        rigaa.Z_NoPrezzoListinoGG__c	= false;
        rigaa.Z_NoPrezzoListino__c	= false;
        rigaa.Z_ProductFamily__c= 	'1';
        rigaa.Z_QMC_AumentoBT1__c= 	43.0;
        rigaa.Z_QMC_AumentoBT2__c= 	0.0;
        rigaa.Z_QMC_AumentoLG1__c= 	43.0;
        rigaa.Z_QMC_AumentoLG2__c= 	0.0;
        rigaa.Z_QMC_AumentoMontaggio1__c	= 43.0;
        rigaa.Z_QMC_AumentoMontaggio2__c= 	10.0;
        rigaa.Z_QMC_AumentoNONBT1__c= 	80.0;
        rigaa.Z_QMC_AumentoNONBT2__c= 	0.0;
        rigaa.Z_QMC_ScontoBT1__c= 	45.0;
        rigaa.Z_QMC_ScontoBT2__c=	0.0;
        rigaa.Z_QMC_ScontoBT3__c=	0.0;
        rigaa.Z_QMC_ScontoLG1__c=	35.0;
        rigaa.Z_QMC_ScontoLG2__c=	0.0;
        rigaa.Z_QMC_ScontoLG3__c=	0.0;
        rigaa.Z_QtaMinAcq__c	= 1;
        rigaa.Z_ScontoBase__c=	40.0;
        rigaa.Z_ScontoMedioGG__c=	51.0;
        rigaa.Z_Sconto__c=	58.82;
        rigaa.Z_TempoMontaggio__c	=0.0;
        righeList.add(rigaa);

        Z_RigaOfferta__c riga1 = new Z_RigaOfferta__c();
        riga1.Promozione__c = camp.id;
        riga1.Z_GruppOfferta__c = gruppo.Id;
        riga1.Z_Offerta__c=off.Id;
        riga1.Z_Prodotto__c=articolo.Id;
        riga1.Z_NON_BT_LG__c='No';
        riga1.Z_Quantity__c=2;
        riga1.Z_PrezzoCommerciale__c=10;
        riga1.Z_PrezzoVendita__c=10;
        riga1.Z_MargineMedioGG__c=0.3;
        riga1.Z_QtaMinAcq__c=1;
        riga1.Z_ScontoCommerciale__c=0.3;
        riga1.Z_NonFornibile__c=true;
        riga1.Z_DimA__c=1;
        riga1.Z_DimB__c=1;
        riga1.Z_DimC__c=1;
        riga1.Z_DimU__c=1;
        riga1.Z_PrezzoListinoFisso__c = 100;
        riga1.Z_PrezzoUnitarioVariabile__c = 100;
        riga1.Canvass__c	= true;
        riga1.Importato__c	= false;
        riga1.PrezzoMinimo__c	= false;
        riga1.Prezzo_Netto__c	= false;
        riga1.recuperaPL__c	= false;
        riga1.Z_AumentoCostoNONBT__c	= 10.0;
        riga1.Z_CostoManodoperaSTC__c	= 37.0;
        riga1.Z_CostoManodopera__c	= 37.0;
        riga1.Z_CostoUdM__c	= 0.0;
        riga1.Z_Costo__c	= 0.63;
        riga1.Z_ElaborazioneRisolutore__c	= false;
        riga1.Z_ListinoGG_Fisso__c	= 8.0;
        riga1.Z_ListinoGG_Var__c	= 0.0;
        riga1.Z_Maggiorazione__c	= false;
        riga1.Z_Marchio__c=	'LG';
        riga1.Z_MargineMedioGG__c	= 0.0;
        riga1.Z_NON_BT_LG__c	= 'No';
        riga1.Z_NoPrezzoListinoGG__c	= false;
        riga1.Z_NoPrezzoListino__c	= false;
        riga1.Z_ProductFamily__c= 	'1';
        riga1.Z_QMC_AumentoBT1__c= 	43.0;
        riga1.Z_QMC_AumentoBT2__c= 	0.0;
        riga1.Z_QMC_AumentoLG1__c= 	43.0;
        riga1.Z_QMC_AumentoLG2__c= 	0.0;
        riga1.Z_QMC_AumentoMontaggio1__c	= 43.0;
        riga1.Z_QMC_AumentoMontaggio2__c= 	10.0;
        riga1.Z_QMC_AumentoNONBT1__c= 	80.0;
        riga1.Z_QMC_AumentoNONBT2__c= 	0.0;
        riga1.Z_QMC_ScontoBT1__c= 	45.0;
        riga1.Z_QMC_ScontoBT2__c=	0.0;
        riga1.Z_QMC_ScontoBT3__c=	0.0;
        riga1.Z_QMC_ScontoLG1__c=	35.0;
        riga1.Z_QMC_ScontoLG2__c=	0.0;
        riga1.Z_QMC_ScontoLG3__c=	0.0;
        riga1.Z_QtaMinAcq__c	= 1;
        riga1.Z_ScontoBase__c=	40.0;
        riga1.Z_ScontoMedioGG__c=	51.0;
        riga1.Z_Sconto__c=	58.82;
        riga1.Z_TempoMontaggio__c	=0.0;
        righeList.add(riga1);

        Z_RigaOfferta__c riga2 = new Z_RigaOfferta__c();
        riga2.Promozione__c = camp.id;
        riga2.Z_GruppOfferta__c = gruppo.Id;
        riga2.Z_Offerta__c=off.Id;
        riga2.Z_Prodotto__c=articolo.Id;
        riga2.Z_NON_BT_LG__c='No';
        riga2.Z_Quantity__c=2;
        riga2.Z_PrezzoCommerciale__c=10;
        riga2.Z_PrezzoVendita__c=10;
        riga2.Z_MargineMedioGG__c=0.3;
        riga2.Z_QtaMinAcq__c=1;
        riga2.Z_ScontoCommerciale__c=0.3;
        riga2.Z_NonFornibile__c=true;
        riga2.Z_DimA__c=1;
        riga2.Z_DimB__c=1;
        riga2.Z_DimC__c=1;
        riga2.Z_DimU__c=1;
        riga2.Z_PrezzoListinoFisso__c = 100;
        riga2.Z_PrezzoUnitarioVariabile__c = 100;
        riga2.Canvass__c	= true;
        riga2.Importato__c	= false;
        riga2.PrezzoMinimo__c	= false;
        riga2.Prezzo_Netto__c	= true;
        riga2.recuperaPL__c	= false;
        riga2.Z_AumentoCostoNONBT__c	= 10.0;
        riga2.Z_CostoManodoperaSTC__c	= 37.0;
        riga2.Z_CostoManodopera__c	= 37.0;
        riga2.Z_CostoUdM__c	= 0.0;
        riga2.Z_Costo__c	= 0.63;
        riga2.Z_ElaborazioneRisolutore__c	= false;
        riga2.Z_ListinoGG_Fisso__c	= 8.0;
        riga2.Z_ListinoGG_Var__c	= 0.0;
        riga2.Z_Maggiorazione__c	= false;
        riga2.Z_Marchio__c=	'LG';
        riga2.Z_MargineMedioGG__c	= 0.0;
        riga2.Z_NON_BT_LG__c	= 'No';
        riga2.Z_NoPrezzoListinoGG__c	= false;
        riga2.Z_NoPrezzoListino__c	= false;
        riga2.Z_ProductFamily__c= 	'1';
        riga2.Z_QMC_AumentoBT1__c= 	43.0;
        riga2.Z_QMC_AumentoBT2__c= 	0.0;
        riga2.Z_QMC_AumentoLG1__c= 	43.0;
        riga2.Z_QMC_AumentoLG2__c= 	0.0;
        riga2.Z_QMC_AumentoMontaggio1__c	= 43.0;
        riga2.Z_QMC_AumentoMontaggio2__c= 	10.0;
        riga2.Z_QMC_AumentoNONBT1__c= 	80.0;
        riga2.Z_QMC_AumentoNONBT2__c= 	0.0;
        riga2.Z_QMC_ScontoBT1__c= 	45.0;
        riga2.Z_QMC_ScontoBT2__c=	0.0;
        riga2.Z_QMC_ScontoBT3__c=	0.0;
        riga2.Z_QMC_ScontoLG1__c=	35.0;
        riga2.Z_QMC_ScontoLG2__c=	0.0;
        riga2.Z_QMC_ScontoLG3__c=	0.0;
        riga2.Z_QtaMinAcq__c	= 1;
        riga2.Z_ScontoBase__c=	40.0;
        riga2.Z_ScontoMedioGG__c=	51.0;
        riga2.Z_Sconto__c=	58.82;
        riga2.Z_TempoMontaggio__c	=0.0;
        righeList.add(riga2);

        Z_RigaOfferta__c riga3 = new Z_RigaOfferta__c();
        riga3.Promozione__c = camp.id;
        riga3.Z_GruppOfferta__c = gruppo2.Id;
        riga3.Z_Offerta__c=off.Id;
        riga3.Z_Prodotto__c=articolo.Id;
        riga3.Z_NON_BT_LG__c='No';
        riga3.Z_Quantity__c=2;
        riga3.Z_PrezzoCommerciale__c=10;
        riga3.Z_PrezzoVendita__c=10;
        riga3.Z_MargineMedioGG__c=0.3;
        riga3.Z_QtaMinAcq__c=1;
        riga3.Z_ScontoCommerciale__c=0.3;
        riga3.Z_NonFornibile__c=true;
        riga3.Z_DimA__c=1;
        riga3.Z_DimB__c=1;
        riga3.Z_DimC__c=1;
        riga3.Z_DimU__c=1;
        riga3.Z_PrezzoListinoFisso__c = 100;
        riga3.Z_PrezzoUnitarioVariabile__c = 100;
        riga3.Canvass__c	= true;
        riga3.Importato__c	= false;
        riga3.PrezzoMinimo__c	= false;
        riga3.Prezzo_Netto__c	= false;
        riga3.recuperaPL__c	= false;
        riga3.Z_AumentoCostoNONBT__c	= 10.0;
        riga3.Z_CostoManodoperaSTC__c	= 37.0;
        riga3.Z_CostoManodopera__c	= 37.0;
        riga3.Z_CostoUdM__c	= 0.0;
        riga3.Z_Costo__c	= 0.63;
        riga3.Z_ElaborazioneRisolutore__c	= false;
        riga3.Z_ListinoGG_Fisso__c	= 8.0;
        riga3.Z_ListinoGG_Var__c	= 0.0;
        riga3.Z_Maggiorazione__c	= false;
        riga3.Z_Marchio__c=	'LG';
        riga3.Z_MargineMedioGG__c	= 0.0;
        riga3.Z_NON_BT_LG__c	= 'No';
        riga3.Z_NoPrezzoListinoGG__c	= false;
        riga3.Z_NoPrezzoListino__c	= false;
        riga3.Z_ProductFamily__c= 	'1';
        riga3.Z_QMC_AumentoBT1__c= 	43.0;
        riga3.Z_QMC_AumentoBT2__c= 	0.0;
        riga3.Z_QMC_AumentoLG1__c= 	43.0;
        riga3.Z_QMC_AumentoLG2__c= 	0.0;
        riga3.Z_QMC_AumentoMontaggio1__c	= 43.0;
        riga3.Z_QMC_AumentoMontaggio2__c= 	10.0;
        riga3.Z_QMC_AumentoNONBT1__c= 	80.0;
        riga3.Z_QMC_AumentoNONBT2__c= 	0.0;
        riga3.Z_QMC_ScontoBT1__c= 	45.0;
        riga3.Z_QMC_ScontoBT2__c=	0.0;
        riga3.Z_QMC_ScontoBT3__c=	0.0;
        riga3.Z_QMC_ScontoLG1__c=	35.0;
        riga3.Z_QMC_ScontoLG2__c=	0.0;
        riga3.Z_QMC_ScontoLG3__c=	0.0;
        riga3.Z_QtaMinAcq__c	= 1;
        riga3.Z_ScontoBase__c=	40.0;
        riga3.Z_ScontoMedioGG__c=	51.0;
        riga3.Z_Sconto__c=	58.82;
        riga3.Z_TempoMontaggio__c	=0.0;
        righeList.add(riga3);

        insert righeList;

        //29/11/2016:ABorsani:bypassa controllo embargo nazione
        //Test_RichiestaPrev.prepareNation();

        User us = TestMethod_Data.createUser();
        us.ProfileId = UserInfo.getProfileId();

        system.runAs(us){

         //Creazione custom setting Richiesta Preventivo
         TestMethod_Data.createRichPrevCustomSetting();
        }

        List<Z_Gruppo_offerta__c> listGrp 	= new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOff	= [SELECT Prezzo_Netto__c, Z_PrezzoListino__c, Z_TotaleListino__c, Z_TotaleVendita__c, Id, Name, Z_GruppOfferta__r.Z_QuadroMontatoCablato__c, Canvass__c, Z_CodiceProdotto__c, Z_Offerta__r.Name,  Z_Offerta__r.NegoziatoAdArticoli__c, Z_Offerta__r.Z_Prezzo_Minimo__c, Z_Prodotto__r.Name, Z_Prodotto__c, Z_Offerta__c, Promozione__c, Z_Quantity__c, FamigliaNegoziazioneSottogruppo__c, Promozione__r.Prezzo_Netto__c, Promozione__r.Prezzo_Netto_GG__c, Promozione__r.Extra_Promo__c, MacroFamigliaName__c, Z_Offerta__r.Opportunity__r.Area__c, PrezzoPromo__c, Z_PrezzoVendita__c, Z_ListinoGG__c, /*Z_GruppOfferta__r.Z_QDR__c,*/ GeneratedOliType__c/*, Z_Offerta__r.Opportunity__r.Vendita_Diretta__c BICSWITCHON aggiungere HW*/,Z_Offerta__r.Opportunity__r.Abilitazione_Canale__c FROM Z_RigaOfferta__c  WHERE id in  :righeList];


        List<Z_Offerta__c> offList =[SELECT Name, Z_NomeUnivoco__c, Z_Preventivista__c, NegoziatoAdArticoli__c, Z_Preventivista__r.Name, Z_Stato__c, Sincronizzato__c, OliCreationInProgress__c, (SELECT id from Righe_offerta__r) FROM Z_Offerta__c where id = :off.Id];


        List<ConfigurationObject__c> configurazioniList = new List<ConfigurationObject__c>();


        ConfigurationObject__c confObject4 = new ConfigurationObject__c();
        confObject4.Macrofamiglia__c= 'CIV.';
        confObject4.Area__c = 'M1';
        confObject4.ScontoBase__c =  10;
        confObject4.ScontoMedioGG__c =  10;


        configurazioniList.add(confObject4);

        insert configurazioniList;



        Opportunity opty = [SELECT Id, OliCreationInProgress__c, Account.Z_IDCliente__c, Abilitazione_Canale__c, /*Vendita_Diretta__c, BICSWITCHON aggiungere HW*/ Area__c, Pricebook2Id FROM Opportunity WHERE Id = :opp.Id LIMIT 1];

        BS_UnisciPreventivi.initialOliList(opty.Id);
        BS_UnisciPreventivi.retrieveReportLink();
        List<Z_Offerta__c> preventiviList = BS_UnisciPreventivi.preventiviList(opty.Id);
        List<Z_RigaOfferta__c> verifyCanvass = BS_UnisciPreventivi.verifyCanvass(preventiviList);

        // verifyCanvass

        List<Integer> countOLI = BS_UnisciPreventivi.countOLI(preventiviList);

        List<OpportunityLineItem> oliList = BS_UnisciPreventivi.oliCreationCore(preventiviList, verifyCanvass, false, opty.Id,false);
 
 }

    static testMethod void BS_UnisciPreventiviMethod6(){
     Opportunity opp = [SELECT Id, Name, Codice_Opportunita__c,Z_GGRiferimento__r.Z_IDCliente__c FROM Opportunity LIMIT 1];
     Trattativa__c trat = [SELECT Id FROM Trattativa__c LIMIT 1];
     Product2 macrofamiglia = new Product2();
     macrofamiglia.Name = 'My Macrofamiglia';
     macrofamiglia.ProductCode = 'CIV.';
     macrofamiglia.IsActive = true;
     macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
     insert macrofamiglia;
     Id pricebookId = Test.getStandardPricebookId();


     OpportunityLineItem oli = new OpportunityLineItem(
             OpportunityId = opp.Id,
             Quantity = 5,
             PricebookEntryId = [SELECT ID FROM PricebookEntry WHERE Pricebook2Id =:pricebookId LIMIT 1].Id,
             TotalPrice = 120,
             PrezzoNetto__c = true,
             NettoIQ__c=5,
             Product2Id = macrofamiglia.Id
     );
     insert oli;
     Z_Righe_MDN__c Rmdn = new Z_Righe_MDN__c();
     Rmdn.Name = 'Test';
     Rmdn.Trattativa__c = trat.Id;
     Rmdn.PesoFatturatoTarget__c = oli.Id+'|1;';
     insert Rmdn;

     BS_UnisciPreventivi.getUtility();
     BS_UnisciPreventivi.oliFromRigheMDN(opp.Id);
     BS_UnisciPreventivi.retrieveOpportunity(opp.Id);
     BS_UnisciPreventivi.getCanali('VD');
     List<OpportunityLineItem> oliList = new List<OpportunityLineItem>();
     oliList.add(oli);
     Map<Id,String> prodIdSquadraProductCode = new Map<Id,String>();
     prodIdSquadraProductCode.put(macrofamiglia.Id, macrofamiglia.ProductCode);
     BS_UnisciPreventivi.ricalcolaScontiVenditaAlBancoPromo(oliList,prodIdSquadraProductCode,opp,'VD');
     BS_UnisciPreventivi.enableButton();
    }
}