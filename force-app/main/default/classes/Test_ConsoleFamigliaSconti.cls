/*
*	Autore: 		Roberto Dell'Acqua/ABorsani
*	Data creazione:	08/07/2015
*	Classi Testate:	ConsoleFamigliaSconti_Controller // ScontiGGCrea_Controller 
*   Classe di Test: Test_ConsoleFamigliaSconti
*/
@isTest
private class Test_ConsoleFamigliaSconti {

	@testSetup
	static void csCreator(){
		Id pricebookId = Test.getStandardPricebookId();
		PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c();
		cs.StandardPricebookID__c=pricebookId;
		insert cs;

		//Rchinnici:14/02/2022, cambio ruolo
		TestMethod_Data.setCurrUserToProfile('STC-BO');
		//
	}
	
	static testmethod void testConsoleSconti() {
		
		//Generare i dati
		//Richiamare classi e metodi
		
		// Richiamo la classe senza la presenza di dati
		ConsoleFamigliaSconti_Controller cfs = new ConsoleFamigliaSconti_Controller();
				
		//Creazione Utenti MKO
		Id adminProfileId = UserInfo.getProfileId();
		Id currUserId = UserInfo.getUserId();
		
		//Creazione utente per consentire la creazione dei ruoli
		User usNoRole		= TestMethod_Data.createUser();
		usNoRole.ProfileId 	= adminProfileId;
		
		//Definizione ruoli
		List<UserRole> listUR = new List<UserRole>();
		for(integer i=0;i<15;i++)
			listUR.add(new UserRole(Name=(i<5?'role':Cost.COO_STARTS_WITH)+i));
		
		List<User> listUs = new List<User>();

		system.runAs(usNoRole){
			
			//Creazione ruoli
			insert listUR;
			
			//Creazione gerarchia ruoli
			for(integer i=0;i<8;i++)
				if(i>0)
					listUR.get(i).ParentRoleId=listUR.get(i-1).id;
			
			update listUR;
			
			//Creazione utenti col ruolo, che saranno gli approvatori
			User us1;
			integer index=0;
			for(UserRole ur: listUR){
				
				us1 			= TestMethod_Data.createUser();
				us1.ProfileId 	= adminProfileId;
				us1.UserRoleId	= ur.Id;
				us1.Z_Tipo_Auto__c = Cost.TIPO_AUTO_SCHEDA_CARB;
									
				listUs.add(us1);
				
				index++;
			}
			insert listUs;
		}
		
		// Costruisco i dati della struttura 
		//Creazione Prodotti
		List<Product2> listProd1 = new List<Product2>();
		List<Product2> listProd2 = new List<Product2>();
		List<Product2> listProd3 = new List<Product2>();
		List<Product2> listProd4 = new List<Product2>();
		List<Product2> listProd5 = new List<Product2>();
		
		TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);
		
		list <String> lfsco = new list<String>();  
		
		system.debug('BOBH2O lista Utenti: ' + listUs );
		
		integer iUs = listUs.Size();
		integer idxUs= 0;
		integer idx= 0;
		for ( Product2 prd :listProd1 ) {
			idx++;
			String fsdescr='';
			String codFsco = '';
			
			for (integer i=0;i<3;i++) {
				codFsco = 'CIV'+ idx + i;
				
				fsdescr += ( string.isBlank(fsdescr) ?  '' : ';') + codFsco + '-CIVILE'+ idx + i;
				
				lfsco.Add(codFsco);
			}
			prd.Z_FSDescr__c = fsdescr;
			
			system.debug('BOBH2O Indice Utente: ' + iUs );
			system.debug('BOBH2O Indice Prodotto: ' + idx );
			
			idxUs = math.mod(idx, iUs);
			
			prd.Z_MKO_Dedicato__c = listUs[idxUs].Id;
		} 
		
		database.update(listProd1);
		
		// Richiamo la classe senza la presenza di dati
		cfs = new ConsoleFamigliaSconti_Controller();
				
		cfs.abFsSco.Z_Abilita_Sconto_1__c = true;
		cfs.abFsSco.Z_Abilita_Sconto_2__c = true;
		cfs.abFsSco.Z_Abilita_Sconto_3__c = false;
		cfs.abFsSco.Z_Abilita_Sconto_4__c = true;
		cfs.abFsSco.Z_Abilita_Sconto_AM25__c = true;
		
		for (ConsoleFamigliaSconti_Controller.famSconto fms :cfs.listMfa) {
			for( Z_AbilitaFS__c fms1 :fms.lfsco ) {
				fms1.Z_Abilitata__c = true;
			}
		}
		
		// Copertura salvaaggio
		cfs.salva();
		
		
		// Richiamo la classe con la presenza di dati salvati
		cfs = new ConsoleFamigliaSconti_Controller();
		
		// elimino le fam. di sconto di una macrofamiglia per testare obsoleta
		listprod1[0].Z_FSDescr__c='';
		database.update(listProd1);
		cfs = new ConsoleFamigliaSconti_Controller();
		
		// Copertura pulsante indietro 
		cfs.indietro();
	
		//
		// Testo creazione degli sconti
		//
		//Creazione Utente titolare del cliente
		User us = TestMethod_Data.createUser();
        us.ProfileId = UserInfo.getProfileId();
        
        us.Z_Cod_FTC_RM__c = '301';
        insert us;	
		//Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;
        
        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;
        
        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
             
        //Creazione cliente Richiedente 
        Account accRic =TestMethod_Data.createAccount();
        accRic.OwnerId = us.Id;
        accRic.Z_IDCliente__c = '2323-001';
        accRic.Z_Sede_Principale__c = true;
        accRic.KYC_FatturatoPotenziale__c=1;
        insert accRic;

		//Creazione custom setting campagne per la privacy dei contatti
        TestMethod_Data.createCampaignCustomSetting();

		//Creazione contatto
		Contact cont    = TestMethod_Data.creaContact();
        cont.AccountId  = accRic.Id;
        cont.Z_MacroCat__c = accRic.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        insert cont;
		
		//Creazione cliente da cui copiare le anagrafiche sconti  
        Account accSc =TestMethod_Data.createAccount();
        accSc.OwnerId = us.Id;
        accSc.Z_IDCliente__c = '3333-001';
        accSc.Z_Sede_Principale__c = true;
        accSc.KYC_FatturatoPotenziale__c=1;
        insert accSc;

		//Creazione contatto
		Contact contSc    = TestMethod_Data.creaContact();
        contSc.AccountId  = accSc.Id;
        contSc.LastName   = contSc.LastName + '_1'; 
        contSc.Z_MacroCat__c = accSc.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        insert contSc;
		
		
		//Creazione codice oggetto per codice cliente bic eSic
		List<Z_Codice_Oggetto__c> listCodOgg = new List<Z_Codice_Oggetto__c>();
	    listCodOgg.add(TestMethod_data.createCodiceOggetto(CodiceClienteBicEsic.codOggName, 0));
	    insert listCodOgg;
	    
		Z_Codice_Cliente_Bic_Esic__c cBeRic = TestMethod_Data.createCodiceClienteBicEsic(accRic);
		insert cBeRic;
		
		// Recupero il parametro del cliente
		test.setCurrentPageReference(new pagereference ('/apex/ScontiGG_Crea'));
		apexpages.currentPage().getParameters().put('idAccount',accRic.id);
		
		// Richiamo la classe per la creazione degli sconti per il cliente
		// Richiedente 
		ScontiGGCrea_Controller csgg = new ScontiGGCrea_Controller();
		Test.startTest();
		// Imposto il cliente richiedent non sede principale
		accRic.Z_Sede_Principale__c=false;
		update accRic;



		//Creazione cliente sede Prncipale del cliente Richiedente 
        Account accRicPri =TestMethod_Data.createAccount();
        accRicPri.OwnerId = us.Id;
        accRicPri.Z_IDCliente__c = '2323-003';
        accRicPri.Z_Sede_Principale__c = true;
        accRicPri.KYC_FatturatoPotenziale__c=1;
        insert accRicPri;

		//Creazione contatto
		Contact contRicPri    = TestMethod_Data.creaContact();
        contRicPri.AccountId  = accRicPri.Id;
        contRicPri.LastName   = contRicPri.LastName + '_2'; 
        contRicPri.Z_MacroCat__c = accRicPri.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        insert contRicPri;
		
		Z_Codice_Cliente_Bic_Esic__c cBeRicPri = TestMethod_Data.createCodiceClienteBicEsic(accRicPri);
		insert cBeRicPri;
		
		// Richiamo la classe per la creazione degli sconti per il cliente
		// Richiedente che non è cliente sede principale 
		csgg = new ScontiGGCrea_Controller();
		
		// Recupero il parametro del cliente
		test.setCurrentPageReference(new pagereference ('/apex/ScontiGG_Crea'));
		apexpages.currentPage().getParameters().put('idAccount',accRic.id);
		
		//ScontiGGCrea_Controller csgg = new ScontiGGCrea_Controller();
		
		//Mock_WebService_CondizioniCliente mwscc = new Mock_WebService_CondizioniCliente();
		//test.setMock(WebServiceMock.class, mwscc);
		
		//mwscc.CodEsic  =  integer.Valueof(cBeRic.Z_Codice_Cliente_Esic__c.split('-')[0]);
		//mwscc.DestEsic =  integer.Valueof(cBeRic.Z_Codice_Cliente_Esic__c.split('-')[1]);
		//mwscc.listFamsco = lfsco;
		
		csgg = new ScontiGGCrea_Controller();
		
		//
		csgg.RichSco.Z_CodCli_Esic__c = cBeRic.Z_Codice_Cliente_Esic__c;
		
		//Esecuzione chiamata fittizia web service
		ScontiGGCrea_Controller.isTest = true;
		ScontiGGCrea_Controller.testCodEsic  =  integer.Valueof(cBeRic.Z_Codice_Cliente_Esic__c.split('-')[0]);
		ScontiGGCrea_Controller.testDestEsic =  integer.Valueof(cBeRic.Z_Codice_Cliente_Esic__c.split('-')[1]);
		ScontiGGCrea_Controller.testlistFamsco = lfsco;
		csgg.loadMfa();
		
		//Copertura metodo Salva
		csgg.salva();
		
		//Copertura metodo Annulla
		csgg.annulla();
		
		// Copertura Richiesta approvazione Cliente
		RecordType recType_AnagWEA = TestMethod_Data.getRecType_AnagWEA();
        accric.RecordTypeId = recType_AnagWEA.Id;
		
		//Provo a richiamare la richiesta di approvazione non specifica sugli sconti
        Approvazione_Cliente.ApproveAcc(accric.Id);        

		//Imposto il tipo variazione a "Variazione Sconti"
		accric.Z_Tipo_Variazione_in_WEA__c = 'Variazione Sconti';
		update accric;
		
		//Provo a richiamare la richiesta di approvazione specifica sugli sconti
        Approvazione_Cliente.ApproveAcc(accric.Id);
		
		test.stopTest();
	}
	

}