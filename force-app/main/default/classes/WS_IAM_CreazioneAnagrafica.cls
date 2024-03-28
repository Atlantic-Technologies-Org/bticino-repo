/**
 * Class to manage Web Service Creazione Anagrafica
 *
 * @lastUpdate 10/03/2017
 * @author Gianluca Tessitore
 *
 * Profilo parameter is used in AnagraficaRequest.profilo:
 *
 *     1)Professionista
 *     2)Privato
 *     3)Studente
 *     4)Azienda non del settore
 *
 */
global class WS_IAM_CreazioneAnagrafica {

    /**
     * Domains not valid for registration
     */
    public static Set<String> domainsNotValid = new Set<String> {
        '@BTICINO.IT',
        '@BTICINO.COM',
        '@LEGRAND.IT',
        '@LEGRAND.FR',
        '@LEGRAND.COM'
    };

    public static Set<String> professioniForRequiredRole = new Set<String> {
        'AR',
        'IT',
        'RIV',
        'IMM',
        'IQ',
        'ST',
        'VAR',
        'GD',
        'OEM',
        'EU'
    };

    /**
     * WS Creazione Anagrafica
     * @param  inputAnagrafica [description]
     * @return                 [description]
     */
    webservice static Response creazioneAnagrafica(AnagraficaRequest inputAnagrafica) {

        Response     webServiceResponse = new Response();
        Boolean      inError            = false;
        Boolean      isValidAnagrafica  = false;
        Boolean      validDomain        = false;
        Boolean      validPIVA          = false;
        Z_Portale__c portalToUse        = null;

        System.debug('WS_IAM_CreazioneAnagrafica.creazioneAnagrafica(): start request is ' + inputAnagrafica);

        /**
         * 1) Check request not NULL
         */
        if (UtilsSObject.isObjectBlank(inputAnagrafica)) {
            //Set error in response
            webServiceResponse.err = new Error('8', 'Specificare tutti i dati di input');
            inError                = true;
        }

        /**
         * 2) Request fieds validation
         */
        if (!inError) {

            //Check PIVA
            validPIVA = isValidPIVA(inputAnagrafica, webServiceResponse);

            //Check required fields
            isValidAnagrafica = isValidAnagraficaDaConvertire(inputAnagrafica, false);

            //Update inError variable
            inError = (!validPIVA || !isValidAnagrafica);
        }

        /**
         * Check error and return if necessary
         */
        if (inError) {
            webServiceResponse.err = new Error('8', 'Specificare tutti i dati di input in modo corretto.');
            return webServiceResponse;
        }

        /**
         * 3) Check portaleId to find (inputAnagrafica cannot be NULL!)
         */
        if (!inError) {

            //Check Portal exist and active
            portalToUse = isExistingAndActivePortal(inputAnagrafica, webServiceResponse);
        }

        /**
         * 4) Check valid domain
         */
        if (!inError) {

            //Check Domain validity
            validDomain = isValidDomain(inputAnagrafica);
System.debug('##MIRKO::validDomain FINALE::'+validDomain);
            if (!validDomain) {

                //Set Web Service error
                webServiceResponse.err = new Error('14', 'Dominio non valido');
                inError                = true;
            }
        }

        System.debug('WS_IAM_CreazioneAnagrafica.creazioneAnagrafica(): inError is '           + inError);
        System.debug('WS_IAM_CreazioneAnagrafica.creazioneAnagrafica(): portalToUse is '       + portalToUse);
        System.debug('WS_IAM_CreazioneAnagrafica.creazioneAnagrafica(): isValidAnagrafica is ' + isValidAnagrafica);
        System.debug('WS_IAM_CreazioneAnagrafica.creazioneAnagrafica(): validPIVA is '         + validPIVA);
        System.debug('WS_IAM_CreazioneAnagrafica.creazioneAnagrafica(): validDomain is '       + validDomain);

        //Intialize Transaction control class
        TxnCreazioneAnagrafica transactionTxn = new TxnCreazioneAnagrafica(inputAnagrafica, webServiceResponse, portalToUse);

        /**
         * 5) Search by ID
         */
        if (!inError && !UtilsSObject.isObjectBlank(portalToUse) && isValidAnagrafica && validDomain && validPIVA) {

            //Search by ID parameter when AccountID is blank
            TxnCreazioneAnagrafica.searchAndUpdateByIdParameter(inputAnagrafica, webServiceResponse);

            //Search by AccountID parameter when ID is blank
            TxnCreazioneAnagrafica.searchAndUpdateByAccountIdParameter(inputAnagrafica, webServiceResponse);

            //Search by Login parameter
            TxnCreazioneAnagrafica.searchAndUpdateByLoginParameter(inputAnagrafica, webServiceResponse);

            //Search by both parameters
            TxnCreazioneAnagrafica.searchAndUpdateByIdAndAccountIdParameters(inputAnagrafica, webServiceResponse);
        }

        System.debug('WS_IAM_CreazioneAnagrafica.creazioneAnagrafica(): final response is ' + webServiceResponse);
        return webServiceResponse;
    }


    /**
     * Private method to check PIVA not the same of BTICINO PIVA
     * @param  request            [description]
     * @param  webServiceResponse [description]
     * @return                    [description]
     */
    private static Boolean isValidPIVA(AnagraficaRequest request, Response webServiceResponse) {
        System.debug('WS_IAM_CreazioneAnagrafica.isValidPIVA(): start');

        Utility__c configuration = Utility__c.getInstance();

        if (UtilsSObject.isObjectBlank(configuration) || UtilsSObject.isObjectBlank(request)) return true;

        System.debug('WS_IAM_CreazioneAnagrafica.isValidPIVA(): configuration is ' + configuration);

        if (String.isNotBlank(request.partitaiva) && request.partitaiva.equalsIgnoreCase(configuration.PIVABTICINO__c)) {

            webServiceResponse.err = new Error('9', 'PIVA non corretta.');
            return false;
        }

        System.debug('WS_IAM_CreazioneAnagrafica.isValidPIVA(): done');
        return true;
    }

    /**
     * Private method to check if a Contact with Z_Email__c = inputAnagrafica.login and related Account.Z_Partita_IVA__c = Utility__c.PIVABTICINO__c
     * @param  domain [description]
     * @return        [description]
     */
    private static Boolean isValidDomain(AnagraficaRequest inputAnagrafica) {
        System.debug('WS_IAM_CreazioneAnagrafica.isValidDomain(): start');

        Utility__c configuration = Utility__c.getInstance();

        //Infer nullity on login variable
        if (String.isNotBlank(inputAnagrafica.login)) {

            Boolean found = false;

            for (String domain : domainsNotValid) {

                if (inputAnagrafica.login.toUpperCase().indexOf(domain) > 0) {
System.debug('##MIRKO::found::'+found);
                    found = true;
System.debug('##MIRKO::found::'+found);
                    break;
                }
            }

            if (found) {
System.debug('##MIRKO::ISfound::');
                List<Contact> contactAccountWithPivaBticino = [SELECT Id, AccountId, Account.Z_Partita_IVA__c, Z_Email__c
                                                               FROM   Contact
                                                               WHERE  Z_Email__c = :inputAnagrafica.login
                                                               AND    Account.Z_Partita_IVA__c = :configuration.PIVABTICINO__c];

System.debug('##MIRKO::configuration.PIVABTICINO__c::'+configuration.PIVABTICINO__c);
System.debug('##MIRKO::inputAnagrafica.login::'+inputAnagrafica.login);
System.debug('##MIRKO::inputAnagrafica::'+inputAnagrafica);
System.debug('##MIRKO::contactAccountWithPivaBticino::'+contactAccountWithPivaBticino);

                if (!UtilsSObject.isObjectBlank(contactAccountWithPivaBticino) && !contactAccountWithPivaBticino.isEmpty()) {
System.debug('##MIRKO::DENTRO IF');
                    return String.isNotBlank(contactAccountWithPivaBticino.get(0).Id);
                } else {
System.debug('##MIRKO::DENTRO ELSE');
                    return false;
                }
            }
        }

        System.debug('WS_IAM_CreazioneAnagrafica.isValidDomain(): done, DOMAIN is valid');
        return true;
    }

    /**
     * Private method to check if Contact Email is equal to request login mail or to default mail
     * @param  request [description]
     * @param  contact [description]
     * @return         [description]
     */
    public static Boolean checkContactEmailEqualsToLoginOrDefault(AnagraficaRequest request, Contact contact) {
        System.debug('WS_IAM_CreazioneAnagrafica.checkContactEmailEqualsToLoginOrDefault(): start');

        if (String.isNotBlank(request.login)) {

            if (request.login.equalsIgnoreCase(contact.Email) || request.login.equalsIgnoreCase(contact.Z_Email__c)                       ||
                    ((Cost.EMAIL_DEFAULT.equalsIgnoreCase(contact.Email)      && Cost.EMAIL_DEFAULT.equalsIgnoreCase(contact.Z_Email__c)) ||
                     (Cost.EMAIL_DEFAULT.equalsIgnoreCase(contact.Email)      && String.isBlank(contact.Z_Email__c))                      ||
                     (Cost.EMAIL_DEFAULT.equalsIgnoreCase(contact.Z_Email__c) && String.isBlank(contact.Email))                           ||
                     (String.isBlank(contact.Email)                           && String.isBlank(contact.Z_Email__c)))) {

                return true;
            }

        }

        System.debug('WS_IAM_CreazioneAnagrafica.checkContactEmailEqualsToLoginOrDefault(): done');

        return false;
    }

    /**
     * Method to check if Portal is Active
     * @param  inputAnagrafica [request object]
     * @return Z_Portale__c    [Portal that is active or not]
     */
    private static Z_Portale__c isExistingAndActivePortal(AnagraficaRequest inputAnagrafica, Response webServiceResponse) {
        System.debug('WS_IAM_CreazioneAnagrafica.isExistingAndActivePortal(): start');

        //Initialize PortalList var
        Z_Portale__c portalToReturn = null;

        if (String.isBlank(inputAnagrafica.portaleId)) {

            webServiceResponse.err = new Error('11', 'Portale non esistente');

        } else {

            List<Z_Portale__c> portalList = [SELECT Id, Z_Attivo__c, Z_Area_di_competenza__c FROM Z_Portale__c WHERE Id = :inputAnagrafica.portaleId];

            if (UtilsSObject.isObjectBlank(portalList) || portalList.isEmpty()) {

                //Portal ID was not found
                webServiceResponse.err = new Error('11', 'Portale non esistente');

            } else {

                if (!portalList.get(0).Z_Attivo__c) {

                    //Portal is NOT Active
                    webServiceResponse.err = new Error('11', 'Portale non attivo');
                }

                portalToReturn = portalList.get(0);
            }
        }

        System.debug('WS_IAM_CreazioneAnagrafica.isExistingAndActivePortal(): done');

        return portalToReturn;
    }

    /**
     * Method to check if Anagrafica is daConvertire or not
     * @param  request [request object]
     * @return Boolean [validation OK/KO]
     */
    public static Boolean isValidAnagraficaDaConvertire(AnagraficaRequest request, Boolean fromModifica) {
        System.debug('WS_IAM_CreazioneAnagrafica.isValidAnagraficaDaConvertire(): start, current request is ' + request);
        System.debug('WS_IAM_CreazioneAnagrafica.isValidAnagraficaDaConvertire(): start, current profilo is ' + request.profilo);

        if(fromModifica){

            System.debug('WS_IAM_CreazioneAnagrafica.isValidAnagraficaDaConvertire(): from MODIFICA is ' + fromModifica);

            /**
             * Case 1) Modifica Anagrafica
             */
            if(professioniForRequiredRole.contains(request.professione)){

                if(String.isBlank(request.ruolo)) return false;
            }

            if (String.isBlank(request.nome)          || String.isBlank(request.cognome)      || String.isBlank(request.cap) ||
                String.isBlank(request.portaleId)     || String.isBlank(request.login)        || String.isBlank(request.daConvertire)) {

                return false;
            }

            //Modifica, all data are valid
            return true;
        }

        /**
         * Case 2) Creazione Anagrafica
         */

        //Check first is Anagrafica is to be converted
        Boolean toBeConverted = null;

        //Infer nullity on Request object
        if (!UtilsSObject.isObjectBlank(request) && String.isNotBlank(request.daConvertire)) {

            if ('Y'.equalsIgnoreCase(request.daConvertire) || 'true'.equalsIgnoreCase(request.daConvertire)) {

                toBeConverted = true;

            } else if ('N'.equalsIgnoreCase(request.daConvertire) || 'false'.equalsIgnoreCase(request.daConvertire)) {

                toBeConverted = false;

            } else {

                toBeConverted = false;
            }

        } else {

            toBeConverted = false;
        }

        System.debug('WS_IAM_CreazioneAnagrafica.isValidAnagraficaDaConvertire(): toBeConverted is ' + toBeConverted);

        /**
         * Follow validation fields on 'daConvertire' field value or 'profilo' request value validation
         * In particular for this step if profilo == 1 --> add check validation on professione and ruolo
         */

        if (!toBeConverted) {

            System.debug('WS_IAM_CreazioneAnagrafica.isValidAnagraficaDaConvertire(): follow validation on daConvertire request value!');

            if(!fromModifica && String.isBlank(request.profilo)){
                return false;
            }

            if (String.isBlank(request.nome)     || String.isBlank(request.cognome) ||
                String.isBlank(request.cap)       || String.isBlank(request.login)) {

                return false;
            }

            /*if(String.isBlank(request.idfb) && String.isBlank(request.password)){

                return false;
            }*/

            //All data are valid
            return true;

        } else {

            System.debug('WS_IAM_CreazioneAnagrafica.isValidAnagraficaDaConvertire(): follow validation on profilo value!');

            /**
             * Follow fields validation on 'profilo' field value
             */

            if ('1'.equals(request.profilo) || '4'.equals(request.profilo)) {

                return isValidAnagraficaForProfiloProfessionistaOrAzienda(request, fromModifica);
            }

            if ('2'.equals(request.profilo) || '3'.equals(request.profilo)) {

                return isValidAnagraficaForProfiloPrivatoOrStudente(request, fromModifica);
            }
        }

        //Maybe profilo is not valid, return false (value must be one of {1, 2, 3, 4})
        return false;
    }

    /**
     * Method to check if Anagrafica Request is Valid for Professionista or Azienda (profilo == 1 or profilo == 4)
     * @param  request [Request for WS]
     * @return Booelan [data are valid or not]
     */
    private static Boolean isValidAnagraficaForProfiloProfessionistaOrAzienda(AnagraficaRequest request, Boolean fromModifica) {

        if (UtilsSObject.isObjectBlank(request)) return false;

        //From Modifica Anagrafica Validation fields or From Creazione Anagrafica
        if (String.isBlank(request.login)         || String.isBlank(request.privacydati)  || String.isBlank(request.partitaiva) || String.isBlank(request.ragsociale) ||
                String.isBlank(request.nome)      || String.isBlank(request.cognome)      || String.isBlank(request.professione)|| String.isBlank(request.ruolo)      ||
                String.isBlank(request.nazione)   || String.isBlank(request.localita)     || String.isBlank(request.indirizzo)  || String.isBlank(request.cap)        ||
                String.isBlank(request.provincia) || String.isBlank(request.info_Privacy) || String.isBlank(request.portaleId)) {

            return false;
        }

        //All data are valid
        return true;
    }

    /**
     * Method to check if Anagrafica Request is Valid for Privato or Student (profilo == 2 o profilo == 3)
     * @param  request [Request for WS]
     * @return Booelan [data are valid or not]
     */
    private static Boolean isValidAnagraficaForProfiloPrivatoOrStudente(AnagraficaRequest request, Boolean fromModifica) {

        if (UtilsSObject.isObjectBlank(request)) return false;

        if (String.isBlank(request.portaleId)         || String.isBlank(request.privacydati)  || String.isBlank(request.login)      ||
                String.isBlank(request.nome)          || String.isBlank(request.cognome)      || String.isBlank(request.nazione)    ||
                String.isBlank(request.localita)      || String.isBlank(request.indirizzo)    || String.isBlank(request.cap)        ||
                String.isBlank(request.provincia)     || String.isBlank(request.info_Privacy)) {

            return false;
        }

        //All data are valid
        return true;
    }

    /**
     * Global class to describe Request object
     */
    global class AnagraficaRequest {
        webservice String portaleId;
        webservice String profilo;
        webservice String login;
        webservice String partitaiva;
        webservice String codicefiscale;
        webservice String accountId;
        webservice String ragsociale;
        webservice String nome;
        webservice String cognome;
        webservice String professione;
        webservice String ruolo;
        webservice String telefono;
        webservice String cellulare;
        webservice String nazione;
        webservice String localita;
        webservice String indirizzo;
        webService String numeroIndirizzo;
        webservice String cap;
        webservice String provincia;
        webservice String privacydati;
        webservice String privacypubbBT;
        webservice String newsletter;
        webservice String idfb;
        webservice String info_Privacy;

        /**
         * IAM 2.0, aggiornamenti
         */
        webservice String id;
        webservice String daConvertire;
        webservice String password;

        /**
         * Default constructor
         * @return [description]
         */
        public AnagraficaRequest() {}
    }

    /**
     * Class to manage Response of Web Service
     */
    global class Response {

        webservice Error err;
        webservice DatiEntita datiEntita;

        /**
         * Default constructor
         * @return [description]
         */
        public Response() {
            this.err        = new Error();
            this.datiEntita = new DatiEntita();
        }

        /**
         * Constructor with parameters
         * @param  error  [description]
         * @param  entita [description]
         * @return        [description]
         */
        public Response(Error error, DatiEntita datiEntita) {
            this.err        = error;
            this.datiEntita = datiEntita;
        }

        public void setError(Error error) {
            this.err = error;
        }
    }

    /**
     * Class to manage output
     */
    global class DatiEntita{

        webservice String idEntity;
        webservice String tipoEntita;

        public DatiEntita(){}

        public DatiEntita(String idEntity, String tipoEntita){
            this.idEntity   = idEntity;
            this.tipoEntita = tipoEntita;
        }
    }

    /**
     * Class to manage errors
     *
     * @field code
     * @field description
     *
     */
    global class Error {

        webservice String code;
        webservice String description;

        /**
         * Default constructor
         * @return [description]
         */
        public Error() {
            this.code        = '';
            this.description = '';
        }

        public Error(String code, String description) {
            this.code        = code;
            this.description = description;
        }

        /**
         * Method to set error message
         * @param code        [description]
         * @param description [description]
         */
        public void setMsg(String code, String description) {
            this.code        = code;
            this.description = description;
        }
    }

}