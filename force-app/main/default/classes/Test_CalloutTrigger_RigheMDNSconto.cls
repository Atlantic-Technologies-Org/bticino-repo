@isTest
public class Test_CalloutTrigger_RigheMDNSconto {

	public static testmethod void test_CT_RigheMDNSconto()
	{
		//Creazione Account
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
		acc.Name = 'b';
		acc.Z_Partita_IVA__c = '09315660960';//BICSWITCHON vecchio valore 00182541005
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
		system.debug('acc: '+acc);

		//Creazione Prodotti
		List<Product2> listProd1 = new List<Product2>();
		List<Product2> listProd2 = new List<Product2>();
		List<Product2> listProd3 = new List<Product2>();
		List<Product2> listProd4 = new List<Product2>();
		List<Product2> listProd5 = new List<Product2>();
		//BICSWITCHON
		id standardPricebookId = test.getStandardPricebookId();
		PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
		insert cs;
		TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);

		//Creazione custom setting per trigger Opportunity_AU_ChiusuraTrattativa
		TestMethod_Data.createMDNCustomSetting();

		Date dtToday 	= Date.today();
		Date dtFrom		= dtToday.addDays(-3);
		Date dtTo		= dtToday.addDays(10);

		//Creazione Trattative
		List<Trattativa__c> listTratt = new List<Trattativa__c>();
		Trattativa__c theTrattativa, theTrattativa2, theTrattativa3;
		theTrattativa = TestMethod_Data.createTrattativaGeneric('03', Cost.CANALE_SELLOUT,
														Cost.FAMIGLIA, Cost.NEGOZIAZIONE_06, 'MR04', acc,'31');
		theTrattativa.GG_Punto_Vendita__c 					= acc.Id;
		//Le date di validità devono essere nel passato
		theTrattativa.Periodo_Dal__c						= dtFrom;
		theTrattativa.Periodo_Al__c							= dtTo;
		listTratt.add(theTrattativa);
		system.debug('§§§ theTrattativa: '+theTrattativa);
		Test.startTest();
		theTrattativa2 = TestMethod_Data.createTrattativaGeneric('03', Cost.CANALE_SELLIN,
														Cost.FAMIGLIA, Cost.NEGOZIAZIONE_03, 'MR04', acc,'25');
		theTrattativa2.GG_Punto_Vendita__c 					= acc.Id;
		//Le date di validità devono essere nel passato
		theTrattativa2.Periodo_Dal__c						= dtFrom;
		theTrattativa2.Periodo_Al__c						= dtTo;
		listTratt.add(theTrattativa2);
		system.debug('§§§ theTrattativa2: '+theTrattativa2);

		theTrattativa3 = TestMethod_Data.createTrattativaGeneric('03', Cost.CANALE_SELLIN,
														Cost.ARTICOLO, Cost.NEGOZIAZIONE_03, 'MR04', acc,'25');
		theTrattativa3.GG_Punto_Vendita__c 					= acc.Id;
		//Le date di validità devono essere nel passato
		theTrattativa3.Periodo_Dal__c						= dtFrom;
		theTrattativa3.Periodo_Al__c						= dtTo;
		listTratt.add(theTrattativa3);
		system.debug('§§§ theTrattativa3: '+theTrattativa3);

		update listTratt;

		List<Z_Righe_MDN__c> listRighe = new List<Z_Righe_MDN__c>();
		Z_Righe_MDN__c riga;
		set<Id> righeId = new Set<Id>();

		for(Trattativa__c tratta: listTratt) {
			for(Integer i=0; i<3; i++){

				riga = RigheMDN_Manager.createRigaMDN(listProd1[0], tratta);
				riga.Z_GG_Rif__c				= acc.Id;
				riga.Z_sconto_GG__c				= 1+i;
				riga.Z_Fatt_Target_Famiglia__c 	= 5000+i;
				riga.Z_Sconto_Base__c 			= 2+i;
				riga.Z_Sconto__c 				= 3+i;
				listRighe.add(riga);
			}
		}

		insert listRighe;
		for(Z_Righe_MDN__c theRiga: listRighe)
			righeId.add(theRiga.Id);


		//Test.setMock(webserviceMock.class, new Mock_WS_Sconti());
		Test.setMock(webserviceMock.class, new Mock_WS_ScontiNew());

		try {
			CalloutTrigger_RigheMDNSconto.WS_Sconto(theTrattativa.Id, righeId, true);
		}
		catch(Exception e){
			system.debug('Catch Exception Test: '+e); }

		try {
			CalloutTrigger_RigheMDNSconto.WS_Sconto(theTrattativa2.Id, righeId, true);
		}
		catch(Exception e){
			system.debug('Catch Exception Test: '+e); }

		try {
			CalloutTrigger_RigheMDNSconto.WS_Sconto(theTrattativa3.Id, righeId, true);
		}
		catch(Exception e){
			system.debug('Catch Exception Test: '+e); }
	}

	public static testmethod void test_CT_RigheMDNSconto2()
	{
		//Creazione Account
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
		acc.Name = 'b';
		acc.Z_Partita_IVA__c = '09315660960';//BICSWITCHON vecchio valore 00182541005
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
		system.debug('acc: '+acc);

		//Creazione Prodotti
		List<Product2> listProd1 = new List<Product2>();
		List<Product2> listProd2 = new List<Product2>();
		List<Product2> listProd3 = new List<Product2>();
		List<Product2> listProd4 = new List<Product2>();
		List<Product2> listProd5 = new List<Product2>();
		//BICSWITCHON
		id standardPricebookId = test.getStandardPricebookId();
		PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
		insert cs;
		TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);

		//Creazione custom setting per trigger Opportunity_AU_ChiusuraTrattativa
		TestMethod_Data.createMDNCustomSetting();

		Date dtToday 	= Date.today();
		Date dtFrom		= dtToday.addDays(-3);
		Date dtTo		= dtToday.addDays(10);

		//Creazione Trattative
		List<Trattativa__c> listTratt = new List<Trattativa__c>();
		Trattativa__c theTrattativa, theTrattativa2, theTrattativa3;
		theTrattativa = TestMethod_Data.createTrattativaGeneric('03', Cost.CANALE_SELLOUT,
														Cost.FAMIGLIA, '12', 'MR04', acc,'23');
		theTrattativa.GG_Punto_Vendita__c 					= acc.Id;
		//Le date di validità devono essere nel passato
		theTrattativa.Periodo_Dal__c						= dtFrom;
		theTrattativa.Periodo_Al__c							= dtTo;
		listTratt.add(theTrattativa);
		system.debug('§§§ theTrattativa: '+theTrattativa);

		theTrattativa2 = TestMethod_Data.createTrattativaGeneric('03', Cost.CANALE_SELLIN,
														Cost.FAMIGLIA, Cost.NEGOZIAZIONE_03, 'MR04', acc,'25');
		theTrattativa2.GG_Punto_Vendita__c 					= acc.Id;
		//Le date di validità devono essere nel passato
		theTrattativa2.Periodo_Dal__c						= dtFrom;
		theTrattativa2.Periodo_Al__c						= dtTo;
		listTratt.add(theTrattativa2);
		system.debug('§§§ theTrattativa2: '+theTrattativa2);
		Test.startTest();
		theTrattativa3 = TestMethod_Data.createTrattativaGeneric('03', Cost.CANALE_SELLOUT,
														Cost.ARTICOLO, '12', 'MR04', acc,'23');
		theTrattativa3.GG_Punto_Vendita__c 					= acc.Id;
		//Le date di validità devono essere nel passato
		theTrattativa3.Periodo_Dal__c						= dtFrom;
		theTrattativa3.Periodo_Al__c						= dtTo;
		listTratt.add(theTrattativa3);
		system.debug('§§§ theTrattativa3: '+theTrattativa3);

		update listTratt;

		List<Z_Righe_MDN__c> listRighe = new List<Z_Righe_MDN__c>();
		Z_Righe_MDN__c riga;
		set<Id> righeId = new Set<Id>();

		for(Trattativa__c tratta: listTratt) {
			for(Integer i=0; i<3; i++){

				riga = RigheMDN_Manager.createRigaMDN(listProd1[0], tratta);
				riga.Z_GG_Rif__c				= acc.Id;
				riga.Z_sconto_GG__c				= 1+i;
				riga.Z_Fatt_Target_Famiglia__c 	= 5000+i;
				riga.Z_Sconto_Base__c 			= 2+i;
				riga.Z_Sconto__c 				= 3+i;
				listRighe.add(riga);
			}
		}

		insert listRighe;
		System.debug('pretest');

		for(Z_Righe_MDN__c theRiga: listRighe)
			righeId.add(theRiga.Id);


		//Test.setMock(webserviceMock.class, new Mock_WS_Sconti());
		Test.setMock(webserviceMock.class, new Mock_WS_ScontiNew());

		try {
			CalloutTrigger_RigheMDNSconto.WS_Sconto(theTrattativa.Id, righeId, true);
		}
		catch(Exception e){
			system.debug('Catch Exception Test: '+e); }

		try {
			CalloutTrigger_RigheMDNSconto.WS_Sconto(theTrattativa2.Id, righeId, true);
		}
		catch(Exception e){
			system.debug('Catch Exception Test: '+e); }

		try {
			CalloutTrigger_RigheMDNSconto.WS_Sconto(theTrattativa3.Id, righeId, true);
		}
		catch(Exception e){
			system.debug('Catch Exception Test: '+e); }
	}
}