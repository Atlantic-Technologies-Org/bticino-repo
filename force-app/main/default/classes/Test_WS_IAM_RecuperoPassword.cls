@isTest
private class Test_WS_IAM_RecuperoPassword {
	
	private static final String TEST_LOGIN_PORTAL_USER = 'atl.tech@test.com';
	
	/**
	 * Static method to initialize data
	 */
	@testSetup
	public static void setupData(){
		Test_WS_IAM_SetupData.setup();

		//Insert Contact
        //22/05/2017:ABorsani:sotituito per CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
        //Contact contact                  = new Contact();
        Contact contact						= TestMethod_Data.creaContact(null);
        contact.FirstName                	= UtilsSObject.generateString(10);
        contact.LastName                 	= UtilsSObject.generateString(10);
        contact.MailingCity              	= 'Milano';
        contact.MailingCountry           	= 'IT';
        contact.MailingPostalCode        	= '20126';
        contact.MailingStreet            	= 'viale Sarca 223';
        contact.Phone                    	= '3420992681';
        contact.Salutation               	= 'Sig.';
        contact.Z_Privacy__c             	= 'Y';
        contact.Z_MacroCat__c            	= Cost.MacroCAT_IQ;
        contact.Z_Ruolo__c               	= 'Titolare/Amministratore';
        contact.MailingState             	= 'IT';
        contact.Z_Informativa_Privacy__c 	= 'test info_Privacy';
        contact.Email                    	= TEST_LOGIN_PORTAL_USER;
        contact.Z_Newsletter__c          	= 'N';

        insert(contact);
	}

	/**
	 * Static method to test WS Recupero Password
	 */
	@isTest
	public static void testRecuperoPassword(){
		Lead lead 		= [SELECT Id, Z_PasswordTmp__c FROM Lead LIMIT 1];
		Contact contact = [SELECT Id, Z_PasswordTmp__c FROM Contact LIMIT 1];

		Test.startTest();

		WS_IAM_RecuperoPassword.Response webServiceResponse = WS_IAM_RecuperoPassword.recuperoPassword(lead.Id);
		System.assert(webServiceResponse.password == lead.Z_PasswordTmp__c);

		webServiceResponse = WS_IAM_RecuperoPassword.recuperoPassword(contact.Id);
		System.assert(webServiceResponse.password == contact.Z_PasswordTmp__c);

		webServiceResponse = WS_IAM_RecuperoPassword.recuperoPassword('');
		System.assert(webServiceResponse.err.code == '-1');

		webServiceResponse = WS_IAM_RecuperoPassword.recuperoPassword(UtilsSObject.generateString(18));
		System.assert(webServiceResponse.err.code == '-1');

		Test.stopTest();
	}


}