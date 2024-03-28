@isTest
private class Test_DDT {

	//Copre il trigger DDT
    static testMethod void Test_DDT(){
		
		//Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;
        
        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;
        
        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
        
		//Generazione account partner
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert acc;
        
        //Forzatura id Cliente affinché sia cliente BT
        acc.Z_IdCliente__c = Cost.IDClienteBT;
        update acc;
    	
    	//Generazione custom setting campagna privacy per contatto
    	TestMethod_Data.createCampaignCustomSetting();
    	
    	Contact con	= TestMethod_Data.creaContact();
    	con.AccountId	= acc.Id;
    	con.Email		= 'test@email.com';
    	con.Z_MacroCat__c = acc.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
    	insert con;
    	
    	DDTCost__c ddtCS = TestMethod_Data.createDDTCustomSetting();
    	insert ddtCS;
    	
    	User us			= TestMethod_Data.createUser();
        us.ProfileId	= TestMethod_Data.getProfile_CATResponsabile().Id;
    	us.ContactId	= con.Id;
    	us.Z_CAT_Titolare__c= true;
		
		RecordType rtDDT_UPS=[Select Id 
						  from RecordType 
						  where DeveloperName=:Cost.DDT_TIPO_UPS AND SobjectType ='Z_DDT__c'];
		
		system.runAs(us){
			
			//Creazione DDT UPS
			Z_DDT__c ddt = Test_CreazioneIntervento.creaDDT();
			ddt.RecordTypeId = rtDDT_UPS.Id;
			insert ddt;
			
			//Creazione riga DDT con flag non reintegrabile
			Z_RigaDDT__c rigaDDt = Test_CreazioneIntervento.creaRigaDDT();
			rigaDDt.Z_DDT__c 				= ddt.Id;
			rigaDDT.Z_NonReintegrabile__c 	= true;
			insert rigaDDT;
			
			//Tentativo di chiusura senza aver specificato il destinatario del cliente BT
			ddt.Z_Stato__c = Cost.DDT_STAGE_CHIUSO;
			try{
				update ddt;
			}catch(Exception e){}
			
			//Aggiornamento custom setting con email contatto
			ddtCS.Z_EmailDestUPS__c 	= con.Email;
			ddtCS.Z_EmailNonReint__c 	= con.Email;
			update ddtCS;
			
			update ddt;		
		}
	}
	
}