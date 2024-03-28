@isTest
private class Test_AggiornaFreschezza {
	
    /*---------------------------------------------------------------------------------*/    
    // TEST METHOD della classe: AggFreschezzaTkt
    /*---------------------------------------------------------------------------------*/    
    static testMethod void AggFreschezzaTkt_Test() 
    {       
        Z_CAP__c cap    = TestMethod_Data.createCAP();
        insert cap;
        
        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;
        
        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
        
        
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        insert acc;

        
    	Case tkt = TestMethod_Data.createCase();
    	tkt.AccountId = acc.Id;
        insert tkt;            
    	                
        Test.startTest();
        
        // Recupero il controller alla classe per quel ticket
        ApexPages.StandardController sc1 = new ApexPages.standardController(tkt);           
        AggFreschezzaTkt controller1 = new AggFreschezzaTkt(sc1);
        
        // Eseguo i metodi seguenti
        controller1.AggFre();

        
        //Caso in cui l'account non è presente nel tkt
        tkt.AccountId = null;
        update tkt;    
        
        // Recupero il controller alla classe per quel ticket
        sc1 = new ApexPages.standardController(tkt);           
        controller1 = new AggFreschezzaTkt(sc1);
        
        // Eseguo i metodi seguenti
        controller1.AggFre();
        
        Test.stopTest();          
    }
}