@isTest
public class TEST_ArticoliMO_Trigger {
	@isTest
    public static void Test(){

        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;

        Account acc1 = new Account();
        acc1.Z_Da_Prospect__c = true;
        acc1.Z_Codice_Servizi__c= '12345';
        acc1.Z_Descrizione_Nazione__c = nazione.Id;
        acc1.Z_Stato_Fatt__c = true;
        acc1.Name = 'b';
        acc1.Z_Partita_IVA__c = '09315660960';
        acc1.Z_Codice_Fiscale__c = 'GGLLRT84E13M089P';
        acc1.BillingStreet = 'VIA PROVA 27';
        acc1.BillingCity = 'VARESE';
        acc1.BillingPostalCode = '21100';
        acc1.BillingState = 'VA';
        acc1.BillingCountry = 'IT';
        acc1.Z_CAP_Sede_Legale__c = '21019';
        acc1.Z_Localita_sede_legale__c = 'VARESE';
        acc1.Z_Provincia_sede_legale__c = 'VA';
        acc1.BillingCountry = 'IT';
        acc1.Z_Macrocategoria__c = 'ST';
        acc1.Z_Stato_Fatt__c = false;
        acc1.Z_MacroCat__c='GG';
        acc1.Z_Sede_Principale__c=true;
        acc1.Z_IDCliente__c = '001-01';
        insert acc1;
        Opportunity opp = TestMethod_Data.createOptyNew('Negoziazione', 'Sell out', 'Famiglia');
        insert opp;        
        Utility__c utCS = Utility__c.getInstance();

        Pricebook2 newprice = new Pricebook2();
        newprice.Name = Cost.LISTINO_RR+'%';
        newprice.IsActive = true;
        insert newprice;
        
        Z_Listino__c listino = new Z_Listino__c();
        listino.Name='RR-Test';
        listino.Z_Listino__c=newprice.Id;//Test.getStandardPricebookId();
        insert listino;
        
        Z_Offerta__c off = new Z_Offerta__c();
        off.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
        off.Name = System.currentTimeMillis()+'-001';
        off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
        off.Z_Normativa__c='Test';
        off.Opportunity__c = opp.Id;
        insert off;
        
        
        List<Z_Listino__c> listExt = new List<Z_Listino__c>();

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE sObjectType='Trattativa__c'];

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

        Test.startTest();

        //Creo la Trattativa
        Trattativa__c trat = new Trattativa__c();
        trat.Fase__c = '03';
        trat.Famiglia_Articolo__c='Articolo';
        trat.Tipo_Trattativa__c = '03';
        trat.Modalita_Recupero__c='MR04';
        trat.Canale__c='Sell In';
        trat.Descrizione__c='Test';
        trat.Cliente__c= acc1.Id;
        trat.GG_Punto_Vendita__c = acc1.Id;
        trat.Sede_Invio_MO_NC__c = acc1.Id;
        trat.Motivo_Spesa__c='27';
        trat.Anno_Dal__c='2019';
        trat.Anno_Al__c='2020';
        trat.Mese_Al__c='11';
        trat.Mese_Dal__c='11';
        trat.RecordTypeId=listRt[0].Id;
        trat.CampaignId__c = camp.Id;/*'70157000001dbWfAAI'*/
        Date dtToday1 	= Date.today();
        Date dtFrom		= dtToday1.addDays(-3);
        Date dtTo		= dtToday1.addDays(10);
        trat.Periodo_Dal__c = dtFrom;
        trat.Periodo_Al__c = dtTo;
        insert trat;
        
        Z_Gruppo_offerta__c gruppo = new Z_Gruppo_offerta__c();
        gruppo.Name = 'Test';
        gruppo.Z_Offerta__c=off.Id;
        gruppo.Z_QuadroMontatoCablato__c=true;
        gruppo.Z_Quantita__c=1;
        insert gruppo;
        
        Z_Gruppo_offerta__c gruppo2 = new Z_Gruppo_offerta__c();
        gruppo2.Name = 'Test2';
        gruppo2.Z_Offerta__c=off.Id;
        gruppo2.Z_Quantita__c=1;
        insert gruppo2;
       
        
        Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Squadra').getRecordTypeId();
        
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
        
        PricebookEntry pbentry = new PricebookEntry();
        pbentry.IsActive = articolo.IsActive;
        pbentry.Pricebook2Id = newprice.Id;
        pbentry.Product2Id = articolo.Id;
        pbentry.UnitPrice = 0;
        insert pbentry;
        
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
        
        
       	Z_Righe_MDN__c mdnRighe = new Z_Righe_MDN__c();
        mdnRighe.Name = 'righe';
        mdnRighe.Z_Trattativa__c = opp.Id;
        mdnRighe.Trattativa__c = trat.Id;
        mdnRighe.Z_Prodotto__c = articolo.Id;
        mdnRighe.Z_GG_Rif__c = opp.AccountId;
        mdnRighe.Z_Contributo__c = 200;
		mdnRighe.Z_NC_Oneshot__c = 'causale';
        insert mdnRighe;
        
        
        
        Z_Articoli_MO__c artPrev = new Z_Articoli_MO__c();
        artPrev.Z_Righe_MDN__c = mdnRighe.Id;
        artPrev.Trattativa__c = trat.Id;
        artPrev.Z_Prodotto__c = articolo.Id;
        artPrev.Name = 'Rmdn.Z_Prodotto__r.Name';
        artPrev.Z_Prezzo_listino_RR__c = 10;
        artPrev.Z_ScontoMO__c = 10; 
        
        
        /*Test.startTest();*/
        insert artPrev;
        VariabiliStatiche.runSelezioneArticoliMO = true;
        
        Test.stopTest();
    }
    @isTest
    public static void Test2_runClonazione(){
		//VariabiliStatiche.runClonazione = true;
        //VariabiliStatiche.runSelezioneArticoliMO = true;
        
        Opportunity opp = TestMethod_Data.createOptyNew('Negoziazione', 'Sell out', 'Famiglia');
        insert opp;
        Account acc = [SELECT Id, Z_Flag_Consorzio__c FROM Account WHERE Id = :opp.AccountId];
        acc.Z_Flag_Consorzio__c = true;
        update acc;
        Utility__c utCS = Utility__c.getInstance();

        Pricebook2 newprice = new Pricebook2();
        newprice.Name = Cost.LISTINO_RR+'%';
        newprice.IsActive = true;
        insert newprice;
        
        Z_Listino__c listino = new Z_Listino__c();
        listino.Name='RR-Test';
        listino.Z_Listino__c=newprice.Id;//Test.getStandardPricebookId();
        insert listino;
        
        Z_Offerta__c off = new Z_Offerta__c();
        off.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
        off.Name = System.currentTimeMillis()+'-001';
        off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
        off.Z_Normativa__c='Test';
        off.Opportunity__c = opp.Id;
        insert off;
        
        
        List<Z_Listino__c> listExt = new List<Z_Listino__c>();

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE sObjectType='Trattativa__c'];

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
        Test.startTest();

        Trattativa__c trat = new Trattativa__c();
        trat.Fase__c = '03';
        trat.Famiglia_Articolo__c='Articolo';
        trat.Tipo_Trattativa__c = '03';
        trat.Modalita_Recupero__c='MR04';
        trat.Canale__c='Sell In';
        trat.Descrizione__c='Test';
        trat.Cliente__c=opp.AccountId;
        trat.Motivo_Spesa__c='27';
        trat.Anno_Dal__c='2019';
        trat.Anno_Al__c='2020';
        trat.Mese_Al__c='11';
        trat.Mese_Dal__c='11';
        trat.RecordTypeId=listRt[0].Id;
        trat.CampaignId__c = camp.Id;//'70157000001dbWfAAI'
        Date dtToday1 	= Date.today();
        Date dtFrom		= dtToday1.addDays(-3);
        Date dtTo		= dtToday1.addDays(10);
        trat.Periodo_Dal__c = dtFrom;
        trat.Periodo_Al__c = dtTo;
        insert trat;
        
        Z_Gruppo_offerta__c gruppo = new Z_Gruppo_offerta__c();
        gruppo.Name = 'Test';
        gruppo.Z_Offerta__c=off.Id;
        gruppo.Z_QuadroMontatoCablato__c=true;
        gruppo.Z_Quantita__c=1;
        insert gruppo;
        
        Z_Gruppo_offerta__c gruppo2 = new Z_Gruppo_offerta__c();
        gruppo2.Name = 'Test2';
        gruppo2.Z_Offerta__c=off.Id;
        gruppo2.Z_Quantita__c=1;
        insert gruppo2;
       
        
        Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Squadra').getRecordTypeId();
        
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
        
        PricebookEntry pbentry = new PricebookEntry();
        pbentry.IsActive = articolo.IsActive;
        pbentry.Pricebook2Id = newprice.Id;
        pbentry.Product2Id = articolo.Id;
        pbentry.UnitPrice = 0;
        insert pbentry;
        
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
        
       	Z_Righe_MDN__c mdnRighe = new Z_Righe_MDN__c();
        mdnRighe.Name = 'Record di sistema (NON CANCELLARE)';
        mdnRighe.Z_Trattativa__c = opp.Id;
        mdnRighe.Trattativa__c = trat.Id;
        mdnRighe.Z_Prodotto__c = articolo.Id;
        mdnRighe.Z_GG_Rif__c = opp.AccountId;
        mdnRighe.Z_Contributo__c = 200;
		mdnRighe.Z_NC_Oneshot__c = 'causale';
        insert mdnRighe;
        
        
        
        Z_Articoli_MO__c artPrev = new Z_Articoli_MO__c();
        artPrev.Z_Righe_MDN__c = mdnRighe.Id;
        artPrev.Trattativa__c = trat.Id;
        artPrev.Z_Prodotto__c = articolo.Id;
        artPrev.Name = 'Rmdn.Z_Prodotto__r.Name';
        artPrev.Z_Prezzo_listino_RR__c = 10;
        artPrev.Z_ScontoMO__c = 10; 
        
        
        /*Test.startTest();*/
        insert artPrev;
        
        
        Test.stopTest();
    }
    @isTest
    public static void Test3_runSelezioneArticoliMO(){
	VariabiliStatiche.runSelezioneArticoliMO = true;
        
        
        Opportunity opp = TestMethod_Data.createOptyNew('Negoziazione', 'Sell out', 'Famiglia');
        insert opp;
        Account acc = [SELECT Id, Z_Flag_Consorzio__c FROM Account WHERE Id = :opp.AccountId];
        acc.Z_Flag_Consorzio__c = true;
        update acc;
        Utility__c utCS = Utility__c.getInstance();

        
        
        Pricebook2 newprice = new Pricebook2();
        newprice.Name = Cost.LISTINO_RR+'%';
        newprice.IsActive = true;
        insert newprice;
        
        Z_Listino__c listino = new Z_Listino__c();
        listino.Name='RR-Test';
        listino.Z_Listino__c=newprice.Id;//Test.getStandardPricebookId();
        insert listino;
        
        Z_Offerta__c off = new Z_Offerta__c();
        off.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
        off.Name = System.currentTimeMillis()+'-001';
        off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
        off.Z_Normativa__c='Test';
        off.Opportunity__c = opp.Id;
        insert off;
        
        
        List<Z_Listino__c> listExt = new List<Z_Listino__c>();

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE sObjectType='Trattativa__c'];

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
        Test.startTest();
        //Creo la Trattativa
        Trattativa__c trat = new Trattativa__c();
        trat.Fase__c = '03';
        trat.Famiglia_Articolo__c='Articolo';
        trat.Tipo_Trattativa__c = '03';
        trat.Modalita_Recupero__c='MR04';
        trat.Canale__c='Sell In';
        trat.Descrizione__c='Test';
        trat.Cliente__c=opp.AccountId;
        trat.Motivo_Spesa__c='27';
        trat.Anno_Dal__c='2019';
        trat.Anno_Al__c='2020';
        trat.Mese_Al__c='11';
        trat.Mese_Dal__c='11';
        trat.RecordTypeId=listRt[0].Id;
        trat.CampaignId__c = camp.Id; //'70157000001dbWfAAI'
        Date dtToday1 	= Date.today();
        Date dtFrom		= dtToday1.addDays(-3);
        Date dtTo		= dtToday1.addDays(10);
        trat.Periodo_Dal__c = dtFrom;
        trat.Periodo_Al__c = dtTo;
        insert trat;
        
        Z_Gruppo_offerta__c gruppo = new Z_Gruppo_offerta__c();
        gruppo.Name = 'Test';
        gruppo.Z_Offerta__c=off.Id;
        gruppo.Z_QuadroMontatoCablato__c=true;
        gruppo.Z_Quantita__c=1;
        insert gruppo;
        
        Z_Gruppo_offerta__c gruppo2 = new Z_Gruppo_offerta__c();
        gruppo2.Name = 'Test2';
        gruppo2.Z_Offerta__c=off.Id;
        gruppo2.Z_Quantita__c=1;
        insert gruppo2;
       
        
        Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Squadra').getRecordTypeId();
        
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
        
        PricebookEntry pbentry = new PricebookEntry();
        pbentry.IsActive = articolo.IsActive;
        pbentry.Pricebook2Id = newprice.Id;
        pbentry.Product2Id = articolo.Id;
        pbentry.UnitPrice = 0;
        insert pbentry;
        
        
        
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
        
        
       	Z_Righe_MDN__c mdnRighe = new Z_Righe_MDN__c();
        mdnRighe.Name = 'Record di sistema (NON CANCELLARE)';
        mdnRighe.Z_Trattativa__c = opp.Id;
        mdnRighe.Trattativa__c = trat.Id;
        mdnRighe.Z_Prodotto__c = articolo.Id;
        mdnRighe.Z_GG_Rif__c = opp.AccountId;
        mdnRighe.Z_Contributo__c = 200;
		mdnRighe.Z_NC_Oneshot__c = 'causale';
        insert mdnRighe;
        
        
        
        Z_Articoli_MO__c artPrev = new Z_Articoli_MO__c();
        artPrev.Z_Righe_MDN__c = mdnRighe.Id;
        artPrev.Trattativa__c = trat.Id;
        artPrev.Z_Prodotto__c = articolo.Id;
        artPrev.Name = 'Rmdn.Z_Prodotto__r.Name';
        artPrev.Z_Prezzo_listino_RR__c = 10;
        artPrev.Z_ScontoMO__c = 10; 
        
        
/*
        Test.startTest();
*/
        insert artPrev;
        
        
        Test.stopTest();
    }
}