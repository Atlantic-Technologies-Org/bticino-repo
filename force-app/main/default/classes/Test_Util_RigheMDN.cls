@isTest
public class Test_Util_RigheMDN {

	public static testmethod void test_CT_RigheMDNSconto() {
		Id pricebookId = Test.getStandardPricebookId();
		PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c();
		cs.StandardPricebookID__c=pricebookId;
		insert cs;
		//Creazione Account
		Z_Nazione__c nazione = new Z_Nazione__c();
		nazione.Z_Codice__c = 'IT';
		insert nazione;

		Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
		co.Z_Oggetto__c =  'Cliente';
		co.Z_Ultimo_Utilizzato__c = 23;
		insert co; 

		Account accgg = new Account();
		accgg.Name = 'Acc dataCreator';
		accgg.Z_Partita_IVA__c = '11390840152';
		accgg.Z_Codice_Fiscale__c = 'ertert54e45e456f';
		accgg.BillingStreet = 'VIA PROVA 27';
		accgg.BillingCity = 'GENOVA';
		accgg.BillingPostalCode = '21110';
		accgg.BillingState = 'VA';
		accgg.BillingCountry = 'IT';
		accgg.Z_CAP_Sede_Legale__c = '21110';
		accgg.Z_Localita_sede_legale__c = 'GENOVA';
		accgg.Z_Provincia_sede_legale__c = 'VA';
		accgg.BillingCountry = 'IT';
		accgg.Z_Descrizione_Nazione__c = nazione.Id;
		accgg.Z_Macrocategoria__c='ST';
		accgg.Z_Da_Prospect__c = true;
		accgg.Z_Codice_Servizi__c = 'Test';
		accgg.Z_MacroArea__c ='M1';
		accgg.Z_MacroCat__c = 'GG';
		accgg.Z_Stato_Fatt__c=false;
		accgg.Z_IdCliente__c='9999-00';

		insert accgg;
		system.debug('acc: '+accgg);
		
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
		Trattativa__c theTrattativa, theTrattativa2, theTrattativa3;
		theTrattativa = TestMethod_Data.createTrattativaGenericNOInsert('03', Cost.CANALE_SELLOUT,
														Cost.FAMIGLIA, Cost.NEGOZIAZIONE_06, 'MR04', accgg);
		theTrattativa.GG_Punto_Vendita__c 					= accgg.Id;
		//Le date di validità devono essere nel passato
		theTrattativa.Periodo_Dal__c						= dtFrom;
		theTrattativa.Periodo_Al__c							= dtTo;
		listTratt.add(theTrattativa);
		system.debug('§§§ theTrattativa: '+theTrattativa);

		insert listTratt;

		List<Z_Righe_MDN__c> listRighe = new List<Z_Righe_MDN__c>();
		Z_Righe_MDN__c riga;
		set<Id> righeId = new Set<Id>();

		for(Trattativa__c tratta: listTratt) {
			for(Integer i=0; i<3; i++){
				
				riga = RigheMDN_Manager.createRigaMDN(listProd1[0], tratta);
				riga.Z_GG_Rif__c				= accgg.Id;
				riga.Z_sconto_GG__c				= 1+i;
				riga.Z_Fatt_Target_Famiglia__c 	= 5000+i;
				riga.Z_Sconto_Base__c 			= 2+i;
				riga.Z_Sconto__c 				= 3+i;
				riga.Z_RecCumStim__c 			= 1+i;
				riga.Z_Scost_Listini__c			= 1+i;
				listRighe.add(riga);
			}
		}
		
		insert listRighe;
		for(Z_Righe_MDN__c theRiga: listRighe)
			righeId.add(theRiga.Id);

		Test.startTest();
		//Test.setMock(webserviceMock.class, new Mock_WS_Sconti());
		Test.setMock(webserviceMock.class, new Mock_WS_ScontiNew());
		
		try {
			Util_RigheMDN.calcolaSconto(listRighe[0]);
			Util_RigheMDN.calcolaFatturato(listRighe[0]);
			Util_RigheMDN.IdRigaUnivoco(listRighe[0]);
		}
		catch(Exception e){
			system.debug('Catch Exception Test: '+e); }
	}
}