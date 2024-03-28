@isTest
public class Test_trasferisciClientiRegionFTC {
    
    static String[] ruoli = new String[] {'RVM-M1','FTC-GG-M1','SEG-M1','KAU-PR','DCI'};
    
    static String email = TestMethod_Data.createUser().email;
    
    static testmethod void trasf_ClientiRegion_FTC(){
        
        Test.startTest();
        //25/05/2010:ABorsani: rimosso ruolo DIY perchè l'utente è disattivato
        //String[] ruoli = new String[] {'RM-R01','FTC-GG-R01','DIY','SEG-R01','FTC-KAP','DCI'};
        //String[] ruoli = new String[] {'RM-R01','FTC-GG-R01','SEG-R01','FTC-KAP','DCI'};
        //
        //User rm=[select Name,UserName from User where isActive = true AND UserRole.Name ='RM-R01' limit 1];

        User rm=[select Name,UserName
        		from User
        		where isActive = true AND
        				UserRole.Name ='RVM-M1' AND
        				email= :email
        		limit 1];

        for (String ruolo : ruoli)
        {
            User u = [select Name,UserName
            			from User
            			where isActive = true AND
            					UserRole.Name = :ruolo AND
            					email= :email
            			limit 1];

            System.runAs(u)
            {
                // Creo l'istanza per coprire il costruttore
                trasferisciClientiRegionFTC tcrf = new trasferisciClientiRegionFTC();
            }
        }

        System.runAs(rm) // come RM
        {
            // Creo l'istanza per coprire il costruttore
            System.debug([select id, name, billingCity, billingState, Z_IDCliente__c, Z_Macrocategoria__c, Z_Sede_Principale__c, Owner.LastName,Owner.FirstName, Owner.Alias FROM Account] );
            trasferisciClientiRegionFTC tcrf = new trasferisciClientiRegionFTC();
            tcrf.provincia = 'VA';
            tcrf.citta = 'Varese';
            tcrf.codCli = '';
            tcrf.ragSoc = 'Test acc name';
            tcrf.rm_id = [SELECT Id FROM User WHERE Name = 'BT ATLANTIC'].Id;
            tcrf.getAccountWrappers();

            // Richiamo il metodo che valorizza le select
            tcrf.getFTC();
            tcrf.getAree();

            // Simulo la selezione del FTC da parte del RM
            tcrf.selFTC = '005200000019Ndy'; // Davide Bernardi - FTC-MKT-R01

            // Simulo la selezione di un territorio
            tcrf.selProv = '04T200000008uLx'; // R01-PMN-Torino-TO

            // A questo punto il codice preleva i clienti della region filtrandoli in base ai seguenti valori
            tcrf.ragSoc = 'elc';
            tcrf.codCli = '';
            tcrf.provincia = '';
            tcrf.citta = '';
            tcrf.getAccountWrappers();

            // A questo punto il codice preleva i clienti della region filtrandoli in base ai seguenti valori
            tcrf.ragSoc = '';
            tcrf.getAccountWrappers();

            // Cambio titolare
            tcrf.changeOwner();

            // Altri metodi e variabili
            String name = tcrf.selFTC_Name;
            String provName = tcrf.selProv_Name;
            Boolean no_rec = tcrf.no_records;

            // Questo sempre per ultimo
            tcrf.cancel();
            
             // A questo punto il codice preleva i clienti della region filtrandoli in base ai seguenti valori
            tcrf.ragSoc = 'elc';
            tcrf.selProv=null;
            tcrf.getAccountWrappers();

            // Simulo l'assegnazione di un cliente al FTC e cambio il titolare
            //tcrf.list_acc_wrapper[0].is_selected = true;
            //tcrf.changeOwner();
            
            //Eseguo delle operazioni per coprire ulteriormente il codice
            tcrf.selFTC=null;
            name=tcrf.selFTC_Name;
            provName = tcrf.selProv_Name;
        }
        
        Test.stopTest();
    }

	@testSetup
	static void generateData(){
		
		system.runAs(new User(id=UserInfo.getUserId())){
			
			List<User> listUS = new List<User>();
			User us;
			
			for(UserRole ur: [select id, Name
								from UserRole
								where name in :ruoli]){
			
				us 				= TestMethod_Data.createUser();
				us.UserRoleId 	= ur.Id;
				us.ProfileId 	= userInfo.getProfileId();
				listUS.add(us);
			}
			
			insert listUS;
		
		}
		
		//Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;
        
        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;
        
        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
    
		Server__c servCS = TestMethod_Data.createServerCS();
   		insert servCS;
    
		//Creazione custom setting per escludere campagna privacy contatto
		TestMethod_Data.createCampaignCustomSetting();
		
		Emailtemplate emTempl;
		
		system.runAs(new User(Id=userInfo.getUserId())){
			//creazione email template
			emTempl = TestMethod_Data.createEmailTemplate('MyFakeDevName');
			insert emTempl;
		}
		
		//Inserimento custom setting email
		Email__c emCS = TestMethod_Data.createEmailCustomSetting();
		emCS.MailErrInvioPrivacy__c = emTempl.developerName;
		update emCS;
        
        //Generazione custom setting per trigger intervento_AU_Approvazione
    	TestMethod_Data.createUtilityCustomSetting();
    	
    	//Creazione cliente installatore
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert acc;
    	WFCAFGUtilities.stop = false;
	}
}