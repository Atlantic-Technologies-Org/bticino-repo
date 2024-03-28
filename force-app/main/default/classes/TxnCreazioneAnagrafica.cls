/**
 * Class to manage Transaction in WS_IAM_CreazioneAnagrafica.cls
 *
 * @author Gianluca Tessitore
 * @lastUpdate 10/03/2017
 *
 */
public class TxnCreazioneAnagrafica {

	public WS_IAM_CreazioneAnagrafica.AnagraficaRequest request 			{private set; public get;}
	public WS_IAM_CreazioneAnagrafica.Response webServiceResponse 			{private set; public get;}
	public Z_Portale__c portal 												{private set; public get;}
	public static Boolean bothParameters 									{private set; public get;}

	/**
	 * Category Map
	 */
	public static Map<String, String> categoriesMap = new Map<String, String> {
		'1' => '',
		'2' => 'CFI',
		'3' => 'STU',
		'4' => 'VAR'
	};

	public static Boolean upsertContactUsed = false;

	/**
	 * Constructor with params
	 * @param  request            [description]
	 * @param  webServiceResponse [description]
	 * @param  id                 [description]
	 * @param  portal             [description]
	 * @return                    [description]
	 */
	public TxnCreazioneAnagrafica(WS_IAM_CreazioneAnagrafica.AnagraficaRequest request, WS_IAM_CreazioneAnagrafica.Response webServiceResponse, Z_Portale__c portal) {
		this.request 			= request;
		this.webServiceResponse = webServiceResponse;
		this.portal 			= portal;
		bothParameters 			= false;
	}

	/**
	 * Public method to search by ID parameter in request
	 */
	public static void searchAndUpdateByIdParameter(WS_IAM_CreazioneAnagrafica.AnagraficaRequest request, WS_IAM_CreazioneAnagrafica.Response webServiceResponse) {
		System.debug('TxnCreazioneAnagrafica.searchAndUpdateByIdParameter(): start');

		if (String.isNotBlank(request.id) && String.isBlank(request.accountId)) {

			Id objectId = null;

			try {

				objectId = (Id) request.id;

				SObject sOjbectType = objectId.getSobjectType().newSObject();

				if (sOjbectType instanceof Lead) {

					List<Lead> leadList = (List<Lead>) UtilsSObject.getObjectById(objectId);

					//Lead Update operation
					UtilsQueryLead.upsertLead(request, leadList.get(0), webServiceResponse);

				} else if (sOjbectType instanceof Contact) {

					List<Contact> contactList = (List<Contact>) UtilsSObject.getObjectById(objectId);

					//Contact Update operation
					UtilsQueryContact.upsertContact(request, contactList.get(0), webServiceResponse, null);

				} else {}

			} catch (Exception ex) {

				System.debug('TxnCreazioneAnagrafica.searchAndUpdateByIdParameter(): error during ID cast, exception is ' + ex.getMessage());
			}

		}

		System.debug('TxnCreazioneAnagrafica.searchAndUpdateByIdParameter(): done');
	}

	/**
	 * Method to serch by Account ID parameter in request
	 */
	public static String searchAndUpdateByAccountIdParameter(WS_IAM_CreazioneAnagrafica.AnagraficaRequest request, WS_IAM_CreazioneAnagrafica.Response webServiceResponse) {
		System.debug('TxnCreazioneAnagrafica.searchAndUpdateByAccountIdParameter(): start');

		System.debug('TxnCreazioneAnagrafica.searchAndUpdateByAccountIdParameter(): request is ' + request);
		System.debug('TxnCreazioneAnagrafica.searchAndUpdateByAccountIdParameter(): bothParameters is ' + bothParameters);

		String contactId = null;

		if ((String.isNotBlank(request.accountId) && String.isBlank(request.id)) || bothParameters) {

			List<Contact> contactList = UtilsQueryContact.getContactListByFirstnameAndLastnameAndAccountId(request.nome, request.cognome, request.accountId);

			for (Contact contact : contactList) {

				if (WS_IAM_CreazioneAnagrafica.checkContactEmailEqualsToLoginOrDefault(request, contact)) {

					if (UtilsQueryContact.searchPortalUserByContactId(contact.Id) > 0) {

						//Segnala duplicato, create Contact
						contactId = UtilsQueryContact.upsertContact(request, null, webServiceResponse, contact);

					} else {

						//Update Contact
						contactId = UtilsQueryContact.upsertContact(request, contact, webServiceResponse, null);
					}

					return contactId;
				}

			}

			//Serach for Contact with no@mail
			List<Contact> contactWithNoMail = UtilsQueryContact.getContactListByAccountIdAndTitolare(request.accountId);


			if (contactWithNoMail.size() > 0) {

				if (WS_IAM_CreazioneAnagrafica.checkContactEmailEqualsToLoginOrDefault(request, contactWithNoMail.get(0))) {

					if (UtilsQueryContact.searchPortalUserByContactId(contactWithNoMail.get(0).Id) > 0) {

						//Segnala duplicato, create Contact
						contactId = UtilsQueryContact.upsertContact(request, null, webServiceResponse, contactWithNoMail.get(0));

					} else {

						//Update Contact
						contactId = UtilsQueryContact.upsertContact(request, contactWithNoMail.get(0), webServiceResponse, null);
					}

					return contactId;
				}

				//Creazione Contatto associato al Cliente(AccountId on Contact)
				contactId = UtilsQueryContact.upsertContact(request, null, webServiceResponse, null);

			} else {

				//Creazione Contatto associato al Cliente(AccountId on Contact)
				contactId = UtilsQueryContact.upsertContact(request, null, webServiceResponse, null);
			}

		}

		//Update account
		UtilsQueryAccount.updateAccountInformation(request, webServiceResponse);

		System.debug('TxnCreazioneAnagrafica.searchAndUpdateByAccountIdParameter(): done');

		return contactId;
	}

	/**
	 * Method if both ID and ACCOUNT ID are not blank
	 */
	public static void searchAndUpdateByIdAndAccountIdParameters(WS_IAM_CreazioneAnagrafica.AnagraficaRequest request, WS_IAM_CreazioneAnagrafica.Response webServiceResponse) {
		System.debug('TxnCreazioneAnagrafica.searchAndUpdateByIdAndAccountIdParameters(): start');

		if (String.isNotBlank(request.id) && String.isNotBlank(request.accountId)) {

			Id objectId 			= null;
			SObject sOjbectType 	= null;

			try{

				objectId = (Id) request.id;

				sOjbectType = objectId.getSobjectType().newSObject();

			}catch(Exception ex){

			}

			//Is AccountID == contact.AccountId ??
			List<Contact> contactList = sOjbectType != null && sOjbectType instanceof Contact ? (List<Contact>) UtilsSObject.getObjectById(Id.valueOf(request.id)) : new List<Contact>();

			if (contactList.size() > 0 && String.valueOf(contactList.get(0).AccountId) == request.accountId) {

				UtilsQueryContact.upsertContact(request, contactList.get(0), webServiceResponse, null);

			} else {

				bothParameters = true;
				//Start search like AccountId parameter case
				searchAndUpdateByAccountIdParameter(request, webServiceResponse);
			}
		}

		System.debug('TxnCreazioneAnagrafica.searchAndUpdateByIdAndAccountIdParameters(): done');
	}

	/**
	 * Method to search by Login Parameter in request
	 */
	public static void searchAndUpdateByLoginParameter(WS_IAM_CreazioneAnagrafica.AnagraficaRequest request, WS_IAM_CreazioneAnagrafica.Response webServiceResponse) {
		System.debug('TxnCreazioneAnagrafica.searchAndUpdateByLoginParameter(): start');

		if (String.isBlank(request.id) && String.isBlank(request.accountId)) {

			//Get Contact list related to Account ID
			List<Contact> contactList = UtilsQueryContact.getContactListByEmail(request.login);

			//Force to get a Contact
			if (UtilsSObject.isObjectBlank(contactList) || contactList.isEmpty()) {

				contactList = UtilsQueryContact.getContactListByEmailAndAccoutId(request.login, request.accountId);
			}

			//Lead list with Email = input.login
			List<Lead> leadList = UtilsQueryLead.getLeadListByEmail(request.login);

			//Check contactList to find already existing Portal User
			if (!UtilsSObject.isObjectBlank(contactList) && !contactList.isEmpty()) {

				if (UtilsQueryContact.searchPortalUserByContactId(contactList.get(0).Id) == 0) {

					//Update existing Contact
					UtilsQueryContact.upsertContact(request, contactList.get(0), webServiceResponse, null);

				} else {

					//Create NEW Lead
					UtilsQueryLead.upsertLead(request, null, webServiceResponse);
				}

			} else if (leadList.size() > 0) {

				//Update Lead if exist
				if (!UtilsSObject.isObjectBlank(leadList) && !leadList.isEmpty()) {

					//Check Portal User if already exist
					if (UtilsQueryLead.searchPortalUserByLeadId(leadList.get(0).Id) == 0) {

						//Update existing Lead
						UtilsQueryLead.upsertLead(request, leadList.get(0), webServiceResponse);

					} else {

						//Create NEW Lead Information
						UtilsQueryLead.upsertLead(request, null, webServiceResponse);
					}
				}

			} else {

				System.debug('TxnCreazioneAnagrafica.searchAndUpdateByLoginParameter(): upsertLead from here');

				//InputAnagrafica.id is blank, Lead must be created in any case!
				UtilsQueryLead.upsertLead(request, null, webServiceResponse);
			}
		}

		System.debug('TxnCreazioneAnagrafica.searchAndUpdateByLoginParameter(): stop');
	}

}