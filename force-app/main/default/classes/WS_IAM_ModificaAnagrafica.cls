/**
 * Web Service - Modifica Anagrafica
 *
 * @lastUpdate 27/02/2017
 * @author Gianluca Tessitore
 */
global class WS_IAM_ModificaAnagrafica {

    webservice static Response ModificaAnagrafica(Request inputAnagrafica) {
        System.debug('WS_IAM_ModificaAnagrafica.ModificaAnagrafica(): start, ' + inputAnagrafica);

        Response webserviceResponse = new Response();
        Z_PortalUser__c portalUser  = new Z_PortalUser__c();

        /**
         * To reuse methods, cast the request/response of Modifica Anagrafica into Creazione Anagrafica
         */
        WS_IAM_CreazioneAnagrafica.AnagraficaRequest requestCreazioneAnagrafica = transferRequest(inputAnagrafica);
        WS_IAM_CreazioneAnagrafica.Response responseCreazioneAnagrafica         = transferResponse(webserviceResponse);

        try{

            /**
             * 1)Check required fields
             */
            if(!WS_IAM_CreazioneAnagrafica.isValidAnagraficaDaConvertire(requestCreazioneAnagrafica, true)){

                responseCreazioneAnagrafica.err = new WS_IAM_CreazioneAnagrafica.Error('8', 'Campi obbligatori non popolati');
                return transferResponse(responseCreazioneAnagrafica);
            }

            /**
             * 2)Check existing Portal
             */
            if(!isPortalExisting(inputAnagrafica)){

                responseCreazioneAnagrafica.err = new WS_IAM_CreazioneAnagrafica.Error('11', 'Portale non esistente');
                return transferResponse(responseCreazioneAnagrafica);
            }

            /**
             * 3)Check Privacy trattamento dati
             */
            if(!'Y'.equals(requestCreazioneAnagrafica.privacydati)){

                responseCreazioneAnagrafica.err = new WS_IAM_CreazioneAnagrafica.Error('8', 'Privacy trattamento dati: deve valere obbligatoriamente Y.');
                return transferResponse(responseCreazioneAnagrafica);
            }

            /**
             * 3.1)Lead from Events 
             *
             */
            Id leadFromEvent = null;

            try{

                //Try to convert Lead ID for Event
                leadFromEvent = Id.valueOf(inputAnagrafica.login);

                System.debug('WS_IAM_ModificaAnagrafica.ModificaAnagrafica(): manage Event Leads');

                //Retrieve Lead to upsert
                Lead toUpdate = (Lead) UtilsSObject.getObjectById(leadFromEvent).get(0);

                //Set inputAnagrafica.login to blank to preserve data on Lead
                requestCreazioneAnagrafica.login = '';

                //Upsert Lead
                UtilsQueryLead.upsertLead(requestCreazioneAnagrafica, toUpdate, responseCreazioneAnagrafica);

                //JOB Done, finish method
                return transferResponse(responseCreazioneAnagrafica);

            }catch(Exception ex){

                //Is a normal Email login
            }

            List<Z_PortalUser__c> portalUserList = [SELECT Id, Z_Login__c, Z_Lead__c, Z_Contatto__c FROM Z_PortalUser__c WHERE Z_Login__c = :inputAnagrafica.login];

            /**
             * 4)Check Portal User
             */
            if(UtilsSobject.isObjectBlank(portalUserList) || portalUserList.isEmpty()){

                responseCreazioneAnagrafica.err = new WS_IAM_CreazioneAnagrafica.Error('1', 'Login non presente su oggetto Utente Portale');
                return transferResponse(responseCreazioneAnagrafica);
            
            }else{

                //Set portal and go to next operation
                portalUser = portalUserList.get(0);
            }

            if(String.isNotBlank(portalUser.Z_Contatto__c) && String.isBlank(portalUser.Z_Lead__c)){

                List<Contact> contactList = (List<Contact>) UtilsSObject.getObjectById(portalUser.Z_Contatto__c);

                //Try to update Contact with request information
                if(!UtilsSObject.isObjectBlank(contactList) && !contactList.isEmpty()){

                    Contact contactToUpdate = contactList.get(0);

                    if(inputAnagrafica.cancellazione){
                        contactToUpdate.Z_DaCancellare__c      = true;
                        contactToUpdate.Z_RichiestaCanc__c     = true;
                        contactToUpdate.Z_DataRichiestCanc__c  = System.now();
                    }

                    UtilsQueryContact.upsertContact(requestCreazioneAnagrafica, contactToUpdate,  responseCreazioneAnagrafica, null);
                }

                if(inputAnagrafica.cancellazione){
                    update new Z_PortalUser__c(Id = portalUser.Id, Z_isEnabled__c = false);
                }

            }else if(String.isBlank(portalUser.Z_Contatto__c) && String.isNotBlank(portalUser.Z_Lead__c)){
                
                //Check Z_Lead__c on Portal User
                List<Lead> leadList = (List<Lead>) UtilsSObject.getObjectById(portalUser.Z_Lead__c);

                //Try to update Lead infomration
                if(!UtilsSObject.isObjectBlank(leadList) && !leadList.isEmpty()){

                    Lead leadToUpdate = leadList.get(0);

                    if(inputAnagrafica.cancellazione){
                        leadToUpdate.Z_DaCancellare__c      = true;
                        leadToUpdate.Z_RichiestaCanc__c     = true;
                        leadToUpdate.Z_DataRichiestCanc__c  = System.now();
                    }
                    //EScudo 03/08/17 aggiunto
                    if(inputAnagrafica.verifica_Macrocat){
                        leadToUpdate.Z_MacrocatVerifica__c  = true;
                    }else{
                        leadToUpdate.Z_MacrocatVerifica__c  = false;
                    }
                    
                    UtilsQueryLead.upsertLead(requestCreazioneAnagrafica, leadToUpdate, responseCreazioneAnagrafica);
                }

                if(inputAnagrafica.cancellazione){
                    update new Z_PortalUser__c(Id = portalUser.Id, Z_isEnabled__c = false);
                }
                
            }else{

                responseCreazioneAnagrafica.err = new WS_IAM_CreazioneAnagrafica.Error('1', 'Login non presente nè a livello di Lead nè di Contact');
            }

        }catch(Exception ex){

            responseCreazioneAnagrafica.err = new WS_IAM_CreazioneAnagrafica.Error('-1', 'Errore generico: ' + ex.getMessage());
        }

        System.debug('WS_IAM_ModificaAnagrafica.ModificaAnagrafica(): done, final response is ' + responseCreazioneAnagrafica);

        //Before return, recast response
        return transferResponse(responseCreazioneAnagrafica);
    }

    /**
     * Private method to check if Portal exist and is active
     * @param  inputAnagrafica [description]
     * @return                 [description]
     */
    private static Boolean isPortalExisting(Request inputAnagrafica){
         System.debug('WS_IAM_ModificaAnagrafica.isPortalExisting(): start');

         List<Z_Portale__c> portalList = (List<Z_Portale__c>) UtilsSObject.getObjectById(inputAnagrafica.portaleId);

         if(UtilsSObject.isObjectBlank(portalList)) return false;

         if(!UtilsSObject.isObjectBlank(portalList) && portalList.get(0).Z_Attivo__c) return true;

         return false;
    }

    /**
     * Private method to transfer data from Modifica Anagrafica request to Creazione Anagrafica request
     * @param  modificaAnagraficaRequest [description]
     * @return                           [description]
     */
    private static WS_IAM_CreazioneAnagrafica.AnagraficaRequest transferRequest(Request modificaAnagraficaRequest){
        System.debug('WS_IAM_ModificaAnagrafica.transferRequest(): start');

        WS_IAM_CreazioneAnagrafica.AnagraficaRequest anagraficaRequest = new WS_IAM_CreazioneAnagrafica.AnagraficaRequest();
        anagraficaRequest.portaleId         = modificaAnagraficaRequest.portaleId;
        anagraficaRequest.login             = modificaAnagraficaRequest.login;
        anagraficaRequest.nome              = modificaAnagraficaRequest.nome;
        anagraficaRequest.cognome           = modificaAnagraficaRequest.cognome;
        anagraficaRequest.ruolo             = modificaAnagraficaRequest.ruolo;
        anagraficaRequest.professione       = modificaAnagraficaRequest.professione;
        anagraficaRequest.telefono          = modificaAnagraficaRequest.telefono;
        anagraficaRequest.cellulare         = modificaAnagraficaRequest.cellulare;
        anagraficaRequest.nazione           = modificaAnagraficaRequest.nazione;
        anagraficaRequest.localita          = modificaAnagraficaRequest.localita;
        anagraficaRequest.indirizzo         = modificaAnagraficaRequest.indirizzo;
        anagraficaRequest.cap               = modificaAnagraficaRequest.cap;
        anagraficaRequest.provincia         = modificaAnagraficaRequest.provincia;
        anagraficaRequest.privacydati       = modificaAnagraficaRequest.privacydati;
        anagraficaRequest.privacypubbBT     = modificaAnagraficaRequest.privacypubbBT;
        anagraficaRequest.newsletter        = modificaAnagraficaRequest.newsletter;
        anagraficaRequest.codicefiscale     = modificaAnagraficaRequest.cf;
        anagraficaRequest.info_Privacy      = modificaAnagraficaRequest.info_Privacy;
        anagraficaRequest.daConvertire      = modificaAnagraficaRequest.daConvertire;
        anagraficaRequest.ragsociale        = modificaAnagraficaRequest.ragsociale;
        anagraficaRequest.numeroIndirizzo   = modificaAnagraficaRequest.numeroIndirizzo;
        anagraficaRequest.accountId         = modificaAnagraficaRequest.accountId;
        anagraficaRequest.partitaiva        = modificaAnagraficaRequest.partitaiva;

        System.debug('WS_IAM_ModificaAnagrafica.transferRequest(): done');

        return anagraficaRequest;
    }

    /**
     * Method to transfer data between Creazione Anagrafica response and Modifica Anagrafica
     * @param  modificaAnagraficaResponse [description]
     * @return                            [description]
     */
    private static WS_IAM_CreazioneAnagrafica.Response transferResponse(Response modificaAnagraficaResponse){
        System.debug('WS_IAM_ModificaAnagrafica.transferResponse(): start');

        WS_IAM_CreazioneAnagrafica.Response anagraficaResponse = new WS_IAM_CreazioneAnagrafica.Response();

        anagraficaResponse.err.code         = modificaAnagraficaResponse.err.codice;
        anagraficaResponse.err.description  = modificaAnagraficaResponse.err.descrizione;

        System.debug('WS_IAM_ModificaAnagrafica.transferResponse(): done');

        return anagraficaResponse;
    }

    /**
     * Method to transfer data between Creazione Anagrafica response and Modifica Anagrafica
     * @param  modificaAnagraficaResponse [description]
     * @return                            [description]
     */
    private static WS_IAM_ModificaAnagrafica.Response transferResponse(WS_IAM_CreazioneAnagrafica.Response creazioneAnagraficaResponse){
        System.debug('WS_IAM_ModificaAnagrafica.transferResponse(): start');

        WS_IAM_ModificaAnagrafica.Response modificaAnagraficaResponse = new WS_IAM_ModificaAnagrafica.Response();

        modificaAnagraficaResponse.err.codice         = creazioneAnagraficaResponse.err.code;
        modificaAnagraficaResponse.err.descrizione    = creazioneAnagraficaResponse.err.description;

        System.debug('WS_IAM_ModificaAnagrafica.transferResponse(): done');

        return modificaAnagraficaResponse;
    }

    /**
     * Global class to describe Request Anagrafica
     */
    global class Request {
        webservice String   portaleId;
        webservice String   login;
        webservice String   nome;
        webservice String   cognome;
        webservice String   ruolo;
        webservice String   professione;
        webservice String   telefono;
        webservice String   cellulare;
        webservice String   nazione;
        webservice String   localita;
        webservice String   indirizzo;
        webservice String   cap;
        webservice String   provincia;
        webservice String   privacydati;
        webservice String   privacypubbBT;
        webservice String   newsletter;
        webservice boolean  cancellazione;
        webservice String   cf;
        webservice String   info_Privacy;
        webservice String   daConvertire;
        webservice String   ragsociale;
        webservice String   numeroIndirizzo;
        webservice String   accountId;
        webservice String   partitaiva;
        webservice boolean  verifica_Macrocat; //EScudo 03/08/17 aggiunto

        public Request() {
            portaleId       = '';
            login           = '';
            nome            = '';
            cognome         = '';
            ruolo           = '';
            professione     = '';
            telefono        = '';
            cellulare       = '';
            nazione         = '';
            localita        = '';
            indirizzo       = '';
            cap             = '';
            provincia       = '';
            privacydati     = '';
            privacypubbBT   = '';
            newsletter      = '';
            cancellazione   = false;
            cf              = '';
            info_Privacy    = '';
            daConvertire    = '';
            ragsociale      = '';
            numeroIndirizzo = '';
            accountId       = '';
            partitaiva      = '';
            verifica_Macrocat = false; //EScudo 03/08/17 aggiunto
        }
    }

    /**
     * Class to manage Response
     */
    global class Response {

        webservice Error err;

        /**
         * Default constructor
         * @return [description]
         */
        public Response(){
            this.err = new Error();
        }
    }

    /**
     * Class to manage Error
     */
    global class Error {

        webservice String codice;
        webservice String descrizione;

        /**
         * Default Constructor
         * @return [description]
         */
        public Error(){
            this.codice      = '';
            this.descrizione = '';
        }
    }
}