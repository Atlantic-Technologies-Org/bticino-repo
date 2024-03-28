/**
*	Autore: 			MRigamonti
*	Data creazione: 	10/06/2019
*	Descrizione:		Classe di test per ErogaExtrasconto (copertura QA 89%)
*	Modifica:			
**/
@isTest
public class Test_ErogaExtrasconto {

	@TestSetup
	static void setup(){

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
		//acc.Z_Macrocategoria__c = 'ST';
		acc.Z_MacroCat__c = 'GG';
		acc.Z_IdCliente__c='9999-000';
		acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
		acc.sede_invio_NC__c = true;//BICSWITCHON
		acc.sede_invio_extrasconto__c = true;//BICSWITCHON
		insert acc;

		system.debug('acc: '+acc);
		system.debug('ninjastep acc.Z_Macrocategoria__c: '+acc.Z_Macrocategoria__c+' - acc.Z_Stato_Fatt__c: '+acc.Z_Stato_Fatt__c);

		//Creazione Prodotti
		List<Product2> listProd1 = new List<Product2>();
		List<Product2> listProd2 = new List<Product2>();
		List<Product2> listProd3 = new List<Product2>();
		List<Product2> listProd4 = new List<Product2>();
		List<Product2> listProd5 = new List<Product2>();
		//BICSWITCHON
		Id pricebookId = Test.getStandardPricebookId();
		PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c();
		cs.StandardPricebookID__c=pricebookId;
		insert cs;

		TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);

		//Creazione custom setting per trigger Opportunity_AU_ChiusuraTrattativa
		TestMethod_Data.createMDNCustomSetting();

		//Creazione custom setting per callout ws sconti
		TestMethod_Data.createUtilityCustomSetting();
		Utility__c util = [SELECT Id,SettingTrattativeExtrasconto__c FROM Utility__c LIMIT 1];//BICSWITCHON
		util.SettingTrattativeExtrasconto__c='04;MR04;05;Famiglia;Sell in;10';//BICSWITCHON
		update util;//BICSWITCHON

		List<Trattativa__c> listTratt = new List<Trattativa__c>();

		Date dtToday 	= Date.today();
		Date dtFrom		= dtToday.addDays(-3);
		Date dtTo		= dtToday.addDays(-1);
		//EScudo, 03/01/17 gestisco errore dato da val rule: date in anni diversi se si lancia 2 o 3 gennaio
		if(dtFrom.year() != dtTo.year()){
			dtFrom = dtToday.addDays(-10);
			dtTo = dtToday.addDays(-8);
		}
		//Definizione trattative Extrasconto
		 //theTrattativa;


		//for(integer i=0;i<3;i++){
		Trattativa__c theTrattativa = new Trattativa__c();
			theTrattativa = TestMethod_Data.createTrattativaGenericNOInsert('05', Cost.CANALE_SELLOUT,
					Cost.FAMIGLIA, Cost.NEGOZIAZIONE_06, 'MR04', acc);
			theTrattativa.GG_Punto_Vendita__c 					= acc.Id;
			//Le date di validità devono essere nel passato
			theTrattativa.Periodo_Dal__c						= dtFrom;
			theTrattativa.Periodo_Al__c							= dtTo;
			theTrattativa.Motivo_Spesa__c	= '30';
			theTrattativa.Da_cumulare__c = true;
			theTrattativa.Sede_Invio_MO_NC__c=acc.Id;
			insert theTrattativa;

			//listTratt.add(theTrattativa);
			system.debug('§§§ theTrattativa: '+theTrattativa);
			system.debug('§§§ theTrattativa valido dal: '+theTrattativa.Anno_Dal__c);
			system.debug('§§§ theTrattativa valido dal: '+theTrattativa.Anno_Al__c);
		//}
		//insert listTratt;
		//Generazione MDR per approvazione trattativa da classe Approvazione_Manager e generazione trattativa 04
		List<Z_MDN__c> listMDN = new List<Z_MDN__c>();

		//Trattativa 08
		Z_MDN__c mdn = new Z_MDN__c(name ='tratt04',Z_Codice__c=Cost.Negoziazione_07,RecordTypeId=Cost.RECORD_TYPE_MDN);
		listMDN.add(mdn);

		//Modalita di recupero Extrasconto
		Z_MDN__c mdr = new Z_MDN__c(name =theTrattativa.Modalita_Recupero__c,Z_Codice__c='MR04',
				recordTypeId=Cost.RECORD_TYPE_MDR,
				Z_Modalita_Approvazione__c= Cost.APPROVAZIONE_MDN_02);
		listMDN.add(mdr);
		insert listMDN;
		//Inserimento righe MDN
		List<Z_Righe_MDN__c> listRighe = new List<Z_Righe_MDN__c>();
		Z_Righe_MDN__c riga;



		riga = RigheMDN_Manager.createRigaMDN(listProd1[0], theTrattativa);
		riga.Z_GG_Rif__c				= acc.Id;
		riga.Z_sconto_GG__c				= 1;
		riga.Z_Fatt_Target_Famiglia__c 	= 5000;
		riga.Z_Sconto_Base__c 			= 2;
		riga.Z_Sconto__c 				= 3;
		riga.Z_Scost_Listini__c			= 3;
		listRighe.add(riga);

		riga = RigheMDN_Manager.createRigaMDN(listProd2[1], theTrattativa);
		riga.Z_GG_Rif__c				= acc.Id;
		riga.Z_sconto_GG__c				= 1;
		riga.Z_Fatt_Target_Famiglia__c 	= 5000;
		riga.Z_Sconto_Base__c 			= 2;
		riga.Z_Sconto__c 				= 3;
		riga.Z_Scost_Listini__c			= 3;
		listRighe.add(riga);

		riga = RigheMDN_Manager.createRigaMDN(listProd3[2], theTrattativa);
		riga.Z_GG_Rif__c				= acc.Id;
		riga.Z_sconto_GG__c				= 1;
		riga.Z_Fatt_Target_Famiglia__c 	= 5000;
		riga.Z_Sconto_Base__c 			= 2;
		riga.Z_Sconto__c 				= 3;
		riga.Z_Scost_Listini__c			= 3;
		listRighe.add(riga);

		Test.startTest();
		insert listRighe;
		Test.stopTest();


	}
	static testmethod void Test_ErogaExtrasconto(){

		List<Trattativa__c> theTrattativa = [SELECT id,Da_cumulare__c,Motivo_Spesa__c,Periodo_Al__c,Periodo_Dal__c,GG_Punto_Vendita__c,Fase__c,Famiglia_Articolo__c
													,Tipo_Trattativa__c,Modalita_Recupero__c,Canale__c,Descrizione__c,Cliente__c,Anno_Dal__c,Anno_Al__c,Mese_Al__c,
													Mese_Dal__c,RecordTypeId,Sede_Invio_MO_NC__c
											 FROM Trattativa__c limit 1];




		//Imposto la fase negoziazione in quanto la regola di flusso la imposta su Bozza
		/*for(Trattativa__c currTratt: theTrattativa)
			currTratt.Fase__c = '03';//Cost.STAGE_NAME_NEGOZIAZIONE;
		update theTrattativa;*/
		

		//ErogaExtrasconto ee = new ErogaExtrasconto(new ApexPages.Standardcontroller(theTrattativa[0])); BICSWITCHON

		//Imposto la fase Chiusa Vinta
		/*for(Trattativa__c currTratt: theTrattativa)
			currTratt.Fase__c = '05';//??? Cost.STAGE_NAME_VINTA;
		update theTrattativa;*/

		Test.setMock(webserviceMock.class, new Mock_WS_Sconti());
		//ee = new ErogaExtrasconto(null);
		ErogaExtrasconto ee = new ErogaExtrasconto(new ApexPages.Standardcontroller(theTrattativa[0]));
		//ee.eroga();
		Test.startTest();
		//Test.startTest();

    	VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;
        VariabiliStatiche.uncallWs=true;
    	VariabiliStatiche.runRecScontistica = false;
        VariabiliStatiche.runCopiaGGRif = false;
		//ee.eroga();

		for(ErogaExtrasconto.Trattativa tratt: ee.listTratt)
			tratt.selected = true;

		//BICSWITCHON
		/*ee.oppExtra.Cliente__c 	= acc.Id;
		ee.oppExtra.Periodo_Al__c = dtToday.addDays(1);
		*/


		try {
			ee.calcolaImporto();
			ee.eroga();
			//BICSWITCHON
			ee.listTratt[0].selected=false;
			ee.processCheckChange();
			ee.checkAllValue=true;
			ee.processCheckAllChange();
			ee.cancel();
		}
        catch(Exception e){
            system.debug('Catch Exception Test: '+e);
        }
		
		try {
			ee.calcolaImporto();
			//ee.updFlagSedi();BICSWITCHON
		}
        catch(Exception e){
            system.debug('Catch Exception Test: '+e);
        }
		Test.stopTest();
	}
}