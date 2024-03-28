@isTest
private class Test_WS_MyBT_RegEventi {
	
	/*
    * Classe test del WS_MyBT_RegEventi
    */
    
    static testMethod void WS_MyBT_RegEventi(){
    	
    	Z_CAP__c cap    = TestMethod_Data.createCAP();
        insert cap;
        
        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;
        
        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
        
        TestMethod_Data.createCampaignCustomSetting();
         
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        insert acc;
        
        Contact con;
        con = TestMethod_Data.creaContact();
        con.AccountId = acc.Id;
        con.FirstName = 'Nome';
    	con.LastName = 'Cognome';
    	con.Z_Email__c = 'email@email.it';
        con.Z_MacroCat__c = acc.Z_MacroCat__c; //Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        
        insert con;
        
        Lead lea;
        lea = TestMethod_Data.creaLead();
        lea.Z_Email__c = 'maillead@mail.it';
        insert lea;
        
        //Creo un portal user per i lead
    	Z_PortalUser__c portalUser = TestMethod_Data.createPortalUser();
    	portalUser.Z_Contatto__c = con.Id;
    	portalUser.Z_Login__c = 'mail@mail.it';
    	insert portalUser;
    	
    	Test.startTest();
    	
    	String Nome;
    	String Cognome;
    	String Email;
    	String Macrocat;
    	
    	WS_MyBT_RegEventi.AnagRequest ar = new WS_MyBT_RegEventi.AnagRequest(Nome, Cognome, Email, Macrocat);
    	WS_MyBT_RegEventi.SearchAnag(ar); //Input non valido
    	
        //Tipo non valido
    	ar.Nome = 'Nome';
    	ar.Cognome = 'Cognome';
    	ar.Email = 'ab';
    	ar.Macrocat = 'IQ';
    	WS_MyBT_RegEventi.SearchAnag(ar);
    	
    	//Trovato contatto
    	ar.Nome = con.FirstName;
    	ar.Cognome = con.LastName;
    	ar.Email = con.Z_Email__c;
    	ar.Macrocat = con.Z_MacroCat__c;
    	WS_MyBT_RegEventi.SearchAnag(ar);
    	
    	//Trovata PortalUser contact
    	ar.Nome = 'Nome';
    	ar.Cognome = 'Cognome';
    	ar.Email = portalUser.Z_Login__c;
    	ar.Macrocat = 'IQ';
    	WS_MyBT_RegEventi.SearchAnag(ar);

		con.Z_DaCancellare__c = false;
		update con;        
        
    	portalUser.Z_isEnabled__c = true;
    	update portalUser;
		WS_MyBT_RegEventi.SearchAnag(ar);


		//Contatto con Richeista cancellazione
		con.Z_RichiestaCanc__c = true;
		update con;
		
    	ar.Nome = con.FirstName;
    	ar.Cognome = con.LastName;
    	ar.Email = con.Z_Email__c;
    	ar.Macrocat = con.Z_MacroCat__c;
    	WS_MyBT_RegEventi.SearchAnag(ar);
		
		
		//Contatto Non Attivo
		acc.Z_Stato_Cliente__C = 'Non Attivo';
		acc.Z_Stato_Fatt__c = true;
		//con.Z_Stato_Nominativo__c = 'Non Attivo';
		update acc;
		
    	ar.Nome = con.FirstName;
    	ar.Cognome = con.LastName;
    	ar.Email = con.Z_Email__c;
    	ar.Macrocat = con.Z_MacroCat__c;
    	WS_MyBT_RegEventi.SearchAnag(ar);
		

    	//Trovato lead
    	ar.Nome = lea.FirstName;
    	ar.Cognome = lea.LastName;
    	ar.Email = lea.Z_Email__c;
    	System.debug ('RAMONA TEST ' + ar.Email);
    	ar.Macrocat = 'IQ';
    	WS_MyBT_RegEventi.SearchAnag(ar);
    	
    	//Trovata PortalUser lead
    	
    	portalUser.Z_Contatto__c = null;
    	portalUser.Z_Lead__c = lea.Id;
    	portalUser.Z_isEnabled__c = true;
    	update portalUser;
    	
    	ar.Nome = 'Nome';
    	ar.Cognome = 'Cognome';
    	ar.Email = portalUser.Z_Login__c;
    	ar.Macrocat = 'IQ';
    	WS_MyBT_RegEventi.SearchAnag(ar);
    	
        Test.stopTest();
    }
    
}