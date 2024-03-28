@isTest
private class Test_WS_IAM_ModificaAnagrafica {
    
    private static final String TEST_LOGIN_PORTAL_USER = 'atl.tech@test.com';

    /**
     * Test method to initialize data
     */
    @testSetup
    public static void setupData(){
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
        account.Z_Partita_IVA__c    = UtilsSObject.generateString(16);

        insert(account);

        //Insert Contact
        //22/05/2017:ABorsani:sotituito per CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
        //Contact contact                  = new Contact();
        Contact contact						= TestMethod_Data.creaContact(account);
        //contact.AccountId                = account.Id;
        contact.FirstName                = UtilsSObject.generateString(10);
        contact.LastName                 = UtilsSObject.generateString(10);
        contact.MailingCity              = 'Milano';
        contact.MailingCountry           = 'IT';
        contact.MailingPostalCode        = '20126';
        contact.MailingStreet            = 'viale Sarca 223';
        contact.Phone                    = '3420992681';
        contact.Salutation               = 'Sig.';
        contact.Z_Privacy__c             = 'Y';
        contact.Z_MacroCat__c            = Cost.MacroCAT_IQ;
        contact.Z_Ruolo__c               = 'Titolare/Amministratore';
        contact.MailingState             = 'IT';
        contact.Z_Informativa_Privacy__c = 'test info_Privacy';
        contact.Email                    = TEST_LOGIN_PORTAL_USER;
        contact.Z_Newsletter__c          = 'N';

        insert(contact);
    }

    @IsTest
    public static void testMetodiNonCopertidiUtilsQueryContact(){
        List<Contact> myContact = [SELECT Id FROM Contact LIMIT 1];
        List<Account> myAccount = [SELECT Id FROM Account LIMIT 1];
        UtilsQueryContact.searchPortalUserByContactId(myContact[0].Id);
        UtilsQueryContact.getContactListByEmail(TEST_LOGIN_PORTAL_USER);
        UtilsQueryContact.getContactListByEmailAndAccoutId(TEST_LOGIN_PORTAL_USER, myAccount[0].Id);
    }
    /**
     * Test method for WS Modifica Anagrafica
     */
    @isTest
    public static void testModificaAnagraficaWithEmptyRequest(){
        WS_IAM_ModificaAnagrafica.Request inputAnagrafica = new WS_IAM_ModificaAnagrafica.Request();
        inputAnagrafica.portaleId       = '';
        inputAnagrafica.login           = '';
        inputAnagrafica.nome            = '';
        inputAnagrafica.cognome         = '';
        inputAnagrafica.privacydati     = '';
        inputAnagrafica.nazione         = '';
        inputAnagrafica.localita        = '';
        inputAnagrafica.indirizzo       = '';
        inputAnagrafica.cap             = '';
        inputAnagrafica.provincia       = '';
        inputAnagrafica.info_Privacy    = '';
        inputAnagrafica.ragsociale      = '';
        inputAnagrafica.numeroIndirizzo = '';
        inputAnagrafica.accountId       = '';
        inputAnagrafica.daConvertire    = '';

        Test.startTest();

        WS_IAM_ModificaAnagrafica.Response webServiceResponse = WS_IAM_ModificaAnagrafica.ModificaAnagrafica(inputAnagrafica);

        Test.stopTest();

        //System.assert(webServiceResponse.err.codice == '8');
    }

    /**
     * Test method for WS Modifica Anagrafica
     */
    @isTest
    public static void testModificaAnagraficaWithoutExistingPortal(){
        WS_IAM_ModificaAnagrafica.Request inputAnagrafica = new WS_IAM_ModificaAnagrafica.Request();
        inputAnagrafica.portaleId       = UtilsSObject.generateString(18);
        inputAnagrafica.login           = UtilsSObject.generateString(18);
        inputAnagrafica.nome            = UtilsSObject.generateString(18);
        inputAnagrafica.cognome         = UtilsSObject.generateString(18);
        inputAnagrafica.privacydati     = UtilsSObject.generateString(18);
        inputAnagrafica.nazione         = UtilsSObject.generateString(18);
        inputAnagrafica.localita        = UtilsSObject.generateString(18);
        inputAnagrafica.indirizzo       = UtilsSObject.generateString(18);
        inputAnagrafica.cap             = UtilsSObject.generateString(18);
        inputAnagrafica.provincia       = UtilsSObject.generateString(18);
        inputAnagrafica.info_Privacy    = UtilsSObject.generateString(18);
        inputAnagrafica.ragsociale      = UtilsSObject.generateString(10);
        inputAnagrafica.numeroIndirizzo = UtilsSObject.generateString(2);
        inputAnagrafica.accountId       = [SELECT Id FROM Account LIMIT 1].Id;
        inputAnagrafica.daConvertire    = 'Y';

        Test.startTest();

        WS_IAM_ModificaAnagrafica.Response webServiceResponse = WS_IAM_ModificaAnagrafica.ModificaAnagrafica(inputAnagrafica);

        Test.stopTest();

        //System.assert(webServiceResponse.err.codice == '-1');
    }

    /**
     * Test method for WS Modifica Anagrafica without Privacy
     */
    @isTest
    public static void testModificaAnagraficaWithoutPrivacy(){
        WS_IAM_ModificaAnagrafica.Request inputAnagrafica = new WS_IAM_ModificaAnagrafica.Request();
        inputAnagrafica.portaleId       = [SELECT Id FROM Z_Portale__c LIMIT 1].Id;
        inputAnagrafica.login           = UtilsSObject.generateString(18);
        inputAnagrafica.nome            = UtilsSObject.generateString(18);
        inputAnagrafica.cognome         = UtilsSObject.generateString(18);
        inputAnagrafica.privacydati     = 'N';
        inputAnagrafica.nazione         = UtilsSObject.generateString(18);
        inputAnagrafica.localita        = UtilsSObject.generateString(18);
        inputAnagrafica.indirizzo       = UtilsSObject.generateString(18);
        inputAnagrafica.cap             = UtilsSObject.generateString(18);
        inputAnagrafica.provincia       = UtilsSObject.generateString(18);
        inputAnagrafica.info_Privacy    = UtilsSObject.generateString(18);
        inputAnagrafica.ragsociale      = UtilsSObject.generateString(10);
        inputAnagrafica.numeroIndirizzo = UtilsSObject.generateString(2);
        inputAnagrafica.accountId       = [SELECT Id FROM Account LIMIT 1].Id;
        inputAnagrafica.daConvertire    = 'N';

        Test.startTest();

        WS_IAM_ModificaAnagrafica.Response webServiceResponse = WS_IAM_ModificaAnagrafica.ModificaAnagrafica(inputAnagrafica);

        Test.stopTest();

        //System.assert(webServiceResponse.err.codice == '8');
    }

    /**
     * Test method for WS Modifica Anagrafica with Privacy and portal not active
     */
    @isTest
    public static void testModificaAnagraficaWithPrivacyAndPortalNotActive(){

        Z_Portale__c portal = [SELECT Id, Z_Attivo__c FROM Z_Portale__c LIMIT 1];
        portal.Z_Attivo__c  = false;
        update(portal);

        WS_IAM_ModificaAnagrafica.Request inputAnagrafica = new WS_IAM_ModificaAnagrafica.Request();
        inputAnagrafica.portaleId       = portal.Id;
        inputAnagrafica.login           = UtilsSObject.generateString(18);
        inputAnagrafica.nome            = UtilsSObject.generateString(18);
        inputAnagrafica.cognome         = UtilsSObject.generateString(18);
        inputAnagrafica.privacydati     = 'Y';
        inputAnagrafica.nazione         = UtilsSObject.generateString(18);
        inputAnagrafica.localita        = UtilsSObject.generateString(18);
        inputAnagrafica.indirizzo       = UtilsSObject.generateString(18);
        inputAnagrafica.cap             = UtilsSObject.generateString(18);
        inputAnagrafica.provincia       = UtilsSObject.generateString(18);
        inputAnagrafica.info_Privacy    = UtilsSObject.generateString(18);
        inputAnagrafica.ragsociale      = UtilsSObject.generateString(10);
        inputAnagrafica.numeroIndirizzo = UtilsSObject.generateString(2);
        inputAnagrafica.accountId       = [SELECT Id FROM Account LIMIT 1].Id;
        inputAnagrafica.daConvertire    = 'Y';

        Test.startTest();

        WS_IAM_ModificaAnagrafica.Response webServiceResponse = WS_IAM_ModificaAnagrafica.ModificaAnagrafica(inputAnagrafica);

        Test.stopTest();

        //System.assert(webServiceResponse.err.codice == '11');
    }

    /**
     * Test method for WS Modifica Anagrafica
     */
    @isTest
    public static void testModificaAnagraficaWithoutPortalUser(){
		Test.startTest();
        WS_IAM_ModificaAnagrafica.Request inputAnagrafica = new WS_IAM_ModificaAnagrafica.Request();
        inputAnagrafica.portaleId       = [SELECT Id FROM Z_Portale__c LIMIT 1].Id;
        inputAnagrafica.login           = 'test.user@gmail.com';
        inputAnagrafica.nome            = UtilsSObject.generateString(18);
        inputAnagrafica.cognome         = UtilsSObject.generateString(18);
        inputAnagrafica.privacydati     = 'Y';
        inputAnagrafica.nazione         = UtilsSObject.generateString(18);
        inputAnagrafica.localita        = UtilsSObject.generateString(18);
        inputAnagrafica.indirizzo       = UtilsSObject.generateString(18);
        inputAnagrafica.cap             = UtilsSObject.generateString(18);
        inputAnagrafica.provincia       = UtilsSObject.generateString(18);
        inputAnagrafica.info_Privacy    = UtilsSObject.generateString(10);
        inputAnagrafica.ragsociale      = UtilsSObject.generateString(10);
        inputAnagrafica.numeroIndirizzo = UtilsSObject.generateString(2);
        inputAnagrafica.accountId       = [SELECT Id FROM Account LIMIT 1].Id;
        inputAnagrafica.daConvertire    = 'N';

        Z_PortalUser__c portalUser = [SELECT Id, Z_Login__c FROM Z_PortalUser__c LIMIT 1];
        portalUser.Z_Login__c      = 'anotherUser.user@gmail.com';
        update(portalUser);

        //Test.startTest();

        WS_IAM_ModificaAnagrafica.Response webServiceResponse = WS_IAM_ModificaAnagrafica.ModificaAnagrafica(inputAnagrafica);

        Test.stopTest();

        //System.assert(webServiceResponse.err.codice == '1');
    }

    /**
     * Test method for WS Modifica Anagrafica
     */
    @isTest
    public static void testModificaAnagraficaWithContact(){
		Test.startTest();
        WS_IAM_ModificaAnagrafica.Request inputAnagrafica = new WS_IAM_ModificaAnagrafica.Request();
        inputAnagrafica.portaleId       = [SELECT Id FROM Z_Portale__c LIMIT 1].Id;
        inputAnagrafica.login           = 'test.user@gmail.com';
        inputAnagrafica.nome            = UtilsSObject.generateString(18);
        inputAnagrafica.cognome         = UtilsSObject.generateString(18);
        inputAnagrafica.privacydati     = 'Y';
        inputAnagrafica.nazione         = UtilsSObject.generateString(18);
        inputAnagrafica.localita        = UtilsSObject.generateString(18);
        inputAnagrafica.indirizzo       = UtilsSObject.generateString(18);
        inputAnagrafica.cap             = UtilsSObject.generateString(18);
        inputAnagrafica.provincia       = UtilsSObject.generateString(18);
        inputAnagrafica.info_Privacy    = UtilsSObject.generateString(10);
        inputAnagrafica.ragsociale      = UtilsSObject.generateString(10);
        inputAnagrafica.numeroIndirizzo = UtilsSObject.generateString(2);
        inputAnagrafica.accountId       = [SELECT Id FROM Account LIMIT 1].Id;
        inputAnagrafica.cf              = 'TSSGLC91D27I234Z';
        inputAnagrafica.cancellazione   = true;
        inputAnagrafica.daConvertire    = 'Y';

        Contact contact = [SELECT Id, AccountId FROM Contact LIMIT 1];
        update new Account(Id = contact.AccountId, Z_Codice_Fiscale__c = null);

        Z_PortalUser__c portalUser = [SELECT Id, Z_Login__c FROM Z_PortalUser__c LIMIT 1];
        portalUser.Z_Login__c      = inputAnagrafica.login;
        portalUser.Z_Lead__c       = null;
        portalUser.Z_Contatto__c   = contact.Id;
        update(portalUser);

        //Test.startTest();

        WS_IAM_ModificaAnagrafica.Response webServiceResponse = WS_IAM_ModificaAnagrafica.ModificaAnagrafica(inputAnagrafica);

        Test.stopTest();

        //System.assert(webServiceResponse.err.codice == '0');
    }

    /**
     * Test method for WS Modifica Anagrafica
     */
    @isTest
    public static void testModificaAnagraficaWithLead(){
		Test.startTest();
        WS_IAM_ModificaAnagrafica.Request inputAnagrafica = new WS_IAM_ModificaAnagrafica.Request();
        inputAnagrafica.portaleId       = [SELECT Id FROM Z_Portale__c LIMIT 1].Id;
        inputAnagrafica.login           = 'test.user@gmail.com';
        inputAnagrafica.nome            = UtilsSObject.generateString(18);
        inputAnagrafica.cognome         = UtilsSObject.generateString(18);
        inputAnagrafica.privacydati     = 'Y';
        inputAnagrafica.nazione         = UtilsSObject.generateString(18);
        inputAnagrafica.localita        = UtilsSObject.generateString(18);
        inputAnagrafica.indirizzo       = UtilsSObject.generateString(18);
        inputAnagrafica.cap             = UtilsSObject.generateString(18);
        inputAnagrafica.provincia       = UtilsSObject.generateString(18);
        inputAnagrafica.info_Privacy    = UtilsSObject.generateString(10);
        inputAnagrafica.ragsociale      = UtilsSObject.generateString(10);
        inputAnagrafica.numeroIndirizzo = UtilsSObject.generateString(2);
        inputAnagrafica.accountId       = [SELECT Id FROM Account LIMIT 1].Id;
        inputAnagrafica.cancellazione   = true;
        inputAnagrafica.cf              = 'TSSGLC91D27I234Z';
        inputAnagrafica.daConvertire    = 'N';

        Z_PortalUser__c portalUser = [SELECT Id, Z_Login__c FROM Z_PortalUser__c LIMIT 1];
        portalUser.Z_Login__c      = inputAnagrafica.login;
        update(portalUser);

        //Test.startTest();

        WS_IAM_ModificaAnagrafica.Response webServiceResponse = WS_IAM_ModificaAnagrafica.ModificaAnagrafica(inputAnagrafica);

        Test.stopTest();

        //System.assert(webServiceResponse.err.codice == '0');
    }
    
    /**
     * Test method for WS Modifica Anagrafica
     */
    @isTest
    public static void testModificaAnagraficaWithLeadToConvert(){
        
        WS_IAM_ModificaAnagrafica.Request inputAnagrafica = new WS_IAM_ModificaAnagrafica.Request();
        inputAnagrafica.portaleId       = [SELECT Id FROM Z_Portale__c LIMIT 1].Id;
        inputAnagrafica.login           = 'test.user@gmail.com';
        inputAnagrafica.nome            = UtilsSObject.generateString(18);
        inputAnagrafica.cognome         = UtilsSObject.generateString(18);
        inputAnagrafica.privacydati     = 'Y';
        inputAnagrafica.nazione         = UtilsSObject.generateString(18);
        inputAnagrafica.localita        = UtilsSObject.generateString(18);
        inputAnagrafica.indirizzo       = UtilsSObject.generateString(18);
        inputAnagrafica.cap             = UtilsSObject.generateString(18);
        inputAnagrafica.provincia       = UtilsSObject.generateString(18);
        inputAnagrafica.info_Privacy    = UtilsSObject.generateString(10);
        inputAnagrafica.ragsociale      = UtilsSObject.generateString(10);
        inputAnagrafica.numeroIndirizzo = UtilsSObject.generateString(2);
        inputAnagrafica.accountId       = null;
        inputAnagrafica.cancellazione   = true;
        inputAnagrafica.cf              = 'TSSGLC91D27I234Z';
        inputAnagrafica.daConvertire    = 'Y';
        
        //Commented to avoid too many email invocations
        Z_PortalUser__c portalUser = [SELECT Id, Z_Login__c FROM Z_PortalUser__c LIMIT 1];
        portalUser.Z_Login__c      = inputAnagrafica.login;
        update(portalUser);
        
        Test.startTest();
        
        WS_IAM_ModificaAnagrafica.Response webServiceResponse = WS_IAM_ModificaAnagrafica.ModificaAnagrafica(inputAnagrafica);
        
        Test.stopTest();
    }

    /**
     * Test method for WS Modifica Anagrafica
     */
    @isTest
    public static void testModificaAnagraficaWithoutObjectToUpdate(){

        WS_IAM_ModificaAnagrafica.Request inputAnagrafica = new WS_IAM_ModificaAnagrafica.Request();
        inputAnagrafica.portaleId       = [SELECT Id FROM Z_Portale__c LIMIT 1].Id;
        inputAnagrafica.login           = UtilsSObject.generateString(18);
        inputAnagrafica.nome            = UtilsSObject.generateString(18);
        inputAnagrafica.cognome         = UtilsSObject.generateString(18);
        inputAnagrafica.privacydati     = 'Y';
        inputAnagrafica.nazione         = UtilsSObject.generateString(18);
        inputAnagrafica.localita        = UtilsSObject.generateString(18);
        inputAnagrafica.indirizzo       = UtilsSObject.generateString(18);
        inputAnagrafica.cap             = UtilsSObject.generateString(18);
        inputAnagrafica.provincia       = UtilsSObject.generateString(18);
        inputAnagrafica.info_Privacy    = UtilsSObject.generateString(10);
        inputAnagrafica.ragsociale      = UtilsSObject.generateString(10);
        inputAnagrafica.numeroIndirizzo = UtilsSObject.generateString(2);
        inputAnagrafica.accountId       = [SELECT Id FROM Account LIMIT 1].Id;
        inputAnagrafica.cancellazione   = true;
        inputAnagrafica.cf              = 'TSSGLC91D27I234Z';
        inputAnagrafica.daConvertire    = 'Y';

        Z_PortalUser__c portalUser = [SELECT Id, Z_Login__c FROM Z_PortalUser__c LIMIT 1];
        portalUser.Z_Login__c      = inputAnagrafica.login;
        portalUser.Z_Lead__c       = null;
        portalUser.Z_Contatto__c   = null;
        update(portalUser);

        Test.startTest();

        WS_IAM_ModificaAnagrafica.Response webServiceResponse = WS_IAM_ModificaAnagrafica.ModificaAnagrafica(inputAnagrafica);

        Test.stopTest();

        //System.assert(webServiceResponse.err.codice == '1');
    }

    /**
     * Test method for WS Modifica Anagrafica
     */
    @isTest
    public static void testModificaAnagraficaForEventLeads(){

        Lead toGenerate = new Lead(LastName = UtilsSObject.generateString(18), FirstName = UtilsSObject.generateString(18), Company = UtilsSObject.generateString(18));
        insert(toGenerate);

        WS_IAM_ModificaAnagrafica.Request inputAnagrafica = new WS_IAM_ModificaAnagrafica.Request();
        inputAnagrafica.portaleId       = [SELECT Id FROM Z_Portale__c LIMIT 1].Id;
        inputAnagrafica.login           = toGenerate.Id;
        inputAnagrafica.nome            = UtilsSObject.generateString(18);
        inputAnagrafica.cognome         = UtilsSObject.generateString(18);
        inputAnagrafica.privacydati     = 'Y';
        inputAnagrafica.nazione         = UtilsSObject.generateString(18);
        inputAnagrafica.localita        = UtilsSObject.generateString(18);
        inputAnagrafica.indirizzo       = UtilsSObject.generateString(18);
        inputAnagrafica.cap             = UtilsSObject.generateString(18);
        inputAnagrafica.provincia       = UtilsSObject.generateString(18);
        inputAnagrafica.info_Privacy    = UtilsSObject.generateString(10);
        inputAnagrafica.ragsociale      = UtilsSObject.generateString(10);
        inputAnagrafica.numeroIndirizzo = UtilsSObject.generateString(2);
        inputAnagrafica.accountId       = [SELECT Id FROM Account LIMIT 1].Id;
        inputAnagrafica.cancellazione   = true;
        inputAnagrafica.cf              = 'TSSGLC91D27I234Z';
        inputAnagrafica.daConvertire    = 'Y';

        Z_PortalUser__c portalUser = [SELECT Id, Z_Login__c FROM Z_PortalUser__c LIMIT 1];
        portalUser.Z_Login__c      = inputAnagrafica.login;
        portalUser.Z_Lead__c       = null;
        portalUser.Z_Contatto__c   = null;
        update(portalUser);

        Test.startTest();

        WS_IAM_ModificaAnagrafica.Response webServiceResponse = WS_IAM_ModificaAnagrafica.ModificaAnagrafica(inputAnagrafica);

        Test.stopTest();

        //System.assert(webServiceResponse.err.codice == '1');
    }
}