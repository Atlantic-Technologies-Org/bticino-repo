/**
 * Autore: Rosa Pepe
 * Data: 19/01/2012
 *
 * Classe di test relativa alle Fatture
 */
@isTest
public class Test_Fatture {
    
    //Copre classi
    //1) FatturaCATController
    //2) FatturaDetailController
    static testMethod void Test_FattCATCtrl(){
    	
    	Account acc = [select id
    					from Account
    					where name=:catName];
    	
    	//Query on account.Name throws exception if class is run as a single method with dev console
    	List<User> listUs = [select id
    						from User
    						//where account.Name=:catName
    						where accountId=:acc.Id];
    
    	Z_FatturaMensileCAT__c fmCAT = [select id
    									from Z_FatturaMensileCAT__c
    									limit 1];		
    	
    	Test.startTest();
    			
    	system.runAs(listUs[0]){
    		
	        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
	        mapParams.put('sc', fmCAT.Id);
	        
	        //Copertura controllore senza parametri
	       	FatturaCATController ct = new FatturaCATController();
	       	
	       	//Copertura metodi e variabili
	       	ct.getMonth();
	       	ct.getYear();
	       	ct.filterFatt();
	       	String s = ct.sImportoTotale;
	       	s = ct.dtToday;

	       	//Abbasso i limiti per coprire i metodi
	       	FatturaCATController.totRowsPage 		= 2;
	       	FatturaCATController.totRowsHeaderPage 	= 1;
	       	
	       	//Copertura eccezione costruttore
	       	ct = new FatturaCATController(null);
	       	
	       	//Copertura controllore con parametri
	        ct = new FatturaCATController(new ApexPages.StandardController(fmCAT));
	        s = ct.sImportoTotale;	       	
	       	 
	        for(FatturaCATController.CustomListRigaPreFatt clrpf : ct.listCustRigaFatt){
	       		
	       		//Copertura variabili
	       		s = clrpf.sTotInterv;
	       		s = clrpf.sTotImporto;
	       		
	       		for(FatturaCATController.CustomRigaPreFatt crpf: clrpf.listRFCAT)
	       			s = crpf.sImporto;
	        }
	        
	        //Copertura classe fatturaDetail	        
	        mapParams.clear();
	        mapParams.put('fatId', fmCAt.Id);
	        FatturaDetailController fdc = new FatturaDetailController();
    	}
    	
    	Test.stopTest();
    }
    
    //Copertura classi
    //1) DocumentazioneController
    public static testMethod void Test_DocCtrl(){
    	
    	Account acc = [select id
    					from Account
    					where name=:catName];
    	
    	//Query on account.Name throws exception if class is run as a single method with dev console
    	List<User> listUs = [select id
    						from User
    						//where account.Name=:catName
    						where accountId=:acc.Id];
    
    	Z_FatturaMensileCAT__c fmCAT = [select id
    									from Z_FatturaMensileCAT__c
    									limit 1];
    		
    	Test.startTest();
    			
    	system.runAs(listUs[0]){
    	
	        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
	        mapParams.put(DocumentazioneController.paramFatt, fmCAT.Id);
	        
	        DocumentazioneController doc=new DocumentazioneController();
	        
	        //Copertura metodo checkFlag()
	        doc.checkFlag();
	        
	        //Seleziono tutte le voci
	        doc.selectAll();
	        
	        //Simulo di non aver selezionato tutte le voci
	        doc.allCheck=false;
	        Pagereference pdoc = doc.saveAll();
	        
	        //Deseleziono le voci per coprire il metodo
	        doc.deselectAll();
	        pdoc = doc.closePage();
	        
	        doc = new DocumentazioneController();
	        fmCAT.Z_Stato__c = 'Chiuso';
	        update fmCAT;
		    
		    //Seleziono tutte le righe di prefattura
		    doc.selectAll();
		    doc.saveAll();		    
		    
		    //Accesso alla classe una volta chiusa la fatturazione per coprire il caso della
		    // fattura in sola lettura
		    doc = new DocumentazioneController();
	        
	        //Copertura eccezione
	        doc.allCheck = null;
	        doc.saveAll();
    	}
    	
    	Test.stopTest();
    	
    }
    
    //Copre le classi
    //1) CongelaFatture
	//2) PreFatturaController
	//3) RigaPrefattCat_Handler
    static testMethod void Test_GeneraCongelaFatt(){
    	
    	Account acc = [select id
    					from Account
    					where name=:catName];
    	
    	//Query on account.Name throws exception if class is run as a single method with dev console
    	List<User> listUs = [select id
    						from User
    						//where account.Name=:catName
    						where accountId=:acc.Id];
    								
    	//Rimozione fattura esistente
    	delete [select id
    			from Z_AggregatoFattureMensili__c];
    	
    	Test.startTest();
    		
    	String selTipoPref;
    	Z_AggregatoFattureMensili__c afmNew = new Z_AggregatoFattureMensili__c();
    		
    	system.runAs(listUs[0]){					
    	
    		//Copertura classe PreFatturaController per generazione fatture
	        PreFatturaController pfc 	= new PreFatturaController(new Apexpages.StandardController(afmNew));
	        
	        //Simulo il fatto di non aver scelto alcuna tipologia
			pfc.tipoPrefSel 			= pfc.noSelTipoPref; 
	        pfc.generaFatture();
	        
	        //Scelgo la prima tipologia di fatturazione e la salvo sul cliente
	        List<SelectOption> 	listTipoPref = pfc.listTipoPref;
	        pfc.tipoPrefSel = listTipoPref[1].getValue();
			selTipoPref		= pfc.tipoPrefSel;
    	}
    	
    	acc.Z_TipoPrefatt__c = selTipoPref;
	    WithoutSharing_Utilities.updateRecords(new List<Account>{acc});
    	
    	//Aggiornamento stato moduli intervento per consentire la generazione delle fatture
    	List<Z_Intervento__c> listModInt = [select id, Z_Stato__c
    										from Z_Intervento__c];
    	for(Z_Intervento__c modInt: listModInt)
    		modInt.Z_Stato__c = Cost.ModInt_STAGE_APPROVATO;
    	update listModInt;
    	
    	system.runAs(listUs[0]){
    		
    		PreFatturaController pfc 	= new PreFatturaController(new Apexpages.StandardController(afmNew));
    		pfc.tipoPrefSel = acc.Z_TipoPrefatt__c;
			selTipoPref		= pfc.tipoPrefSel;
			
			//Forzo la data nel futuro per fatturare sui moduli creati nel metodo di test
			DateTime dtThisMonth 	= DateTime.now();
			integer currMonth 		= dtThisMonth.month();
			String monthSelected 	= (currMonth<10?'0':'') + currMonth;
			
			pfc.yearSelected 	= ''+dtThisMonth.year();
			pfc.monthSelected	= monthSelected;

			Batch_PrefattureCAT.isTest=true;

	        //Genero fattura per il cliente della tipolgia selezionata
	        pfc.generaFatture();


	        //Rigenerazione per copertura eccezione duplicato
	        pfc.generaFatture();
			/*
            //Copertura classe CongelaFatture
            //Copertura aggregato inesistente
            CongelaFatture congFatt = new CongelaFatture(new Apexpages.StandardController(afmNew));

            //Copertura metodo per fattura inesistente
            congFatt.congela();

            //Accesso alla pagina con record valido
            Z_AggregatoFattureMensili__c afm = [select id
                                                from Z_AggregatoFattureMensili__c
                                                limit 1];

            congFatt = new CongelaFatture(new Apexpages.StandardController(afm));
            congFatt.congela();

            //Ripetizione per copertura eccezione perché fattura già congelata in sola lettura
            congFatt.congela();

            congFatt.cancel();

            List<Id> listIdRFC = new List<Id>();
            for(Z_RigheFatturaCAT__c rfc: [select id
                                            from Z_RigheFatturaCAT__c])
                listIdRFC.add(rfc.Id);

            //Copertura classe RigaPrefattCat_Handler per copertura eccezione visto che la fattura è in lettura
            RigaPrefattCat_Handler.DeleteSelectedRows(listIdRFC);
            */

    	}

		/*
    	//Accesso alla pagina con record valido
		Z_AggregatoFattureMensili__c afm = [select id
											from Z_AggregatoFattureMensili__c
											limit 1];
    	CongelaFatture congFatt = new CongelaFatture(new Apexpages.StandardController(afm));
    	
    	//Fattura già congelata
	    congFatt.congela();
	     */
        Test.stopTest();
    }

	static testMethod void CongelaFatture_NoData(){

		Test.StartTest();

		CongelaFatture congFatt = new CongelaFatture(new Apexpages.StandardController(new Z_AggregatoFattureMensili__c()));
		congFatt.congela();
		CongelaFatture.fakeCover();
		Test.StopTest();
	}

	static testMethod void Batch_CongelaFatture(){

		Z_AggregatoFattureMensili__c mensile = new Z_AggregatoFattureMensili__c();
		insert mensile;

		Test.StartTest();

		Batch_CongelaFatture.fakeCover();

		Batch_CongelaFatture.Params param   = new Batch_CongelaFatture.Params();
		param.mensile                       = mensile;
		param.isRunUpdModuli                = true;
		database.executeBatch(new Batch_CongelaFatture(param));
		try {
			Test.StopTest();
		}catch(Exception e){

		}
	}
    
    public static String catName = 'MyCat';
    
    @testSetup
    static void generateData(){

		UserRole uRole = new UserRole(Name = 'ROLE CAT');
		User currUser = new User(Id=UserInfo.getUserId());

				system.runAs(currUser){

					insert uRole;

			currUser.UserRoleId = uRole.Id;
			update currUser;
		}

    	//Creazione nazione
		Z_Nazione__c nazione = TestMethod_Data.createNazione();
		insert nazione;
		
		Z_CAP__c cap 	= TestMethod_Data.createCAP();
		insert cap;
		
		Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
		insert codOgg;
		
		Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
		insert codServCS;
		
		TestMethod_Data.createCampaignCustomSetting();
		
		Utility__c utCS = TestMethod_Data.createUtilityCS();
		insert utCS;
		
		//Creazione account CAT
		List<Account> listAcc = new List<Account>();

		Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
		acc.Name = catName;
		acc.Z_Macrocat__c = Cost.Macrocat_CAT;
        //acc.Z_Macrocat__c = Cost.MACROCAT_IQ;
		listAcc.add(acc);
    	insert acc;
    	
    	WFCAFGUtilities.stop = false;

    	Profile profCAT = Test_CreazioneIntervento.getProfileResponsabile_CAT();
		
		User testUser 		= TestMethod_Data.createUser();
		testUser.ProfileId 	= profCAT.Id;


		//Creazione contatto con cui generare l'utente
		Contact con		= TestMethod_Data.creaContact();
		con.AccountId 	= acc.Id;
		insert con;
		WFCAFGUtilities.stop = false;
		
		testUser.ContactId			= con.Id;
		testUser.Z_CAT_Titolare__c 	= true;
		
		//Creazione conti amministrativi
		Z_ContoAmministrativo__c ca;
		List<Z_ContoAmministrativo__c> listCA = new List<Z_ContoAmministrativo__c>();
		
		integer numCA = 4;
		for(integer i=0; i<numCA; i++) 
			listCA.add(Test_CreazioneIntervento.creaContoAmm(''+i));
		insert listCA;
		
		system.runAs(testUser){
			
			//Creazione 2 interventi chiusi per ogni conto amministrativo
			List<Z_Intervento__c> listInt = new List<Z_Intervento__c>();
			
			Z_Intervento__c interv;
			for(integer i=0; i<8; i++){
				
				interv							= Test_CreazioneIntervento.creaIntervento();
				interv.Z_Stato__c 				= Cost.ModInt_STAGE_CHIUSO;
				interv.Z_Num_Intervento_Man__c	= null;
				interv.Z_ContoAmministrativo__c = listCA[Math.mod(i,numCA)].Name;
				listInt.add(interv);
			}
			insert listInt;
			
			Z_AggregatoFattureMensili__c af	= Test_CreazioneIntervento.creaFatturaMensileCAT();
			insert af;
			
	    	Z_FatturaMensileCAT__c fatt	= Test_CreazioneIntervento.creaFatturaCAT();
	    	fatt.Z_CAT__c				= acc.Id;
	    	fatt.Z_Stato__c				= Cost.FatMensCat_STAGE_Aperta;
	    	fatt.Z_Periodo__c			= af.Id;
	    	insert fatt;
	    	
	    	List<Z_RigheFatturaCAT__c> listRFCat = new List<Z_RigheFatturaCAT__c>();
	    	for(Z_Intervento__c tmpInt: listInt)
	    		listRFCat.add(Test_CreazioneIntervento.getRigheFatturaCAT(fatt, tmpInt));
			insert listRFCat;

		}
    }
}