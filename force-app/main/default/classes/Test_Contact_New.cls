@isTest
private class Test_Contact_New {

	//26/02/2013:ABorsani: creato metodo di test
	// Copre classe 
	//				Contact
	//				Normalization
	//	Trigger		Contact
	//
	static testMethod void Normalizzazione(){
		
		//Creazione nuovo utente
		User us = TestMethod_Data.createUser();
		us.profileId = UserInfo.getProfileId();
		
		system.runAs(us){
		
			//Creo il cap, la nazione e il codice oggetto per l'entità account
		    Z_CAP__c cap = TestMethod_Data.createCAP();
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
		
		//Creazione account
		Account acc = TestMethod_Data.createAccount();
		insert acc;
		WFCAFGUtilities.stop = false;
		
		//Recupero il codice servizi dell'account
		acc = [select id, Z_Codice_Servizi__c,Z_MacroCat__c from Account where id=:acc.Id];
		
		//Creazione di due contatti con la stessa email
		List<Contact> listCon = new List<Contact>();
		for(integer i=0;i<2;i++)
			listCon.add(new Contact(AccountId=acc.Id, Z_Nominativo_Principale__c=false,
									Email='same@email.it', firstName='firstName'+i,
									lastName='lastName'+i, 
									Z_Codice_Servizi_Contatto__c=acc.Z_Codice_Servizi__c,
									Z_MacroCat__c = acc.Z_MacroCat__c));//01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact	
		
		insert listCon;
		WFCAFGUtilities.stop = false;
		VariabiliStatiche.runNormalizzaContatto = false;
		
		//Pulizia campi normalizzati sui contatti
		
		//25/05/2017:ABorsani:aggiunta per CRM-634-Flag Principale - Impostare a false in fase di creazione contatto
		listCon = [select Z_FirstNameNorm__c, Z_LastNameNorm__c, Z_MacroCat__c
					from Contact
					where id in :listCon];
		//
		
		for(Contact con :listCon){
			con.Z_FirstNameNorm__c 	= null;
			con.Z_LastNameNorm__c 	= null;
			con.Z_MacroCat__c 		= acc.Z_MacroCat__c;
		}
		update listCon;
		
		WFCAFGUtilities.stop = false;
		VariabiliStatiche.runNormalizzaContatto = false;
		
		for(Contact con :listCon){
			con.Z_FirstNameNorm__c 	= '1';
			con.Z_LastNameNorm__c 	= '2';
			con.Z_MacroCat__c 		= acc.Z_MacroCat__c;
		}
		update listCon;
		
		WFCAFGUtilities.stop = false;
		VariabiliStatiche.runNormalizzaContatto = false;
	}
}