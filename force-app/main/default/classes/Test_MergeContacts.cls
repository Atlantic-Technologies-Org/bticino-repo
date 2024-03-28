@istest
public class Test_MergeContacts {
		
   @isTest public static void test1(){
        VariabiliStatiche.runCreazioneNominativoWeb = true;
       	VariabiliStatiche.stopAccountDuplicateCheck = false;
        // Variabili utili alla creazione degli account
		Z_CAP__c cap = null;
		Z_Nazione__c nazione = null;
		Z_Codice_Oggetto__c codOgg = null;
		Codice_Servizi__c codServCS = null;
       
       
        //Account ; 
		cap = TestMethod_Data.createCAP();
		insert cap;
		nazione = TestMethod_data.createNazione();
		insert nazione;
		codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
		insert codOgg;
		codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
		insert codServCS;
		Account a1 = TestMethod_Data.createAccount();
		a1.Z_IDCliente__c = '666-001';        
		insert a1;
        insert new Z_Qualifica_Contatto__c(Name = 'ALTRO');
        contact cont1 = TestMethod_Data.createNom(a1);
        contact cont2 = TestMethod_Data.createNom(a1);
        cont2.firstname = 'test';
        cont2.lastname = 'test';
       	cont2.Z_ReferenteOriginale__c = cont1.Id;
       	cont1.Z_ReferenteOriginale__c = cont2.Id;
        insert cont2;
        insert cont1;
        Campaign camp = TestMethod_Data.createCampaign();
        insert camp;
        campaignMember memb = new campaignMember();
        //campaignMember memb2 = new campaignMember();
        memb.contactid = cont2.Id;
        memb.campaignId = camp.Id;
        memb.Status = 'Da inviare';
        //memb2.contactid = Cont2.Id;
        //memb2.campaignId = camp.Id;
        //memb2.Status = 'Da inviare';
        insert memb;
        Case caso = TestMethod_Data.createCase();
        caso.contactId = cont2.Id;
        insert caso;
        //insert memb2;
       //Custom Settings per le email
        Utility__c Ut = new utility__c();
        Ut.Email_Errori_Merge__c = 'escudo@atlantic-technologies.com';
        insert Ut;
       
       //Edit Escudo 29/01/18 aggiunto CS per creare caso
       	UserPermission__c Up = new UserPermission__c();
        Up.Merge_Crea_Caso__c = true;
        insert Up;
        Test.startTest();
        
		//CONTROLLI PRELIMINARI
		// Primo parametro nullo
		PageReference pageRef = Page.MergeContactsPage;
		Test.setCurrentPage(pageRef);
		MergeContacts mc = new MergeContacts();
		ApexPages.currentPage().getParameters().put('con1',null);
		ApexPages.currentPage().getParameters().put('con2', null);
		mc = new MergeContacts(); 
        
       // Secondo parametro nullo
		ApexPages.currentPage().getParameters().put('con1', cont1.Id);
		ApexPages.currentPage().getParameters().put('con2', null);
		mc = new MergeContacts(); 
       
       // Primo parametro errato
		ApexPages.currentPage().getParameters().put('con1', a1.Id);
		ApexPages.currentPage().getParameters().put('con2', cont2.Id);
		mc = new MergeContacts(); 
       
       	// Secondo parametro errato
		ApexPages.currentPage().getParameters().put('con1', cont1.Id);
		ApexPages.currentPage().getParameters().put('con2', a1.Id);
		mc = new MergeContacts(); 
       
       // Secondo parametro errato
		ApexPages.currentPage().getParameters().put('con1', cont1.Id);
		ApexPages.currentPage().getParameters().put('con2', cont1.Id);
		mc = new MergeContacts();
       
       	ApexPages.currentPage().getParameters().put('con1', cont1.Id);
		ApexPages.currentPage().getParameters().put('con2', cont2.Id);
		MergeContacts operativita = new MergeContacts();
		operativita.ControlliPreliminari();
		operativita.ChangeOption();
		operativita.InoltraBO();
       	operativita.NonDoppio();
       	operativita.SalvaNote();
		operativita.SalvaAccount();
		
		pageRef = operativita.GoToContact();
       	
       	cont1.Z_UtentePortale__c = false;
       	cont2.Z_UtentePortale__c = true;
       	update cont1;
       	update cont2;
       	operativita = new MergeContacts();
       	ApexPages.currentPage().getParameters().put('con1', cont1.Id);
		ApexPages.currentPage().getParameters().put('con2', cont2.Id);
       	operativita.SelezionaPrimario();
       	operativita.CreaTabella();
       	operativita.SelPrincipale();
       	operativita.SelezionaPrimario();
       	operativita.GoToContact();
       
       	cont1.Z_UtentePortale__c = true;
       	cont2.Z_UtentePortale__c = false;
       	update cont1;
       	update cont2;
       	operativita = new MergeContacts();
       	ApexPages.currentPage().getParameters().put('con1', cont1.Id);
		ApexPages.currentPage().getParameters().put('con2', cont2.Id);
       	operativita.SelezionaPrimario();
       
       	cont1.Z_UtentePortale__c = true;
       	cont2.Z_UtentePortale__c = true;
       	update cont1;
       	update cont2;
       	operativita = new MergeContacts();
       	ApexPages.currentPage().getParameters().put('con1', cont1.Id);
		ApexPages.currentPage().getParameters().put('con2', cont2.Id);
       	operativita.SelezionaPrimario();
        Test.stopTest();
    }   
}