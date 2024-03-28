@isTest
public class Test_Tipre {

	/* ***************************** *
     * Test delle CLASSI per Tipre   *
     * ***************************** */

	// Test della classe WS_AnagTipre
	static testMethod void WS_AnagTipre(){

		User us = TestMethod_Data.createUser();
		us.ProfileId = UserInfo.getProfileId();

		us.Z_Cod_FTC_RM__c = '301';
		insert us;

		WS_AnagTipre anTipre = new WS_AnagTipre();
		WS_AnagTipre.AnagTipreResponse(1,'301');

		//Creo il cap, la nazione e il codice oggetto per l'entità account
		Z_CAP__c cap = TestMethod_Data.createCAP();
		insert cap;

		Z_Nazione__c nazione = TestMethod_data.createNazione();
		insert nazione;

		Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
		insert codOgg;

		Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
		insert codServCS;

		//Creazione cliente
		Account acc =TestMethod_Data.createAccount();
		acc.OwnerId = us.Id;
		acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
		acc.sede_invio_NC__c = true;//BICSWITCHON
		acc.sede_invio_extrasconto__c = true;//BICSWITCHON
		insert acc;

		//Creazione custom setting campagne per la privacy dei contatti
		TestMethod_Data.createCampaignCustomSetting();

		//Creazione contatto
		Contact cont    = TestMethod_Data.creaContact();
		cont.Z_MacroCat__c = acc.Z_MacroCat__c; //03/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
		cont.AccountId  = acc.Id;
		insert cont;

		WS_AnagTipre.AnagTipreResponse(1,'301');
	}

	// Test della classe WS_ListinoTipre
	static testMethod void WS_ListinoTipre(){

		WS_ListinoTipre lTipre = new WS_ListinoTipre();
		Date dt = date.today();
		WS_ListinoTipre.ListinoTipreResponse('RR',dt);

		WS_ListinoTipre.ListinoTipreResponse('CT',dt);

		Z_Liste_Valori__c tmpLv = testmethod_data.createListaValori();
		insert tmpLv;

		/*Product2 prod = new Product2(Name = 'Laptop X200',
            Family = 'Hardware', Z_Fornitore__c = lv.Z_Codice__c);
        insert prod;
        */

		// Get standard price book ID.
		// This is available irrespective of the state of SeeAllData.
		Id pricebookId = Test.getStandardPricebookId();

		/*// 1. Insert a price book entry for the standard price book.
        // Standard price book entries require the standard price book ID we got earlier.
        PricebookEntry standardPrice = new PricebookEntry(
            Pricebook2Id = pricebookId, Product2Id = prod.Id,
            UnitPrice = 10000, IsActive = true);
        insert standardPrice;
        */

		WS_ListinoTipre.ListinoTipreResponse('RR',dt);
		WS_ListinoTipre.ListinoTipreResponse('CT',dt);

		// Create a custom price book
		Pricebook2 customPB = new Pricebook2(Name='RR-3101', isActive=true);
		insert customPB;

		/*PricebookEntry RRPrice = new PricebookEntry(
            Pricebook2Id = customPB.Id, Product2Id = prod.Id,
            UnitPrice = 10000, IsActive = true, Z_Flag_Metel__c = true );
        insert RRPrice;*/

		// Create a custom price book
		Pricebook2 customPB_CT = new Pricebook2(Name='CT-2101', isActive=true);
		insert customPB_CT;

		List<Product2> listAllArt = [select id, Name, ProductCode
		from Product2];

		/*PricebookEntry CTPrice = new PricebookEntry(
            Pricebook2Id = customPB_CT.Id, Product2Id = prod.Id,
            UnitPrice = 10000, IsActive = true);
        insert CTPrice;*/

		List<Pricebook2> listPB = new List<Pricebook2>{new PriceBook2(Id=pricebookId),
				customPB,
				customPB_CT};

		List<PricebookEntry> listPbe = new List<PricebookEntry>();

		PricebookEntry pbe;


		for(Pricebook2 pb: listPB)
			for(Product2 prod: listAllArt){

				pbe 				= TestMethod_Data.createPricebookEntry(pb, prod);
				pbe.Z_Flag_Metel__c = true;

				listPbe.add(pbe);
			}

		Database.insert(listPbe,false);

		List<Product2> listMacroFam = [select id, Name, ProductCode, Z_ID_Esterno__c
		from Product2
		where recordTypeId=:Cost.RECORD_TYPE_MACROFAMIGLIA];

		Z_Liste_Valori__c lv;

		List<Z_Liste_Valori__c> listLV = new List<Z_Liste_Valori__c>();

		for(integer i=0;i<2;i++){

			lv = createListaValori(WS_ListinoTipreResp.tipreMacroFamNoCT, ''+i, listMacroFam[i].Z_ID_Esterno__c);
			listLV.add(lv);

			lv = createListaValori(WS_ListinoTipreResp.tipreMacroFamCT, ''+i, listMacroFam[i].Z_ID_Esterno__c);
			listLV.add(lv);
		}
		insert listLV;

		WS_ListinoTipre.ListinoTipreResponse('RR1',dt);
		WS_ListinoTipre.ListinoTipreResponse('CT1',dt);

		WS_ListinoTipre.ListinoTipreResponse('RR2',dt);
		WS_ListinoTipre.ListinoTipreResponse('CT2',dt);

		//Chiamata per parametri livello A
		WS_ListinoTipre.ListinoTipreResponse('LIVA',dt);
	}

	static testMethod void WS_ListinoTipre2(){

		WS_ListinoTipre lTipre = new WS_ListinoTipre();
		Date dt = date.today();
		WS_ListinoTipre.ListinoTipreResponse('RR',dt);

		WS_ListinoTipre.ListinoTipreResponse('CT',dt);

		Z_Liste_Valori__c tmpLv = testmethod_data.createListaValori();
		insert tmpLv;

		/*Product2 prod = new Product2(Name = 'Laptop X200',
            Family = 'Hardware', Z_Fornitore__c = lv.Z_Codice__c);
        insert prod;
        */

		// Get standard price book ID.
		// This is available irrespective of the state of SeeAllData.
		Id pricebookId = Test.getStandardPricebookId();

		/*// 1. Insert a price book entry for the standard price book.
        // Standard price book entries require the standard price book ID we got earlier.
        PricebookEntry standardPrice = new PricebookEntry(
            Pricebook2Id = pricebookId, Product2Id = prod.Id,
            UnitPrice = 10000, IsActive = true);
        insert standardPrice;
        */

		WS_ListinoTipre.ListinoTipreResponse('RR',dt);
		WS_ListinoTipre.ListinoTipreResponse('CT',dt);

		// Create a custom price book
		Pricebook2 customPB = new Pricebook2(Name='RR-3101', isActive=true);
		insert customPB;

		/*PricebookEntry RRPrice = new PricebookEntry(
            Pricebook2Id = customPB.Id, Product2Id = prod.Id,
            UnitPrice = 10000, IsActive = true, Z_Flag_Metel__c = true );
        insert RRPrice;*/

		// Create a custom price book
		Pricebook2 customPB_CT = new Pricebook2(Name='CT-2101', isActive=true);
		insert customPB_CT;

		/*List<Product2> listAllArt = [select id, Name, ProductCode
		from Product2];

		PricebookEntry CTPrice = new PricebookEntry(
            Pricebook2Id = customPB_CT.Id, Product2Id = prod.Id,
            UnitPrice = 10000, IsActive = true);
        insert CTPrice;

		List<Pricebook2> listPB = new List<Pricebook2>{new PriceBook2(Id=pricebookId),
				customPB,
				customPB_CT};

		List<PricebookEntry> listPbe = new List<PricebookEntry>();

		PricebookEntry pbe;


		for(Pricebook2 pb: listPB)
			for(Product2 prod: listAllArt){

				pbe 				= TestMethod_Data.createPricebookEntry(pb, prod);
				pbe.Z_Flag_Metel__c = true;

				listPbe.add(pbe);
			}

		insert listPbe;*/

		List<Product2> listMacroFam = [select id, Name, ProductCode, Z_ID_Esterno__c
		from Product2
		where recordTypeId=:Cost.RECORD_TYPE_MACROFAMIGLIA];

		Z_Liste_Valori__c lv;

		List<Z_Liste_Valori__c> listLV = new List<Z_Liste_Valori__c>();

		for(integer i=0;i<2;i++){

			lv = createListaValori(WS_ListinoTipreResp.tipreMacroFamNoCT, ''+i, listMacroFam[i].Z_ID_Esterno__c);
			listLV.add(lv);

			lv = createListaValori(WS_ListinoTipreResp.tipreMacroFamCT, ''+i, listMacroFam[i].Z_ID_Esterno__c);
			listLV.add(lv);
		}
		insert listLV;

		WS_ListinoTipre.ListinoTipreResponse('RR1',dt);
		WS_ListinoTipre.ListinoTipreResponse('CT1',dt);

		WS_ListinoTipre.ListinoTipreResponse('RR2',dt);
		WS_ListinoTipre.ListinoTipreResponse('CT2',dt);

		//Chiamata per parametri livello A
		WS_ListinoTipre.ListinoTipreResponse('LIVA',dt);

		PricebookEntry pbe = [select Id, Name, Pricebook2Id, Product2Id, CurrencyIsoCode, UnitPrice, IsActive, UseStandardPrice,
				CreatedDate, CreatedById, LastModifiedDate, LastModifiedById, SystemModstamp, ProductCode, IsDeleted,  Z_Dt_Ult_Var_Metel__c,
				Z_Descrizione_Listino_Metel__c, Z_Flag_Metel__c, Z_Stato_Prodotto__c, Z_Prezzo_unitario_esic__c, Product2.ProductCode, Product2.Name, Product2.Z_Marchio__c,
				Product2.Z_Quantit_Confezione__c, Product2.Z_Unita_Misura__c, Product2.Z_Peso_Netto_Pezzo__c, Product2.Z_Unita_Conversione__c, Product2.Z_Famiglia_Sconto__c,
				Product2.Z_Fam_Sconto_Descr__c, Product2.Z_TempoMontaggio__c, Product2.Z_Macrofamiglia__r.ProductCode, Product2.Z_Macrofamiglia__r.Name, Product2.Z_Squadra__r.ProductCode,
				Product2.Z_Squadra__r.Name, Product2.Z_Gruppo__r.ProductCode, Product2.Z_Gruppo__r.Name, Product2.Z_SottoGruppo__r.ProductCode, Product2.Z_SottoGruppo__r.Name,
				Product2.Z_Moduli_DIN__c, Product2.Z_Marchio_Metel__c, Product2.Z_Prefisso_Esic__c, Product2.Z_Costo_produzione__c
		from pricebookentry limit 1];

		XmlStreamWriter wrt = new XmlStreamWriter();
		wrt.writeStartElement(null, 'output', null);
		WS_ListinoTipreResp ws = new WS_ListinoTipreResp(wrt);
		ws.writeMetel( pbe, 'CT' );
		ws.writeTipreListino( pbe, 'CT' );
	}

	// Test della classe WS_ListinoTipre
	static testMethod void WS_Tipre_CheckUpdListino(){

		Product2 prod = new Product2(Name = 'Laptop X200',
				Family = 'Hardware');
		insert prod;

		// Get standard price book ID.
		// This is available irrespective of the state of SeeAllData.
		Id pricebookId = Test.getStandardPricebookId();

		// 1. Insert a price book entry for the standard price book.
		// Standard price book entries require the standard price book ID we got earlier.
		/*PricebookEntry standardPrice = new PricebookEntry(
            Pricebook2Id = pricebookId, Product2Id = prod.Id,
            UnitPrice = 10000, IsActive = true);
        insert standardPrice;*/

		// Create a custom price book
		Pricebook2 customPB = new Pricebook2(Name='GG-3101', isActive=true);
		insert customPB;

		// 2. Insert a price book entry with a custom price.
		PricebookEntry customPrice = new PricebookEntry(
				Pricebook2Id = customPB.Id, Product2Id = prod.Id,
				UnitPrice = 12000, IsActive = true);
		insert customPrice;

		//Creazione corso con richiesta null
		WS_Tipre_CheckUpdListino.TipreCheckUpdRequest req ;
		WS_Tipre_CheckUpdListino.CheckUpdListino(req);

		// Chiamata con parametri corretti
		req = new WS_Tipre_CheckUpdListino.TipreCheckUpdRequest('GG', date.valueOf('2014-07-01') );
		WS_Tipre_CheckUpdListino.CheckUpdListino(req) ;

		// Chiamata con listino non esistente
		req.TipoListino='ZZ';
		WS_Tipre_CheckUpdListino.CheckUpdListino(req) ;

		// Chiamata per Verifica Custom Setting Livello A
		req.TipoListino='LIVA';
		WS_Tipre_CheckUpdListino.CheckUpdListino(req) ;

		// Creo Record LIvello A
		insert testMethod_Data.createLivA();

		req.TipoListino='LIVA';
		req.dtAgg = date.valueOf('2014-12-31');
		WS_Tipre_CheckUpdListino.CheckUpdListino(req);

		req.dtAgg = null;
		WS_Tipre_CheckUpdListino.CheckUpdListino(req);

		// Chiamata con data nel futuro per ritorno di nessun agiornamento
		req.TipoListino='GG';
		req.dtAgg = date.valueOf('2024-12-31');
		WS_Tipre_CheckUpdListino.CheckUpdListino(req) ;

		req.dtAgg = null;
		WS_Tipre_CheckUpdListino.CheckUpdListino(req) ;
	}

	/* ***************************** *
     * Test delle CLASSI per Tipre   *
     * Creazione Preventivo			 *
     * ***************************** */

	// Test della classe WS_Tipre_CreaRichPrev
	static testMethod void WS_Tipre_CreaRichPrev(){

		User us = TestMethod_Data.createUser();
		us.ProfileId = UserInfo.getProfileId();

		us.Z_Cod_FTC_RM__c = '301';
		insert us;

		/*//Creazione Prodotti
        List<Product2> listProd1 = new List<Product2>();
        List<Product2> listProd2 = new List<Product2>();
        List<Product2> listProd3 = new List<Product2>();
        List<Product2> listProd4 = new List<Product2>();
        List<Product2> listProd5 = new List<Product2>();

        TestMethod_Data.createGerarchiaProdottiSemplice(listProd1,listProd2,listProd3,listProd4,listProd5);

        List<Product2> listArt = new List<Product2>{listProd5[0],listProd5[2],listProd5[4],listProd5[6]};

        //Lista che contiene tutti i prodotti
        List<Product2> listAllArt = new List<Product2>();
        listAllArt.addAll(listProd1);
        listAllArt.addAll(listProd2);
        listAllArt.addAll(listProd3);
        listAllArt.addAll(listProd4);
        listAllArt.addAll(listProd5);*/

		List<Product2> listAllArt = [select id, Name, ProductCode
		from Product2];

		List<Product2> listProd5 = [select id, Name, ProductCode
		from Product2
		where recordTypeId=:Cost.RECORD_TYPE_ARTICOLO];

		List<Product2> listArt = new List<Product2>{listProd5[0],listProd5[2],listProd5[4],listProd5[6]};

		//************* Recupero listino Standard e creazione estensione ***********

		List<Z_Listino__c> listExtStd 	= new List<Z_Listino__c>();
		List<Pricebook2> listPbStd 		= new List<Pricebook2>();
		TestMethod_Data.createListinoStandardEstensione(listExtStd, listPbStd);

		//********** Inizio Creazione listino ed estensione RR ***********

		List<Z_Listino__c> listExt = new List<Z_Listino__c>();
		List<Pricebook2> listPb = new List<Pricebook2>();
		TestMethod_Data.createListinoEstensione(Cost.Listino_RR,listExt, listPb);

		//********** Fine Creazione listino ed estensione RR ***********

		//********** Inizio Creazione listino ed estensione GG **********

		List<Z_Listino__c> listExtGG = new List<Z_Listino__c>();
		List<Pricebook2> listPbGG = new List<Pricebook2>();
		TestMethod_Data.createListinoEstensione(Cost.Listino_GG,listExtGG, listPbGG);

		//********** Fine Creazione listino ed estensione GG **********

		//********************* INIZIO CARICAMENTO PRODOTTI A LISTINO ***************

		//Lista che contiene l'elenco dei listini standard
		List<Pricebook2> listAllPbs = new List<Pricebook2>();
		listAllPbs.addAll(listPbStd);

		//Lista che contiene l'elenco delle estensioni dei listini
		List<Z_Listino__c> listAllEstPbs = new List<Z_Listino__c>();
		listAllEstPbs.addAll(listExtStd);

		Map<Id,Map<Id,PricebookEntry>> mapPbes = new Map<Id,Map<Id,PricebookEntry>>();
		Map<Id,Map<Id,Z_Pricebookentry__c>> mapEstPbes = new Map<Id,Map<Id,Z_Pricebookentry__c>>();

		//Aggiungo i prodotti nel listino standard vero e proprio
		//TestMethod_Data.addProdToListini(listAllArt, listAllPbs, listAllEstPbs, mapPbes, mapEstPbes);
		listAllPbs.clear();
		listAllEstPbs.clear();

		//Aggiungo i prodotti sui listini Pricebook2 ed estensioni
		listAllPbs.addAll(listPb);
		listAllPbs.addAll(listPbGG);
		listAllEstPbs.addAll(listExt);
		listAllEstPbs.addAll(listExtGG);
		//TestMethod_Data.addProdToListini(listAllArt, listAllPbs, listAllEstPbs, mapPbes, mapEstPbes);

		//********************* FINE CARICAMENTO PRODOTTI A LISTINO ***************

		system.runAs(us) {
			//Creazione custom setting Richiesta Preventivo
			TestMethod_Data.createRichPrevCustomSetting();

			//Creazione preventivatori
			List<Z_Preventivista__c> listPrev= TestMethod_Data.createPreventivisti();
			insert listPrev;

			//05/02/2014: ABorsani: aggiunto metodi
			List<Z_Preventivista__c> listCodePrev = TestMethod_Data.createCodePreventivisti();
			insert listCodePrev;

			Offerta__c offCS = TestMethod_Data.createOffertaCustomSetting();
		}
		test.startTest();

		//Creo il cap, la nazione e il codice oggetto per l'entità account
		Z_CAP__c cap = TestMethod_Data.createCAP();
		insert cap;

		Z_Nazione__c nazione = TestMethod_data.createNazione();
		insert nazione;

		Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
		insert codOgg;

		Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
		insert codServCS;

		//Creazione cliente
		Account acc =TestMethod_Data.createAccount();
		acc.OwnerId = us.Id;
		acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
		acc.sede_invio_NC__c = true;//BICSWITCHON
		acc.sede_invio_extrasconto__c = true;//BICSWITCHON
		insert acc;

		//Creazione custom setting campagne per la privacy dei contatti
		TestMethod_Data.createCampaignCustomSetting();

		//Creazione contatto
		Contact cont    = TestMethod_Data.creaContact();
		cont.Z_MacroCat__c = acc.Z_MacroCat__c; //03/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
		cont.AccountId  = acc.Id;
		insert cont;

		WS_Tipre_CreaRichPrev RichPre = new WS_Tipre_CreaRichPrev();

		WS_Tipre_CreaRichPrev.InputRp InputRp = new WS_Tipre_CreaRichPrev.InputRp();

		/* Richiamo il servizio con la classe nulla */
		WS_Tipre_CreaRichPrev.upsertRichPrev(InputRp);

		/* Valorizzo il codice FTC con un valore inesistente */
		InputRp.codFTC = '3456';

		/* Richiamo il servizio codice ftc non corretto */
		WS_Tipre_CreaRichPrev.upsertRichPrev(InputRp);

		/* Valorizzo il codice FTC con un valore inesistente */
		InputRp.codFTC = us.Z_Cod_FTC_RM__c;

		/* Imposto Mercato NON CORRETTO*/
		InputRp.Mercato = 'WORKINPROGRESS';
		WS_Tipre_CreaRichPrev.upsertRichPrev(InputRp);

		/* Imposto Mercato CORRETTO*/
		/*Dario Buitta 2023-09-01 Pulizia
		List<Schema.PicklistEntry> listMe = Z_RichiestaPreventivo__c.Z_Mercato__c.getDescribe().getPicklistValues();
		InputRp.Mercato = listMe[0].GetValue();*/
		InputRp.Mercato = 'INDUSTRIALE';

		/* Imposto Settore Mercato NON CORRETTO*/
		InputRp.SettMerc = 'WORKINPROGRESS';
		WS_Tipre_CreaRichPrev.upsertRichPrev(InputRp);

		/* Imposto Settore Mercato CORRETTO*/
		/*Dario Buitta 2023-09-01 Pulizia
		List<Schema.PicklistEntry> listSme = Z_RichiestaPreventivo__c.Z_SettoreMercato__c.getDescribe().getPicklistValues();
		InputRp.SettMerc = listSme[0].GetValue();*/
		InputRp.SettMerc = 'ABITAZIONI';

		/* Imposto sistema coinvolto NON CORRETTO*/
		InputRp.SCoinv = '77';
		WS_Tipre_CreaRichPrev.upsertRichPrev(InputRp);

		/* Imposto sistema coinvolto CORRETTO*/
		InputRp.SCoinv = '1';

		/* Imposto Region NON CORRETTA */
		InputRp.Region = 'R77';
		WS_Tipre_CreaRichPrev.upsertRichPrev(InputRp);

		/* Imposto Region CORRETTA */
		/*Dario Buitta 2023-09-01 Pulizia
		List<Schema.PicklistEntry> listRe = Z_RichiestaPreventivo__c.Z_Region__c.getDescribe().getPicklistValues();
		InputRp.Region = listRe[0].GetValue();*/
		InputRp.Region = 'EST';

		/* Imposto un sistema NON CORRETTO */
		InputRp.Sistemi = 'AccendiLuce';
		WS_Tipre_CreaRichPrev.upsertRichPrev(InputRp);

		/* Imposto un sistema CORRETTO */
		List<Schema.PicklistEntry> listSis = Z_Offerta__c.Z_Sistemi__c.getDescribe().getPicklistValues();
		InputRp.Sistemi = listSis[0].GetValue();

		/* Imposto un Tipo Struttura NON CORRETTA */
		InputRp.TipoStr = 'NON DEFINITA';
		WS_Tipre_CreaRichPrev.upsertRichPrev(InputRp);

		/* Imposto un Tipo Struttura CORRETTA */
		/*Dario Buitta 2023-09-01 Pulizia
		List<Schema.PicklistEntry> listTstr = Z_RichiestaPreventivo__c.Z_Tipologia_Struttura__c.getDescribe().getPicklistValues();
		InputRp.TipoStr = listTstr[0].GetValue();*/
		InputRp.TipoStr = 'Privato';

		/* Imposto un Categoria Preventivo NON CORRETTO */
		InputRp.CatPrev = 'workinprogress';
		WS_Tipre_CreaRichPrev.upsertRichPrev(InputRp);

		/*Dario Buitta 2023-09-01 Pulizia
		List<Schema.PicklistEntry> listCatPrev = Z_RichiestaPreventivo__c.Z_CategoriaOfferta__c.getDescribe().getPicklistValues();
		InputRp.CatPrev = listCatPrev[0].GetValue();*/
		InputRp.CatPrev = 'Lavoro Acquisito Cliente';

		/* Valorizzo il codice FTC con un valore inesistente */
		InputRp.CliRich = acc.id;
		InputRp.Descrizione = 'TEST PREVENTIVO SDA TIPRE';
		InputRp.QtaQua = 1 ;

		/* Richiamo il servizio la struttura Valorizzata*/
		WS_Tipre_CreaRichPrev.upsertRichPrev(InputRp);

		//Recupero id offerta creata

		List <Z_Offerta__c> lOff = new List<Z_Offerta__c>();
		lOff = [Select id from Z_Offerta__c];
		if (!lOff.IsEmpty()) {

			String idoff = lOff[0].id;

			// Istanzio la classe Gruppi Offerta
			WS_Tipre_CreaGruppiRighePrev GrRighe = new WS_Tipre_CreaGruppiRighePrev();

			//WS_Tipre_CreaGruppiRighePrev.grRiOff grRiOff = new WS_Tipre_CreaGruppiRighePrev.grRiOff();
			List <WS_Tipre_CreaGruppiRighePrev.grRiOff> ListGrOff = new List<WS_Tipre_CreaGruppiRighePrev.grRiOff>();

			WS_Tipre_CreaGruppiRighePrev.InputGrRi inputGri = new WS_Tipre_CreaGruppiRighePrev.InputGrRi();

			/* Richiamo il servizio con la classe nulla */
			WS_Tipre_CreaGruppiRighePrev.upsertGruppiRighe(inputGri);

			/* Valorizzo la struttura delle righe */
			Integer i=0;
			for ( Product2 pr :listAllArt){
				WS_Tipre_CreaGruppiRighePrev.grRiOff grRiOff = new WS_Tipre_CreaGruppiRighePrev.grRiOff();
				i++;
				grRiOff.NomeGr = 'Gruppo' + string.valueOf(i);
				grRiOff.DescGr = 'Descrizione Gruppo ' + string.valueOf(i);
				grRiOff.QtaGr  = 1;
				grRioff.QmcGr  = false;
				grRioff.QtaRi  = i;
				grRioff.NPosRi = i;
				grRioff.ProRi = pr.id;
				ListGrOff.add(grRioff);
			}

			inputGri.IdPsGr  = idoff;
			inputGri.grRiOff = ListGrOff;

			WS_Tipre_CreaGruppiRighePrev.upsertGruppiRighe(inputGri);
		}
		test.stopTest();
	}

	public static Z_Liste_Valori__c createListaValori(String Name, String codice, String valore){

		return new Z_Liste_Valori__c(Name 		= Name,
				Z_Codice__c = codice,
				z_valore__c = valore);
	}

	@testSetup
	static void generateData(){

		id standardPricebookId = test.getStandardPricebookId();
		PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
		insert cs;

		//Creazione Prodotti
		List<Product2> listProd1 = new List<Product2>();
		List<Product2> listProd2 = new List<Product2>();
		List<Product2> listProd3 = new List<Product2>();
		List<Product2> listProd4 = new List<Product2>();
		List<Product2> listProd5 = new List<Product2>();

		TestMethod_Data.createGerarchiaProdottiSemplice(listProd1,listProd2,listProd3,listProd4,listProd5);

		/*List<Product2> listArt = new List<Product2>{listProd5[0],listProd5[2],listProd5[4],listProd5[6]};
		
		//Lista che contiene tutti i prodotti
		List<Product2> listAllArt = new List<Product2>();
		listAllArt.addAll(listProd1);
		listAllArt.addAll(listProd2);
		listAllArt.addAll(listProd3);
		listAllArt.addAll(listProd4);
		listAllArt.addAll(listProd5);
    	*/
	}
}