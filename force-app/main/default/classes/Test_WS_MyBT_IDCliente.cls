@isTest
private class Test_WS_MyBT_IDCliente {
	
	/*
    * Classe test del WS_MyBT_IDCliente
    */
    
    static testMethod void WS_MyBT_IDCliente(){
    	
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
        
         //Creo il tkt
		Case tkt = TestMethod_Data.createCase();
    	tkt.AccountId = acc.Id;
    	tkt.ContactId = con.Id;
    	insert tkt;     

		//tkt = [Select id, caseNumber from case where id = :tkt.id];
    	
    	Test.startTest();
    	
    	List<String> listRecId;
    	
    	//Chiamata senza parametri
    	WS_MyBT_IDCliente.SearchAnag(listRecId);
    	
    	// Creo la lista con il caseNumber non valorizzato
    	List<String> listRecId1 = new List<String>{'2',tkt.caseNumber};
    	WS_MyBT_IDCliente.SearchAnag(listRecId1);
    	
    	tkt = [Select id, caseNumber from case where id = :tkt.id];
    	
    	// Creo la lista con il caseNumber  valorizzato
    	List<String> listRecId2 = new List<String>{'2',tkt.caseNumber};
    	WS_MyBT_IDCliente.SearchAnag(listRecId2);
    	
        Test.stopTest();
    }
    
}