@isTest
public class Test_SearchContactController {

    static testMethod void searchContactAndAccount() {
        
        VariabiliStatiche.runCreazioneNominativoWeb = true;
        WFCAFGUtilities.stop = false;
        VariabiliStatiche.runLeadConversionBlogProf = false;
        
        Contact stdCon = [select id, FirstName, LastName
        					from Contact
        					limit 1];
        
        Account a	 = [select Id, Name, Z_Name_Norm__c, Z_Partita_IVA__c, Z_Partita_IVA_Norm__c,
        						BillingStreet, BillingCity, Z_BillingCity_Norm__c, BillingState,
        						BillingPostalCode, Z_Macrocategoria_BT__c,Z_MacroCat__c,
        						Z_Categoria_BT__c
        				from Account
        				limit 1];
        
        account a2 = a.clone();
        a2.Name = 'new Name';
        a2.Z_Name_Norm__c = Normalization.BasicNormalize(a2.Name);
        insert a2;
        
        Contact c = TestMethod_Data.creaContact(a);
        c.FirstName = 'Mario';
        c.LastName = 'Rossi';
        c.Z_FirstNameNorm__c = Normalization.BasicNormalize(c.FirstName);
		c.Z_LastNameNorm__c = Normalization.BasicNormalize(c.LastName);
		c.Z_Cellulare__c = Normalization.BasicNormalize('3214567890');
		c.Z_LocalitaNorm__c = Normalization.BasicNormalize('Milano');
        c.Z_ProvinciaNorm__c = Normalization.BasicNormalize('Mi');
        insert c;
        
        Contact c2 			= c.clone();
        c2.FirstName 		= c.FirstName+'i';
        c2.LastName			= c.LastName+'i';
        c2.Z_Cellulare__c 	= Normalization.BasicNormalize('1236667890');
		c2.Z_FirstNameNorm__c = null;
		c2.Z_LastNameNorm__c = null;
        insert c2;


        Lead l = new Lead();
        l.FirstName = 'Mario';
        l.LastName = 'Rossi';
		l.Z_Cellulare_Contatto__c = Normalization.BasicNormalize('0000000000');
        l.company = a.id;
        insert l;
        
        list<Contact> selectedContactsPrinc = new list<contact>{c}; 
        list<Contact> selectedContactsSec = new list<contact>{c2}; 
        list<Lead> selectedLeads = new list<lead>();
        Test.startTest();
        
        PageReference pageRef = Page.SearchContact;
        Test.setCurrentPage(pageRef);
        ApexPages.StandardController stdCtrl = new ApexPages.standardController(stdCon);
        SearchContactController scCtrl = new SearchContactController(stdCtrl);
        
        // ricerca senza inserire alcun criterio
        scCtrl.search();
        scCtrl.reset();
        
        // ricerca contatto
        scCtrl.contactFirstName = 'Mario';
        scCtrl.contactLastName = 'Russo';
        scCtrl.contactPhone = '3214567890';
        scCtrl.contactCity = 'Milano';
        scCtrl.contactState = 'Mi';
        scCtrl.search();
        
        scCtrl.reset();
        // ricerca contatto no result
        scCtrl.contactFirstName = 'Ettore';
        scCtrl.contactLastName = 'Scudo';
        scCtrl.contactPhone = '';
        scCtrl.contactCity = '';
        scCtrl.contactState = '';
        scCtrl.search();
        
        scCtrl.reset();
        // ricerca contatto e account no result
        scCtrl.contactFirstName = 'ettore';
        scCtrl.contactLastName = 'Scudo';
        scCtrl.accountName = 'TESTING';
        scCtrl.search();
        
        // ricerca contatto e account
        scCtrl.contactFirstName = 'Mario';
        scCtrl.contactLastName = 'Rossi';
        scCtrl.contactPhone = '3214567890';
        scCtrl.accountName = 'ACME';
        scCtrl.accountVat = '12215610150';
        scCtrl.accountCity = 'Milano';
        scCtrl.accountState = 'MI';
        scCtrl.search();

        scCtrl.reset();
        scCtrl.contactFirstName = 'Mario';
        scCtrl.accountCity = 'Milano';
        scCtrl.search();
        
        list<SearchContactController.contactwrapper> ConW = new list<SearchContactController.contactwrapper>(); 
        list<SearchContactController.accountwrapper> AccW = new list<SearchContactController.accountwrapper>();
        list<SearchContactController.leadwrapper> LeaW = new list<SearchContactController.leadwrapper>();
        ConW = scCtrl.getContacts();
        ConW[0].selConPrinc = true;
        ConW[1].selConSec = true;
        
        AccW = scCtrl.getAccounts();
        if(!AccW.isEmpty() && AccW[0].cons.isEmpty()){
            AccW[0].cons[0].selConPrinc = true;
            if(AccW[0].cons.size() > 1)
                AccW[0].cons[1].selConSec = true;
        }
        LeaW = scCtrl.getLeads();
        LeaW[0].selLead = true;
        
        scCtrl.getSelectedCon();
        scCtrl.getSelectedAccCon();
        scCtrl.getSelectedLead();
      
        scCtrl.SegnalaDuplicatoCont();
        scCtrl.SegnalaDuplicatoAcc();
        scCtrl.SegnalaDuplicato(selectedContactsPrinc, selectedContactsSec, selectedLeads);
        selectedLeads.add(l);
        scCtrl.SegnalaDuplicato(selectedContactsPrinc, selectedContactsSec, selectedLeads);
        selectedLeads.clear();
        selectedContactsPrinc.add(c2);
        scCtrl.SegnalaDuplicato(selectedContactsPrinc, selectedContactsSec, selectedLeads);
        selectedContactsSec.clear();
        scCtrl.SegnalaDuplicato(selectedContactsPrinc, selectedContactsSec, selectedLeads);
        
        // creazione ticket su contatto dell'account
        ApexPages.currentPage().getParameters().put('p1', c.AccountId);
        ApexPages.currentPage().getParameters().put('p2', c.Id);
        scCtrl.createTicket();
        
        ConW = new list<SearchContactController.contactwrapper>(); 
        AccW = new list<SearchContactController.accountwrapper>();
        c2.AccountId = A2.Id;
        Update c2;
        
        ConW = scCtrl.getContacts();
        ConW[0].selConPrinc = true;
        ConW[1].selConSec = true;
        
        AccW = scCtrl.getAccounts();
        system.debug('§§§AccW: '+AccW);
        if(!AccW.isEmpty() && AccW[0].cons.isEmpty()){
            AccW[0].cons[0].selConPrinc = true;
            if(AccW[0].cons.size() > 1)
            	AccW[0].cons[1].selConSec = true;
        }
        
        scCtrl.getLeads();
        scCtrl.getSelectedCon();
        scCtrl.getSelectedAccCon();
        scCtrl.getSelectedLead();
      
        scCtrl.SegnalaDuplicatoCont();
        scCtrl.SegnalaDuplicatoAcc();
        Test.stopTest();
        
    }
    
    static testMethod void newContact() {
    	        
        VariabiliStatiche.runCreazioneNominativoWeb = true;
        WFCAFGUtilities.stop = false;
        VariabiliStatiche.runLeadConversionBlogProf = false;
        
        Contact stdCon = [select id, FirstName, LastName
        					from Contact
        					limit 1];
            
        Account a	 = [select Id, Name, Z_Name_Norm__c, Z_Partita_IVA__c, Z_Partita_IVA_Norm__c,
        						BillingStreet, BillingCity, Z_BillingCity_Norm__c, BillingState,
        						BillingPostalCode, Z_Macrocategoria_BT__c,Z_MacroCat__c,
        						Z_Categoria_BT__c
        				from Account
        				limit 1];
        				
        Contact c = TestMethod_Data.creaContact(a);
        c.Z_FirstNameNorm__c = Normalization.BasicNormalize(c.FirstName);
		c.Z_LastNameNorm__c = Normalization.BasicNormalize(c.LastName);
		c.Z_Cellulare__c = Normalization.BasicNormalize('3214567890');
		c.Z_LocalitaNorm__c = Normalization.BasicNormalize('Milano');
        c.Z_ProvinciaNorm__c = Normalization.BasicNormalize('Mi');
        insert c;
        
        Z_Qualifica_Contatto__c q = new Z_Qualifica_Contatto__c();
        q.Name = 'ALTRO';
        insert q;
        
        Test.startTest();
        
        PageReference pageRef = Page.SearchContact_NewContact;
        Test.setCurrentPage(pageRef);
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put('op', 'new_con');
        mapParams.put('p1', a.Id);
        mapParams.put('p2', 'false');
        mapParams.put('c_fname', 'Maria');
        mapParams.put('c_lname', 'Russo');
        mapParams.put('c_phone', '3214567891');
        
        ApexPages.StandardController stdCtrl = new ApexPages.standardController(stdCon);
        SearchContactController scCtrl = new SearchContactController(stdCtrl);
    	scCtrl.newContact.FirstName = 'Maria';
    	scCtrl.newContact.LastName = 'Russo';
    	scCtrl.newContact.Z_Cellulare__c = '3214567891';
    	scCtrl.newContact.Email = 'test@email.com';
    	scCtrl.newContact.Z_Qualifica_Contatto__c = q.Id;
    	
    	// salvataggio nuovo contatto e creazione del ticket associato
    	scCtrl.saveDupConAndCreateTicket();
    	scCtrl.saveContactAndCreateTicket();
    	scCtrl.saveDupAccConCreateTkt();
    	Test.stopTest();
    		
    }
    
    static testMethod void newAccount() {
        
        Z_Qualifica_Contatto__c qT = new Z_Qualifica_Contatto__c();
        qT.Name = 'TITOLARE';
        insert qT;
        
        VariabiliStatiche.runCreazioneNominativoWeb = true;
        WFCAFGUtilities.stop = false;
        VariabiliStatiche.runLeadConversionBlogProf = false;
        
        Account stdAcc = TestMethod_Data.createAccount();
        stdAcc.Z_MacroCat__c = 'EU';
        insert stdAcc;
        
        Contact stdCon = [select id, FirstName, LastName
        					from Contact
        					limit 1];
            
        Account a	 = [select Id, Name, Z_Name_Norm__c, Z_Partita_IVA__c, Z_Partita_IVA_Norm__c,
        						BillingStreet, BillingCity, Z_BillingCity_Norm__c, BillingState,
        						BillingPostalCode, Z_Macrocategoria_BT__c,Z_MacroCat__c,
        						Z_Categoria_BT__c
        				from Account
        				limit 1];
             
        Contact c = TestMethod_Data.creaContact(a);
        c.Z_FirstNameNorm__c = Normalization.BasicNormalize(c.FirstName);
		c.Z_LastNameNorm__c = Normalization.BasicNormalize(c.LastName);
		c.Z_Cellulare__c = Normalization.BasicNormalize('3214567890');
		c.Z_LocalitaNorm__c = Normalization.BasicNormalize('Milano');
        c.Z_ProvinciaNorm__c = Normalization.BasicNormalize('Mi');
        insert c;
        
        Test.startTest();
        
        PageReference pageRef = Page.SearchContact;
        Test.setCurrentPage(pageRef);
        ApexPages.StandardController stdCtrl = new ApexPages.standardController(stdCon);
        SearchContactController scCtrl = new SearchContactController(stdCtrl);
        
        // ricerca contatto
        scCtrl.contactFirstName = 'Mario';
        scCtrl.contactLastName = 'Rossi';
        scCtrl.contactPhone = '3214567890';
        
        // ricerca account
        scCtrl.accountName = 'ACME';
        scCtrl.accountVat = '12215610150';
        scCtrl.accountCity = 'Milano';
        scCtrl.accountState = 'MI';
        scCtrl.search();
        
        scCtrl.newAccount();
        
        pageRef = Page.SearchContact_NewAccount;
        Test.setCurrentPage(pageRef);
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        
        mapParams.put('op', 'new_acc');
		mapParams.put('a_name', 'ACME1');
		mapParams.put('a_vat', '10991860155');
		mapParams.put('a_city', 'Milano');
		mapParams.put('a_state', 'MI');
		mapParams.put('c_fname', 'Luigi');
		mapParams.put('c_lname', 'Bianchi');
		mapParams.put('c_phone', '3214567890');
        
        ApexPages.StandardController stdCtrl1 = new ApexPages.standardController(stdAcc);
        SearchContactController scCtrl1 = new SearchContactController(stdCtrl1);
        
        scCtrl1.newContact.Z_Qualifica_Contatto__c = qT.Id;
        scCtrl1.newAccount.Z_Macrocategoria_BT__c = Cost.MACROCATEGORIA_IQ;
        // 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        scCtrl1.newAccount.Z_MacroCat__c=Cost.MACROCAT_IQ;
        
        scCtrl1.newAccount.Z_Categoria_BT__c = Cost.CATANDMACROCAT.get('100 - INSTALLATORI GENERICI');
        
        scCtrl1.saveAccount_ContactAndCreateTicket();
        
	    scCtrl1.newAccount.Z_Canale_territori__c = Cost.CANALE_TERRITORI_KAP;
	    scCtrl1.saveAccount_ContactAndCreateTicket();
	        
	    scCtrl1.newAccount.Z_Macrocategoria_BT__c = Cost.MACROCATEGORIA_GG;
	    // 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        scCtrl1.newAccount.Z_MacroCat__c=Cost.MACROCAT_GG;
        
	    scCtrl1.saveAccount_ContactAndCreateTicket();
        
        scCtrl1.newAccount.Z_MacroCat__c=Cost.MACROCAT_GG;
        
	    scCtrl1.saveAccount_ContactAndCreateTicket();
        
        Z_CAP__C cap = TestMethod_Data.createCAP();
		insert cap;
		
		scCtrl1.newAccount.BillingPostalCode = '21100'; 
        scCtrl1.newAccount.BillingStreet = 'VIA test';
        scCtrl1.newAccount.BillingCity = 'Varese';
        scCtrl1.newAccount.BillingState = 'VA';
        scCtrl1.newAccount.BillingCountry = 'IT';
        scCtrl1.saveAccount_ContactAndCreateTicket();
        
        Test.stopTest();
    }
    
    static testMethod void contactDuplicated(){
    	
    	Account acc	 = [select Id, Name, Z_Name_Norm__c, Z_Partita_IVA__c, Z_Partita_IVA_Norm__c,
        						BillingStreet, BillingCity, Z_BillingCity_Norm__c, BillingState,
        						BillingPostalCode, Z_Macrocategoria_BT__c,Z_MacroCat__c,
        						Z_Categoria_BT__c
        				from Account
        				limit 1];
        
        //Creazione account duplicato
		Account accNew 			= acc.clone();
        accNew.Name 			= 'new Name';
        accNew.Z_Name_Norm__c 	= Normalization.BasicNormalize(accNew.Name);
        VariabiliStatiche.runCreazioneNominativoWeb = true;
        WFCAFGUtilities.stop = false;
        VariabiliStatiche.runLeadConversionBlogProf = false;
        insert accNew;
        
        //Creazione contatto
        Contact con1 = TestMethod_Data.creaContact(acc);
        con1.FirstName = 'Mario';
        con1.LastName = 'Rossi';
        con1.Z_FirstNameNorm__c = Normalization.BasicNormalize(con1.FirstName);
		con1.Z_LastNameNorm__c 	= Normalization.BasicNormalize(con1.LastName);
		con1.Z_Cellulare__c 	= Normalization.BasicNormalize('3214567890');
		con1.Z_LocalitaNorm__c 	= Normalization.BasicNormalize('Milano');
        con1.Z_ProvinciaNorm__c = Normalization.BasicNormalize('Mi');
        VariabiliStatiche.runCreazioneNominativoWeb = true;
        WFCAFGUtilities.stop = false;
        VariabiliStatiche.runLeadConversionBlogProf = false;
        insert con1;

        //Creazione contatto simile ma su altro account
        Contact con2 			= con1.clone();
        con2.AccountId			= accNew.Id;
        con2.FirstName 			= con1.FirstName+'i';
        con2.LastName			= con1.LastName+'i';
        con2.Z_Cellulare__c 	= Normalization.BasicNormalize('1236667890');
		con2.Z_FirstNameNorm__c = null;
		con2.Z_LastNameNorm__c 	= null;
		
		VariabiliStatiche.runCreazioneNominativoWeb = true;
        WFCAFGUtilities.stop = false;
        VariabiliStatiche.runLeadConversionBlogProf = false;
        insert con2;
        
    	Test.startTest();
    	
    	ApexPages.StandardController stdCtrl = new ApexPages.standardController(new Contact());
    	SearchContactController scCtrl = new SearchContactController(stdCtrl);
    	        
        // ricerca contatto
        scCtrl.contactFirstName = con1.FirstName;
        scCtrl.contactLastName = con1.LastName;
        scCtrl.search();
    	
    	List<SearchContactController.contactwrapper> listContWrap = scCtrl.getContacts();
    	
    	system.assert(listContWrap.size()==2,'La ricerca deve restituire solo 2 contatti');
    	
    	//Simulazione gestione duplicato    	
    	listContWrap[0].selConPrinc = true;
    	scCtrl.getSelectedCon();
    	
    	listContWrap[1].selConSec = true;
    	scCtrl.getSelectedCon();
    	
    	scCtrl.SegnalaDuplicatoCont();
    	
    	Test.stopTest();
    }
    
    static testMethod void searchLead(){
    	
    	Test.startTest();
    	
    	Lead lea 		= new Lead();
        lea.FirstName 	= 'Mario';
        lea.LastName 	= 'Rossi';
		lea.MobilePhone = Normalization.BasicNormalize('0000000000');
		lea.company 	= Normalization.BasicNormalize('My company');
		lea.city		= Normalization.BasicNormalize('my city');
		lea.State		= Normalization.BasicNormalize('01234');
        insert lea;
    	
    	ApexPages.StandardController stdCtrl = new ApexPages.standardController(new Contact());
    	SearchContactController scCtrl = new SearchContactController(stdCtrl);
    	        
        //ricerca Lead solo con firstName
        scCtrl.contactFirstName = lea.FirstName;        
        scCtrl.search();
        system.assert(scCtrl.listOfLeads.size()==1, 'Il lead deve essere individuato');
        system.assert(scCtrl.listOfLeads[0].FirstName == lea.FirstName);
        
        scCtrl.contactFirstName = null;
        scCtrl.contactLastName 	= lea.LastName;
        scCtrl.search();
    	system.assert(scCtrl.listOfLeads.size()==1, 'Il lead deve essere individuato');
    	system.assert(scCtrl.listOfLeads[0].LastName == lea.LastName);
    	
    	scCtrl.contactLastName 	= null;
    	scCtrl.contactPhone		= lea.MobilePhone;
    	scCtrl.search();
    	system.assert(scCtrl.listOfLeads.size()==1, 'Il lead deve essere individuato');
    	system.assert(scCtrl.listOfLeads[0].Id == lea.Id);
    	
    	scCtrl.contactPhone		= null;
    	scCtrl.contactCity		= lea.City;
    	scCtrl.search();
    	system.assert(scCtrl.listOfLeads.size()==1, 'Il lead deve essere individuato');
    	system.assert(scCtrl.listOfLeads[0].City == lea.City);
    	
    	scCtrl.contactCity		= null;
    	scCtrl.contactState		= lea.State;
    	scCtrl.search();
    	system.assert(scCtrl.listOfLeads.size()==1, 'Il lead deve essere individuato');
    	system.assert(scCtrl.listOfLeads[0].State == lea.State);
    	
    	scCtrl.contactState			= null;
    	scCtrl.contactAccountName	= lea.FirstName+lea.lastName;
    	scCtrl.search();
    	system.assert(scCtrl.listOfLeads.size()==1, 'Il lead deve essere individuato');
    	system.assert(scCtrl.listOfLeads[0].Z_Company_Norm__c == scCtrl.contactAccountName);
    	
    	Test.stopTest();
    }
    
    @testSetup
    static void generateData(){
    	
    	Z_CAP__c cap;
        
        system.runAs(new User(id=userInfo.getUserId())){
        
            //Creo il cap, la nazione e il codice oggetto per l'entità account
            cap = TestMethod_Data.createCAP();
            insert cap;
            
            Z_Nazione__c nazione = TestMethod_data.createNazione();
            insert nazione;
            
            Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
            insert codOgg;
            
            Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
            insert codServCS;
            
            //Creazione custom setting per escludere campagna privacy contatto
            TestMethod_Data.createCampaignCustomSetting();
        }
    	
    	//Generazione custom setting Campaign__c
   		//Campaign__c campCS = TestMethod_Data.createCampaignCustomSetting();
   		
   		//creazione utente
        //User us = TestMethod_Data.createUser();
        //us.profileId = UserInfo.getProfileId();
        
        VariabiliStatiche.runCreazioneNominativoWeb = true;
        WFCAFGUtilities.stop = false;
        VariabiliStatiche.runLeadConversionBlogProf = false;
        
        Contact stdCon = new Contact();
        stdCon.FirstName = 'fName';
        stdCon.LastName = 'lName';
        insert stdCon;
        
        VariabiliStatiche.runCreazioneNominativoWeb = true;
        WFCAFGUtilities.stop = false;
        VariabiliStatiche.runLeadConversionBlogProf = false;
        Account a 				= new Account();
        a.Name 					= 'ACME';
        a.Z_Name_Norm__c 		= Normalization.BasicNormalize('ACME');
        a.Z_Partita_IVA__c 		= '12215610150';
        a.Z_Partita_IVA_Norm__c = Normalization.BasicNormalize('12215610150');
        a.BillingStreet 		= 'Viale Sarca 223';
        a.BillingCity 			= 'Milano';
        a.Z_BillingCity_Norm__c = Normalization.BasicNormalize('Milano');
        a.BillingState 			= 'MI';
        a.BillingPostalCode 	= '20126';
        a.Z_Macrocategoria_BT__c = Cost.MACROCATEGORIA_IQ;
        // 13/01/2016	-	Rotatori	- Aggiunto campo Z_MacroCat__c
        a.Z_MacroCat__c			= Cost.MACROCAT_IQ;
        a.Z_Categoria_BT__c 	= Cost.CATANDMACROCAT.get('100 - INSTALLATORI GENERICI');
        insert a;
   		
    }
    
}