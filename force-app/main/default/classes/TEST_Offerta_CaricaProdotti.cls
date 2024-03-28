@IsTest
public class TEST_Offerta_CaricaProdotti {
	/*@isTest
    public static void Test01(){
        //Offerta_CaricaProdotti.fakeTest();
    }*/
    
//	@isTest(seeAllData=true)
	public static void Offerta_CaricaProd(){
		//Test_RichiestaPrev.prepareNation();
		/*Offerta_CaricaProdotti.fakeTest();
		List<Z_Preventivista__c> listPrev= TestMethod_Data.createPreventivisti();
		insert listPrev;

		List<Product2> listProd1 = new List<Product2>();
		List<Product2> listProd2 = new List<Product2>();
		List<Product2> listProd3 = new List<Product2>();
		List<Product2> listProd4 = new List<Product2>();
		List<Product2> listProd5 = new List<Product2>();

		TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);
		List<Product2> listArt = new List<Product2>{listProd5[0],listProd5[100],listProd5[120],listProd5[150]};

		List<Product2> listAllArt = new List<Product2>();
		listAllArt.addAll(listProd1);
		listAllArt.addAll(listProd2);
		listAllArt.addAll(listProd3);
		listAllArt.addAll(listProd4);
		listAllArt.addAll(listProd5);

		List<Z_Listino__c> listExtStd 	= new List<Z_Listino__c>();
    	List<Pricebook2> listPbStd 		= new List<Pricebook2>();
		TestMethod_Data.createListinoStandardEstensione(listExtStd, listPbStd);

		List<Z_Listino__c> listExt = new List<Z_Listino__c>();
    	List<Pricebook2> listPb = new List<Pricebook2>();
		TestMethod_Data.createListinoEstensione(Cost.Listino_RR,listExt, listPb);


		Z_Offerta__c off 					= new Z_Offerta__c();
		List<Z_Gruppo_offerta__c> listGrp 	= new List<Z_Gruppo_offerta__c>();
		List<Z_RigaOfferta__c> listRigaOff	= new List<Z_RigaOfferta__c>();
		TestMethod_Data.createOfferta(off, listGrp, listRigaOff, listArt, listExt[0]);

		Z_Offerta__c offZucc					= new Z_Offerta__c();
		List<Z_Gruppo_offerta__c> listGrpZucc 	= new List<Z_Gruppo_offerta__c>();
		List<Z_RigaOfferta__c> listRigaOffZucc	= new List<Z_RigaOfferta__c>();
		TestMethod_Data.createOfferta('Zucchini Italia',offZucc, listGrpZucc, listRigaOffZucc, listArt, listExt[0]);

		List<Pricebook2> listAllPbs = new List<Pricebook2>();
		listAllPbs.addAll(listPbStd);

		List<Z_Listino__c> listAllEstPbs = new List<Z_Listino__c>();
		listAllEstPbs.addAll(listExtStd);

		Map<Id,Map<Id,PricebookEntry>> mapPbes = new Map<Id,Map<Id,PricebookEntry>>();
		Map<Id,Map<Id,Z_Pricebookentry__c>> mapEstPbes = new Map<Id,Map<Id,Z_Pricebookentry__c>>();

		TestMethod_Data.addProdToListini(listAllArt, listAllPbs, listAllEstPbs, mapPbes, mapEstPbes);
		listAllPbs.clear();
		listAllEstPbs.clear();

		listAllPbs.addAll(listPb);
		listAllEstPbs.addAll(listExt);
		TestMethod_Data.addProdToListini(listAllArt, listAllPbs, listAllEstPbs, mapPbes, mapEstPbes);

		delete [select id from Z_Configuration_File__c];
		TestMethod_Data.createConfigFile();*/

//		Test.startTest();

		/*Test.setCurrentPageReference(new PageReference('/apex/Offerta_CaricaProdotti'));
		Offerta_CaricaProdotti pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(new Z_Offerta__c()));

		pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(off));

		List<Z_Listino__c> listExtGG = new List<Z_Listino__c>();
    	List<Pricebook2> listPbGG = new List<Pricebook2>();
    	TestMethod_Data.createListinoEstensione(Cost.Listino_GG,listExtGG, listPbGG);

		pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(off));

		TestMethod_Data.createMyHomeFile(listArt, pcp.document);
		pcp.importFile();

		pcp.importFile();
		pcp.sistemaSelected = TestMethod_Data.getConfigSistema(Cost.OFFERTA_SOFTWARE_YOUPROJECT).Id;
		pcp.importFile();
		pcp.selectSoftware();
		pcp.importFile();
		pcp.selectSoftware();
		pcp.newGrpOff.Name = 'my Group';
		pcp.gruppoDescr = '';
		pcp.importFile();
		pcp.groupBySelected = pcp.groupByListSelOpt[1].getValue();
		pcp.EnableGrouping();

		TestMethod_Data.createMyHomeFile(listArt, pcp.document);
		pcp.importFile();
		pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(offZucc));
		pcp.groupBySelected = pcp.groupByListSelOpt[0].getValue();
		TestMethod_Data.createPSZFile(listArt, pcp.document);
		pcp.importFile();
		//pcp.chiudiPreventivoSis();
		pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(offZucc));
		pcp.groupBySelected = pcp.groupByListSelOpt[0].getValue();
		TestMethod_Data.createFakePSZFile(pcp.document);
		pcp.importFile();
		pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(offZucc));
		pcp.groupBySelected = pcp.groupByListSelOpt[0].getValue();
		TestMethod_Data.createFakePSZFileSeparator(pcp.document);
		pcp.importFile();
		pcp.document.body=null;
		pcp.importFile();
		pcp.currentGroupSelected = pcp.currentGroupList[1].getValue();
		pcp.selectGroup();
		pcp.currentGroupSelected = pcp.currentGroupList[0].getValue();
		pcp.selectGroup();*/
//		Test.stopTest();
	}


	public static void Offerta_CaricaProd2(){
		//Test_RichiestaPrev.prepareNation();
		/*Offerta_CaricaProdotti.fakeTest();
		List<Z_Preventivista__c> listPrev= TestMethod_Data.createPreventivisti();
		insert listPrev;

		List<Product2> listProd1 = new List<Product2>();
		List<Product2> listProd2 = new List<Product2>();
		List<Product2> listProd3 = new List<Product2>();
		List<Product2> listProd4 = new List<Product2>();
		List<Product2> listProd5 = new List<Product2>();

		TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);
		List<Product2> listArt = new List<Product2>{listProd5[0],listProd5[100],listProd5[120],listProd5[150]};

		List<Product2> listAllArt = new List<Product2>();
		listAllArt.addAll(listProd1);
		listAllArt.addAll(listProd2);
		listAllArt.addAll(listProd3);
		listAllArt.addAll(listProd4);
		listAllArt.addAll(listProd5);

		List<Z_Listino__c> listExtStd 	= new List<Z_Listino__c>();
    	List<Pricebook2> listPbStd 		= new List<Pricebook2>();
		TestMethod_Data.createListinoStandardEstensione(listExtStd, listPbStd);

		List<Z_Listino__c> listExt = new List<Z_Listino__c>();
    	List<Pricebook2> listPb = new List<Pricebook2>();
		TestMethod_Data.createListinoEstensione(Cost.Listino_RR,listExt, listPb);


		Z_Offerta__c off 					= new Z_Offerta__c();
		List<Z_Gruppo_offerta__c> listGrp 	= new List<Z_Gruppo_offerta__c>();
		List<Z_RigaOfferta__c> listRigaOff	= new List<Z_RigaOfferta__c>();
		TestMethod_Data.createOfferta(off, listGrp, listRigaOff, listArt, listExt[0]);

		Z_Offerta__c offZucc					= new Z_Offerta__c();
		List<Z_Gruppo_offerta__c> listGrpZucc 	= new List<Z_Gruppo_offerta__c>();
		List<Z_RigaOfferta__c> listRigaOffZucc	= new List<Z_RigaOfferta__c>();
		TestMethod_Data.createOfferta('Zucchini Italia',offZucc, listGrpZucc, listRigaOffZucc, listArt, listExt[0]);

		List<Pricebook2> listAllPbs = new List<Pricebook2>();
		listAllPbs.addAll(listPbStd);

		List<Z_Listino__c> listAllEstPbs = new List<Z_Listino__c>();
		listAllEstPbs.addAll(listExtStd);

		Map<Id,Map<Id,PricebookEntry>> mapPbes = new Map<Id,Map<Id,PricebookEntry>>();
		Map<Id,Map<Id,Z_Pricebookentry__c>> mapEstPbes = new Map<Id,Map<Id,Z_Pricebookentry__c>>();

		TestMethod_Data.addProdToListini(listAllArt, listAllPbs, listAllEstPbs, mapPbes, mapEstPbes);
		listAllPbs.clear();
		listAllEstPbs.clear();

		listAllPbs.addAll(listPb);
		listAllEstPbs.addAll(listExt);
		TestMethod_Data.addProdToListini(listAllArt, listAllPbs, listAllEstPbs, mapPbes, mapEstPbes);

		delete [select id from Z_Configuration_File__c];
		TestMethod_Data.createConfigFile();*/


		/* */List<Z_Offerta__c> offers = [SELECT Id FROM Z_Offerta__c];
		System.debug(offers);
		Z_Offerta__c off = offers.get(0);
//		Z_Offerta__c offZucc = offers.get(1);
		List<Product2> listArt = [SELECT Id, ProductCode FROM Product2];

		Test.startTest();

		Test.setCurrentPageReference(new PageReference('/apex/Offerta_CaricaProdotti'));
		Offerta_CaricaProdotti pcp = new Offerta_CaricaProdotti(new ApexPages.StandardController(new Z_Offerta__c()));

		pcp = new Offerta_CaricaProdotti(new ApexPages.StandardController(off));

		List<Z_Listino__c> listExtRR = new List<Z_Listino__c>();
    	List<Pricebook2> listPbRR = new List<Pricebook2>();
    	TestMethod_Data.createListinoEstensione(Cost.LISTINO_RR,listExtRR, listPbRR);

		pcp = new Offerta_CaricaProdotti(new ApexPages.StandardController(off));

		TestMethod_Data.createMyHomeFile(listArt, pcp.document);
		pcp.importFile();

		pcp.importFile();
		pcp.sistemaSelected = TestMethod_Data.getConfigSistema(Cost.OFFERTA_SOFTWARE_YOUPROJECT).Id;
		pcp.importFile();
		pcp.selectSoftware();
		pcp.importFile();
		pcp.selectSoftware();
		pcp.newGrpOff.Name = 'my Group';
		pcp.gruppoDescr = '';
		pcp.importFile();
		pcp.groupBySelected = pcp.groupByListSelOpt[1].getValue();
		pcp.EnableGrouping();//*/

		/*TestMethod_Data.createMyHomeFile(listArt, pcp.document);
		pcp.importFile();
		pcp = new Offerta_CaricaProdotti(new ApexPages.StandardController(offZucc));
		pcp.groupBySelected = pcp.groupByListSelOpt[0].getValue();
		TestMethod_Data.createPSZFile(listArt, pcp.document);
		pcp.importFile();
		//pcp.chiudiPreventivoSis();
		pcp = new Offerta_CaricaProdotti(new ApexPages.StandardController(offZucc));
		pcp.groupBySelected = pcp.groupByListSelOpt[0].getValue();
		TestMethod_Data.createFakePSZFile(pcp.document);
		pcp.importFile();
		pcp = new Offerta_CaricaProdotti(new ApexPages.StandardController(offZucc));
		pcp.groupBySelected = pcp.groupByListSelOpt[0].getValue();
		TestMethod_Data.createFakePSZFileSeparator(pcp.document);
		pcp.importFile();
		pcp.document.Body=null;
		pcp.importFile();
		pcp.currentGroupSelected = pcp.currentGroupList[1].getValue();
		pcp.selectGroup();
		pcp.currentGroupSelected = pcp.currentGroupList[0].getValue();
		pcp.selectGroup();
		Test.stopTest();*/
	}

	//@TestSetup
	/*static void generateData(){
		*//*Offerta_CaricaProdotti.fakeTest();*//*
		List<Z_Preventivista__c> listPrev= TestMethod_Data.createPreventivisti();
		insert listPrev;

		List<Product2> listProd1 = new List<Product2>();
		List<Product2> listProd2 = new List<Product2>();
		List<Product2> listProd3 = new List<Product2>();
		List<Product2> listProd4 = new List<Product2>();
		List<Product2> listProd5 = new List<Product2>();

		PRG_RecordTypeID__c prgRT = TestMethod_Data.createPRGRecTypeId();
		insert prgRT;

		TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);
		List<Product2> listArt = new List<Product2>{listProd5[0],listProd5[100],listProd5[120],listProd5[150]};

		List<Product2> listAllArt = new List<Product2>();
		listAllArt.addAll(listProd1);
		listAllArt.addAll(listProd2);
		listAllArt.addAll(listProd3);
		listAllArt.addAll(listProd4);
		listAllArt.addAll(listProd5);

		List<Z_Listino__c> listExtStd 	= new List<Z_Listino__c>();
		List<Pricebook2> listPbStd 		= new List<Pricebook2>();
		TestMethod_Data.createListinoStandardEstensione(listExtStd, listPbStd);

		List<Z_Listino__c> listExt = new List<Z_Listino__c>();
		List<Pricebook2> listPb = new List<Pricebook2>();
		TestMethod_Data.createListinoEstensione(Cost.LISTINO_RR,listExt, listPb);

		Z_Offerta__c off 					= new Z_Offerta__c();
		List<Z_Gruppo_offerta__c> listGrp 	= new List<Z_Gruppo_offerta__c>();
		List<Z_RigaOfferta__c> listRigaOff	= new List<Z_RigaOfferta__c>();
		TestMethod_Data.createOfferta(off, listGrp, listRigaOff, listArt, listExt[0]);

		Z_Offerta__c offZucc					= new Z_Offerta__c();
		List<Z_Gruppo_offerta__c> listGrpZucc 	= new List<Z_Gruppo_offerta__c>();
		List<Z_RigaOfferta__c> listRigaOffZucc	= new List<Z_RigaOfferta__c>();
		TestMethod_Data.createOfferta('Zucchini Italia',offZucc, listGrpZucc, listRigaOffZucc, listArt, listExt[0]);

		List<Pricebook2> listAllPbs = new List<Pricebook2>();
		listAllPbs.addAll(listPbStd);

		List<Z_Listino__c> listAllEstPbs = new List<Z_Listino__c>();
		listAllEstPbs.addAll(listExtStd);

		Map<Id,Map<Id,PricebookEntry>> mapPbes = new Map<Id,Map<Id,PricebookEntry>>();
		Map<Id,Map<Id,Z_PriceBookEntry__c>> mapEstPbes = new Map<Id,Map<Id,Z_PriceBookEntry__c>>();

		TestMethod_Data.addProdToListini(listAllArt, listAllPbs, listAllEstPbs, mapPbes, mapEstPbes);
		listAllPbs.clear();
		listAllEstPbs.clear();

		listAllPbs.addAll(listPb);
		listAllEstPbs.addAll(listExt);
		TestMethod_Data.addProdToListini(listAllArt, listAllPbs, listAllEstPbs, mapPbes, mapEstPbes);

		delete [SELECT Id FROM Z_Configuration_File__c];
		TestMethod_Data.createConfigFile();
	}*/

	@TestSetup
	public static void setupData() {
		VariabiliStatiche.runSalvaRichQuadriCorso = true;
		VariabiliStatiche.stopSalvaRichQuadriCorso = false;
		id standardPricebookId = test.getStandardPricebookId();
		PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
		insert cs;
		Z_Nazione__c nazione = new Z_Nazione__c();
		nazione.Z_Codice__c = 'IT';
		insert nazione;
		Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
		co.Z_Oggetto__c = 'Cliente';
		co.Z_Ultimo_Utilizzato__c = 23;
		insert co;

		Account acc = new Account();
		acc.Z_Da_Prospect__c = true;
		acc.Z_Codice_Servizi__c = '12345';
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
		Test.startTest();
		Opportunity opp = new Opportunity();
		opp.Name = 'Test';
		opp.AccountId = acc.Id;
		opp.DaAssegnare__c = true;
		opp.StageName = 'Qualifica';
		opp.CloseDate = date.today().addDays(1);
		opp.Stato__c = 'Vendita';
		insert opp;

		Pricebook2 newprice = new Pricebook2();
		newprice.Name = Cost.LISTINO_RR + '%';
		newprice.IsActive = true;
		insert newprice;

		Pricebook2 newprice2 = new Pricebook2();
		newprice2.Name = Cost.LISTINO_RR + '%%';
		newprice2.IsActive = true;
		insert newprice2;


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
		squadra.Z_MDN__c = '02';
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
		sottogruppo.Z_MDN__c = '02';
		insert sottogruppo;

		//Creazione di un articolo
		Product2 articolo = new Product2();
		articolo.Name = 'My Articolo';
		articolo.ProductCode = 'BT-V/TESTALETTO/S';
		articolo.IsActive = sottogruppo.IsActive;
		articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
		articolo.Z_Macrofamiglia__c = macrofamiglia.id;
		articolo.Z_Gruppo__c = gruppo.id;
		articolo.Z_Squadra__c = squadra.id;
		articolo.Z_Sottogruppo__c = sottogruppo.id;
		articolo.Z_MDN__c = '02';
		articolo.Z_NON_BT_LG__c = true;
		articolo.Z_Cod_Prod_Tipre__c = 'test';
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


		String pbEstName = 'RR-Test';

		Z_Listino__c listino = new Z_Listino__c();
		listino.Name = pbEstName + '%';
		listino.Z_Listino__c = newprice2.Id;//Test.getStandardPricebookId();
		insert listino;

		Z_Listino__c listino2 = new Z_Listino__c();
		listino2.Name = 'GG-Test';
		listino2.Z_Listino__c = newprice.Id;//Test.getStandardPricebookId();
		insert listino2;

		Offerta__c offCS = new Offerta__c();
		offCS.Z_EnteVarQuadri__c = 'test';
		offCS.Z_CodaPreventivista__c = 'test2';
		insert offCS;

		Z_Offerta__c off = new Z_Offerta__c();

		off.Name = System.currentTimeMillis() + '-001';
		off.Z_Tipo__c = 'Sistemi terziari';
		off.Z_Normativa__c = 'Test old';
		off.Z_Listino__c = listino.Id;
		off.Z_Preventivista__c = UserInfo.getUserId();
		off.Z_StatoRichiestaQuadri__c = 'In Approvazione';
		off.Opportunity__c = opp.Id;
		off.Z_GasMedicali__c = Cost.OFFERTA_GASMED_TESTALETTO;
		off.NegoziazioneAutomatica__c = false;
		off.Z_Stato__c = 'Da revisionare';
		off.Z_ListinoGG__c = listino2.Id;
		insert off;
		Z_Gruppo_offerta__c gruppoOff = new Z_Gruppo_offerta__c();
		gruppoOff.Name = 'Test';
		gruppoOff.Z_Offerta__c = off.Id;
		gruppoOff.Z_QuadroMontatoCablato__c = false;
		gruppoOff.Z_Quantita__c = 1;
		insert gruppoOff;

		Z_RigaOfferta__c riga = new Z_RigaOfferta__c();
		riga.Z_GruppOfferta__c = gruppoOff.Id;
		riga.Z_Offerta__c = off.Id;
		riga.Z_Prodotto__c = articolo.Id;
		riga.Z_NON_BT_LG__c = 'No';
		riga.Z_Quantity__c = 12;
		riga.Z_PrezzoCommerciale__c = 10;
		riga.Z_PrezzoVendita__c = null;
		riga.Z_MargineMedioGG__c = 0.3;
		riga.Z_QtaMinAcq__c = 1;
		riga.Z_ScontoCommerciale__c = 0.3;
		riga.Z_NonFornibile__c = true;
		riga.Z_DimA__c = 1;
		riga.Z_DimB__c = 1;
		riga.Z_DimC__c = 1;
		riga.Z_DimU__c = 1;/*
		riga.GeneratedOliType__c='QMC';*/
		Prodotto__c prodCS = TestMethod_Data.createProdottoCustomSetting(squadra);
		prodCS.Z_CodProdFornitoriFile__c = '#1#';
		prodCS.Z_ProdCodeTestaletto__c = 'BT-V/TESTALETTO/S';
		prodCS.Z_ListFornitori__c = 'RR-%';
		update prodCS;

		insert riga;

		Test.stopTest();

	}

	@IsTest
	public static void test1(){
		Product2 art = [SELECT Id FROM Product2 WHERE Name = 'My Articolo'];
		TestMethod_Data.createConfigFileTestalettoPosiz();
		Z_Configuration_File__c cf = [SELECT Id FROM Z_Configuration_File__c LIMIT 1];
		cf.Z_NumMaxRighe__c = 10;
		cf.Z_CreaNuovoProdotto__c = true;
		cf.Z_Nome_Prodotto_Generico__c = art.Id;
		update cf;
		List<Z_Configuration_Fields_Details__c> cfdList = [SELECT Id FROM Z_Configuration_Fields_Details__c LIMIT 1];
		for(Z_Configuration_Fields_Details__c cdf : cfdList){
			cdf.Z_CampoCorrelato__c = '1';
		}
		update cfdList;
		Z_Offerta__c off = [SELECT Id FROM Z_Offerta__c LIMIT 1];
		Z_Gruppo_offerta__c gruppoOff = [SELECT Id,Name FROM Z_Gruppo_offerta__c LIMIT 1];
		Test.setCurrentPageReference(new PageReference('/apex/Offerta_CaricaProdotti'));
		Offerta_CaricaProdotti pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(off));
		pcp.selectSoftware();
		pcp.EnableGrouping();
		pcp.selectGroup();
		Document doc = new Document();
		doc.Body = Blob.valueOf('Prova\nBT-V/TESTALETTO/S   12345');
		doc.Name = 'myFile.csv';
		pcp.document = doc;
		pcp.newGrpOff = gruppoOff;
		pcp.importFile();
	}

	@IsTest
	public static void test2(){
		Product2 art = [SELECT Id FROM Product2 WHERE Name = 'My Articolo'];
		TestMethod_Data.createConfigFileTestalettoPosiz();
		Z_Configuration_File__c cf = [SELECT Id FROM Z_Configuration_File__c LIMIT 1];
		cf.Z_NumMaxRighe__c = 10;
		cf.Z_CreaNuovoProdotto__c = true;
		cf.Z_Nome_Prodotto_Generico__c = art.Id;
		cf.Z_Tipologia_separazione__c = 'Separatore';
		update cf;
		List<Z_Configuration_Fields_Details__c> cfdList = [SELECT Id FROM Z_Configuration_Fields_Details__c LIMIT 1];
		for(Z_Configuration_Fields_Details__c cdf : cfdList){
			cdf.Z_CampoCorrelato__c = '1';
		}
		update cfdList;
		Z_Offerta__c off = [SELECT Id FROM Z_Offerta__c LIMIT 1];
		Z_Gruppo_offerta__c gruppoOff = [SELECT Id,Name FROM Z_Gruppo_offerta__c LIMIT 1];
		Test.setCurrentPageReference(new PageReference('/apex/Offerta_CaricaProdotti'));
		Offerta_CaricaProdotti pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(off));
		pcp.selectSoftware();
		pcp.EnableGrouping();
		pcp.selectGroup();
		Document doc = new Document();
		doc.Body = Blob.valueOf('Prova\nBT-V/TESTALETTO/S   12345');
		doc.Name = 'myFile.csv';
		pcp.document = doc;
		pcp.newGrpOff = gruppoOff;
		pcp.importFile();
	}

	@IsTest
	public static void test3(){
		Product2 art = [SELECT Id FROM Product2 WHERE Name = 'My Articolo'];
		TestMethod_Data.createConfigFileTestalettoSeparatore();
		Z_Configuration_File__c cf = [SELECT Id FROM Z_Configuration_File__c LIMIT 1];
		cf.Z_NumMaxRighe__c = 10;
		cf.Z_CreaNuovoProdotto__c = true;
		cf.Z_Nome_Prodotto_Generico__c = art.Id;
		cf.Name = 'Testaletto';
		update cf;
		List<Z_Configuration_Fields_Details__c> cfdList = [SELECT Id FROM Z_Configuration_Fields_Details__c LIMIT 1];
		for(Z_Configuration_Fields_Details__c cdf : cfdList){
			cdf.Z_CampoCorrelato__c = '1';
		}
		update cfdList;
		Z_Offerta__c off = [SELECT Id FROM Z_Offerta__c LIMIT 1];
		Z_Gruppo_offerta__c gruppoOff = [SELECT Id,Name FROM Z_Gruppo_offerta__c LIMIT 1];
		Test.setCurrentPageReference(new PageReference('/apex/Offerta_CaricaProdotti'));
		Offerta_CaricaProdotti pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(off));
		pcp.selectSoftware();
		pcp.EnableGrouping();
		pcp.selectGroup();
		Document doc = new Document();
		doc.Body = Blob.valueOf('Prova\nBT-V/TESTALETTO/S   12345');
		doc.Name = 'myFile.csv';
		pcp.document = doc;
		pcp.newGrpOff = gruppoOff;
		pcp.importFile();
	}

	@IsTest
	public static void test4(){
		Product2 art = [SELECT Id FROM Product2 WHERE Name = 'My Articolo'];
		TestMethod_Data.createConfigFileTestalettoSeparatore();
		Z_Configuration_File__c cf = [SELECT Id FROM Z_Configuration_File__c LIMIT 1];
		cf.Z_NumMaxRighe__c = 10;
		cf.Z_CreaNuovoProdotto__c = true;
		cf.Z_Nome_Prodotto_Generico__c = art.Id;
		cf.Z_Tipologia_separazione__c = 'Posizionale';
		cf.Name = 'Testaletto';
		update cf;
		List<Z_Configuration_Fields_Details__c> cfdList = [SELECT Id FROM Z_Configuration_Fields_Details__c LIMIT 1];
		for(Z_Configuration_Fields_Details__c cdf : cfdList){
			cdf.Z_CampoCorrelato__c = '1';
			cdf.Z_Posizione_iniziale__c = 0;
			cdf.Z_Lunghezza__c = 17;
		}
		update cfdList;
		Z_Offerta__c off = [SELECT Id FROM Z_Offerta__c LIMIT 1];
		Z_Gruppo_offerta__c gruppoOff = [SELECT Id,Name FROM Z_Gruppo_offerta__c LIMIT 1];
		Test.setCurrentPageReference(new PageReference('/apex/Offerta_CaricaProdotti'));
		Offerta_CaricaProdotti pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(off));
		pcp.selectSoftware();
		pcp.EnableGrouping();
		pcp.selectGroup();
		Document doc = new Document();
		doc.Body = Blob.valueOf('Prova\nBT-V/TESTALETTO/S   12345');
		doc.Name = 'myFile.csv';
		pcp.document = doc;
		pcp.newGrpOff = gruppoOff;
		pcp.importFile();
	}

	@IsTest
	public static void test5(){
		Product2 art = [SELECT Id FROM Product2 WHERE Name = 'My Articolo'];
		TestMethod_Data.createConfigFileTestalettoSeparatore();
		Z_Configuration_File__c cf = [SELECT Id FROM Z_Configuration_File__c LIMIT 1];
		cf.Z_NumMaxRighe__c = 10;
		cf.Z_CreaNuovoProdotto__c = true;
		cf.Z_Nome_Prodotto_Generico__c = art.Id;
		cf.Name = 'Testaletto';
		update cf;
		List<Z_Configuration_Fields_Details__c> cfdList = [SELECT Id FROM Z_Configuration_Fields_Details__c LIMIT 1];
		for(Z_Configuration_Fields_Details__c cdf : cfdList){
			cdf.Z_CampoCorrelato__c = '2';
		}
		update cfdList;
		Z_Offerta__c off = [SELECT Id FROM Z_Offerta__c LIMIT 1];
		Z_Gruppo_offerta__c gruppoOff = [SELECT Id,Name FROM Z_Gruppo_offerta__c LIMIT 1];
		Test.setCurrentPageReference(new PageReference('/apex/Offerta_CaricaProdotti'));
		Offerta_CaricaProdotti pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(off));
		pcp.selectSoftware();
		pcp.EnableGrouping();
		pcp.selectGroup();
		Document doc = new Document();
		doc.Body = Blob.valueOf('Prova\nBT-V/TESTALETTI;12346');
		doc.Name = 'myFile.csv';
		pcp.document = doc;
		pcp.newGrpOff = gruppoOff;
		pcp.importFile();
		pcp.config.Z_PrefissoArt__c='tes';

		pcp.importFile();
	}

	@IsTest
	public static void test6(){
		Product2 art = [SELECT Id FROM Product2 WHERE Name = 'My Articolo'];
		TestMethod_Data.createConfigFileTestalettoSeparatore();
		Z_Configuration_File__c cf = [SELECT Id FROM Z_Configuration_File__c LIMIT 1];
		cf.Z_NumMaxRighe__c = 10;
		cf.Z_CreaNuovoProdotto__c = true;
		cf.Z_Nome_Prodotto_Generico__c = art.Id;
		cf.Name = 'Testaletto';
		update cf;
		List<Z_Configuration_Fields_Details__c> cfdList = [SELECT Id FROM Z_Configuration_Fields_Details__c];
		for(Z_Configuration_Fields_Details__c cdf : cfdList){
			cdf.Z_CampoCorrelato__c = '2';
			cdf.Z_Tipo_campo__c='Prodotto';
		}
		update cfdList;
		Z_Offerta__c off = [SELECT Id FROM Z_Offerta__c LIMIT 1];
		Z_Gruppo_offerta__c gruppoOff = [SELECT Id,Name FROM Z_Gruppo_offerta__c LIMIT 1];
		Test.setCurrentPageReference(new PageReference('/apex/Offerta_CaricaProdotti'));
		Offerta_CaricaProdotti pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(off));
		pcp.selectSoftware();
		pcp.EnableGrouping();
		pcp.selectGroup();
		Document doc = new Document();
		doc.Body = Blob.valueOf('Prova\nBT-V/TESTALETTI;BT-V/TESTALETTO/S');
		doc.Name = 'myFile.csv';
		pcp.document = doc;
		pcp.newGrpOff = gruppoOff;
		pcp.importFile();
	}

	@IsTest
	public static void test7(){
		Product2 art = [SELECT Id FROM Product2 WHERE Name = 'My Articolo'];
		TestMethod_Data.createConfigFileTestalettoSeparatore();
		Z_Configuration_File__c cf = [SELECT Id FROM Z_Configuration_File__c LIMIT 1];
		cf.Z_NumMaxRighe__c = 10;
		cf.Z_CreaNuovoProdotto__c = true;
		cf.Z_Nome_Prodotto_Generico__c = art.Id;
		cf.Name = 'Testaletto';
		update cf;
		List<Z_Configuration_Fields_Details__c> cfdList = [SELECT Id FROM Z_Configuration_Fields_Details__c WHERE Z_Tipo_campo__c='Quantità'];
		for(Z_Configuration_Fields_Details__c cdf : cfdList){
			cdf.Z_CampoCorrelato__c = '2';
			cdf.Z_Tipo_campo__c='Raggruppamento';
		}
		update cfdList;
		Z_Offerta__c off = [SELECT Id FROM Z_Offerta__c LIMIT 1];
		Z_Gruppo_offerta__c gruppoOff = [SELECT Id,Name FROM Z_Gruppo_offerta__c LIMIT 1];
		Test.setCurrentPageReference(new PageReference('/apex/Offerta_CaricaProdotti'));
		Offerta_CaricaProdotti pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(off));
		pcp.selectSoftware();
		pcp.EnableGrouping();
		pcp.selectGroup();
		Document doc = new Document();
		doc.Body = Blob.valueOf('Prova\nBT-V/TESTALETTI;Test');
		doc.Name = 'myFile.csv';
		pcp.document = doc;
		pcp.newGrpOff = gruppoOff;
		pcp.importFile();
	}

	@IsTest
	public static void test8(){
		Product2 art = [SELECT Id FROM Product2 WHERE Name = 'My Articolo'];
		TestMethod_Data.createConfigFileTestalettoSeparatore();
		Z_Configuration_File__c cf = [SELECT Id FROM Z_Configuration_File__c LIMIT 1];
		cf.Z_NumMaxRighe__c = 10;
		cf.Z_CreaNuovoProdotto__c = true;
		cf.Z_Nome_Prodotto_Generico__c = art.Id;
		cf.Name = 'Testaletto';
		update cf;
		List<Z_Configuration_Fields_Details__c> cfdList = [SELECT Id FROM Z_Configuration_Fields_Details__c LIMIT 1];
		for(Z_Configuration_Fields_Details__c cdf : cfdList){
			cdf.Z_CampoCorrelato__c = '2';
			cdf.Z_CampoGruppoOfferta__c=true;
		}
		update cfdList;
		Z_Offerta__c off = [SELECT Id FROM Z_Offerta__c LIMIT 1];
		Z_Gruppo_offerta__c gruppoOff = [SELECT Id,Name FROM Z_Gruppo_offerta__c LIMIT 1];
		Test.setCurrentPageReference(new PageReference('/apex/Offerta_CaricaProdotti'));
		Offerta_CaricaProdotti pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(off));
		pcp.selectSoftware();
		pcp.EnableGrouping();
		pcp.selectGroup();
		Document doc = new Document();
		doc.Body = Blob.valueOf('Prova\nBT-V/TESTALETTI;Test');
		doc.Name = 'myFile.csv';
		pcp.document = doc;
		pcp.newGrpOff = gruppoOff;
		pcp.importFile();
	}

	@IsTest
	public static void test9(){
		Product2 art = [SELECT Id FROM Product2 WHERE Name = 'My Articolo'];
		TestMethod_Data.createConfigFileTestalettoPosiz();
		Z_Configuration_File__c cf = [SELECT Id FROM Z_Configuration_File__c LIMIT 1];
		cf.Z_NumMaxRighe__c = 10;
		cf.Z_CreaNuovoProdotto__c = true;
		cf.Z_Nome_Prodotto_Generico__c = art.Id;
		update cf;
		List<Z_Configuration_Fields_Details__c> cfdList = [SELECT Id FROM Z_Configuration_Fields_Details__c LIMIT 1];
		for(Z_Configuration_Fields_Details__c cdf : cfdList){
			cdf.Z_CampoCorrelato__c = '1';
		}
		update cfdList;
		Z_Offerta__c off = [SELECT Id FROM Z_Offerta__c LIMIT 1];
		Z_Gruppo_offerta__c gruppoOff = [SELECT Id,Name FROM Z_Gruppo_offerta__c LIMIT 1];
		Test.setCurrentPageReference(new PageReference('/apex/Offerta_CaricaProdotti'));
		Offerta_CaricaProdotti pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(off));
		pcp.selectSoftware();
		pcp.EnableGrouping();
		pcp.selectGroup();
		Document doc = new Document();
		doc.Body = Blob.valueOf('Prova\nBT-V/TESTALETTI/S   12345');
		doc.Name = 'myFile.csv';
		pcp.document = doc;
		pcp.newGrpOff = gruppoOff;
		pcp.importFile();
	}

	@IsTest
	public static void test10(){
		Product2 art = [SELECT Id FROM Product2 WHERE Name = 'My Articolo'];
		TestMethod_Data.createConfigFileTestalettoSeparatore();
		Z_Configuration_File__c cf = [SELECT Id FROM Z_Configuration_File__c LIMIT 1];
		cf.Z_NumMaxRighe__c = 10;
		cf.Z_CreaNuovoProdotto__c = true;
		cf.Z_Nome_Prodotto_Generico__c = art.Id;
		cf.Name = 'Testaletto';
		update cf;
		List<Z_Configuration_Fields_Details__c> cfdList = [SELECT Id FROM Z_Configuration_Fields_Details__c LIMIT 1];
		for(Z_Configuration_Fields_Details__c cdf : cfdList){
			cdf.Z_CampoCorrelato__c = '1';
			cdf.Z_Tipo_campo__c = 'Dimensione A';
		}
		update cfdList;
		Z_Offerta__c off = [SELECT Id FROM Z_Offerta__c LIMIT 1];
		Z_Gruppo_offerta__c gruppoOff = [SELECT Id,Name FROM Z_Gruppo_offerta__c LIMIT 1];
		Test.setCurrentPageReference(new PageReference('/apex/Offerta_CaricaProdotti'));
		Offerta_CaricaProdotti pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(off));
		pcp.selectSoftware();
		pcp.EnableGrouping();
		pcp.selectGroup();
		Document doc = new Document();
		doc.Body = Blob.valueOf('Prova\n12345');
		doc.Name = 'myFile.csv';
		pcp.document = doc;
		pcp.newGrpOff = gruppoOff;
		pcp.importFile();
	}

	@IsTest
	public static void test11(){
		Product2 art = [SELECT Id FROM Product2 WHERE Name = 'My Articolo'];
		TestMethod_Data.createConfigFileTestalettoSeparatore();
		Z_Configuration_File__c cf = [SELECT Id FROM Z_Configuration_File__c LIMIT 1];
		cf.Z_NumMaxRighe__c = 10;
		cf.Z_CreaNuovoProdotto__c = true;
		cf.Z_Nome_Prodotto_Generico__c = art.Id;
		cf.Name = 'PSZ';
		update cf;
		List<Z_Configuration_Fields_Details__c> cfdList = [SELECT Id FROM Z_Configuration_Fields_Details__c LIMIT 1];
		for(Z_Configuration_Fields_Details__c cdf : cfdList){
			cdf.Z_CampoCorrelato__c = '1,1';
			cdf.Z_Tipo_campo__c = 'Dimensione A';
		}
		update cfdList;
		Z_Offerta__c off = [SELECT Id FROM Z_Offerta__c LIMIT 1];
		Z_Gruppo_offerta__c gruppoOff = [SELECT Id,Name FROM Z_Gruppo_offerta__c LIMIT 1];
		Test.setCurrentPageReference(new PageReference('/apex/Offerta_CaricaProdotti'));
		Offerta_CaricaProdotti pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(off));
		pcp.selectSoftware();
		pcp.EnableGrouping();
		pcp.selectGroup();
		Document doc = new Document();
		doc.Body = Blob.valueOf('Prova\n12345');
		doc.Name = 'myFile.csv';
		pcp.document = doc;
		pcp.newGrpOff = gruppoOff;
		pcp.importFile();
	}

	@IsTest
	public static void test12(){
		Product2 art = [SELECT Id FROM Product2 WHERE Name = 'My Articolo'];
		TestMethod_Data.createConfigFileTestalettoSeparatore();
		Z_Configuration_File__c cf = [SELECT Id FROM Z_Configuration_File__c LIMIT 1];
		cf.Z_NumMaxRighe__c = 10;
		cf.Z_CreaNuovoProdotto__c = true;
		cf.Z_Nome_Prodotto_Generico__c = art.Id;
		cf.Name = 'PSZ';
		update cf;
		List<Z_Configuration_Fields_Details__c> cfdList = [SELECT Id FROM Z_Configuration_Fields_Details__c LIMIT 1];
		for(Z_Configuration_Fields_Details__c cdf : cfdList){
			cdf.Z_CampoCorrelato__c = '1';
			cdf.Z_Tipo_campo__c = 'N° Fin./TS';
		}
		update cfdList;
		Z_Offerta__c off = [SELECT Id FROM Z_Offerta__c LIMIT 1];
		Z_Gruppo_offerta__c gruppoOff = [SELECT Id,Name FROM Z_Gruppo_offerta__c LIMIT 1];
		Test.setCurrentPageReference(new PageReference('/apex/Offerta_CaricaProdotti'));
		Offerta_CaricaProdotti pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(off));
		pcp.selectSoftware();
		pcp.EnableGrouping();
		pcp.selectGroup();
		Document doc = new Document();
		doc.Body = Blob.valueOf('Prova\n12345');
		doc.Name = 'myFile.csv';
		pcp.document = doc;
		pcp.newGrpOff = gruppoOff;
		pcp.importFile();
	}

	@IsTest
	public static void test13(){
		Product2 art = [SELECT Id FROM Product2 WHERE Name = 'My Articolo'];
		TestMethod_Data.createConfigFileTestalettoSeparatore();
		Z_Configuration_File__c cf = [SELECT Id FROM Z_Configuration_File__c LIMIT 1];
		cf.Z_NumMaxRighe__c = 10;
		cf.Z_CreaNuovoProdotto__c = true;
		cf.Z_Nome_Prodotto_Generico__c = art.Id;
		cf.Name = 'PSZ';
		update cf;
		List<Z_Configuration_Fields_Details__c> cfdList = [SELECT Id FROM Z_Configuration_Fields_Details__c LIMIT 1];
		for(Z_Configuration_Fields_Details__c cdf : cfdList){
			cdf.Z_CampoCorrelato__c = '1';
			cdf.Z_Tipo_campo__c = 'Note Finestre';
		}
		update cfdList;
		Z_Offerta__c off = [SELECT Id FROM Z_Offerta__c LIMIT 1];
		Z_Gruppo_offerta__c gruppoOff = [SELECT Id,Name FROM Z_Gruppo_offerta__c LIMIT 1];
		Test.setCurrentPageReference(new PageReference('/apex/Offerta_CaricaProdotti'));
		Offerta_CaricaProdotti pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(off));
		pcp.selectSoftware();
		pcp.EnableGrouping();
		pcp.selectGroup();
		Document doc = new Document();
		doc.Body = Blob.valueOf('Prova\n12345');
		doc.Name = 'myFile.csv';
		pcp.document = doc;
		pcp.newGrpOff = gruppoOff;
		pcp.importFile();
	}

	@IsTest
	public static void test14(){
		Product2 art = [SELECT Id FROM Product2 WHERE Name = 'My Articolo'];
		TestMethod_Data.createConfigFileTestalettoSeparatore();
		Z_Configuration_File__c cf = [SELECT Id FROM Z_Configuration_File__c LIMIT 1];
		cf.Z_NumMaxRighe__c = 10;
		cf.Z_CreaNuovoProdotto__c = true;
		cf.Z_Nome_Prodotto_Generico__c = art.Id;
		cf.Name = 'Testaletto';
		update cf;
		List<Z_Configuration_Fields_Details__c> cfdList = [SELECT Id FROM Z_Configuration_Fields_Details__c LIMIT 1];
		for(Z_Configuration_Fields_Details__c cdf : cfdList){
			cdf.Z_CampoCorrelato__c = '1';
		}
		update cfdList;
		Z_Offerta__c off = [SELECT Id FROM Z_Offerta__c LIMIT 1];
		Z_Gruppo_offerta__c gruppoOff = [SELECT Id,Name FROM Z_Gruppo_offerta__c LIMIT 1];
		Test.setCurrentPageReference(new PageReference('/apex/Offerta_CaricaProdotti'));
		Offerta_CaricaProdotti pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(off));
		pcp.selectSoftware();
		pcp.EnableGrouping();
		pcp.selectGroup();
		Document doc = new Document();
		doc.Body = Blob.valueOf('Prova\nBT-V/TESTALETTO/S   12345');
		doc.Name = 'myFile.csv';
		pcp.document = doc;
		pcp.newGrpOff = gruppoOff;
		pcp.isGroupByGruppo = false;
		pcp.importFile();
	}
}