@isTest
global class Test_IAM_UserRegistration {

	@isTest static void testSearchPIVA() {
		
		String piva = '12345678910';
		WFCAFGUtilities.stop = true;
		
		Account a = TestMethod_Data.createAccount();
		a.Z_Partita_IVA__c = piva;
		a.Z_Stato_Cliente__c = 'Attivo';
		insert a;
		
		List<Account> listOfAccounts = IAM_UserRegistration.searchPIVA(piva);
		system.assertEquals(listOfAccounts.size(), 1);
		
		piva = '12345678900';
		listOfAccounts = IAM_UserRegistration.searchPIVA(piva);
		system.assertEquals(listOfAccounts.size(), 0);
		
	}
	
	@isTest static void testSearchAccountNameAndAddress() {
		
		String rag_sociale = 'ACME';
		String provincia = 'MI';
		String comune = 'Milano';
		WFCAFGUtilities.stop = true;
		
		Account a = TestMethod_Data.createAccount();
		a.Z_Name_Norm__c = String.escapeSingleQuotes(Normalization.BasicNormalize(rag_sociale));
		a.BillingState = provincia;
		a.Z_BillingCity_Norm__c = String.escapeSingleQuotes(Normalization.BasicNormalize(comune));
		a.Z_Stato_Cliente__c = 'Attivo';
		insert a;
		
		List<Account> listOfAccounts = IAM_UserRegistration.searchAccountNameAndAddress(rag_sociale, provincia, comune);
		system.assertEquals(listOfAccounts.size(), 1);
		
		comune = 'Catania';
		listOfAccounts = IAM_UserRegistration.searchAccountNameAndAddress(rag_sociale, provincia, comune);
		system.assertEquals(listOfAccounts.size(), 0);
 		
	}
	
	@isTest static void testCreateAccountAndContact() {
		
		//Cancellazione Custom setting Campaign__c
		delete [select id
				from Campaign__c];
		
		Boolean result;
		String rag_sociale = 'ACME';
		String provincia = 'MI';
		String comune = 'Milano';
		WFCAFGUtilities.stop = true;
		
		//Creazione nuovo utente
        User us = TestMethod_Data.createUser();
        us.profileId = UserInfo.getProfileId();
        
        Z_CAP__c cap;
        Z_Nazione__c nazione;
    
		Account a = TestMethod_Data.createAccount();
		a.Name = rag_sociale;
		a.BillingState = provincia;
		a.BillingCity = comune;
		//a.Z_Macrocategoria_BT__c = 'CFI-CLIENTI FINALI';
		
		Contact c = TestMethod_Data.createContact();
        c.FirstName = 'Nora';
        c.LastName = 'Zoe';
        c.Email = 'iamnew2121@atlantic.it';
        c.Z_MacroCat__c = a.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
       
       	//Copertura eccezione per mancanza campagna privacy
        result = IAM_UserRegistration.createAccountAndContact(a, c);
        system.assertEquals(result, false);
        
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
        
        Account a1 = TestMethod_Data.createAccount();
		a1.Name = rag_sociale;
		a1.BillingState = provincia;
		a1.BillingCity = comune;
		
		Contact c1 		= TestMethod_Data.createContact();
        c1.FirstName 	= 'Nora1';
        c1.LastName 	= 'Zoe1';
        c1.Email 		= 'iamnew2121@atlantic.it1';
        //29/02/2016:ABorsani:gestione macrocategoria 2016
        c1.Z_Macrocat__c= a1.Z_Macrocat__c;
        
        result = IAM_UserRegistration.createAccountAndContact(a1, c1);
        system.assertEquals(result, true);
        
	}
	
	@isTest static void testGenerateLead() {
		
		String cell = 'cell';
		String tel = '011223344';
		String area = null;
		String macro = null;
		String categoria = null;
		String mansione = null;
		String email = 'mario.rossi@email.it';
		String password = 'Qwerty123';
		String name = 'Mario';
		String lastname = 'Rossi';
		String adpaese = 'Italia';
		String adlocalita = 'Milano';
		String adprovincia = 'MI';
		String adcap = '20126';
		String address = 'Viale Sarca, 34';
		String taxcode = 'BRSNDR14A01F205Q';
		String language = 'IT';
		String facebookID = '100002837465901';
		
		Lead l = IAM_UserRegistration.generateLead(cell, tel, area, macro, categoria, mansione, email, password, name, 
													lastname, adpaese, adlocalita, adprovincia, adcap, address, taxcode, language, facebookID);
		system.assertNotEquals(l, null); 
		
	}
	
	@isTest static void testGetMansionePrivato() {
		
		Utility__c utCS = new Utility__c();
        utCs.IAM_MANSIONE_PRIVATI__c = 'ALTRO';
        insert utCs;
		
		Z_Qualifica_Contatto__c q = new Z_Qualifica_Contatto__c();
        q.Z_Privato__c = false;
        q.Name = 'PRIVATO';
        insert q;
		
		Z_Qualifica_Contatto__c mansionePrivato = IAM_UserRegistration.getMansionePrivato();
		system.assertEquals(mansionePrivato, null);
		
		q.Z_Privato__c = true;
        q.Name = 'ALTRO';
        update q;
		
		mansionePrivato = IAM_UserRegistration.getMansionePrivato();
		system.assertNotEquals(mansionePrivato, null);
		
	}
	
	@isTest static void testGenerateContact() {
		
		// TODO
	
	}
	
	@isTest static void testCreateNewContact() {
		
		String cell = 'cell';
		String name = 'Mario';
		String lastname = 'Rossi';
		String email = 'mario.rossi@email.it';
		String tel = '011223344';
		String categ = null;
		String lavoroIn = null;
		String password = 'Qwerty123';
		String street = 'Viale Sarca, 2';
		String postalcode = '20126';
		String nation = 'Italia';
		String locality = 'Milano';
		String province = 'MI';
		String oldloginid = null;
		String language='IT';
		String facebookID = '100002837465901';
		
		Contact c = IAM_UserRegistration.createNewContact(name, lastname, email, tel, cell, categ, lavoroIn, password, street, postalcode, nation, locality, province, oldloginid, language, facebookID);
		system.assertNotEquals(c, null);
		
	}
	
	@isTest static void testSearchLead() {
		
		String nome = 'Mario';
		String cognome = 'Rossi';
		String email = 'mario.rossi@email.it';
		
		Lead l = TestMethod_Data.creaLead();
		l.FirstName = nome;
		l.LastName = cognome;
		l.Email = email;
		l.Z_Nome_Normalizzato__c = Normalization.NormalizeName(nome);
		l.Z_Cognome_Normalizzato__c = Normalization.NormalizeName(cognome);
		insert l;
		
		List<Lead> listOfLeads = IAM_UserRegistration.searchLead(nome, cognome, email);
		system.assertEquals(listOfLeads.size(), 1);
		
		email = 'rossi.mario@email.it';
		listOfLeads = IAM_UserRegistration.searchLead(nome, cognome, email);
		system.assertEquals(listOfLeads.size(), 0);
		
	}	
	
	@isTest static void testSearchContactFTC() {
		
		String rag_sociale = 'ACME';
		String provincia = 'MI';
		String comune = 'Milano';
		String email = 'mario.rossi@email.it';
		WFCAFGUtilities.stop = true;
		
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
        
        Account a = TestMethod_Data.createAccount();
		a.Name = rag_sociale;
		a.BillingState = provincia;
		a.BillingCity = comune;
		insert a;
		
		Contact c = TestMethod_Data.createContact();
        c.FirstName = 'Mario';
        c.LastName = 'Rossi';
        c.Email = email;
        c.AccountId = a.Id;
        c.Z_MacroCat__c = a.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        insert c;
        
       	List<Contact> listOfContacts = IAM_UserRegistration.searchContactFTC(email, a);
        system.assertEquals(listOfContacts.size(), 1);
        
        email = 'rossi.mario@email.it';
		listOfContacts = IAM_UserRegistration.searchContactFTC(email, a);
        system.assertEquals(listOfContacts.size(), 0);
		
	}
	
	@isTest static void testSearchContactLead() {
		
		String rag_sociale = 'ACME';
		String provincia = 'MI';
		String comune = 'Milano';
		String nome = 'Mario';
		String cognome = 'Rossi';
		String email = 'mario.rossi@email.it';
		WFCAFGUtilities.stop = true;
		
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
        
        Utility__c utCS = new Utility__c();
        utCs.IAM_CATEGORIA_PRIVATI__c = 'CFI - CLIENTE FINALE';
        insert utCs;
        
        Account a = TestMethod_Data.createAccount();
		a.Name = rag_sociale;
		a.BillingState = provincia;
		a.BillingCity = comune;
		a.Z_Macrocategoria_BT__c = utCs.IAM_CATEGORIA_PRIVATI__c;
		// 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        a.Z_MacroCat__c=Cost.CAT_CFI;
		insert a;
		
		Contact c = TestMethod_Data.createContact();
        c.AccountId = a.Id;
        c.FirstName = nome;
        c.LastName = cognome;
        c.Email = 'mario.rossi@email.it';
        c.Z_FirstNameNorm__c = Normalization.NormalizeName(nome);
        c.Z_LastNameNorm__c = Normalization.NormalizeName(cognome);
        c.Z_MacroCat__c = a.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
		insert c;
		
		List<Contact> listOfContacts = IAM_UserRegistration.searchContactLead(nome, cognome, email);
        system.assertEquals(listOfContacts.size(), 1);
        
        email = 'rossi.mario@email.it';
		listOfContacts = IAM_UserRegistration.searchContactLead(nome, cognome, email);
        system.assertEquals(listOfContacts.size(), 0);
		
	}
	
	@isTest static void testSendEmail() {
		
	}
	
	@isTest static void testGetEmailTemplate() {
		
		Id result;
		String devName = 'IAM_ConfRegUtenteContatto_Test';
		
		EmailTemplate e = New EmailTemplate();
		e.FolderId = UserInfo.getUserId();
		e.Name = 'Conferma Registrazione Utente - Contatto';
		e.DeveloperName = devName;
		e.TemplateType = 'visualforce';
		e.Subject = 'Conferma Registrazione';
		e.Body = 'Confermare la registrazione dell\'utente cliccando sul link ...';
		e.Markup = '<messaging:emailTemplate subject="Conferma Registrazione" recipientType="Contact" relatedToType="Z_PortalUser__c" language="IT"> <messaging:plainTextEmailBody > Body </messaging:plainTextEmailBody> </messaging:emailTemplate>';		
		insert e;
		
		result = IAM_UserRegistration.getEmailTemplate(devName);
		system.assertNotEquals(result, null);
		
		devName = 'ssss';
		result = IAM_UserRegistration.getEmailTemplate(devName);
		system.assertEquals(result, null);
		
	}
	
	@isTest static void testRegistraStoricoAccessi() {
		
	}
	
	@isTest static void testCheckPassword() {
		
	}
	
	//Copre le classi
   	//1) IAM_EmailConfirmation
	//2) IAM_ShowPassword
	//3) IAM_DeleteNewsletterSubscription
	//
   	static testMethod void Test_IAM_Classes(){
   	
   		//Generazione portale
   		Z_Portale__c portal = TestMethod_Data.createPortale();
   		insert portal;
   	
   		//Generazione lead
   		Lead lea 				= TestMethod_Data.creaLead();
   		lea.Z_EmailTmp__c 		= 'user'+(Math.random()*10000000)+'@test.it';
   		lea.Z_PasswordTmp__c 	= 'pwd temp';
   		insert lea;
   		
   		//Generazione custom setting campagna privacy per contatto
    	TestMethod_Data.createCampaignCustomSetting();
    	
   		//Generazione contatto
   		Contact con 			= TestMethod_Data.creaContact();
   		con.Z_EmailTmp__c 		= 'user'+(Math.random()*10000000)+'@test.it';
   		con.Z_PasswordTmp__c 	= 'pwd temp';
   		insert con;
   	
   		//Generazione portal user per lead e contatto
   		List<Z_PortalUser__c> listPU = new List<Z_PortalUser__c>();
   		Z_PortalUser__c tmpPu;
   		
   		tmpPu 					= TestMethod_Data.createPortalUser();
   		tmpPu.Z_Login__c		= lea.Z_EmailTmp__c;
   		tmpPu.Z_Lead__c 		= lea.Id;
   		tmpPu.Z_isEnabled__c 	= true;
   		listPU.add(tmpPu);
   		
   		tmpPu 					= TestMethod_Data.createPortalUser();
   		tmpPu.Z_Login__c		= con.Z_EmailTmp__c;
   		tmpPu.Z_Contatto__c		= con.Id;
   		tmpPu.Z_isEnabled__c 	= true;
   		listPU.add(tmpPu);
   		
   		insert listPU;
   		
   		//Creazione newsletter contatto
   		Z_Newsletter_Utente__c newslett = TestMethod_Data.createNewsletter(portal, listPU[1]);
   		insert newslett;
   		
   		Test.startTest();
   		
   		//Copertura eccezione
   		IAM_EmailConfirmation iec = new IAM_EmailConfirmation();
   		
   		//Copertura userId vuota
   		Map<String,String> mapParams = Apexpages.currentPage().getParameters();
   		mapParams.put('email','');
   		iec = new IAM_EmailConfirmation();
   		
   		//Copertura email vuota
   		mapParams.put('userid',lea.Id);
   		iec = new IAM_EmailConfirmation();
   		
   		//Copertura email valida
   		mapParams.put('email',listPU[0].Z_Login__c);
   		iec = new IAM_EmailConfirmation();
   		iec.emailConfirm();
   		
   		//Copertura conferma mail contatto
   		mapParams.put('email',listPU[1].Z_Login__c);
   		mapParams.put('userid',con.Id);
   		iec = new IAM_EmailConfirmation();
   		iec.emailConfirm();
   		
   		mapParams.clear();
   		//Mostra la password del lead
   		IAM_ShowPassword isp = new IAM_ShowPassword();
   		isp.recordId = lea.Id;
   		isp.getShowValue();
   		
   		//Mostra la password del contatto
   		isp.recordId = con.Id;
   		isp.getShowValue();
   		
   		//Disattivazione newsletter utente
   		mapParams.put('portalid',portal.Id);
   		mapParams.put('userid',listPU[1].Z_Login__c);
   		IAM_DeleteNewsletterSubscription idn = new IAM_DeleteNewsletterSubscription();
   		idn.deleteSubscription();
   		
   		Test.stopTest();
   		
   	}
   	
   	@testSetup
   	static void generateData(){
   		
   		//Generazione custom setting Campaign__c
   		Campaign__c campCS = TestMethod_Data.createCampaignCustomSetting();
   	}
   	
}