/**
*  Autore:			MVitamia
*  Data creazione: 	09/01/2018
*  Descrizione:		Classe di Test della classe ContrattiHandler
*
**/
@isTest
public class Test_ContrattiHandler {

    @isTest
    public static void AggiornaCodiceContrattoTest(){
        
        Account acc = TestMethod_Data.createAccount();
		insert acc;
        
        Contact ct = TestMethod_Data.creaContact(acc);
		insert ct;
        
        Asset a = New Asset();
        a.AccountId = acc.id;
        a.ContactId = ct.id;
        a.Name = 'Nome Prodotto';
        Insert a;

        Z_RichiestaCodiceContratto__c RichiestaContratto = TestMethod_Data.createRichiestaCodiceContratto();
        Insert RichiestaContratto;
        
        Z_CodiciContratto__c codiceContratto = TestMethod_Data.createCodiciContratto(RichiestaContratto);
        //codiceContratto.Z_Contratto__c = contratto.Id;
        codiceContratto.Z_Codice__c = '11111200041';
        codiceContratto.Z_TipoServizio__c = '11';
        codiceContratto.Z_TipoContratto__c = '31';
        Insert codiceContratto;
        Test.startTest();
        Contract contratto = TestMethod_Data.createContrattoInst(a, 'MH - Garanzie Estese Alto Automation');
        contratto.Name = '11111200041';
        contratto.Status = Cost.CONTRACT_STATUS_BOZZA;
        insert contratto;
        contratto.Status = Cost.CONTRACT_STATUS_ATTIVATO;
        contratto.Z_Codice_Prodotto__c = [Select id from product2 limit 1].id;
        update contratto;
        Test.stopTest();
    }
    
    @testSetup
	static void generateData(){
        Id pricebookId = Test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c();
        cs.StandardPricebookID__c=pricebookId;
        insert cs;
        
        //Generazione prodotti
        List<Product2> listProd = TestMethod_Data.creaGerarchia();
        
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
	}
        
}