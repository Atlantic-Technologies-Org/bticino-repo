@isTest
private class Test_Fatturato {

	/*30/08/2010:ABorsani:spostato metodo dalla classe FatturatoManagerView */
	/* 27/10/2010:ABorsani: aggiornato metodo di test*/


	private static void CreaFatturatiTest(Z_Righe_MDN__c riga)
	{
		List<Z_Fatturato_Periodo__c> listFattTest=new List<Z_Fatturato_Periodo__c>();

		Date month= null;
		for(integer i=1;i<=12;i++)
		{
			month= date.newInstance(date.today().year(), i, 1);

			Z_Fatturato_Periodo__c fatt= new Z_Fatturato_Periodo__c();
			fatt.Z_Fatturato_effettivo__c = 1000;
			fatt.Z_Righe_MDN__c= riga.id;
			fatt.Z_Dal__c = month;
			fatt.Z_Al__c = date.newInstance(month.year(), i, date.daysInMonth(month.year(), i));
			listFattTest.add(fatt);
		}

		insert listFattTest;

	}

	/*Questo metodo crea dei fatturati per testare il superamento dello scostamento 1*/
	private static void CreaFatturatoScostamento1(Z_Righe_MDN__c riga)
	{
		List<Z_Fatturato_Periodo__c> listFattTest=new List<Z_Fatturato_Periodo__c>();

		Date month= null;
		for(integer i=1;i<=1;i++)
		{
			month= date.newInstance(date.today().year(), i, 1);

			Z_Fatturato_Periodo__c fatt= new Z_Fatturato_Periodo__c();
			fatt.Z_Fatturato_effettivo__c = 15000;
			fatt.Z_Righe_MDN__c= riga.id;
			fatt.Z_Dal__c = month;
			fatt.Z_Al__c = date.newInstance(month.year(), i, date.daysInMonth(month.year(), i));

			listFattTest.add(fatt);
		}

		insert listFattTest;
	}

	/* 23/02/2011:ABorsani: suddiviso il metodo in due parti, causa raggungimento
				  limite numero query*/
	/*30/08/2010:ABorsani: spostato metodo di test dalla classe FatturatoManager */
	/* 27/10/2010:ABorsani: aggiornato metodo di test*/
	static testMethod void Test_FatturatoManager_1()
	{



		Date dtFuture=Date.today();
		dtFuture=dtFuture.addDays(2);

		List<Opportunity> listOppty= new List <Opportunity>();
		List<Trattativa__c> listTratt= new List <Trattativa__c>();

		//Creazione Trattativa 01 NON associata ad un cliente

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
		acc.Z_Stato_Fatt__c = false; //BICSWITCHON vecchio valore true
		acc.Name = 'b';
		acc.Z_Partita_IVA__c = '09315660960'; //BICSWITCHON vecchio valore 00182541005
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
		acc.Z_MacroCat__c = 'GG'; //BICSWITCHON
		acc.Z_Flag_Consorzio__c = true; //BICSWITCHON
		acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
		acc.sede_invio_NC__c = true;//BICSWITCHON
		acc.sede_invio_extrasconto__c = true;//BICSWITCHON
		insert acc;

		Trattativa__c 	oppty01 =      TestMethod_Data.createTrattativaGeneric('05','Sell out', 'Famiglia', '05', 'MR02',acc,'23'); //BICSWITCHON vecchio valore tipotrat 01 passo motivo spesa
/*
        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = stageName;
        tratt.Famiglia_Articolo__c=famArt;
        tratt.Tipo_Trattativa__c = tipoTrat;
        tratt.Modalita_Recupero__c=modRec;
        tratt.Canale__c = canale;
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Anno_Dal__c='2019';
        tratt.Anno_Al__c='2024';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11';
        tratt.RecordTypeId=listRt[0].Id;
        insert tratt;
*/


		//oppty01.Fase__c				= Cost.STAGE_NAME_BOZZA;
		oppty01.Descrizione__c			= 'Test OPPTY NO ACC';
		//oppty01.Canale__c				= Cost.CANALE_SELLIN;
		//oppty01.Famiglia_Articolo__c	= Cost.FAMIGLIA;
		//oppty01.TrattativaOneShot__c		= true;  BICSWITCHON , il flag non verrà più utilizzato
		listTratt.add(oppty01);
		//Opportunity oppty01				= TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_01, Cost.STAGE_NAME_BOZZA, Cost.CANALE_SELLIN, Cost.FAMIGLIA, Cost.MR02);


		//Creazione Trattativa 02


		//Creazione Trattativa 01 NON associata ad un cliente SENZA RIGHE MDN


		/*Trattativa__c 	oppty01_noRighe =      TestMethod_Data.createTrattativaGeneric('03','Sell out', 'Famiglia', '01', 'MR02',acc,'23');//BICSWITCHON vecchio valore tipotrat 01 passo motivo spesa
		//oppty01_noRighe.Fase__c				= Cost.STAGE_NAME_BOZZA;
		oppty01_noRighe.Descrizione__c			= 'Test OPPTY NO ACC';
		//oppty01_noRighe.Canale__c				= Cost.CANALE_SELLIN;
		//oppty01_noRighe.Famiglia_Articolo__c	= Cost.FAMIGLIA;
		//oppty01_noRighe.TrattativaOneShot__c		= true;  BICSWITCHON , il flag non verrà più utilizzato
		listTratt.add(oppty01_noRighe);*/



		//Creazione altra trattativa 01 NON associata ad un cliente con periodo sul mese di gennaio
		// con fatturato target più alto


		//Creazione Trattativa 02 NON asscociata ad un cliente
		// ma con modalità di recupero Nota di credito

		//13/12/2011:ABorsani: aggiunta istruzione per ignorare il trigger
		//					Opportunity_BU_AUD_CheckModalitaRecupero quando dalla
		//					console è attivo un blocco
		VariabiliStatiche.runTestForOpptyCheckModRec = true;

		//Inserimento trattative
		//insert listTratt;

		Product2 prod = [select id,ProductCode,RecordTypeId,Z_Quantit_confezione__c,
				Z_Costo_produzione__c,Z_Sottogruppo__c,Z_Gruppo__c,Name,
				Z_Squadra__c,Z_Macrofamiglia__c,Z_Sottogruppo__r.Z_Sconto_listino_GG__c,
				Z_Sconto_listino_GG__c
		from Product2
		where isActive=true and isDeleted=false and Z_QMC__c=false
		and Z_Sottogruppo__c='' limit 1][0];
		Test.startTest();
		//Creazione riga MDN sulla trattativa
		Z_Righe_MDN__c riga=new Z_Righe_MDN__c();
		riga.Trattativa__c = oppty01.Id;
		riga.Z_Prodotto__c = prod.Id;
		insert riga;

		CreaFatturatiTest(riga);




		PageReference pageRef = Page.FatturatoManager;
		Test.setCurrentPage(pageRef);
		FatturatoManager fm= null;


		//Istanzio la classe con il parametro sulla query string di una trattativa OneShot
		/*pageRef.getParameters().put('idTrattativa', oppty01_noRighe.Id);
    	Test.setCurrentPage(pageRef);
    	fm=new FatturatoManager(new ApexPages.StandardController(oppty01_noRighe));
    	fm.CheckAndShowFatturati();


    	fm=new FatturatoManager(new ApexPages.StandardController(oppty01_noRighe));
    	fm.CheckAndShowFatturati();*/




		//Calcolo e salvo il fatturato confermato del mese di gennaio
		//fm.quickSave();
		//fm.save();



		fm=new FatturatoManager(new ApexPages.StandardController(oppty01));
		fm.CheckAndShowFatturati();

		//Istanzio la classe con la trattativa valida per 12 mesi
		pageRef.getParameters().put('idTrattativa', oppty01.Id);
		Test.setCurrentPage(pageRef);
		fm=new FatturatoManager(new ApexPages.StandardController(oppty01));
		fm.CheckAndShowFatturati();
		fm.mycalcoloTotMese();//BICSWITCHON
		fm.cancel();

		fm.quickSave();
		fm.save();
		fm.approva();
		fm.bloccaInviaInAprovazione();
		for(integer i=0;i<=12;i++)
		{
			fm.getConf(i);
			//fm.getTotFatt(i);
		}


		Test.stopTest();
	}

	/* 23/02/2011:ABorsani: parte seconda del metodo, causa raggungimento
				  limite numero query*/
	/*30/08/2010:ABorsani: spostato metodo di test dalla classe FatturatoManager */
	/* 27/10/2010:ABorsani: aggiornato metodo di test*/
	/*
	static testMethod void Test_FatturatoManager_2()
	{


		Account acc = [select id
						from Account
						limit 1];

		Date dtFuture=Date.today();
		dtFuture=dtFuture.addDays(2);

		List<Opportunity> listOppty= new List <Opportunity>();


		Opportunity oppty02_Cliente						= TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_02, Cost.STAGE_NAME_BOZZA, Cost.CANALE_SELLIN, Cost.FAMIGLIA, Cost.MR02);
		oppty02_Cliente.Name							= 'Test OPPTY NO ACC';
		oppty02_Cliente.AccountId 						= acc.Id;
		oppty02_Cliente.Z_Val_Year_Dal__c				= String.valueOf(dtFuture.year());
		oppty02_Cliente.Z_Val_Year_Al__c				= String.valueOf(dtFuture.year());
		oppty02_Cliente.Z_Val_Month_Dal__c				= '01';
		oppty02_Cliente.Z_Val_Month_Al__c				= '12';
		oppty02_Cliente.CloseDate						= dtFuture;
		oppty02_Cliente.Z_Tipo_MDN__c					= 'mio tipo';
		oppty02_Cliente.Z_Fatturato_Target__c 			= 1000;
		oppty02_Cliente.z_Flag_OneShot__c				= false;
		listOppty.add(oppty02_Cliente);

		//Creazione Trattativa 02 NON asscociata ad un cliente
		// ma con modalità di recupero Nota di credito

		Opportunity oppty02_NC				= TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_02, Cost.STAGE_NAME_BOZZA, Cost.CANALE_SELLIN, Cost.FAMIGLIA, Cost.MR02);
		oppty02_NC.Name						= 'Test OPPTY 02';
		oppty02_NC.AccountId 				= acc.Id;
		oppty02_NC.Z_Val_Year_Dal__c		= String.valueOf(dtFuture.year());
		oppty02_NC.Z_Val_Year_Al__c			= String.valueOf(dtFuture.year());
		oppty02_NC.Z_Val_Month_Dal__c		= '01';
		oppty02_NC.Z_Val_Month_Al__c		= '12';
		oppty02_NC.CloseDate				= dtFuture;
		oppty02_NC.Z_Fatturato_Target__c 	= 1000;
		oppty02_NC.z_Flag_OneShot__c		= false;
		oppty02_NC.Z_InsFattCompl__c 		= false;
		oppty02_NC.Z_Tipo_MDN__c 			= 'my MDN type';
		listOppty.add(oppty02_NC);

		//13/12/2011:ABorsani: aggiunta istruzione per ignorare il trigger
    	//					Opportunity_BU_AUD_CheckModalitaRecupero quando dalla
    	//					console è attivo un blocco
    	VariabiliStatiche.runTestForOpptyCheckModRec = true;

		//Inserimento trattative
		insert listOppty;

		//02/05/2017:ABorsani:aggiunto campi Z_QtaMinAcq__c, Z_CostoPDB__c
		Product2 prod = [select id,ProductCode,RecordTypeId,Z_Quantit_confezione__c,
								Z_Costo_produzione__c,Z_Sottogruppo__c,Z_Gruppo__c,Name,
								Z_Squadra__c,Z_Macrofamiglia__c,Z_Sottogruppo__r.Z_Sconto_listino_GG__c,
								Z_Sconto_listino_GG__c, Z_QtaMinAcq__c, Z_CostoPDB__c
		                 from Product2
						 where isActive=true and isDeleted=false and Z_QMC__c=false
							        and Z_Sottogruppo__c='' limit 1][0];

		//Creazione riga MDN sulla trattativa
		Z_Righe_MDN__c riga=new Z_Righe_MDN__c();
		riga.Z_Prodotto__c = prod.Id;

		//Creo una riga MDN sulla trattativa 02
		Z_Righe_MDN__c riga_02 = new Z_Righe_MDN__c();
		riga_02.Z_Trattativa__c = oppty02_NC.Id;
		riga_02.Z_Prodotto__c = riga.Z_Prodotto__c;
		insert riga_02;

		Test.startTest();

		PageReference pageRef = Page.FatturatoManager;
    	Test.setCurrentPage(pageRef);
    	FatturatoManager fm= null;

		pageRef = Page.FatturatoManager;
		fm= null;

		pageRef.getParameters().put('idTrattativa', oppty02_Cliente.Id);
    	Test.setCurrentPage(pageRef);
    	fm=new FatturatoManager(new ApexPages.StandardController(oppty02_Cliente));
    	fm.CheckAndShowFatturati();

		//Aggiorno la tratattiva su "Negoziazione"
		oppty02_Cliente.StageName = Cost.STAGE_NAME_NEGOZIAZIONE;
		update oppty02_Cliente;

		//Aggiorno la tratattiva su "Chiusa Vinta"
		oppty02_Cliente.StageName = Cost.STAGE_NAME_VINTA;
		update oppty02_Cliente;

		//Creo una riga MDN sulla trattativa 02 con cliente
		Z_Righe_MDN__c riga_02Cliente = RigheMDN_Manager.createRigaMDN(prod,oppty02_Cliente);
		riga_02Cliente.Z_Fatt_Target_Famiglia__c = 5000;
		riga_02Cliente.Z_Sconto_Base__c = 10;
		//riga_02Cliente.OwnerId= UserInfo.getUserId();
		insert riga_02Cliente;

		pageRef = Page.FatturatoManager;
		fm= null;

		pageRef.getParameters().put('idTrattativa', oppty02_Cliente.Id);
    	Test.setCurrentPage(pageRef);
    	fm=new FatturatoManager(new ApexPages.StandardController(oppty02_Cliente));
    	fm.CheckAndShowFatturati();

    	system.debug('$$$ fm.rf '+fm.rf);
		fm.rf.get(0).righeFattPer.get(0).Z_Fatt_pot__c = -1;
    	//Premo il bottone "Calcola" affinché sia coperta parte del codice
    	fm.quickSave();

    	fm.rf.get(0).righeFattPer.get(0).Z_Fatt_pot__c = -2;
    	fm.rf.get(0).righeFattPer.get(0).Z_Confermato__c = true;
    	//Premo il bottone "Calcola" affinché sia mostrato l'avviso
    	fm.quickSave();


		oppty02_NC = [select id,StageName from Opportunity where id=:oppty02_NC.Id];
		oppty02_NC.StageName =Cost.STAGE_NAME_NEGOZIAZIONE;
		update oppty02_NC;

		oppty02_NC.StageName =Cost.STAGE_NAME_VINTA;
		update oppty02_NC;

		//Istanzio la classe con la trattativa 02
    	pageRef.getParameters().put('idTrattativa', oppty02_NC.Id);
    	Test.setCurrentPage(pageRef);
    	fm=new FatturatoManager(new ApexPages.StandardController(oppty02_NC));
    	fm.CheckAndShowFatturati();

    	//Aggiorno la trattativa affinché cambi il systemmodstamp
    	oppty02_NC.Description='descr';
    	update oppty02_NC;
    	//Premo il bottone "Calcola" affinché sia mostrato l'avviso
    	fm.quickSave();
    	//Premo il bottone "Calcola" affinché sia mostrato l'avviso
    	fm.Save();

    	Test.stopTest();
	}

	//Copertura metodo FatturatoManager.controllaAbilitazioneProfiliPerConferma
	static testMethod void Test_FatturatoManager_3(){

		Account acc = [select id
						from Account
						limit 1];

		Date dtFuture=Date.today();
		dtFuture=dtFuture.addDays(2);

		List<Opportunity> listOppty= new List <Opportunity>();

		//Creazione Trattativa 01 NON associata ad un cliente
		Opportunity oppty01				= TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_01, Cost.STAGE_NAME_BOZZA, Cost.CANALE_SELLIN, Cost.FAMIGLIA, Cost.MR02);
		oppty01.AccountId 				= acc.Id;
		oppty01.Name					= 'Test OPPTY NO ACC';
		oppty01.Z_Val_Year_Dal__c		= String.valueOf(dtFuture.year());
		oppty01.Z_Val_Year_Al__c		= String.valueOf(dtFuture.year());
		oppty01.Z_Val_Month_Dal__c		= '01';
		oppty01.Z_Val_Month_Al__c		= '12';
		oppty01.CloseDate				= dtFuture;
		oppty01.Z_Tipo_MDN__c			= 'mio tipo';
		oppty01.Z_Fatturato_Target__c 	= 1000;
		oppty01.z_Flag_OneShot__c		= false;
		listOppty.add(oppty01);

		//13/12/2011:ABorsani: aggiunta istruzione per ignorare il trigger
		//					Opportunity_BU_AUD_CheckModalitaRecupero quando dalla
		//					console è attivo un blocco
		VariabiliStatiche.runTestForOpptyCheckModRec = true;

		//Inserimento trattative
		insert listOppty;

		Product2 prod = [select id,ProductCode,RecordTypeId,Z_Quantit_confezione__c,
								Z_Costo_produzione__c,Z_Sottogruppo__c,Z_Gruppo__c,Name,
								Z_Squadra__c,Z_Macrofamiglia__c,Z_Sottogruppo__r.Z_Sconto_listino_GG__c,
								Z_Sconto_listino_GG__c
						 from Product2
						 where isActive=true and isDeleted=false and Z_QMC__c=false
									and Z_Sottogruppo__c='' limit 1][0];

		//Creazione riga MDN sulla trattativa
		Z_Righe_MDN__c riga=new Z_Righe_MDN__c();
		riga.Z_Trattativa__c = oppty01.Id;
		riga.Z_Prodotto__c = prod.Id;
		insert riga;

		CreaFatturatiTest(riga);

		Test.startTest();

		ApexPages.StandardController stdCtrl = new ApexPages.StandardController(oppty01);
		Map<String, String> mapParams = ApexPages.currentPage().getParameters();
		mapParams.put(FatturatoManager.paramIdTratt, oppty01.Id);

		FatturatoManager fm = new FatturatoManager(stdCtrl);
		fm.controllaAbilitazioneProfiliPerConferma();

		Test.stopTest();
	}

	static testMethod void Test_FatturatoManager_4(){

		Account acc = [select id
						from Account
						limit 1];

		Date dtFuture=Date.today();
		dtFuture=dtFuture.addDays(2);

		List<Opportunity> listOppty= new List <Opportunity>();

		//Creazione Trattativa 01 NON associata ad un cliente
		Opportunity oppty01				= TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_01, Cost.STAGE_NAME_BOZZA, Cost.CANALE_SELLIN, Cost.FAMIGLIA, Cost.MR02);
		oppty01.AccountId 				= acc.Id;
		oppty01.Name					= 'Test OPPTY NO ACC';
		oppty01.Z_Val_Year_Dal__c		= String.valueOf(dtFuture.year());
		oppty01.Z_Val_Year_Al__c		= String.valueOf(dtFuture.year());
		oppty01.Z_Val_Month_Dal__c		= '01';
		oppty01.Z_Val_Month_Al__c		= '12';
		oppty01.CloseDate				= dtFuture;
		oppty01.Z_Tipo_MDN__c			= 'mio tipo';
		oppty01.Z_Fatturato_Target__c 	= 1000;
		oppty01.z_Flag_OneShot__c		= false;
		listOppty.add(oppty01);

		//13/12/2011:ABorsani: aggiunta istruzione per ignorare il trigger
		//					Opportunity_BU_AUD_CheckModalitaRecupero quando dalla
		//					console è attivo un blocco
		VariabiliStatiche.runTestForOpptyCheckModRec = true;

		//Inserimento trattative
		insert listOppty;

		Product2 prod = [select id,ProductCode,RecordTypeId,Z_Quantit_confezione__c,
								Z_Costo_produzione__c,Z_Sottogruppo__c,Z_Gruppo__c,Name,
								Z_Squadra__c,Z_Macrofamiglia__c,Z_Sottogruppo__r.Z_Sconto_listino_GG__c,
								Z_Sconto_listino_GG__c
						 from Product2
						 where isActive=true and isDeleted=false and Z_QMC__c=false
									and Z_Sottogruppo__c='' limit 1][0];

		//Creazione riga MDN sulla trattativa
		Z_Righe_MDN__c riga=new Z_Righe_MDN__c();
		riga.Z_Trattativa__c = oppty01.Id;
		riga.Z_Prodotto__c = prod.Id;
		insert riga;

		CreaFatturatiTest(riga);

		update new Opportunity(id			= oppty01.Id,
								stageName 	= Cost.STAGE_NAME_NEGOZIAZIONE);

		//Approvazione trattativa
		update new Opportunity(id			= oppty01.Id,
								stageName 	= Cost.STAGE_NAME_VINTA);

		Test.startTest();

		ApexPages.StandardController stdCtrl = new ApexPages.StandardController(oppty01);
		Map<String, String> mapParams = ApexPages.currentPage().getParameters();
		mapParams.put(FatturatoManager.paramIdTratt, oppty01.Id);

		FatturatoManager fm = new FatturatoManager(stdCtrl);
		fm.CheckAndShowFatturati();
		fm.save();

		Test.stopTest();
	}


	static testMethod void Test_RigheFatturato()
	{


		Account acc = [select id
						from Account
						limit 1];

		Date dtFuture=Date.today();
		dtFuture=dtFuture.addDays(2);

		//Creazione Trattativa 01 NON associata ad un cliente

		Opportunity oppty01			= TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_01, Cost.STAGE_NAME_BOZZA, Cost.CANALE_SELLIN, Cost.FAMIGLIA, Cost.MR02);
		oppty01.Name				= 'Test OPPTY NO ACC';
		oppty01.Z_Val_Year_Dal__c	= String.valueOf(dtFuture.year());
		oppty01.Z_Val_Year_Al__c	= String.valueOf(dtFuture.year());
		oppty01.Z_Val_Month_Dal__c	= '01';
		oppty01.Z_Val_Month_Al__c	= '12';
		oppty01.CloseDate			= dtFuture;
		oppty01.AccountId 			= acc.Id;
		//Inserimento trattativa 01 NON associata ad un cliente
		insert oppty01;

		//Creazione riga MDN sulla trattativa
		Z_Righe_MDN__c riga=new Z_Righe_MDN__c();
		riga.Z_Trattativa__c = oppty01.Id;
		riga.Z_Prodotto__c = [select id from Product2
							  where isActive=true and isDeleted=false and Z_QMC__c=false
							        and Z_Sottogruppo__c='' limit 1][0].id;
		insert riga;

		Test.startTest();

		//Creo l'istanza della classe
		RigheFatturato rf=new RigheFatturato(riga);

		//Richiamo il metodo getFattPeriodo variando il parametro di ingresso
		rf.getFattPeriodo(0);
		rf.getFattPeriodo(1);
		rf.getFattPeriodo(2);
		rf.getFattPeriodo(3);
		rf.getFattPeriodo(4);
		rf.getFattPeriodo(5);
		rf.getFattPeriodo(6);
		rf.getFattPeriodo(7);
		rf.getFattPeriodo(8);
		rf.getFattPeriodo(9);
		rf.getFattPeriodo(10);
		rf.getFattPeriodo(11);
		rf.getFattPeriodo(12);

		rf.getRecPeriodo(0);
		rf.getRecPeriodo(1);
		rf.getRecPeriodo(2);
		rf.getRecPeriodo(3);
		rf.getRecPeriodo(4);
		rf.getRecPeriodo(5);
		rf.getRecPeriodo(6);
		rf.getRecPeriodo(7);
		rf.getRecPeriodo(8);
		rf.getRecPeriodo(9);
		rf.getRecPeriodo(10);
		rf.getRecPeriodo(11);
		rf.getRecPeriodo(12);

		 List<Z_Fatturato_Periodo__c> listFattPer = new List<Z_Fatturato_Periodo__c>();

		//Creo i fatturati sulla riga
        for(integer i=0;i<12;i++)
        {
        	Z_Fatturato_Periodo__c f = new Z_Fatturato_Periodo__c();
        	f.Z_Fatt_Pot__c = 1;
        	f.Z_Fatturato_Effettivo__c = 0;
        	f.Z_Confermato__c = false;
        	f.Z_Righe_MDN__c = riga.id;
        	listFattPer.add(f);

        }

        insert listFattPer;

		riga =[Select id, Name, Z_Codice_prodotto__c, Z_Fatt_Target_Famiglia__c, Z_Fatt_Sconto_Finale__c,
        					Z_Recupero_Effettivo__c,
        				(Select id, Name, Z_Fatturato_Effettivo__c, Z_Dal__c, Z_Al__c, Z_Confermato__c,
        				  Z_Fatt_Pot__c, Z_Rec_Pot__c, Z_Recupero_Effettivo__c
        				 From Righe_fatturato__r order by Z_Dal__c)
        		 From Z_Righe_MDN__c where id=:riga.Id];

		rf=new RigheFatturato(riga);
		//Valorizzo la variabile
		Decimal value= rf.fatturatoTotale;
		value = rf.recTot;

		//Cancello i fatturati
		delete listFattPer;
		listFattPer.clear();

		//Creo ed inserisco il fatturati per la stessa riga
        for(integer i=0;i<12;i++)
        {
        	Z_Fatturato_Periodo__c f = new Z_Fatturato_Periodo__c();
        	f.Z_Fatt_Pot__c = null;
        	f.Z_Fatturato_Effettivo__c = 0;
        	f.Z_Confermato__c = false;
        	f.Z_Righe_MDN__c = riga.id;
        	listFattPer.add(f);
        }
		insert listFattPer;

		riga =[Select id, Name, Z_Codice_prodotto__c, Z_Fatt_Target_Famiglia__c, Z_Fatt_Sconto_Finale__c,
        					Z_Recupero_Effettivo__c,
        				(Select id, Name, Z_Fatturato_Effettivo__c, Z_Dal__c, Z_Al__c, Z_Confermato__c,
        				  Z_Fatt_Pot__c, Z_Rec_Pot__c, Z_Recupero_Effettivo__c
        				 From Righe_fatturato__r order by Z_Dal__c)
        		 From Z_Righe_MDN__c where id=:riga.Id];

		rf=new RigheFatturato(riga);

		for(Z_Fatturato_Periodo__c f: listFattPer)
        {
        	f.Z_Fatt_Pot__c = 0;
        	f.Z_Fatturato_Effettivo__c = 1;
        	f.Z_Confermato__c = true;
        }

        update listFattPer;

        riga =[Select id, Name, Z_Codice_prodotto__c, Z_Fatt_Target_Famiglia__c, Z_Fatt_Sconto_Finale__c,
        					Z_Recupero_Effettivo__c,
        				(Select id, Name, Z_Fatturato_Effettivo__c, Z_Dal__c, Z_Al__c, Z_Confermato__c,
        				  Z_Fatt_Pot__c, Z_Rec_Pot__c, Z_Recupero_Effettivo__c
        				 From Righe_fatturato__r order by Z_Dal__c)
        		 From Z_Righe_MDN__c where id=:riga.Id];

        rf=new RigheFatturato(riga);

     	//Cancello i fatturati
		delete listFattPer;
		listFattPer.clear();

		for(integer i=0;i<12;i++)
        {
        	Z_Fatturato_Periodo__c f = new Z_Fatturato_Periodo__c();
        	f.Z_Fatt_Pot__c = 0;
        	f.Z_Fatturato_Effettivo__c = null;
        	f.Z_Confermato__c = true;
        	f.Z_Righe_MDN__c = riga.id;
        	listFattPer.add(f);
        }
		insert listFattPer;

		riga =[Select id, Name, Z_Codice_prodotto__c, Z_Fatt_Target_Famiglia__c, Z_Fatt_Sconto_Finale__c,
        					Z_Recupero_Effettivo__c,
        				(Select id, Name, Z_Fatturato_Effettivo__c, Z_Dal__c, Z_Al__c, Z_Confermato__c,
        				  Z_Fatt_Pot__c, Z_Rec_Pot__c, Z_Recupero_Effettivo__c
        				 From Righe_fatturato__r order by Z_Dal__c)
        		 From Z_Righe_MDN__c where id=:riga.Id];

        rf=new RigheFatturato(riga);

		Test.stopTest();
	}


	static testMethod void Test_FattProdotto()
	{


		Account acc = [select id
						from Account
						limit 1];

		Date dtFuture=Date.today();
		dtFuture=dtFuture.addDays(2);

		//Creazione Trattativa 01 NON associata ad un cliente

		Opportunity oppty01 		= TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_01, Cost.STAGE_NAME_BOZZA, Cost.CANALE_SELLIN, Cost.FAMIGLIA, Cost.MR02);
		oppty01.Name				= 'Test OPPTY NO ACC';
		oppty01.Z_Val_Year_Dal__c	= String.valueOf(dtFuture.year());
		oppty01.Z_Val_Year_Al__c	= String.valueOf(dtFuture.year());
		oppty01.Z_Val_Month_Dal__c	= '01';
		oppty01.Z_Val_Month_Al__c	= '12';
		oppty01.CloseDate			= dtFuture;
		//Inserimento trattativa 01 NON associata ad un cliente
		insert oppty01;



		Product2 macroFam = [select id
							 from Product2
							 limit 1];

		//Creazione riga MDN sulla trattativa
		Z_Righe_MDN__c riga=new Z_Righe_MDN__c();

		riga.Z_Trattativa__c = oppty01.Id;
		riga.Z_Prodotto__c = macroFam.id;
		insert riga;

		//Creo un fatturato di test
		Z_Fatturato_Periodo__c fatt= new Z_Fatturato_Periodo__c();
		fatt.Z_Fatturato_effettivo__c = 1000;
		fatt.Z_Righe_MDN__c= riga.id;
		fatt.Z_Dal__c = date.newInstance(date.today().year(), 1, 1);
		fatt.Z_Al__c = date.newInstance(date.today().year(), 1, 31);
		insert fatt;

		Test.startTest();

		FattProdotto fp = new FattProdotto(riga,'','');

		fp= new FattProdotto(fatt);

		Test.stopTest();

	}
*/
	@testSetup
	static void generateData(){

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
		Account accGG = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
		accGG.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
		accGG.sede_invio_NC__c = true;//BICSWITCHON
		accGG.sede_invio_extrasconto__c = true;//BICSWITCHON
		insert accGG;
		WFCAFGUtilities.stop = false;
		//BICSWITCHON
		Id pricebookId = Test.getStandardPricebookId();
		PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c();
		cs.StandardPricebookID__c=pricebookId;
		insert cs;
		//Creazione di un prodotto di tipo Macrofamiglia
		Product2 macroFam = new Product2(
				Name 			= 'My Macrofamiglia',
				ProductCode 	= 'CIV.',
				RecordTypeId 	= Cost.RECORD_TYPE_MACROFAMIGLIA,
				Z_MDN__c 		= Cost.NEGOZIAZIONE_07,
				IsActive 		= true);
		insert macroFam;

		MDN__c mdnCS = TestMethod_Data.createMDNCustomSetting();
	}

}