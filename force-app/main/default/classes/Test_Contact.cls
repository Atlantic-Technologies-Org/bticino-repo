@isTest
public class Test_Contact {

	//07/12/2011: ABorsani: creato metodo
	/*static testMethod void Contact_BI_BU_Valorizza_Campi(){
		
	    //Creazione cliente e impostazione alcuni campi
	    Account acc = TestMethod_Data.createAccount();
	    acc.Z_Region__c='01';
	    acc.Z_Stato_Fatt__c = true;
	    insert acc;
	    WFCAFGUtilities.stop = false;
	    
	    //Aggiungo un contatto
	    Contact c = TestMethod_Data.creaContact();
	    c.Z_MacroCat__c  =  acc.Z_MacroCat__c;  //29/02/2016 - Rotatori - Aggiunto per Regola di Convalida: "Congruenza_Macrocategoria"
	    c.AccountId = acc.Id;
	    insert c;
	    
		WFCAFGUtilities.stop = false;
	    
		c.FirstName = 'TestFNameNew';
		c.LastName = 'TestLNameNew';
		c.Z_PIVA_UE__c = 'UE123456';
		update c;
	    
	    WFCAFGUtilities.stop = false;
	    
	    //Creazione account CAT
	    Account accCAT = TestMethod_Data.createAccount();
	    accCat.Name = 'Test acc name CAT';
	    accCAT.Z_Region__c='01';
	    //accCAT.Z_Macrocategoria__c = Cost.MACROCAT_CAT;
        accCAT.Z_Macrocategoria__c = Cost.MACROCAT_IQ;
	    accCat.Z_Codice_Servizi__c = '-12345';
	    accCat.Z_Stato_Fatt__c = true;
	    insert accCAT;
	    WFCAFGUtilities.stop = false;
	    
	    //Creazione contatto account CAT
	    Contact contactCAT = c.clone(false);
	    contactCAT.accountId = accCat.Id;
	    contactCAT.LastName  =  contactCAT.LastName + '_1';
	    contactCAT.Z_MacroCat__c  =  accCat.Z_MacroCat__c;  //29/02/2016 - Rotatori - Aggiunto per Regola di Convalida: "Congruenza_Macrocategoria"
	    insert contactCAT;
	    WFCAFGUtilities.stop = false;
	    
	    //Spostamento contatto su account non CAT
	    contactCAT.AccountId = acc.Id;
	    contactCAT.Z_PIVA_WEB__c = 'WEB654321';
	    update contactCAT;
	    WFCAFGUtilities.stop = false;
	    
	    //Creazione contatto account  per Richiesta Cancellazione
	    Contact contactELI = c.clone(false);
	    contactELI.accountId = accCat.Id;
	    contactELI.LastName = contactCAT.LastName + '_2';
	    contactELI.Z_MacroCat__c = accCat.Z_MacroCat__c;    //29/02/2016 - Rotatori - Aggiunto per Regola di Convalida: "Congruenza_Macrocategoria"
	    contactELI.Z_Stato_Nominativo__c = 'Attivo';
	    contactELI.Z_RicEli_Motivo__c = '';
	    insert contactELI;
	    WFCAFGUtilities.stop = false;
	            
	    try {
	        contactELI.Z_Stato_Nominativo__c = 'Richiesta Eliminazione';
	        contactELI.Z_RicEli_Motivo__c = 'Non Definito';
	        update contactELI;
	    } catch ( exception e) {}
	    
	    WFCAFGUtilities.stop = false; 
	    
	    try {
	        contactELI.Z_Stato_Nominativo__c = 'Richiesta Eliminazione';
	        contactELI.Z_RicEli_Motivo__c = 'Pensionato';
	        update contactELI;
		} catch ( exception e) {}   
	  	WFCAFGUtilities.stop = false;
    
	}*/
	
	//Copre metodo Contatto.Normalizza
	static testMethod void Test_Normalizza(){
		
		//Creazione cliente e impostazione alcuni campi
	    Account acc = TestMethod_Data.createAccount();
	    acc.Z_Region__c='01';
	    acc.Z_Stato_Fatt__c = true;
	    insert acc;
	    WFCAFGUtilities.stop = false;
	    
	    //Aggiungo un contatto
	    Contact c = TestMethod_Data.creaContact();
	    c.Z_MacroCat__c  =  acc.Z_MacroCat__c;  //29/02/2016 - Rotatori - Aggiunto per Regola di Convalida: "Congruenza_Macrocategoria"
	    c.AccountId 		= acc.Id;
	    c.Z_Telefono__c 	= 'myTel';
	    c.Z_Cellulare__c 	= 'myCell';
	    c.Phone				= 'myPhone';
	    c.MobilePhone		= 'myMobile Phone';
	    c.MailingCity		= acc.BillingCity;
	    c.MailingState		= acc.BillingState;
	    insert c;
	}
	
	//Copre metodo Contatto.CheckPortalUser
	static testMethod void Test_CheckPortalUser(){
		
		//Creazione cliente e impostazione alcuni campi
	    Account acc = TestMethod_Data.createAccount();
	    acc.Z_Region__c='01';
	    acc.Z_Stato_Fatt__c = true;
	    insert acc;
	    WFCAFGUtilities.stop = false;
	    
	    //Aggiungo un contatto
	    Contact c = TestMethod_Data.creaContact();
	    c.Z_MacroCat__c  =  acc.Z_MacroCat__c;  //29/02/2016 - Rotatori - Aggiunto per Regola di Convalida: "Congruenza_Macrocategoria"
	    c.AccountId 		= acc.Id;
	    c.Z_Telefono__c 	= 'myTel';
	    c.Z_Cellulare__c 	= 'myCell';
	    c.Phone				= 'myPhone';
	    c.MobilePhone		= 'myMobile Phone';
	    c.MailingCity		= acc.BillingCity;
	    c.MailingState		= acc.BillingState;
	    insert c;
	    WFCAFGUtilities.stop = false;
	    
	    Test.StartTest();
	    
	    //Creazione contatto secondario
	    Contact conSec 			= TestMethod_Data.creaContact();
	    conSec.FirstName		= 'My Sec First Name';
	    conSec.LastName			= 'My Sec Last Name';
	    conSec.Z_MacroCat__c  	= acc.Z_MacroCat__c;
	    conSec.AccountId 		= acc.Id;
		WFCAFGUtilities.stop 	= false;
	    insert conSec;
	    
	    //Creazione Portal User
		Z_PortalUser__c  pu = TestMethod_Data.createPortalUser(conSec.Id,null);
		pu.Z_isEnabled__c = true;
		insert pu;
	
		try{
			
			delete conSec;
			
			system.assert(false,'Il lead è associato ad una portal user attiva: deve generarsi un\'eccezione');
			
		}catch(Exception e){
			
			system.assert(true,'Eccezione generata per presenza portal user associata attiva sul lead');
		}
		
		Test.stopTest();
	}
	
	//Copre metodo Contatto.PrivacyHandler per campagna email
	static testMethod void Test_PrivacyHandler_OK_CampEmail(){
		
		Test.StartTest();
		
		Campaign__c campCS = [select id, NomeCartaceo__c, NomeEmail__c
								from Campaign__c
								limit 1];
		
		//Creazione campagne privacy			
		Date dtToday = date.today();
		integer year = dtToday.year();
		
		//Creazione campagna privacy cartacea ed email
		Campaign campCart 	= TestMethod_Data.createCampaign();
		campCart.Name 		= campCS.NomeCartaceo__c+' - '+year;
		
		Campaign campEmail 	= TestMethod_Data.createCampaign();
		campEmail.Name 		= campCS.NomeEmail__c+' - '+year;
		
		insert new List<Campaign>{campCart, campEmail};
		
		//Creazione cliente e impostazione alcuni campi
	    Account acc = TestMethod_Data.createAccount();
	    acc.Z_Region__c='01';
	    acc.Z_Stato_Fatt__c = true;
	    insert acc;
	    WFCAFGUtilities.stop = false;
	    
	    //Aggiungo un contatto
	    Contact c = TestMethod_Data.creaContact();
	    c.Z_MacroCat__c  =  acc.Z_MacroCat__c;  //29/02/2016 - Rotatori - Aggiunto per Regola di Convalida: "Congruenza_Macrocategoria"
	    c.AccountId 		= acc.Id;
	    c.Z_Telefono__c 	= 'myTel';
	    c.Z_Cellulare__c 	= 'myCell';
	    c.Phone				= 'myPhone';
	    c.MobilePhone		= 'myMobile Phone';
	    c.MailingCity		= acc.BillingCity;
	    c.MailingState		= acc.BillingState;
	    c.email				= 'myEmail@test.org';
	    insert c;
	    
	    List<CampaignMember> listCM = [select id, Z_StopSendPrivacy__c
	    								from CampaignMember
	    								where CampaignId=:campEmail.Id and ContactId=:c.Id];
	    system.assert(!listCM.isEmpty(), 'Il membro campagna email per la privacy deve esistere');
	    system.assert(!listCM[0].Z_StopSendPrivacy__c, 'Il membro campagna NON deve avere il campo Z_StopSendPrivacy__c spuntato');
	    
	    Test.stopTest();
	}
	
	//Copre metodo Contatto.PrivacyHandler per campagna cartacea
	static testMethod void Test_PrivacyHandler_OK_CampCart(){
		
		Test.StartTest();
		
		Campaign__c campCS = [select id, NomeCartaceo__c, NomeEmail__c
								from Campaign__c
								limit 1];
		
		//Creazione campagne privacy			
		Date dtToday = date.today();
		integer year = dtToday.year();
		
		//Creazione campagna privacy cartacea ed email
		Campaign campCart 	= TestMethod_Data.createCampaign();
		campCart.Name 		= campCS.NomeCartaceo__c+' - '+year;
		
		Campaign campEmail 	= TestMethod_Data.createCampaign();
		campEmail.Name 		= campCS.NomeEmail__c+' - '+year;
		
		insert new List<Campaign>{campCart, campEmail};
		
		//Creazione cliente e impostazione alcuni campi
	    Account acc = TestMethod_Data.createAccount();
	    acc.Z_Region__c='01';
	    acc.Z_Stato_Fatt__c = true;
	    insert acc;
	    WFCAFGUtilities.stop = false;
	    
	    //Aggiungo un contatto SENZA email
	    Contact c = TestMethod_Data.creaContact();
	    c.Z_MacroCat__c  =  acc.Z_MacroCat__c;  //29/02/2016 - Rotatori - Aggiunto per Regola di Convalida: "Congruenza_Macrocategoria"
	    c.AccountId 		= acc.Id;
	    c.Z_Telefono__c 	= 'myTel';
	    c.Z_Cellulare__c 	= 'myCell';
	    c.Phone				= 'myPhone';
	    c.MobilePhone		= 'myMobile Phone';
	    c.MailingCity		= acc.BillingCity;
	    c.MailingState		= acc.BillingState;
	    c.email				= null;
	    insert c;
	    
	    List<CampaignMember> listCM = [select id, Z_StopSendPrivacy__c
	    								from CampaignMember
	    								where CampaignId=:campCart.Id and ContactId=:c.Id];
	    system.assert(!listCM.isEmpty(), 'Il membro campagna cartacea per la privacy deve esistere');
	    system.assert(!listCM[0].Z_StopSendPrivacy__c, 'Il membro campagna NON deve avere il campo Z_StopSendPrivacy__c spuntato');
	    
	    Test.stopTest();
	}
	
	//Copre metodo Contatto.PrivacyHandler per campagna cartacea, simulando l'inserimento
	//del nominativo dalla pagina di creazione del cliente
	static testMethod void Test_PrivacyHandler_OK_CampCartWizard(){
		
		Test.StartTest();
		
		Campaign__c campCS = [select id, NomeCartaceo__c, NomeEmail__c
								from Campaign__c
								limit 1];
		
		//Creazione campagne privacy			
		Date dtToday = date.today();
		integer year = dtToday.year();
		
		//Creazione campagna privacy cartacea ed email
		Campaign campCart 	= TestMethod_Data.createCampaign();
		campCart.Name 		= campCS.NomeCartaceo__c+' - '+year;
		
		Campaign campEmail 	= TestMethod_Data.createCampaign();
		campEmail.Name 		= campCS.NomeEmail__c+' - '+year;
		
		insert new List<Campaign>{campCart, campEmail};
		
		//Creazione cliente e impostazione alcuni campi ESCLUDENDO l'email
	    Account acc = TestMethod_Data.createAccount();
	    acc.Z_Region__c='01';
	    acc.Z_Stato_Fatt__c = true;
	    acc.Z_Posta_Elettronica__c = null;
	    insert acc;
	    WFCAFGUtilities.stop = false;
	    
	    //Aggiungo un contatto SENZA email
	    Contact c = TestMethod_Data.creaContact();
	    c.Z_MacroCat__c  =  acc.Z_MacroCat__c;  //29/02/2016 - Rotatori - Aggiunto per Regola di Convalida: "Congruenza_Macrocategoria"
	    c.AccountId 		= acc.Id;
	    c.Z_Telefono__c 	= 'myTel';
	    c.Z_Cellulare__c 	= 'myCell';
	    c.Phone				= 'myPhone';
	    c.MobilePhone		= 'myMobile Phone';
	    c.MailingCity		= acc.BillingCity;
	    c.MailingState		= acc.BillingState;
	    
	    //Imposto la variabile statica
	    VariabiliStatiche.runPrivacyWizard = true;
	    insert c;
	    
	    List<CampaignMember> listCM = [select id, Z_StopSendPrivacy__c
	    								from CampaignMember
	    								where CampaignId=:campCart.Id and ContactId=:c.Id];
	    system.assert(!listCM.isEmpty(), 'Il membro campagna cartacea per la privacy deve esistere');
	    system.assert(!listCM[0].Z_StopSendPrivacy__c, 'Il membro campagna NON deve avere il campo Z_StopSendPrivacy__c spuntato');
	    
	    Test.stopTest();
	}
	
	//Copre metodo Contatto.PrivacyHandler per campagna email, simulando l'inserimento
	//del nominativo dalla pagina di creazione del cliente
	static testMethod void Test_PrivacyHandler_OK_CampEmailWizard(){
		
		Test.StartTest();
		
		Campaign__c campCS = [select id, NomeCartaceo__c, NomeEmail__c
								from Campaign__c
								limit 1];
		
		//Creazione campagne privacy			
		Date dtToday = date.today();
		integer year = dtToday.year();
		
		//Creazione campagna privacy cartacea ed email
		Campaign campCart 	= TestMethod_Data.createCampaign();
		campCart.Name 		= campCS.NomeCartaceo__c+' - '+year;
		
		Campaign campEmail 	= TestMethod_Data.createCampaign();
		campEmail.Name 		= campCS.NomeEmail__c+' - '+year;
		
		insert new List<Campaign>{campCart, campEmail};
		
		//Creazione cliente e impostazione alcuni campi IMPOSTANDO l'email
	    Account acc = TestMethod_Data.createAccount();
	    acc.Z_Region__c='01';
	    acc.Z_Stato_Fatt__c = true;
	    acc.Z_Posta_Elettronica__c = 'myFakeEmail@test.org';
	    insert acc;
	    WFCAFGUtilities.stop = false;
	    
	    //Aggiungo un contatto SENZA email
	    Contact c = TestMethod_Data.creaContact();
	    c.Z_MacroCat__c  =  acc.Z_MacroCat__c;  //29/02/2016 - Rotatori - Aggiunto per Regola di Convalida: "Congruenza_Macrocategoria"
	    c.AccountId 		= acc.Id;
	    c.Z_Telefono__c 	= 'myTel';
	    c.Z_Cellulare__c 	= 'myCell';
	    c.Phone				= 'myPhone';
	    c.MobilePhone		= 'myMobile Phone';
	    c.MailingCity		= acc.BillingCity;
	    c.MailingState		= acc.BillingState;
	    
	    //Imposto la variabile statica
	    VariabiliStatiche.runPrivacyWizard = true;
	    insert c;
	    
	    List<CampaignMember> listCM = [select id, Z_StopSendPrivacy__c
	    								from CampaignMember
	    								where CampaignId=:campEmail.Id and ContactId=:c.Id];
	    system.assert(!listCM.isEmpty(), 'Il membro campagna email per la privacy deve esistere');
	    system.assert(!listCM[0].Z_StopSendPrivacy__c, 'Il membro campagna NON deve avere il campo Z_StopSendPrivacy__c spuntato');
	    
	    Test.stopTest();
	}
	
	//Copre metodo Contatto.PrivacyHandler per assenza campagne privacy
	static testMethod void Test_PrivacyHandler_Fail(){
		
		Test.StartTest();
		
		//Creazione cliente e impostazione alcuni campi
	    Account acc = TestMethod_Data.createAccount();
	    acc.Z_Region__c='01';
	    acc.Z_Stato_Fatt__c = true;
	    insert acc;
	    WFCAFGUtilities.stop = false;
	    
	    //Aggiungo un contatto
	    Contact c = TestMethod_Data.creaContact();
	    c.Z_MacroCat__c  =  acc.Z_MacroCat__c;  //29/02/2016 - Rotatori - Aggiunto per Regola di Convalida: "Congruenza_Macrocategoria"
	    c.AccountId 		= acc.Id;
	    c.Z_Telefono__c 	= 'myTel';
	    c.Z_Cellulare__c 	= 'myCell';
	    c.Phone				= 'myPhone';
	    c.MobilePhone		= 'myMobile Phone';
	    c.MailingCity		= acc.BillingCity;
	    c.MailingState		= acc.BillingState;
	    c.email				= 'myEmail@test.org';
	    insert c;
	    
	    Test.stopTest();
	}
	
	//Copre metodo Contatto.PrivacyHandler per CRM-898: Doppio invio mail in caso di conversione lead-nominativo
	static testMethod void Test_PrivacyHandler_NoSendPrivacy(){
		
		Test.StartTest();
		
		Campaign__c campCS = [select id, NomeCartaceo__c, NomeEmail__c
								from Campaign__c
								limit 1];
		
		//Creazione campagne privacy			
		Date dtToday = date.today();
		integer year = dtToday.year();
		
		//Creazione campagna privacy cartacea ed email
		Campaign campCart 	= TestMethod_Data.createCampaign();
		campCart.Name 		= campCS.NomeCartaceo__c+' - '+year;
		
		Campaign campEmail 	= TestMethod_Data.createCampaign();
		campEmail.Name 		= campCS.NomeEmail__c+' - '+year;
		
		insert new List<Campaign>{campCart, campEmail};
		
		//Creazione cliente e impostazione alcuni campi
	    Account acc = TestMethod_Data.createAccount();
	    acc.Z_Region__c='01';
	    acc.Z_Stato_Fatt__c = true;
	    insert acc;
	    WFCAFGUtilities.stop = false;
	    
	    //Aggiungo un contatto
	    Contact c = TestMethod_Data.creaContact();
	    c.Z_MacroCat__c  =  acc.Z_MacroCat__c;  //29/02/2016 - Rotatori - Aggiunto per Regola di Convalida: "Congruenza_Macrocategoria"
	    c.AccountId 		= acc.Id;
	    c.Z_Telefono__c 	= 'myTel';
	    c.Z_Cellulare__c 	= 'myCell';
	    c.Phone				= 'myPhone';
	    c.MobilePhone		= 'myMobile Phone';
	    c.MailingCity		= acc.BillingCity;
	    c.MailingState		= acc.BillingState;
	    c.email				= 'myEmail@test.org';
	    //Impostazione campo Z_StopSendPrivacy__c per blocco invio
	    c.Z_StopSendPrivacy__c = true;
	    insert c;
	    
	    List<CampaignMember> listCM = [select id, Z_StopSendPrivacy__c
	    								from CampaignMember
	    								where CampaignId=:campEmail.Id and ContactId=:c.Id];
	    system.assert(!listCM.isEmpty(), 'Il membro campagna email per la privacy deve esistere');
	    system.assert(listCM[0].Z_StopSendPrivacy__c, 'Il membro campagna deve avere il campo Z_StopSendPrivacy__c spuntato');
	    
	    Test.stopTest();
	}
  
	// 07/12/2011:ABorsani: questo test verifica solo i metodi
	//             - checkCSContatto
	//             - checkCodiceServiziByMacrocategoria
	//            perché il resto della classe viene coperta da
	//            altri metodi di test
	static testMethod void CodiceServizi(){
    
		//Creazione cliente e impostazione alcuni campi
		Account acc = TestMethod_Data.createAccount();
		acc.Z_Region__c='01';
		acc.Z_Stato_Fatt__c = true;
		insert acc;
		WFCAFGUtilities.stop = false;
		
		//Creazione cliente e impostazione alcuni campi
		Account acc2 = TestMethod_Data.createAccount();
		acc2.Name = 'acc2';
		acc2.Z_Region__c='01';
		acc2.Z_Stato_Fatt__c = true;
		insert acc2;
		WFCAFGUtilities.stop = false;
		
		//Aggiungo un contatto
		Contact con = TestMethod_Data.creaContact();
		con.Z_MacroCat__c  =  acc.Z_MacroCat__c;  //29/02/2016 - Rotatori - Aggiunto per Regola di Convalida: "Congruenza_Macrocategoria"
		con.AccountId = acc.Id;
		insert con;
		WFCAFGUtilities.stop = false;
		
		//Creazione account CAT
		Account accCAT = TestMethod_Data.createAccount();
		accCat.Name = 'Test acc name CAT';
		accCAT.Z_Region__c='01';
        //accCAT.Z_Macrocategoria__c = Cost.MACROCAT_CAT;
        accCAT.Z_Macrocategoria__c = Cost.MACROCAT_IQ;
		accCat.Z_Codice_Servizi__c = '-12345';
		accCat.Z_Stato_Fatt__c = true;
		insert accCAT;
		WFCAFGUtilities.stop = false;
		
		//Creazione account CAT
		Account accCAT2 = TestMethod_Data.createAccount();
		accCat2.Name = 'Test acc name CAT 2';
		accCAT2.Z_Region__c='01';
        //accCat2.Z_Macrocategoria__c = Cost.MACROCAT_CAT;
        accCat2.Z_Macrocategoria__c = Cost.MACROCAT_IQ;
		accCat2.Z_Codice_Servizi__c = '-12345';
		accCat2.Z_Stato_Fatt__c = true;
		insert accCAT2;
		WFCAFGUtilities.stop = false;
		
		Test.startTest();
		
		CodiceServizi.checkCSContatto(accCat, acc, con);
		
		CodiceServizi.checkCSContatto(acc, accCat, con);
		
		CodiceServizi.checkCSContatto(accCat, accCat2, con);
		
		CodiceServizi.checkCSContatto(acc, acc2, con);
		
		//Simulazione creazione contatto dalla pagina VF dei clienti
		
		VariabiliStatiche.selMacroCatAcc = Cost.MACROCAT_AGE;  //Caso AGE o CAT
		
		CodiceServizi.checkCSContatto(accCat, null, con);
		
		VariabiliStatiche.selMacroCatAcc = Cost.MACROCAT_EU;  //Altre macrocatgorie
		
		CodiceServizi.checkCSContatto(accCat, null, con);
		
		//Simulazione creazione contatto dall'interfaccia SF
		VariabiliStatiche.selMacroCatAcc = null;
		CodiceServizi.checkCSContatto(accCat, null, con);
		
		//Copertura rimanente altri metodi
		CodiceServizi.checkCodiceServiziByMacrocategoria(acc,accCat);
		CodiceServizi.checkCodiceServiziByMacrocategoria(accCat,acc);
		
		Test.stopTest();
	}
  
	@testSetup
	static void generateData(){
    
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
		
		//18/07/2018:ABorsani: commentato dopo rilascio CRM-1073: nuova org vendita
		//GestioneParcoClienti__c gpc = new GestioneParcoClienti__c();
		//gpc.flag_disattiva_trigger_e_reg_conv__c = true;
		//insert gpc;
		//
		
		//Inserimento custom setting email
		Email__c emCS = TestMethod_Data.createEmailCustomSetting();
		emCS.MailErrInvioPrivacy__c = emTempl.developerName;
		update emCS;
	}
  
}