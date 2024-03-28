/**
 * Web Service - Ricerca Anagrafica
 *
 * @lastUpdate 22/02/2017
 * @author Gianluca Tessitore
 */
global class WS_IAM_RicercaAnagrafica {

    /**
     * Constructor of WEB SERVICE
     * @param  req [description]
     * @return     [description]
     */
    webservice static Response RicercaAnagrafica(Request req) {

        Error       err         =   new Error();
        Response    respo       =   new Response();
        Id          tmpId;
        boolean     isError     = false;
        boolean     estrazione  = false;

        try {

            System.debug('WS_IAM_RicercaAnagrafica.RicercaAnagrafica(): request object is ' + req);

            if (!UtilsSObject.isObjectBlank(req) &&
                    String.isNotBlank(req.user)      &&
                    String.isNotBlank(req.portaleId) &&
                    String.isNotBlank(req.tipouser)  &&
                    String.isNotBlank(req.login)) {

                //Retrieve Z_Portale__c object
                List<Z_Portale__c> listPortal = [SELECT Id, Z_Attivo__c, Z_ConversioneLeadForm__c FROM  Z_Portale__c WHERE Id = :req.portaleId];

                System.debug('WS_IAM_RicercaAnagrafica.RicercaAnagrafica(): listaPortali is ' + listPortal);

                //Check if list is not empty
                if (!listPortal.isEmpty()) {

                    //Check if portal is active
                    if (!listPortal[0].Z_Attivo__c) {

                        err.setMsg('11', 'Portale non attivo');
                        System.debug('WS_IAM_RicercaAnagrafica.RicercaAnagrafica(): portal not active');

                    } else {

                        /**
                         * Login Ricerca by tipouser value
                         * TIPO USER = 1
                         */

                        if ('1'.equals(req.tipouser)) {

                            //Check on Z_PortalUser__c object a Lead/COntact ID
                            List<Z_PortalUser__c> listUserPortal = [SELECT Id, Z_Macrocategoria_JSON__c, Z_Lead__c, Z_Contatto__c, Z_Login__c FROM Z_PortalUser__c WHERE Z_Login__c = : req.user];

                            if (!listUserPortal.isEmpty()) {

                                //Z_PortalUser__c is found!

                                if (String.isNotBlank(listUserPortal[0].Z_Lead__c)) {

                                    System.debug('WS_IAM_RicercaAnagrafica.RicercaAnagrafica(): LeadID found');

                                    //Update Historical Access
                                    if('Y'.equals(req.login)) aggiornaStorico(err, req.portaleId, listUserPortal[0].Id);

                                    //Create response object
                                    respo = anagraficaLead(err, listUserPortal[0].Z_Lead__c, respo, req);

                                } else if (String.isNotBlank(listUserPortal[0].Z_Contatto__c)) {

                                    System.debug('WS_IAM_RicercaAnagrafica.RicercaAnagrafica(): ContactID found');

                                    /**
                                     * Contact ID found
                                     */

                                    //Update Historical Access
                                    if('Y'.equals(req.login)) aggiornaStorico (err, req.portaleId, listUserPortal[0].Id);

                                    //Create response object
                                    respo = anagraficaContact(err, listUserPortal[0].Z_Contatto__c, respo, req);

                                } else {

                                    err.setMsg('1', 'Nessuna anagrafica trovata');
                                    System.debug('WS_IAM_RicercaAnagrafica.RicercaAnagrafica(): nor LeadID neither ContactID was found on Z_Portale__c');

                                }

                            } else {

                                err.setMsg('1', 'Nessuna anagrafica trovata');
                                System.debug('WS_IAM_RicercaAnagrafica.RicercaAnagrafica(): no Z_PortalUser__c found');

                            }

                            /**
                             * Ricerca Login is the same for tipouser 2 or 3 (NEW) or 4 (NEW)
                             * @param  '4'.equals(req.tipouser) [description]
                             * @return                          [description]
                             */

                        } else if ('2'.equals(req.tipouser) || '3'.equals(req.tipouser) || '4'.equals(req.tipouser)) {

                            /**
                             * TIPO USER = 2 (the same for 3 and 4)
                             */

                            if ('Y'.equals(req.login)) {

                                err.setMsg('13', 'Valore Login non consentito per Tipo User = 2 ');
                                System.debug('WS_IAM_RicercaAnagrafica.RicercaAnagrafica(): cannot receive tipouser = 2 and login = Y');

                            } else {

                                try {

                                    //Try to cast ID into Salesforce ID object
                                    tmpId = (Id) req.user;

                                } catch (Exception e) {

                                    err.setMsg('12', 'Id Lead/Contact non valido');
                                    isError = true;
                                    System.debug('WS_IAM_RicercaAnagrafica.RicercaAnagrafica(): exception during cast of ID object, is ' + e.getMessage() + ' ' + e.getLineNumber());

                                }

                                System.debug('WS_IAM_RicercaAnagrafica.RicercaAnagrafica(): PROCESS IS IN ERROR? ' + isError);

                                if (!isError) {

                                    //Create Contact or Lead depending on ID type
                                    SObject sObj = tmpId.getSObjectType().newSObject();

                                    if (sObj instanceof Contact) {

                                        respo = anagraficaContact(err, req.user, respo, req);

                                    } else if (sObj instanceof Lead) {

                                        respo = anagraficaLead(err, req.user, respo, req);

                                    } else {

                                        err.setMsg('1', 'Nessun risultato trovato');

                                    }

                                    System.debug('WS_IAM_RicercaAnagrafica.RicercaAnagrafica(): response object is ' + respo);
                                }
                            }

                        } else {

                            err.setMsg('12', 'Tipo User non consentito');
                            System.debug('WS_IAM_RicercaAnagrafica.RicercaAnagrafica(): tipo user non consentito');

                        }
                    }

                    /**
                     * Update response object with utentePortale field, set to true (IAM Light 2.0)
                     * Set isPortalUser of tipouser = {1, 3, 4}
                     */
                    if (!UtilsSObject.isObjectBlank(respo) && !UtilsSObject.isObjectBlank(respo.AnagraficaRicercata) && respo.AnagraficaRicercata.size() > 0) {

                        //Retrieve Z_POrtalUser__c related to userId (Contact/Lead)
                        List<Z_PortalUser__c> portalUserList = [SELECT Id, Z_Contatto__c, Z_Lead__c FROM Z_PortalUser__c WHERE Z_Contatto__c = :respo.AnagraficaRicercata.get(0).userId OR Z_Lead__c = :respo.AnagraficaRicercata.get(0).userId];

                        if (UtilsSObject.isObjectBlank(portalUserList)) portalUserList = new List<Z_PortalUser__c>();

                        //Anagrafica was found, so set isPortalUser = true
                        respo.AnagraficaRicercata.get(0).isPortalUser = portalUserList.size() > 0;
                    }


                } else {

                    err.setMsg('11', 'Portale non esistente');
                    System.debug('WS_IAM_RicercaAnagrafica.RicercaAnagrafica(): Z_Portale__c not found');

                }

            } else {

                err.setMsg('8', 'Specificare tutti i dati input');
                System.debug('WS_IAM_RicercaAnagrafica.RicercaAnagrafica(): all request fields must be not blank');
            }

            respo.Error  = err;

        } catch (Exception e) {

            err             = new Error();
            err.code        = '-1';
            err.description = 'Errore generico: ' + e;
            respo.Error     = err;

            System.debug('WS_IAM_RicercaAnagrafica.RicercaAnagrafica(): exception during process is ' + e.getMessage() + ' ' + e.getLineNumber());
        }

        System.debug('WS_IAM_RicercaAnagrafica.RicercaAnagrafica(): done, final response is ' + respo);
        return respo;
    }

    /**
     * Request class used by WEB SERVICE
     *
     * @field portaleId [to query Z_Portale__c object]
     * @field user      [to query Z_PortalUser__c obejct]
     * @field tipouser  [1/2/3/4]
     * @field login     [to execute convertLead2Account() method for tipouser = 1]
     */
    global class Request {

        webservice String   portaleId;
        webservice String   user;
        webservice String   tipouser;
        webservice String   login;

        /**
         * Constructor
         * @return [description]
         */
        public Request() {
            portaleId   = '';
            user        = '';
            tipouser    = '';
            login       = '';
        }
    }

    /**
     * Class used to display information about Contact/Account
     */
    global class AnagraficaRicercata {
        webservice String userId;             //Contact.Id
        webservice String profilo;            //Contact.Z_ProfiloIAM__c; ---> TODO [in fase di analisi col cliente]
        webservice String login;              //Contact.Email_IAM__c;
        webservice String partitaiva;         //Account. Z_Partita_IVA__c
        webservice String ragsociale;         //Account.Name;
        webservice String codicefiscale;      //Account.Z_Codice_Fiscale__c;
        webservice String nome;               //Contact.FirstName
        webservice String cognome;            //Contact.LastName
        webservice String ruolo;              //Contact.Z_Qualifica_Contatto__c
        webservice String professione;        //Contact.Z_Lavoro_in__c
        webservice String via;                //Contact.MailingStreet
        webservice String civico;             //Contact.ADSF__HouseNumber__c
        webservice String cap;                //Contact.MailingPostalCode
        webservice String citta;              //Contact.MailingCity
        webservice String provincia;          //Contact.MailingState
        webservice String nazione;            //Contact.MailingCountry
        webservice String telefono;           //Contact.Z_Telefono__c
        webservice String cellulare;          //Contact.Z_Cellulare__c
        webservice String privacydati;        //Contact.Z_Privacy__c
        webservice String privacypubbBT;      //Contact.Z_PrivacyPubblicita__c
        webservice String newsletter;         //Contact.Z_Newsletter__c
        webservice String accountId;          //Account.Id
        webservice String contactId;          //Contact.Id
        webservice String leadId;             //Lead.Id
        webservice String macrocategoria;     //Utente Portale.Z_Macrocategoria_JSON__c
        webservice String classeMH;           //Account. Z_Classe_MyHome__c
        webservice Decimal punteggioMHweb;     //Account. Z_Punteggio__c
        webservice Decimal punteggioMHpro;     //Account. Z_Punteggio_MHPro__c
        webservice String statoMYweb;         //Account.Z_Stato_MHWeb__c
        webservice String ftcmail;            //Account.Owner.Email
        webservice String ftcnome;            //Account.Owner.First Name + ‘ ‘ + Account.Owner.Last Name
        webservice String idfacebook;         //Contact. Z_Facebook_ID__c
        webservice String portalispeciali;    //Contact. Z_Portali_Speciali__c
        webservice Boolean isConvertedLead;   //select isconverted    from lead where ConvertedAccountId = accid
        webservice String convertedLeadId;    //select id             from lead where ConvertedAccountId = accid
        webservice String info_Privacy;       // Nuovo campo inserito per Gestione Privacy IAM
        webservice Boolean verifica_Macrocat; //Only Lead
        webservice String email;
        webservice String emailCallCenter;

        //IAM Light 2.0
        webservice Boolean isPortalUser;

        public AnagraficaRicercata() {
            userId          = '';
            profilo         = '';
            login           = '';
            partitaiva      = '';
            ragsociale      = '';
            codicefiscale   = '';
            nome            = '';
            cognome         = '';
            ruolo           = '';
            professione     = '';
            via             = '';
            civico          = '';
            cap             = '';
            citta           = '';
            provincia       = '';
            nazione         = '';
            telefono        = '';
            cellulare       = '';
            privacydati     = '';
            privacypubbBT   = '';
            newsletter      = '';
            accountId       = '';
            contactId       = '';
            leadId          = '';
            macrocategoria  = '';       //Utente Portale Z_Macrocategoria_JSON__c
            classeMH        = '';
            punteggioMHweb  = null;
            punteggioMHpro  = null;
            statoMYweb      = '';
            ftcmail         = '';
            ftcnome         = '';
            idfacebook      = '';
            portalispeciali = '';
            isConvertedLead = false;
            convertedLeadId = '';
            info_Privacy    = '';
            verifica_Macrocat = false; //EScudo 03/08/17
            email           = '';
            emailCallCenter = '';

            //IAM Light 2.0
            isPortalUser    = false;
        }
    }

    /**
     * Response class that contains a list of AnagraficaRicercata object
     */
    global class Response {

        webservice List<AnagraficaRicercata> AnagraficaRicercata = new List<AnagraficaRicercata>();
        webservice Error Error;
    }

    /**
     * Class used to manage errors
     *
     * @field code        [Error code]
     * @field description [Error description]
     *
     */
    global class Error {

        webservice String code;
        webservice String description;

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

    /**
     * Method to update Historical Portal Access
     * @param err           [description]
     * @param portaleId     [description]
     * @param utentePortale [description]
     */
    @testVisible
    static void aggiornaStorico (Error err, String portaleId, Id utentePortale) {
        System.debug('WS_IAM_RicercaAnagrafica.aggiornaStorico(): start');

        List<Z_Storico_Accessi_Portale__c> listStorAccPor = [SELECT  Id, Z_Ultimo_Accesso__c, Z_ContatoreAccessi__c
                FROM    Z_Storico_Accessi_Portale__c
                WHERE   Z_Portale_Web__c = :portaleId
                                           AND     Z_UtentePortale__c = :utentePortale];

        System.debug('WS_IAM_RicercaAnagrafica.aggiornaStorico(): listStorAccPor is ' + listStorAccPor);

        //Set Database save point
        Savepoint savePtn = Database.setSavepoint();

        try {

            //Check if Storico Accessi exist first, or has to be created
            if (!UtilsSObject.isObjectBlank(listStorAccPor) && !listStorAccPor.isEmpty()) {

                listStorAccPor[0].Z_Ultimo_Accesso__c   = DateTime.now();
                listStorAccPor[0].Z_ContatoreAccessi__c = Integer.valueOf(listStorAccPor[0].Z_ContatoreAccessi__c) + 1;

                update listStorAccPor;
                err.setMsg('0', 'Record Aggiornato nello Storico Accessi.');
                System.debug('WS_IAM_RicercaAnagrafica.aggiornaStorico(): listStorAccPor updated without errors ' + listStorAccPor);

            } else {

                Z_Storico_Accessi_Portale__c newRecordStorico = new Z_Storico_Accessi_Portale__c();
                newRecordStorico.Z_Portale_Web__c             = portaleId;
                newRecordStorico.Z_UtentePortale__c           = utentePortale;
                newRecordStorico.Z_Ultimo_Accesso__c          = DateTime.now();
                newRecordStorico.Z_ContatoreAccessi__c        = 1;

                insert newRecordStorico;
                err.setMsg('0', 'Inserito Record nello Storico Accessi.');
                System.debug('WS_IAM_RicercaAnagrafica.aggiornaStorico(): Z_Storico_Accessi_Portale__c was created without errors ' + newRecordStorico);
            }

        } catch (System.DmlException e) {

            err.setMsg('9', e.getMessage());

            //Rollback updates
            Database.rollback(savePtn);
            System.debug('WS_IAM_RicercaAnagrafica.aggiornaStorico(): exception thrown is ' + e.getMessage() + ' ' + e.getLineNumber());

        }
    }

    /**
     * Method to create Response object with Account information (OUTPUT of Web Service)
     * @param  err        [description]
     * @param  conId      [description]
     * @param  resp       [description]
     * @param  tipoUtente [description]
     * @return            [description]
     */
    static Response anagraficaContact(Error err, String conId, Response resp, Request req) {
        System.debug('WS_IAM_RicercaAnagrafica.anagraficaContact(): start');

        AnagraficaRicercata anagRicercata   =   new AnagraficaRicercata();

        List<Contact> listCon = [SELECT  Z_Informativa_Privacy__c, Z_Portali_Speciali__c, Id, Z_Email__c, ADSF__HouseNumber__c, Z_Facebook_ID__c, Z_EmailTmp__c,
                                 Account.Z_Partita_IVA__c, Account.Name, Account.Z_Codice_Fiscale__c, FirstName, LastName, MailingStreet,
                                 MailingPostalCode, MailingCity, MailingState, MailingCountry, Z_Telefono__c, Z_Ruolo__c, Z_Cellulare__c, Z_Privacy__c,
                                 Z_PrivacyPubblicita__c, Z_Newsletter__c, Account.Id, Account.Z_Classe_MyHome__c, Z_MacroCat__c, Account.Z_Punteggio__c,
                                 Account.Z_Punteggio_MHPro__c, Account.Owner.Email, Account.Owner.FirstName, Account.Owner.LastName, Email, Account.BillingStreet,
                                 Account.ADSF__HouseNumber__c, Account.BillingPostalCode, Account.BillingCity, Account.BillingCountry, Account.BillingState
                                 FROM    Contact
                                 WHERE   Id = :conId
                                              AND     Z_DaCancellare__c = false];

        System.debug('WS_IAM_RicercaAnagrafica.anagraficaContact(): lista contatti is ' + listCon);

        if (!listCon.isEmpty()) {

            System.debug('WS_IAM_RicercaAnagrafica.anagraficaContact(): userId is ' + listCon[0].Id);

            //Get Login Portal User if exist
            List<Z_PortalUser__c> portalUserList = [SELECT Z_Login__c FROM Z_PortalUser__c WHERE Z_Contatto__c = :listCon[0].Id];

            //Check portal user List
            if (UtilsSObject.isObjectBlank(portalUserList)) portalUserList = new List<Z_PortalUser__c>();

            anagRicercata.userId = listCon[0].Id;

            if ('2'.equals(req.tipouser)) {

                anagRicercata.login = listCon[0].Z_EmailTmp__c;

            } else if ('3'.equals(req.tipouser)) {

                /**
                 * Tipouser 3
                 *
                 * Mail priority: 1) Login Portal User --> Z_PortalUser__c.Z_Login__c
                 *                2) Email (FTC)       --> Account.Owner.Email
                 *                3) Email (CC)        --> Contact.Z_Email__c or Lead.Z_Email__c
                 */

                anagRicercata.login = !UtilsSObject.isObjectBlank(portalUserList) && String.isNotBlank(portalUserList.get(0).Z_Login__c) ? portalUserList.get(0).Z_Login__c : String.isNotBlank(listCon[0].Email) ? listCon[0].Email : listCon[0].Z_Email__c;

            } else if ('4'.equals(req.tipouser)) {

                /**
                 * Tipouser 4
                 *
                 * Mail priority: 1) Login Portal User --> Z_PortalUser__c.Z_Login__c
                 *                2) Email (CC)        --> Contact.Z_Email__c or Lead.Z_Email__c
                 *                3) Email (FTC)       --> Account.Owner.Email
                 */
                anagRicercata.login = !UtilsSObject.isObjectBlank(portalUserList) && String.isNotBlank(portalUserList.get(0).Z_Login__c) ? portalUserList.get(0).Z_Login__c : String.isNotBlank(listCon[0].Z_Email__c) ? listCon[0].Z_Email__c : listCon[0].Email;

            } else {

                anagRicercata.login = req.user;
            }

            anagRicercata.partitaiva      = listCon[0].Account.Z_Partita_IVA__c;
            anagRicercata.ragsociale      = listCon[0].Account.Name;
            anagRicercata.codicefiscale   = listCon[0].Account.Z_Codice_Fiscale__c;
            anagRicercata.nome            = listCon[0].FirstName;
            anagRicercata.cognome         = listCon[0].LastName;
            anagRicercata.ruolo           = listCon[0].Z_Ruolo__c;
            anagRicercata.professione     = listCon[0].Z_MacroCat__c;
            anagRicercata.via             = listCon[0].Account.BillingStreet;
            anagRicercata.civico          = listCon[0].Account.ADSF__HouseNumber__c;
            anagRicercata.cap             = listCon[0].Account.BillingPostalCode;
            anagRicercata.citta           = listCon[0].Account.BillingCity;
            anagRicercata.provincia       = listCon[0].Account.BillingState;
            anagRicercata.nazione         = listCon[0].Account.BillingCountry;
            anagRicercata.telefono        = listCon[0].Z_Telefono__c;
            anagRicercata.cellulare       = listCon[0].Z_Cellulare__c;
            anagRicercata.privacydati     = listCon[0].Z_Privacy__c;
            anagRicercata.privacypubbBT   = listCon[0].Z_PrivacyPubblicita__c;
            anagRicercata.newsletter      = listCon[0].Z_Newsletter__c;
            anagRicercata.accountId       = listCon[0].Account.Id;
            anagRicercata.contactId       = listCon[0].Id;
            anagRicercata.macrocategoria  = listCon[0].Z_MacroCat__c;
            anagRicercata.classeMH        = listCon[0].Account.Z_Classe_MyHome__c;
            anagRicercata.punteggioMHweb  = listCon[0].Account.Z_Punteggio__c;
            anagRicercata.punteggioMHpro  = listCon[0].Account.Z_Punteggio_MHPro__c;
            anagRicercata.ftcmail         = listCon[0].Account.Owner.Email;
            anagRicercata.ftcnome         = listCon[0].Account.Owner.FirstName + ' ' + listCon[0].Account.Owner.LastName;
            anagRicercata.idfacebook      = listCon[0].Z_Facebook_ID__c;
            anagRicercata.portalispeciali = listCon[0].Z_Portali_Speciali__c;
            anagRicercata.info_Privacy    = listCon[0].Z_Informativa_Privacy__c;
            anagRicercata.emailCallCenter = listCon[0].Z_Email__c;
            anagRicercata.email           = listCon[0].Email;
            
            //Search for Macrocategoria Key
            for(String key: TxnCreazioneAnagrafica.categoriesMap.keySet()){

                if(TxnCreazioneAnagrafica.categoriesMap.get(key).equalsIgnoreCase(listCon[0].Z_MacroCat__c)){

                    anagRicercata.profilo = key;
                    break;
                }

                //Default value
                anagRicercata.profilo = '1';
            }

            List<Lead> ll = [SELECT Id, IsConverted FROM Lead WHERE ConvertedAccountId = : listCon[0].Account.Id LIMIT 1];

            if (ll.size() != 0) {

                anagRicercata.isConvertedLead   =   ll[0].isconverted;
                anagRicercata.convertedLeadId   =   ll[0].id;
            }

            //---> aggiungere id facebook.Z_Facebook_ID__c
            err.setMsg('0',  Cost.WS_Valid_Code);
            resp.Error  = err;
            resp.AnagraficaRicercata.add(anagRicercata);

            System.debug('WS_IAM_RicercaAnagrafica.anagraficaContact(): response is ' + resp);

        } else {

            err.setMsg('1', 'Nessun Contact trovato');
            resp.Error = err;

        }

        System.debug('WS_IAM_RicercaAnagrafica.anagraficaContact(): done, final response is ' + resp);

        return resp;
    }

    /**
     * Method to create Response object with Lead information (OUTPUT of Web Service)
     * @param  err        [description]
     * @param  leaId      [description]
     * @param  resp       [description]
     * @param  tipoUtente [description]
     * @return            [description]
     */
    static Response anagraficaLead(Error err, String leaId, Response resp, Request req) {
        System.debug('WS_IAM_RicercaAnagrafica.anagraficaLead(): start');

        AnagraficaRicercata anagRicercata = new AnagraficaRicercata();

        List<Lead> listLea = [SELECT  Z_Informativa_Privacy__c, Id, Z_Email__c, ADSF__HouseNumber__c, Z_Facebook_ID__c, Z_Macrocategoria__c, Z_EmailTmp__c,
                              Z_CodiceFiscale__c, FirstName, LastName, Street, PostalCode, City, State, Z_Ruolo__c, Country, Z_Telefono_Contatto__c,
                              Z_Cellulare_Contatto__c, Z_Privacy__c, Z_PrivacyPubblicita__c, Z_Newsletter__c, Email, Z_MacrocatVerifica__c
                              FROM    Lead
                              WHERE   Id = :leaId
                                           AND     Z_DaCancellare__c = false];

        System.debug('WS_IAM_RicercaAnagrafica.anagraficaLead(): listLead is ' + listLea);

        if (!listLea.isEmpty()) {

            anagRicercata.userId = listLea[0].Id;

            //Get Login Portal User if exist
            List<Z_PortalUser__c> portalUserList = [SELECT Z_Login__c FROM Z_PortalUser__c WHERE Z_Lead__c = :listLea[0].Id];

            //Check portal user List
            if (UtilsSObject.isObjectBlank(portalUserList)) portalUserList = new List<Z_PortalUser__c>();

            if ('2'.equals(req.tipouser)) {

                anagRicercata.login = listLea[0].Z_EmailTmp__c;

            } else if ('3'.equals(req.tipouser)) {

                /**
                 * Tipouser 3
                 *
                 * Mail priority: 1) Login Portal User --> Z_PortalUser__c.Z_Login__c
                 *                2) Email (FTC)       --> Account.Owner.Email
                 *                3) Email (CC)        --> Contact.Z_Email__c or Lead.Z_Email__c
                 */

                anagRicercata.login = !UtilsSObject.isObjectBlank(portalUserList) && String.isNotBlank(portalUserList.get(0).Z_Login__c) ? portalUserList.get(0).Z_Login__c : String.isNotBlank(listLea[0].Email) ? listLea[0].Email : listLea[0].Z_Email__c;

            } else if ('4'.equals(req.tipouser)) {

                /**
                 * Tipouser 4
                 *
                 * Mail priority: 1) Login Portal User --> Z_PortalUser__c.Z_Login__c
                 *                2) Email (CC)        --> Contact.Z_Email__c or Lead.Z_Email__c
                 *                3) Email (FTC)       --> Account.Owner.Email
                 */
                anagRicercata.login = !UtilsSObject.isObjectBlank(portalUserList) && String.isNotBlank(portalUserList.get(0).Z_Login__c) ? portalUserList.get(0).Z_Login__c : String.isNotBlank(listLea[0].Z_Email__c) ? listLea[0].Z_Email__c : listLea[0].Email;

            } else {

                anagRicercata.login = req.user;

            }

            anagRicercata.leadId            =   listLea[0].Id;
            anagRicercata.codicefiscale     =   listLea[0].Z_CodiceFiscale__c;
            anagRicercata.nome              =   listLea[0].FirstName;
            anagRicercata.cognome           =   listLea[0].LastName;
            anagRicercata.ruolo             =   listLea[0].Z_Ruolo__c;          //14/01/2016 Rotatori - aggiunto
            anagRicercata.via               =   listLea[0].Street;
            anagRicercata.civico            =   listLea[0].ADSF__HouseNumber__c;//03/03/2016 - Enhancement BUG-00035
            anagRicercata.cap               =   listLea[0].PostalCode;
            anagRicercata.citta             =   listLea[0].City;
            anagRicercata.provincia         =   listLea[0].State;
            anagRicercata.nazione           =   listLea[0].Country;
            anagRicercata.telefono          =   listLea[0].Z_Telefono_Contatto__c;
            anagRicercata.cellulare         =   listLea[0].Z_Cellulare_Contatto__c;
            anagRicercata.privacydati       =   listLea[0].Z_Privacy__c;
            anagRicercata.privacypubbBT     =   listLea[0].Z_PrivacyPubblicita__c;
            anagRicercata.newsletter        =   listLea[0].Z_Newsletter__c;
            anagRicercata.macrocategoria    =   listLea[0].Z_Macrocategoria__c;         //Errore nell'assegnazione. Cambiato il documento. Macrocategoria_JSON sul portale non può esistere in questo punto;
            anagRicercata.idfacebook        =   listLea[0].Z_Facebook_ID__c;
            anagRicercata.info_Privacy      =   listLea[0].Z_Informativa_Privacy__c;    //Aggiunto per Gestione Privacy IAM
            anagRicercata.verifica_Macrocat =   listLea[0].Z_MacrocatVerifica__c;       //EScudo 03/08/17 aggiunto
            anagRicercata.emailCallCenter   =   listLea[0].Z_Email__c;
            anagRicercata.email             =   listLea[0].Email;

            //Search for Macrocategoria Key
            for(String key: TxnCreazioneAnagrafica.categoriesMap.keySet()){

                if(TxnCreazioneAnagrafica.categoriesMap.get(key).equalsIgnoreCase(listLea[0].Z_Macrocategoria__c)){

                    anagRicercata.profilo = key;
                    break;
                }

                //Default value
                anagRicercata.profilo = '1';
            }

            err.setMsg('0',  Cost.WS_Valid_Code);
            resp.Error  = err;
            resp.AnagraficaRicercata.add(anagRicercata);

        } else {
            err.setMsg('1', 'Nessun Lead trovato');
            resp.Error  = err;
        }

        System.debug('WS_IAM_RicercaAnagrafica.anagraficaLead(): done, final response is ' + resp);
        return resp;
    }

}