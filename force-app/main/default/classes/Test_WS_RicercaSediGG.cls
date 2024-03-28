@isTest
private class Test_WS_RicercaSediGG {

    static testMethod void myUnitTest() {
        
        List<Account> listAcc = [select id, Z_IdCliente__c
        						from account];
		
		Account acc1 = listAcc[0],
				acc2 = listAcc[1],
				acc3 = listAcc[2];
       	
       	WS_RicercaSediGG.Request req = new WS_RicercaSediGG.Request();
       	
       	req.IdGG = '';
       	req.Tipo = '2';
       	
       	Test.StartTest();
       	
       	WS_RicercaSediGG.RicercaSediGG(req);
       	
       	req.IdGG = '777777-001';
       	req.Tipo = '2';
       	
       	WS_RicercaSediGG.RicercaSediGG(req);

       	//req.IdGG = '111111-001';
       	req.IdGG = acc1.Z_IDCliente__c;
       	req.Tipo = '2';
       	
       	WS_RicercaSediGG.RicercaSediGG(req);
       	
       	//req.IdGG = '222222-001';
       	req.IdGG = acc2.Z_IDCliente__c;
       	req.Tipo = '2';
       
       	WS_RicercaSediGG.RicercaSediGG(req);
        
        //req.IdGG = '333333-001';
        req.IdGG = acc3.Z_IDCliente__c;
       	req.Tipo = '2'; 
        
        WS_RicercaSediGG.RicercaSediGG(req);
        
        req.IdGG = '';
       	req.Tipo = '3';
       	
       	WS_RicercaSediGG.RicercaSediGG(req);
        
        req.IdGG = '777777';
       	req.Tipo = '3';
       	
       	WS_RicercaSediGG.RicercaSediGG(req);
        
        //req.IdGG = '111111';
        req.IdGG = acc1.Z_IDCliente__c.split('-')[0];
       	req.Tipo = '3';
       	
        WS_RicercaSediGG.RicercaSediGG(req);       	
       	
       	//req.IdGG = '222222';
       	req.IdGG = acc2.Z_IDCliente__c.split('-')[0];
       	req.Tipo = '3';
       	
        WS_RicercaSediGG.RicercaSediGG(req);       	
       	
       	//req.IdGG = '333333';
       	req.IdGG = acc3.Z_IDCliente__c.split('-')[0];
       	req.Tipo = '3';
       	
      	WS_RicercaSediGG.RicercaSediGG(req);
	    						
		listAcc = [select id from Account];
	    						
	    for (Account tmp: listAcc){
	    	req.IdGG = tmp.Id;
       		req.Tipo = '1';
	    	
	    	WS_RicercaSediGG.RicercaSediGG(req);
	    	
	    }
	    
	    req.IdGG = 'XXXM0000002Gl9wIAC';
	    req.Tipo = '1';
	    
        WS_RicercaSediGG.RicercaSediGG(req);
                
       	req.IdGG = '1111-001';
	    req.Tipo = '4';
	    
	    WS_RicercaSediGG.RicercaSediGG(req);
	    
	    req.IdGG = '1112-001';
	    req.Tipo = '4';
	    
	    WS_RicercaSediGG.RicercaSediGG(req);
	    
	    req.IdGG = '2222-001';
	    req.Tipo = '4';
	    
	    WS_RicercaSediGG.RicercaSediGG(req);
	    
	    
	    req.IdGG = '3333-001';
	    req.Tipo = '4';
	    
	    WS_RicercaSediGG.RicercaSediGG(req);
	    
		Test.StopTest();
        
    }
    
	@testSetup
	static void generateData(){
		
		//Creo il cap, la nazione e il codice oggetto per l'entità account
    	Z_CAP__c cap = TestMethod_Data.createCAP();
    	insert cap;
    	
        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;

        List<Z_Codice_Oggetto__c> listCodOgg = new List<Z_Codice_Oggetto__c>();
	    
	    Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
	    listCodOgg.add(codOgg);
	    
	    //Creazione codice oggetto per codice cliente bic eSic
	    listCodOgg.add(TestMethod_data.createCodiceOggetto(CodiceClienteBicEsic.codOggName, 0));
	    
	    insert listCodOgg;
        
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
        
        TestMethod_Data.createCampaignCustomSetting();
        
        List<Account> listAcc;
       	
       	Account mytestaccount = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);  
     	mytestaccount.Name = 'Ale Test1';
       	insert mytestaccount; 
       	WFCAFGUtilities.stop = false;
       	
       	Account acc1 = [Select Id, Z_IDCliente__c From Account Where Id = :mytestaccount.Id];
       	
       	Z_Codice_Cliente_Bic_Esic__c listBicEsic = new Z_Codice_Cliente_Bic_Esic__c();
       	
       	listBicEsic.Id_Account__c = mytestaccount.Id;
       	listBicEsic.Z_Codice_Cliente_Bic__c = '111111-001';
       	listBicEsic.Z_Codice_Cliente_Esic__c = '1111-001';
       	listBicEsic.Z_Flag_Obsoleto_Esic__c = false;
       	
       	insert listBicEsic;
       	
       	listBicEsic = new Z_Codice_Cliente_Bic_Esic__c();
       	 	
       	listBicEsic.Id_Account__c = mytestaccount.Id;
       	listBicEsic.Z_Codice_Cliente_Bic__c = '111111-001';
       	listBicEsic.Z_Codice_Cliente_Esic__c = '1112-001';
       	listBicEsic.Z_Flag_Obsoleto_Esic__c = true;
       	
       	insert listBicEsic;
       	
       	mytestaccount = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);  
       	mytestaccount.Z_Macrocategoria__c = 'IQ';
		mytestaccount.Name = 'Ale Test2';
       	insert mytestaccount;
       	WFCAFGUtilities.stop = false;
       	
       	Account acc2 = [Select Id, Z_IDCliente__c From Account Where Id = :mytestaccount.Id];
       	
       	listBicEsic = new Z_Codice_Cliente_Bic_Esic__c();
       	
       	listBicEsic.Id_Account__c = mytestaccount.Id;
       	listBicEsic.Z_Codice_Cliente_Bic__c = '222222-001';
       	listBicEsic.Z_Codice_Cliente_Esic__c = '2222-001';
       	listBicEsic.Z_Flag_Obsoleto_Esic__c = false;
       	
       	insert listBicEsic;
       	
       	mytestaccount = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);  
       	mytestaccount.Name = 'Ale Test3';
       	mytestaccount.Z_Stato_Cliente__c = cost.anagClienteNonAttivo;
       	mytestaccount.Z_Macrocategoria__c = 'IQ';

       	insert mytestaccount;
       	WFCAFGUtilities.stop = false;
       	
       	Account acc3 = [Select Id, Z_IDCliente__c From Account Where Id = :mytestaccount.Id];
	}
}