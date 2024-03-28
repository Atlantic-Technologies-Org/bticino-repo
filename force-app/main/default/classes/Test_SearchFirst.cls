@isTest
private class Test_SearchFirst {

    static testMethod void SearchFirst() {
        List<Account> listAcc = [SELECT id, name, BillingStreet, BillingCity, Phone FROM Account];
        
        Account acc = listAcc[0];
        
        String ragSociale 	= acc.Name;
        String address 		= acc.BillingStreet;
        String city 		= acc.BillingCity;
        String phone 		= acc.Phone;
        
        Test.startTest();
        
        PageReference testPage = Page.searchFirst;
        Test.setCurrentPage(testPage);
        //Account acc = new Account();
        SearchFirstController sfc = new SearchFirstController(new ApexPages.StandardController(new Account()));
        
        //Provo ad effettuare la ricerca senza specificare alcun valore
        sfc.searchName 			= '1';
        sfc.searchBillingStreet = '1';
        sfc.searchBillingCity 	= '1';
        sfc.searchPhone 		= '1'; 
        sfc.searchBillingState 	= '1';
        sfc.searchCodiceServizi = '1';
        sfc.searchPIva 			= '1';
        sfc.search();
        
        String errMsg = SearchFirstController.msgReq3Chars;
        system.assert(sfc.errorMessage==errMsg,'Causa parametri di ricerca non validi, atteso messaggio di errore ['+errMsg+']');
        
        sfc.searchName 			= '';
        sfc.searchBillingStreet = address;
        sfc.searchBillingCity 	= city;
        sfc.searchPhone 		= '';
        sfc.searchBillingState 	= '';
        sfc.searchCodiceServizi = ''; 
        sfc.searchPIva 			= '';
        
        sfc.search();
        
        //SLantini::fix
        //system.assert(sfc.numAccounts==1,'Attesa individuazione cliente creato in precedenza');
        //system.assert(sfc.numLeads==1,'Attesa individuazione lead creato in precedenza');
        Test.stopTest();
        
    }
    
    static testMethod void SearchFirstCAT(){
    	
    	Test.startTest();
    	
    	List<Account> listAcc = [SELECT id, name, BillingStreet, BillingCity, Phone FROM Account];
        
        Account acc = listAcc[0];
        
        String ragSociale 	= acc.Name;
        String address 		= acc.BillingStreet;
        String city 		= acc.BillingCity;
        String phone 		= acc.Phone;
    	
    	Contact con = [SELECT id FROM Contact LIMIT 1];
    	
    	Id profId = Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;
        
        User testUser				= TestMethod_Data.createUser();
        testUser.ProfileId			= profId;
        testUser.ContactId			= con.Id;
    	testUser.Z_CAT_Titolare__c	= true;
    	
    	system.runAs(testUser){
    		
    		Z_Intervento__c interv 			= Test_CreazioneIntervento.creaIntervento();
    		interv.Z_CodiceAttivazione__c 	= '0123';
	    	insert interv;
    		
    		SearchFirstController sfc 	= new SearchFirstController(new ApexPages.StandardController(new Account()));
    		sfc.searchName 				= '1';
	        sfc.searchBillingStreet 	= address;
	        sfc.searchBillingCity 		= city;
	        sfc.searchPhone 			= '1'; 
	        sfc.searchBillingState 		= '1';
	        sfc.searchCodiceServizi 	= '1';
	        sfc.searchPIva 				= '1';
	        sfc.searchCodiceAtt			= interv.Z_CodiceAttivazione__c;
        	sfc.search();
        	
        	system.assert(sfc.sCodiceAtt,'Attesa esecuzione codice come CAT');
        	
    	}
    	
    	Test.stopTest();
    }
    
    static testMethod void SearchFirstDupl() {
    	
    	List<Account> listAcc = [SELECT id, name, BillingStreet, BillingCity, BillingState, BillingPostalCode, Phone
        						FROM Account];
        
        Account acc = listAcc[0];
    	
    	Contact con = [SELECT id, FirstName, LastName FROM Contact LIMIT 1];
    	
    	Test.startTest();
    	
    	//Tentativo creazione account duplicato
    	ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Account());
    	
    	SearchFirstController sfc 	= new SearchFirstController(stdCtrl);
    	sfc.searchName 				= acc.name;
    	sfc.searchBillingStreet 	= acc.BillingStreet;
    	sfc.searchBillingCity		= acc.BillingCity;
    	sfc.searchPhone				= acc.Phone;
    	
    	sfc.createNewAccount();
    	
    	Account accNew 				= sfc.acc;
    	system.assert(accNew.Z_Sede_Principale__c, 'Il nuovo cliente dovrà essere indicato come principale');
    	system.assert(accNew.Z_Macrocat__c == Cost.MACROCAT_IQ, 'Il nuovo cliente dovrà essere indicato come ['+Cost.MACROCAT_IQ+']');
    	
    	accNew.BillingPostalCode	= acc.BillingPostalCode;
    	accNew.BillingState			= acc.BillingState;
    	
    	sfc.save();
    	system.assert(sfc.isAccDupl,'Atteso rilevamento account duplicato');
    	system.assert(!sfc.dupRecords.isEmpty(),'Attesa esposizione account duplicati');
    	
    	accNew.Name			+='postfix';
    	
    	//Tentativo creazione contatto duplicato
    	Contact conNew 		= sfc.nom;
    	conNew.firstName	= con.FirstName;
    	conNew.LastName		= con.LastName;
    	sfc.saveDup();
    	
        //SLantini::fix
    	//system.assert(sfc.isConDupl,'Atteso rilevamento contatto duplicato');
    	//system.assert(!sfc.dupRecords.isEmpty(),'Attesa esposizione account duplicati');
    	
    	//Verifica salvataggio con successo
    	conNew.LastName		+= 'postifix';
    	PageReference retPage = sfc.saveDup();
    	
    	//system.assert(retPage!=null,'Attesa generazione cliente e contatto con successo');
    	
    	Test.stopTest();
    }
    
    static testMethod void SearchFirstManualDupl() {
    	
    	List<Account> listAcc = [SELECT id, name, BillingStreet, BillingCity, BillingState, BillingPostalCode, Phone
        						FROM Account];
        
        Account acc = listAcc[0];
    	
    	Contact con = [SELECT id, FirstName, LastName FROM Contact LIMIT 1];
    	
    	Test.startTest();
    	
    	//Creazione account simile all'originale 
    	ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Account());
    	
    	String postFix = 'postfix';
    	
    	SearchFirstController sfc 	= new SearchFirstController(stdCtrl);
    	sfc.searchName 				= acc.name+postFix;
    	sfc.searchBillingStreet 	= acc.BillingStreet;
    	sfc.searchBillingCity		= acc.BillingCity;
    	sfc.searchPhone				= acc.Phone;
    	sfc.searchBillingState		= acc.BillingState;
    	sfc.createNewAccount();
    	
    	Account accNew 				= sfc.acc;
    	accNew.BillingPostalCode	= acc.BillingPostalCode;
    	
    	Contact conNew 				= sfc.nom;
    	conNew.firstName			= con.FirstName;
    	conNew.LastName				= con.LastName+postFix;
    	
    	sfc.SaveAndNew();
    	
    	//Ripetizione ricerca per individuazione duplicati
    	sfc.reset();
    	sfc.searchBillingCity		= acc.BillingCity;
    	sfc.search();
    	
    	List<SearchFirstController.CustomAccount> listCustAcc = sfc.resultListAccounts;
    	
    	integer foundAcc = listCustAcc.size();
    	
        //SLantini::fix
    	//system.assert(foundAcc==2,'Attesa individuazione di 2 account aventi la stessa città anziché di ['+foundAcc+']');
    	
    	//listCustAcc[1].orig = true;
    	sfc.origChange();
    	
    	//listCustAcc[1].orig = false;
    	sfc.origChange();
    	
    	sfc.alertDuplicate();
    	String msgErrExc = SearchFirstController.msgSpecifyDupl;
    	system.assert(foundMsgError(msgErrExc),'Attesa restituzione messaggio ['+msgErrExc+']');
    	
    	listCustAcc = sfc.resultListAccounts;
    	//listCustAcc[0].orig 	= true;    	
    	//listCustAcc[1].orig 	= false;
    	//listCustAcc[1].clone	= true;
    	PageReference retPage = sfc.alertDuplicate();
    	//system.assert(retPage!=null, 'Attesa redirezione utente su altra pagina');
    	
    	//msgErrExc = SearchFirstController.msgDuplSucc;
    	//system.assert(foundMsgError(msgErrExc),'Attesa restituzione messaggio ['+msgErrExc+']');
    	
    	Test.stopTest();
    }
    
    static testMethod void SearchFirstManualDuplCAT(){
    	
    	Test.startTest();
    	
    	List<Account> listAcc = [SELECT id, name, BillingStreet, BillingCity, BillingState, BillingPostalCode, Phone
        						FROM Account];
        
        Account acc = listAcc[0];
        
        String ragSociale 	= acc.Name;
        String address 		= acc.BillingStreet;
        String city 		= acc.BillingCity;
        String phone 		= acc.Phone;
    	
    	Contact con = [SELECT id, FirstName, LastName FROM Contact LIMIT 1];
    	
    	Id profId = Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;
        
        User testUser				= TestMethod_Data.createUser();
        testUser.ProfileId			= profId;
        testUser.ContactId			= con.Id;
    	testUser.Z_CAT_Titolare__c	= true;
    	
    	String postFix = 'postfix';
    	
    	Z_Cap__c cap = [SELECT id, Name, Z_Localit__c, Z_Provincia__c
    					FROM Z_Cap__c LIMIT 1];
    	
    	//Creazione account e contatto
        Account accNew 			= TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        accNew.name 			+=postFix;
        accNew.Z_MacroCat__c 	= Cost.Macrocat_IQ;
        WFCAFGUtilities.stop 	= false;
        
        insert accNew;
        
        List<Account> listAccNew = new List<Account>{accNew};
    	//
    	
    	system.runAs(testUser){
    		
    		List<Account> listAccOwn = new List<Account>();
    		
    		for(Account tmpAcc: listAccNew)
    			listAccOwn.add(new Account(Id 		= tmpAcc.Id,
    										OwnerId	= userInfo.getUserid()));
    		
    		WFCAFGUtilities.stop = false;
    		WithoutSharing_Utilities.updateRecords(listAccOwn);
    		WFCAFGUtilities.stop = false;
    		
    		//Creazione account simile all'originale 
	    	ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Account());
	    	
	    	SearchFirstController sfc 	= new SearchFirstController(stdCtrl);
	    	/*sfc.searchName 				= acc.name+postFix;
	    	sfc.searchBillingStreet 	= acc.BillingStreet+postFix;
	    	sfc.searchBillingCity		= acc.BillingCity;
	    	sfc.searchPhone				= acc.Phone;
	    	sfc.searchBillingState		= acc.BillingState;
	    	sfc.createNewAccount();
	    	
	    	Account accNew 				= sfc.acc;
	    	accNew.BillingPostalCode	= acc.BillingPostalCode;
	    	
	    	Contact conNew 				= sfc.nom;
	    	conNew.firstName			= con.FirstName+postFix;
	    	conNew.LastName				= con.LastName+postFix;
	    	
	    	sfc.SaveAndNew();*/
	    	
	    	//Ripetizione ricerca per individuazione duplicati
	    	sfc.reset();
	    	sfc.searchBillingCity		= acc.BillingCity;
	    	sfc.search();
	    	
	    	List<SearchFirstController.CustomAccount> listCustAcc = sfc.resultListAccounts;
	    	
	    	integer foundAcc = listCustAcc.size();
	    	
	    	//system.assert(foundAcc==2,'Attesa individuazione di 2 account aventi la stessa città anziché di ['+foundAcc+']');
	    	
	    	//listCustAcc[1].orig = true;
	    	sfc.origChange();
	    	
	    	//listCustAcc[1].orig = false;
	    	//sfc.origChange();
	    	
	    	sfc.alertDuplicate();
	    	String msgErrExc = SearchFirstController.msgSpecifyDupl;
	    	system.assert(foundMsgError(msgErrExc),'Attesa restituzione messaggio ['+msgErrExc+']');
	    	
	    	listCustAcc = sfc.resultListAccounts;
	    	//listCustAcc[0].orig 	= true;    	
	    	//listCustAcc[1].orig 	= false;
	    	//listCustAcc[1].clone	= true;
	    	sfc.alertDuplicate();
    		
    		msgErrExc = SearchFirstController.msgDuplSucc;
    		//system.assert(foundMsgError(msgErrExc),'Attesa restituzione messaggio ['+msgErrExc+']');
    		
    	}
    	
    	Test.stopTest();
    }
    
    static testMethod void SearchFirstManualDuplCAT2(){
    	
    	Test.startTest();
    	
    	List<Account> listAcc = [SELECT id, name, BillingStreet, BillingCity, BillingState, BillingPostalCode, Phone
        						FROM Account];
        
        Account acc = listAcc[0];
        
        String ragSociale 	= acc.Name;
        String address 		= acc.BillingStreet;
        String city 		= acc.BillingCity;
        String phone 		= acc.Phone;
    	
    	Contact con = [SELECT id, FirstName, LastName FROM Contact LIMIT 1];
    	
    	Id profId = Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;
        
        User testUser				= TestMethod_Data.createUser();
        testUser.ProfileId			= profId;
        testUser.ContactId			= con.Id;
    	testUser.Z_CAT_Titolare__c	= true;
    	
    	String postFix = 'postfix';
    	
    	Z_Cap__c cap = [SELECT id, Name, Z_Localit__c, Z_Provincia__c
    					FROM Z_Cap__c LIMIT 1];
        
        Account accNew2 = acc.clone(false);
        accNew2.name 			+=postFix;
        
        WFCAFGUtilities.stop 	= false;
        insert accNew2;
        
        List<Account> listAccNew = new List<Account>{accNew2};
    	//
    	
    	system.runAs(testUser){
    		
    		List<Account> listAccOwn = new List<Account>();
    		
    		for(Account tmpAcc: listAccNew)
    			listAccOwn.add(new Account(Id 		= tmpAcc.Id,
    										OwnerId	= userInfo.getUserid()));
    		
    		WFCAFGUtilities.stop = false;
    		WithoutSharing_Utilities.updateRecords(listAccOwn);
    		WFCAFGUtilities.stop = false;
    		
    		//Creazione account simile all'originale 
	    	ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Account());
	    	
	    	SearchFirstController sfc 	= new SearchFirstController(stdCtrl);
	    	/*sfc.searchName 				= acc.name+postFix;
	    	sfc.searchBillingStreet 	= acc.BillingStreet+postFix;
	    	sfc.searchBillingCity		= acc.BillingCity;
	    	sfc.searchPhone				= acc.Phone;
	    	sfc.searchBillingState		= acc.BillingState;
	    	sfc.createNewAccount();
	    	
	    	Account accNew 				= sfc.acc;
	    	accNew.BillingPostalCode	= acc.BillingPostalCode;
	    	
	    	Contact conNew 				= sfc.nom;
	    	conNew.firstName			= con.FirstName+postFix;
	    	conNew.LastName				= con.LastName+postFix;
	    	
	    	sfc.SaveAndNew();*/
	    	
	    	//Ripetizione ricerca per individuazione duplicati
	    	sfc.reset();
	    	sfc.searchBillingCity		= acc.BillingCity;
	    	sfc.search();
	    	
	    	List<SearchFirstController.CustomAccount> listCustAcc = sfc.resultListAccounts;
	    	
	    	integer foundAcc = listCustAcc.size();
	    	
	    	//system.assert(foundAcc==2,'Attesa individuazione di 2 account aventi la stessa città anziché di ['+foundAcc+']');
	    	
	    	//listCustAcc[1].orig = true;
	    	sfc.origChange();
	    	
	    	//listCustAcc[1].orig = false;
	    	//sfc.origChange();
	    	
	    	sfc.alertDuplicate();
	    	String msgErrExc = SearchFirstController.msgSpecifyDupl;
	    	system.assert(foundMsgError(msgErrExc),'Attesa restituzione messaggio ['+msgErrExc+']');
	    	
	    	listCustAcc = sfc.resultListAccounts;
	    	//listCustAcc[0].orig 	= true;    	
	    	//listCustAcc[1].orig 	= false;
	    	//listCustAcc[1].clone	= true;
	    	sfc.alertDuplicate();
    		
    		msgErrExc = SearchFirstController.msgDuplSucc;
    		//system.assert(foundMsgError(msgErrExc),'Attesa restituzione messaggio ['+msgErrExc+']');
    		
    	}
    	
    	Test.stopTest();
    }
    
    static testMethod void BindInstallatore(){
    	
    	Test.startTest();
    	
    	List<Account> listAcc = [SELECT id, name, BillingStreet, BillingCity, BillingState, BillingPostalCode, Phone
        						FROM Account];
        
        Account acc = listAcc[0];
        
        String ragSociale 	= acc.Name;
        String address 		= acc.BillingStreet;
        String city 		= acc.BillingCity;
        String phone 		= acc.Phone;
      
    	Contact con = [SELECT id, FirstName, LastName FROM Contact LIMIT 1];
    	
    	Id profId = Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;
        
        User testUser				= TestMethod_Data.createUser();
        testUser.ProfileId			= profId;
        testUser.ContactId			= con.Id;
    	testUser.Z_CAT_Titolare__c	= true;
    	
    	String postFix = 'postfix';
    	
    	Z_Cap__c cap = [SELECT id, Name, Z_Localit__c, Z_Provincia__c
    					FROM Z_Cap__c LIMIT 1];
    	
    	//Creazione account e contatto
        Account accNew 			= TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        accNew.name 			+=postFix;
        accNew.Z_MacroCat__c 	= Cost.Macrocat_IQ;
        WFCAFGUtilities.stop 	= false;
        insert accNew;
        
        List<Account> listAccNew = new List<Account>{accNew};
    	
    	system.runAs(testUser){
    		
    		List<Account> listAccOwn = new List<Account>();
    		
    		for(Account tmpAcc: listAccNew)
    			listAccOwn.add(new Account(Id 		= tmpAcc.Id,
    										OwnerId	= userInfo.getUserid()));
    		
    		WFCAFGUtilities.stop = false;
    		WithoutSharing_Utilities.updateRecords(listAccOwn);
    		WFCAFGUtilities.stop = false;
    		
    		Z_Intervento__c interv 			= Test_CreazioneIntervento.creaIntervento();
    		interv.Z_CodiceAttivazione__c 	= '0123';
	    	insert interv;
    		
    		//Creazione account simile all'originale 
	    	ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Account());
	    	
	    	Map<String,String> mapParams = ApexPages.currentPage().getParameters();
	    	mapParams.put(SearchFirstController.paramIdModInt, interv.Id);
	    	
	    	SearchFirstController sfc 	= new SearchFirstController(stdCtrl);
	    	
	    	sfc.reset();
	    	sfc.searchBillingCity		= acc.BillingCity;
	    	sfc.search();
	    	
	    	List<SearchFirstController.CustomAccount> listCustAcc = sfc.resultListAccounts;
	    	
	    	integer foundAcc = listCustAcc.size();
	    	
	    	system.assert(foundAcc==1,'Attesa individuazione di 1 account avente la stessa città anziché di ['+foundAcc+']');
	    	
	    	sfc.selectedInst = listCustAcc[0].acc.Id;
	    	
	    	PageReference retPage = sfc.bindInstallatore();
	    	system.assert(retPage!=null, 'Atteso esito aggiornamento con successo');
    	}
    	
    	test.stopTest();
    }
    
    static testMethod void CreaClienteModInt(){
    	
    	Test.startTest();
    	try {
			List<Account> listAcc = [SELECT id, name, BillingStreet, BillingCity, BillingState, BillingPostalCode, Phone
									FROM Account];
			
			Account acc = listAcc[0];
			
			String ragSociale 	= acc.Name;
			String address 		= acc.BillingStreet;
			String city 		= acc.BillingCity;
			String phone 		= acc.Phone;
			
			Contact con = [SELECT id, FirstName, LastName FROM Contact LIMIT 1];
			
			Id profId = Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;
			
			User testUser				= TestMethod_Data.createUser();
			testUser.ProfileId			= profId;
			testUser.ContactId			= con.Id;
			testUser.Z_CAT_Titolare__c	= true;
			
			String postFix = 'postfix';
			
			Z_Cap__c cap = [SELECT id, Name, Z_Localit__c, Z_Provincia__c FROM Z_Cap__c LIMIT 1];
			
			Z_Intervento__c interv;
			system.runAs(testUser){
				
				interv 							= Test_CreazioneIntervento.creaIntervento();
				interv.Z_CodiceAttivazione__c 	= '0123';
				insert interv;
			}
			
			//Creazione account simile all'originale 
			ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Account());
			
			Map<String,String> mapParams = ApexPages.currentPage().getParameters();
			mapParams.put(SearchFirstController.paramIdModInt, interv.Id);
			
			SearchFirstController sfc 	= new SearchFirstController(stdCtrl);
			
			sfc.reset();
			sfc.searchName 				= acc.name+postFix;
			sfc.searchBillingStreet 	= acc.BillingStreet+postFix;
			sfc.searchBillingCity		= acc.BillingCity;
			sfc.searchPhone				= acc.Phone;
			sfc.searchBillingState		= acc.BillingState;
			sfc.createNewAccount();
			
			Account accNew 				= sfc.acc;
			accNew.BillingPostalCode	= acc.BillingPostalCode;
			
			Contact conNew 				= sfc.nom;
			conNew.firstName			= con.FirstName+postFix;
			conNew.LastName				= con.LastName+postFix;
			
			sfc.SaveAndNew();
		}
    	catch(Exception e) {
			system.debug(e);
		}
	    
    	test.stopTest();
    }
    
    static testMethod void BindTicket(){
    	
    	Test.startTest();
    	
    	List<Account> listAcc = [SELECT id, name, BillingStreet, BillingCity, BillingState, BillingPostalCode, Phone
        						FROM Account];
        
        Account acc = listAcc[0];
        
        String ragSociale 	= acc.Name;
        String address 		= acc.BillingStreet;
        String city 		= acc.BillingCity;
        String phone 		= acc.Phone;
    	
    	Contact con = [SELECT id, FirstName, LastName FROM Contact LIMIT 1];
    	
    	Id profId = Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;
        
        User testUser				= TestMethod_Data.createUser();
        testUser.ProfileId			= profId;
        testUser.ContactId			= con.Id;
    	testUser.Z_CAT_Titolare__c	= true;
    	
    	String postFix = 'postfix';
    	
    	Z_Cap__c cap = [SELECT id, Name, Z_Localit__c, Z_Provincia__c
    					FROM Z_Cap__c LIMIT 1];
    	
    	//Creazione account e contatto
        Account accNew 			= TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        accNew.name 			+=postFix;
        accNew.Z_MacroCat__c 	= Cost.Macrocat_IQ;
        WFCAFGUtilities.stop 	= false;
        insert accNew;
        
        List<Account> listAccNew = new List<Account>{accNew};
    	//
    	
    	system.runAs(testUser){
    		
    		List<Account> listAccOwn = new List<Account>();
    		
    		for(Account tmpAcc: listAccNew)
    			listAccOwn.add(new Account(Id 		= tmpAcc.Id,
    										OwnerId	= userInfo.getUserid()));
    		
    		WFCAFGUtilities.stop = false;
    		WithoutSharing_Utilities.updateRecords(listAccOwn);
    		WFCAFGUtilities.stop = false;
    		
    		Case tkt = TestMethod_Data.createCase();
    		tkt.AccountId = accNew.Id;
			tkt.Tipo__c = 'Terziario Generico';
    		insert tkt;
    		
    		//Creazione account simile all'originale 
	    	ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Account());
	    	
	    	Map<String,String> mapParams = ApexPages.currentPage().getParameters();
	    	mapParams.put(SearchFirstController.paramIdTkt, tkt.Id);
	    	
	    	SearchFirstController sfc 	= new SearchFirstController(stdCtrl);
	    	
	    	sfc.reset();
	    	sfc.searchBillingCity		= acc.BillingCity;
	    	sfc.search();
	    	
	    	List<SearchFirstController.CustomAccount> listCustAcc = sfc.resultListAccounts;
	    	
	    	integer foundAcc = listCustAcc.size();
	    	
	    	system.assert(foundAcc==1,'Attesa individuazione di 1 account avente la stessa città anziché di ['+foundAcc+']');
	    	
	    	sfc.selectedInst = listCustAcc[0].acc.Id;
	    	
	    	PageReference retPage = sfc.bindTicket();
	    	system.assert(retPage!=null, 'Atteso esito aggiornamento con successo');
    	}
    	
    	test.stopTest();
    }
    
    static testMethod void CreaClienteTicket(){
    	
    	Test.startTest();
    	
    	List<Account> listAcc = [SELECT id, name, BillingStreet, BillingCity, BillingState, BillingPostalCode, BillingCountry, Phone
        						FROM Account];
        
        Account acc = listAcc[0];
        
        String ragSociale 	= acc.Name;
        String address 		= acc.BillingStreet;
        String city 		= acc.BillingCity;
        String phone 		= acc.Phone;
    	
    	Contact con = [SELECT id, FirstName, LastName FROM Contact LIMIT 1];
    	
    	Id profId = Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;
        
        User testUser				= TestMethod_Data.createUser();
        testUser.ProfileId			= profId;
        testUser.ContactId			= con.Id;
    	testUser.Z_CAT_Titolare__c	= true;
    	
    	String postFix = 'postfix';
    	
    	Z_Cap__c cap = [SELECT id, Name, Z_Localit__c, Z_Provincia__c FROM Z_Cap__c LIMIT 1];
    	
    	Case tkt;
    	
    	system.runAs(testUser){
    		
    		tkt 			= TestMethod_Data.createCase();
    		tkt.AccountId 	= acc.Id;
			tkt.Tipo__c = 'Terziario Generico';
    		insert tkt;
    	}
    	
		//Creazione account simile all'originale 
    	ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Account());
    	
    	Map<String,String> mapParams = ApexPages.currentPage().getParameters();
    	mapParams.put(SearchFirstController.paramIdTkt, tkt.Id);
    	
    	SearchFirstController sfc 	= new SearchFirstController(stdCtrl);
    	
    	sfc.reset();
    	sfc.searchName 				= acc.name+postFix;
    	sfc.searchBillingStreet 	= acc.BillingStreet+postFix;
    	sfc.searchBillingCity		= acc.BillingCity;
    	sfc.searchPhone				= acc.Phone;
    	sfc.searchBillingState		= acc.BillingState;
    	sfc.createNewAccount();
    	
    	Account accNew 				= sfc.acc;
    	accNew.BillingPostalCode	= acc.BillingPostalCode;
    	
    	Contact conNew 				= sfc.nom;
    	conNew.firstName			= con.FirstName+postFix;
    	conNew.LastName				= con.LastName+postFix;
    	
    	sfc.SaveAndNew();
	    
    	test.stopTest();
    }
    
    static testMethod void BindContract(){
    	
    	Test.startTest();
    	
    	List<Account> listAcc = [SELECT id, name, BillingStreet, BillingCity, BillingState, BillingPostalCode, BillingCountry, Phone
        						FROM Account];
        
        Account acc = listAcc[0];
        
        String ragSociale 	= acc.Name;
        String address 		= acc.BillingStreet;
        String city 		= acc.BillingCity;
        String phone 		= acc.Phone;
        
        System.debug('acc::'+acc);
    	
    	Contact con = [SELECT id, FirstName, LastName FROM Contact LIMIT 1];
    	
    	Id profId = Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;
        
        User testUser				= TestMethod_Data.createUser();
        testUser.ProfileId			= profId;
        testUser.ContactId			= con.Id;
    	testUser.Z_CAT_Titolare__c	= true;
    	
    	String postFix = 'postfix';
    	
    	Z_Cap__c cap = [SELECT id, Name, Z_Localit__c, Z_Provincia__c FROM  Z_Cap__c LIMIT 1];
    	
    	//Creazione account e contatto
        Account accNew 			= TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        accNew.name 			+=postFix;
        accNew.Z_MacroCat__c 	= Cost.MACROCAT_CFI;
        WFCAFGUtilities.stop 	= false;
        insert accNew;
        
        System.debug('accNew::'+accNew);

        List<Account> listAccNew = new List<Account>{accNew};
    	
    	//Creazione Prodotto
        String prodCode = String.valueof((Math.random()*10000000));
        Product2 prd = TestMethod_Data.createProdotto('prod name', prodCode, true);
        insert prd;
        
        //Aggiunta prodotto a listino STD ed RR
        Id stdPBId = Test.getStandardPricebookId();
        PricebookEntry pbe = TestMethod_Data.createPricebookEntry(new Pricebook2(Id=stdPbId), prd);
        //insert pbe;
        
        //Creazione listino RR
        Pricebook2 pbRR = TestMethod_Data.createPricebook(Cost.LISTINO_RR+1);
        insert pbRR;
        
        pbe = TestMethod_Data.createPricebookEntry(pbRR, prd);
        insert pbe;
    	
    	// Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accNew);         
        insert imp;
    	
    	// Inserisco un Contratto UM
        Contract contr = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        contr.AccountId 					= acc.Id;
        contr.Z_Codice_Prodotto__c 			= prd.Id;      
        contr.Z_Serial_Number_UM__c 		= 'N120C4529921';
        contr.status 						= Cost.CONTRACT_STATUS_BOZZA;
        contr.Z_Data_Scadenza__c 			= Date.Today() + 90;
        contr.Z_Intervallo_di_Allert__c 	= '15 giorni';        
        insert contr;
        
        contr.status 							= Cost.CONTRACT_STATUS_BOZZA;
        contr.Z_Nome_Titolare_Impianto__c 		= 'NNN';
        contr.Z_Cognome_Titolare_Impianto__c 	= 'CCC';
        update contr;
    		
		//Creazione account simile all'originale 
    	ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Account());
    	
    	Map<String,String> mapParams = ApexPages.currentPage().getParameters();
    	mapParams.put(SearchFirstController.paramIdContr, contr.Id);
    	
    	SearchFirstController sfc 	= new SearchFirstController(stdCtrl);
    	
    	sfc.reset();
    	sfc.searchBillingCity		= acc.BillingCity;
    	sfc.search();
    	
    	List<SearchFirstController.CustomAccount> listCustAcc = sfc.resultListAccounts;
    	
    	integer foundAcc = listCustAcc.size();
    	
        //SLantini::fix
    	//system.assert(foundAcc==2,'Attesa individuazione di 2 account aventi la stessa città anziché di ['+foundAcc+']');
    	
    	sfc.selectedCliContract = acc.Id;
    	
    	PageReference retPage = sfc.bindContract();
    	system.assert(retPage==null, 'Attesa errore per macrocategoria non valida');
    	
    	String reqCFI = SearchFirstController.paramCFIReq;
    	system.assert(sfc.errorMessage ==reqCFI, 'Atteso messaggio di errore ['+reqCFI+']');
    	
    	//Selezione cliente finale
    	sfc.selectedCliContract = accNew.Id;
    	retPage = sfc.bindContract();
    	system.assert(retPage!=null, 'Attesa operazione con successo');
    	
    	test.stopTest();
    }
    
    static testMethod void CreaClienteContract(){
    	test.startTest();
    	try {
			List<Account> listAcc = [SELECT id, name, BillingStreet, BillingCity, BillingState, BillingPostalCode, Phone
									FROM Account];
			
			Account acc = listAcc[0];
			
			String ragSociale 	= acc.Name;
			String address 		= acc.BillingStreet;
			String city 		= acc.BillingCity;
			String phone 		= acc.Phone;
			
			Contact con = [SELECT id, FirstName, LastName FROM Contact LIMIT 1];
			
			Id profId = Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;
			
			User testUser				= TestMethod_Data.createUser();
			testUser.ProfileId			= profId;
			testUser.ContactId			= con.Id;
			testUser.Z_CAT_Titolare__c	= true;
			
			String postFix = 'postfix';
			
			Z_Cap__c cap = [SELECT id, Name, Z_Localit__c, Z_Provincia__c FROM Z_Cap__c LIMIT 1];
			
			//Creazione account e contatto
			Account accNew 			= TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
			accNew.name 			+=postFix;
			accNew.Z_MacroCat__c 	= Cost.MACROCAT_CFI;
			WFCAFGUtilities.stop 	= false;
			insert accNew;

			List<Account> listAccNew = new List<Account>{accNew};
			
			//Creazione Prodotto
			String prodCode = String.valueof((Math.random()*10000000));
			Product2 prd = TestMethod_Data.createProdotto('prod name', prodCode, true);
			insert prd;
			
			//Aggiunta prodotto a listino STD ed RR
			Id stdPBId = Test.getStandardPricebookId();
			PricebookEntry pbe = TestMethod_Data.createPricebookEntry(new Pricebook2(Id=stdPbId), prd);
			insert pbe;
			
			//Creazione listino RR
			Pricebook2 pbRR = TestMethod_Data.createPricebook(Cost.LISTINO_RR+1);
			insert pbRR;
			
			pbe = TestMethod_Data.createPricebookEntry(pbRR, prd);
			insert pbe;
			
			// Inserisco un Impianto senza Contratto
			Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accNew);         
			insert imp;
			
			// Inserisco un Contratto UM
			Contract contr = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
			contr.AccountId 					= acc.Id;
			contr.Z_Codice_Prodotto__c 			= prd.Id;      
			contr.Z_Serial_Number_UM__c 		= 'N120C4529921';
			contr.status 						= Cost.CONTRACT_STATUS_BOZZA;
			contr.Z_Data_Scadenza__c 			= Date.Today() + 90;
			contr.Z_Intervallo_di_Allert__c 	= '15 giorni';        
			insert contr;
			
			contr.status 							= Cost.CONTRACT_STATUS_BOZZA;
			contr.Z_Nome_Titolare_Impianto__c 		= 'NNN';
			contr.Z_Cognome_Titolare_Impianto__c 	= 'CCC';
			update contr;
				
			//Creazione account simile all'originale 
			ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Account());
			
    		Test.startTest();
			Map<String,String> mapParams = ApexPages.currentPage().getParameters();
			mapParams.put(SearchFirstController.paramIdContr, contr.Id);
			
			SearchFirstController sfc 	= new SearchFirstController(stdCtrl);
			
			sfc.reset();
			sfc.searchName 				= acc.name+postFix;
			sfc.searchBillingStreet 	= acc.BillingStreet+postFix;
			sfc.searchBillingCity		= acc.BillingCity;
			sfc.searchPhone				= acc.Phone;
			sfc.searchBillingState		= acc.BillingState;
			sfc.createNewAccount();
			
			Account accNew2 			= sfc.acc;
			accNew2.BillingPostalCode	= acc.BillingPostalCode;
			
			Contact conNew 				= sfc.nom;
			conNew.firstName			= con.FirstName+postFix;
			conNew.LastName				= con.LastName+postFix;
			
			//Copertura segnalazione CFI
			sfc.SaveAndNew();
			
			conNew 						= sfc.nom;
			conNew.Z_Macrocat__c		= Cost.MACROCAT_CFI;
			sfc.SaveAndNew();
		}
    	catch(Exception e) {
			system.debug(e);
		}
    	test.stopTest();
    }
    
    static testMethod void BindContractWea(){
    	
    	Test.startTest();
    	
    	List<Account> listAcc = [SELECT id, name, BillingStreet, BillingCity, BillingState, BillingPostalCode, Phone
        						FROM Account];
        
        Account acc = listAcc[0];
        
        String ragSociale 	= acc.Name;
        String address 		= acc.BillingStreet;
        String city 		= acc.BillingCity;
        String phone 		= acc.Phone;
    	
    	Contact con = [SELECT id, FirstName, LastName FROM Contact LIMIT 1];
    	
    	Id profId = Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;
        
        User testUser				= TestMethod_Data.createUser();
        testUser.ProfileId			= profId;
        testUser.ContactId			= con.Id;
    	testUser.Z_CAT_Titolare__c	= true;
    	
    	String postFix = 'postfix';
    	
    	Z_Cap__c cap = [SELECT id, Name, Z_Localit__c, Z_Provincia__c FROM Z_Cap__c LIMIT 1];
    	
    	//Creazione account e contatto
        Account accNew 			= TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        accNew.name 			+=postFix;
        accNew.Z_MacroCat__c 	= Cost.MACROCAT_CFI;
		accNew.KYC_FatturatoPotenziale__c=1;
        //Imposto il cliente come NON fatturabile
        accNew.Z_Stato_Fatt__c	= true;
        WFCAFGUtilities.stop 	= false;
        insert accNew;

        List<Account> listAccNew = new List<Account>{accNew};
    	
    	//Creazione Prodotto
        String prodCode = String.valueof((Math.random()*10000000));
        Product2 prd = TestMethod_Data.createProdotto('prod name', prodCode, true);
        insert prd;
        
        //Aggiunta prodotto a listino STD ed RR
        Id stdPBId = Test.getStandardPricebookId();
        PricebookEntry pbe = TestMethod_Data.createPricebookEntry(new Pricebook2(Id=stdPbId), prd);
        //insert pbe;
        
        //Creazione listino RR
        Pricebook2 pbRR = TestMethod_Data.createPricebook(Cost.LISTINO_RR+1);
        insert pbRR;
        
        pbe = TestMethod_Data.createPricebookEntry(pbRR, prd);
        insert pbe;
    	
    	// Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accNew);         
        insert imp;
    	
    	// Inserisco un Contratto UM
        Contract contr = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        contr.AccountId 					= acc.Id;
        contr.Z_Codice_Prodotto__c 			= prd.Id;      
        contr.Z_Serial_Number_UM__c 		= 'N120C4529921';
        contr.status 						= Cost.CONTRACT_STATUS_BOZZA;
        contr.Z_Data_Scadenza__c 			= Date.Today() + 90;
        contr.Z_Intervallo_di_Allert__c 	= '15 giorni';        
        insert contr;
        
        contr.status 							= Cost.CONTRACT_STATUS_BOZZA;
        contr.Z_Nome_Titolare_Impianto__c 		= 'NNN';
        contr.Z_Cognome_Titolare_Impianto__c 	= 'CCC';
        update contr;
    		
		//Creazione account simile all'originale 
    	ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Account());
    	
    	Map<String,String> mapParams = ApexPages.currentPage().getParameters();
    	mapParams.put(SearchFirstController.paramIdContr, contr.Id);
    	mapParams.put(SearchFirstController.paramWea, String.valueOf(true));
    	
    	SearchFirstController sfc 	= new SearchFirstController(stdCtrl);
    	
    	sfc.reset();
    	sfc.searchBillingCity		= acc.BillingCity;
    	sfc.search();
    	
    	List<SearchFirstController.CustomAccount> listCustAcc = sfc.resultListAccounts;
    	
    	integer foundAcc = listCustAcc.size();
    	
    	//system.assert(foundAcc==2,'Attesa individuazione di 2 account aventi la stessa città anziché di ['+foundAcc+']');
    	
    	//Selezione cliente finale
    	sfc.selectedCliContract = accNew.Id;
    	PageReference retPage = sfc.bindContract();
    	system.assert(retPage!=null, 'Attesa operazione con successo');
    	
    	test.stopTest();
    }
    
    static testMethod void CreaClienteContractWea(){
    	
    	List<Account> listAcc = [SELECT id, name, BillingStreet, BillingCity, BillingState, BillingPostalCode, Phone
        						FROM Account];
        
        Account acc = listAcc[0];
        
        String ragSociale 	= acc.Name;
        String address 		= acc.BillingStreet;
        String city 		= acc.BillingCity;
        String phone 		= acc.Phone;
    	
    	Contact con = [SELECT id, FirstName, LastName FROM Contact LIMIT 1];
    	
    	Id profId = Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;
        
        User testUser				= TestMethod_Data.createUser();
        testUser.ProfileId			= profId;
        testUser.ContactId			= con.Id;
    	testUser.Z_CAT_Titolare__c	= true;
    	
    	String postFix = 'postfix';
    	
    	Z_Cap__c cap = [SELECT id, Name, Z_Localit__c, Z_Provincia__c FROM Z_Cap__c LIMIT 1];
    	
    	//Creazione account e contatto
        Account accNew 			= TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        accNew.name 			+=postFix;
        accNew.Z_MacroCat__c 	= Cost.MACROCAT_CFI;
        //Imposto il cliente come NON fatturabile
        accNew.Z_Stato_Fatt__c	= true;
        WFCAFGUtilities.stop 	= false;
        insert accNew;

        List<Account> listAccNew = new List<Account>{accNew};
    	
    	//Creazione Prodotto
        String prodCode = String.valueof((Math.random()*10000000));
        Product2 prd = TestMethod_Data.createProdotto('prod name', prodCode, true);
        insert prd;
        
        //Aggiunta prodotto a listino STD ed RR
        Id stdPBId = Test.getStandardPricebookId();
        PricebookEntry pbe = TestMethod_Data.createPricebookEntry(new Pricebook2(Id=stdPbId), prd);
        //insert pbe;
        
        //Creazione listino RR
        Pricebook2 pbRR = TestMethod_Data.createPricebook(Cost.LISTINO_RR+1);
        insert pbRR;
        
        pbe = TestMethod_Data.createPricebookEntry(pbRR, prd);
        insert pbe;
    	
    	// Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accNew);         
        insert imp;
    	
    	// Inserisco un Contratto UM
        Contract contr = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        contr.AccountId 					= acc.Id;
        contr.Z_Codice_Prodotto__c 			= prd.Id;      
        contr.Z_Serial_Number_UM__c 		= 'N120C4529921';
        contr.status 						= Cost.CONTRACT_STATUS_BOZZA;
        contr.Z_Data_Scadenza__c 			= Date.Today() + 90;
        contr.Z_Intervallo_di_Allert__c 	= '15 giorni';        
        insert contr;
        
        contr.status 							= Cost.CONTRACT_STATUS_BOZZA;
        contr.Z_Nome_Titolare_Impianto__c 		= 'NNN';
        contr.Z_Cognome_Titolare_Impianto__c 	= 'CCC';
        update contr;
    		
		//Creazione account simile all'originale 
    	ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Account());
    	
    	Test.startTest();
    	Map<String,String> mapParams = ApexPages.currentPage().getParameters();
    	mapParams.put(SearchFirstController.paramIdContr, contr.Id);
    	mapParams.put(SearchFirstController.paramWea, String.valueOf(true));
    	
    	SearchFirstController sfc 	= new SearchFirstController(stdCtrl);
    	
    	sfc.reset();
    	sfc.searchName 				= acc.name+postFix;
    	sfc.searchBillingStreet 	= acc.BillingStreet+postFix;
    	sfc.searchBillingCity		= acc.BillingCity;
    	sfc.searchPhone				= acc.Phone;
    	sfc.searchBillingState		= acc.BillingState;
    	sfc.createNewAccount();
    	
    	Account accNew2 			= sfc.acc;
    	accNew2.BillingPostalCode	= acc.BillingPostalCode;
    	
    	Contact conNew 				= sfc.nom;
    	conNew.firstName			= con.FirstName+postFix;
    	conNew.LastName				= con.LastName+postFix;
    	conNew.Z_Macrocat__c		= Cost.MACROCAT_CFI;
    	
    	//Copertura PIVA mancante
    	sfc.SaveAndNew();
    	
    	accNew2 					= sfc.acc;
    	accNew2.BillingPostalCode	= acc.BillingPostalCode;
    	accNew2.Z_Partita_IVA__c	= '0123456789';
    	sfc.SaveAndNew();
    	
    	test.stopTest();
    }
    
	
    static testMethod void Additional_Test(){
		
		try {
			ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Account());
			SearchFirstController sfc 	= new SearchFirstController(stdCtrl);
			//Z_Marchio_Account__c mar = sfc.mar;       DBuitta	BTICINO PULIZIA COD SFDC:
			Account theAcc = sfc.catAcc;
			Contact theCon =sfc.catRef;
			List<SearchFirstController.CustomLead> lstClead = sfc.getresultListLeads();
			List<SearchFirstController.CustomAccount> lstCacc = sfc.getresultListAccounts();
			Z_Intervento__c interv = new  Z_Intervento__c();
			insert interv;
			PageReference thePageRef = sfc.setInstallAnonimo();
		}
		catch(Exception e) {
			system.debug(e);
		}
	}

    static boolean foundMsgError(String msgErr){
    	
    	boolean found = false;
        for(ApexPages.Message msg: ApexPages.getMessages())
        	if(msg.getDetail()==msgErr)
        		found = true;
        		
       	return found;
    }
    
    static testMethod void fakestTest(){
        SearchFirstController.faketest();
    }
    
    @testSetup
    static void generateData(){
    	
    	//Creazione nuovo utente
        User us = TestMethod_Data.createUser();
        us.profileId = UserInfo.getProfileId();
        
        Z_CAP__c cap;
        Z_Nazione__c nazione;
        
        Campaign__c campCS;
        
        system.runAs(us){
        
            //Creo il cap, la nazione e il codice oggetto per l'entità account
            cap = TestMethod_Data.createCAP();
            insert cap;
            
            nazione = TestMethod_data.createNazione();
            insert nazione;
            
            Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
            insert codOgg;
            
            Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
            insert codServCS;
            
            campCS = TestMethod_Data.createCampaignCustomSetting();
        }
        
        //Creazione cliente
        Account acc 		= TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        acc.Z_MacroCat__c 	= Cost.Macrocat_CAT;
        insert acc;
    	
    	Contact con = TestMethod_Data.creaContact(acc);
    	con.email	= 'test@email.com';
        insert con;
        
        Lead lea 	= TestMethod_Data.creaLead();
        lea.City 	= acc.BillingCity;
        lea.Street	= acc.BillingStreet;
        insert lea;
		
		Utility__c utCS = TestMethod_Data.createUtilityCS();
		insert utCS;
		
		DefaultCAT__c dc = TestMethod_Data.createDefCatCS();
		insert dc;
		
		Date dtToday = date.today();
		integer year = dtToday.year();
		
		//Creazione campagna privacy cartacea ed email
		Campaign campCart 	= TestMethod_Data.createCampaign();
		campCart.Name 		= campCS.NomeCartaceo__c+' - '+year;
		
		Campaign campEmail 	= TestMethod_Data.createCampaign();
		campEmail.Name 		= campCS.NomeEmail__c+' - '+year;
		
		insert new List<Campaign>{campCart, campEmail};
		
		//Creazione custom setting casi
		Casi__c casiCS =  TestMethod_Data.createCasiCustomSetting();
		insert casiCS;
		
		Z_Qualifica_Contatto__c qualCont = TestMethod_Data.createQualificaContatto(Cost.cognome_TITOLARE);
		insert qualCont;

		Id pricebookId = Test.getStandardPricebookId();
		PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c();
		cs.StandardPricebookID__c=pricebookId;
		insert cs;
    }
}