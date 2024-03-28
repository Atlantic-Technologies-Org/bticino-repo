/**
 * Private test class to initialize data in some classes
 */
@isTest
public class Test_WS_IAM_SetupData {

	private static final String TEST_LOGIN_PORTAL_USER = 'atl.tech@test.com';
    private static final String TEST_URL_PORTALE       = 'http://iamtest.bticino.trapella.org';

    @TestVisible
    static final String PIVA_VALIDA = 'IT03970540963';
    
	public static void setup(){
		
		Campaign__c campaign              = new Campaign__c();
		campaign.SetupOwnerId             = UserInfo.getUserId();
        campaign.CurrencyIsoCode          = 'EUR';
        campaign.DaInviare__c             = 'Da Inviare';
        campaign.NomeCartaceo__c          = 'Informativa sulla privacy - Email';
        campaign.NonValido__c             = 'Non Valido';
        campaign.Spedito__c               = 'Spedito';
        campaign.TemplatePrivacy__c       = 'Posta elettronica: Informativa Privacy';
        campaign.Z_StdEmail__c            = TEST_LOGIN_PORTAL_USER;
        campaign.IdUserAlertMail__c       = UserInfo.getUserId();
        campaign.MansConExcluded__c       = 'TITOLARE,SOCIO TITOLARE,DIRETTORE OPERATIVO,DIRETTORE COMMERCIALE,RESP. UFF. VENDITE, RESP.UFF. TECNICO';
        campaign.MinutiPrimaDiUnlockCM__c = 30;
		
		system.runAs(new User(id=UserInfo.getUserId())){
        	insert(campaign);
		}
		
		Z_Portale__c portal                 = new Z_Portale__c();
        portal.Z_Abilitazione_WS__c         = true;
        portal.Z_Attivo__c                  = true;
        portal.Z_RichiestaCodiceFiscale__c  = false;
        portal.Z_URL_Principale__c          = true;
        portal.Z_Portale_Principale__c      = null;

        //Formula, depends on Z_URL_Principale__c or  Z_Portale_Principale__r.Z_ConversioneLead__c
        portal.Z_ConversioneLead__c         = true;

        insert(portal);

        Lead lead                            = new Lead();
        lead.Lastname                        = UtilsSObject.generateString(10);
        lead.Firstname                       = UtilsSObject.generateString(10);
        lead.Email                           = TEST_LOGIN_PORTAL_USER;
        lead.Company                         = 'Atlantic Technologies';
        lead.Salutation                      = 'Sig.';
        lead.Company                         = UtilsSObject.generateString(10);
        lead.Street                          = UtilsSObject.generateString(10);
        lead.City                            = 'Milano';
        lead.State                           = 'MI';
        lead.PostalCode                      = '20126';
        lead.Country                         = 'IT';
        lead.Status                          = 'Aperto';
        lead.Z_Macrocategoria__c             = 'IQ';
        lead.Z_Ruolo__c                      = 'Titolare/Amministratore';
        lead.Z_Area_Competenza__c            = 'WEB - Portale Web';
        lead.Z_CodiceFiscale__c              = UtilsSObject.generateString(16);
        lead.Z_Telefono_Contatto__c          = '0744546533';
        lead.Z_Cellulare_Contatto__c         = '3245466890';
        lead.Z_Privacy__c                    = 'Y';
        lead.Z_PrivacyPubblicita__c          = 'Y';
        lead.Z_Newsletter__c                 = 'N';
        lead.Z_AttesaConfermaUserName__c     = false;
        lead.Z_PortaleReg__c                 = portal.Id;
        lead.Z_Facebook_ID__c                = UtilsSObject.generateString(10);
        lead.Z_Informativa_Privacy__c        = 'N';
        lead.Z_PasswordTmp__c                = 'testPassword';

        insert(lead);

        Lead toDelete                            = new Lead();
        toDelete.Lastname                        = UtilsSObject.generateString(10);
        toDelete.Firstname                       = UtilsSObject.generateString(10);
        toDelete.Email                           = 'test.bticino.user@test.com';
        toDelete.Company                         = 'Atlantic';
        toDelete.Salutation                      = 'Sig.';
        toDelete.Company                         = UtilsSObject.generateString(10);
        toDelete.Street                          = UtilsSObject.generateString(10);
        toDelete.City                            = 'Milano';
        toDelete.State                           = 'MI';
        toDelete.PostalCode                      = '20126';
        toDelete.Country                         = 'IT';
        toDelete.Status                          = 'Aperto';
        toDelete.Z_Macrocategoria__c             = 'IQ';
        toDelete.Z_Ruolo__c                      = 'Titolare/Amministratore';
        toDelete.Z_Area_Competenza__c            = 'WEB - Portale Web';
        toDelete.Z_CodiceFiscale__c              = UtilsSObject.generateString(16);
        toDelete.Z_Telefono_Contatto__c          = '0744546533';
        toDelete.Z_Cellulare_Contatto__c         = '3245466890';
        toDelete.Z_Privacy__c                    = 'Y';
        toDelete.Z_PrivacyPubblicita__c          = 'Y';
        toDelete.Z_Newsletter__c                 = 'N';
        toDelete.Z_AttesaConfermaUserName__c     = false;
        toDelete.Z_PortaleReg__c                 = portal.Id;
        toDelete.Z_Facebook_ID__c                = UtilsSObject.generateString(10);
        toDelete.Z_Informativa_Privacy__c        = 'N';
        toDelete.Z_PasswordTmp__c                = 'testPassword';
        toDelete.Z_DaCancellare__c               = true;

        insert(toDelete);

        Z_PortalUser__c portalUser = new Z_PortalUser__c();
        portalUser.Name            = System.now() + UtilsSObject.generateString(10);
        portalUser.Z_isEnabled__c  = true;
        portalUser.Z_Login__c      = TEST_LOGIN_PORTAL_USER;
        portalUser.Z_Lead__c       = lead.Id; 

        insert(portalUser);

        Z_Storico_Accessi_Portale__c portalAccess = new Z_Storico_Accessi_Portale__c();
        portalAccess.Z_ContatoreAccessi__c        = 3;
        portalAccess.Z_UtentePortale__c           = portalUser.Id;
        portalAccess.Z_Portale_Web__c             = portal.Id;
        portalAccess.Z_Ultimo_Accesso__c          = System.now();

        insert(portalAccess);

        UserPermission__c userPermission            = new UserPermission__c();
        userPermission.SetupOwnerId                 = UserInfo.getUserId();
        userPermission.Z_BypassDisattivaTrigger__c  = false;

        insert(userPermission);

        Z_Nazione__c nation     = new Z_Nazione__c();
        nation.Name             = 'Italia';
        nation.Z_Codice__c      = 'IT';
        nation.Z_NazioneDE__c   = 'Italien';
        nation.Z_NazioneEN__c   = 'Italy';
        nation.Z_NazioneES__c   = 'Italia';
        nation.Z_NazioneFR__c   = 'Italie';
        nation.Z_NazionePT__c   = 'Itália';

        insert(nation);

        User current = [SELECT Id, Z_Disattiva_Trigger__c FROM User WHERE Id = :UserInfo.getUserId()];
        current.Z_Disattiva_Trigger__c = true;

        update(current);

        Utility__c utilityConfiguration     = new Utility__c();
        utilityConfiguration.PIVABTICINO__c = 'IT10991860155';
        utilityConfiguration.SetupOwnerId   = UserInfo.getUserId();

        insert(utilityConfiguration);

        Z_Codice_Oggetto__c codiceOggetto    = new Z_Codice_Oggetto__c();
        codiceOggetto.Z_Oggetto__c           = Cost.OGGETTO_CLIENTE;
        codiceOggetto.Z_Inizio__c            = 50000;
        codiceOggetto.Z_Fine__c              = 70000;
        codiceOggetto.Z_Ultimo_Utilizzato__c = 60000;

        insert(codiceOggetto);

        Codice_Servizi__c codiceServizi     = new Codice_Servizi__c();
        codiceServizi.Name                  = 'CS';
        codiceServizi.Z_LowerBound_CScat__c = 100;
        codiceServizi.Z_LowerBound_CSstd__c = 10000000;
        codiceServizi.Z_UpperBound_CScat__c = 999;
        codiceServizi.Z_UpperBound_CSstd__c = 99999999;

        insert(codiceServizi);
    }

    /**
     * Test method for classes that manages query on object
     */
    @isTest
    public static void testUtilityClasses(){
        setup();

        //Insert Account
        Account account             = new Account();
        account.Name                = UtilsSObject.generateString(10);
        account.BillingPostalCode   = '20126';
        account.BillingStreet       = 'viale Sarca 223';
        account.BillingCity         = 'MILANO';
        account.BillingCountry      = 'IT';
        account.BillingState        = 'MI';
        account.Z_Codice_Fiscale__c = '';
        account.Z_Partita_IVA__c    = PIVA_VALIDA;

        insert(account);

        //Insert Contact
        //22/05/2017:ABorsani:sotituito per CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
        //Contact contact                  = new Contact();
        Contact contact					= TestMethod_Data.creaContact(account);
        contact.FirstName                = UtilsSObject.generateString(10);
        contact.LastName                 = Cost.cognome_TITOLARE;
        contact.MailingCity              = 'Milano';
        contact.MailingCountry           = 'IT';
        contact.MailingPostalCode        = '20126';
        contact.MailingStreet            = 'viale Sarca 223';
        contact.Phone                    = '3420992681';
        contact.Salutation               = 'Sig.';
        //contact.AccountId                = account.Id;
        contact.Z_Privacy__c             = 'Y';
        contact.Z_MacroCat__c            = Cost.MacroCat_IQ;
        contact.Z_Ruolo__c               = 'Titolare/Amministratore';
        contact.MailingState             = 'IT';
        contact.Z_Informativa_Privacy__c = 'test info_Privacy';
        contact.Email                    = TEST_LOGIN_PORTAL_USER;
        contact.Z_Newsletter__c          = 'N';

        insert(contact);

        Lead current = [SELECT Id, Firstname, Lastname, Email FROM Lead LIMIT 1];

        Test.startTest();

        List<Lead> leadList = UtilsQueryLead.getLeadListByNameAndLastnameAndEmail(current.Firstname, current.Lastname, current.Email);
        System.assert(!leadList.isEmpty());

        Integer portalUserExist = UtilsQueryLead.searchPortalUserByLeadId(Id.valueOf(current.Id));
        System.assert(portalUserExist == 1);

        WS_IAM_CreazioneAnagrafica.AnagraficaRequest request = new WS_IAM_CreazioneAnagrafica.AnagraficaRequest();
        WS_IAM_CreazioneAnagrafica.Response response         = new WS_IAM_CreazioneAnagrafica.Response();

        request.nome      = contact.Firstname;
        request.cognome   = contact.Lastname;
        request.login     = contact.Email;
        request.accountId = contact.AccountId;
        request.portaleId = [SELECT Id FROM Z_Portale__c LIMIT 1].Id;
        UtilsQueryLead.convertLead2Account(current.Id, request, response);

        List<Contact> contactList = UtilsQueryContact.getContactListByEmailAndAccoutId(contact.Email, contact.AccountId);
        System.assert(!contactList.isEmpty());

        contactList = UtilsQueryContact.getContactListByAccountIdAndTitolare(contact.AccountId);
        System.assert(!contactList.isEmpty());

        UtilsQueryContact.updateContactOnPortalUser(String.valueOf(current.Id), String.valueOf(contact.Id), response, true);
        contactList = (List<Contact>) UtilsSObject.getObjectById(contact.Id);
        System.assert(!contactList.isEmpty());

        //Database.executeBatch(new Batch_DeleteContactLead(), 100);

        Test.stopTest();
    }
}