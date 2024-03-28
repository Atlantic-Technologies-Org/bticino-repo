@isTest(SeeAllData=true)
private class Test_WS_MyBT_Anag {

    /*******************************************
    * Classe test del WS_MyBT_Anagrafiche
    *
    ********************************************/
      static testMethod void WS_MyBT_Anag(){
    	
    	Z_CAP__c cap    = TestMethod_Data.createCAP();
        insert cap;
        
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        insert acc;
        
        Contact con;
        con = TestMethod_Data.createNom(acc);
        con.Z_MacroCat__c = acc.Z_MacroCat__c; //Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        insert con;
        
        Lead lea;
        lea = TestMethod_Data.creaLead();
        insert lea;
        
        
        Test.startTest();
    	
    	List<String> listRecId;
    	
    	//Chiamata senza parametri
    	WS_MyBT_Anag.SearchAnag(listRecId);
    	
    	//Chiamata con tutte le tipologie di dato
    	listRecId = new List<String>{'a',acc.Id, con.Id, lea.Id};
    	WS_MyBT_Anag.SearchAnag(listRecId);
    	
    	//Aggiorno il campo "Z_RichiestaCanc__c" contatto per coprire il codice
    	con.Z_RichiestaCanc__c = true;
    	update con;
    	WFCAFGUtilities.stop = false;
    	
    	//Invoco il ws per coprire il codice
    	WS_MyBT_Anag.SearchAnag(listRecId);
    	
    	//Disattivo l'account e, di conseguenza, anche il contatto
    	/*acc.Z_Stato_Cliente__c = Cost.cliNonAttivo;
    	acc.Z_Stato_Fatt__c = true;
    	update acc;
    	WFCAFGUtilities.stop = false;*/
    	
    	//Invoco il ws per coprire il codice
    	WS_MyBT_Anag.SearchAnag(listRecId);
    	
    	//rimuovo tutti i record
    	delete acc;
    	delete lea;
    	
    	//Invoco il ws per coprire il codice
    	WS_MyBT_Anag.SearchAnag(listRecId);
    	
    	Test.stopTest();
          	
    }
}