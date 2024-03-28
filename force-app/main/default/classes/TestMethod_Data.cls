@isTest
public class TestMethod_Data {

	public static Z_Progetto__c createProgetto()
	{
		Account acc = createAccount();
		acc.Name='ACC for creaProg';
		acc.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
		// 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
		acc.Z_MacroCat__c=Cost.MACROCAT_GG;

		acc.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';

		//22/12/2020:fpini:aggiornamento validation rule extrasconto
		acc.sede_invio_extrasconto__c = true;
		acc.Z_Flag_SedeOmaggio__c = true;
		acc.sede_invio_NC__c = true;

		insert acc;

		Z_Progetto__c prg = new Z_Progetto__c();
		prg.z_account__c= acc.Id;
		prg.name= 'ZZ_Prg_Prova';
		prg.z_tipo_di_opportunita__c='LAVORO';
		prg.z_stato_dell_opportunit__c='IN PROGETTAZIONE';
		prg.z_apertura_effettiva_del_progetto__c=Date.today();
		prg.z_mercato__c='TERZIARIO';
		prg.z_settore_di_mercato__c='STRUTTURE SPORTIVE';
		prg.Z_Categoria_Lavoro__c = 'STADIO';
		prg.z_potenziale_ie__c=17000;
		prg.z_indirizzo__c='via Brioschi';
		prg.z_citta__c='Varese';
		prg.z_cap__c='21100';
		prg.z_provincia__c='VA';
		prg.z_nazione__c='IT';
		prg.Trimestre_primo_ordine__c = 'Q3 - 2025';
		prg.Z_Fonte_Opportunita__c = 'Nessuna Fonte';
		prg.Z_Tipo_Lavoro__c = 'Nuovo';
		prg.Z_RegionCompetenza__c = 'R02';
		prg.Z_Chiusura_Prevista_Progetto__c = Date.Today();
		prg.Z_Potenziale_IE__c = 100;
		return prg;
	}

	public static Z_AccordoMHR__c createAccordoImmobiliare(String projectId) {
		Account acc = createAccount();
		acc.Name='ACC for creaAccImmob';
		acc.Z_Macrocategoria_BT__c = Cost.MACROCAT_GG;
		acc.Z_MacroCat__c = Cost.MACROCAT_GG;
		acc.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';

		//22/12/2020:fpini:aggiornamento validation rule extrasconto
		acc.sede_invio_extrasconto__c = true;
		acc.Z_Flag_SedeOmaggio__c = true;
		acc.sede_invio_NC__c = true;

		insert acc;

		Z_AccordoMHR__c newAccordo = new Z_AccordoMHR__c(
				Z_Account__c = acc.Id,
				Z_Progetto__c = projectId
		);
		return newAccordo;
	}

	public static Z_PuntoVendita__c createPuntoVendita(String AccountId)
	{
		Z_PuntoVendita__c pv = new Z_PuntoVendita__c();
		pv.Z_ACCOUNTID__c = AccountId;
		return pv;
	}

	public static Z_RichiestaAllestimento__c createRichiestaAllestimento(String PuntoVenditaId, String AccountId)
	{
		Z_RichiestaAllestimento__c ra = new Z_RichiestaAllestimento__c();
		ra.Z_Account__c = AccountId;
		ra.Z_PuntoVendita__c = PuntoVenditaId;
		return ra;
	}

	public static Z_AllestimentoPV__c createAllestimentoPuntoVendita()
	{
		Z_AllestimentoPV__c apv = new Z_AllestimentoPV__c();
		apv.Z_Dimensione__c = '80x200';
		apv.Z_CaratteristicaAllestimento__c = 'Autoportante';
		apv.Z_TipologiaAllestimento__c = 'Parete Domotica';
		apv.Z_Installazione__c = 'Installazione Presso Punto Vendita';
		return apv;
	}

	public static Z_TipologiaAllestimento__c createTipologiaAllestimento()
	{
		Z_TipologiaAllestimento__c ta = new Z_TipologiaAllestimento__c();
		ta.Name = 'Totem';
		ta.Z_CaratteristicaAllestimento__c = false;
		ta.Z_DimensionePersonalizzata__c = false;
		ta.Z_ValoriDimensione__c = '180x60x60';
		ta.Z_ValoriInstallazione__c = 'Installazione Presso Punto Vendita;Installazione su spedizione';
		return ta;
	}

	public static Z_ProdottoAllestimento__c createProdottoAllestimento(String allestimantoPVId, String immagineProdottoId){
		Z_ProdottoAllestimento__c pa = new Z_ProdottoAllestimento__c();
		pa.Z_AllestimentoPuntoVendita__c = allestimantoPVId;
		pa.Z_ImmagineProdotto__c = immagineProdottoId;
		return pa;
	}

	public static Z_ImmagineProdotto__c createImmagineProdotto(){
		Z_ImmagineProdotto__c ip = new Z_ImmagineProdotto__c();
		ip.Name = 'Pannello Matix';
		ip.Z_Codice__c = 'PannelloMatix';
		ip.Z_TipologiaAllestimento__c = 'Totem';
		return ip;
	}

	public static Z_AllestimentoPV__c createAllestimentoPuntoVendita(String richiestaAllestimentoId){
		Z_AllestimentoPV__c apv = new Z_AllestimentoPV__c();
		apv.Z_CaratteristicaAllestimento__c = 'Da parete';
		apv.Z_Dimensione__c = '180x60x60';
		apv.Z_Installazione__c = 'Installazione Presso Punto Vendita';
		apv.Z_RichiestaAllestimento__c = richiestaAllestimentoId;
		apv.Z_Stato__c = 'Da approvare';
		apv.Z_TipologiaAllestimento__c = 'Totem';
		return apv;
	}

	public static Z_Progetto__c createProgettoBis()
	{
		Account acc = createAccount();
		acc.Name='ACC prgBis';
		acc.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
		// 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
		acc.Z_MacroCat__c=Cost.MACROCAT_GG;

		acc.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';

		//22/12/2020:fpini:aggiornamento validation rule extrasconto
		acc.sede_invio_extrasconto__c = true;
		acc.Z_Flag_SedeOmaggio__c = true;
		acc.sede_invio_NC__c = true;

		insert acc;

		Z_Progetto__c prg = new Z_Progetto__c();
		prg.z_account__c= acc.Id;
		prg.name= 'ZZ_Prg_Prova Bis';
		prg.z_tipo_di_opportunita__c='LAVORO';
		prg.z_stato_dell_opportunit__c='IN PROGETTAZIONE';
		prg.z_apertura_effettiva_del_progetto__c=Date.today();
		prg.z_mercato__c='TERZIARIO';
		prg.z_settore_di_mercato__c='STRUTTURE SPORTIVE';
		prg.Z_Categoria_Lavoro__c = 'STADIO';
		prg.z_potenziale_ie__c=17000;
		prg.z_indirizzo__c='via Brioschi';
		prg.z_citta__c='Varese';
		prg.z_cap__c='21100';
		prg.z_provincia__c='VA';
		prg.z_nazione__c='IT';
		prg.Trimestre_primo_ordine__c = 'Q3 - 2025';
		prg.Z_Fonte_Opportunita__c = 'Nessuna Fonte';
		prg.Z_Tipo_Lavoro__c = 'Nuovo';
		prg.Z_RegionCompetenza__c = 'R02';
		prg.Z_Chiusura_Prevista_Progetto__c = Date.Today();
		prg.Z_Potenziale_IE__c = 100;
		return prg;
	}

	public static Z_Progetto__c createBando(){

		Account acc = createAccount();
		acc.Name='ACC Bando';
		acc.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
		// 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
		acc.Z_MacroCat__c=Cost.MACROCAT_GG;

		acc.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';

		//22/12/2020:fpini:aggiornamento validation rule extrasconto
		acc.sede_invio_extrasconto__c = true;
		acc.Z_Flag_SedeOmaggio__c = true;
		acc.sede_invio_NC__c = true;

		insert acc;

		return createBando(acc);
	}

	public static Z_Progetto__c createBando(Account acc){

		Z_Progetto__c prg = new Z_Progetto__c();
		prg.z_account__c= acc.Id;
		prg.name= 'ZZ_Bnd_Prova';
		prg.z_tipo_di_opportunita__c='SEGNALAZIONE';
		prg.z_stato_dell_opportunit__c='APERTA';
		prg.z_apertura_effettiva_del_progetto__c=Date.today();
		prg.z_mercato__c='TERZIARIO';
		prg.z_settore_di_mercato__c='STRUTTURE SPORTIVE';
		prg.Z_Categoria_Lavoro__c = 'STADIO';
		prg.z_potenziale_ie__c=17000;
		prg.z_indirizzo__c='via Brioschi';
		prg.z_citta__c='Varese';
		prg.z_cap__c='21100';
		prg.z_provincia__c='VA';
		prg.z_nazione__c='IT';
		prg.Trimestre_primo_ordine__c = 'Q3 - 2025';
		prg.Z_Fonte_Opportunita__c = 'Bando';
		prg.Z_Nome_Bando__c = 'ID 112233';
		prg.Z_Tipo_Lavoro__c = 'Nuovo';
		prg.Z_RegionCompetenza__c = 'R02';
		return prg;
	}

	//14/03/2013:ABorsani: creato metodo
	public static Z_Progetto__c createProgetto(Account acc,Z_CAP__c cap, Z_Nazione__c nazione){

		Date dtToday = Date.today();
		Z_Progetto__c prg               = new Z_Progetto__c();
		prg.z_account__c                = acc.Id;
		prg.name                        = 'ZZ_Prg_Prova';
		prg.z_tipo_di_opportunita__c    = 'LAVORO';
		prg.z_stato_dell_opportunit__c  = 'IN PROGETTAZIONE';
		prg.z_apertura_effettiva_del_progetto__c= dtToday ;
		prg.z_mercato__c                = 'TERZIARIO';
		prg.z_settore_di_mercato__c     = 'STRUTTURE SPORTIVE';
		prg.Z_Categoria_Lavoro__c       = 'STADIO';
		prg.z_potenziale_ie__c          = 17000;
		prg.z_indirizzo__c              = 'via Brioschi';
		prg.z_citta__c                  = cap.Z_Localit__c;
		prg.z_cap__c                    = cap.Name;
		prg.z_provincia__c              = cap.Z_Provincia__c;
		prg.z_nazione__c                = 'IT';
		prg.Trimestre_primo_ordine__c = 'Q3 - 2025';
		prg.Z_Fonte_Opportunita__c      = 'Nessuna Fonte';
		prg.Z_Tipo_Lavoro__c            = 'Nuovo';
		prg.Z_RegionCompetenza__c       = 'R02';
		prg.Z_Chiusura_Prevista_Progetto__c = dtToday;
		prg.Z_Potenziale_IE__c          = 100;
		return prg;
	}

	public static Z_Clienti_Coinvolti__c createClienteCoinvolto(Z_Progetto__c prg)
	{
		Account acc = createAccount();
		acc.Name = 'Test acc cc';
		acc.Z_Partita_IVA__c = '12215610150';
		acc.Z_Codice_Fiscale__c = '1112223333';
		acc.BillingStreet = 'VIA test cc';
		acc.Z_Posta_Elettronica__c = 'c@d.it';
		acc.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
		// 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
		acc.Z_MacroCat__c=Cost.MACROCAT_GG;
		acc.Z_Stato_Cliente__c='Attivo';
		acc.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';

		//22/12/2020:fpini:aggiornamento validation rule extrasconto
		acc.sede_invio_extrasconto__c = true;
		acc.Z_Flag_SedeOmaggio__c = true;
		acc.sede_invio_NC__c = true;

		insert acc;
		Z_Clienti_Coinvolti__c cc = new Z_Clienti_Coinvolti__c();
		cc.Z_Account__c = acc.Id;
		cc.Z_Progetto__c = prg.Id;
		cc.Z_Ruolo_Cliente__c = 'Non definito';
		return cc;
	}

	public static Z_Clienti_Coinvolti__c createClienteCoinvoltoAcc(Z_Progetto__c prg, Account acc)
	{
		Z_Clienti_Coinvolti__c cc = new Z_Clienti_Coinvolti__c();
		cc.Z_Utente__c = acc.OwnerId;
		cc.Z_Account__c = acc.Id;
		cc.Z_Progetto__c = prg.Id;
		return cc;
	}

/*Dario Buitta 2023-09-19 Pulizia
	//  Creazione Risultato Progetto
	public static Z_Risultati__c createRisultati(Z_Progetto__c prg, id cncBt)
	{
		Z_Risultati__c ri = new Z_Risultati__c();
		ri.Z_Data_di_Inserimento__c = date.today();
		ri.Z_Fatturato_Target__c = 1000;
		ri.Z_Fatturato_Effettivo__c = 450;
		ri.Z_Progetto__c = prg.id;
		ri.Z_Concorrente__c = cncBt;
		return ri;
	}*/

	//  Creazione Dati Economici Progetto
	public static Potenziale__c createDatiEconomici(Z_Progetto__c prg, id cncBt)
	{
		Potenziale__c de = new Potenziale__c();
		de.BaseNegoziata__c = 1000;
		de.Famiglia__c = 'CIVILE';
		de.PotenzialeFTC__c = 1000;
		de.Potenziale__c = 450;
		de.PrescrittoRR__c = 2300;
		de.IdProgetto__c = prg.id;
		de.Progetto__c = prg.id;
		de.Concorrenti__c = 'BT - Bticino';
		de.Stato__c = 'OK';
		de.Venduto__c = 2000;
		return de;
	}

	// Crea Concorrenti per risultati progetto
	public static List<Z_Concorrente_tab__c> createCncRisultati()
	{
		list<Z_Concorrente_tab__c> listcnc = new list<Z_Concorrente_tab__c>();
		list<String> tipoCnc = new list<String>{ Cost.ConcorrenteBT, 'LE', 'GP'};

		for (String cnc :tipocnc) {
			listcnc.Add(new Z_Concorrente_tab__c ( Name = cnc));
		}
		return listcnc;
	}

	/* 11/02/2015:ABorsani:commentata e sotituita con metodo generico
	//Creazione Trattativa 01
	public static Opportunity createOpty01(Account acc){
		Date dtFuture=Date.today();
		dtFuture=dtFuture.addDays(2);

		Opportunity oppty01=new Opportunity();
		oppty01.stageName=Cost.STAGE_NAME_BOZZA;
		oppty01.Z_Tipo_Negoziazione__c=Cost.NEGOZIAZIONE_01;
		oppty01.Name='Test OPPTY 01';
		oppty01.AccountId = acc.Id;
		oppty01.Z_Canale__c=Cost.CANALE_SELLIN;
		oppty01.Z_Famiglia_Articolo__c = Cost.ARTICOLO;
		oppty01.Z_Val_Year_Dal__c=String.valueOf(dtFuture.year());
		oppty01.Z_Val_Year_Al__c=String.valueOf(dtFuture.year());
		oppty01.Z_Val_Month_Dal__c='01';
		oppty01.Z_Val_Month_Al__c='12';
		oppty01.CloseDate=dtFuture;

		oppty01.Z_Tipo_MDN__c = 'mio tipo MDN';

		return oppty01;
	}
	*/

	public static Opportunity createOptyMo07(Account acc)
	{
		Date dtFuture=Date.today();
		dtFuture=dtFuture.addDays(2);

		Opportunity opty = new Opportunity();
		opty.stageName=Cost.STAGE_NAME_BOZZA;
		opty.Z_Tipo_Negoziazione__c=Cost.NEGOZIAZIONE_07;
		opty.Z_Canale__c=Cost.CANALE_SELLOUT;
		opty.Name='Test OPPTY MO';
		opty.CloseDate=dtFuture;
		opty.Z_Modalita_di_recupero__c=Cost.MR01;
		opty.Z_Valido_dal__c=Date.today();
		opty.Z_Val_al__c=dtFuture;
		opty.Z_GGRiferimento__c=acc.id;
		opty.Z_Sede_Invio_Materiale_Omaggio__c=acc.id;
		opty.AccountId=acc.id;
		opty.Z_Famiglia_Articolo__c=Cost.FAMIGLIA;
		opty.Z_Tipo_MDN__c='TIPO MDN';
		opty.Z_TO__c = Cost.TRATTATIVA_TO;
		return opty;
	}


	public static void createCS(){
		Id stdPbId = Test.getStandardPricebookId();
		PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c();
		cs.StandardPricebookID__c=stdPbId;
		insert cs;
	}

	public static Product2 createPrdSquadra()
	{
		createCS();
		Product2 macrofamiglia = new Product2();
		macrofamiglia.Name = 'My Macrofamiglia';
		macrofamiglia.ProductCode = 'CIV.';
		macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
		insert macrofamiglia;

		Product2 squadra = new Product2();
		squadra.Name = 'My Squadra';
		squadra.ProductCode = 'CIV.-10';
		squadra.RecordTypeId = Cost.RECORD_TYPE_SQUADRA;
		squadra.Z_Macrofamiglia__c = macrofamiglia.id;
		return squadra;
	}

	public static Product2 createPrdGruppo()
	{
		createCS();
		Product2 macrofamiglia = new Product2();
		macrofamiglia.Name = 'My Macrofamiglia';
		macrofamiglia.ProductCode = 'CIV.';
		macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
		insert macrofamiglia;

		Product2 squadra = new Product2();
		squadra.Name = 'My Prd';
		squadra.ProductCode = 'CIV.-2';
		squadra.RecordTypeId = Cost.RECORD_TYPE_SQUADRA;
		squadra.Z_Macrofamiglia__c = macrofamiglia.id;
		insert squadra;

		Product2 gruppo = new Product2();
		gruppo.Name = 'My Gruppo';
		gruppo.ProductCode = 'CIV.-2-12';
		gruppo.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
		gruppo.Z_Macrofamiglia__c = macrofamiglia.id;
		gruppo.Z_Squadra__c = squadra.id;
		return gruppo;
	}

	// Impianto
	public static Asset createImpiantoNOContratto(Account a, Account cf){
		Asset imp = new Asset();
		imp.Name = 'IMP prova senza contratto';
		imp.AccountId = a.Id;
		imp.Z_Cliente_Finale__c = cf.Id;
		imp.Z_Flag_Stesso_Indirizzo_Proprietario__c = true;
		imp.Z_Tipo_Impianto_Descr__c = 'UM - Ups Metasystem';

		return imp;
	}

	// Contratto
	public static Contract createContrattoInst(Asset a, String tipo){

		Date dtToday = Date.today();

		return new Contract(
				Name                = 'Contratto di '+a.Name,
				AccountId           = a.AccountId,
				Z_Tipologia__c      = tipo,
				StartDate           = dtToday,
				Z_Impianto__c       = a.Id,
				Z_Data_Scadenza__c  = dtToday.addDays(90),
				Z_Intervallo_di_Allert__c = '15 giorni'
		);
	}

	public static Account createSimpleAccountInsertRequiredObjects(){
		//the code is taken from Test_CodiceClienteBicEsic.generateData()

		//Creo il cap, la nazione e il codice oggetto per l'entità account
		Z_CAP__c cap = TestMethod_Data.createCAP();
		insert cap;

		Z_Nazione__c nazione = TestMethod_data.createNazione();
		insert nazione;

		List<Z_Codice_Oggetto__c> listCodOgg = new List<Z_Codice_Oggetto__c>();

		Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
		listCodOgg.add(codOgg);

		//Creazione codice oggetto per codice cliente bic eSic
		listCodOgg.add(TestMethod_data.createCodiceOggetto(CodiceClienteBicEsic.codOggName, 0));

		insert listCodOgg;

		Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
		insert codServCS;

		//Creazione cliente
		Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
		return acc;
	}

	public static Account createAccount(){

		Account acc = new Account();
		acc.Name = 'Test acc name';
		acc.Z_Stato_Fatt__c = false;
		acc.Z_Partita_IVA__c = '12215610150';
		acc.Z_Codice_Fiscale__c = '9876543210';
		acc.BillingStreet = 'VIA test';
		acc.BillingCity = 'Varese';
		acc.BillingPostalCode = '21100';
		acc.BillingState = 'VA';
		acc.BillingCountry = 'IT';
		acc.Z_Posta_Elettronica__c = 'a'+(Math.random()*10000000)+'@b.it';
		acc.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
		// 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
		acc.Z_MacroCat__c=Cost.MACROCAT_GG;
		acc.Z_Stato_Cliente__c='Attivo';
		acc.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';

		//22/12/2020:fpini:aggiornamento validation rule extrasconto
		acc.sede_invio_extrasconto__c = true;
		acc.Z_Flag_SedeOmaggio__c = true;
		acc.sede_invio_NC__c = true;

		return acc;
	}

	public Static Z_CAP__c createCAP(){
		return new Z_CAP__c(name='21100',Z_provincia__c='VA',Z_Localit__c='Varese',Z_Polo_Consumo__c='12345');
	}

	public Static Z_Nazione__c createNazione(){
		return new Z_Nazione__c(name            = 'Italia',
				Z_Codice__c     = 'IT',
				Z_EnableGdpr__c = true);
	}

	public static Z_Codice_Oggetto__c createCodiceOggetto(String oggetto, integer ultimoNumero){

		return new Z_Codice_Oggetto__c(Z_Oggetto__c=oggetto,Z_Ultimo_Utilizzato__c=ultimoNumero);
	}

	public static Codice_Servizi__c createCodiceServiziCustomSetting(){

		return new Codice_Servizi__c (Z_LowerBound_CScat__c=100,Z_LowerBound_CSstd__c=10000000,
				Z_UpperBound_CScat__c=999,Z_UpperBound_CSstd__c=99999999,
				Name = 'CS');
	}

	public static Account createAccountNew(String localita, String cap, String prov){

		Account acc = new Account();
		acc.Name = 'Test acc name';
		acc.Z_Stato_Fatt__c = false;
		acc.Z_Partita_IVA__c = '12215610150';
		acc.Z_Codice_Fiscale__c = '9876543210';
		acc.BillingStreet = 'VIA test';
		acc.BillingCity = localita;
		acc.BillingPostalCode = cap;
		acc.BillingState = prov;
		acc.BillingCountry = 'IT';
		acc.Z_Posta_Elettronica__c = 'a'+(Math.random()*10000000)+'@b.it';
		acc.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
		acc.Z_Stato_Cliente__c='Attivo';
		// 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
		acc.Z_MacroCat__c=Cost.MACROCAT_GG;

		acc.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';

		//22/12/2020:fpini:aggiornamento validation rule extrasconto
		acc.sede_invio_extrasconto__c = true;
		acc.Z_Flag_SedeOmaggio__c = true;
		acc.sede_invio_NC__c = true;

		return acc;
	}

	public static Account createAccountNonFatt1(){

		Account acc = new Account();
		acc.Name = 'Test acc no Fatt2';
		acc.Z_Stato_Fatt__c = true;
		acc.Z_Partita_IVA__c = '12215610150';
		acc.Z_Codice_Fiscale__c = '3366998877';
		acc.BillingStreet = 'VIA xxx';
		acc.BillingCity = 'Varese';
		acc.BillingPostalCode = '21100';
		acc.BillingState = 'VA';
		acc.BillingCountry = 'IT';
		acc.Z_Posta_Elettronica__c = 'xxx@yyy.it';
		acc.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
		acc.Z_Stato_Cliente__c='Attivo';
		// 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
		acc.Z_MacroCat__c=Cost.MACROCAT_GG;

		acc.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';

		//22/12/2020:fpini:aggiornamento validation rule extrasconto
		acc.sede_invio_extrasconto__c = true;
		acc.Z_Flag_SedeOmaggio__c = true;
		acc.sede_invio_NC__c = true;

		return acc;
	}

	public static Contact createNom(Account acc){

		Z_Qualifica_Contatto__c q = [select Id
		from Z_Qualifica_Contatto__c
		where Name = 'ALTRO'];

		//25/05/2017:ABorsani:aggiunto flag nominativo principale
		//          per CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
		return new Contact( AccountId   = acc.Id,
				FirstName   = 'yyy',
				LastName    = 'xxx',
				Z_Qualifica_Contatto__c = q.Id,
				Z_Nominativo_Principale__c = true);
	}

	//creazione gerarchia prodotti
	public static List<Product2> creaGerarchia(){
		//Creazione di un prodotto di tipo Macrofamiglia
		Product2 macrofamiglia = new Product2(Name          = 'My Macrofamiglia',
				isActive    = true,
				ProductCode = 'CIV.',
				RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA);
		insert macrofamiglia;

		//Creazione di un prodotto di tipo Squadra
		Product2 squadra = new Product2(Name            = 'My Squadra',
				isActive        = true,
				ProductCode     = 'CIV.-10',
				RecordTypeId    = Cost.RECORD_TYPE_SQUADRA,
				Z_Macrofamiglia__c = macrofamiglia.id);
		insert squadra;

		//Creazione di un gruppo
		Product2 gruppo = new Product2(Name             = 'My Gruppo',
				isActive        = true,
				ProductCode     = 'CIV.-20-1',
				RecordTypeId    = Cost.RECORD_TYPE_GRUPPO,
				Z_Macrofamiglia__c = macrofamiglia.id,
				Z_Squadra__c    = squadra.id);
		insert gruppo;

		//Creazione di un sottogruppo
		Product2 sottogruppo = new Product2(Name        = 'My Sottogruppo',
				isActive    = true,
				ProductCode = 'CIV.-20-1-1',
				RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO,
				Z_Macrofamiglia__c = macrofamiglia.id,
				Z_Squadra__c = squadra.id,
				Z_Gruppo__c = gruppo.id);
		insert sottogruppo;

		//Creazione di un articolo
		Product2 articolo = new Product2(Name           = 'My Articolo',
				isActive        = true,
				ProductCode     = '12345',
				RecordTypeId    = Cost.RECORD_TYPE_ARTICOLO,
				Z_Macrofamiglia__c = macrofamiglia.id,
				Z_Squadra__c    = squadra.id,
				Z_Gruppo__c     = gruppo.id,
				Z_Sottogruppo__c = sottogruppo.id);
		insert articolo;

		List<Product2> lista = new List<Product2>();
		lista.add(macrofamiglia);
		lista.add(squadra);
		lista.add(gruppo);
		lista.add(sottogruppo);
		lista.add(articolo);

		return lista;
	}

	public static User createUser(){

		return new User(username='user'+(Math.random()*10000000)+'@test.it' , alias = 'standt', emailencodingkey='UTF-8',
				lastname='Testing', email='standarduser@testorg.com',
				languagelocalekey='en_US', localesidkey='en_US', timezonesidkey='America/Los_Angeles',
				firstName='firstname', CommunityNickname=''+(Math.random()*10000000));
	}

	public static User createUserBando(){

		UserRole urSegKAP = TestMethod_Data.getRole_SEG_PR();
		//User tmpUser = TestMethod_Data.createUser();
		//tmpUser.ProfileId   = UserInfo.getProfileId();

		User usBando        = TestMethod_Data.createUser();
		usBando.userRoleId  = urSegKAP.Id;
		usBando.ProfileId   = getProfileByName('Z_KAP_SEG').Id;
		//system.runAs(tmpUser){
		//    insert usBando;
		//}

		return usBando;
	}

	public static User createUserFTC(){

		User us         = TestMethod_Data.createUser();
		us.ProfileId    = getProfileByName('Z_FTC_MKT').Id;
		us.userRoleId   = getRoleByName('FTC-MKT-M1').Id;
		return us;
	}

	public static PRG_RIS__c createPrgRis(){

		return new PRG_RIS__c(PRG_RIS_UTENTE_DSI__c= 'dsi',
				PRG_RIS_UTENTE_LIBE__c= 'libe',
				PRG_RIS_UTENTE_PDALL__c= 'dalloglio');
	}

	public static Profile getProfileByName(String name){
		if(name=='Amministratore del sistema'){
			return [select id,Name
			from profile
			where (Name = 'Amministratore del sistema' OR Name = 'System Administrator') LIMIT 1];
		} else {
			return [select id,Name
			from profile
			where name=:name];
		}

	}

	public static Profile getProfileAdministrator()
	{
		return getProfileByName('Amministratore del sistema');
	}

	public static Profile getProfile_Z_WS_ADMIN()
	{
		return getProfileByName('Z_WS_ADMIN');
	}

	public static Profile getProfile_CATResponsabile(){

		return getProfileByName('Z_CAT_RESPONSABILE');
	}

	public static Profile getProfile_Z_STC_ADM()
	{
		return getProfileByName('Z_STC_ADM');
	}

	public static Profile getProfileFTCMKT(){

		return getProfileByName('Z_FTC_MKT');
	}

	public static UserRole getRole_SEG_PR()
	{
		//UserRole rol = new UserRole(Name='SEG-KAP');
		//insert rol;

		UserRole rol = getRoleByName(Cost.RUOLO_SEG_PR);//[Select Id from UserRole where Name = 'SEG-KAP'];
		return rol;
	}

	public static UserRole getRoleByName(String name){

		return [select id
		from UserRole
		where name=:name];
	}

	//18/06/2018:ABorsani:commentato temporaneamente per sostituzione campo per CRM-1073: nuova org vendita
	public static List<Schema.PicklistEntry> getRegioniTrattativa(){

		//Estrazione region trattativa
		List<Schema.PicklistEntry> listPERegTratt = new List<Schema.PicklistEntry>();

		for(Schema.PicklistEntry pe: Opportunity.Z_RegionTratt__c.getDescribe().getPicklistValues())
			if(pe.isActive())
				listPERegTratt.add(pe);

		return listPERegTratt;
	}

	public static List<String> getListRegionTrattativa(){

		return new List<String>{'KAP',
				'DSI',
				'AMM',
				'-BO',
				'DAF',
				'DCI',
				'DIY',
				'DPE',
				'DRU',
				'ESI',
				'EXT',
				'-FO',
				'GDI',
				'GDP',
				'LEX',
				'MKO',
				'MSE',
				'STC',
				'R01',
				'R02',
				'R05',
				'R06',
				'R08',
				'R09',
				'R14',
				'R15',
				'R31',
				'R32',
				'CAT',
				'R00'};
	}
	//

	public static Opportunity createOppty04()
	{
		Date dtFuture   = Date.today();
		dtFuture        = dtFuture.addDays(2);

		Opportunity oppty04             = new Opportunity();
		oppty04.stageName               = Cost.STAGE_NAME_BOZZA;
		oppty04.Z_Tipo_Negoziazione__c  = Cost.NEGOZIAZIONE_04;
		oppty04.Z_Canale__c             = Cost.CANALE_SELLIN;
		oppty04.Name                    = 'Test OPPTY 04';

		oppty04.CloseDate               = dtFuture;
		oppty04.Z_Valido_dal__c         = Date.today();
		oppty04.Z_Val_al__c             = dtFuture;

		oppty04.Z_Famiglia_Articolo__c  = Cost.FAMIGLIA;
		oppty04.Z_Tipo_MDN__c           = 'TIPO MDN';
		//11/02/2016:ABorsani:aggiunto campo
		oppty04.Z_MotivoSpesa__c        = Cost.motivoSpesa_08;

		return oppty04;
	}

	public static Opportunity createOppty04(String famigliaArticolo){

		Date dtFuture   = Date.today();
		dtFuture        = dtFuture.addDays(2);

		Opportunity oppty04             = new Opportunity();
		oppty04.stageName               = Cost.STAGE_NAME_BOZZA;
		oppty04.Z_Tipo_Negoziazione__c  = Cost.NEGOZIAZIONE_04;
		oppty04.Z_Canale__c             = Cost.CANALE_SELLIN;
		oppty04.Name                    = 'Test OPPTY 04';

		oppty04.CloseDate               = dtFuture;
		oppty04.Z_Valido_dal__c         = Date.today();
		oppty04.Z_Val_al__c             = dtFuture;

		oppty04.Z_Famiglia_Articolo__c  = famigliaArticolo;
		oppty04.Z_Tipo_MDN__c           = 'TIPO MDN';
		//11/02/2016:ABorsani:aggiunto campo
		oppty04.Z_MotivoSpesa__c        = Cost.motivoSpesa_08;

		return oppty04;
	}

	public static Opportunity createOptyNew(String stageName, String canale, String famArt){

		String codiceServizi = '';
		for (Integer i=0; i<5; i++) {

			codiceServizi+=Integer.valueof((Math.random() * 9));
		}

		String partitaiva = '';
		for (Integer i=0; i<11; i++) {

			partitaiva+=Integer.valueof((Math.random() * 9));
		}

		Z_Nazione__c nazione = new Z_Nazione__c();
		nazione.Z_Codice__c = 'IT';
		insert nazione;
		Account acc = new Account();
		acc.Z_Stato_Fatt__c = true;
		acc.Name = 'b';
		acc.Z_Partita_IVA__c = '09315660960';
		acc.Z_Codice_Fiscale__c = '';
		acc.BillingStreet = 'VIA Prova Opportunity 660';
		acc.BillingCity = 'Milano';
		acc.BillingPostalCode = '20160';
		acc.BillingState = 'Mi';
		acc.BillingCountry = 'IT';
		acc.Z_Descrizione_Nazione__c = nazione.Id;
		acc.Z_Da_Prospect__c = true;
		acc.Z_Codice_Servizi__c= codiceServizi;
		acc.Z_CAP_Sede_Legale__c = '20100';
		acc.Z_Localita_sede_legale__c = 'Milano';
		acc.Z_Provincia_sede_legale__c = 'Mi';
		acc.BillingCountry = 'IT';
		acc.Z_Macrocategoria__c='ST';
		acc.Z_MacroArea__c = 'M1';
		insert acc;

		Date dtToday = Date.today();
		Date dtFuture = dtToday.addDays(2);

		Map<String, Schema.RecordTypeInfo>	mapRTInfo = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName();

		Opportunity opp =  new Opportunity(	RecordTypeId				= mapRTInfo.get('Lavoro').getRecordTypeId(),
				AccountId 					= acc.Id,
				stageName                   = stageName,
				Z_Canale__c                 = canale,
				Z_Famiglia_Articolo__c      = famArt,
				Name                        = 'Generic oppty',
				Z_Valido_dal__c             = dtToday,
				Z_Val_al__c                 = dtFuture,
				CloseDate                   = dtFuture,
				Cantiere_citta__c			= 'Milano',
				Cantiere_provincia__c		= 'MI',
				Cantiere_Nazione__c			= 'Italia'
		);

		return opp;
	}

	public static Opportunity createOptyNew2(String stageName, String canale, String famArt){

		String codiceServizi = '';
		for (Integer i=0; i<5; i++) {

			codiceServizi+=Integer.valueof((Math.random() * 9));
		}

		String partitaiva = '';
		for (Integer i=0; i<11; i++) {

			partitaiva+=Integer.valueof((Math.random() * 9));
		}

		Z_Nazione__c nazione = new Z_Nazione__c();
		nazione.Z_Codice__c = 'IT';
		insert nazione;
		Account acc = new Account();
		acc.Z_Stato_Fatt__c = true;
		acc.Name = 'b';
		acc.Z_Partita_IVA__c = partitaiva;
		acc.Z_Codice_Fiscale__c = '';
		acc.BillingStreet = 'VIA Prova Opportunity 660';
		acc.BillingCity = 'Milano';
		acc.BillingPostalCode = '20160';
		acc.BillingState = 'Mi';
		acc.BillingCountry = 'IT';
		acc.Z_Descrizione_Nazione__c = nazione.Id;
		acc.Z_Da_Prospect__c = true;
		acc.Z_Codice_Servizi__c= codiceServizi;
		acc.Z_CAP_Sede_Legale__c = '20100';
		acc.Z_Localita_sede_legale__c = 'Milano';
		acc.Z_Provincia_sede_legale__c = 'Mi';
		acc.BillingCountry = 'IT';
		acc.Z_Macrocategoria__c='ST';
		acc.Z_MacroArea__c = 'M1';
		acc.Z_IDCliente__c ='740816-001';
		insert acc;

		Date dtToday = Date.today();
		Date dtFuture = dtToday.addDays(2);

		Map<String, Schema.RecordTypeInfo>	mapRTInfo = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName();

		Opportunity opp =  new Opportunity(	RecordTypeId				= mapRTInfo.get('Lavoro').getRecordTypeId(),
				AccountId					= acc.Id,
				stageName                   = stageName,
				Z_Canale__c                 = canale,
				Z_Famiglia_Articolo__c      = famArt,
				Name                        = 'Generic oppty',
				Z_Valido_dal__c             = dtToday,
				Z_Val_al__c                 = dtFuture,
				CloseDate                   = dtFuture,
				Cantiere_citta__c			= 'Milano',
				Cantiere_provincia__c		= 'MI',
				Cantiere_Nazione__c 		= 'Italia'
		);

		return opp;
	}


	public static Opportunity createOppty05()
	{
		Date dtFuture=Date.today();
		dtFuture=dtFuture.addDays(2);

		Opportunity oppty05     = new Opportunity();
		oppty05.stageName       = 'Qualifica';
		oppty05.Z_Tipo_Negoziazione__c = Cost.NEGOZIAZIONE_05;
		oppty05.Z_Canale__c     = Cost.CANALE_SELLOUT;
		oppty05.Name            = 'Test OPPTY 05';
		oppty05.CloseDate       = dtFuture;
		oppty05.Z_Valido_dal__c = Date.today();
		oppty05.Z_Val_al__c     = dtFuture;
		oppty05.Z_Famiglia_Articolo__c = Cost.FAMIGLIA;
		oppty05.Z_Tipo_MDN__c   = 'TIPO MDN';
		//11/02/2016:ABorsani:aggiunto campo
		oppty05.Z_MotivoSpesa__c        = Cost.motivoSpesa_08;

		return oppty05;
	}

	public static Opportunity createOppty07(String famigliaArticolo){

		Date dtFuture   = Date.today();
		dtFuture        = dtFuture.addDays(2);

		Opportunity oppty07             = new Opportunity();
		oppty07.stageName               = Cost.STAGE_NAME_BOZZA;
		oppty07.Z_Tipo_Negoziazione__c  = Cost.NEGOZIAZIONE_07;
		oppty07.Z_Canale__c             = Cost.CANALE_SELLOUT;
		oppty07.Z_Famiglia_Articolo__c  = famigliaArticolo;
		oppty07.Name                    = 'Test OPPTY 07';
		oppty07.Z_Valido_dal__c         = Date.today();
		oppty07.Z_Val_al__c             = dtFuture;
		oppty07.CloseDate               = dtFuture;
		//11/02/2016:ABorsani:aggiunto campo
		oppty07.Z_MotivoSpesa__c        = Cost.motivoSpesa_08;

		return oppty07;
	}

	public static Trattativa__c createTrattativaGeneric(String stageName, String canale, String famArt,String tipoTrat, String modRec, Account acc,String motSpesa){

		Map<String, Schema.RecordTypeInfo>	mapRTInfo = Schema.SObjectType.Trattativa__c.getRecordTypeInfosByDeveloperName();
		Trattativa__c tratt = new Trattativa__c();
		tratt.Fase__c = stageName;
		tratt.Famiglia_Articolo__c=famArt;
		tratt.Tipo_Trattativa__c = tipoTrat; /*'05'*/
		tratt.Modalita_Recupero__c=modRec;/*'MR02'*/
		tratt.Canale__c = canale;
		tratt.Descrizione__c='Test';
		tratt.Cliente__c=acc.Id;
		tratt.Anno_Dal__c='2019';
		tratt.Anno_Al__c='2024';
		tratt.Mese_Al__c='11';
		tratt.Mese_Dal__c='11';
		tratt.RecordTypeId=mapRTInfo.get(Cost.recTypeTrattBozza).getRecordTypeId();
		Date dtToday 	= Date.today();
		Date dtFrom		= dtToday.addDays(-3);
		Date dtTo		= dtToday.addDays(10);
		tratt.Periodo_Dal__c = dtFrom;
		tratt.Periodo_Al__c = dtTo;
		tratt.GG_Punto_Vendita__c = acc.Id;//BICSWITCHON
		tratt.Motivo_Spesa__c = motSpesa;//BICSWITCHON
		tratt.Sede_Invio_MO_NC__c = acc.Id;//BICSWITCHON
		insert tratt;

		return tratt;
	}

	public static Trattativa__c createTrattativaGenericNOInsert(String stageName, String canale, String famArt,String tipoTrat, String modRec, Account acc){

		Date dtToday = Date.today();
		Map<String, Schema.RecordTypeInfo> mapRTInfo = Schema.SObjectType.Trattativa__c.getRecordTypeInfosByDeveloperName();

		Trattativa__c tratt = new Trattativa__c(Fase__c				= stageName,
				Famiglia_Articolo__c= famArt,
				Tipo_Trattativa__c	= tipoTrat,
				Modalita_Recupero__c= modRec,
				Canale__c 			= canale,
				Descrizione__c		= 'Test',
				Cliente__c			= acc.Id,
				Anno_Dal__c			= String.valueOf(dtToday.year()),
				Anno_Al__c			= String.valueOf(dtToday.year()+5),
				Mese_Al__c			= '11',
				Mese_Dal__c			= '11',
				Motivo_Spesa__c		= Cost.MOTIVO_SPESA_BasketGG,
				RecordTypeId 		= mapRTInfo.get(Cost.recTypeTrattBozza).getRecordTypeId());

		return tratt;
	}

	public static Opportunity createOpptyGeneric(String mdnCode, String stageName, String canale, String famArt, String modRec){

		Date dtToday = Date.today();
		Date dtFuture = dtToday.addDays(2);

		Opportunity opp =  new Opportunity(
				stageName                   = stageName,
				Z_Tipo_Negoziazione__c      = mdnCode,
				Z_Canale__c                 = canale,
				Z_Famiglia_Articolo__c      = famArt,
				Name                        = 'Generic oppty',
				Z_Valido_dal__c             = dtToday,
				Z_Val_al__c                 = dtFuture,
				CloseDate                   = dtFuture,
				Z_Tipo_MDN__c               = 'generic MDN',
				Z_Modalita_di_recupero__c   = modRec,
				//11/02/2016:ABorsani:aggiunto campo
				Z_MotivoSpesa__c            = Cost.motivoSpesa_08
		);

		return opp;
	}

	public static Z_Codice_Master__c createCodiceMaster()
	{
		Z_Codice_Master__c codMaster = new Z_Codice_Master__c();
		return codMaster;
	}

	public static Z_Codici_Master_Trattative__c createCodMasterTratt()
	{
		Z_Codici_Master_Trattative__c cmt = new Z_Codici_Master_Trattative__c();
		return cmt;
	}

	public static Z_Erogazione_MO__c createErogazione_MO()
	{
		Z_Erogazione_MO__c erogMO = new Z_Erogazione_MO__c();
		erogMo.Z_Importo__c=0;
		return erogMO;
	}

	public static Z_Erogazione_EX__c createErogazione_EX()
	{
		Z_Erogazione_EX__c erogEX = new Z_Erogazione_EX__c();
		erogEX.Z_Importo_Tot__c=0;
		return erogEX;
	}

	public static Z_Erogazione_NC__c createErogazione_NC()
	{
		Z_Erogazione_NC__c erogNC = new Z_Erogazione_NC__c();
		erogNC.Z_Importo__c=0;
		return erogNC;
	}

	public static RecordType getRecType_AnagWEA()
	{
		return [select id from RecordType where developername='Anagrafica_WEA'];
	}

	public static Z_Destinazioni_Merce__c createDestinazioni_Merce()
	{
		Z_Destinazioni_Merce__c destMerce = new Z_Destinazioni_Merce__c();
		destMerce.Z_Stato_DestMerce__c = false;
		destMerce.Z_DM_Indirizzo__c = 'Indirizzo dest Merce';
		destMerce.Z_DM_Ragione_Sociale__c ='Rag sociale dest Merce';

		return destMerce;
	}

	public static Contact creaContact(){

		//25/05/2017:ABorsani:aggiunto flag nominativo principale
		//          per CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
		return new Contact( FirstName   = 'FirstName',
				LastName    = 'LastName',
				Z_Nominativo_Principale__c = true);
	}

	//22/05/2017:ABorsani:aggiunto per CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
	public static Contact creaContact(Account acc){

		Contact con = new Contact(FirstName = 'FirstName',
				LastName= 'LastName',
				Z_Nominativo_Principale__c = true);
		if(acc!=null){

			con.AccountId       = acc.Id;
			con.Z_MacroCat__c   = acc.Z_MacroCat__c ;
		}

		return con;
	}

	public static Lead creaLead()
	{
		return new Lead(Company='Company',FirstName='FirstName',LastName='LastName');
	}

	/*Dario Buitta 2023-09-05 Pulizia
	public static Z_Budget_Vendita__c createZ_Budget_Vendita()
	{
		return new Z_Budget_Vendita__c(Name = '0');
	}

	public static Z_Budget_Vendita_Livelli__c createZ_Budget_Vendita_Livelli()
	{
		return new Z_Budget_Vendita_Livelli__c();
	}*/

	public static Campaign createCampaign()
	{
		return new Campaign(Name='Test Campaign',
				Z_Tipo_Promozione__c='MyType',
				//04/06/2018:ABorsani:aggiunto per ABorsani CRM-962: Sezione Dettaglio Trattativa in Promozione
				Z_GeneraTrattativa__c = true
				//
		);
	}

	public static CampaignMember createCampaignMember()
	{
		return new CampaignMember();
	}

	public static Case createCase()
	{
		return new Case(Z_Caso_Servizio__c = 'Problema Prodotto',Z_Caso_Oggetto__c = 'BO Prevendita',
				Status = 'In Carico',Z_Utente_Finale_Telefono__c = '12345',
				Z_Utente_Finale_RagSoc__c='rag soc final user');
	}

	public static Z_BloccoMDN__c createBloccoMDN(){
		Date dtToday= Date.today();
		return new Z_BloccoMDN__c(Z_Valido_Dal__c=dtToday,  Z_Valido_Al__c=dtToday, Z_Cod_MDN__c='99');
	}

	public static Z_Intervento__c createIntervento(){

		return new Z_Intervento__c();
	}

	public static Contact createContact(){

		//25/05/2017:ABorsani:aggiunto flag nominativo principale
		//          per CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
		return new Contact(	FirstName    = '1',
							LastName    = '2',
							Z_Nominativo_Principale__c=true);

	}

	public static List<Z_Righe_MDN__c> getSquadra(Integer num, Trattativa__c tratt ,List<Product2> articoli)
	{
		List<Z_Righe_MDN__c> righe = new List<Z_Righe_MDN__c>();
		righe.add(RigheMDN_Manager.createRigaMDN(articoli.get(1), tratt));

		return righe;
	}

	public static List<Z_Righe_MDN__c> getArticolo(Integer num, Opportunity opty,List<Product2> articoli)
	{
		List<Z_Righe_MDN__c> righe = new List<Z_Righe_MDN__c>();
		righe.add(RigheMDN_Manager.createRigaMDN(articoli[4], opty));

		return righe;
	}

	/*Dario Buitta 2023-09-01 Pulizia
	//15/01/2013:ABorsani: creato metodo
	public static Z_RichiestaPreventivo__c createRichiestaPrev(){

		return new Z_RichiestaPreventivo__c(Z_Sistemi__c=Cost.RP_SISTEMA_MYHOME +';'+
				Cost.RP_SISTEMA_QUADRI,
				Z_NazioneCantiere__c='Italia');
	}

	//11/03/2014:ABorsani: creato metodo
	public static Z_RichiestaPreventivo__c createRichiestaPrev(String tipo){

		return new Z_RichiestaPreventivo__c(Z_Sistemi__c=tipo,
				Z_NazioneCantiere__c='Italia');
	}*/

	//11/03/2014:ABorsani: creato metodo
	public static Z_Codice_Cliente_Bic_Esic__c createCodiceClienteBicEsic(Account acc){

		return new Z_Codice_Cliente_Bic_Esic__c(id_Account__c=acc.Id,
				Z_Codice_Cliente_Esic__c='1-001',
				Z_Codice_Cliente_Bic__c='2-001');
	}

	//15/01/2013:ABorsani: creato metodo
	public static List<Z_Preventivista__c> createPreventivisti(){

		List<Z_Preventivista__c> listPrev = new List<Z_Preventivista__c>();

		//Creo preventivatori per questi sistemi
		Set<String> listSistemi = new Set<String>{Cost.RP_SISTEMA_MYHOME, Cost.RP_SISTEMA_QUADRI};

		//Id ownerId = UserInfo.getUserId();

		for(String sistema: listSistemi)
			for(integer i=0;i<2;i++)
				listPrev.add(new Z_Preventivista__c(Name=sistema+i,Z_Ente__c=sistema,
						Z_Preventivista__c = true, Z_Funzione__c=''+i));

		return listPrev;
	}

	//05/02/2014:ABorsani:creato metodo
	public static List<Z_Preventivista__c> createCodePreventivisti(){

		List<Z_Preventivista__c> listPrev = new List<Z_Preventivista__c>{
				new Z_Preventivista__c(Name='Richiedente'),
				new Z_Preventivista__c(Name='Ente preventivatore')
		};

		return listPrev;
	}

	//05/02/2014:ABorsani:creato metodo
	public static List<Z_Preventivista__c> createCodeEntiPrev(List<String> listTipoOff){

		List<Z_Preventivista__c> listPrev = new List<Z_Preventivista__c>();
		for(String tipoOff: listTipoOff)
			listPrev.add(new Z_Preventivista__c(Name='Ente preventivatore',
					Z_Ente__c= tipoOff,
					Z_Preventivista__c=true)
			);

		return listPrev;
	}

	//16/01/2013:ABorsani: creato metodo
	public static void createListinoEstensione(String name, List<Z_Listino__c> listExt, List<Pricebook2> listPb){

		//Creo oggetto Listino "standard"
		for(integer i=0;i<2;i++)
			listPb.add(new Pricebook2(Name=name+''+i,isActive=(Math.mod(i,2)==0)));

		insert listPb;

		Date dtToday = Date.today();

		Z_Listino__c    tmpListino;
		Pricebook2      tmpPb;

		//Creo oggetti Listini di estensione relativi di cui uno solo attivo
		for(integer i=0;i<2;i++){

			tmpPb = listPb[i];

			tmpListino = new Z_Listino__c(Name=tmpPb.Name,Z_Listino__c=tmpPb.Id);

			tmpListino.Z_Inizio_Validita__c = dtToday.addYears(-1);
			tmpListino.Z_Fine_Validita__c   = (!tmpPb.isActive)? dtToday.addDays(-2) : dtToday.addDays(2);

			listExt.add(tmpListino);
		} //for(integer i=0;i<2;i++)

		insert listExt;

	}

	//16/01/2013:ABorsani: creato metodo
	public static void createListinoStandardEstensione(List<Z_Listino__c> listExt, List<Pricebook2> listPb){

		List<Pricebook2> listTmpPb = [select id,Name from Pricebook2 where isStandard=true];
		if (!listTmpPb.IsEmpty())
			listPb.add(listTmpPb[0]);
		else
				listPb.add(new Pricebook2(id=Test.getStandardPriceBookId(), name='NomeListino'));

		Date dtToday = Date.today();

		//Creo oggetto listino std di estensione
		Pricebook2      tmpPb       = listPb[0];
		Z_Listino__c    tmpListino  = new Z_Listino__c(Name=tmpPb.Name,Z_Listino__c=tmpPb.Id);

		tmpListino.Z_Inizio_Validita__c = dtToday.addYears(-1);
		tmpListino.Z_Fine_Validita__c   = dtToday.addDays(2);
		listExt.add(tmpListino);
		insert listExt;

	}

	//16/01/2013:ABorsani: creato metodo
	public static Offerta__c createOffertaCustomSetting(){

		//05/02/2014:ABorsani: aggiunto campi Z_CodaRichiedente__c e Z_CodaPreventivista__c
		//12/02/2018:ABorsani: aggiunto campo Z_MinNumRigheBatch__c
		Offerta__c offCS = new Offerta__c(CostoManodopera__c=1,
				PrefixFieldsetManagePrice__c  = 'Definizione Prezzi -',
				SistemiQMC__c                 = 'QMC',
				Z_CodaRichiedente__c          = 'Richiedente',
				Z_CodaPreventivista__c        = 'Ente preventivatore',
				Z_MinNumRigheBatch__c         = 1000,
				Z_ApprRichiestaQuadri__c      = true,
				StatiClonazione__c =  Cost.OFFERTA_STAGE_InLavorazione    +';'+
						Cost.OFFERTA_STAGE_ELABORATA        +';'+
						Cost.OFFERTA_STAGE_NonApprovata     +';'+
						Cost.OFFERTA_STAGE_CHIUSA_REVISIONE +';'
		);

		insert offCS;

		return offCS;
	}

	//16/01/2013:ABorsani:creato metodo
	public static void createOfferta(Z_Offerta__c off, List<Z_Gruppo_offerta__c> listGrp,
			List<Z_RigaOfferta__c> listRigaOff,
			List<Product2> listArt, Z_Listino__c listEst){

		String codiceServizi = '';
		for (Integer i=0; i<5; i++) {

			codiceServizi+=''+Integer.valueof((Math.random() * 9));
		}

		String partitaiva = '';
		for (Integer i=0; i<11; i++) {

			partitaiva+=''+Integer.valueof((Math.random() * 9));
		}


		Z_Nazione__c nazione = new Z_Nazione__c();
		nazione.Z_Codice__c = 'IT';
		insert nazione;
		Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
		co.Z_Oggetto__c =  'Cliente';
		co.Z_Ultimo_Utilizzato__c = 23;
		insert co;
		Account acc = new Account();
		acc.Z_Da_Prospect__c = true;
		acc.Z_Codice_Servizi__c= codiceServizi;
		acc.Z_Descrizione_Nazione__c = nazione.Id;
		acc.Z_Stato_Fatt__c = true;
		acc.Name = System.currentTimeMillis()+'-001';
		acc.Z_Partita_IVA__c = partitaiva;
		acc.Z_Codice_Fiscale__c = '';
		acc.BillingStreet = 'VIA PROVA 27 ' + System.currentTimeMillis()+'-001';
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
		Opportunity opp = createOptyNew('Qualifica', 'Sell in', 'Famiglia');
		opp.Name = 'Test';
		opp.AccountId=acc.Id;
		opp.DaAssegnare__c=false;
		opp.Stato__c = 'Vendita';
		opp.CloseDate= date.today().addDays(1);
		insert opp;

		//Z_Offerta__c off = new Z_Offerta__c();
		if(String.isBlank(off.Z_Stato__c))
			off.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
		off.Name = 'myName'; 
		off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
		off.Z_Normativa__c='Test';
		off.Z_Listino__c = null;
		off.Z_Preventivista__c  = UserInfo.getUserId();
		off.Opportunity__c = opp.Id;
		insert off;

		//Creazione gruppi
		for(integer i=0;i<4;i++)
			listGrp.add(new Z_Gruppo_offerta__c(Name='Name '+i,Z_Offerta__c=off.Id));
		insert listGrp;

		//Product2 prod = new Product2(Name='myProd',productCode='prodCode',isActive=true);
		//insert prod;

		//Creazione righe
		for(Z_Gruppo_offerta__c grpOff: listGrp)
			for(Product2 prod: listArt)
				listRigaOff.add(new Z_RigaOfferta__c(Z_GruppOfferta__c=grpOff.Id,Z_Offerta__c=off.Id,
						Z_Prodotto__c=prod.Id));
		insert listRigaOff;
	}

	//16/01/2013:ABorsani:creato metodo
	public static void createOfferta(String tipo, Z_Offerta__c off, List<Z_Gruppo_offerta__c> listGrp,
			List<Z_RigaOfferta__c> listRigaOff,
			List<Product2> listArt, Z_Listino__c listEst){


		String codiceServizi = '';
		for (Integer i=0; i<5; i++) {

			codiceServizi+=Integer.valueof((Math.random() * 9));
		}

		String partitaiva = '';
		for (Integer i=0; i<11; i++) {

			partitaiva+=Integer.valueof((Math.random() * 9));
		}



		Z_Nazione__c nazione = new Z_Nazione__c();
		nazione.Z_Codice__c = 'IT';
		insert nazione;
		Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
		co.Z_Oggetto__c =  'Cliente';
		co.Z_Ultimo_Utilizzato__c = 23;
		insert co;
		Account acc = new Account();
		acc.Z_Da_Prospect__c = true;
		acc.Z_Codice_Servizi__c= codiceServizi;
		acc.Z_Descrizione_Nazione__c = nazione.Id;
		acc.Z_Stato_Fatt__c = true;
		acc.Name = System.currentTimeMillis()+'-001';
		acc.Z_Partita_IVA__c = partitaiva;
		acc.Z_Codice_Fiscale__c = '';
		acc.BillingStreet = 'VIA PROVA ' + System.currentTimeMillis()+'-001';
		acc.BillingCity = 'VARESE';
		acc.BillingPostalCode = '21100';
		acc.BillingState = 'VA';
		acc.BillingCountry = 'IT';
		acc.Z_CAP_Sede_Legale__c = '21030';
		acc.Z_Localita_sede_legale__c = 'VARESE';
		acc.Z_Provincia_sede_legale__c = 'VA';
		acc.BillingCountry = 'IT';
		acc.Z_Macrocategoria__c = 'ST';
		insert acc;
		Opportunity opp = createOptyNew('Negoziazione', 'Sell in', 'Famiglia');
		opp.Name = 'Test';
		opp.AccountId=acc.Id;
		opp.DaAssegnare__c=true;
		opp.StageName='Qualifica';
		opp.CloseDate= date.today().addDays(10);
		opp.Stato__c= 'Vendita';
		insert opp;

		if(String.isBlank(off.Z_Stato__c))
			off.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
		off.Name = 'myName';
		//Lsenesi: settato tipo dal parametro anzichè rp sistema quadri
		//off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
		off.Z_Tipo__c=tipo;
		//
		off.Z_Normativa__c='Test';
		off.Z_Listino__c = (listEst!=null? listEst.Id : null);
		off.Z_Preventivista__c  = UserInfo.getUserId();
		off.Opportunity__c = opp.Id;

		insert off;

		//Creazione gruppi
		for(integer i=0;i<4;i++)
			listGrp.add(new Z_Gruppo_offerta__c(Name='Name '+i,Z_Offerta__c=off.Id));
		insert listGrp;

		//Product2 prod = new Product2(Name='myProd',productCode='prodCode',isActive=true);
		//insert prod;

		//Creazione righe
		for(Z_Gruppo_offerta__c grpOff: listGrp)
			for(Product2 prod: listArt)
				listRigaOff.add(new Z_RigaOfferta__c(Z_GruppOfferta__c=grpOff.Id,Z_Offerta__c=off.Id,
						Z_Prodotto__c=prod.Id));
		insert listRigaOff;
	}

	/*Dario Buitta 2023-09-01 Pulizia
	//28/02/2014:ABorsani: creato metodo
	public static Z_Offerta__c createOffertaTestata(Z_RichiestaPreventivo__c richPrev, Z_Listino__c listEst){

		Z_Offerta__c off        = new Z_Offerta__c(Z_Richiesta_Preventivo__c=richPrev.Id, Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione);
		off.Z_Listino__c        = (listEst!=null? listEst.Id : null);
		off.Z_Preventivista__c  = UserInfo.getUserId();

		return off;
	}*/

	public static Z_RichiestaDilazione__c createRichiestaDilazione(Account accountRecord,Z_Codice_Cliente_Bic_Esic__c codiceDestinazioneCliente)
	{
		Z_RichiestaDilazione__c dilazioneRecord = new Z_RichiestaDilazione__c();
		dilazioneRecord.Z_Account__c = accountRecord.Id;
		dilazioneRecord.Z_Destinazione__c = codiceDestinazioneCliente.Id;
		return dilazioneRecord;
	}

	//17/01/2013:ABorsani:creato metodo
	public static void createGerarchiaProdotti(List<Product2> listMacroFam,
			List<Product2> listSquadre,
			List<Product2> listGruppi,
			List<Product2> listSottoGruppi,
			List<Product2> listArticoli){

		String codMacroFam  = 'M-';
		String codSquadra   = 'S-';
		String codGruppo    = 'G-';
		String codSottoGrp  = 'SG-';
		String codArticolo  = 'A-';
		String mdnCodes     = '01;02;03;04;05;06;07;08;09;10';

		for(integer i=0;i<3;i++)
			listMacroFam.add(new Product2(Name='Prod'+i,ProductCode=codMacroFam+i,
					Z_ID_Esterno__c=codMacroFam+i, isActive=true,
					RecordTypeId= Cost.RECORD_TYPE_MACROFAMIGLIA,
					Z_MDN__c=mdnCodes));


		//Creo le squadre di cui una sola squadra QMC
		integer j=0;
		for(integer i=0;i<3;i++)
			for(Product2 macroFam: listMacroFam){
				listSquadre.add(new Product2
						(Name='Prod'+i,ProductCode=macroFam.ProductCode+codSquadra+i,
								Z_ID_Esterno__c=macroFam.ProductCode+codSquadra+i, isActive=true,
								RecordTypeId= Cost.RECORD_TYPE_SQUADRA, Z_MDN__c=mdnCodes,
								Z_Macrofamiglia__r=
										new Product2(Z_Id_Esterno__c=macroFam.Z_Id_Esterno__c),
								Z_QMC__c=(i==0 && j==0)
						)
				);
				j++;
			}

		//Creo i gruppi di cui 3 QMC
		for(integer i=0;i<3;i++)
			for(Product2 parent: listSquadre)
				listGruppi.add(new Product2
						(Name='Prod'+i,ProductCode=parent.ProductCode+codGruppo+i,
								Z_ID_Esterno__c=parent.ProductCode+codGruppo+i, isActive=true,
								RecordTypeId= Cost.RECORD_TYPE_GRUPPO,Z_MDN__c=mdnCodes,
								Z_Macrofamiglia__r= parent.Z_Macrofamiglia__r,
								Z_Squadra__r= new Product2(Z_Id_Esterno__c=parent.Z_Id_Esterno__c),
								Z_QMC__c= parent.Z_QMC__c
						)
				);

		//Creo i sottogruppi di cui 3 QMC
		for(integer i=0;i<3;i++)
			for(Product2 parent: listGruppi)
				listSottoGruppi.add(new Product2
						(Name='Prod'+i,ProductCode=parent.ProductCode+codSottoGrp+i,
								Z_ID_Esterno__c=parent.ProductCode+codSottoGrp+i, isActive=true,
								RecordTypeId= Cost.RECORD_TYPE_SOTTOGRUPPO, Z_MDN__c=mdnCodes,
								Z_Macrofamiglia__r= parent.Z_Macrofamiglia__r,
								Z_Squadra__r=  parent.Z_Squadra__r,
								Z_Gruppo__r =  new Product2(Z_Id_Esterno__c=parent.Z_Id_Esterno__c),
								Z_QMC__c= parent.Z_QMC__c
						)
				);

		//Creo gli articoli di cui 3 QMC
		for(integer i=0;i<3;i++)
			for(Product2 parent: listSottoGruppi)
				listArticoli.add(new Product2
						(Name='Prod'+i,ProductCode=parent.ProductCode+codArticolo+i,
								Z_ID_Esterno__c=parent.ProductCode+codArticolo+i, isActive=true,
								RecordTypeId= Cost.RECORD_TYPE_ARTICOLO,Z_MDN__c=mdnCodes,
								Z_Macrofamiglia__r= parent.Z_Macrofamiglia__r,
								Z_Squadra__r=  parent.Z_Squadra__r,
								Z_Gruppo__r= parent.Z_Gruppo__r,
								Z_SottoGruppo__r =  new Product2(Z_Id_Esterno__c=parent.Z_Id_Esterno__c),
								Z_QMC__c= parent.Z_QMC__c,
								Z_DimA_Max__c = 1000, Z_DimA_Min__c = 0,
								Z_DimB_Max__c = 1000, Z_DimB_Min__c = 0,
								Z_DimC_Max__c = 1000, Z_DimC_Min__c = 0,
								Z_DimU_Max__c = 1000, Z_DimU_Min__c = 0
						)
				);

		insert listMacroFam;
		insert listSquadre;
		insert listGruppi;
		insert listSottoGruppi;
		insert listArticoli;

	}

	//12/02/2018:ABorsani:creato metodo
	public static void createGerarchiaProdottiSemplice(List<Product2> listMacroFam,
			List<Product2> listSquadre,
			List<Product2> listGruppi,
			List<Product2> listSottoGruppi,
			List<Product2> listArticoli){

		String codMacroFam  = 'M-';
		String codSquadra   = 'S-';
		String codGruppo    = 'G-';
		String codSottoGrp  = 'SG-';
		String codArticolo  = 'A-';
		String mdnCodes     = '01;02;03;04;05;06;07;08;09;10';

		for(integer i=0;i<2;i++)
			listMacroFam.add(new Product2(Name='Prod'+i,ProductCode=codMacroFam+i,
					Z_ID_Esterno__c=codMacroFam+i, isActive=true,
					RecordTypeId= Cost.RECORD_TYPE_MACROFAMIGLIA,
					Z_MDN__c=mdnCodes));


		//Creo le squadre di cui una sola squadra QMC
		integer j=0;
		for(integer i=0;i<2;i++)
			for(Product2 macroFam: listMacroFam){
				listSquadre.add(new Product2
						(Name='Prod'+i,ProductCode=macroFam.ProductCode+codSquadra+i,
								Z_ID_Esterno__c=macroFam.ProductCode+codSquadra+i, isActive=true,
								RecordTypeId= Cost.RECORD_TYPE_SQUADRA, Z_MDN__c=mdnCodes,
								Z_Macrofamiglia__r=
										new Product2(Z_Id_Esterno__c=macroFam.Z_Id_Esterno__c),
								Z_QMC__c=(i==0 && j==0)
						)
				);
				j++;
			}

		//Creo i gruppi di cui 2 legati a QMC
		for(integer i=0;i<2;i++)
			for(Product2 parent: listSquadre)
				listGruppi.add(new Product2
						(Name='Prod'+i,ProductCode=parent.ProductCode+codGruppo+i,
								Z_ID_Esterno__c=parent.ProductCode+codGruppo+i, isActive=true,
								RecordTypeId= Cost.RECORD_TYPE_GRUPPO,Z_MDN__c=mdnCodes,
								Z_Macrofamiglia__r= parent.Z_Macrofamiglia__r,
								Z_Squadra__r= new Product2(Z_Id_Esterno__c=parent.Z_Id_Esterno__c),
								Z_QMC__c= parent.Z_QMC__c
						)
				);

		//Creo i sottogruppi di cui 4 legati a QMC
		for(integer i=0;i<2;i++)
			for(Product2 parent: listGruppi)
				listSottoGruppi.add(new Product2
						(Name='Prod'+i,ProductCode=parent.ProductCode+codSottoGrp+i,
								Z_ID_Esterno__c=parent.ProductCode+codSottoGrp+i, isActive=true,
								RecordTypeId= Cost.RECORD_TYPE_SOTTOGRUPPO, Z_MDN__c=mdnCodes,
								Z_Macrofamiglia__r= parent.Z_Macrofamiglia__r,
								Z_Squadra__r=  parent.Z_Squadra__r,
								Z_Gruppo__r =  new Product2(Z_Id_Esterno__c=parent.Z_Id_Esterno__c),
								Z_QMC__c= parent.Z_QMC__c
						)
				);

		//Creo gli articoli di cui 8 legati a QMC
		for(integer i=0;i<2;i++)
			for(Product2 parent: listSottoGruppi)
				listArticoli.add(new Product2
						(Name='Prod'+i,ProductCode=parent.ProductCode+codArticolo+i,
								Z_ID_Esterno__c=parent.ProductCode+codArticolo+i, isActive=true,
								RecordTypeId= Cost.RECORD_TYPE_ARTICOLO,Z_MDN__c=mdnCodes,
								Z_Macrofamiglia__r= parent.Z_Macrofamiglia__r,
								Z_Squadra__r=  parent.Z_Squadra__r,
								Z_Gruppo__r= parent.Z_Gruppo__r,
								Z_SottoGruppo__r =  new Product2(Z_Id_Esterno__c=parent.Z_Id_Esterno__c),
								Z_QMC__c= parent.Z_QMC__c,
								Z_DimA_Max__c = 1000, Z_DimA_Min__c = 0,
								Z_DimB_Max__c = 1000, Z_DimB_Min__c = 0,
								Z_DimC_Max__c = 1000, Z_DimC_Min__c = 0,
								Z_DimU_Max__c = 1000, Z_DimU_Min__c = 0
						)
				);

		insert listMacroFam;
		insert listSquadre;
		insert listGruppi;
		insert listSottoGruppi;
		insert listArticoli;

	}

	//30/01/2013:ABorsani: creato metodo
	public static void addProdToListini(List<Product2> listProd, List<Pricebook2> listPbs,
			List<Z_Listino__c> listEstPbs,
			Map<Id,Map<Id,PricebookEntry>> mapPbes,
			Map<Id,Map<Id,Z_Pricebookentry__c>> mapEstPbes){

		List<PricebookEntry> listPbes = new List<PricebookEntry>();
		List<Z_PriceBookEntry__c> listEstPbes = new List<Z_PriceBookEntry__c>();

		PricebookEntry tmpPbe;
		Z_PriceBookEntry__c tmpEstPbe;

		//Aggiunge i prodotti sui listini "standard"
		for(Product2 prod: listProd)
			for(Pricebook2 pb: listPbs){

				tmpPbe = new PricebookEntry(Product2Id=prod.Id,Pricebook2Id=pb.Id,UnitPrice=1,
						useStandardprice=false,IsActive=true);
				listPbes.add(tmpPbe);

				if(!mapPbes.containsKey(prod.Id))
					mapPbes.put(prod.Id, new Map<Id,PricebookEntry>{pb.id => tmpPbe});
				else
						mapPbes.get(prod.Id).put(pb.Id,tmpPbe);

			} //for(Pricebook2 pb: listPbs)

		insert listPbes;

		//Aggiunge i prodotti sui listini di estensione
		for(Product2 prod: listProd)
			for(Z_Listino__c estList: listEstPbs){

				tmpEstPbe = new Z_PriceBookEntry__c(Z_Listino__c= estList.Id,
						Prodotto__c=prod.Id,
						Z_PrezzoVariabile__c=1,
						Z_PricebookEntryId__c=mapPbes.get(prod.Id).get(estList.Z_Listino__c).Id);
				listEstPbes.add(tmpEstPbe);

				if(!mapEstPbes.containsKey(prod.Id))
					mapEstPbes.put(prod.Id, new Map<Id,Z_PriceBookEntry__c>{estList.Id=>tmpEstPbe});
				else
						mapEstPbes.get(prod.Id).put(estList.Id,tmpEstPbe);
			}

		insert listEstPbes;

	}

	//30/01/2013:ABorsani: creato metodo
	public static void createConfigFile(){

		List<Z_Configuration_File__c> listConfigFile = Test.loadData(Z_Configuration_File__c.sObjectType,'TestMethod_ConfigFile');
		List<Z_Configuration_Fields_Details__c>  listConfigFields = Test.loadData(Z_Configuration_Fields_Details__c.sObjectType,'TestMethod_ConfigFieldDetails');

	}

	//03/07/2013:ABorsani:creato metodo
	public static void createConfigFileTestalettoPosiz(){

		Z_Configuration_File__c cf = new Z_Configuration_File__c(Name           = Cost.OFFERTA_SOFTWARE_TESTALETTO,
				Z_IdEsterno__c  = Cost.OFFERTA_SOFTWARE_TESTALETTO,
				Z_SW_Tecnico__c = Cost.OFFERTA_SOFTWARE_TESTALETTO,
				Z_Numero_di_righe_da_ignorare__c = 1,
				Z_Enti__c       = Cost.RP_SISTEMA_TERZIARI,
				Z_Tipologia_separazione__c='Posizionale');
		insert cf;

		List<Z_Configuration_Fields_Details__c> listFields = new List<Z_Configuration_Fields_Details__c>();
		listFields.add(new Z_Configuration_Fields_Details__c(Z_Tipo_campo__c='Prodotto',Name='1', Z_CampoArtTest__c=true, Z_Posizione_iniziale__c=0,Z_Lunghezza__c=20, Configuration_File__c=cf.Id));
		listFields.add(new Z_Configuration_Fields_Details__c(Z_Tipo_campo__c='Quantità',Name='2', Z_CampoArtTest__c=true, Z_Posizione_iniziale__c=20,Z_Lunghezza__c=5, Configuration_File__c=cf.Id));
		insert listFields;
	}

	public static void createConfigFileTestalettoSeparatore(){

		Z_Configuration_File__c cf = new Z_Configuration_File__c(Name           = Cost.OFFERTA_SOFTWARE_TESTALETTO,
				Z_IdEsterno__c  = Cost.OFFERTA_SOFTWARE_TESTALETTO,
				Z_SW_Tecnico__c = Cost.OFFERTA_SOFTWARE_TESTALETTO,
				Z_Numero_di_righe_da_ignorare__c = 1,
				Z_Enti__c       = Cost.RP_SISTEMA_TERZIARI,
				Z_Tipologia_separazione__c='Separatore',
				Z_Separatore__c = ';');
		insert cf;

		List<Z_Configuration_Fields_Details__c> listFields = new List<Z_Configuration_Fields_Details__c>();
		listFields.add(new Z_Configuration_Fields_Details__c(Z_Tipo_campo__c='Prodotto',Name='1', Z_CampoArtTest__c=true, Configuration_File__c=cf.Id));
		listFields.add(new Z_Configuration_Fields_Details__c(Z_Tipo_campo__c='Quantità',Name='2', Z_CampoArtTest__c=true, Configuration_File__c=cf.Id));
		insert listFields;
	}

	//17/07/2013:ABorsani: creato metodo per coprire caso testaletto per separatore (attualmente non usato)
	public static void createTestalettoFileSeparator(List<Product2> listProd, Document doc){

		String fileBody = 'Testaletto separatore\r\n';
		for(Product2 prod: listProd)
			fileBody +=prod.productCode+';5\r\n';

		doc.Body = Blob.valueof(fileBody);
	}

	public static void createMyHomeFile(List<Product2> listProd, Document doc){

		String fileBody = 'Z_COD_ART__C,Z_QUANTIT__C\r\n';

		for(Product2 prod: listProd)
			fileBody += prod.productCode.rightPad(20)+'    1\r\n';

		//Aggiunta più volte dello stesso prodotto fittizio per coprire codice
		String fakeProdCode = 'q1w2e3r4t5';
		String tmpCode;
		for(integer i=0;i<4;i++){

			tmpCode = fakeProdCode+Math.mod(i,2);
			fileBody += tmpCode.rightPad(20)+'    1\r\n';
		}

		doc.Body = Blob.valueof(fileBody);

	}

	public static Z_Configuration_File__c getConfigSistema(String sistema){

		return [select id from Z_Configuration_File__c where name= :sistema];
	}

	public static void createPSZFile(List<Product2> listProd, Document doc){

		String fileBody = 'PSZ\r\n';

		for(Product2 prod: listProd)
			for(integer i=0;i<2;i++)
				fileBody +='L00'+i+';1;'+prod.ProductCode+';'+prod.ProductCode+';0;0;0;0;0;1;comm 1parte;descr gruppo;0;0;0;9;10;11;N;;comm25\r\n';

		//Aggiungo le varianti corrette
		String newVar = 'myVar';
		for(integer i=0;i<2;i++)
			fileBody +='L00'+i+';1;'+listProd[0].ProductCode+';'+newVar+';0;0;0;0;0;1;comm1parte;grp;0;0;0;0;0;0;;;\r\n';

		//Creo una variante con un prodotto di origine inesistente, pertanto non viene caricato
		String fakeProdCode = 'q1w2e3r4t5';
		for(integer i=0;i<2;i++)
			fileBody +='L00'+i+';1;'+fakeProdCode+';myVar2;;;;;;1;comm1parte;grp;0;0;0;0;0;0;;;\r\n';


		//Creo una variante, replicata più volte, con un prodotto di origine inesistente
		// per coprire parte del metodo RimuoviRigheNonValide
		fakeProdCode = 'q1w2e3r4t5';
		for(integer i=0;i<2;i++)
			for(integer j=0;j<2;j++)
				fileBody +='L00'+i+';1;'+listProd[i].ProductCode+';myVar3;;;;;;1;comm1parte;grp;0;0;0;0;0;0;;;\r\n';

		//Creo una variante che ha origine da prodotti diversi, per coprire parte
		// del metodo RimuoviRigheNonValide
		for(integer i=0;i<2;i++)
			fileBody +='L00'+i+';1;'+fakeProdCode+i+';myVar4;;;;;;1;comm1parte;grp;0;0;0;0;0;0;;;\r\n';

		doc.Body = Blob.valueof(fileBody);
	}

	public static void createFakePSZFile(Document doc){

		String fileBody = 'PSZ\r\n';
		for(integer i=0;i<2;i++)
			fileBody +='L00'+i+';1;fakeCode'+i+';fakeCode'+i+';;;;;;1;comm1parte;grp;0;0;0;0;0;0;;;\r\n';

		doc.Body = Blob.valueof(fileBody);
	}

	//Genera un file PSZ con separatore errato con virgola al posto del punto e virgola
	public static void createFakePSZFileSeparator(Document doc){

		String fileBody = 'PSZ\r\n';
		for(integer i=0;i<2;i++)
			fileBody +='L00'+i+',1,fakeCode'+i+',fakeCode'+i+',,,,,,1,,,\r\n';

		doc.Body = Blob.valueof(fileBody);
	}

	//05/02/2013:ABorsani: creato metodo
	public static Prodotto__c createProdottoCustomSetting(Product2 squadraQMC){

		Prodotto__c prodCS = new Prodotto__c(
				Z_ProductCodeSquadraQMC__c   = squadraQMC.ProductCode,
				Z_NumHistoryInactivePB__c    = 1,
				Z_ListFornitori__c           = 'Fornitori',
				Z_CodProdFornitori__c        = 'CC-99',
				TipoProdVariante__c          = '99',
				SetupOwnerId                 = UserInfo.getOrganizationId(),
				RT_Squadra__c                = 'Squadra',
				RT_Sottogruppo__c            = 'Sottogruppo',
				RT_Macrofamiglia__c          = 'Macrofamiglia',
				RT_Gruppo__c                 = 'Gruppo',
				RT_Articolo__c               = 'Articolo',
				//12/02/2016:ABorsani:aggiunto campo
				Z_AnniValContr__c           = 1
		);
		insert prodCS;

		return prodCS;
	}

	//08/02/2013:ABorsani: creato metodo
	public static RichPrevCost__c createRichPrevCustomSetting(){

		//Rimozione eventuali custom Setting
		List<RichPrevCost__c> listRPC = [select id from RichPrevCost__c];
		if(!listRPC.isEmpty())
			delete listRPC;

		//Creazione nuovo custom setting
		RichPrevCost__c rpCS = new RichPrevCost__c(SogliaTotalePrezzo__c=1,AreaLavoro__c='Preventivazione',
				Z_MailProbabilitaRichPrev__c='testMail@test.com;',
				Z_SogliaProbabilitaMail__c=90, setupOwnerId=UserInfo.getOrganizationId());

		insert rpCS;
		return rpCS;
	}

	//11/02/2013:ABorsani: creato metodo
	/*public static List<Z_Incidenze__c> createIncidenze(){

		return Test.LoadData(Z_Incidenze__c.sObjectType,'TestMethod_Incidenze');
	}*/

	//14/02/2013:ABorsani: creato metodo
	public static UserPermission__c createUserPermissionCustomSetting(){

		UserPermission__c upCS = new UserPermission__c(	ModificaMargineGrp__c		= true,
														ModificaMarginePrevSist__c	= true,
														ModificaScontoGrp__c		= true,
														ModificaScontoPrevSist__c	= true,
														ProductFamiliesEditable__c	= '1,2');
		insert upCS;
		return upCS;
	}

	public static UserPermission__c createUserPermissionCS(){
		
		return new UserPermission__c(   ModificaMargineGrp__c       = true,
										ModificaMarginePrevSist__c  = true,
										ModificaScontoGrp__c        = true,
										ModificaScontoPrevSist__c   = true,
										ProductFamiliesEditable__c  = '1,2',
										Z_CreaImpianti__c           = true);
	}

	//14/02/2013:ABorsani: creato metodo
	public static List<Z_VisibilitaCampiPrevSistema__c> createVisibCampiPrevSist(){

		return Test.LoadData(Z_VisibilitaCampiPrevSistema__c.sObjectType,'TestMethod_VisibilitaPrevSist');
	}
/*Dario Buitta 2023-09-01 Pulizia
	public static Z_ProdCommissioning__c createProdCommissioning(String tipoPrev, Product2 prodAcconto, Product2 prodSaldo){

		Z_ProdCommissioning__c prodComm = new Z_ProdCommissioning__c(Z_TipoPreventivo__c= tipoPrev, Z_Acconto__c=30, Z_Saldo__c=70,
				Z_ProdottoAcconto__c= prodAcconto.Id, Z_ProdottoSaldo__c=prodSaldo.Id);

		insert prodComm;
		return prodComm;
	}*/

	//07/03/2013:ABorsani: creato metodo
	public static MDN__c createMDNCustomSetting(){


		MDN__c mdnCS = new MDN__c(Z_MdnNoQMC__c='01,02,03,04,05,06,08,09,10',
				Z_CodMdnRichPrev__c='05,06,07,08,10',
				Z_MesiDiffApprov__c=0,
				Sogliascostamento1__c=100,
				Sogliascostamento2__c=300,
				Z_TolleranzaExtrasconto__c=5, Z_TollerErogMO__c=25);

		insert mdnCS;
		return mdnCS;
	}

	public static void createMDN(){

		Test.loadData(Z_MDN__c.sObjectType,'TestMethod_MDN');
	}

	public static void createAbilitazioniMDN(){

		Test.loadData(Z_Abilitazioni_MDN__c.sObjectType,'TestMethod_AbilitazioniMDN');
	}

	public static Z_Abilitazioni_MDN__c createAbilitMDN(String tipoNegoz, String codiceMDR, String region){

		return new Z_Abilitazioni_MDN__c(Z_Mdn__c               = tipoNegoz,
				Z_ModalitaRecupero__c   = codiceMDR,
				//19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
				//Z_region__c               = region,
				Z_Attiva__c             = true);
	}

	public static Z_Abilitazione_Profili_MDN__c createAbilitProfili(Z_Abilitazioni_MDN__c abMdn, String operation,
			Profile prof){

		return new Z_Abilitazione_Profili_MDN__c(Abilitazioni_Mdn__c    = abMdn.Id,
				Z_Operazione__c     = operation,
				Z_Nome_Profilo__c   = prof.Name,
				Z_Id_Profilo__c     = prof.Id);
	}

	public static Campaign__c createCampaignCustomSetting(){

		Campaign__c campCS = new Campaign__c(   NomeEmail__c                = 'Email',
				NomeCartaceo__c             = 'CARTACEO',
				idUserAlertMail__c          = userInfo.getUserId(),
				InvioErroriEmailCampagne__c = 'test@test.com');

		insert campCS;
		return campCS;
	}

	public static Email__c createEmailCustomSetting(){

		Email__c emailCS = new Email__c(NomeWorkspaceBIC__c             = 'Preventivazione',
				NomeCartellaCC__c               = 'CALL_CENTER',
				MailUfficioKAPLavRichPrev__c    = 'VF_MailUfficioKAPLavRichPrev',
				MailTrattValoreProgetto__c      = 'VF_Trattativa_valore_Progetto',
				MailRevocaTratt__c              = 'VF_Revoca_Trattativa',
				MailProbabRichPrev_Up__c        = 'VF_Probabilita_RichPrev_UP',
				MailProbabRichPrev_Down__c      = 'VF_Probabilita_RichPrev_Down',
				MailEvtCATSuppApp__c            = 'MailEvtSuppApp',
				MailEvtCATRichInterv__c         = 'MailEvtRichInterv',
				MailChiusFattFlusso__c          = 'VF_ChiusFattFlusso',
				MailChiusErogFlusso__c          = 'VF_ChiusErogFlusso',
				IDProfiloBO__c                  = null,
				IDMittenteBIC__c                = null,
				FirmaInternet__c                = 'Firma_internet',
				FirmaFax__c                     = 'Firma fax',
				FirmaEmail__c                   = 'Firma email',
				EmailMittente__c                = 'mail@mail.it',
				DominioSms__c                   = 'dominio@sms.com',
				DominioFax__c                   = 'dominio@fax.com',
				MailChiusOffLav__c              = 'VF_ChiusOffLav',
				AS_EmailCoordinatori__c         = 'AS_AvvisoCoord',
				EmailAccettODS__c               = 'test@email.org',
				MailRevOffProdKO__c             = 'emailRevKO',
				MailRevOffProdOK__c             = 'emailrevOK');

		insert emailCS;
		return emailCS;
	}

	public static Utility__c createUtilityCustomSetting(){

		Utility__c utCS = createUtilityCS();
		insert utCS;
		return utCS;
	}

	public static Utility__c createUtilityCS(){

		Utility__c utCS = new Utility__c(
				testoEmailNotificaApprovatoriMKO__c	= 'testo email',
				URL_WSScontistica__c				= 'http://urlsconto',
				RTSostAnticipata__c					= 'SOSTITUZIONE',
				RTReso__c							= 'RESO',
				IamUser__c							= userInfo.getUserId(),
				Macrocategorie__c					= Cost.MACROCAT_ST,
				AreeCompetenzaOwnerTrattativa__c	= 'M1;M2;M3;M4'
		);

		return utCS;
	}

	//19/03/2013:ABorsani: aggiunto metodo
	public static void createSoglieApprRichPrev(List<Z_Soglia_Approvazione__c> listSoglieAppr, List<User> listUs, String tipoMDN){

		for(User us: listUs)
			listSoglieAppr.add(new Z_Soglia_Approvazione__c(Z_MDN__c                = tipoMDN,
					Z_Valore_dal__c         = -1,
					Z_Solo_Responsabili__c  = false,
					Z_Utente_MKO__c         = us.Id)
			);

	}

	public static List<UserRole> createUserRole(){

		List<UserRole> listUR = new List<UserRole>();
		for(integer i=0;i<2;i++)
			listUR.add(new UserRole(name='role '+i));

		return listUR;
	}

	//19/03/2014:ABorsani: creato metodo per ws IAM
	public static Z_Portale__c createPortale(){

		return new Z_Portale__c(Z_Abilitazione_WS__c= true,
				Z_Macrocategoria__c = 'Ma',
				Z_Codice__c         = 'fk',
				Z_URL_Principale__c = true);
	}

	public static Z_PortalUser__c createPortalUser(){

		return new Z_PortalUser__c(Z_Login__c='login@test.com',
				Z_Password__c='pwd');
	}

	public static Z_Newsletter_Utente__c createNewsletter(Z_Portale__c portal, Z_PortalUser__c portalUser){

		return new Z_Newsletter_Utente__c(Z_Portale_Web__c= portal.Id, Z_Utente_Portale__c= portalUser.Id);
	}

	public static Z_Elenco_Dispositivi_Impianti__c createElencoDispositivoImpianto(){

		return new Z_Elenco_Dispositivi_Impianti__c(Z_Codice__c=''+(Math.random()*10000000));
	}

	public static Z_Dispositivi_Impianto__c createDispositivoImpianto(Asset imp, Z_Elenco_Dispositivi_Impianti__c edi){

		return new Z_Dispositivi_Impianto__c(Z_Asset__c= imp.Id, Z_Dispositivo__c=edi.Id);
	}

	public static Z_MH_Funzionalit__c createFunzioniMH(){

		return new Z_MH_Funzionalit__c(Z_Codice__c=''+(Math.random()*10000000));
	}

	public static Z_MH_Funzioni_Impianti__c createFunzioniImpiantoMH(Asset imp, Z_MH_Funzionalit__c funz){

		return new Z_MH_Funzioni_Impianti__c(Z_Asset__c= imp.Id, Z_Funzione__c=funz.Id);
	}

	public static Z_OrdineServizio__c createODS(Account acc, String tipoOds){

		return new Z_OrdineServizio__c(Z_Cliente__c         = acc.Id,
				Z_TipoServizio__c   = tipoOds,
				Z_Serial_Number__c  = 'my sn',
				Stato__c            = Cost.ODS_BOZZA,
				Z_Condizioni_di_Pagamento__c = 'Condizioni in essere');
	}

	public static DDTCost__c createDDTCustomSetting(){

		return new DDTCost__c();
	}

	//14/01/2015:ABorsani: aggiunto metodo
	public static Z_TraduzioneIAM__c createTraduzioneIAM(String tipo){

		return new Z_TraduzioneIAM__c(Z_Tipo__c=tipo);
	}

	public static List<Z_TraduzioneIAM__c> createTraduzioniIAMSample(){

		List<Z_TraduzioneIAM__c> listTradIAM = new List<Z_TraduzioneIAM__c>();

		//Generazione voci per ogni tipo
		for(PicklistEntry pe: Z_TraduzioneIAM__c.Z_Tipo__c.getDescribe().getPickListValues())
			if(pe.isActive()){

				String tipo = pe.getValue();

				for(integer i=0;i<10;i++)
					listTradIAM.add(createTraduzioneIAM(tipo));
			}

		return listTradIAM;

	}

	public static Z_Liste_Valori__c createListaValori(){

		return new Z_Liste_Valori__c(Name = cost.FOR_PRD_NO_BT, Z_Codice__c = 'F1', z_valore__c = 'F1');
	}

	public static Casi__c createCasiCustomSetting(){

		return new Casi__c(BloccaCambioTitolare__c=true);
	}

	//Ramona 24/03/15
	public static AccountTeamMember createAccountTeamMember(Account acc){

		return new AccountTeamMember(TeamMemberRole='Retail',
				AccountId=acc.Id);
	}

	public static Z_ServizioProdotto__c createServizioProdotto(Product2 prod, Product2 serv){

		return new Z_ServizioProdotto__c(Z_Prodotto__c=prod.Id, Z_Servizio__c= serv.Id);
	}

	public static Z_Gruppo_Offerta__c createGruppoOfferta(Z_Offerta__c off){

		return new Z_Gruppo_offerta__c(Z_Offerta__c=off.Id);
	}

	public static Z_RigaOfferta__c createRigaOfferta(Z_Offerta__c off, Z_Gruppo_offerta__c grpOff, Product2 prod){

		return new Z_RigaOfferta__c(Z_Offerta__c=off.Id, Z_GruppOfferta__c= grpOff.Id, Z_Prodotto__c=prod.Id);
	}

	public static Product2 createProdotto(String name, String prodCode, boolean isActive){

		return new Product2(Name=name,
				ProductCode= prodCode,
				isActive=isActive);
	}

	public static Emailtemplate createEmailTemplate(string devName){

		return new EmailTemplate(FolderId = UserInfo.getUserId(),
				Name = 'My Name',
				DeveloperName = devName,
				isActive = true,
				TemplateType = 'visualforce',
				Subject = 'My Subject',
				Body = 'My Body',
				Markup = '<messaging:emailTemplate subject="My subject" recipientType="Contact" >'+
						'<messaging:plainTextEmailBody>Body</messaging:plainTextEmailBody>'+
						'</messaging:emailTemplate>');
		// relatedToType="Z_PortalUser__c" language="IT"
	}

	public static Emailtemplate createTextEmailTemplate(string devName){

		return new EmailTemplate(FolderId = UserInfo.getUserId(),
				Name = 'My Name',
				DeveloperName = devName,
				isActive = true,
				TemplateType = 'text',
				Subject = 'My Subject',
				Body = 'My Body');
	}

	//19/11/2015:ABorsani: creato metodo
	public static Pricebook2 createPricebook(String name){

		return new Pricebook2(Name=name, isActive=true);
	}

	public static PricebookEntry createPricebookEntry(Pricebook2 pb, Product2 prod){

		return new PricebookEntry(Pricebook2Id      = pb.Id,
				Product2Id      = prod.Id,
				UnitPrice       = 1,
				useStandardprice= false,
				IsActive        = true);
	}

	public static Z_Listino__c createListinoEstensione(Pricebook2 pb){

		Date dtToday = Date.today();

		//Creo oggetto listino std di estensione
		return new Z_Listino__c(Name=pb.Name,
				Z_Listino__c=pb.Id,
				Z_Inizio_Validita__c = dtToday.addYears(-1),
				Z_Fine_Validita__c   = dtToday.addDays(2));
	}

	public static Z_ListinoLivelloA__c createLivA(){

		return new Z_ListinoLivelloA__c();
	}

	//18/02/2015 Rotatori: Creato metodo di Test per Generazione Codici Cupon (Creazione Richiesta Codice Contratto)
	public static Z_RichiestaCodiceContratto__c createRichiestaCodiceContratto(){

		return new Z_RichiestaCodiceContratto__c(
				Z_MesiGaranzia__c   = 11,
				Z_Quantita__c       = 2,
				Z_TipoContratto__c  = '21',
				Z_TipoServizio__c   = '21',
				Z_TipoVendita__c    = '2');
	}

	public static Z_CodiciContratto__c createCodiciContratto(Z_RichiestaCodiceContratto__c rcc){

		return new Z_CodiciContratto__c(Z_Richiesta__c= rcc.Id);
	}

	//24/02/2016 Rotatori: Creo Metodo per popolamento caso di Test WS_IAM_ConfermaMail
	public static Z_PortalUser__c createPortalUser(String conId,String leaId){

		return new Z_PortalUser__c( Z_Login__c      =   'login@test.com',
				Z_Password__c   =   'pwd',
				Z_Contatto__c   =   conId,
				Z_Lead__c       =   leaId);
	}

	public static Attachment createAttachment(Id parentId){

		return new Attachment(  ParentId    = parentId,
				Body        = Blob.valueOf('test'),
				Name        = 'MyName.txt');
	}

	public static Elenco_Articoli_per_Tipo_Ods__c createElencoArticoliTipoODS(String tipoODS){

		return new Elenco_Articoli_per_Tipo_Ods__c(Name= tipoODS);
	}

	public static Z_ServizioSelezionato__c createServizioSelezionato(Z_OrdineServizio__c ods, Product2 prd){

		return new Z_ServizioSelezionato__c(Z_Codice_Servizio__c    = prd.ProductCode,
				Z_Servizio__c           = prd.Id,
				Z_Ordine_Servizio__c    = ods.Id,
				Z_Prezzo_di_Listino__c  = 100,
				Z_Prezzo_di_Vendita__c  = 50);
	}

	public static Z_Qualifica_Contatto__c createQualificaContatto(String name){

		return new Z_Qualifica_Contatto__c(Name = name);
	}

	public static Server__c createServerCS(){

		return new Server__c(Name='MyName',
				url__c='myUrl');
	}

	public static DefaultCAT__c createDefCatCS(){

		return new DefaultCAT__c(FiltroMacroCAT__c='AR-EU-IMM-IQ-RIV-ST-VAR',
				Cognome__c='TITOLARE');
	}

	public static Z_Caso_CostoOggetto__c createCasoCostoOggetto(Id casoCosto, String oggettoTicket){
		return new Z_Caso_CostoOggetto__c(  Costi_Ticket__c = casoCosto,
				Oggetto_Tkt__c  = oggettoTicket);
	}

	public static Z_Listino__c createListinoCustom(Pricebook2 pb){

		Date dtToday = Date.today();

		//Creo oggetto listino std di estensione
		return new Z_Listino__c(Name='RR-Test'+System.currentTimeMillis(),
				Z_Listino__c=pb.Id,
				Z_Inizio_Validita__c = dtToday.addYears(-1),
				Z_Fine_Validita__c   = dtToday.addDays(2));
	}

	public static Z_Offerta__c createPreventivoOptyListino() {
		Pricebook2 newprice = createPricebook(Cost.LISTINO_RR+'%'+System.currentTimeMillis());
		insert newprice;

		Z_Listino__c listino = createListinoCustom(newprice);
		insert listino;

		Opportunity opp = createOptyNew('Qualifica', 'Sell out', 'Famiglia');
		opp.CloseDate= date.today().addDays(1);
		opp.Stato__c = 'Vendita';
		insert opp;

		return createPreventivo(opp, listino);
	}

	public static Z_Offerta__c createPreventivo(Opportunity opp, Z_Listino__c listino) {
		Z_Offerta__c off = new Z_Offerta__c();
		off.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
		off.Name = System.currentTimeMillis()+'-001';
		off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
		off.Z_Normativa__c='Test';
		off.Opportunity__c = opp.Id;
		off.Z_Listino__c = listino.Id;
		return off;
	}

	public static Z_WorkflowCoda__c createWorkflowCoda(String Nome,
			String PreventivistaDa /*Richiedente*/, String PreventivistaA /*Ente*/) {
		return new Z_WorkflowCoda__c(Name=Nome,
				Z_PreventivistaDa__c=PreventivistaDa,
				Z_PreventivistaA__c=PreventivistaA);
	}

	public static PRG_RecordTypeID__c createPRGRecTypeId(){

		Id standardPricebookId  = Test.getStandardPricebookId();
		return new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
	}

	//RChinnici:14/02/2022: Aggiunto per cambiare ruolo per TK-1234
	public static void setCurrUserToProfile(String profileName){

		UserRole roleSTCBO = TestMethod_Data.getRoleByName(profileName);
		User currUs = new User(Id=UserInfo.getUserId());

		system.runAs(currUs){

			currUs.userRoleId = roleSTCBO.Id;
			update currUs;
		}

	}
	
	public static List<Schema.PicklistEntry> getPicklistEntryByField(SObjectField field){
		
		//Estrazione voci attive picklist
		List<Schema.PicklistEntry> listPE = new List<Schema.PicklistEntry>();
		
		for(Schema.PicklistEntry pe: field.getDescribe().getPicklistValues()){
			if(pe.isActive()){
				listPE.add(pe);
			}
		}
		
		return listPE;
	}

	public static GestioneParcoClienti__c createGestParcoCliCS(){
		
		return new GestioneParcoClienti__c(SetupOwnerId=UserInfo.getUserId(),
											flag_disattiva_trigger_e_reg_conv__c = false
		);
	}
	
	public static Z_Macrofamiglia_Fatturata__c createMacrofamigliaFatturata(Account acc, String macroFam){
		
		return	new Z_Macrofamiglia_Fatturata__c(	Z_Account__c		= acc.Id,
													Z_Macrofamiglia__c	= macroFam,
													Z_Operazione__c		= 'Nuova Macrofamiglia',
													Z_FTC_Assegnato__c	= userInfo.getUserId());
	}
	
}