@isTest
private class Test_TxnCreazioneAnagrafica {
	
	private static final String TEST_LOGIN_PORTAL_USER = 'atl.tech@test.com';
    private static final String TEST_URL_PORTALE       = 'http://iamtest.bticino.trapella.org';

	@testSetup
	public static void setup(){
		Test_WS_IAM_SetupData.setup();

		//Insert Account
        Account account             = new Account();
        account.Name                = UtilsSObject.generateString(10);
        account.BillingPostalCode   = '20126';
        account.BillingStreet       = 'viale Sarca 223';
        account.BillingCity         = 'MILANO';
        account.BillingCountry      = 'IT';
        account.BillingState        = 'MI';
        account.Z_Codice_Fiscale__c = '';
        account.Z_Partita_IVA__c    = Test_WS_IAM_SetupData.PIVA_VALIDA;

        insert(account);

        //Insert Contact
		//22/05/2017:ABorsani:sotituito per CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
        //Contact contact                  = new Contact();
        Contact contact						= TestMethod_Data.creaContact(account);
        contact.FirstName                	= UtilsSObject.generateString(10);
        contact.LastName                 	= Cost.cognome_TITOLARE;
        contact.MailingCity              	= 'Milano';
        contact.MailingCountry           	= 'IT';
        contact.MailingPostalCode        	= '20126';
        contact.MailingStreet            	= 'viale Sarca 223';
        contact.Phone                    	= '3420992681';
        contact.Salutation               	= 'Sig.';
        //contact.AccountId                = account.Id;
        contact.Z_Privacy__c             	= 'Y';
        contact.Z_MacroCat__c            	=  Cost.MacroCAT_IQ;
        contact.Z_Ruolo__c               	= 'Titolare/Amministratore';
        contact.MailingState             	= 'IT';
        contact.Z_Informativa_Privacy__c 	= 'test info_Privacy';
        contact.Email                    	= TEST_LOGIN_PORTAL_USER;
        contact.Z_Newsletter__c          	= 'N';

        insert(contact);
	}

	/**
	 * Method to test SearchAndUpdateByIdParameter() of TxnCreazioneAnagrafica
	 */
	@isTest
	public static void testSearchAndUpdateByIdParameter(){
		WS_IAM_CreazioneAnagrafica.AnagraficaRequest request = new WS_IAM_CreazioneAnagrafica.AnagraficaRequest();
		WS_IAM_CreazioneAnagrafica.Response response 		 = new WS_IAM_CreazioneAnagrafica.Response();

		TxnCreazioneAnagrafica txn = new TxnCreazioneAnagrafica(request, response, new Z_Portale__c());

		Test.startTest();

		request.id = [SELECT Id FROM Lead LIMIT 1].Id;
		TxnCreazioneAnagrafica.searchAndUpdateByIdParameter(request, response);

		request.id = [SELECT Id FROM Contact LIMIT 1].Id;
		TxnCreazioneAnagrafica.searchAndUpdateByIdParameter(request, response);

		Test.stopTest();
	}

	/**
	 * Method to test SearchAndUpdateByAccountIdParameter() of TxnCreazioneAnagrafica
	 */
	@isTest
	public static void testSearchAndUpdateByAccountIdParameter(){
		WS_IAM_CreazioneAnagrafica.AnagraficaRequest request = new WS_IAM_CreazioneAnagrafica.AnagraficaRequest();
		WS_IAM_CreazioneAnagrafica.Response response 		 = new WS_IAM_CreazioneAnagrafica.Response();

		Contact contact = [SELECT Id, FirstName, LastName FROM Contact LIMIT 1];

		Test.startTest();

		request.accountId = [SELECT Id FROM Account LIMIT 1].Id;
		request.login 	  = TEST_LOGIN_PORTAL_USER;
		request.nome 	  = contact.Firstname;
		request.cognome   = contact.Lastname;
		request.portaleId = [SELECT Id FROM Z_Portale__c LIMIT 1].Id;
		TxnCreazioneAnagrafica.searchAndUpdateByAccountIdParameter(request, response);

		request.nome 	  = UtilsSObject.generateString(10);
		request.cognome   = UtilsSObject.generateString(10);
		TxnCreazioneAnagrafica.searchAndUpdateByAccountIdParameter(request, response);

		Test.stopTest();
	}

	/**
	 * Method to test SearchAndUpdateByIdAndAccountIdParameter() of TxnCreazioneAnagrafica
	 */
	@isTest
	public static void testSearchAndUpdateByIdAndAccountIdParameter(){
		WS_IAM_CreazioneAnagrafica.AnagraficaRequest request = new WS_IAM_CreazioneAnagrafica.AnagraficaRequest();
		WS_IAM_CreazioneAnagrafica.Response response 		 = new WS_IAM_CreazioneAnagrafica.Response();

		Contact contact = [SELECT Id, FirstName, LastName FROM Contact LIMIT 1];

		Test.startTest();

		request.accountId = [SELECT Id FROM Account LIMIT 1].Id;
		request.id 		  = contact.Id;
		TxnCreazioneAnagrafica.searchAndUpdateByIdAndAccountIdParameters(request, response);

		Test.stopTest();
	}

}