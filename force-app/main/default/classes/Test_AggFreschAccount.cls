@isTest
private class Test_AggFreschAccount {
	
    /*---------------------------------------------------------------------------------*/    
    // TEST METHOD della classe: AggFreschezzaTkt
    /*---------------------------------------------------------------------------------*/    
    static testMethod void AggFreschezzaAcc_Test() 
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
    	                
        Test.startTest();
        
        // Recupero il controller alla classe per quel ticket
        ApexPages.StandardController sc1 = new ApexPages.standardController(acc);           
        AggFreschezzaAcc controller1 = new AggFreschezzaAcc(sc1);
        
        // Eseguo i metodi seguenti
        controller1.AggFreAcc();

        
        //Caso in cui l'account non è presente nel tkt
        /*acc.id = null;
        update acc;    
        
        // Recupero il controller alla classe per quel ticket
        sc1 = new ApexPages.standardController(acc);           
        controller1 = new AggFreschezzaAcc(sc1);
        
        // Eseguo i metodi seguenti
        controller1.AggFreAcc();
        */
        
        Test.stopTest();          
    }
}