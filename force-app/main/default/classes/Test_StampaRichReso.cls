@isTest
public class Test_StampaRichReso {

	@isTest
	public static void testReso(){
        //String ResoId;
        
		Account acc = TestMethod_Data.createAccount();
		insert acc;
        
        Contact ct = TestMethod_Data.creaContact(acc);
		insert ct;

		User userTest = TestMethod_Data.createUser();
        userTest.ProfileId = userInfo.getUserId();
		//insert userTest;

		Date myDate = Date.newInstance(1960, 2, 17);

        system.debug('acc.id ' + acc.id  + ' ' + ct.accountID);
		Z_RichiestaReso__c RichiestaResoTest = new Z_RichiestaReso__c ( Z_Stato__c = 'Aperta',
																		Z_RegionalManager__c = userTest.Id,
																		Z_Causale__c = '008',
																		Z_Magazzino__c = '84-2',
																		Z_CodiceEsic__c = '8464',
                                                                       	Z_Cliente__c = acc.Id,
																		Z_Nominativo__c = ct.Id,
																		Z_DataRitiro__c = myDate,
																		Z_Note__c = 'NOTE',
																		Z_ImportoLordo__c = 16.00,
																		Z_Abbattimento__c = '10',
																		Z_BollaCliente__c = 'NUMERO BOLLA',
																		Z_DataBolla__c = myDate.addDays(3),
																		Z_DataApprovazione__c = myDate.addDays(10),
																		Z_RitiroCliente__c = true,
																		Z_RagSocialeRitiroMerce__c = 'Ragione sociale Ritiro Merce',
																		Z_Via__c = 'VIA',
																		Z_CAP__c = 'CAP',
																		Z_Localita__c = 'Localita',
																		Z_Provincia__c = 'Provincia',
																		Z_TelefonoNoRitiro__c = '123456789',
                                                                       	Z_Fax__c = '123456789');

		insert RichiestaResoTest;
        
		Apexpages.currentPage().getParameters().put('Id', RichiestaResoTest.id );
		StampaRichReso stReso = new StampaRichReso(new ApexPages.StandardController(RichiestaResoTest));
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
		
		//Inserimento custom setting email
		Email__c emCS = TestMethod_Data.createEmailCustomSetting();
		emCS.MailErrInvioPrivacy__c = emTempl.developerName;
		update emCS;
	}
}