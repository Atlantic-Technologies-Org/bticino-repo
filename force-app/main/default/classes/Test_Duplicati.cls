@isTest
public class Test_Duplicati {
    
    //08/02/2016:ABorsani:gestione account e contatti duplicati
    //Copre la gestione dei duplicati per
    //1) SearchContactController
    //2) SearchFirstController
    static testmethod void testDuplicatiAccount(){
    	
    	//Recupero cliente originale
    	Account acc = [select id,Z_MacroCat__c, Name, BillingState, BillingCity
    					from Account
    					limit 1];
    					
    	//Recupero contatto originale
    	Contact con = [select id,Name,Z_MacroCat__c,Email
    					from Contact
    					limit 1];
    	
		//Accesso alla classe SearchContactController
		ApexPages.StandardController stdCtrl= new ApexPages.StandardController(new Account());
		SearchContactController scc = new SearchContactController(stdCtrl);
		
		//Genero di proposito un account con un contatto duplicato per coprire il codice
		Account accDup 		= scc.newAccount;
		accDup.Name			= acc.Name;
		accDup.Z_Macrocat__c = Cost.Macrocat_GG;
		
		Contact newCon 	= scc.newContact;
		newCon.Z_MacroCat__c = accDup.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
		newCon.email 	= con.Email;
		newCon.lastName = 'last name';
		scc.saveAccount_ContactAndCreateTicket();
		WFCAFGUtilities.stop = false;
		Test.startTest();
		
		//Genero un cliente duplicato
		scc.newAccount		= new Account();
		accDup.Name			= acc.Name;
		accDup.BillingState = acc.BillingState;
		accDup.BillingCity	= acc.BillingCity;
		scc.saveAccount_ContactAndCreateTicket();
		WFCAFGUtilities.stop = false;
		
		//Tento di generare contatto duplicato da un account esistente
		scc = new SearchContactController(stdCtrl);
		newCon 			= scc.newContact;
		newCon.email 	= con.Email;
		newCon.lastName = 'last name';
		
		Map<String,String> mapParams = ApexPages.currentPage().getParameters();
		mapParams.put('p1',acc.Id);
		mapParams.put('p2','false');
		scc.saveContactAndCreateTicket();
		WFCAFGUtilities.stop = false;
		
		scc.saveDupConAndCreateTicket();
		WFCAFGUtilities.stop = false;
		
		//Ripetizione operazioni precedenti con l'altra classe
		SearchFirstController sfc = new SearchFirstController(stdCtrl);
		sfc.acc 			= new Account();
		sfc.nom				= new Contact();
		
		accDup 				= sfc.acc;
		accDup.Name			= acc.Name;
		
		newCon 				= sfc.nom;
		newCon.email 		= con.Email;
		newCon.lastName 	= 'last name';
		//Generazione contatto duplicato
		sfc.Save();
		WFCAFGUtilities.stop = false;
		
		//Consento l'inserimento del contatto duplicato
		sfc.saveDup();
		WFCAFGUtilities.stop = false;
		
		//Generazione cliente duplicato
		sfc = new SearchFirstController(stdCtrl);
		sfc.acc 			= new Account();
		sfc.nom				= new Contact();
		accDup 				= sfc.acc;
		accDup.Name			= acc.Name;
		accDup.BillingState = acc.BillingState;
		accDup.BillingCity	= acc.BillingCity;
		sfc.save();
		WFCAFGUtilities.stop = false;
		
		//Consento l'inserimento dell'account duplicato
		sfc.saveDup();
		WFCAFGUtilities.stop = false;
		
		Test.stopTest();
		
    }
    
    @testSetup
    static void generateData(){
    	
    	//Creazione nuovo utente
        User us = TestMethod_Data.createUser();
        us.profileId = UserInfo.getProfileId();
        
        Z_CAP__c cap;
        Z_Nazione__c nazione;
         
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
            
            TestMethod_Data.createCampaignCustomSetting();
        }
        
        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert acc;
    	
    	//22/05/2017:ABorsani:sotituito per CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
    	/*
    	//Creazione contatto
    	Contact con 		= TestMethod_Data.createContact();
    	con.AccountId 		= acc.Id;
    	
    	//29/02/2016:ABorsani:gestione macrocategoria 2016
    	con.Z_Macrocat__c 	= acc.Z_Macrocat__c;
    	insert con;
    	*/
    	Contact con = TestMethod_Data.creaContact(acc);
    	con.email	= 'test@email.com';
        insert con;
    }
}