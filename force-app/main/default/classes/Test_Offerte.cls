@isTest
private class Test_Offerte {

	//15/01/2013:ABorsani: creato metodo
	//***********************************
	//	Vengono coperti i seguenti elementi:
	//	-	Classe Offerta_CaricaProdotti
	//
	static testmethod void TestOfferta_Utils(){
       // Prodotto__c prodCS = Prodotto__c.getInstance();
        //prodCS.Z_ProductCodeSquadraQMC__c = 'IND.-114';
        //insert prodCS;
        boolean test1 = Offerta_Utils.checkOffertaNonValidFTC();
        test1 = Offerta_Utils.checkListinoGGAttivo();
        string test3 = Offerta_Utils.generaNomeOfferta('abc', 'def');
        Id test4  = Offerta_Utils.getCodaRichiedenteId('abc');
		WithSharing_Utilities.fakeTest();
       // product2 test2 = Offerta_Utils.getSquadraQMC();
    }
	
	@isTest(seeAllData=true)
	static void Offerta_CaricaProd(){

		//29/11/2016:ABorsani:bypassa controllo embargo nazione
		/*Dario Buitta 2023-09-01 Pulizia
		Test_RichiestaPrev.prepareNation();*/
		Z_Nazione__c nazIT = TestMethod_Data.createNazione();
		insert nazIT;

		//Offerta_CaricaProdotti.fakeTest();    //Dario Buitta 2023-08-03 Pulizia

		//Creazione preventivatori
		List<Z_Preventivista__c> listPrev= TestMethod_Data.createPreventivisti();
		insert listPrev;

		//Creazione Prodotti
		List<Product2> listProd1 = new List<Product2>();
		List<Product2> listProd2 = new List<Product2>();
		List<Product2> listProd3 = new List<Product2>();
		List<Product2> listProd4 = new List<Product2>();
		List<Product2> listProd5 = new List<Product2>();

		TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);

		List<Product2> listArt = new List<Product2>{listProd5[0],listProd5[100],listProd5[120],listProd5[150]};

		//Lista che contiene tutti i prodotti
		List<Product2> listAllArt = new List<Product2>();
		listAllArt.addAll(listProd1);
		listAllArt.addAll(listProd2);
		listAllArt.addAll(listProd3);
		listAllArt.addAll(listProd4);
		listAllArt.addAll(listProd5);

		//************* Recupero listino Standard e creazione estensione ***********

		List<Z_Listino__c> listExtStd 	= new List<Z_Listino__c>();
    	List<Pricebook2> listPbStd 		= new List<Pricebook2>();
		TestMethod_Data.createListinoStandardEstensione(listExtStd, listPbStd);

		//********** Inizio Creazione listino ed estensione RR ***********

		List<Z_Listino__c> listExt = new List<Z_Listino__c>();
    	List<Pricebook2> listPb = new List<Pricebook2>();
		TestMethod_Data.createListinoEstensione(Cost.Listino_RR,listExt, listPb);

    	//********** Fine Creazione listino ed estensione RR ***********

		Z_Offerta__c off 					= new Z_Offerta__c();
		List<Z_Gruppo_offerta__c> listGrp 	= new List<Z_Gruppo_offerta__c>();
		List<Z_RigaOfferta__c> listRigaOff	= new List<Z_RigaOfferta__c>();
		TestMethod_Data.createOfferta(off, listGrp, listRigaOff, listArt, listExt[0]);

		Z_Offerta__c offZucc					= new Z_Offerta__c();
		List<Z_Gruppo_offerta__c> listGrpZucc 	= new List<Z_Gruppo_offerta__c>();
		List<Z_RigaOfferta__c> listRigaOffZucc	= new List<Z_RigaOfferta__c>();
		TestMethod_Data.createOfferta('Zucchini Italia',offZucc, listGrpZucc, listRigaOffZucc, listArt, listExt[0]);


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
		TestMethod_Data.addProdToListini(listAllArt, listAllPbs, listAllEstPbs, mapPbes, mapEstPbes);
		listAllPbs.clear();
		listAllEstPbs.clear();

		//Aggiungo i prodotti sui listini Pricebook2 ed estensioni
		listAllPbs.addAll(listPb);
		//listAllPbs.addAll(listPbGG);
		listAllEstPbs.addAll(listExt);
		//listAllEstPbs.addAll(listExtGG);
		TestMethod_Data.addProdToListini(listAllArt, listAllPbs, listAllEstPbs, mapPbes, mapEstPbes);

		//********************* FINE CARICAMENTO PRODOTTI A LISTINO ***************

		//Rimozione sistemi attuali e rigenerazione per metodi di test
		delete [select id from Z_Configuration_File__c];
		TestMethod_Data.createConfigFile();

		Test.startTest();

		//******** Inizio copertura classe Offerta_CaricaProdotti ***************

		Test.setCurrentPageReference(new PageReference('/apex/Offerta_CaricaProdotti'));

		//Accedo alla pagina con un'offerta non valida
		Offerta_CaricaProdotti pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(new Z_Offerta__c()));

		//Accedo alla pagina senza che sia presente il listino GG a sistema
		pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(off));

		//********** Inizio Creazione listino ed estensione GG **********

		List<Z_Listino__c> listExtGG = new List<Z_Listino__c>();
    	List<Pricebook2> listPbGG = new List<Pricebook2>();
    	TestMethod_Data.createListinoEstensione(Cost.Listino_GG,listExtGG, listPbGG);

		//********** Fine Creazione listino ed estensione GG **********

		//Accedo alla pagina dopo aver creato il listino GG
		pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(off));

		TestMethod_Data.createMyHomeFile(listArt, pcp.document);

		//Tento di caricare il file vuoto
		pcp.importFile();

		//Tento di caricare un file valido ma senza specificare il sistema
		pcp.importFile();

		//Carico il file specificando il sistema in modo non valido ma genero un'eccezione
		pcp.sistemaSelected = TestMethod_Data.getConfigSistema(Cost.OFFERTA_SOFTWARE_YOUPROJECT).Id;
		pcp.importFile();

		//Carico il file correttamente ma non specifico il gruppo
		pcp.selectSoftware();
		pcp.importFile();

		//Caricamento che avviene correttamente
		pcp.selectSoftware();
		pcp.newGrpOff.Name = 'my Group';
		pcp.gruppoDescr = '';
		pcp.importFile();

		//Nuova importazione file ma tramite raggruppamento per squadra
		pcp.groupBySelected = pcp.groupByListSelOpt[1].getValue();
		pcp.EnableGrouping();

		TestMethod_Data.createMyHomeFile(listArt, pcp.document);
		pcp.importFile();

		//Importazione file su offerta zucchini
		pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(offZucc));
		pcp.groupBySelected = pcp.groupByListSelOpt[0].getValue();
		TestMethod_Data.createPSZFile(listArt, pcp.document);
		pcp.importFile();

		//Tentativo di chiusura
		//pcp.chiudiPreventivoSis();

		//Importazione file con prodotti tutti inesistenti
		pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(offZucc));
		pcp.groupBySelected = pcp.groupByListSelOpt[0].getValue();
		TestMethod_Data.createFakePSZFile(pcp.document);
		pcp.importFile();

		//Importazione file separatore non corretto
		pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(offZucc));
		pcp.groupBySelected = pcp.groupByListSelOpt[0].getValue();
		TestMethod_Data.createFakePSZFileSeparator(pcp.document);
		pcp.importFile();

		//Importazione file vuoto
		pcp.document.body=null;
		pcp.importFile();

		//Seleziono un gruppo e lo deseleziono per coprire il metodo "selectGroup"
		pcp.currentGroupSelected = pcp.currentGroupList[1].getValue();
		//Metodo eseguito in automatico alla selezione
		pcp.selectGroup();

		pcp.currentGroupSelected = pcp.currentGroupList[0].getValue();
		//Metodo eseguito in automatico alla selezione
		pcp.selectGroup();

		//******** Fine copertura classe Offerta_CaricaProdotti ***************

		Test.stopTest();
	}

	//15/01/2013:ABorsani: creato metodo
	//***********************************
	//	Vengono coperti i seguenti elementi:
	//	-	Trigger RigaOfferta_BI_AD_PosizioneRighe per caricamento dati iniziale
	//	- 	Classe Offerta_AggiungiProdotti
	//
	//@isTest(seeAllData=true)
/*
	static testMethod void Offerta(){

		//29/11/2016:ABorsani:bypassa controllo embargo nazione
		Test_RichiestaPrev.prepareNation();

		//Creazione preventivatori
		List<Z_Preventivista__c> listPrev= TestMethod_Data.createPreventivisti();
		insert listPrev;

		//Creazione Prodotti
		List<Product2> listProd1 = new List<Product2>();
		List<Product2> listProd2 = new List<Product2>();
		List<Product2> listProd3 = new List<Product2>();
		List<Product2> listProd4 = new List<Product2>();
		List<Product2> listProd5 = new List<Product2>();

		TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);

		List<Product2> listArt = new List<Product2>{listProd5[0],listProd5[100],listProd5[120],listProd5[150]};

		//Lista che contiene tutti i prodotti
		List<Product2> listAllArt = new List<Product2>();
		listAllArt.addAll(listProd1);
		listAllArt.addAll(listProd2);
		listAllArt.addAll(listProd3);
		listAllArt.addAll(listProd4);
		listAllArt.addAll(listProd5);

		// Recupero listino Standard e creazione estensione 

		List<Z_Listino__c> listExtStd 	= new List<Z_Listino__c>();
    	List<Pricebook2> listPbStd 		= new List<Pricebook2>();
		TestMethod_Data.createListinoStandardEstensione(listExtStd, listPbStd);

		// Inizio Creazione listino ed estensione RR 

		List<Z_Listino__c> listExt = new List<Z_Listino__c>();
    	List<Pricebook2> listPb = new List<Pricebook2>();
		TestMethod_Data.createListinoEstensione(Cost.Listino_RR,listExt, listPb);

    	// Fine Creazione listino ed estensione RR 

		Z_Offerta__c off 					= new Z_Offerta__c(Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione);
		List<Z_Gruppo_offerta__c> listGrp 	= new List<Z_Gruppo_offerta__c>();
		List<Z_RigaOfferta__c> listRigaOff	= new List<Z_RigaOfferta__c>();
		TestMethod_Data.createOfferta(off, listGrp, listRigaOff, listArt, listExt[0]);

		Test.startTest();

		// Inizio copertura classe Offerta_AggiungiProdotti 

		Test.setCurrentPageReference(new PageReference('/apex/Offerta_AggiungiProdotti'));

		ApexPages.currentPage().getParameters().clear();

		//Accesso alla pagina senza un'offerta valida
		Offerta_AggiungiProdotti oap = new Offerta_AggiungiProdotti();

		//Cancello le estensioni dei listini affinché il trigger sull'offerta
		//NON trovi il listino RR Attivo
		Savepoint sp = Database.setSavepoint();
		delete listExt;

		Z_Offerta__c offEmpty = new Z_Offerta__c(name=''+System.currentTimeMillis());
		insert offEmpty;

		//Accesso alla pagina con un'offerta senza listino
		ApexPages.currentPage().getParameters().put('idOff',offEmpty.Id);
		oap = new Offerta_AggiungiProdotti();

		//Ripristino le estensioni listino
		Database.rollback(sp);

		ApexPages.currentPage().getParameters().clear();
		ApexPages.currentPage().getParameters().put('idOff',off.Id);

		//Accesso alla pagina con un'offerta con listino ma senza la presenza a sistema del listino GG
		oap = new Offerta_AggiungiProdotti();

		// Inizio Creazione listino ed estensione GG 

		List<Z_Listino__c> listExtGG = new List<Z_Listino__c>();
    	List<Pricebook2> listPbGG = new List<Pricebook2>();
    	TestMethod_Data.createListinoEstensione(Cost.Listino_GG,listExtGG, listPbGG);

		// Fine Creazione listino ed estensione GG 
		try{

		//Accesso alla pagina con un'offerta con listino e con la presenza a sistema del listino GG
		oap = new Offerta_AggiungiProdotti();

		//Effettuo la ricerca delle squadre senza specificare la macrofamiglia
		oap.selMacroFam = //oap.listSelOptMacroFam[0].getValue();
						 listProd1[1].Id;


		oap.retrieveSquadre();

		//Seleziono la macrofamiglia
		oap.selMacroFam = oap.listSelOptMacroFam[1].getValue();
		oap.retrieveSquadre();

		//Effettuo la ricerca dei gruppi senza specificare la squadra
		oap.selSquadra = oap.listSelOptSquadre[0].getValue();
		oap.retrieveGruppi();

		//Seleziono la squadra
		oap.selSquadra = oap.listSelOptSquadre[1].getValue();
		oap.retrieveGruppi();

		//Effettuo la ricerca dei sottogruppi senza specificare il gruppo
		oap.selGruppo = oap.listSelOptGruppi[0].getValue();
		oap.retrieveSottoGruppi();

		//Seleziono il gruppo
		oap.selGruppo = oap.listSelOptGruppi[1].getValue();
		oap.retrieveSottogruppi();

		//Effettuo la ricerca degli articoli senza specificare il sottogruppo
		oap.selSottoGruppo = oap.listSelOptSottoGruppi[0].getValue();
		oap.retrieveArticoli();

		//Seleziono il sottogruppo
		oap.selSottoGruppo = oap.listSelOptSottoGruppi[1].getValue();
		oap.retrieveArticoli();

		//Poiché è stato trovato un solo articolo, eseguo alcui metodi
		oap.getMaxIndex();
		try{
			oap.nextArticoli();
		}catch(Exception e){}

		try{
			oap.prevArticoli();
		}catch(Exception e){}



		// INIZIO CARICAMENTO PRODOTTI A LISTINO 

		//Lista che contiene l'elenco dei listini standard
		List<Pricebook2> listAllPbs = new List<Pricebook2>();
		listAllPbs.addAll(listPbStd);

		//Lista che contiene l'elenco delle estensioni dei listini
		List<Z_Listino__c> listAllEstPbs = new List<Z_Listino__c>();
		listAllEstPbs.addAll(listExtStd);

		Map<Id,Map<Id,PricebookEntry>> mapPbes = new Map<Id,Map<Id,PricebookEntry>>();
		Map<Id,Map<Id,Z_Pricebookentry__c>> mapEstPbes = new Map<Id,Map<Id,Z_Pricebookentry__c>>();

		//Aggiungo i prodotti nel listino standard vero e proprio
		TestMethod_Data.addProdToListini(listAllArt, listAllPbs, listAllEstPbs, mapPbes, mapEstPbes);
		listAllPbs.clear();
		listAllEstPbs.clear();

		//Aggiungo i prodotti sui listini Pricebook2 ed estensioni
		listAllPbs.addAll(listPb);
		listAllPbs.addAll(listPbGG);
		listAllEstPbs.addAll(listExt);
		listAllEstPbs.addAll(listExtGG);
		TestMethod_Data.addProdToListini(listAllArt, listAllPbs, listAllEstPbs, mapPbes, mapEstPbes);

		// FINE CARICAMENTO PRODOTTI A LISTINO 

		//Poiché l'offerta possiede dei gruppi, allora tento di salvare senza specificare
		// il gruppo nè il prodotto
		oap.currentGroupSelected = oap.currentGroupList[0].getValue();
		oap.Aggiungi();
		oap.Avanti();

		//Specifico un nuovo gruppo ma indicando il nome di un gruppo esistente
		oap.currentGroupSelected 	= oap.currentGroupList[0].getValue();
		oap.newGrpOff.Name			= oap.currentGroupList[0].getLabel();
		oap.gruppoDescr				= '';
		oap.Aggiungi();

		//Specifico un nuovo gruppo ma indicando il nome di un gruppo nuovo
		oap.currentGroupSelected = null;
		oap.selectGroup();
		oap.newGrpOff.Name		= 'my group';
		oap.gruppoDescr			= '';
		oap.Aggiungi();

		//Seleziono il prodotto
		oap.articoli[0].Z_Selezionato__c = true;
		oap.Aggiungi();

		//Aggiungo il prodotto all'offerta ed esco
		oap.currentGroupSelected 	= oap.currentGroupList[1].getValue();
		oap.selectGroup();
		oap.newGrpOff.Name		= 'my group 2';
		oap.gruppoDescr			= '';
		oap.Avanti();

		//Recupero un articolo e lo ricerco
		Product2 prodSearch = [select id,Name
							   from Product2
							   where isActive=true and Z_Sottogruppo__c!=null limit 1];

		oap.prodInfo = prodSearch.Name;
		//system.debug('$$$ prodSearch '+prodSearch.Id+ ' - oap.prodInfo '+oap.prodInfo +' - prodSearch '+prodSearch);
		Id[] prodId	= new Id[1];
		prodId[0] 	= prodSearch.Id;
		Test.setFixedSearchResults(prodId);

		oap.findProdotti();

		//Provo a cercare un prodotto inesistente
		oap.prodInfo = '1234567890';
		oap.findProdotti();

		//Non specifico alcun valore di ricerca
		oap.prodInfo = '';
		oap.findProdotti();

		// Fine copertura classe Offerta_AggiungiProdotti 

		}catch(Exception e){

		}

		Test.stopTest();
	}
*/


	//14/02/2013:ABorsani: creato metodo di test che copre
	//	- Classe Offerta_ContentList
	//	- Classe RichiestaPrev_ContentList
	//	- Classe UploadContentRichPrev
	//
	//@isTest(seeAllData=true)
	static testMethod void Content(){

		//Creo ruolo che contiene nome R02, supponendo che esista la cartella specifica della region
		// perché le librerie (ContentWorkspace) NON si possono creare da Apex
		List<UserRole> listUsRole = [select id from UserRole where name like :(Cost.RUOLO_FTC)];

		//Creo un utente appartenente a tale region
		User myUser = TestMethod_Data.createUser();
		if(!listUsRole.isEmpty()){
			myUser.UserRoleId = listUsRole[0].Id;
			myUser.Z_Auto_Riferimento__c = Cost.RUOLO_FTC;
		}
		myUser.ProfileId = UserInfo.getProfileId();

		system.runAs(myUser){

			//29/11/2016:ABorsani:bypassa controllo embargo nazione
			/*Dario Buitta 2023-09-01 Pulizia
			Test_RichiestaPrev.prepareNation();*/
			Z_Nazione__c nazIT = TestMethod_Data.createNazione();
			insert nazIT;

			//Gestisco l'eccezione nel caso il custom setting sia già presente
			try{
				//Creazione custom setting
				TestMethod_Data.createRichPrevCustomSetting();
			}catch(Exception e){}

			/*Dario Buitta 2023-08-03 Pulizia
			//Creazione Richiesta Preventivo
			Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
			insert richPrev;

			List<Z_RichiestaPreventivo__c> listRP = [select id, Z_Region__c from Z_RichiestaPreventivo__c where id=: richPrev.Id];

			//Creo prodotto commissioning
			TestMethod_Data.createProdCommissioning(Cost.RP_SISTEMA_MYHOME, new Product2(), new Product2());*/

			//Creazione Offerta
			/*Dario Buitta 2023-09-01 Pulizia
			Z_Offerta__c off 					= new Z_Offerta__c(Z_Richiesta_Preventivo__c=richPrev.Id, Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione, Z_Commissioning__c=true);*/
			Z_Offerta__c off 					= new Z_Offerta__c(Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione, Z_Commissioning__c=true);
			List<Z_Gruppo_offerta__c> listGrp 	= new List<Z_Gruppo_offerta__c>();
			List<Z_RigaOfferta__c> listRigaOff	= new List<Z_RigaOfferta__c>();

			VariabiliStatiche.runCopiaRegionDaRichPrev = false;
			TestMethod_Data.createOfferta(off, new List<Z_Gruppo_offerta__c>(), new List<Z_RigaOfferta__c>(), new List<Product2>(), new Z_Listino__c());

			Offerta_ContentList ocl = new Offerta_ContentList(new ApexPages.Standardcontroller(new Z_Offerta__c(Id=off.Id)));
			/*Dario Buitta 2023-09-01 Pulizia
			RichiestaPrev_ContentList rpcl = new RichiestaPrev_ContentList(new ApexPages.Standardcontroller(new Z_RichiestaPreventivo__c(Id=richPrev.Id)));*/

			//********* Inizio copertura classe UploadContentRichPrev **************

			//Non trova comunque la libreria perché l'utente non possiede i permessi
			UploadContentRichPrev ucrr = new UploadContentRichPrev(new ApexPages.Standardcontroller(new Z_Offerta__c(Id=off.Id)));

			//Tento di creare un nuovo file
			Blob myFile 				= Blob.valueOf('my content');
			ucrr.content.versionData 	= myFile;
			ucrr.content.pathOnClient 	= 'MyPath';

			//Aggiungo il nome di un file fittizio nella lista, per poter aumentare la copertura
			ucrr.files.add('myFileName');

			//Poiché non trovo la cartella non è visibile, le seguenti operazioni
			//devono essere gestite
			try{
				ucrr.addContent();
			}catch(Exception e){}

			try{
				ucrr.removeContent();
			}catch(Exception e){}

			//********* Fine copertura classe UploadContentRichPrev **************
		}

	}

	//30/04/2013:ABorsani: creato metodo per copertura
	// classe Offerta_RichiestaQuadri
	static testMethod void Richiesta_Quadri(){

		//29/11/2016:ABorsani:bypassa controllo embargo nazione
		/*Dario Buitta 2023-09-01 Pulizia
		Test_RichiestaPrev.prepareNation();*/
		Z_Nazione__c nazIT = TestMethod_Data.createNazione();
		insert nazIT;

		User us = TestMethod_Data.createUser();
		us.ProfileId = UserInfo.getProfileId();

		system.runAs(us){

			//Creazione custom setting Richiesta Preventivo
			TestMethod_Data.createRichPrevCustomSetting();
		}

		//Creazione dati per creazione cliente
		Z_CAP__c cap = TestMethod_Data.createCAP();
		insert cap;

		Z_Nazione__c nazione = TestMethod_data.createNazione();
		insert nazione;

		Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
		insert codOgg;

		Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
		insert codServCS;

		Account acc 			= TestMethod_Data.createAccount();
		acc.Z_Macrocategoria__c = Cost.MACROCAT_GG;
		insert acc;

		/*Dario Buitta 2023-08-03 Pulizia
		//Creazione Richiesta Preventivo
		Z_RichiestaPreventivo__c richPrev 	= TestMethod_Data.createRichiestaPrev();
		richPrev.Z_Stato__c 				= Cost.RP_STAGE_ACCETTATA_NOTRATT;
		richprev.Z_GG_Riferimento__c		= acc.Id;
		richPrev.Z_Cliente__c				= acc.Id;
		insert richPrev;*/

		//********** Inizio Creazione listino ed estensione RR ***********

		List<Z_Listino__c> listExt = new List<Z_Listino__c>();
    	List<Pricebook2> listPb = new List<Pricebook2>();
		TestMethod_Data.createListinoEstensione(Cost.Listino_RR,listExt, listPb);

		//********** Fine Creazione listino ed estensione RR ***********

		TestMethod_Data.createOffertaCustomSetting();

		Test.startTest();

		//Test.setCurrentPage(new PageReference('/apex/RichiestaPrev_RichiestaQuadri'));

		//Accedo alla pagina senza richiesta preventivo valida
		//Offerta_RichiestaQuadri orq = new Offerta_RichiestaQuadri(new ApexPages.Standardcontroller(new Z_RichiestaPreventivo__c()));

		//Creazione Offerta di tipo quadro
		/*Dario Buitta 2023-08-03 Pulizia
		Z_Offerta__c off 					= new Z_Offerta__c(Z_Richiesta_Preventivo__c=richPrev.Id, Z_StatoRichiestaQuadri__c= Cost.OFFERTA_RICHIESTAQUADRI_DAINVIARE, Z_Normativa__c='normativa');*/
		Z_Offerta__c off 					= new Z_Offerta__c(Z_StatoRichiestaQuadri__c= Cost.OFFERTA_RICHIESTAQUADRI_DAINVIARE, Z_Normativa__c='normativa');
		List<Z_Gruppo_offerta__c> listGrp 	= new List<Z_Gruppo_offerta__c>();
		List<Z_RigaOfferta__c> listRigaOff	= new List<Z_RigaOfferta__c>();
		TestMethod_Data.createOfferta(Cost.RP_SISTEMA_QUADRI, off, listGrp,
									listRigaOff, new List<Product2>(), listExt[0]);
		off.Z_Stato__c = Cost.OFFERTA_STAGE_InOfferta;

		update off;

		acc.Z_IDCliente__c = '936-736-85-98';
		update(acc);

		/*Dario Buitta 2023-09-01 Pulizia
		//Accedo alla pagina con richiesta preventivo valida ma senza gruppi definiti come QMC
		richPrev.Z_GG_Riferimento__c = acc.Id;
		update(richPrev);*/

		//orq = new Offerta_RichiestaQuadri(new ApexPages.Standardcontroller(richPrev));

		//Definisco i gruppi come QMC
		for(Z_Gruppo_offerta__c grpOff: listGrp)
			grpOff.Z_QuadroMontatoCablato__c = true;
		update listGrp;

		/*Dario Buitta 2023-09-01 Pulizia
		//Rimuovo il cliente per coprire ulteriormente il metodo "CheckOfferta"
		richPrev.Z_Cliente__c				= null;
		update richPrev;*/

		//orq = new Offerta_RichiestaQuadri(new ApexPages.Standardcontroller(richPrev));

		//Copertura metodi vari
		//orq.next();
		//orq.back();

		//Seleziono il cliente dalla lookup ed eseguo la refresh
		//orq.off.Z_Cliente_GGVD__c = acc.Id;
		//orq.reloadClienteGGVD();

		//orq.off.Z_IntestCliente__c = '000000000000000000';
		//orq.copiaIntestCliente();

		//orq.off.Z_IntestCliente__c = acc.Id;
		//orq.copiaIntestCliente();

		//orq.reloadIntestatarioCliente();

		//Seleziono l'intestatario ed eseguo la refresh
		//orq.off.Z_IntestDichConf__c = acc.Id;
		//orq.reloadIntestatario();

		//orq.save();
		//orq.quickSave();

		//Riaccedo alla pagina per coprire ulteriormente il metodo "checkOfferta"
		//orq = new Offerta_RichiestaQuadri(new ApexPages.Standardcontroller(richPrev));

		//Cancellazione cliente
		delete acc;

		//Richiamo i metodi per coprirli ulteriormente
		//orq.reloadClienteGGVD();
		//orq.off.Z_Cliente_GGVD__c = null;
		//orq.reloadClienteGGVD();

		//orq.reloadIntestatarioCliente();
		//orq.off.Z_IntestCliente__c = acc.Id;
		//orq.reloadIntestatarioCliente();
		//orq.off.Z_IntestCliente__c = null;
		//orq.reloadIntestatarioCliente();

		//orq.reloadIntestatario();

		//orq.off.Z_IntestDichConf__c = null;
		//orq.reloadIntestatario();

		//orq.saveRichQuadriTecnica();
		//orq.quickSaveRichQuadriTecnica();

		Test.stopTest();

		//Mando in approvazione il record senza compilare i campi obbligatori per il compilatore
		//orq.callApprove();

		List<String> listReqFields = new List<String>();

		//Recupero i campi da compilare sul fieldset "Modulo_Quadri"
		for(Schema.FieldSetMember fsMemb: SObjectType.Z_Gruppo_offerta__c.FieldSets.Modulo_Quadri.getFields())
			listReqFields.add(fsMemb.getFieldPath());

		Map<String, Schema.SObjectField> mapGrpFields = Schema.SObjectType.Z_Gruppo_offerta__c.fields.getMap();
		DescribeFieldResult dfr;
		/*
		for(Z_Gruppo_offerta__c grp: orq.listGrpOff){

			sObject sObj = (SObject) grp;
			for(String field: listReqFields){

				dfr = mapGrpFields.get(field).getDescribe();
				if(dfr.isUpdateable()){

					Schema.SOAPType soapType= dfr.getSoapType();

					if(soapType==Schema.SoapType.double || soapType==Schema.SoapType.integer)
						sObj.put(field,1);
					else
						if(soapType==Schema.SoapType.string)
							sObj.put(field,'1');
					else
						if(soapType==Schema.SoapType.date)
							sObj.put(field,Date.today());
					else
						if(soapType==Schema.SoapType.dateTime)
							sObj.put(field,Datetime.Now());
					else
						if(soapType==Schema.SoapType.boolean)
							sObj.put(field,true);

				}
			}
		}
		*/

		//Provo a rifiutare una richiesta che NON è stata inoltrata
		//orq.rifiuta();

		//Provo a mandare in approvazione dopo aver compilato i campi
		//orq.callApprove();

		//Genero un'eccezione gestita mandando nuovamente la richiesta di approvazione
		//orq.callApprove();

		//orq = new Offerta_RichiestaQuadri(new ApexPages.Standardcontroller(richPrev));

		//Non è stato compilato il campo obbligatorio "Numero Commessa" sull'offerta
		//orq.approva();

		//orq.off.Z_NumCommessa__c = '12345678';

		//Non sono stati compilati i campi obbligatori per l'approvatore sui gruppi offerta
		//orq.approva();

		//Recupero i campi da compilare sul fieldset "Modulo_Quadri_Approvazione"
		for(Schema.FieldSetMember fsMemb: SObjectType.Z_Gruppo_offerta__c.FieldSets.Modulo_Quadri_Approvazione.getFields())
	    		listReqFields.add(fsMemb.getFieldPath());
		/*
		for(Z_Gruppo_offerta__c grp: orq.listGrpOff){

			sObject sObj = (SObject) grp;
			for(String field: listReqFields){

				dfr = mapGrpFields.get(field).getDescribe();
				if(dfr.isUpdateable()){

					Schema.SOAPType soapType= dfr.getSoapType();

					if(soapType==Schema.SoapType.double || soapType==Schema.SoapType.integer)
						sObj.put(field,1);
					else
						if(soapType==Schema.SoapType.string)
							sObj.put(field,'1');
					else
						if(soapType==Schema.SoapType.date)
							sObj.put(field,Date.today());
					else
						if(soapType==Schema.SoapType.dateTime)
							sObj.put(field,Datetime.Now());
					else
						if(soapType==Schema.SoapType.boolean)
							sObj.put(field,true);

				}
			}
		}
		*/
		//Approvazione definitiva
		//orq.approva();

	}

	//03/07/2013:ABorsani: creato metodo
	//***********************************
	//	Vengono coperti i seguenti elementi:
	//	-	Classe Offerta_Testaletto
	//
	@isTest(seeAllData=true)
	static void Offerta_CaricaProdTestaletto_Posizionale(){

		//29/11/2016:ABorsani:bypassa controllo embargo nazione
		/*Dario Buitta 2023-09-01 Pulizia
		Test_RichiestaPrev.prepareNation();*/
		Z_Nazione__c nazIT = TestMethod_Data.createNazione();
		insert nazIT;

		//Creazione preventivatori
		List<Z_Preventivista__c> listPrev= TestMethod_Data.createPreventivisti();
		insert listPrev;

		//Creazione Prodotti
		List<Product2> listProd1 = new List<Product2>();
		List<Product2> listProd2 = new List<Product2>();
		List<Product2> listProd3 = new List<Product2>();
		List<Product2> listProd4 = new List<Product2>();
		List<Product2> listProd5 = new List<Product2>();

		TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);

		List<Product2> listArt = new List<Product2>{listProd5[0],listProd5[100],listProd5[120],listProd5[150]};

		//Lista che contiene tutti i prodotti
		List<Product2> listAllArt = new List<Product2>();
		listAllArt.addAll(listProd1);
		listAllArt.addAll(listProd2);
		listAllArt.addAll(listProd3);
		listAllArt.addAll(listProd4);
		listAllArt.addAll(listProd5);

		//************* Recupero listino Standard e creazione estensione ***********

		List<Z_Listino__c> listExtStd 	= new List<Z_Listino__c>();
    	List<Pricebook2> listPbStd 		= new List<Pricebook2>();
		TestMethod_Data.createListinoStandardEstensione(listExtStd, listPbStd);

		//********** Inizio Creazione listino ed estensione RR ***********

		List<Z_Listino__c> listExt = new List<Z_Listino__c>();
    	List<Pricebook2> listPb = new List<Pricebook2>();
		TestMethod_Data.createListinoEstensione(Cost.Listino_RR,listExt, listPb);

    	//********** Fine Creazione listino ed estensione RR ***********


		Z_Offerta__c offST						= new Z_Offerta__c();
		List<Z_Gruppo_offerta__c> listGrpST 	= new List<Z_Gruppo_offerta__c>();
		List<Z_RigaOfferta__c> listRigaOffST	= new List<Z_RigaOfferta__c>();
		TestMethod_Data.createOfferta(Cost.RP_SISTEMA_TERZIARI,offST, listGrpST, listRigaOffST, listArt, listExt[0]);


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
		TestMethod_Data.addProdToListini(listAllArt, listAllPbs, listAllEstPbs, mapPbes, mapEstPbes);
		listAllPbs.clear();
		listAllEstPbs.clear();

		//Aggiungo i prodotti sui listini Pricebook2 ed estensioni
		listAllPbs.addAll(listPb);
		//listAllPbs.addAll(listPbGG);
		listAllEstPbs.addAll(listExt);
		//listAllEstPbs.addAll(listExtGG);
		TestMethod_Data.addProdToListini(listAllArt, listAllPbs, listAllEstPbs, mapPbes, mapEstPbes);

		//********************* FINE CARICAMENTO PRODOTTI A LISTINO ***************

		//Rimozione sistemi attuali e rigenerazione per metodi di test
		delete [select id from Z_Configuration_File__c];
		TestMethod_Data.createConfigFileTestalettoPosiz();

		Test.startTest();

		//******** Inizio copertura classe Offerta_CaricaProdotti ***************

		Test.setCurrentPageReference(new PageReference('/apex/Offerta_CaricaProdotti'));

		//Accedo alla pagina per il caricamento dei testaletto
		Offerta_CaricaProdotti pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(offST));

		//Genero il file testaletto che ha la stessa struttura del file My Home
		TestMethod_Data.createMyHomeFile(listArt, pcp.document);

		pcp.selectSoftware();
		pcp.sistemaSelected = TestMethod_Data.getConfigSistema(Cost.OFFERTA_SOFTWARE_TESTALETTO).Id;

		pcp.newGrpOff.Name = 'my group';
		pcp.gruppoDescr = '';
		pcp.importFile();

		Test.stopTest();
	}

	@isTest(seeAllData=true)
	static void Offerta_CaricaProdTestaletto_Separatore(){
		/*Dario Buitta 2023-09-01 Pulizia
		//29/11/2016:ABorsani:bypassa controllo embargo nazione
		Test_RichiestaPrev.prepareNation();*/
		Z_Nazione__c nazIT = TestMethod_Data.createNazione();
		insert nazIT;

		//Creazione preventivatori
		List<Z_Preventivista__c> listPrev= TestMethod_Data.createPreventivisti();
		insert listPrev;

		//Creazione Prodotti
		List<Product2> listProd1 = new List<Product2>();
		List<Product2> listProd2 = new List<Product2>();
		List<Product2> listProd3 = new List<Product2>();
		List<Product2> listProd4 = new List<Product2>();
		List<Product2> listProd5 = new List<Product2>();

		TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);

		List<Product2> listArt = new List<Product2>{listProd5[0],listProd5[100],listProd5[120],listProd5[150]};

		//Lista che contiene tutti i prodotti
		List<Product2> listAllArt = new List<Product2>();
		listAllArt.addAll(listProd1);
		listAllArt.addAll(listProd2);
		listAllArt.addAll(listProd3);
		listAllArt.addAll(listProd4);
		listAllArt.addAll(listProd5);

		//************* Recupero listino Standard e creazione estensione ***********

		List<Z_Listino__c> listExtStd 	= new List<Z_Listino__c>();
    	List<Pricebook2> listPbStd 		= new List<Pricebook2>();
		TestMethod_Data.createListinoStandardEstensione(listExtStd, listPbStd);

		//********** Inizio Creazione listino ed estensione RR ***********

		List<Z_Listino__c> listExt = new List<Z_Listino__c>();
    	List<Pricebook2> listPb = new List<Pricebook2>();
		TestMethod_Data.createListinoEstensione(Cost.Listino_RR,listExt, listPb);

    	//********** Fine Creazione listino ed estensione RR ***********


		Z_Offerta__c offST						= new Z_Offerta__c();
		List<Z_Gruppo_offerta__c> listGrpST 	= new List<Z_Gruppo_offerta__c>();
		List<Z_RigaOfferta__c> listRigaOffST	= new List<Z_RigaOfferta__c>();
		TestMethod_Data.createOfferta(Cost.RP_SISTEMA_TERZIARI,offST, listGrpST, listRigaOffST, listArt, listExt[0]);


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
		TestMethod_Data.addProdToListini(listAllArt, listAllPbs, listAllEstPbs, mapPbes, mapEstPbes);
		listAllPbs.clear();
		listAllEstPbs.clear();

		//Aggiungo i prodotti sui listini Pricebook2 ed estensioni
		listAllPbs.addAll(listPb);
		//listAllPbs.addAll(listPbGG);
		listAllEstPbs.addAll(listExt);
		//listAllEstPbs.addAll(listExtGG);
		TestMethod_Data.addProdToListini(listAllArt, listAllPbs, listAllEstPbs, mapPbes, mapEstPbes);

		//********************* FINE CARICAMENTO PRODOTTI A LISTINO ***************

		//Rimozione sistemi attuali e rigenerazione per metodi di test
		delete [select id from Z_Configuration_File__c];
		TestMethod_Data.createConfigFileTestalettoSeparatore();

		Test.startTest();

		//******** Inizio copertura classe Offerta_CaricaProdotti ***************

		Test.setCurrentPageReference(new PageReference('/apex/Offerta_CaricaProdotti'));

		//Accedo alla pagina per il caricamento dei testaletto
		Offerta_CaricaProdotti pcp = new Offerta_CaricaProdotti(new ApexPages.Standardcontroller(offST));

		//Genero il file testaletto che ha la stessa struttura del file My Home
		TestMethod_Data.createTestalettoFileSeparator(listArt, pcp.document);

		pcp.selectSoftware();
		pcp.sistemaSelected = TestMethod_Data.getConfigSistema(Cost.OFFERTA_SOFTWARE_TESTALETTO).Id;

		pcp.newGrpOff.Name = 'my group';
		pcp.gruppoDescr = '';
		pcp.importFile();

		Test.stopTest();
	}

	//16/10/2013:ABorsani: copertura del trigger Offerta
	// 1) Metodo Offerta.SharingCreator
	// 2) Batch_SharingPreventiviTeamAzione
	// 3) Batch_SharingOfferteTeamAzione
	// 4) Classe e trigger Team_Azione
	// 5) Metodo RichiestaPreventivo.creaCondivisioneTeamAzione
	static testMethod void Offerta_CondivisioneTeamAzione(){

		// Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
      	Util_LavoroCantiere.Block = true;

		/*Dario Buitta 2023-09-01 Pulizia
		//29/11/2016:ABorsani:bypassa controllo embargo nazione
		Test_RichiestaPrev.prepareNation();*/
		Z_Nazione__c nazIT = TestMethod_Data.createNazione();
		insert nazIT;

		//********** Inizio Creazione listino ed estensione RR ***********

		List<Z_Listino__c> listExt = new List<Z_Listino__c>();
    	List<Pricebook2> listPb = new List<Pricebook2>();
		TestMethod_Data.createListinoEstensione(Cost.Listino_RR,listExt, listPb);

		//********** Fine Creazione listino ed estensione RR ***********

		User newUs = TestMethod_Data.createUser();
		newUs.ProfileId = userInfo.getProfileId();
		insert newUs;

		//Creazione nazione
		Z_Nazione__c nazione = TestMethod_Data.createNazione();
		insert nazione;

		Z_CAP__c cap 	= TestMethod_Data.createCAP();
		insert cap;

		Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
		insert codOgg;

		Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
		insert codServCS;

		Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
		insert acc;
		WFCAFGUtilities.stop = false;

		//TestMethod_Data.createIncidenze();

		//Creazione lavoro
		Z_Progetto__c lav = TestMethod_Data.createProgetto(acc, cap, nazione);
		insert lav;
		WFCAFGUtilities.stop = false;

		Test.startTest();

		//Creazione custom setting Richiesta Preventivo
		TestMethod_Data.createRichPrevCustomSetting();

		/*Dario Buitta 2023-08-03 Pulizia
		//Creazione Richiesta Preventivo associata al lavoro
		Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
		richPrev.Z_Lavoro__c = lav.Id;
		insert richPrev*/

		//Creazione Offerta
		/*Dario Buitta 2023-08-03 Pulizia
		Z_Offerta__c off 					= new Z_Offerta__c(Z_Richiesta_Preventivo__c=richPrev.Id, Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione);*/
		Z_Offerta__c off 					= new Z_Offerta__c(Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione);
		List<Z_Gruppo_offerta__c> listGrp 	= new List<Z_Gruppo_offerta__c>();
		List<Z_RigaOfferta__c> listRigaOff	= new List<Z_RigaOfferta__c>();
		//All'inserimento dell'offerta scatta il batch "Batch_SharingOfferteTeamAzione"
		TestMethod_Data.createOfferta(off, listGrp, listRigaOff, new List<Product2>(), listExt[0]);

		//Inserimento utente team azione lavoro: metodo Team_Azione.VisibilitaRichiestaPreventivoOfferta per inserimento visibilità offerta/richista preventivo
		insert new Z_Team_Azione__c(Z_Progetto__c=lav.Id,Z_Utente__c=newUs.Id);

		//Rimozione utente team azione: metodo Team_Azione.VisibilitaRichiestaPreventivoOfferta per rimozione visibilità offerta/richista preventivo
		List<Z_Team_Azione__c> listTA =[select id,Z_Utente__c
										from Z_Team_Azione__c
										where Z_Progetto__c=:lav.Id and Z_Utente__c=:newUs.Id];
		if(!listTA.isEmpty())
			delete listTA;

		/*Dario Buitta 2023-09-01 Pulizia
		//Rimuovo il lavoro per testare la rimozione della visibilità su "Batch_SharingPreventiviTeamAzione"
		richPrev.Z_Lavoro__c = null;
		update richPrev;

		//Riassegnazione lavoro
		richPrev.Z_Lavoro__c = lav.Id;
		update richPrev;*/

		//Cambiamento titolare offerta per visibilità "In carico"
		VariabiliStatiche.runSharingCreator = false;
		off.OwnerId = newUs.Id;
		update off;

		Test.stopTest();
	}

	//28/02/2014:ABorsani: copertura del trigger Offerta
	//Metodo notificaTeamAzione
/*	
		static testMethod void Offerta_NotificaTeamAzione(){

		// Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
      	Util_LavoroCantiere.Block = true;

		//29/11/2016:ABorsani:bypassa controllo embargo nazione
		Test_RichiestaPrev.prepareNation();

		//Creazione utenti da aggiungere sui team azione dei lavori
		List<User> listUs = new List<User>();
		Id profileId = UserInfo.getProfileId();
		for(integer i=0;i<2;i++){

			User us = TestMethod_Data.createUser();
			us.ProfileId = profileId;
			listUs.add(us);
		}
		insert listUs;


		//Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        //TestMethod_Data.createIncidenze();

        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert acc;

        //Creazione dei lavori
        List<Z_Progetto__c> listLav = new List<Z_Progetto__c>();
        Z_Progetto__c tmpLav;
        for(integer i=0;i<2;i++){
        	tmpLav = TestMethod_Data.createProgetto(acc,cap, nazione);
        	tmpLav.Name = tmpLav.Name+i;
        	listLav.add(tmpLav);
        }
        insert listLav;

		//Inserimento degli utenti sul team azione
		List<Z_Team_Azione__c> listTA = new List<Z_Team_Azione__c>();
		for(Z_Progetto__c lav: listLav)
			for(User us: listUs)
				listTA.add(new Z_Team_azione__c(Z_Progetto__c=lav.Id,
												Z_Utente__c=us.Id,
												Z_Ruolo_Venditore__c='role'));
		insert listTA;

		// Inizio Creazione listino ed estensione RR 

		List<Z_Listino__c> listExt = new List<Z_Listino__c>();
    	List<Pricebook2> listPb = new List<Pricebook2>();
		TestMethod_Data.createListinoEstensione(Cost.Listino_RR,listExt, listPb);

		// Fine Creazione listino ed estensione RR 

		//Creazione custom setting Richiesta Preventivo
		TestMethod_Data.createRichPrevCustomSetting();

		//Creazione richieste preventivo
		List<Z_RichiestaPreventivo__c> listRichPrev = new List<Z_RichiestaPreventivo__c>();

		for(Z_Progetto__c lav: listLav){

			Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
			richPrev.Z_Lavoro__c = lav.Id;
			listRichPrev.add(richPrev);
		}
		insert listRichPrev;

		Test.startTest();

		//Creazione offerte sullle richieste preventivo
		List<Z_Offerta__c> listOff = new List<Z_Offerta__c>();

		for(Z_RichiestaPreventivo__c richPrev: listRichPrev)
			for(integer i=0;i<2;i++){
				Z_Offerta__c off	= new Z_Offerta__c(Z_Richiesta_Preventivo__c=richPrev.Id, Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione,Z_Normativa__c='normativa');
				off.Z_Tipo__c 		= Math.mod(i,2)==0?Cost.RP_SISTEMA_QUADRI: Cost.RP_SISTEMA_CABLOFIL;
				off.Name			= richPrev.id+off.Z_Tipo__c+''+i;
				TestMethod_Data.createOffertaTestata(richPrev, listExt[0]);
				listOff.add(off);
			}

		insert listOff;

		//Gestisco l'eccezione nel caso manchi il template VF
		try{
			for(Z_Offerta__c off:listOff)
				//Imposto lo stato su 'Elaborata'
				off.Z_Stato__c = Cost.OFFERTA_STAGE_ELABORATA;
			update listOff;
		}catch(Exception e){}

		//Creazione del custom setting con il riferimento al template VF
		Email__c emailCS = TestMethod_Data.createEmailCustomSetting();

		VariabiliStatiche.runMailTa = false;
		update listOff;


		Test.stopTest();
	}
*/
	//28/02/2014:ABorsani: copre rigger Offerta, metodo FlagGestitoEntePrev
/*
	static testMethod void Offerta_FlagGestitoEntePrev(){

		//29/11/2016:ABorsani:bypassa controllo embargo nazione
		Test_RichiestaPrev.prepareNation();

		//Creazione utenti da aggiungere sui team azione dei lavori
		List<User> listUs = new List<User>();
		Id profileId = UserInfo.getProfileId();
		for(integer i=0;i<2;i++){

			User us = TestMethod_Data.createUser();
			us.ProfileId = profileId;
			listUs.add(us);
		}
		insert listUs;


		//Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        //TestMethod_Data.createIncidenze();

        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert acc;

		// Inizio Creazione listino ed estensione RR 

		List<Z_Listino__c> listExt = new List<Z_Listino__c>();
    	List<Pricebook2> listPb = new List<Pricebook2>();
		TestMethod_Data.createListinoEstensione(Cost.Listino_RR,listExt, listPb);

		// Fine Creazione listino ed estensione RR 

		//Creazione custom setting Richiesta Preventivo
		TestMethod_Data.createRichPrevCustomSetting();

		//Creazione richieste preventivo
		List<Z_RichiestaPreventivo__c> listRichPrev = new List<Z_RichiestaPreventivo__c>();

		for(integer i=0;i<2;i++){

			Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
			listRichPrev.add(richPrev);
		}
		insert listRichPrev;

		Test.startTest();

		//Creazione offerte sullle richieste preventivo
		List<Z_Offerta__c> listOff = new List<Z_Offerta__c>();

		for(Z_RichiestaPreventivo__c richPrev: listRichPrev)
			for(integer i=0;i<2;i++){
				Z_Offerta__c off	= new Z_Offerta__c(Z_Richiesta_Preventivo__c=richPrev.Id, Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione);
				//Imposto il tipo Media tensione
				off.Z_Tipo__c 		= Cost.RP_SISTEMA_MEDIA_TENSIONE;
				off.Name			= richPrev.id+off.Z_Tipo__c+''+i;

				//Imposto il preventivista
				off.Z_Preventivista__c = listUs[0].Id;

				TestMethod_Data.createOffertaTestata(richPrev, listExt[0]);
				listOff.add(off);
			}

		//Creo i custom setting per impostare il flag "Z_GestitoEntePrev__c"
		// su organizzazione, profilo e utente
		List<GestioneEntePrev__c> listGEP = new List<GestioneEntePrev__c>();
		listGEP.add(new GestioneEntePrev__c(setupOwnerId=UserInfo.getOrganizationId(), Z_GestitoEntePrev__c= true));
		//Imposto il custom setting solo per il primo utente
		listGEP.add(new GestioneEntePrev__c(setupOwnerId=listUs[0].Id, Z_GestitoEntePrev__c= true));
		insert listGEP;

		insert listOff;

		//Rimozione del custom setting sulla org
		GestioneEntePrev__c tmpGep = listGEP.remove(0);
		delete tmpGep;

		for(Z_Offerta__c off:listOff)
			//Cambio il preventivista che non ha il flag sul custom setting
			off.Z_Preventivista__c = listUs[1].Id;
		update listOff;

		Test.stopTest();
	}
*/
	//04/03/2014:ABorsani: creato metodo di tst per le classi
	//1) Offerta_ManagePrice_CEB
	//2) StampaRichPrevCEB
	static testMethod void Offerta_ManagePrice_CEB(){

		/*Dario Buitta 2023-09-01 Pulizia
		//29/11/2016:ABorsani:bypassa controllo embargo nazione
		Test_RichiestaPrev.prepareNation();*/
		Z_Nazione__c nazIT = TestMethod_Data.createNazione();
		insert nazIT;

		//Creazione Prodotti
		List<Product2> listProd1 = new List<Product2>();
		List<Product2> listProd2 = new List<Product2>();
		List<Product2> listProd3 = new List<Product2>();
		List<Product2> listProd4 = new List<Product2>();
		List<Product2> listProd5 = new List<Product2>();

		TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);

		List<Product2> listArt = new List<Product2>{listProd5[0],listProd5[100],listProd5[120],listProd5[150]};

		//Lista che contiene tutti i prodotti
		List<Product2> listAllArt = new List<Product2>();
		listAllArt.addAll(listProd1);
		listAllArt.addAll(listProd2);
		listAllArt.addAll(listProd3);
		listAllArt.addAll(listProd4);
		listAllArt.addAll(listProd5);

		//********** Inizio Creazione listino ed estensione RR ***********

		List<Z_Listino__c> listExt = new List<Z_Listino__c>();
    	List<Pricebook2> listPb = new List<Pricebook2>();
		TestMethod_Data.createListinoEstensione(Cost.Listino_RR,listExt, listPb);

		//********** Fine Creazione listino ed estensione RR ***********

		//Creazione custom setting Richiesta Preventivo
		TestMethod_Data.createRichPrevCustomSetting();

		/*Dario Buitta 2023-09-01 Pulizia
		//Creazione Richiesta Preventivo
		Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
		insert richPrev;*/

		Z_Offerta__c offCEB						= new Z_Offerta__c(Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione); //, Z_Richiesta_Preventivo__c=richPrev.Id); /*Dario Buitta 2023-09-01 Pulizia
		List<Z_Gruppo_offerta__c> listGrpCEB 	= new List<Z_Gruppo_offerta__c>();
		List<Z_RigaOfferta__c> listRigaOffCEB	= new List<Z_RigaOfferta__c>();
		TestMethod_Data.createOfferta(Cost.RP_SISTEMA_CEB, offCEB, listGrpCEB, listRigaOffCEB, listArt, listExt[0]);

		//Inserimento record per Z_VisibilitaCampiPrevSistema__c
		TestMethod_Data.createVisibCampiPrevSist();

		//Creazione custom setting UserPermission
		UserPermission__c upCS = TestMethod_Data.createUserPermissionCustomSetting();

		Test.startTest();

		//********** Inizio copertura classe Offerta_ManagePrice_CEB  ****************

		Test.setCurrentPage(new PageReference('/apex/Offerta_ManagePrice_CEB'));

		//Accedo alla pagina senza un'offerta valida
		Offerta_ManagePrice_CEB omp = new Offerta_ManagePrice_CEB(new ApexPages.Standardcontroller(new Z_Offerta__c()));
		omp.esci();

		//Imposto il prodotto affinché abbia una famiglia modifcabile e lo aggiungo in un nuovo lotto
		String famEdit = upCS.ProductFamiliesEditable__c.split(',')[0];

		Product2 prdEdit = listProd5[1];
		prdEdit.Family = famEdit;
		update prdEdit;

		offCEB.Z_Tipo__c =Cost.RP_SISTEMA_CEB;
		update offCEB;

		//Creazione gruppo offerta.
		Z_Gruppo_offerta__c grpOffEdit = TestMethod_Data.createGruppoOfferta(offCEB);
		//Specifico Gestione a lotti
		grpOffEdit.Z_GestioneLotti__c = true;
		insert grpOffEdit;

		Z_RigaOfferta__c rigaOffEdit = TestMethod_Data.createRigaOfferta(offCEB, grpOffEdit, prdEdit);
		insert rigaOffEdit;

		//Accedo alla pagina con un'offerta CEB
		omp = new Offerta_ManagePrice_CEB(new ApexPages.Standardcontroller(offCEB));

		//Salvo i valori delle righe
		omp.salva();

		//Imposto la marginalità GG
		omp.selGrpId = omp.gruppi[0].grpOff.Id;
		omp.applicaMargGG();

		//Simulazione modalità di lavoro per margine
		Offerta_ManagePrice_CEB.CustGrpOff cgo = omp.gruppi[0];
		cgo.selProp=Offerta_ManagePrice_CEB.Propagazione.Margine.Name();
		//Imposto margine con numero di decimali elevato per arrotondamento
		Offerta_ManagePrice_CEB.CustRigaoff custRiga = cgo.listRigaOff[0];
		custRiga.fakeObjMargine.Z_Num3Int2Dec__c = 10.3456789;

		//Imposto prezzo di listino per coprire calcolo dello sconto
		custRiga.rigaOff.Z_NoPrezzoListino__c = true;
		custRiga.rigaOff.Z_PrezzoListinoFisso__c = 10.23456;
		//Aggiornamento prezzo
		update custRiga.rigaOff;

		omp.salva();

		//********** Fine copertura classe Offerta_ManagePrice_CEB	 ****************

		//********** Inizio copertura classe StampaRichPrevCEB  ****************
		/*Dario Buitta 2023-09-01 Pulizia
		//Passo l'offerta anzichè la richiesta preventivo
		StampaRichPrevCEB srp = new StampaRichPrevCEB(new ApexPages.Standardcontroller(offCEB));*/

		//Aggiorno lo stato dell'offerta CEB su "In Offerta"
		offCEB.Z_Stato__c= Cost.OFFERTA_STAGE_InOfferta;
		update offCEB;

		/*Dario Buitta 2023-09-01 Pulizia
		srp = new StampaRichPrevCEB(new ApexPages.Standardcontroller(richPrev));
		srp.avanti();

		List<StampaRichPrevCEB.custOfferta> listOff = srp.listOff;

		StampaRichPrevCEB.custOfferta custOff = listOff[0];
		String sTotVend = custOff.sTotVend;
		String sTotList = custOff.sTotList;
		String sSconto 	= custOff.sSconto;
		String sTotCosti = custOff.sTotCosti;
		String sTotale		= custOff.sTotale;
		String sTotaleOfferta = custOff.sTotaleOfferta;
		String sIvaOfferta		= custOff.sIvaOfferta;
		String costoTraspostoC = custOff.costoTraspostoC;
		String costoImballaggioC = custOff.costoImballaggioC;
		String sIva = custOff.sIva;
		String sTotLordo = custOff.sTotLordo;
		String sPrezFin = custOff.sPrezFin;

		StampaRichPrevCEB.custPrev custPrv = srp.cPrev;
		String pTotale = custPrv.pTotale;
        String sIvaPrv = custPrv.sIva;
        String sTotLordoPrv = custPrv.sTotLordo;
        String sTotVendPrv = custPrv.sTotVend;
        String sTotListPrv = custPrv.sTotList;
        String sScontoPrv = custPrv.sSconto;
        String sTotPrevPrv = custPrv.sTotPrev;
        String sPrezFinPrv = custPrv.sPrezFin;

        List<StampaRichPrevCEB.CustGrpOff> listGrpOff = custOff.listGrpOff;
        StampaRichPrevCEB.CustGrpOff srpCgo = listGrpOff[0];
        String sTotVendCgo = srpCgo.sTotVend;
        String sTotListCgo = srpCgo.sTotList;
        String sScontoCgo = srpCgo.sSconto;
        String sCostMontCgo = srpCgo.sCostMont;
        String sTotQMCCgo = srpCgo.sTotQMC;
        String sPrezzoNettoFTC = srpCgo.sPrezzoNettoFTC;
        String sTotalePrezzoGG = srpCgo.sTotalePrezzoGG;

        List<StampaRichPrevCEB.CustTotOff> listGrpOffTot = custOff.listTotOff;
        StampaRichPrevCEB.CustTotOff srpCto = listGrpOffTot[0];
        String sTotVendCto = srpCto.sTotVend;
        String sTotListCto = srpCto.sTotList;
        String sScontoCto = srpCto.sSconto;
        String sCostMontCto = srpCto.sCostMont;
        String sTotQMCCto = srpCto.sTotQMC;

        StampaRichPrevCEB.custRigaOff cro = srpCgo.listCRO[0];

        String sPrezzoListinoRow = cro.sPrezzoListino;
        String sQtaRow = cro.sQta;
        String sScontoRow = cro.sSconto;
        String sTotPrezComm = cro.sTotPrezComm;
        String sPrezCommRow = cro.sPrezComm;
        String sPrezGGFinaleRow = cro.sPrezGGFinale;

		//Simulazione accesso alla pagina passando dall'offerta: poichè l'offerta è in stato "in offerta", la stampa non avverrà
		Map<String, String> mapParams = ApexPages.currentPage().getParameters();
		mapParams.put('idoff',offCEB.Id);
		srp = new StampaRichPrevCEB(new ApexPages.Standardcontroller(offCEB));

		//Aggiornamento stato offerta "In Lavorazione" per coprire i campi in questa condizione
        offCEB.Z_Stato__c= Cost.OFFERTA_STAGE_InLavorazione;
		update offCEB;

		//La stampa per lo stato "In Lavorazione" è ammessa solo per l'acceso alla pagina tramite l'offerta
		srp = new StampaRichPrevCEB(new ApexPages.Standardcontroller(richPrev));
		srp.avanti();

		//Copertura campi
		srp.viewDettArticoli = false;
	    srp.viewPosizione 	= false;
	    srp.viewQta 		= false;
	    srp.viewPrList 		= false;
	    srp.viewTotVend 	= false;
	    srp.viewSconto 		= false;
	    srp.viewPrVend    	= false;
	    srp.viewDettGruppi	= false;
	    srp.viewNumQuadri	= false;
	    srp.viewTotListGruppo = false;
	    srp.viewScontGruppo = false;
	    srp.viewVendGruppo	= false;
	    srp.viewIVAPrev		= false;
	    srp.viewScontoPrevent = false;
	    srp.viewTotListPrevent = false;
	    srp.monoOfferta			= true;
		srp.viewTotPrezCosti  	= false;
		srp.viewTabSpedizTrasporto  = false;
	    srp.viewPrComm 			= false;
	    srp.viewOnlyCommiss		= false;
	    srp.viewCostoMont		= false;
	    srp.viewNote			= false;
	    srp.viewModPagamentoValidita= false;
		srp.viewCommissioning	= false;
	    srp.viewNoteCommissioning= false;
    	String sDate = srp.sDtToday;
    	//Z_ProdottoServizio__c comm = srp.commissioning;   //Dario Buitta 2023-08-03 Pulizia
		srp.showPrice = true;
		srp.lingua = '';

		listOff = srp.listOff;
		custOff = listOff[0];
		sTotVend = custOff.sTotVend;
		sSconto  = custOff.sSconto;
        sTotale	 = custOff.sTotale;
        sTotaleOfferta = custOff.sTotaleOfferta;

        listGrpOff = custOff.listGrpOff;
        srpCgo = listGrpOff[0];
        sTotVendCgo = srpCgo.sTotVend;
        sPrezzoNettoFTC = srpCgo.sPrezzoNettoFTC;
		sTotalePrezzoGG = srpCgo.sTotalePrezzoGG;

        listGrpOffTot = custOff.listTotOff;
        srpCto = listGrpOffTot[0];
        sTotVendCto = srpCto.sTotVend;
        sScontoCto = srpCto.sSconto;

		cro = srpCgo.listCRO[0];
        sScontoRow = cro.sSconto;
        sTotPrezComm = cro.sTotPrezComm;*/

		//********** Fine copertura classe StampaRichPrevCEB  ****************

		Test.stopTest();

	}

	//09/10/2014:ABorsani: il metodo copre
	//	1) classe ContentVersion_Class
	//	2) trigger ContentVersion_Trigger
	//
/*
	static testMethod void Test_ContentVersion(){

		//Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        //TestMethod_Data.createIncidenze();
        TestMethod_Data.createCampaignCustomSetting();
        system.debug('§§§WFCAFGUtilities.stop: '+WFCAFGUtilities.stop);
        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert acc;
        User us = TestMethod_Data.createUserFTC();
        userrole uRole = [Select Id, name from userrole where id =:us.userroleId limit 1];
        system.debug('°°°°uRole: '+uRole);
        us.UserRoleId = uRole.Id;
        system.debug('§§§us.userrole: '+us.userroleId);
        system.debug('§§§us.userrole.name: '+us.userrole.name);
        us.Z_Tipo_Auto__c = 'Scheda Carburante';
        system.runAs(new user(id = userInfo.getUserId())){
        	insert us;
        }
        system.debug('§§§us.userrole: '+us.userroleId);
        system.debug('§§§us.userrole.name: '+us.userrole.name);
        Account acc2 = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        acc2.OwnerId = us.Id;
        insert acc2;

        system.debug('§§§acc.ownerid '+[ select ownerid, owner.name, Owner.UserRole.Name from account where id = : acc.Id or id = : acc2.Id]);
        //WFCAFGUtilities
        WFCAFGUtilities.setStop(false);
        VariabiliStatiche.runFatturazioneCC = true;
        //Edit EScudo, 21/12/17: Creazione ticket
        Case ticket = TestMethod_Data.createCase();
        Case ticketFTC = TestMethod_Data.createCase();
        List<Case> casiList = new List<Case>();
        Contact cont = TestMethod_Data.createContact();
        if(acc.Id != null){
            insert cont;
            ticket.AccountId = acc.Id;
            ticket.Z_Valorizzazione__c = 500000;
            ticket.Status = 'Chiuso';
            ticket.Z_Caso_Servizio__c = cost.ServPrevMH;
            system.debug('§§§VariabiliStatiche.runFatturazioneCC: '+VariabiliStatiche.runFatturazioneCC);
            casiList.add(ticket);
		}
        ticketFTC = ticket.clone();
        ticketFTC.Z_Caso_Servizio__c = Cost.ServPrevVideo;
        ticketFTC.Z_Caso_Oggetto__c = Cost.OggPrevTVCC;
        casiList.add(ticketFTC);
        insert casiList;
        VariabiliStatiche.runFatturazioneCC = false;
        //inserimento CS utility
        utility__c ut = TestMethod_Data.createUtilityCS();
        ut.Regex_matcher_Preventivo_Content__c = '[0-9]{8} - (p|P)(r|R)(e|E)(v|V)[a-zA-Z]{3}_[0-9]{8}';
        insert ut;

		// Inizio Creazione listino ed estensione RR 

		List<Z_Listino__c> listExt = new List<Z_Listino__c>();
    	List<Pricebook2> listPb = new List<Pricebook2>();
		TestMethod_Data.createListinoEstensione(Cost.Listino_RR,listExt, listPb);

		// Fine Creazione listino ed estensione RR 

		//Creazione custom setting Richiesta Preventivo
		TestMethod_Data.createRichPrevCustomSetting();

		//Creazione Richieste Preventivo
		List<Z_RichiestaPreventivo__c> listRichPrev = new List<Z_RichiestaPreventivo__c>();
		Z_RichiestaPreventivo__c tmpRichPrev;
		for(integer i=0;i<2;i++){

			if(Math.mod(i,2)==0)
				tmpRichPrev = TestMethod_Data.createRichiestaPrev();
			else
				tmpRichPrev = TestMethod_Data.createRichiestaPrev(Cost.RP_SISTEMA_CEB);

			listRichPrev.add(tmpRichPrev);
		}
		insert listRichPrev;

		tmpRichPrev = listRichPrev[0];

		//Genero l'offerta sul preventivo
		Z_Offerta__c off = TestMethod_Data.createOffertaTestata(tmpRichPrev, listExt[0]);
		insert off;

		Test.startTest();


		//Creazione di content version all'interno della libreria personale
		List<ContentVersion> listCV = new List<ContentVersion>();
		for(integer i=0;i<5;i++){

			listCV.add(new ContentVersion(VersionData=Blob.valueOf('a'),
										  title='name '+i+'.txt',
										  PathOnClient='c:\name '+i+'.txt'
			));

		}
		List<Case> casi = [Select id, CaseNumber From Case where id =:ticket.Id or Id =: ticketFTC.Id order by caseNumber desc];
        if(ticket.Id != null && !casi.isEmpty()){

            listCV[0].title = casi[0].CaseNumber + ' - previtc_' + casi[0].CaseNumber;
            listCV[0].Content_Caso__c = casi[0].Id;
            listCV[0].FirstPublishLocationId = '058D0000000PJq4';
        }
        if(ticketFTC.Id != null && !casi.isEmpty() && casi.size()>1){
            listCV[1].title = casi[1].CaseNumber + ' - previtc_' + casi[1].CaseNumber;
            listCV[1].Content_Caso__c = casi[1].Id;
            listCV[1].FirstPublishLocationId = '058D0000000PJq4';
        }
		insert listCV;

		List<ContentVersion> listContent = [SELECT ContentDocumentId
											FROM ContentVersion
											where Id in :listCV];
		system.debug('°°°listContent: '+listContent);
		//Recupero una cartella su cui pubblicare i file
		List<ContentWorkspace> listWS = [select id
										 from ContentWorkspace where name like 'Preventivazione - R02'
										 limit 1];
        system.debug('°°°listWS: '+listWS[0].Id);
		Id wsId = listWS[0].Id;

		//Generazione dei documenti legati alla cartella pubblica
		List<ContentWorkspaceDoc> listCWC = new List<ContentWorkspaceDoc>();
		for(ContentVersion cv: listContent)
			listCWC.add(new ContentWorkspaceDoc(ContentWorkspaceId = wsId,
												ContentDocumentId = cv.ContentDocumentId));
		insert listCWC;

		//Aggiornamento campi custom sui file
		for(ContentVersion cv: listCV){
			cv.Z_Offerta__c = off.Id;
			cv.Z_UltimaVersione__c = true;
		}
		update listCV;

		//12/05/2015:ABorsani: sposto i file sulla richiesta preventivo per ulteriore copertura
		for(ContentVersion cv: listCV){
			cv.Z_Offerta__c = null;
			cv.Z_RichiestaPreventivo__c = tmpRichPrev.Id;
			cv.Z_UltimaVersione__c = true;
		}
		update listCV;

		Test.stopTest();
	}
*/
	//18/06/2015:ABorsani:creato metodo di test per coprire i trigger sulla classe Offerta
	//Il metodo di test copre
	//1) Offerta.CodiceCertificato
	//
/*
	static testmethod void Test_CodiceCertificato(){

		//29/11/2016:ABorsani:bypassa controllo embargo nazione
		Test_RichiestaPrev.prepareNation();

		//Creazione Prodotti
		List<Product2> listProd1 = new List<Product2>();
		List<Product2> listProd2 = new List<Product2>();
		List<Product2> listProd3 = new List<Product2>();
		List<Product2> listProd4 = new List<Product2>();
		List<Product2> listProd5 = new List<Product2>();

		TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);

		List<Product2> listArt = new List<Product2>{listProd5[0],listProd5[100],listProd5[120],listProd5[150]};

		//Lista che contiene tutti i prodotti
		List<Product2> listAllArt = new List<Product2>();
		listAllArt.addAll(listProd1);
		listAllArt.addAll(listProd2);
		listAllArt.addAll(listProd3);
		listAllArt.addAll(listProd4);
		listAllArt.addAll(listProd5);

		//********** Inizio Creazione listino ed estensione RR ***********

		List<Z_Listino__c> listExt = new List<Z_Listino__c>();
    	List<Pricebook2> listPb = new List<Pricebook2>();
		TestMethod_Data.createListinoEstensione(Cost.Listino_RR,listExt, listPb);

		//********** Fine Creazione listino ed estensione RR ***********

		//Creazione custom setting Richiesta Preventivo
		TestMethod_Data.createRichPrevCustomSetting();

		//Creazione Richiesta Preventivo
		Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
		insert richPrev;

		Z_Offerta__c off					= new Z_Offerta__c(Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione, Z_Richiesta_Preventivo__c=richPrev.Id,
																Z_GasMedicali__c= Cost.OFFERTA_GASMED_TESTALETTO);
		List<Z_Gruppo_offerta__c> listGrp 	= new List<Z_Gruppo_offerta__c>();
		List<Z_RigaOfferta__c> listRigaOff	= new List<Z_RigaOfferta__c>();

		Test.startTest();

		TestMethod_Data.createOfferta(Cost.RP_SISTEMA_TERZ_OSP, off, listGrp, listRigaOff, listArt, listExt[0]);

		//Ripteizione inserimento offerta
		Z_Offerta__c offTerz				= new Z_Offerta__c(Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione, Z_Richiesta_Preventivo__c=richPrev.Id,
																Z_GasMedicali__c= Cost.OFFERTA_GASMED_TESTALETTO);
		listGrp.clear();
		listRigaOff.clear();
		TestMethod_Data.createOfferta(Cost.RP_SISTEMA_TERZ_OSP, offTerz, listGrp, listRigaOff, listArt, listExt[0]);

		Test.stopTest();
	}
*/
		//Copre le classi
	// - Offerta, metodo gestioneVarianti
	// - RigaOfferta, metodo RecuperaPrezziListino e CalcolaPrezziVariante
	// - OffertaUtils, metodi calcolaPrezziVariante, applicaPrezziListino, recuperaOfferte, getPreventivatori
	// - Offerta_Clona
	// - Offerta_SelfAssign
	//
	// i trigger
	// - Offerta
	// - RigaOfferta
/*	
	static testmethod void GestioneVarianti(){

		//29/11/2016:ABorsani:bypassa controllo embargo nazione
		Test_RichiestaPrev.prepareNation();

		//Creazione utente integrazione
		User usInt 		= TestMethod_Data.createUser();
		usInt.ProfileId = UserInfo.getProfileId();
		insert usInt;

		Utility__c utCS = TestMethod_Data.createUtilityCS();
		utCS.Z_IntegrationUser__c = true;
		utCs.SetupOwnerId = usInt.id;
		insert utCS;

		Offerta__c offCS = TestMethod_Data.createOffertaCustomSetting();

		//Creazione preventivo con prodotti

		//Creazione Prodotti
		List<Product2> listProd1 = new List<Product2>();
		List<Product2> listProd2 = new List<Product2>();
		List<Product2> listProd3 = new List<Product2>();
		List<Product2> listProd4 = new List<Product2>();
		List<Product2> listProd5 = new List<Product2>();

		TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);

		List<Product2> listArt = new List<Product2>{listProd5[0],listProd5[100],listProd5[120],listProd5[150]};

		//Lista che contiene tutti i prodotti
		List<Product2> listAllArt = new List<Product2>();
		listAllArt.addAll(listProd1);
		listAllArt.addAll(listProd2);
		listAllArt.addAll(listProd3);
		listAllArt.addAll(listProd4);
		listAllArt.addAll(listProd5);

		// Inizio Creazione listino riferimento ed estensione 

		List<Z_Listino__c> listExt = new List<Z_Listino__c>();
    	List<Pricebook2> listPb = new List<Pricebook2>();
		TestMethod_Data.createListinoEstensione(Cost.Listino_RR,listExt, listPb);

		// Fine Creazione listino riferimento ed estensione 

		// Inizio Creazione listino GG ed estensione 

		List<Z_Listino__c> listExtGG = new List<Z_Listino__c>();
    	List<Pricebook2> listPbGG = new List<Pricebook2>();
		TestMethod_Data.createListinoEstensione(Cost.Listino_GG,listExtGG, listPbGG);

		// Fine Creazione listino GG ed estensione 

		Prodotto__c prdCs = TestMethod_Data.createProdottoCustomSetting(listArt[0]);

		Pricebook2 pbForn = new Pricebook2(isActive=true, Name= prdCs.Z_ListFornitori__c);
		insert pbForn;

		Z_Listino__c pbExtForn = new Z_Listino__c(Name=pbForn.Name,Z_Listino__c=pbForn.Id);
		insert pbExtForn;

		// Generazione prezzi di listino su standard ed estensioni 
		List<PricebookEntry> listPBE = new List<PricebookEntry>();
		List<PricebookEntry> listPBECust = new List<PricebookEntry>();
		List<Z_PriceBookEntry__c> listPbeExt = new List<Z_PriceBookEntry__c>();
		Id stdPbId = Test.getStandardPricebookId();
		List<Pricebook2> listPbAll = new List<Pricebook2>{listPb[0], listPbGG[0], pbForn};

		List<Z_Listino__c> listExtTmp = new List<Z_Listino__c>();
		listExtTmp.add(listExt[0]);
		listExtTmp.add(listExtGG[0]);
		listExtTmp.add(pbExtForn);

		decimal price;
		PricebookEntry tmpPbe;
		for(Product2 prd: listAllArt){

			listPBE.add(new PricebookEntry(Product2Id=prd.Id, isActive=true, Pricebook2Id=stdPbId, UnitPrice= 5));
			for(Pricebook2 pb : listPbAll)
				listPBECust.add(new PricebookEntry(Product2Id=prd.Id, isActive=true, Pricebook2Id=pb.Id, UnitPrice= 10));

			for(Z_Listino__c pbExt : listExtTmp)
				listPbeExt.add(new Z_PriceBookEntry__c(Z_Listino__c= pbExt.Id, Z_PrezzoVariabile__c=2, Prodotto__c=prd.Id));
		}

		listPBE.addAll(listPBECust);
		insert listPBE;

		system.assert(listPBECust.size()==listPbeExt.size(),'dimensioni liste diverse');
		integer k=0;
		for(PricebookEntry pbe: listPBECust){

			listPbeExt[k].Z_PricebookentryId__c = pbe.Id;
			k++;
		}
		insert listPbeExt;

		//Definisco un articolo NON BT LG
		Product2 prdNonBT = listArt[1];
		prdNonBT.Z_NON_BT_LG__c = true;
		update prdNonBT;

		//Creazione custom setting Richiesta Preventivo
		TestMethod_Data.createRichPrevCustomSetting();

		//Creazione Richiesta Preventivo
		Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
		insert richPrev;

		//Creazione offerta Quadri
		Z_Offerta__c off 					= new Z_Offerta__c(Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione, Z_Richiesta_Preventivo__c=richPrev.Id);
		List<Z_Gruppo_offerta__c> listGrp 	= new List<Z_Gruppo_offerta__c>();
		List<Z_RigaOfferta__c> listRigaOff	= new List<Z_RigaOfferta__c>();
		TestMethod_Data.createOfferta(off, listGrp, listRigaOff, listArt, listExt[0]);

		Test.startTest();

		//Creazione offerta Variante
		system.runAs(usInt){

			//VariabiliStatiche.stopListinoOffDefault = true;
			Z_Offerta__c offVar = new Z_Offerta__c(Z_Variante_Quadri__c=true,
										Z_RichiestaPrevOrig__c=off.Id,
										Z_Richiesta_Preventivo__c=richPrev.Id,
										Name='nomeGruppo', Z_MassLoading__c=true);
			insert offVar;

			//Inserimento gruppo e righe per coprire i metod
			//-	rigaOfferta.RecuperaPrezziListino
			//- rigaOfferta.CalcolaPrezziVariante
			//- Offerta_Utils.applicaPrezziListino
			Z_Gruppo_offerta__c grpOffVar 	= listGrp[0].clone(false,false);
			grpOffVar.Z_GrpOrigVar__c 		= listGrp[0].Id;
			grpOffVar.Z_Offerta__c 			= offVar.Id;
			insert grpOffVar;

			List<Z_RigaOfferta__c> listROffVar = new List<Z_RigaOfferta__c>();

			//Aggiungo articolo "normale" BT LG


			Z_Offerta__c offtmp = [select id,Name, Z_Variante_Quadri__c,Z_Richiesta_Preventivo__c
									 from Z_Offerta__c
									 where id=:offVar.Id];

			//Copertura blocco presa in carico prima del termine
			Test.setCurrentPage(new PageReference('/apex/Offerta_SelfAssign'));
			Map<String,String> mapParams = Apexpages.currentPage().getParameters();
			mapParams.put('idOff',offVar.Id);

			Offerta_SelfAssign osa = new Offerta_SelfAssign();
			osa.editOfferta();

			//Simulazione termine del caricamento
			//Si modifica di proposito il nome rimuovendo la versione, per coprire la logica del calcolo della versione più alta
			update new Z_Offerta__c(ID=offVar.Id,
									Z_MassLoading__c=false,
									Z_Richiesta_Preventivo__c=richPrev.Id,
									Name=offtmp.Name.subString(0, offtmp.Name.lastIndexOf('-')));

			//Inserimento nuova offerta variante per copertura logiche revisione variante precedente
			offVar = offVar.clone(false,false);
			insert offVar;

			//Inserimento nuova terza e quarta offerta variante per copertura logiche revisione variante precedente e calcolo versione più alta
			offVar = offVar.clone(false,false);
			insert offVar;

			offVar = offVar.clone(false,false);
			insert offVar;

			//Blocco clonazione
			mapParams.clear();
			Offerta_Clona oc = new Offerta_Clona(new ApexPages.StandardController(offVar));
			oc.clona();
		}

		Test.stopTest();
	}
*/	
    //EScudo, 26/10/2018, added to cover richiestaPrev_StampaRichQuadri
    static testmethod void richiestaPrev_Stampa(){
        //29/11/2016:ABorsani:bypassa controllo embargo nazione
	    /*Dario Buitta 2023-09-01 Pulizia
		Test_RichiestaPrev.prepareNation();*/
	    Z_Nazione__c nazIT = TestMethod_Data.createNazione();
	    insert nazIT;

		User us = TestMethod_Data.createUser();
		us.ProfileId = UserInfo.getProfileId();

		system.runAs(us){

			//Creazione custom setting Richiesta Preventivo
			TestMethod_Data.createRichPrevCustomSetting();
		}

		//Creazione dati per creazione cliente
		Z_CAP__c cap = TestMethod_Data.createCAP();
		insert cap;

		Z_Nazione__c nazione = TestMethod_data.createNazione();
		insert nazione;

		Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
		insert codOgg;

		Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
		insert codServCS;

		Account acc 			= TestMethod_Data.createAccount();
		acc.Z_Macrocategoria__c = Cost.MACROCAT_GG;
		insert acc;

	    /*Dario Buitta 2023-09-01 Pulizia
		//Creazione Richiesta Preventivo
		Z_RichiestaPreventivo__c richPrev 	= TestMethod_Data.createRichiestaPrev();
		richPrev.Z_Stato__c 				= Cost.RP_STAGE_ACCETTATA_NOTRATT;
		richprev.Z_GG_Riferimento__c		= acc.Id;
		richPrev.Z_Cliente__c				= acc.Id;
		insert richPrev;*/

		//********** Inizio Creazione listino ed estensione RR ***********

		List<Z_Listino__c> listExt = new List<Z_Listino__c>();
    	List<Pricebook2> listPb = new List<Pricebook2>();
		TestMethod_Data.createListinoEstensione(Cost.Listino_RR,listExt, listPb);

		//********** Fine Creazione listino ed estensione RR ***********

		TestMethod_Data.createOffertaCustomSetting();

		Test.startTest();

		//Test.setCurrentPage(new PageReference('/apex/RichiestaPrev_RichiestaQuadri'));

		//Accedo alla pagina senza richiesta preventivo valida
		//Offerta_RichiestaQuadri orq = new Offerta_RichiestaQuadri(new ApexPages.Standardcontroller(new Z_RichiestaPreventivo__c()));

		//Creazione Offerta di tipo quadro
		Z_Offerta__c off 					= new Z_Offerta__c(//Z_Richiesta_Preventivo__c=richPrev.Id, /*Dario Buitta 2023-09-01 Pulizia
                                                               Z_StatoRichiestaQuadri__c= Cost.OFFERTA_RICHIESTAQUADRI_DAINVIARE,
                                                               Z_Normativa__c='normativa');
		List<Z_Gruppo_offerta__c> listGrp 	= new List<Z_Gruppo_offerta__c>();
		List<Z_RigaOfferta__c> listRigaOff	= new List<Z_RigaOfferta__c>();
		TestMethod_Data.createOfferta(Cost.RP_SISTEMA_QUADRI, off, listGrp,
									listRigaOff, new List<Product2>(), listExt[0]);
		off.Z_Stato__c = Cost.OFFERTA_STAGE_InOfferta;
		off.Z_Cliente_GGVD__c = acc.Id;

		update off;
        List<Z_Gruppo_offerta__c> allGrp = [Select Id, Z_QuadroMontatoCablato__c,Z_DaInviare__c from Z_Gruppo_offerta__c limit 10];
        for(Z_Gruppo_offerta__c grp: allGrp){
            grp.Z_QuadroMontatoCablato__c = true;
            grp.Z_DaInviare__c = true;
        }
        update allGrp;

        //System.debug('richPrev.Z_Stato__c: '+richPrev.Z_Stato__c ); /*Dario Buitta 2023-09-01 Pulizia
		richiestaPrev_StampaRichQuadri PrevClass = new richiestaPrev_StampaRichQuadri();
        //PrevClass.richPrevId = richPrev.Id;   /*Dario Buitta 2023-09-01 Pulizia
        //System.debug('off.Z_Richiesta_Preventivo__c: '+off.Z_Richiesta_Preventivo__c );
        System.debug('off.Z_Stato__c: '+off.Z_Stato__c );
        System.debug('off.Z_Tipo__c: '+off.Z_Tipo__c );
        //System.debug('off.Z_Richiesta_Preventivo__r.Z_Stato__c: '+off.Z_Richiesta_Preventivo__r.Z_Stato__c );
		Z_offerta__c off2 = PrevClass.getOfferta();

    }
	
}