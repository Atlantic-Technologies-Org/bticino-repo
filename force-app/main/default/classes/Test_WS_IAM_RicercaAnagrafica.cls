/**
 * Test Class for WS_IAM_RicercaAnagrafica.cls
 *
 * @lastUpdate 22/02/2017
 * @author Gianluca Tessitore
 */
@isTest
private class Test_WS_IAM_RicercaAnagrafica {

    private static final String TEST_LOGIN_PORTAL_USER = 'atl.tech@test.com';
    private static final String TEST_URL_PORTALE       = 'http://iamtest.bticino.trapella.org';

    /**
     * Method to initialize Test data
     */
    @testSetup
    public static void initializeData() {

        //Call external test class to setup
        Test_WS_IAM_SetupData.setup();
    }

    /**
     * Method to test Ricerca Anagrafica with Z_Portale__c NOT ACTIVE
     */
    @isTest
    public static void testRicercaAnagraficaWithPortaleNonAttivo(){

        Z_Portale__c portal = [SELECT Id, Z_Attivo__c FROM Z_Portale__c LIMIT 1];
        portal.Z_Attivo__c  = false;
        update(portal);

        Test.startTest();

        WS_IAM_RicercaAnagrafica.Request requestObject = new WS_IAM_RicercaAnagrafica.Request();
        requestObject.portaleId                        = portal.Id;
        requestObject.user                             = TEST_LOGIN_PORTAL_USER;
        requestObject.tipouser                         = '1';
        requestObject.login                            = 'Y';

        //Get Response from WEB SERVICE
        WS_IAM_RicercaAnagrafica.Response webServiceResponse = WS_IAM_RicercaAnagrafica.RicercaAnagrafica(requestObject);     

        Test.stopTest();

        System.assert(webServiceResponse.Error.code == '11');
    }

    /**
     * Test method for Ricerca Anagrafica with no Z_PortalUser__c
     */
    @isTest
    public static void testRicercaAnagraficaWithNoZPortalUser(){

        Z_PortalUser__c portalUser = [SELECT Id, Z_isEnabled__c  FROM Z_PortalUser__c LIMIT 1];
        portalUser.Z_isEnabled__c  = false;

        update(portalUser);
        delete(portalUser);

        Test.startTest();

        WS_IAM_RicercaAnagrafica.Request requestObject = new WS_IAM_RicercaAnagrafica.Request();
        requestObject.portaleId                        = [SELECT Id FROM Z_Portale__c LIMIT 1].Id;
        requestObject.user                             = TEST_LOGIN_PORTAL_USER;
        requestObject.tipouser                         = '1';
        requestObject.login                            = 'Y';

        //Get Response from WEB SERVICE
        WS_IAM_RicercaAnagrafica.Response webServiceResponse = WS_IAM_RicercaAnagrafica.RicercaAnagrafica(requestObject);

        Test.stopTest();

        System.assert(webServiceResponse.Error.code == '1');
    }

    /**
     * Test method for Ricerca Anagrafica with no Z_PortalUser__c
     */
    @isTest
    public static void testRicercaAnagraficaWithNoValidPortalId(){

        Z_PortalUser__c portalUser = [SELECT Id, Z_isEnabled__c  FROM Z_PortalUser__c LIMIT 1];
        portalUser.Z_isEnabled__c  = false;

        update(portalUser);
        delete(portalUser);

        Test.startTest();

        WS_IAM_RicercaAnagrafica.Request requestObject = new WS_IAM_RicercaAnagrafica.Request();
        requestObject.portaleId                        = UtilsSObject.generateString(10);
        requestObject.user                             = TEST_LOGIN_PORTAL_USER;
        requestObject.tipouser                         = '1';
        requestObject.login                            = 'Y';

        //Get Response from WEB SERVICE
        WS_IAM_RicercaAnagrafica.Response webServiceResponse = WS_IAM_RicercaAnagrafica.RicercaAnagrafica(requestObject);

        Test.stopTest();

        System.assert(webServiceResponse.Error.code == '11');
    }

    /**
     * Test method for Ricerca Anagrafcie with no Contact or Lead related to Z_PortalUser
     */
    @isTest
    public static void testRicercaAnagraficaWithNoLeadOrContact(){

        Z_PortalUser__c portalUser  = [SELECT Id, Z_Lead__c FROM Z_PortalUser__c LIMIT 1];
        portalUser.Z_Lead__c        = null;
        update(portalUser);

        Lead current = [SELECT Id FROM Lead LIMIT 1];
        delete(current);

        Test.startTest();

        WS_IAM_RicercaAnagrafica.Request requestObject = new WS_IAM_RicercaAnagrafica.Request();
        requestObject.portaleId                        = [SELECT Id FROM Z_Portale__c LIMIT 1].Id;
        requestObject.user                             = TEST_LOGIN_PORTAL_USER;
        requestObject.tipouser                         = '1';
        requestObject.login                            = 'Y';

        //Get Response from WEB SERVICE
        WS_IAM_RicercaAnagrafica.Response webServiceResponse = WS_IAM_RicercaAnagrafica.RicercaAnagrafica(requestObject); 

        Test.stopTest();
    }

    /**
     * Method to test Ricerca Anagrafica with Z_Portale__c ACTIVE and tipouser = 1
     */
    @isTest
    public static void testRicercaAnagraficaWithPortaleAttivoAndTipoUserOne(){

        Z_Portale__c currentPortal = [SELECT Id, Z_Attivo__c FROM Z_Portale__c LIMIT 1];

        Test.startTest();

        WS_IAM_RicercaAnagrafica.Request requestObject = new WS_IAM_RicercaAnagrafica.Request();
        requestObject.portaleId                        = currentPortal.Id;
        requestObject.user                             = TEST_LOGIN_PORTAL_USER;
        requestObject.tipouser                         = '1';
        requestObject.login                            = 'Y';

        //Get Response from WEB SERVICE
        WS_IAM_RicercaAnagrafica.Response webServiceResponse = WS_IAM_RicercaAnagrafica.RicercaAnagrafica(requestObject);

        Test.stopTest();

        System.assert(webServiceResponse.Error.code == '0');
    }

    /**
     * Method to test Ricerca Anagrafica with Z_Portale__c ACTIVE and tipouser = 2
     */
    @isTest
    public static void testRicercaAnagraficaWithPortaleAttivoAndTipoUserTwo(){

        Z_Portale__c currentPortal = [SELECT Id, Z_Attivo__c FROM Z_Portale__c LIMIT 1];

        Test.startTest();

        WS_IAM_RicercaAnagrafica.Request requestObject = new WS_IAM_RicercaAnagrafica.Request();
        requestObject.portaleId                        = currentPortal.Id;
        requestObject.user                             = TEST_LOGIN_PORTAL_USER;
        requestObject.tipouser                         = '2';
        requestObject.login                            = 'Y';

        //Get Response from WEB SERVICE
        WS_IAM_RicercaAnagrafica.Response webServiceResponse = WS_IAM_RicercaAnagrafica.RicercaAnagrafica(requestObject);  

        Test.stopTest();

        System.assert(webServiceResponse.AnagraficaRicercata != null);
    }

    /**
     * Method to test Ricerca Anagrafica with Z_Portale__c ACTIVE and tipouser = 3
     */
    @isTest
    public static void testRicercaAnagraficaWithPortaleAttivoAndTipoUserThree(){

        Z_Portale__c currentPortal = [SELECT Id, Z_Attivo__c FROM Z_Portale__c LIMIT 1];

        Test.startTest();

        WS_IAM_RicercaAnagrafica.Request requestObject = new WS_IAM_RicercaAnagrafica.Request();
        requestObject.portaleId                        = currentPortal.Id;
        requestObject.user                             = [SELECT Id FROM Lead LIMIT 1].Id;
        requestObject.tipouser                         = '3';
        requestObject.login                            = 'N';

        //Get Response from WEB SERVICE
        WS_IAM_RicercaAnagrafica.Response webServiceResponse = WS_IAM_RicercaAnagrafica.RicercaAnagrafica(requestObject);  

        Test.stopTest();

        System.debug(webServiceResponse.AnagraficaRicercata.get(0).isPortalUser == false);
    }

    /**
     * Test method for Ricerca Anagrafica WS using a tipouser not valid
     */
    @isTest
    public static void testRicercaAnagraficaWithUserTypeNotEnabled(){
        Z_Portale__c currentPortal = [SELECT Id, Z_Attivo__c FROM Z_Portale__c LIMIT 1];

        Test.startTest();

        WS_IAM_RicercaAnagrafica.Request requestObject = new WS_IAM_RicercaAnagrafica.Request();
        requestObject.portaleId                        = currentPortal.Id;
        requestObject.user                             = [SELECT Id FROM Lead LIMIT 1].Id;
        requestObject.tipouser                         = '8';
        requestObject.login                            = 'N';

        //Get Response from WEB SERVICE
        WS_IAM_RicercaAnagrafica.Response webServiceResponse = WS_IAM_RicercaAnagrafica.RicercaAnagrafica(requestObject);  

        Test.stopTest();

        System.debug(webServiceResponse.Error.code == '3');
    }

    /**
     * Method to test Ricerca Anagrafica with Z_Portale__c ACTIVE and tipouser = 3 and ID parameter request not 
     */
    @isTest
    public static void testRicercaAnagraficaWithPortaleAttivoAndTipoUserThreeAndIdParameterNotValidForSObject(){
        Z_Portale__c currentPortal = [SELECT Id, Z_Attivo__c FROM Z_Portale__c LIMIT 1];
        String currentLeadId       = String.valueOf([SELECT Id FROM Lead LIMIT 1].Id);

        Test.startTest();

        WS_IAM_RicercaAnagrafica.Request requestObject = new WS_IAM_RicercaAnagrafica.Request();
        requestObject.portaleId                        = currentPortal.Id;
        requestObject.user                             = currentLeadId.substring(0, currentLeadId.length() - 1) + UtilsSObject.generateString(1);
        requestObject.tipouser                         = '3';
        requestObject.login                            = 'N';

        //Get Response from WEB SERVICE
        WS_IAM_RicercaAnagrafica.Response webServiceResponse = WS_IAM_RicercaAnagrafica.RicercaAnagrafica(requestObject);

        requestObject.user = '';
        webServiceResponse = WS_IAM_RicercaAnagrafica.RicercaAnagrafica(requestObject);  

        Test.stopTest();

        System.debug(webServiceResponse.Error.code == '1');
    }

    /**
     * Method to test Ricerca Anagrafica with Z_Portale__c ACTIVE and tipouser = 4
     */
    @isTest
    public static void testRicercaAnagraficaWithPortaleAttivoAndTipoUserFour(){

        Z_Portale__c currentPortal = [SELECT Id, Z_Attivo__c FROM Z_Portale__c LIMIT 1];

        Test.startTest();

        WS_IAM_RicercaAnagrafica.Request requestObject = new WS_IAM_RicercaAnagrafica.Request();
        requestObject.portaleId                        = currentPortal.Id;
        requestObject.user                             = [SELECT Id FROM Lead LIMIT 1].Id;
        requestObject.tipouser                         = '4';
        requestObject.login                            = 'N';

        //Get Response from WEB SERVICE
        WS_IAM_RicercaAnagrafica.Response webServiceResponse = WS_IAM_RicercaAnagrafica.RicercaAnagrafica(requestObject);

        Test.stopTest();

        System.assert(webServiceResponse.AnagraficaRicercata.get(0).isPortalUser == true);
    }

    /**
     * Test method for RicercaAnagrafica with Contact related to Portal User
     */
    @isTest
    public static void testRicercaAnagraficaWithContactOnPortalUser(){
        Test.startTest();
        //Create Contact object
        //22/05/2017:ABorsani:sotituito per CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
        //Contact contact                  = new Contact();
        Contact contact					= TestMethod_Data.creaContact(null);
        contact.RecordTypeId			= [SELECT Id
        									FROM RecordType
        									WHERE DeveloperName = 'Nominativo_Base' LIMIT 1].Id;
        contact.Firstname             	= UtilsSObject.generateString(10);
        contact.Lastname              	= UtilsSObject.generateString(10);
        contact.Salutation            	= 'Sig.';
        contact.MailingStreet         	= 'viale Sarca 223';
        contact.MailingCity           	= 'Milano';
        contact.MailingState          	= 'MI';
        contact.MailingPostalCode     	= '20126';
        contact.MailingCountry        	= 'IT';    
        contact.Phone                 	= UtilsSObject.generateString(10);
        contact.Email                 	= TEST_LOGIN_PORTAL_USER;
        contact.CurrencyIsoCode       	= 'EUR';
        contact.Z_Stato_Nominativo__c 	= Cost.Stato_nominativo_Attivo;
        contact.Z_Cellulare__c        	= UtilsSObject.generateString(10);

        insert(contact);

        //Update Z_PortalUser__c object
        Z_PortalUser__c portalUser = [SELECT Id, Z_Contatto__c, Z_Lead__c FROM Z_PortalUser__c LIMIT 1];
        portalUser.Z_Contatto__c   = [SELECT Id FROM Contact LIMIT 1].Id;
        portalUser.Z_Lead__c       = null;

        update(portalUser);

        Z_Portale__c currentPortal = [SELECT Id, Z_Attivo__c FROM Z_Portale__c LIMIT 1];

        //START TEST
        //Test.startTest();

        //Build Request for WS
        WS_IAM_RicercaAnagrafica.Request requestObject = new WS_IAM_RicercaAnagrafica.Request();
        requestObject.portaleId                        = currentPortal.Id;
        requestObject.user                             = TEST_LOGIN_PORTAL_USER;
        requestObject.tipouser                         = '1';
        requestObject.login                            = 'Y';

        //Get Response from WEB SERVICE
        WS_IAM_RicercaAnagrafica.Response webServiceResponse = WS_IAM_RicercaAnagrafica.RicercaAnagrafica(requestObject);

        Test.stopTest();

        System.assert(webServiceResponse.AnagraficaRicercata.get(0).isPortalUser == true);
    }

    /**
     * Test method for WS Ricerca Anagrafica - aggiornaStorico() method
     */
    @isTest
    public static void testAggiornaStorico(){
        Id portalUserId = [SELECT Id FROM Z_PortalUser__c LIMIT 1].Id;
        String portalId = [SELECT Id FROM Z_Portale__c LIMIT 1].Id;

        Test.startTest();

        WS_IAM_RicercaAnagrafica.aggiornaStorico(new WS_IAM_RicercaAnagrafica.Error(), portalId, portalUserId);

        Test.stopTest();

        System.assert([SELECT Z_ContatoreAccessi__c FROM Z_Storico_Accessi_Portale__c LIMIT 1].Z_ContatoreAccessi__c > 3);
    }

    /**
     * Method to test WS_RicercaAnagrafica
     */
    @isTest
    public static void ricAnag () {
        //-------------------------------------------------1° Test:    portaleId   =   null    --> Specificare tutti i dati input'
        Test.startTest();
        WS_IAM_RicercaAnagrafica.Request    r1  =   new WS_IAM_RicercaAnagrafica.Request();
        r1.portaleId   = null;
        WS_IAM_RicercaAnagrafica.RicercaAnagrafica(r1);
        //-------------------------------------------------2° Test:
        WS_IAM_RicercaAnagrafica.Request    r2  =   new WS_IAM_RicercaAnagrafica.Request();
        //r2.portaleId      =   'a1u8E0000004CCW';
        r2.user         =   'rrotatori@gmail.com';
        r2.tipouser     =   '1';
        r2.login        =   'Y';
        //Creo Portal
        Z_Portale__c            p   =   new Z_Portale__c();
        p.Z_Attivo__c               =   true;
        //p.Z_Portale_Principale__c =   'a1u8E0000004CCDQA2';
        p.Z_URL_Principale__c = true;
        insert p;
        
        r2.portaleId                =   p.Id;
        //Creo Lead
        Lead l6                 =   TestMethod_Data.creaLead();
        l6.Email                =   r2.user;
        insert l6;
        
        //Creo Portal User
        Z_PortalUser__c pu1 =   new Z_PortalUser__c();
        pu1.Z_Login__c      =   r2.user;
        pu1.Z_Lead__c       =   l6.Id;
        insert pu1;
        
        WS_IAM_RicercaAnagrafica.RicercaAnagrafica(r2);
        //-------------------------------------------------3° Test:
        WS_IAM_RicercaAnagrafica.Request    r3  =   new WS_IAM_RicercaAnagrafica.Request();
        //r2.portaleId      =   'a1u8E0000004CCW';
        r3.user         =   'rrotatoriRR@gmail.com';
        r3.tipouser     =   '1';
        r3.login        =   'N';
        //Creo Portal
        Z_Portale__c            p1  =   new Z_Portale__c();
        p1.Z_Attivo__c              =   true;
        //p1.Z_Portale_Principale__c    =   'a1u8E0000004CCDQA2';
        p1.Z_URL_Principale__c = true;
        insert p1;
        
        r3.portaleId                =   p1.Id;
        //Creo Lead
        Lead l7                 =   TestMethod_Data.creaLead();
        l7.Email                =   r3.user;
        insert l7;
        
        //Creo Portal User
        Z_PortalUser__c pu2 =   new Z_PortalUser__c();
        pu2.Z_Login__c      =   r3.user;
        pu2.Z_Lead__c       =   l7.Id;
        insert pu2;
        WS_IAM_RicercaAnagrafica.RicercaAnagrafica(r3);
        //--------------------------------------------------4° Test:
        WS_IAM_RicercaAnagrafica.Request    r4  =   new WS_IAM_RicercaAnagrafica.Request();
        //r2.portaleId      =   'a1u8E0000004CCW';
        //  r4.user         =   ''; <-- CI DEVO METTERE L'ID DEL CONTACT CHE CREO
        r4.tipouser     =   '2';
        r4.login        =   'N';
        //Creo Portal
        Z_Portale__c            p2  =   new Z_Portale__c();
        p2.Z_Attivo__c              =   true;
        //p2.Z_Portale_Principale__c    =   'a1u8E0000004CCDQA2';
        p2.Z_URL_Principale__c = true;
        insert p2;
        r4.portaleId                =   p2.Id;
        
        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c zipcode5           = TestMethod_Data.createCAP();
        insert zipcode5;
        Z_Nazione__c nation5        = TestMethod_data.createNazione();
        insert nation5;
        Z_Codice_Oggetto__c codOgg5     = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg5;
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
        TestMethod_Data.createCampaignCustomSetting();
        //creo Account
        Account acc5 = TestMethod_Data.createAccountNew(zipcode5.Z_Localit__c, zipcode5.Name, zipcode5.Z_provincia__c);
        insert acc5;
        //Creo Contact
        //22/05/2017:ABorsani:sotituito per CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
        //Contact c5              = TestMethod_Data.creaContact();
        //c5.AccountId            = acc5.Id;
        Contact c5				= TestMethod_Data.creaContact(acc5);
        c5.Z_MacroCat__c        =   Cost.MACROCAT_GG;
        c5.Z_Newsletter__c      =   'N';
        insert c5;
        r4.user                 =   c5.Id;
        
        //Creo Lead
        Lead l8                 =   TestMethod_Data.creaLead();
        insert l8;
        //Creo Portal User
        /*Z_PortalUser__c pu3 =   new Z_PortalUser__c();
pu3.Z_Login__c      =   r4.user;
pu3.Z_Lead__c       =   l8.Id;
pu3.Z_Contatto__c   =   c5.Id;
insert pu3;*/
        
        
        WS_IAM_RicercaAnagrafica.RicercaAnagrafica(r4);
        Test.stopTest();        
    }
}