/**
 * Class to manage queries on Contact
 * Test classes:	Test_WS_IAM_SetupData
 * @lastUpdate 10/03/2017
 * @author Gianluca Tessitore
 */
public without sharing class UtilsQueryContact {

	public static final String CLASS_NAME = UtilsQueryContact.class.getName();
	
	//Variable to check if Contact is new or existing record
    public static Boolean isNewContactObject = true;

	/**
	 * Method to get a Contact List by name, lastname, accountId
	 * @param  contactFirstname [description]
	 * @param  contactLastname  [description]
	 * @param  accountId        [description]
	 * @return                  [description]
	 */
	public static List<Contact> getContactListByFirstnameAndLastnameAndAccountId(String contactFirstname, String contactLastname, String accountId){

		if(String.isBlank(contactFirstname) || String.isBlank(contactLastname) || String.isBlank(accountId)) return new List<Contact>();

		List<Contact> contactList = [SELECT  AccountId, Z_Facebook_ID__c, Id, Email, Z_Email__c, FirstName, LastName, Z_Qualifica_Contatto__c,
                                             Z_Telefono__c, Z_Cellulare__c, MailingStreet, MailingPostalCode,
                                             MailingCity, MailingState, MailingCountry, Z_Privacy__c,
                                             Z_PrivacyPubblicita__c, Z_Newsletter__c, Z_DataAccessoPortale__c,
                                             Z_AttesaConfermaUserName__c, Z_PortaleReg__c,
                                             Account.Z_Codice_Fiscale__c, Z_Ruolo__c, Z_MacroCat__c, Z_Nominativo_Principale__c
                                     FROM    Contact
                                     WHERE   FirstName = :contactFirstname
                                     AND     LastName  = :contactLastname
                                     AND     AccountId = :accountId];

        return !UtilsSObject.isObjectBlank(contactList) && !contactList.isEmpty() ? contactList : new List<Contact>();
	}

	/**
	 * Method to get a Contact List by email, lastname, accountId
	 * @param  contactEmail    [description]
	 * @param  accountId       [description]
	 * @return                 [description]
	 */
	public static List<Contact> getContactListByEmailAndAccoutId(String contactEmail, String accountId){

		if(String.isBlank(contactEmail) || String.isBlank(accountId)) return new List<Contact>();

		List<Contact> contactList =  [SELECT AccountId, Z_Facebook_ID__c, Id, Email, Z_Email__c, FirstName, LastName, Z_Qualifica_Contatto__c,
					                         Z_Telefono__c, Z_Cellulare__c, MailingStreet, MailingPostalCode,
					                         MailingCity, MailingState, MailingCountry, Z_Privacy__c,
					                         Z_PrivacyPubblicita__c, Z_Newsletter__c, Z_DataAccessoPortale__c,
					                         Z_AttesaConfermaUserName__c, Z_PortaleReg__c,
					                         Account.Z_Codice_Fiscale__c, Z_Ruolo__c, Z_MacroCat__c, Z_Nominativo_Principale__c
					                  FROM   Contact
					                  WHERE  (Email    = :contactEmail OR Z_Email__c = :contactEmail) 
					                  AND    LastName  = :Cost.cognome_TITOLARE 
					                  AND    AccountId = :accountId];

		return !UtilsSObject.isObjectBlank(contactList) && !contactList.isEmpty() ? contactList : new List<Contact>();
	}

    /**
     * Method to get a Contact List by email, lastname, accountId
     * @param  contactEmail    [description]
     * @param  accountId       [description]
     * @return                 [description]
     */
    public static List<Contact> getContactListByAccountIdAndTitolare(String accountId){

        if(String.isBlank(accountId)) return new List<Contact>();

        List<Contact> contactList =  [SELECT AccountId, Z_Facebook_ID__c, Id, Email, Z_Email__c, FirstName, LastName, Z_Qualifica_Contatto__c,
                                             Z_Telefono__c, Z_Cellulare__c, MailingStreet, MailingPostalCode,
                                             MailingCity, MailingState, MailingCountry, Z_Privacy__c,
                                             Z_PrivacyPubblicita__c, Z_Newsletter__c, Z_DataAccessoPortale__c,
                                             Z_AttesaConfermaUserName__c, Z_PortaleReg__c,
                                             Account.Z_Codice_Fiscale__c, Z_Ruolo__c, Z_MacroCat__c, Z_Nominativo_Principale__c
                                      FROM   Contact 
                                      WHERE  LastName  = :Cost.cognome_TITOLARE 
                                      AND    AccountId = :accountId];

        return !UtilsSObject.isObjectBlank(contactList) && !contactList.isEmpty() ? contactList : new List<Contact>();
    }

	/**
	 * Method to get a Contact List by email
	 * @param  email [description]
	 * @return       [description]
	 */
	public static List<Contact> getContactListByEmail(String email){

		if(String.isBlank(email)) return new List<Contact>();

		List<Contact> contactList =  [SELECT AccountId, Z_Facebook_ID__c, Id, Email, Z_Email__c, FirstName, LastName, Z_Qualifica_Contatto__c,
					                         Z_Telefono__c, Z_Cellulare__c, MailingStreet, MailingPostalCode,
					                         MailingCity, MailingState, MailingCountry, Z_Privacy__c,
					                         Z_PrivacyPubblicita__c, Z_Newsletter__c, Z_DataAccessoPortale__c,
					                         Z_AttesaConfermaUserName__c, Z_PortaleReg__c,
					                         Account.Z_Codice_Fiscale__c, Z_Ruolo__c, Z_MacroCat__c, Z_Nominativo_Principale__c
					                  FROM   Contact
					                  WHERE  (Email    = :email OR Z_Email__c = :email)];

		return !UtilsSObject.isObjectBlank(contactList) && !contactList.isEmpty() ? contactList : new List<Contact>();			           

	}

	/**
     * Private method to Upsert Contact information
     * @param inputAnagrafica   [request object]
     * @param portal            [Portal object]
     * @param isContactToCreate [boolean for insert contact operation]
     * @param contactIdToUpdate [ID of contact to update]
     */
    public static String upsertContact(WS_IAM_CreazioneAnagrafica.AnagraficaRequest inputAnagrafica, Contact contactIdToUpdate, WS_IAM_CreazioneAnagrafica.Response webServiceResponse, Contact duplicatedContact) {
    
		String debugPrefix = '### '+CLASS_NAME+'.upsertContact(): ';
		System.debug(debugPrefix+ 'start');

        System.debug(debugPrefix+ 'contactIdToUpdate is ' + contactIdToUpdate);
        System.debug(debugPrefix+ 'inputAnagrafica is ' + inputAnagrafica);

        isNewContactObject = UtilsSObject.isObjectBlank(contactIdToUpdate);
		
        List<Z_Portale__c> portalToUse = [SELECT	Id, Z_Attivo__c, Z_Area_di_competenza__c
											FROM	Z_Portale__c
											WHERE	Id = :inputAnagrafica.portaleId
											LIMIT	1];

        Contact contact                             =   !UtilsSObject.isObjectBlank(contactIdToUpdate)       ? contactIdToUpdate                          						: new Contact();
        contact.AccountId                           =   String.isNotBlank(inputAnagrafica.accountId)         ? inputAnagrafica.accountId                                        : !UtilsSObject.isObjectBlank(contactIdToUpdate) ? contactIdToUpdate.AccountId : null;   
        contact.Z_EmailTmp__c                       =   String.isNotBlank(inputAnagrafica.login)             ? inputAnagrafica.login                      						: contact.Z_EmailTmp__c;
        contact.Z_Email__c                          =   String.isNotBlank(inputAnagrafica.login)             ? inputAnagrafica.login                      						: contact.Z_Email__c;
        contact.Email                               =   String.isNotBlank(inputAnagrafica.login)             ? inputAnagrafica.login                      						: contact.Email;
        contact.FirstName                           =   String.isNotBlank(inputAnagrafica.nome)              ? inputAnagrafica.nome                       						: contact.FirstName;
        contact.LastName                            =   String.isNotBlank(inputAnagrafica.cognome)           ? inputAnagrafica.cognome                    						: contact.LastName;
		//contact.Z_MacroCat__c                       =   String.isBlank(inputAnagrafica.professione)          ? TxnCreazioneAnagrafica.categoriesMap.get(inputAnagrafica.profilo): inputAnagrafica.professione;
        contact.Z_Telefono__c                       =   String.isNotBlank(inputAnagrafica.telefono)          ? inputAnagrafica.telefono                   						: contact.Z_Telefono__c;
        contact.Z_Cellulare__c                      =   String.isNotBlank(inputAnagrafica.cellulare)         ? inputAnagrafica.cellulare                  						: contact.Z_Cellulare__c;
        contact.MailingPostalCode                   =   String.isNotBlank(inputAnagrafica.cap)               ? inputAnagrafica.cap                        						: contact.MailingPostalCode;
        contact.MailingCity                         =   String.isNotBlank(inputAnagrafica.localita)          ? inputAnagrafica.localita                   						: contact.MailingCity;
        contact.MailingState                        =   String.isNotBlank(inputAnagrafica.provincia)         ? inputAnagrafica.provincia                  						: contact.MailingState;
        contact.MailingCountry                      =   String.isNotBlank(inputAnagrafica.nazione)           ? inputAnagrafica.nazione                    						: contact.MailingCountry;
        contact.Z_Privacy__c                        =   String.isNotBlank(inputAnagrafica.privacydati)       ? inputAnagrafica.privacydati                						: contact.Z_Privacy__c;
        contact.Z_PrivacyPubblicita__c              =   String.isNotBlank(inputAnagrafica.privacypubbBT)     ? inputAnagrafica.privacypubbBT              						: contact.Z_PrivacyPubblicita__c;
        contact.Z_Newsletter__c                     =   String.isNotBlank(inputAnagrafica.newsletter)        ? inputAnagrafica.newsletter                 						: contact.Z_Newsletter__c;
        contact.Z_DataAccessoPortale__c             =   Datetime.now();
        contact.Z_PortaleReg__c                     =   String.isNotBlank(inputAnagrafica.portaleId)         ? inputAnagrafica.portaleId                  						: !UtilsSObject.isObjectBlank(portalToUse) ? portalToUse.get(0).Id : null;
        contact.Z_Nominativo_Principale__c          =   !UtilsSObject.isObjectBlank(contactIdToUpdate)       ? contactIdToUpdate.Z_Nominativo_Principale__c                     : false;
        contact.Z_Facebook_ID__c                    =   String.isNotBlank(inputAnagrafica.idfb)              ? inputAnagrafica.idfb                       						: contact.Z_Facebook_ID__c;
        contact.Z_Informativa_Privacy__c            =   String.isNotBlank(inputAnagrafica.info_Privacy)      ? inputAnagrafica.info_Privacy               						: contact.Z_Informativa_Privacy__c;
        contact.Z_PasswordTmp__c                    =   String.isNotBlank(inputAnagrafica.password)          ? inputAnagrafica.password                   						: contact.Z_PasswordTmp__c;
        contact.Z_ReferenteOriginale__c             =   !UtilsSObject.isObjectBlank(duplicatedContact) 	     ? duplicatedContact.Id 											: null;
        contact.ADSF__HouseNumber__c                =   String.isNotBlank(inputAnagrafica.numeroIndirizzo)   ? inputAnagrafica.numeroIndirizzo                                  : contact.ADSF__HouseNumber__c;
        contact.Z_DataInvioMailReg__c               =   Datetime.now();
        
		//29/06/2022:ABorsani:added for BICSWT-1255 Bloccare modifica ruolo se il contatto che si registra è già presente a BIC
		if(isNewContactObject){
		//
			//14/03/2023:MMARINELLI: BICSWT-1500 Bloccare modifica Macrocategoria a livello di Contatto in fase di registrazione dipendenti
			contact.Z_MacroCat__c                       =   String.isBlank(inputAnagrafica.professione)          ? TxnCreazioneAnagrafica.categoriesMap.get(inputAnagrafica.profilo): inputAnagrafica.professione;
			//14/03/2023:MMARINELLI: BICSWT-1500 Bloccare modifica Macrocategoria a livello di Contatto in fase di registrazione dipendenti
			contact.Z_Ruolo__c                          =   ('1'.equals(inputAnagrafica.profilo) || '2'.equals(inputAnagrafica.profilo) || '3'.equals(inputAnagrafica.profilo)) ?
															'Titolare/Amministratore':
															String.isNotBlank(inputAnagrafica.ruolo) ? inputAnagrafica.ruolo : contact.Z_Ruolo__c;
			
		//29/06/2022:ABorsani:added for BICSWT-1255 Bloccare modifica ruolo se il contatto che si registra è già presente a BIC
		}
		//
		
        contact.Z_AttesaConfermaUserName__c         =   isNewContactObject ? true : false;
        contact.Z_StopSendPrivacy__c                =  'Y'.equals(inputAnagrafica.daConvertire) && !isNewContactObject ? true : false;

        if (!'Y'.equals(contact.Z_Newsletter__c) && 'Y'.equals(inputAnagrafica.newsletter)) {

            contact.Z_Data_Sott_NL__c     = Datetime.now();
            contact.Z_Disiscrizione_NL__c = null;

        } else if ('Y'.equals(contact.Z_Newsletter__c) && 'N'.equals(inputAnagrafica.newsletter)) {

            contact.Z_Disiscrizione_NL__c = datetime.now();
        }

        String infoPrivacy = String.isBlank(inputAnagrafica.info_Privacy) ? '' : inputAnagrafica.info_Privacy;

        if(String.isBlank(contact.Id) || !infoPrivacy.equals(contact.Z_Informativa_Privacy__c)){

            contact.Z_Data_Sottoscrizione_Informativa__c = Datetime.now();
        }
		
        SavePoint savePtn = Database.setSavepoint();

        try {
	
			System.debug(debugPrefix + 'preparing contact upsert '+contact);
			
			//29/06/2022:ABorsani:added to update Z_Ruolo__c only when lead does not exist
			//                      BICSWT-1255 Bloccare modifica ruolo se il contatto che si registra è già presente a BIC
			if(!isNewContactObject){
				SObject sobj                = (SObject) contact;
				Map<String, Object> mapSObj = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(sObj));
				mapSObj.remove(Schema.Contact.Z_Ruolo__c.getDescribe().getName());
				contact = (Contact) JSON.deserialize(JSON.serialize(mapSObj), Schema.Contact.class);
				System.debug(debugPrefix + 'contact after JSON '+contact);
			}
			//
			
            upsert(contact);

            webServiceResponse.datiEntita = new WS_IAM_CreazioneAnagrafica.DatiEntita(contact.Id, 'Contact');
            webServiceResponse.err        = new WS_IAM_CreazioneAnagrafica.Error('0', Cost.WS_Valid_Code);

            System.debug(debugPrefix + 'Contact upserted successfully!');

        } catch (System.DmlException e) {

            Database.rollback(savePtn);
            webServiceResponse.err = new WS_IAM_CreazioneAnagrafica.Error('9', 'Inserimento nuovo Contact fallito per il seguente motivo: ' + e.getMessage() + ', ' + e.getLineNumber());
	
			System.debug(debugPrefix+ 'exception during contact upsert is ' + e.getMessage() + ', ' + e.getLineNumber());
        }

        /**
         * Step to Update blank Fiscal Code/PIVA on Account related to Contact.
         *
         * If request Fiscal Code (inputAnagrafica.codicefiscale) or request P.IVA (inputAnagrafica.partitaiva) is NOT NULL
         * and Contact.Account.Z_Codice_Fiscale__c is NULL or Contact.Account.Z_Partita_IVA__c is NULL, update Account with request information!!!
         */
        if (!UtilsSObject.isObjectBlank(inputAnagrafica) && (String.isNotBlank(inputAnagrafica.codicefiscale) || String.isNotBlank(inputAnagrafica.partitaiva))) {

            UtilsQueryAccount.updateAccountInformation(inputAnagrafica, webServiceResponse);
        }

        System.debug(debugPrefix+ 'done');

        return contact.Id;
    }

    /**
	 * Private method to update Portal User Information
	 * @param leadId    [description]
	 * @param contactId [description]
	 */
	public static void updateContactOnPortalUser(String leadId, String contactId, WS_IAM_CreazioneAnagrafica.Response webServiceResponse, Boolean contactUpserted) {
		
		String debugPrefix = '### '+CLASS_NAME+'.updateContactOnPortalUser(): ';
		System.debug(debugPrefix+ 'start');

		List<Z_PortalUser__c> portalUserList = [SELECT	Id, Z_Contatto__c, Z_Lead__c
												FROM	Z_PortalUser__c
												WHERE	(Z_Lead__c = :leadId OR Z_Contatto__c = :contactId)];

		if (!UtilsSObject.isObjectBlank(portalUserList)) {

			SavePoint savePtn = Database.setSavepoint();

			try {

				String leadToDelete = portalUserList.get(0).Z_Lead__c;

				portalUserList.get(0).Z_Contatto__c = String.isNotBlank(contactId) ? Id.valueOf(contactId) : null;
				portalUserList.get(0).Z_Lead__c     = null;

				//Update Portal User
				update(portalUserList.get(0));

				//Delete Lead related to Portal User
				if(String.isNotBlank(leadToDelete) && contactUpserted) delete([SELECT Id FROM Lead WHERE Id = :leadToDelete]);

				webServiceResponse.err = new WS_IAM_CreazioneAnagrafica.Error('0', Cost.WS_Valid_Code);

			} catch (System.DmlException ex) {

				Database.rollback(savePtn);
				webServiceResponse.err = new WS_IAM_CreazioneAnagrafica.Error('9', 'Aggiornamento Portal User fallito per il seguente motivo: ' + ex.getMessage());
			}
		}

		System.debug(debugPrefix+ 'done');
	}

	/**
     * Method to return COUNT of Z_PortalUser__c with specific Z_Contatto__c
     * @param  contactId [description]
     * @return           [description]
     */
    public static Integer searchPortalUserByContactId(Id contactId) {
		
		String debugPrefix = '### '+CLASS_NAME+'.searchPortalUserByContactId(): ';
		
        System.debug(debugPrefix+ 'start');

        if (String.isBlank(contactId)) return 0;

        List<Z_PortalUser__c> portalUserList = [SELECT	Id, Z_Lead__c, Z_Contatto__c
												FROM	Z_PortalUser__c
												WHERE	Z_Contatto__c = :contactId];
		
		integer result = (UtilsSObject.isObjectBlank(portalUserList) || portalUserList.isEmpty())? 0 : portalUserList.size();
		
        System.debug(debugPrefix+ 'done');
        return result;
    }

}