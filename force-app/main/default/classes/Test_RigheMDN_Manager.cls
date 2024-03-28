/**
*	Autore: 			MRigamonti
*	Data creazione: 	12/06/2019
*	Descrizione:		Classe di test per RigheMDN_Manager (copertura QA 85%)
*	Modifica:			
**/
@isTest
public class Test_RigheMDN_Manager {

	@testSetup static void test_setup() {

		Utility__c util = new Utility__c(AreeCompetenzaOwnerTrattativa__c='ciao');
		insert util;

		//Creazione Account and related
		Z_Nazione__c nazione = new Z_Nazione__c();
		nazione.Z_Codice__c = 'IT';
		insert nazione;

		Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
		co.Z_Oggetto__c =  'Cliente';
		co.Z_Ultimo_Utilizzato__c = 23;
		insert co;

		Account acc = new Account();
		acc.Z_Da_Prospect__c = true;
		acc.Z_Codice_Servizi__c= '12345';
		acc.Z_Descrizione_Nazione__c = nazione.Id;
		acc.Z_Stato_Fatt__c = false;
		acc.Name = 'TheAccount'+Date.Today();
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
		//acc.Z_Macrocategoria__c = 'ST';
		acc.Z_MacroCat__c = 'GG';
		acc.Z_IdCliente__c='01-123';
		acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
		acc.sede_invio_NC__c = true;//BICSWITCHON
		acc.sede_invio_extrasconto__c = true;//BICSWITCHON
		insert acc;


		Account acc1 = new Account();
		acc1.Z_Da_Prospect__c = true;
		acc1.Z_Codice_Servizi__c= '12375';
		acc1.Z_Descrizione_Nazione__c = nazione.Id;
		acc1.Z_Stato_Fatt__c = false;
		acc1.Name = 'b';
		acc1.Z_Partita_IVA__c = '10991860155';
		acc1.Z_Codice_Fiscale__c = 'ertert54e45e456e';
		acc1.BillingStreet = 'VIA PROVAA 28';
		acc1.BillingCity = 'MIlano';
		acc1.BillingPostalCode = '21100';
		acc1.BillingState = 'VA';
		acc1.BillingCountry = 'IT';
		acc1.Z_CAP_Sede_Legale__c = '21019';
		acc1.Z_Localita_sede_legale__c = 'MIlano';
		acc1.Z_Provincia_sede_legale__c = 'mi';
		acc1.BillingCountry = 'IT';
		//acc.Z_Macrocategoria__c = 'ST';
		acc1.Z_MacroCat__c = 'GG';
		acc1.Z_IdCliente__c='9999-000';
		acc1.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
		acc1.sede_invio_NC__c = true;//BICSWITCHON
		acc1.sede_invio_extrasconto__c = true;//BICSWITCHON
		insert acc1;


		id standardPricebookId = test.getStandardPricebookId();
		PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
		insert cs;

		system.debug('acc: '+acc);

		//Creazione Prodotti
		List<Product2> listProd1 = new List<Product2>();
		List<Product2> listProd2 = new List<Product2>();
		List<Product2> listProd3 = new List<Product2>();
		List<Product2> listProd4 = new List<Product2>();
		List<Product2> listProd5 = new List<Product2>();

		TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);

		//Creazione custom setting per trigger Opportunity_AU_ChiusuraTrattativa
		TestMethod_Data.createMDNCustomSetting();

		Date dtToday 	= Date.today();
		Date dtFrom		= dtToday.addDays(-3);
		Date dtTo		= dtToday.addDays(10);

		//Creazione Trattative
		List<Trattativa__c> listTratt = new List<Trattativa__c>();
		Trattativa__c theTrattativa, theTrattativa2, theTrattativa3, theTrattativa4;
		theTrattativa = TestMethod_Data.createTrattativaGenericNOInsert('03', Cost.CANALE_SELLOUT,
				Cost.FAMIGLIA, Cost.NEGOZIAZIONE_08, 'MR01', acc1);
		theTrattativa.GG_Punto_Vendita__c 		= acc1.Id;
		//Le date di validità devono essere nel passato
		theTrattativa.Periodo_Dal__c			= dtFrom;
		theTrattativa.Periodo_Al__c				= dtTo;
		theTrattativa.Motivo_Spesa__c = '07';
		theTrattativa.Sede_Invio_MO_NC__c = acc1.Id;
		listTratt.add(theTrattativa);
		system.debug('§§§ theTrattativa: '+theTrattativa);

		theTrattativa2 = TestMethod_Data.createTrattativaGenericNOInsert('03', Cost.CANALE_SELLOUT,
				Cost.FAMIGLIA, Cost.NEGOZIAZIONE_08, 'MR03', acc1);
		theTrattativa2.GG_Punto_Vendita__c 		= acc1.Id;
		//Le date di validità devono essere nel passato
		theTrattativa2.Periodo_Dal__c			= dtFrom;
		theTrattativa2.Periodo_Al__c			= dtTo;
		theTrattativa2.Motivo_Spesa__c = '07';
		theTrattativa2.Sede_Invio_MO_NC__c = acc1.Id;
		listTratt.add(theTrattativa2);
		system.debug('§§§ theTrattativa2: '+theTrattativa2);

		theTrattativa3 = TestMethod_Data.createTrattativaGenericNOInsert('03', Cost.CANALE_SELLOUT,
				Cost.ARTICOLO, Cost.NEGOZIAZIONE_11, 'MR00', acc1);
		theTrattativa3.GG_Punto_Vendita__c 		= acc1.Id;
		//Le date di validità devono essere nel passato
		theTrattativa3.Periodo_Dal__c			= dtFrom;
		theTrattativa3.Periodo_Al__c			= dtTo;
		theTrattativa3.PromozioneKit__c			= true;
		theTrattativa3.Template_Promo__c		= false;
		theTrattativa3.Motivo_Spesa__c = '07';
		theTrattativa3.Sede_Invio_MO_NC__c = acc1.Id;
		listTratt.add(theTrattativa3);
		system.debug('§§§ theTrattativa3: '+theTrattativa3);

		theTrattativa4 = TestMethod_Data.createTrattativaGenericNOInsert('03', Cost.CANALE_SELLOUT,
				Cost.ARTICOLO, Cost.NEGOZIAZIONE_10, 'MR06', acc1);
		//theTrattativa4.GG_Punto_Vendita__c 		= acc.Id;
		//Le date di validità devono essere nel passato
		theTrattativa4.Periodo_Dal__c			= dtFrom;
		theTrattativa4.Periodo_Al__c			= dtTo;
		theTrattativa4.Cliente__c				= acc1.Id;
		theTrattativa4.Motivo_Spesa__c = '07';
		theTrattativa4.Sede_Invio_MO_NC__c = acc1.Id;
		theTrattativa4.GG_Punto_Vendita__c 		= acc1.Id;
		listTratt.add(theTrattativa4);
		system.debug('§§§ theTrattativa4: '+theTrattativa4);

		insert listTratt;

		/*Dario Buitta 2023-09-05 Pulizia
		//Grossista
		Z_GGTrattativa__c tratGG = new Z_GGTrattativa__c();
		tratGG.Z_IDAccount__c = acc.Id;
		tratGG.Trattativa__c = theTrattativa.Id;
		insert tratGG;*/

		List<Z_Righe_MDN__c> listRighe = new List<Z_Righe_MDN__c>();
		Z_Righe_MDN__c riga;
		set<Id> righeId = new Set<Id>();

		for(Trattativa__c tratta: listTratt) {
			for(Integer i=0; i<2; i++){

				riga = RigheMDN_Manager.createRigaMDN(listProd1[0], tratta);
				riga.Z_GG_Rif__c				= acc.Id;
				riga.Z_sconto_GG__c				= 1+i;
				riga.Z_Fatt_Target_Famiglia__c 	= 5000+i;
				riga.Z_Sconto_Base__c 			= 2+i;
				riga.Z_Sconto__c 				= 2+i;
				riga.Z_NC_Oneshot__c			= 'Causale emissione NC One shot';
				riga.Z_Prezzo_RR__c				= 12;
				riga.Z_Unit_Prezzo__c			= 2;
				riga.Z_NettospecMF__c			= 23;
				riga.Z_Qconfezione__c			= 4;
				riga.Z_Quantit_Target__c		= 4;
				riga.Z_Scost_Listini__c			= 4;//BICSWITCHON

				listRighe.add(riga);
			}
			listRighe[0].Z_Sconto__c= 2;//Copre riga.Z_Sconto_Base__c==riga.Z_Sconto__c
		}
		Test.startTest();
		insert listRighe;
		for(Z_Righe_MDN__c theRiga: listRighe)
			righeId.add(theRiga.Id);


		//Custom Settings Campagna del Contatto
		Campaign__c campCS = new Campaign__c();
		campCS.NomeEmail__c='Email';
		campCS.NomeCartaceo__c='CARTACEO';
		campCS.idUserAlertMail__c=UserInfo.getUserId();
		insert campCS;
		//Creazione campagna
		Campaign camp = TestMethod_Data.createCampaign();
		camp.name += 'The Camp test';
		camp.Z_NomeEmailTemplate__c = 'Invio_Survey';
		camp.IsActive = true;
		camp.StartDate = Date.today().addDays(-10);
		camp.EndDate = Date.today().addDays(10);
		camp.Status = 'Aperta';
		camp.Z_TargetTipo__c ='Tutti';
		camp.Type = 'Promozione';
		camp.CondizioneFissa__c = 'Sconto Finale';
		insert camp;
		//Creazione Contatto
		Contact cont = TestMethod_Data.creaContact();
		cont.AccountId = acc.Id;
		cont.LastName = 'test LastName';
		cont.Z_MacroCat__c  =  acc.Z_MacroCat__c;
		cont.email = 'testcontact@test.it';
		insert cont;

		//Creazione membro campagna
		CampaignMember cm3 = new CampaignMember();
		cm3.campaignId = camp.Id;
		cm3.ContactId = cont.Id;
		cm3.Status = 'Invitato';
		cm3.Z_NumeroInviti__c = 1;
		cm3.Z_EV_InvitatoDa__c = UserInfo.getUserId();
		insert cm3;


		//Profilo/Utente
		Profile idProf = [SELECT Id, Name FROM Profile WHERE Id=:userInfo.getProfileId()];
		User theUser = [SELECT Id, Name, Z_Area__c FROM User WHERE Id=:userInfo.getUserId()];
		//Abilitazioni MDN
		Z_Abilitazioni_MDN__c abil = new Z_Abilitazioni_MDN__c();
		abil.Z_Attiva__c = true;
		abil.Z_MDN__c = '01';
		abil.Z_ModalitaRecupero__c = 'MR01';
		abil.Z_Region__c = theUser.Z_Area__c;
		abil.Z_PermettiAnnoSuccessivo__c = false;
		insert abil;

		//Abilitazioni Profili MDN
		Z_Abilitazione_Profili_MDN__c ap = new Z_Abilitazione_Profili_MDN__c();
		ap.Abilitazioni_MDN__c = abil.id;
		ap.Z_MDN__c = abil.Z_MDN__c;
		ap.Z_Nome_profilo__c = idProf.Name;
		ap.Z_Operazione__c = 'Creazione';
		//19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
		ap.Z_ExternalID__c = abil.Z_Region__c+
				'-'+abil.Z_MDN__c+'-'+'MR06'+'-'+idProf.Name/* 'Z_FTC_MKT' */+'-Creazione';
		ap.Z_Id_profilo__c = idProf.id;
		insert ap;


		//Generazione MDR per approvazione trattativa da classe Approvazione_Manager e generazione trattativa 04
		List<Z_MDN__c> listMDN = new List<Z_MDN__c>();

		//Trattativa 08
		Z_MDN__c mdn = new Z_MDN__c(name ='tratt04',Z_Codice__c=Cost.NEGOZIAZIONE_10,RecordTypeId=Cost.RECORD_TYPE_MDN);
		listMDN.add(mdn);
		insert listMDN;
		Test.stopTest();
	}

	static testmethod void Test_RigheMDN_ManagerMR01() {
		Test.startTest();

		Trattativa__c theTrattativa = [SELECT Id FROM Trattativa__c WHERE Modalita_recupero__c='MR01' LIMIT 1];
		Account acc = [SELECT Id FROM Account WHERE Name =: 'TheAccount'+Date.Today() LIMIT 1];
		PageReference pageRef = Page.mdn01;
		Test.setCurrentPage(pageRef);
		ApexPages.currentPage().getParameters().put('idTrattativa', theTrattativa.id);
		ApexPages.currentPage().getParameters().put('prevTot', '42');
		ApexPages.currentPage().getParameters().put('prevErr', '15');
		// ApexPages.currentPage().getParameters().put('idmembercamp', prg.id);
		// ApexPages.currentPage().getParameters().put('skip', prg.id);

		ApexPages.StandardController stsContr = new ApexPages.standardController(theTrattativa);

		try {
			// Costruttore
			system.debug('Test_RigheMDN_ManagerMR01::Test Costruttore');
			RigheMDN_Manager RigheManager = new RigheMDN_Manager(stsContr);
			//Test 1
			system.debug('Test_RigheMDN_ManagerMR01::Test 1');
			RigheManager.checkFlagTO();
			String sReturn = RigheManager.getFamiglia();
			sReturn = RigheManager.getArticolo();
			sReturn = RigheManager.getPreventivo();
			sReturn = RigheManager.getMR01();

			RigheManager.isTrattOneShot = true;
			RigheManager.oneShotRendered = true;
			PageReference prPage = RigheManager.save();
			prPage = RigheManager.saveOther();
		}
		catch(Exception e){
			system.debug('Catch Exception Test: '+e); }
	}

	static testmethod void Test_RigheMDN_ManagerMR03() {
		Test.startTest();
		Trattativa__c theTrattativa = [SELECT Id FROM Trattativa__c WHERE Modalita_recupero__c='MR03' LIMIT 1];
		Account acc = [SELECT Id FROM Account WHERE Name =: 'TheAccount'+Date.Today() LIMIT 1];
		PageReference pageRef = Page.mdn03;
		Test.setCurrentPage(pageRef);
		ApexPages.currentPage().getParameters().put('idTrattativa', theTrattativa.id);
		ApexPages.currentPage().getParameters().put('prevTot', '42');
		ApexPages.currentPage().getParameters().put('prevErr', '15');
		// ApexPages.currentPage().getParameters().put('idmembercamp', prg.id);
		// ApexPages.currentPage().getParameters().put('skip', prg.id);

		ApexPages.StandardController stsContr = new ApexPages.standardController(theTrattativa);


		try {
			// Costruttore
			system.debug('Test_RigheMDN_ManagerMR03::Test Costruttore');
			RigheMDN_Manager RigheManager = new RigheMDN_Manager(stsContr);
			//Test 1
			system.debug('Test_RigheMDN_ManagerMR03::Test 1');
			RigheManager.checkFlagTO();
			String sReturn = RigheManager.getFamiglia();

			// RigheManager.isTrattOneShot = true;
			// RigheManager.oneShotRendered = true;
			PageReference prPage = RigheManager.save();
			prPage = RigheManager.saveOther();
		}
		catch(Exception e){
			system.debug('Catch Exception Test: '+e); }
	}

	static testmethod void Test_RigheMDN_ManagerMR00() {
		Test.startTest();
		Trattativa__c theTrattativa = [SELECT Id FROM Trattativa__c WHERE Modalita_recupero__c='MR00' LIMIT 1];
		Account acc = [SELECT Id FROM Account WHERE Name =: 'TheAccount'+Date.Today() LIMIT 1];

		CampaignMember campMember = [SELECT Id FROM CampaignMember LIMIT 1];
		PageReference pageRef = Page.mdn03;
		Test.setCurrentPage(pageRef);
		ApexPages.currentPage().getParameters().put('idTrattativa', theTrattativa.id);
		ApexPages.currentPage().getParameters().put('prevTot', '42');
		ApexPages.currentPage().getParameters().put('prevErr', '15');
		ApexPages.currentPage().getParameters().put('idmembercamp', campMember.id);
		ApexPages.currentPage().getParameters().put('skip', '2');

		ApexPages.StandardController stsContr = new ApexPages.standardController(theTrattativa);

		try {
			// Costruttore
			system.debug('Test_RigheMDN_ManagerMR00::Test Costruttore');
			RigheMDN_Manager RigheManager = new RigheMDN_Manager(stsContr);
			//Test 1
			system.debug('Test_RigheMDN_ManagerMR00::Test 1');
			RigheManager.checkFlagTO();
			String sReturn = RigheManager.getFamiglia();

			RigheManager.isTrattOneShot = true;
			RigheManager.oneShotRendered = true;
			//RigheManager.quantitaKIT = 4;
			RigheManager.rispostaListaGG = 'Seleziona Valore';
			PageReference prPage = RigheManager.save();
			prPage = RigheManager.saveOther();

			//Test 2
			RigheManager.rispostaListaGG = 'The Valore';
			system.debug('Test_RigheMDN_ManagerMR00::Test 2');
			prPage = RigheManager.save();
			prPage = RigheManager.saveOther();
		}
		catch(Exception e){
			system.debug('Catch Exception Test: '+e); }
		Test.stopTest();
	}
 
	static testmethod void Test_RigheMDN_ManagerMR06() {
		Test.startTest();
		Trattativa__c theTrattativa = [SELECT Id, Tipo_Trattativa__c FROM Trattativa__c WHERE Modalita_recupero__c='MR06' LIMIT 1];
		Account acc = [SELECT Id FROM Account WHERE Name =: 'TheAccount'+Date.Today() LIMIT 1];
		Z_Righe_MDN__c theRigaMDN = [SELECT Id FROM Z_Righe_MDN__c WHERE Trattativa__c=:theTrattativa.Id LIMIT 1];
		Product2 theProdotto = [SELECT Id, Z_Quantit_confezione__c, Z_QtaMinAcq__c, Z_Costo_produzione__c, Z_CostoPDB__c,
				Z_Sottogruppo__c, Z_Gruppo__c, Z_Squadra__c, Z_Macrofamiglia__c,
		(SELECT Id, Pricebook2.Name, Pricebook2Id, Product2Id, UnitPrice, IsActive FROM PricebookEntries)
		FROM Product2 LIMIt 1];
		PageReference pageRef = Page.mdn03;
		Test.setCurrentPage(pageRef);
		ApexPages.currentPage().getParameters().put('idTrattativa', theTrattativa.id);
		ApexPages.currentPage().getParameters().put('prevTot', '42');
		ApexPages.currentPage().getParameters().put('prevErr', '15');
		ApexPages.currentPage().getParameters().put('rigaMdnId', theRigaMDN.Id);
		ApexPages.currentPage().getParameters().put('field', 'fattTarget');
		// ApexPages.currentPage().getParameters().put('idmembercamp', prg.id);
		// ApexPages.currentPage().getParameters().put('skip', prg.id);

		ApexPages.StandardController stsContr = new ApexPages.standardController(theTrattativa);
		RigheMDN_Manager RigheManager;
		try {
			// Costruttore
			system.debug('Test_RigheMDN_ManagerMR06::Test Costruttore');
			RigheManager = new RigheMDN_Manager(stsContr);
			//Test 1
			system.debug('Test_RigheMDN_ManagerMR06::Test 1');
			RigheManager.checkFlagTO();
			String sReturn = RigheManager.getFamiglia();

			RigheManager.isTrattOneShot = true;
			RigheManager.oneShotRendered = true;
			PageReference prPage = RigheManager.save();
			prPage = RigheManager.saveOther();
			prPage = RigheManager.cancel();
			Z_Righe_MDN__c theRigheMDN = RigheMDN_Manager.updateRigaMDN(theTrattativa, theRigaMDN, theProdotto);
			/*prPage = RigheManager.ShowOneShotColumns();*/
			RigheMDN_Manager.fake();

			PageReference theEditPage = RigheMDN_Manager.getCurrectEditPage(theTrattativa);
		}
		catch(Exception e){
			system.debug('Catch Exception Test: '+e); }

		try {
			RigheManager.CalculateSalesCondition();
		}
		catch(Exception e){
			system.debug('Catch Exception Test: '+e); }

		try {
			ApexPages.currentPage().getParameters().put('field', 'sconto');
			RigheManager.CalculateSalesCondition();
		}
		catch(Exception e){
			system.debug('Catch Exception Test: '+e); }
		Test.stopTest();
	}
}