/**
*	Autore: 			MRigamonti
*	Data creazione: 	10/06/2019
*	Descrizione:		Classe di test per PreventivoSistema_RegCodArt (copertura QA 91%)
*	Modifica:
**/
@isTest
public class Test_PreventivoSistema_RegCodArt {

	@testSetup static void test_setup() {
		//Creazione Account and related
		Z_Nazione__c nazione = new Z_Nazione__c();
		nazione.Z_Codice__c = 'IT';
		insert nazione;

		Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
		co.Z_Oggetto__c =  sObjectType.Account.getName();
		co.Z_Ultimo_Utilizzato__c = 23;
		insert co;
		Z_Codice_Oggetto__c co2 = new Z_Codice_Oggetto__c();
		co2.Z_Oggetto__c =  sObjectType.Z_Codice_Cliente_Bic_Esic__c.getName();
		co2.Z_Ultimo_Utilizzato__c = 42;
		insert co2;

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
		acc.Z_IdCliente__c = '4-8';
		//acc.Z_Macrocategoria__c = 'ST';
		acc.Z_MacroCat__c = 'GG';
		acc.Z_IdCliente__c='01-123';
		insert acc;
		system.debug('acc: '+acc);

		//Creazione Utente Admin
		User utente = TestMethod_Data.createUser();
		utente.ProfileId = TestMethod_Data.getProfileByName('Amministratore del sistema').Id;
		insert utente;

		//Creazione Preventivo
		Z_Offerta__c thePrev = TestMethod_Data.createPreventivoOptyListino();
		// thePrev.Z_Area__c='M1';
		thePrev.Z_Tipo__c = Cost.RP_SISTEMA_QUADRI;
		thePrev.Z_Preventivista__c = utente.Id;
		thePrev.Z_Stato__c = 'In Lavorazione';
		//thePrev.Z_Code_Preventivazione__c = lstPreventivisti[1].Id;
		insert thePrev;
        system.debug('TestPrevSistema_Unit1::thePrev: '+thePrev);

		//Creazione Gruppi offerta
        Z_Gruppo_offerta__c gruppo2 = new Z_Gruppo_offerta__c();
        gruppo2.Name = 'Test2';
        gruppo2.Z_Offerta__c = thePrev.Id;
        gruppo2.Z_Quantita__c = 1;
		gruppo2.Z_QtaArtAcc__c =5;
		gruppo2.Z_GestioneLotti__c=true;
		gruppo2.Z_ClienteRegCodArt__c = acc.Id;
		gruppo2.Z_CodArtReg__c = '01-123';
        insert gruppo2;

        Z_Gruppo_offerta__c gruppo = new Z_Gruppo_offerta__c();
        gruppo.Name = 'Test';
        gruppo.Z_Offerta__c = thePrev.Id;
        gruppo.Z_QuadroMontatoCablato__c = true;
		gruppo.Z_GestioneLotti__c = false;
        gruppo.Z_Quantita__c = 1;
		gruppo.Z_QtaArtAcc__c = -1;
		gruppo.Z_CodArtReg__c = '01-123';
		//Z_ClienteRegCodArt__c = Accountiid
        insert gruppo;


		//Creazione Prodotti
		List<Product2> listProd1 = new List<Product2>();
		List<Product2> listProd2 = new List<Product2>();
		List<Product2> listProd3 = new List<Product2>();
		List<Product2> listProd4 = new List<Product2>();
		List<Product2> listProd5 = new List<Product2>();

		TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);

		List<Z_RigaOfferta__c> lstRighe = new List<Z_RigaOfferta__c>();
		lstRighe.add(TestMethod_Data.createRigaOfferta(thePrev, gruppo, listProd1[0]));
		lstRighe.add(TestMethod_Data.createRigaOfferta(thePrev, gruppo, listProd1[0]));
		lstRighe.add(TestMethod_Data.createRigaOfferta(thePrev, gruppo2, listProd1[0]));
		lstRighe.add(TestMethod_Data.createRigaOfferta(thePrev, gruppo2, listProd1[0]));
		insert lstRighe;

		listProd1[0].Z_ArticoloSpeciale__c=true;
		update listProd1;

		gruppo.Z_ArtAccess__c = listProd1[0].Id;
		gruppo2.Z_ArtAccess__c = listProd2[0].Id;
		update gruppo;
		update gruppo2;
	}

	static testmethod void Test_reloadClienteRegCodArt() {
		Z_Offerta__c thePrev = [SELECT Id FROM Z_Offerta__c LIMIT 1];
		Z_Gruppo_offerta__c gruppo = [SELECT Id FROM Z_Gruppo_offerta__c WHERE Name='Test' LIMIT 1];
		Account acc = [SELECT Id FROM Account WHERE Name =: 'TheAccount'+Date.Today() LIMIT 1];
		PageReference pageRef = Page.PreventivoSistema_RegCodArt;
		Test.setCurrentPage(pageRef);

        ApexPages.StandardController stsContr = new ApexPages.standardController(thePrev);
		Test.startTest();
		PreventivoSistema_RegCodArt prevSisRca = new PreventivoSistema_RegCodArt(stsContr);

		try {
			//Test 1
            system.debug('Test_reloadClienteRegCodArt::Test 1');
			prevSisRca.reloadClienteRegCodArt();

			//Test 1.1
			prevSisRca.grpAcc.Z_ClienteRegCodArt__c = '0015700001nLhOwAAK';
            system.debug('Test_reloadClienteRegCodArt::Test 1.1');
			prevSisRca.reloadClienteRegCodArt();

			//Test 2
			prevSisRca.grpAcc.Z_ClienteRegCodArt__c = acc.Id;
            system.debug('Test_reloadClienteRegCodArt::Test 2');
			prevSisRca.reloadClienteRegCodArt();

			// gruppo.Z_ClienteRegCodArt__c = acc.Id;
			// update gruppo;
			// prevSisRca.grpAcc = gruppo;
			// //prevSisRca = new PreventivoSistema_RegCodArt(stsContr);
			// prevSisRca.reloadClienteRegCodArt();

			//Test 3
			//Crea Codice Cliente Bic Esic
			Z_Codice_Cliente_Bic_Esic__c codBicEsic = new Z_Codice_Cliente_Bic_Esic__c();
			codBicEsic.Id_Account__c = acc.Id;
			codBicEsic.Z_Flag_Obsoleto_Esic__c = false;
			codBicEsic.Z_Codice_Cliente_Esic__c = '4815162342';
			insert codBicEsic;
            system.debug('Test_reloadClienteRegCodArt::Test 3');
			prevSisRca.reloadClienteRegCodArt();

			//Test 4
			//prevSisRca.grpAcc = gruppo;
			prevSisRca = new PreventivoSistema_RegCodArt(stsContr);
            system.debug('Test_reloadClienteRegCodArt::Test 4');
			prevSisRca.reloadClienteRegCodArt();
		}
		catch(Exception e){
			system.debug('Catch Exception Test: '+e); }
	}

	static testmethod void Test_generaOrdine() {
		Z_Offerta__c thePrev = [SELECT Id FROM Z_Offerta__c LIMIT 1];
		Z_Gruppo_offerta__c gruppo = [SELECT Id FROM Z_Gruppo_offerta__c WHERE Name='Test2' LIMIT 1];
		Account acc = [SELECT Id FROM Account WHERE Name =: 'TheAccount'+Date.Today() LIMIT 1];
		PageReference pageRef = Page.PreventivoSistema_RegCodArt;
		Test.setCurrentPage(pageRef);

        ApexPages.StandardController stsContr = new ApexPages.standardController(thePrev);
		Test.startTest();
		PreventivoSistema_RegCodArt prevSisRca = new PreventivoSistema_RegCodArt(stsContr);

		try {
			prevSisRca.grpAcc.Z_ClienteRegCodArt__c = acc.Id;
			//prevSisRca.grpAcc = gruppo;
            system.debug('Test_generaOrdine::Pre Test 1');
			prevSisRca.reloadClienteRegCodArt();
			//Test 1
			//Crea Codice Cliente Bic Esic
			Z_Codice_Cliente_Bic_Esic__c codBicEsic = new Z_Codice_Cliente_Bic_Esic__c();
			codBicEsic.Id_Account__c = acc.Id;
			codBicEsic.Z_Flag_Obsoleto_Esic__c = false;
			codBicEsic.Z_Codice_Cliente_Esic__c = '4815162342';
			insert codBicEsic;
            system.debug('Test_generaOrdine::Test 1');
			prevSisRca.generaOrdine();

			//Test 2
			prevSisRca = new PreventivoSistema_RegCodArt(stsContr);
			prevSisRca.ord.Z_NumRif__c = 'Numero riferimento ordine';
			prevSisRca.ord.Z_DataScadenza__c = Date.Today().addDays(1);
			prevSisRca.custListGrp[0].selected = true;
			prevSisRca.custListGrp[1].selected = true;
            system.debug('Test_generaOrdine::Test 2');
			prevSisRca.saveCodArt();
			prevSisRca.generaOrdine();
			/* prevSisRca.custListGrp[0].grp = gruppo2;
			prevSisRca.custListGrp[0].grp.Z_QtaArtAcc__c =5;
			prevSisRca.custListGrp[0].grp.Z_GestioneLotti__c=true;
			prevSisRca.custListGrp[0].grp.Righe_Offerta__r = new List<Z_Rigaofferta__c>();
			prevSisRca.custListGrp[0].grp.Righe_Offerta__r.add(new Z_Rigaofferta__c(Z_ArticoloSpeciale__c=true,Z_Quantity__c=1,Z_PrezzoGGLotto1__c=5)); */

			//Test 2.1
			prevSisRca.custListGrp[0].selLotto='1';
            system.debug('Test_generaOrdine::Test 2.1');
			prevSisRca.generaOrdine();

			//Test 3
			//prevSisRca.custListGrp[0].grp.Righe_Offerta__r.add(new Z_Rigaofferta__c(Z_ArticoloSpeciale__c=true,Z_Quantity__c=1,Z_Prodotto__c=listProd1[0],Z_PrezzoGGLotto2__c=5));
			prevSisRca.custListGrp[0].selLotto='2';
            system.debug('Test_generaOrdine::Test 3');
			prevSisRca.generaOrdine();

			//Test 4
			//prevSisRca.custListGrp[0].grp.Righe_Offerta__r.add(new Z_Rigaofferta__c(Z_ArticoloSpeciale__c=true,Z_Quantity__c=1,Z_Prodotto__c=listProd1[0],Z_PrezzoGGLotto2__c=5));
            system.debug('Test_generaOrdine::Test 4');
			gruppo.Z_QtaArtAcc__c =4;
			update gruppo;
			prevSisRca = new PreventivoSistema_RegCodArt(stsContr);
			prevSisRca.custListGrp[0].selLotto='3';
			prevSisRca.ord.Z_NumRif__c = '16';
			prevSisRca.ord.Z_DataScadenza__c = Date.Today().AddDays(1);

			thePrev.Z_Tipo__c = Cost.RP_SISTEMA_CEB;
			update thePrev;
			prevSisRca.saveCodArt();
			prevSisRca.generaOrdine();

			//prevSisRca.reloadGrpOff(false);
		}
		catch(Exception e){
			system.debug('Catch Exception Test: '+e); }
	}

	static testmethod void Test_generaOrdinePulito() {
		Z_Offerta__c thePrev = [SELECT Id FROM Z_Offerta__c LIMIT 1];
		Z_Gruppo_offerta__c gruppo2 = [SELECT Id FROM Z_Gruppo_offerta__c WHERE Name='Test2' LIMIT 1];
		Z_Gruppo_offerta__c gruppo = [SELECT Id FROM Z_Gruppo_offerta__c WHERE Name='Test' LIMIT 1];
		Account acc = [SELECT Id FROM Account WHERE Name =: 'TheAccount'+Date.Today() LIMIT 1];
		PageReference pageRef = Page.PreventivoSistema_RegCodArt;
		Test.setCurrentPage(pageRef);

        ApexPages.StandardController stsContr = new ApexPages.standardController(thePrev);
		Test.startTest();
		PreventivoSistema_RegCodArt prevSisRca = new PreventivoSistema_RegCodArt(stsContr);

		try {

			//Crea Codice Cliente Bic Esic
			Z_Codice_Cliente_Bic_Esic__c codBicEsic = new Z_Codice_Cliente_Bic_Esic__c();
			codBicEsic.Id_Account__c = acc.Id;
			codBicEsic.Z_Flag_Obsoleto_Esic__c = false;
			codBicEsic.Z_Codice_Cliente_Esic__c = '4815162342';
			insert codBicEsic;

			gruppo.Z_QtaArtAcc__c =4;
			update gruppo;
			gruppo2.Z_QtaArtAcc__c =7;
			update gruppo2;

			prevSisRca.grpAcc.Z_ClienteRegCodArt__c = acc.Id;
			prevSisRca.reloadClienteRegCodArt();

			prevSisRca = new PreventivoSistema_RegCodArt(stsContr);
			prevSisRca.ord.Z_NumRif__c = 'Numero riferimento ordine';
			prevSisRca.ord.Z_DataScadenza__c = Date.Today().addDays(1);
			prevSisRca.custListGrp[0].selected = true;
			prevSisRca.custListGrp[1].selected = true;

			prevSisRca.custListGrp[0].selLotto='3';

			prevSisRca.ord.Z_NumRif__c = '16';
			prevSisRca.ord.Z_DataScadenza__c = Date.Today().AddDays(1);
			//Test 1
            system.debug('Test_generaOrdinePulito::Test 1');
			prevSisRca.generaOrdine();
		}
		catch(Exception e){
			system.debug('Catch Exception Test: '+e); }
	}
}