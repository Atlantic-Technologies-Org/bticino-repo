/**
 * Test class for WS_IAM_CreazioneAnagrafica.cls
 *
 * @author Gianluca Tessitore
 * @lastUpdate 23/02/2017
 */
@isTest
private class Test_WS_IAM_CreazioneAnagrafica {

    private static final String TEST_LOGIN_PORTAL_USER = 'atl.tech@test.com';

    /**
     * Method to initialize Test data
     */
    @testSetup
    public static void initializeData() {

        //Call external test class to setup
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
        account.Z_Partita_IVA__c    = 'IT10991860155';

        insert(account);

        //Insert Contact
        //22/05/2017:ABorsani:sotituito per CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
        //Contact contact                  = new Contact();
        Contact contact						= TestMethod_Data.creaContact(account);
        contact.FirstName               	= UtilsSObject.generateString(10);
        contact.LastName                 	= UtilsSObject.generateString(10);
        contact.MailingCity              	= 'Milano';
        contact.MailingCountry           	= 'IT';
        contact.MailingPostalCode        	= '20126';
        contact.MailingStreet            	= 'viale Sarca 223';
        contact.Phone                   	= '3420992681';
        contact.Salutation               	= 'Sig.';
        //contact.AccountId                	= account.Id;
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
     * Test method for Creazione Anagrafica and blank fields
     */
    @isTest
    public static void testCreazioneAnagraficaWithNoPortalIdInRequest(){
		Test.startTest();
        WS_IAM_CreazioneAnagrafica.AnagraficaRequest requestAnagrafica = new WS_IAM_CreazioneAnagrafica.AnagraficaRequest();
        requestAnagrafica.portaleId     = '';     
        requestAnagrafica.profilo       = '2';       
        requestAnagrafica.login         = 'test.user@bticino.it';         
        requestAnagrafica.partitaiva    = UtilsSObject.generateString(16);    
        requestAnagrafica.codicefiscale = UtilsSObject.generateString(16); 
        requestAnagrafica.accountId     = '';     
        requestAnagrafica.ragsociale    = UtilsSObject.generateString(10);    
        requestAnagrafica.nome          = UtilsSObject.generateString(10);          
        requestAnagrafica.cognome       = UtilsSObject.generateString(10);    
        requestAnagrafica.professione   = '';   
        requestAnagrafica.ruolo         = '';         
        requestAnagrafica.telefono      = '';      
        requestAnagrafica.cellulare     = '';     
        requestAnagrafica.nazione       = 'IT';       
        requestAnagrafica.localita      = 'MILANO';      
        requestAnagrafica.indirizzo     = 'viale Sarca 223';     
        requestAnagrafica.cap           = '20126';           
        requestAnagrafica.provincia     = 'MI';     
        requestAnagrafica.privacydati   = '';   
        requestAnagrafica.privacypubbBT = ''; 
        requestAnagrafica.newsletter    = '';    
        requestAnagrafica.idfb          = '';          
        requestAnagrafica.info_Privacy  = ''; 
        requestAnagrafica.daConvertire  = '';
        requestAnagrafica.password      = '';

        //Test.startTest();

        WS_IAM_CreazioneAnagrafica.Response webServiceResponse = WS_IAM_CreazioneAnagrafica.creazioneAnagrafica(requestAnagrafica);

        Test.stopTest();

        System.debug(webServiceResponse.err.code == '9');
    }

    /**
     * Test method with empty request
     */
    @isTest
    public static void testCreazioneAnagraficaWithRequestEmpty(){
        Test.startTest();

        WS_IAM_CreazioneAnagrafica.Response webServiceResponse = WS_IAM_CreazioneAnagrafica.creazioneAnagrafica(null);

        Test.stopTest();

        System.assert(webServiceResponse.err.code == '8');
    }

    /**
     * Test method with valid Domain but PortalUser already exist
     */
    @isTest
    public static void testCreazioneAnagraficaWithValidDomainAndLead(){
		Test.startTest();
        Contact contact                    = [SELECT Id FROM Contact LIMIT 1];
        contact.Z_Nominativo_Principale__c = false;
        update(contact);
        delete(contact);

        Lead currentLead = [SELECT Id, Email, Z_Email__c, Z_EmailTmp__c, Firstname, Lastname, Z_CodiceFiscale__c, Company, Z_Macrocategoria__c,
                                   Z_Area_Competenza__c, Z_Ruolo__c, Z_Telefono_Contatto__c, Z_Cellulare_Contatto__c, Street,  PostalCode, City, State, Country,
                                   Z_Privacy__c, Z_PrivacyPubblicita__c, Z_Newsletter__c, Data_Richiesta_Accesso_Portale__c, Z_AttesaConfermaUserName__c, Z_PortaleReg__c,
                                   Z_Facebook_ID__c, Z_Informativa_Privacy__c
                            FROM   Lead LIMIT 1];

        //Repeat test with portal user already exist
        Z_PortalUser__c portalUser  = [SELECT Id, Z_Lead__c, Z_Contatto__c FROM Z_PortalUser__c LIMIT 1];
        portalUser.Z_Lead__c        = currentLead.Id;
        update(portalUser);

        WS_IAM_CreazioneAnagrafica.AnagraficaRequest requestAnagrafica  = new WS_IAM_CreazioneAnagrafica.AnagraficaRequest();
        requestAnagrafica.portaleId                                     = [SELECT Id FROM Z_Portale__c LIMIT 1].Id;
        requestAnagrafica.profilo                                       = '1';
        requestAnagrafica.login                                         = TEST_LOGIN_PORTAL_USER;
        requestAnagrafica.password                                      = UtilsSObject.generateString(10);
        requestAnagrafica.accountId                                     = contact.AccountId;
        requestAnagrafica.privacydati                                   = currentLead.Z_Privacy__c;
        requestAnagrafica.ragsociale                                    = currentLead.Company;
        requestAnagrafica.nome                                          = currentLead.FirstName;
        requestAnagrafica.cognome                                       = currentLead.LastName;
        requestAnagrafica.professione                                   = currentLead.Z_Macrocategoria__c;
        requestAnagrafica.ruolo                                         = currentLead.Z_Ruolo__c;
        requestAnagrafica.nazione                                       = currentLead.Country;
        requestAnagrafica.localita                                      = currentLead.City;
        requestAnagrafica.indirizzo                                     = currentLead.Street;
        requestAnagrafica.cap                                           = currentLead.PostalCode;
        requestAnagrafica.provincia                                     = currentLead.State;
        requestAnagrafica.info_Privacy                                  = currentLead.Z_Informativa_Privacy__c;
        requestAnagrafica.daConvertire                                  = 'Y';
        requestAnagrafica.newsletter                                    = 'N';
        requestAnagrafica.partitaiva                                    = UtilsSObject.generateString(10);

        //Test.startTest();

        WS_IAM_CreazioneAnagrafica.Response webServiceResponse = WS_IAM_CreazioneAnagrafica.creazioneAnagrafica(requestAnagrafica);
        System.debug(webServiceResponse.err.code == '0');

        //Repeat test with portal user already exist
        portalUser.Z_Contatto__c    = null;
        portalUser.Z_Lead__c        = null;
        update(portalUser);

        webServiceResponse = WS_IAM_CreazioneAnagrafica.creazioneAnagrafica(requestAnagrafica);
        System.assert(webServiceResponse.err.code == '0');

        Test.stopTest();
    }

    /**
     * Test method with all request fields 
     */
    @isTest
    public static void testCreazioneAnagraficaWithPortalUserNotRelatedToContact(){
		Test.startTest();
        Contact contact = [SELECT FirstName, LastName, AccountId, Z_Privacy__c, Account.Z_Partita_IVA__c, Account.Name, Z_MacroCat__c, Z_Ruolo__c,
                                  MailingCountry, MailingCity, MailingStreet, MailingPostalCode, MailingState, Z_Informativa_Privacy__c

                           FROM Contact LIMIT 1];

        Z_PortalUser__c portalUser = [Select Id, Z_Contatto__c FROM Z_PortalUser__c LIMIT 1];
        portalUser.Z_Contatto__c   = null;

        update(portalUser);

        WS_IAM_CreazioneAnagrafica.AnagraficaRequest requestAnagrafica  = new WS_IAM_CreazioneAnagrafica.AnagraficaRequest();
        requestAnagrafica.portaleId                                     = [SELECT Id FROM Z_Portale__c LIMIT 1].Id;
        requestAnagrafica.profilo                                       = '1';
        requestAnagrafica.login                                         = TEST_LOGIN_PORTAL_USER;
        requestAnagrafica.accountId                                     = contact.AccountId;
        requestAnagrafica.privacydati                                   = contact.Z_Privacy__c;
        requestAnagrafica.partitaiva                                    = 'IT10991860155';
        requestAnagrafica.ragsociale                                    = contact.Account.Name;
        requestAnagrafica.nome                                          = contact.FirstName;
        requestAnagrafica.cognome                                       = contact.LastName;
        requestAnagrafica.professione                                   = contact.Z_MacroCat__c;
        requestAnagrafica.ruolo                                         = contact.Z_Ruolo__c;
        requestAnagrafica.nazione                                       = contact.MailingCountry;
        requestAnagrafica.localita                                      = contact.MailingCity;
        requestAnagrafica.indirizzo                                     = contact.MailingStreet;
        requestAnagrafica.cap                                           = contact.MailingPostalCode;
        requestAnagrafica.provincia                                     = contact.MailingState;
        requestAnagrafica.info_Privacy                                  = contact.Z_Informativa_Privacy__c;
        requestAnagrafica.daConvertire                                  = 'Y';
        requestAnagrafica.newsletter                                    = 'N';
        requestAnagrafica.partitaiva                                    = UtilsSObject.generateString(10);
        requestAnagrafica.password                                      = UtilsSObject.generateString(10);

        //Test.startTest();

        WS_IAM_CreazioneAnagrafica.Response webServiceResponse = WS_IAM_CreazioneAnagrafica.creazioneAnagrafica(requestAnagrafica);
        
        contact.Z_Email__c = 'test@bticino.it';
        
        //Change profile
        requestAnagrafica.profilo       = '2';
        requestAnagrafica.daConvertire  = 'N';
        requestAnagrafica.login         = 'test@bticino.it';
        
        webServiceResponse = WS_IAM_CreazioneAnagrafica.creazioneAnagrafica(requestAnagrafica);
        
        requestAnagrafica.daConvertire = 'Y';
        webServiceResponse = WS_IAM_CreazioneAnagrafica.creazioneAnagrafica(requestAnagrafica);
        
        requestAnagrafica.partitaiva = 'IT10991860155';
        webServiceResponse = WS_IAM_CreazioneAnagrafica.creazioneAnagrafica(requestAnagrafica);
        
        requestAnagrafica.indirizzo = '';
        requestAnagrafica.partitaiva = 'IT10991860157';
        webServiceResponse = WS_IAM_CreazioneAnagrafica.creazioneAnagrafica(requestAnagrafica);
        
        requestAnagrafica.portaleId = '';
        webServiceResponse = WS_IAM_CreazioneAnagrafica.creazioneAnagrafica(requestAnagrafica);
        
        Z_Portale__c portal = [SELECT Id, Z_Attivo__c FROM Z_Portale__c LIMIT 1];
        portal.Z_Attivo__c  = false;
        update(portal);
        
        requestAnagrafica.portaleId = portal.Id;
        webServiceResponse = WS_IAM_CreazioneAnagrafica.creazioneAnagrafica(requestAnagrafica); 

        Test.stopTest();
    }

    /**
     * Test other methods
     */
    @isTest
    public static void testClassUtilities(){
        Test.startTest();
        WS_IAM_CreazioneAnagrafica.Response response = new WS_IAM_CreazioneAnagrafica.Response(new WS_IAM_CreazioneAnagrafica.Error('0', 'OK'), new WS_IAM_CreazioneAnagrafica.DatiEntita(UserInfo.getUserId(), 'User'));
        response.err.setMsg('1', 'KO');
        response.setError(new WS_IAM_CreazioneAnagrafica.Error('0', 'OK'));

        System.assert(response.err.code == '0');

        Integer exist = UtilsQueryContact.searchPortalUserByContactId([SELECT Id FROM Contact LIMIT 1].Id);
        System.assert(exist == 0);

        Z_PortalUser__c portalUser  = [SELECT Id, Z_Lead__c, Z_Contatto__c FROM Z_PortalUser__c LIMIT 1];
        portalUser.Z_Contatto__c    = [SELECT Id FROM Contact LIMIT 1].Id;
        update(portalUser);

        exist = UtilsQueryContact.searchPortalUserByContactId(portalUser.Z_Contatto__c);

        System.assert(exist > 0);
        
        WS_IAM_CreazioneAnagrafica.AnagraficaRequest request = new WS_IAM_CreazioneAnagrafica.AnagraficaRequest();
        request.login = TEST_LOGIN_PORTAL_USER;
        
        Contact contact = [SELECT Z_Email__c, Email FROM Contact LIMIT 1];
        
        Boolean checkMail = WS_IAM_CreazioneAnagrafica.checkContactEmailEqualsToLoginOrDefault(request, contact);
        System.assert(checkMail == true);
        
        contact.Email       = '';
        contact.Z_Email__c  = '';
        update(contact);
        
        checkMail = WS_IAM_CreazioneAnagrafica.checkContactEmailEqualsToLoginOrDefault(request, contact);
        System.assert(checkMail == true);

        Account account = [SELECT Id, Z_Codice_Fiscale__c, Z_Partita_IVA__c FROM Account LIMIT 1];
        account.Z_Codice_Fiscale__c = '';
        account.Z_Partita_IVA__c    = '';
        update(account);

        request.accountId = account.Id;
        UtilsQueryAccount.updateAccountInformation(request, new WS_IAM_CreazioneAnagrafica.Response());
        Test.stopTest();
    }
    
}