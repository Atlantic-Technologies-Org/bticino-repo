global class WS_IAM_RecuperoPassword {
	
	webservice static Response recuperoPassword(String idAnagrafica){

		Id objectId 				= null;
		Response webServiceResponse = new Response();

		//Check required fields
		if(String.isBlank(idAnagrafica)){
			return new Response(new Error('-1', 'Specificare tutti i campi di input'));
		}

		try{

			//Try to cast ID
			objectId = (Id) idAnagrafica;

			//Build Sobject to know if ID is a Lead or a Contact
			SObject sObj = objectId.getSobjectType().newSObject();

			if (sObj instanceof Lead) {

                //Get Lead Password
                Lead lead = [SELECT Id, Z_PasswordTmp__c FROM Lead WHERE Id = :objectId LIMIT 1];
                webServiceResponse = !UtilsSObject.isObjectBlank(lead) ? new Response(lead.Z_PasswordTmp__c) : new Response();

            } else if (sObj instanceof Contact) {

                //Contact 
                Contact contact = [SELECT Id, Z_PasswordTmp__c FROM Contact WHERE Id = :objectId LIMIT 1];
                webServiceResponse = !UtilsSObject.isObjectBlank(contact) ? new Response(contact.Z_PasswordTmp__c) : new Response();

            } else {

            	//Unable to parse ID to Salesforce Lead/Contact object
				webServiceResponse.err = new Error('-1', 'ID nella richiesta non appartiene ad alcun oggetto di tipo Lead/Contact');
            }

		}catch(Exception ex){

			//Unable to parse ID to Salesforce Object ID
			webServiceResponse.err = new Error('-1', 'Errore durante la conversione dell\' ID.');			
		}

		return webServiceResponse;
	}

	/**
	 * Class to manage Web Service Response
	 */
	global class Response{

		//Error
		webservice Error err;
		//Password
		webservice String password;

		//Default constructor
		public Response(){
			this.err      = new Error('0', Cost.WS_Valid_Code);
			this.password = '';
		}

		/**
		 * Another constructor
		 * @param  error [description]
		 * @return       [description]
		 */
		public Response(Error error){
			this.err 	  = error;
			this.password = '';
		}

		/**
		 * Constructor with output param
		 * @param  outputPassword [description]
		 * @return                [description]
		 */
		public Response(String outputPassword){
			this.err      = new Error('0', Cost.WS_Valid_Code);
			this.password = outputPassword;
		}
	}

	/**
	 * Class to manage errors
	 */
	global class Error{

		webservice String code;
		webservice String description;

		/**
		 * Constructor with params
		 * @param  code        [description]
		 * @param  description [description]
		 * @return             [description]
		 */
		public Error(String code, String description){
			this.code 		 = code;
			this.description = description;
		}
	}

}