//Autore:         Ettore Scudo
//Data creazione: 26/09/2016

@isTest
public class Test_lavoro_HelperClass {

    static testmethod void test1(){

		Test.startTest();

		List<Z_Progetto__c> ProjectList = [Select Id
											from Z_Progetto__c];

        for(Z_Progetto__c Project : ProjectList){
            Project.Z_Notifica_Inattivita__c = true;
            Project.Trimestre_primo_ordine__c = 'Q3 - 2025';
            Project.Z_Notifica_Inattivita__c = true;
            Project.MotivazioneSospensione__c = 'Fallimento';
        }
        
        update ProjectList;
        	
        Test.stopTest();
        
    }

    static testmethod void test2(){
        
        Test.StartTest();
        
        Z_Progetto__c prog = [select id
        						from Z_Progetto__c
        						limit 1];
        
        prog.Z_Notifica_Inattivita__c = False;
        prog.Z_Stato_dell_Opportunit__c = 'CHIUSA';
        prog.Z_Chiusura_Effettiva__c = Date.newInstance(2020, 01, 01);
        prog.Z_Completamento_Lavoro__c = 'OK';
        prog.Z_Potenziale_IE__c = 5;
		
		try{
			
			update prog;
			
		}catch(Exception e){
			
		}
        Test.stopTest();

    }

    static testmethod void test3(){

		Test.startTest();

        list<Z_Team_Azione__c> NewTeamAzList = new list<Z_Team_Azione__c>();
        
        List<Z_Progetto__c> ProjectsId = [Select Id
        									From Z_Progetto__c];
        
        User us			= TestMethod_Data.createUser();
		us.ProfileId	= Cost.PROFILE_FTC_MKT_GG;
        
        system.runAs(new User(Id=UserInfo.getUserId())){
        	
        	insert us;
        }
        
        integer size = ProjectsId.size();
        
        for(Z_Progetto__c prog: ProjectsId){
        		
	        integer ExistingTA = [Select	Count()
	        						from	Z_Team_Azione__c
	        						Where	Z_Progetto__c =: prog.Id And
	        								Z_Utente__c =: us.Id];
	        								
	        if(ExistingTA == 0){
	        	Z_Team_Azione__c NewTa = new Z_Team_Azione__c(	Z_Progetto__c			= prog.Id,
	        													Z_Utente__c				= us.Id,
	        													Z_Ruolo_Venditore__c	= 'Non Attivo');
	        	NewTeamAzList.add(NewTa);
	        }
            
        }

        for(Z_Progetto__c pp : ProjectsId){
        	
            pp.Trimestre_primo_ordine__c = 'Q3 - 2025';
        }
        
        update ProjectsId;
        
		insert NewTeamAzList;
		
        Test.stopTest();

    }
    
    @testSetup
    static void generateData(){
    	
    	system.runAs(new User(Id=userInfo.getUserId())){
    		
    		Utility__c utCS = TestMethod_Data.createUtilityCS();
    		insert utCS;
    		
    		UserPermission__c upCS = TestMethod_Data.createUserPermissionCS();
    		upCS.BypassInactiveContact__c = true; 
    		insert upCS;
    	}
    	
    	// Evito di testare i trigger Lavoro_follow_postFeedItem e Lavoro_InactiveNotification alzando un flag
        Util_LavoroCantiere.Block = True;

        //Creazione Account
        //Creazione nazione
        Z_Nazione__c nazione = TestMethod_Data.createNazione();
        insert nazione;

        Z_CAP__c cap    = TestMethod_Data.createCAP();
        insert cap;

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        TestMethod_Data.createCampaignCustomSetting();

        List<Account> listAcc = new List<Account>();
        
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        listAcc.add(acc);        
        insert listAcc;
        WFCAFGUtilities.stop = false;

        Z_Progetto__c prg = TestMethod_Data.createProgetto(acc,cap, nazione);
        insert prg;
        
    }
}