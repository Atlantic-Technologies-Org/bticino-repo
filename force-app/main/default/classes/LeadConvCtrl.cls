/**
*   Author:         Andrea Borsani
*   Company:        Atlantic Technologies S.P.A. - atlantic-technologies.com
*   Creation Date:  11/04/2024
*   Description:
*   Test classes:   Test_LeadConvCtrl
*
**/
public without sharing class LeadConvCtrl {
	
	static final String CLASS_NAME = LeadConvCtrl.class.getName();
	
	@TestVisible
	static final String LEAD_STATUS_CONV = 'Seguito';
	
	@TestVisible
	static final String multipleAccs = 'Multiple Accounts';
	
	static List<String> listFieldQueryAcc = new List<String>{
			getFieldApiName(Account.Name),
			getFieldApiName(Account.BillingStreet),
			getFieldApiName(Account.BillingPostalCode),
			getFieldApiName(Account.BillingCity),
			getFieldApiName(Account.BillingState),
			getFieldApiName(Account.BillingCountry),
			getFieldApiName(Account.Z_Partita_IVA__c),
			getFieldApiName(Account.ClienteAssegnato__c),
			getFieldApiName(Account.JK_Certificato__c),
			getFieldApiName(Account.Z_Stato_Fatt__c)
	};
	
	@AuraEnabled
	public static String queryContacts(String result){
		
		String debugPrefix = '### '+CLASS_NAME+'. queryContacts ';
		
		Account acc =  (Account)JSON.deserialize(result, Account.class);
		System.debug(debugPrefix+'acc '+ acc);
		
		List<Contact> contacts =   [SELECT		Name
		FROM		Contact
		WHERE		AccountId = :acc.Id
		ORDER BY	Name];
		
		System.debug(debugPrefix+'contacts: ' + contacts);
		return JSON.serialize(contacts);
	}
	
	/** Used to manage the conversion toward existing data
	 * @param sAccJSON: existing account in JSON format
	 * @param leadId: lead to be converted
	 * @param sConJSON: contact object is JSON format
	 * @param existingContact: option that establish the contact existence
	 *
	 * @return account id after lead conversion, to redirect the user
	 */
	@AuraEnabled
	public static String convertLeadExistingAccount(String sAccJSON, Id leadId,
			String sConJSON, Boolean existingContact){
		
		String debugPrefix = '### '+CLASS_NAME+'. convertLeadExistingAccount ';
		
		System.debug(debugPrefix+'sAccJSON: ' + sAccJSON);
		System.debug(debugPrefix+'sConJSON: ' + sConJSON);
		
		Account accJSON =  (Account)JSON.deserialize(sAccJSON, Account.class);
		
		Lead currLead	= retrieveLead2ConvertById(leadId);
		Account currAcc =   [SELECT	Id, Z_Partita_IVA__c,
				BillingStreet, BillingPostalCode,
				BillingCity, BillingState,
				JK_Certificato__c, Z_Stato_Fatt__c
		FROM	Account
		WHERE   Id =: accJSON.Id];
		
		System.debug(debugPrefix+'currLead: ' + currLead);
		System.debug(debugPrefix+'currAcc: ' + currAcc);
		
		Savepoint sp = Database.setSavepoint();
		
		if(!currAcc.Z_Stato_Fatt__c && !currAcc.JK_Certificato__c && currLead.Certificato__c){
			
			//P.Iva- Rag.Soc - Indirizzo – Cap – Località – Provincia del lead vengono salvati su Account
			// MacroCategoria rimane quella dell’Account
			// Nome, Cognome e Ruolo e Macrocat vengono salvati sul Contatto.
			
			//Se il contatto esiste e ha una PU viene creato un nuovo contatto in caso contrario si aggiorna
			// il contatto esistente
			//invio mail all’FTC
			//Viene alzato il flag di «Account Certificato»
		
		
		
		}else{
			
			//Patita iva NON viene sovrascritta
			
			//Creo solo un nuovo contatto e Indirizzo – Cap – Località – Provincia del lead vengono salvati
			// sul nuovo Contatto
			//La MacroCategoria rimane quella dell’Account
			//Se il contatto esiste e ha una PU viene creato un nuovo contatto in caso contrario si aggiorna
			// il contatto esistente
		
		
		}
		
		Contact tmpContact;
		if(sConJSON != '"{}"' && sConJSON != null && !existingContact){
			
			tmpContact = (Contact)System.JSON.deserialize(sConJSON, Contact.class);
			
			Account tmpAcc = new Account(
					//Salutation = tmpContact.Salutation,
					//FirstName = tmpContact.FirstName,
					//LastName = tmpContact.LastName
			);
			
			System.debug(debugPrefix+'currentContact: ' + tmpContact);
			updateLeadFields(currLead, tmpAcc, true);
		}
		
		LeadConvMgr lcWS = new LeadConvMgr();
		Database.LeadConvert lc = new Database.LeadConvert();
		
		if(sConJSON != '"{}"' && sConJSON != null && existingContact){
			tmpContact = (Contact)System.JSON.deserialize(sConJSON, Contact.class);
			lc.setContactId(tmpContact.Id);
		}
		
		setConvertOptions(lc, leadId, currAcc);
		
		return lcWS.convertLead(lc);
	}
	
	/** Used to initialize lead fields when should be converted on a new account/contact
	 * @param lea
	 * @param newAcc
	 * @param isNewContact
	 */
	public static void updateLeadFields(Lead lea, Account newAcc, Boolean isNewContact){
		
		//lea.Salutation	= newAcc.Salutation;
		//lea.FirstName	= newAcc.FirstName;
		//lea.LastName	= newAcc.LastName;
		
		if(!isNewContact){
			lea.Company				= newAcc.Name;
			lea.Street				= newAcc.BillingStreet;
			lea.PostalCode			= newAcc.BillingPostalCode;
			lea.City				= newAcc.BillingCity;
			lea.State				= newAcc.BillingState;
			lea.Country				= newAcc.BillingCountry;
			lea.Z_Partita_IVA__c	= newAcc.Z_Partita_IVA__c;
		}
		
		LeadConvMgr lcWS = new LeadConvMgr();
		lcWS.updateLead(lea);
	}
	
	@AuraEnabled
	public static String convertLeadNewAccount(String accountJson, Id leadId){
		
		System.debug('LeadConversionController - convertLeadNewAccount - account: ' + accountJson);
		
		Account newAcc = (Account)System.JSON.deserialize(accountJson, Account.class);
		
		Lead lea = retrieveLead2ConvertById(leadId);
		
		updateLeadFields(lea, newAcc, false);
		
		LeadConvMgr lcWS = new LeadConvMgr();
		
		Database.LeadConvert lc = new Database.LeadConvert();
		
		setConvertOptions(lc, leadId, null);
		
		return lcWS.convertLead(lc);
	}
	
	//
	/** Used when converting toward an existing account
	 * @param acc: existing account to convert the lead to
	 * @param lea: lead to be converted
	 */
	static void initExistingAcc2Convert(Account acc, Lead lea){
		
		/*
		if(lea.FR_LastLabDate__c > acc.FR_LastLabDate__c || acc.FR_LastLabDate__c == null){
			
			acc.FR_LastLabDate__c = lea.FR_LastLabDate__c;
		}
		
		if(lea.FR_LastContactDate__c > acc.FR_LastContactDate__c || acc.FR_LastContactDate__c == null){
			
			acc.FR_LastContactDate__c = lea.FR_LastContactDate__c;
		}
		
		if(lea.FR_Visiteur_legrand_fr__c){
			
			acc.FR_Visiteur_legrand_fr__c = lea.FR_Visiteur_legrand_fr__c;
		}
		 */
		
		if(String.isNotBlank(lea.Email)){
			//acc.PersonEmail = lea.Email;
		}
		
		LeadConvMgr lcWS = new LeadConvMgr();
		lcWS.updateAccount(acc);
	}
	
	/** Used to set the parameters for lead conversion on existing data
	 * @param lc: object to be used for conversion
	 * @param leadId: lead to be converted
	 * @param acc:	optional existing account the lead should be converted to
	 */
	static void setConvertOptions(Database.LeadConvert lc, Id leadId, Account acc){
		
		lc.setLeadId(leadId);
		
		if(acc != null){
			lc.setAccountId(acc.Id);
		}
		
		lc.setConvertedStatus(LEAD_STATUS_CONV);
		lc.setOwnerId(UserInfo.getUserId());
		lc.setDoNotCreateOpportunity(true);
	}
	
	/** Retrieves updated data from the lead
	 * @param leadId
	 *
	 * @return
	 */
	static Lead retrieveLead2ConvertById(Id leadId){
		
		return [SELECT  Id, IsCompleted__c, Certificato__c,
				FirstName, LastName, Street, PostalCode,
				City, State, Z_Partita_IVA__c
		FROM    Lead
		WHERE   Id =: leadId];
	}
	
	public class InitWrap{
		
		@AuraEnabled
		public Account newAccount;
		
		@AuraEnabled
		public String defAcc;
		
		@AuraEnabled
		public String defaultLookupString;
		
		@AuraEnabled
		public String sFieldsQueryAcc;
	}
	
	/** Initializes the new account in case the lead should be converted on new record
	 * @param lea
	 *
	 * @return
	 */
	public static Account newAccount(Lead lea){
		
		return new Account( Name            	= lea.Company,
				BillingStreet		= lea.Street,
				BillingPostalCode	= lea.PostalCode,
				BillingCity			= lea.City,
				BillingState		= lea.State,
				BillingCountry		= lea.Country,
				Z_Partita_IVA__c	= lea.Z_Partita_IVA__c
		);
	
	}
	public static String preDefaultAccountLookup(Lead lea){
		
		String debugPrefix = '### '+CLASS_NAME+'.preDefaultAccountLookup ';
		
		String name2Search = lea.Company;
		
		List<SObject> listSObj =  InputLookupCtrl.fetchRecords(
				Account.SObjectType.getDescribe().getName(),
				listFieldQueryAcc,
				name2Search);
		
		List<Account> listAcc = (List<Account>) listSObj;
		System.debug(debugPrefix+'listAcc: ' + listAcc);
		
		if (!listAcc.isEmpty() && listAcc.size()==1) {
			return JSON.serialize(listAcc[0]);
		} else if (!listAcc.isEmpty() && listAcc.size()>1) {
			return multipleAccs;
		} else {
			return null;
		}
	}
	
	
	
	@AuraEnabled
	public static InitWrap initComponent(Id leadId){
		
		String debugPrefix = '### '+ CLASS_NAME+'.checkTypology ';
		
		InitWrap iw = new InitWrap();
		
		Lead lea = [SELECT  Id, FirstName, LastName, Street, PostalCode, City,
				Country, Z_Partita_IVA__c, Certificato__c, IsCompleted__c
		FROM    Lead
		WHERE   Id =: leadId];
		
		System.debug(debugPrefix+'lea: ' + lea);
		
		iw.newAccount = newAccount(lea);
		
		iw.defAcc = preDefaultAccountLookup(lea);
		
		if(iw.defAcc != null && iw.defAcc != multipleAccs){
			Account tmpAcc = (Account)JSON.deserialize(iw.defAcc, Account.class);
			iw.defaultLookupString  = processDefaultAccount(tmpAcc);
		} else {
			iw.defaultLookupString = multipleAccs;
		}
		
		iw.sFieldsQueryAcc  =    formatFieldsQueryAcc();
		return iw;
	}
	
	static String formatFieldsQueryAcc(){
		
		return String.join(listFieldQueryAcc,',');
	}
	
	public static String processDefaultAccount(Account acc){
		
		List<String>    listFields  =   new List<String>{
				formatFieldLookup(acc.Name),
				formatFieldLookup(acc.BillingStreet),
				formatFieldLookup(acc.BillingPostalCode),
				formatFieldLookup(acc.BillingCity),
				formatFieldLookup(acc.BillingState),
				formatFieldLookup(acc.BillingCountry),
				formatFieldLookup(acc.Z_Partita_IVA__c)
		};
		
		return formatDefaultString(listFields);
	}
	
	static String formatFieldLookup(String value){
		
		return String.isNotBlank(value)? value: '';
	}
	
	static String formatDefaultString(List<String> listStr){
		
		String defStr = '';
		
		Boolean isFirst = true;
		
		for(String str: listStr){
			
			if(String.isNotBlank(str)){
				
				defStr += (!isFirst? ' - ' : '') + str;
				isFirst = false;
			}
		}
		
		return defStr;
	}
	
	/** Retrieves the API name of the field: in this way the field is used through button "Where is it used?"
	 * @param sObjFld
	 *
	 * @return
	 */
	public static String getFieldApiName(SObjectField sObjFld){
		
		return sObjFld.getDescribe().getName();
	}
	
	/** Used to format error messages in Aura
	 * @param errorMessage
	 *
	 * @return
	 */
	public static String getFormattedAuraMessage(String errorMessage){
		
		Integer startIndex = errorMessage.indexOf(', ');
		String msgs = errorMessage.substring(startIndex+1);
		return msgs;
	}
	
	/**
	 * Nested class that manages the lead conversion
	 */
	public without sharing class LeadConvMgr{
		
		String INNER_CLASS_NAME = CLASS_NAME+'.'+LeadConvMgr.class.getName();
		String debugPrefix = '### '+INNER_CLASS_NAME+' ';
		
		Account accUpdAfter;
		Contact conUpdAfter;
		
		//***************** to avoi account/contact fiels override due existing lead standard mapping
		Lead leadBefore;
		//
		
		/** Initializes the account to be update after lead conversion transaction
		 * @param acc
		 */
		public void setAccToUpdAfter(Account acc){
			accUpdAfter = acc;
		}
		
		/** Initializes the contact to be included within the lead conversion transaction
		 * @param con
		 */
		public void setConToUpd(Contact con){
			conUpdAfter = con;
		}
		
		public String convertLead(Database.LeadConvert lc){
			
			Savepoint sp;
			
			try{
				
				if(accUpdAfter!=null || conUpdAfter!=null){
					sp = Database.setSavepoint();
				}
				
				Database.LeadConvertResult lcr = Database.convertLead(lc);
				System.debug(debugPrefix+'lcr '+lcr);
				
				if(accUpdAfter!=null){
					update accUpdAfter;
				}
				
				if(conUpdAfter!=null){
					update conUpdAfter;
				}
				
				return lcr.getAccountId();
			
			} catch (Exception exc){
				
				if(sp!=null){
					Database.rollback(sp);
				}
				
				System.debug(debugPrefix+'Exception: ' + exc.getMessage() + ' - ' + exc.getLineNumber());
				if(exc.getDmlType(0) == StatusCode.RECORD_IN_USE_BY_WORKFLOW){
					exc.setMessage('Il prospect è in uso da un processo pianificato: '+
							'contattare l\'amministratore per ulteriori informazioni.');
				}
				throw new AuraHandledException(getFormattedAuraMessage(exc.getMessage()));
			}
		}
		
		public void updateAccount(Account currentAccount){
			try{
				update currentAccount;
			} catch (Exception exc){
				throw new AuraHandledException(getFormattedAuraMessage(exc.getMessage()));
			}
		}
		
		public void updateLead(Lead currentLead){
			try{
				update currentLead;
			} catch (Exception exc){
				System.debug(debugPrefix+'Exception: ' + exc.getMessage() + ' - ' + exc.getLineNumber());
				throw new AuraHandledException(getFormattedAuraMessage(exc.getMessage()));
			}
		}
	}
}