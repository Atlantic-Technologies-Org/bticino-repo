/**
 * Class to manage queries on Lead
 * Test classes:    Test_WS_IAM_ModificaAnagrafica, Test_WS_IAM_SetupData
 * @author Gianluca Tessitore
 * @lastUpdate 10/3/2017
 */
public without sharing class UtilsQueryLead {
    
    public static final String CLASS_NAME = UtilsQueryLead.class.getName();
    
    //Variable to check if Lead is new or existing record
    public static Boolean upsertLeadOperation = true;

    /**
     * Method to get a list of Lead by name, lastname, email
     * @param  firstname [description]
     * @param  lastname  [description]
     * @param  email     [description]
     * @return           [description]
     */
    public static List<Lead> getLeadListByNameAndLastnameAndEmail(String firstname, String lastname, String email){

        if(String.isBlank(firstname) || String.isBlank(lastname) || String.isBlank(email)) return new List<Lead>();

        List<Lead> leadList = [SELECT Id,Z_Facebook_ID__c, Email,FirstName, LastName,Z_CodiceFiscale__c,
                                      Company,Z_Macrocategoria__c,Z_Categoria__c,
                                      OwnerId,Z_Area_Competenza__c,Z_Telefono_Contatto__c,
                                      Z_Cellulare_Contatto__c,Street,PostalCode,City,State,
                                      Country,Z_Privacy__c,Z_PrivacyPubblicita__c,Z_NewsletterTMP__c,
                                      Data_Richiesta_Accesso_Portale__c,Z_AttesaConfermaUserName__c,
                                      Z_PortaleReg__c,Z_Ruolo__c
                              FROM    Lead
                              WHERE   FirstName =  :firstname 
                              AND     LastName  =  :lastname 
                              AND     (Email    =  :email OR Z_Email__c = :email) 
                              AND     IsConverted <> true];

        return !UtilsSObject.isObjectBlank(leadList) && !leadList.isEmpty() ? leadList : new List<Lead>();
    }

    /**
     * Get a Lead List by Email
     * @param  email [description]
     * @return       [description]
     */
    public static List<Lead> getLeadListByEmail(String email){

        if(String.isBlank(email)) return new List<Lead>();

        List<Lead> leadList = [SELECT Id,Z_Facebook_ID__c, Email,FirstName, LastName,Z_CodiceFiscale__c,
                                      Company,Z_Macrocategoria__c,Z_Categoria__c,
                                      OwnerId,Z_Area_Competenza__c,Z_Telefono_Contatto__c,
                                      Z_Cellulare_Contatto__c,Street,PostalCode,City,State,
                                      Country,Z_Privacy__c,Z_PrivacyPubblicita__c,Z_NewsletterTMP__c,
                                      Data_Richiesta_Accesso_Portale__c,Z_AttesaConfermaUserName__c,
                                      Z_PortaleReg__c,Z_Ruolo__c
                              FROM    Lead
                              WHERE   (Email    =  :email OR Z_Email__c = :email) 
                              AND     IsConverted <> true];

        return !UtilsSObject.isObjectBlank(leadList) && !leadList.isEmpty() ? leadList : new List<Lead>();
    }

    /**
     * Private method to Upsert Lead information
     * @param inputAnagrafica [request object]
     * @param portal          [Portal object]
     * @param isLeadToCreate  [boolean for insert lead operation]
     * @param leadIdToUpdate  [ID of lead to update]
     */
    public static void upsertLead(WS_IAM_CreazioneAnagrafica.AnagraficaRequest inputAnagrafica, Lead toUpdate, WS_IAM_CreazioneAnagrafica.Response webServiceResponse) {
        
        String debugPrefix = '### '+CLASS_NAME+'.upsertLead(): ';
        
        System.debug(debugPrefix+ 'start');

        System.debug(debugPrefix+ 'inputAnagrafica is ' + inputAnagrafica);

        upsertLeadOperation = UtilsSObject.isObjectBlank(toUpdate);

        Z_Portale__c portalToUse = [SELECT  Id, Z_Attivo__c, Z_Area_di_competenza__c
                                    FROM    Z_Portale__c
                                    WHERE   Id = :inputAnagrafica.portaleId];

        Lead lead                                = !UtilsSObject.isObjectBlank(toUpdate)                       ? toUpdate                                                           : new Lead();
        lead.Email                               = String.isNotBlank(inputAnagrafica.login)                    ? inputAnagrafica.login                                              : lead.Email;
        lead.Z_Email__c                          = String.isNotBlank(inputAnagrafica.login)                    ? inputAnagrafica.login                                              : lead.Z_Email__c;
        lead.Z_EmailTmp__c                       = String.isNotBlank(inputAnagrafica.login)                    ? inputAnagrafica.login                                              : lead.Z_EmailTmp__c;
        lead.FirstName                           = String.isNotBlank(inputAnagrafica.nome)                     ? inputAnagrafica.nome                                               : lead.FirstName;
        lead.LastName                            = String.isNotBlank(inputAnagrafica.cognome)                  ? inputAnagrafica.cognome                                            : lead.LastName;
        lead.Z_CodiceFiscale__c                  = String.isNotBlank(inputAnagrafica.codicefiscale)            ? inputAnagrafica.codicefiscale                                      : lead.Z_CodiceFiscale__c;
        lead.Company                             = String.isNotBlank(inputAnagrafica.ragsociale)               ? inputAnagrafica.ragsociale                                         : lead.FirstName + ' ' + lead.LastName;
        lead.Z_Partita_IVA__c                    = String.isNotBlank(inputAnagrafica.partitaiva)               ? inputAnagrafica.partitaiva                                         : lead.Z_Partita_IVA__c;
        lead.Z_Macrocategoria__c                 = String.isBlank(inputAnagrafica.professione)                 ? TxnCreazioneAnagrafica.categoriesMap.get(inputAnagrafica.profilo)  : inputAnagrafica.professione;
        lead.Z_Area_Competenza__c                = String.isNotBlank(lead.Id)                                  ? lead.Z_Area_Competenza__c                                          : !UtilsSObject.isObjectBlank(portalToUse) ? portalToUse.Z_Area_di_competenza__c : '';
        lead.Z_Telefono_Contatto__c              = String.isNotBlank(inputAnagrafica.telefono)                 ? inputAnagrafica.telefono                                           : lead.Z_Telefono_Contatto__c;
        lead.Z_Cellulare_Contatto__c             = String.isNotBlank(inputAnagrafica.cellulare)                ? inputAnagrafica.cellulare                                          : lead.Z_Cellulare_Contatto__c;
        lead.Street                              = String.isNotBlank(inputAnagrafica.indirizzo)                ? inputAnagrafica.indirizzo                                          : lead.Street;
        lead.PostalCode                          = String.isNotBlank(inputAnagrafica.cap)                      ? inputAnagrafica.cap                                                : lead.PostalCode;
        lead.City                                = String.isNotBlank(inputAnagrafica.localita)                 ? inputAnagrafica.localita                                           : lead.City;
        lead.State                               = String.isNotBlank(inputAnagrafica.provincia)                ? inputAnagrafica.provincia                                          : lead.State;
        lead.Country                             = String.isNotBlank(inputAnagrafica.nazione)                  ? inputAnagrafica.nazione                                            : lead.Country;
        lead.Z_Privacy__c                        = String.isNotBlank(inputAnagrafica.privacydati)              ? inputAnagrafica.privacydati                                        : lead.Z_Privacy__c;
        lead.Z_PrivacyPubblicita__c              = String.isNotBlank(inputAnagrafica.privacypubbBT)            ? inputAnagrafica.privacypubbBT                                      : lead.Z_PrivacyPubblicita__c;
        lead.Z_Newsletter__c                     = String.isNotBlank(inputAnagrafica.newsletter)               ? inputAnagrafica.newsletter                                         : lead.Z_Newsletter__c;
        lead.Data_Richiesta_Accesso_Portale__c   = Datetime.now();
        lead.Z_PortaleReg__c                     = String.isNotBlank(inputAnagrafica.portaleId)                ? inputAnagrafica.portaleId                                          : lead.Z_PortaleReg__c;
        lead.Z_Facebook_ID__c                    = String.isNotBlank(inputAnagrafica.idfb)                     ? inputAnagrafica.idfb                                               : lead.Z_Facebook_ID__c;
        lead.Z_Informativa_Privacy__c            = String.isNotBlank(inputAnagrafica.info_Privacy)             ? inputAnagrafica.info_Privacy                                       : lead.Z_Informativa_Privacy__c;
        lead.Z_PasswordTmp__c                    = String.isNotBlank(inputAnagrafica.password)                 ? inputAnagrafica.password                                           : lead.Z_PasswordTmp__c;
        lead.Z_DaConvertire__c                   = 'Y'.equals(inputAnagrafica.daConvertire)                    ? true                                                               : false;    
        lead.ADSF__HouseNumber__c                = String.isNotBlank(inputAnagrafica.numeroIndirizzo)          ? inputAnagrafica.numeroIndirizzo                                    : lead.ADSF__HouseNumber__c;                
        lead.Z_DataInvioMailReg__c               = Datetime.now();
        lead.Z_AttesaConfermaUserName__c         = upsertLeadOperation ? true : false;
        lead.Z_AttesaConfermaEmail__c            = upsertLeadOperation ? true : false;
        
        //29/06/2022:ABorsani:added to update Z_Ruolo__c when lead does not exist
        //                      BICSWT-1255 Bloccare modifica ruolo se il contatto che si registra è già presente a BIC
        system.debug(debugPrefix+'upsertLeadOperation '+upsertLeadOperation);
        if(upsertLeadOperation){
        //
            lead.Z_Ruolo__c                     = ('1'.equals(inputAnagrafica.profilo) || '2'.equals(inputAnagrafica.profilo) || '3'.equals(inputAnagrafica.profilo)) ?
                                                    'Titolare/Amministratore' :
                                                    String.isNotBlank(inputAnagrafica.ruolo) ? inputAnagrafica.ruolo : lead.Z_Ruolo__c;
            
        //29/06/2022:ABorsani:added for BICSWT-1255 Bloccare modifica ruolo se il contatto che si registra è già presente a BIC
        }
        //
        
        lead.Z_MacrocatVerifica__c               = String.isBlank(lead.Id) ? false : lead.Z_MacrocatVerifica__c;

        //WF rule --> disattivato
        if (!'Y'.equals(lead.Z_Newsletter__c) && 'Y'.equals(inputAnagrafica.newsletter)) {

            lead.Z_Data_Sott_NL__c               = Datetime.now();
            lead.Z_Disiscrizione_NL__c           = null;

        } else if ('Y'.equals(lead.Z_Newsletter__c) && 'N'.equals(inputAnagrafica.newsletter)) {

            lead.Z_Disiscrizione_NL__c           = Datetime.now();
        }

        String infoPrivacy = String.isBlank(inputAnagrafica.info_Privacy) ? '' : inputAnagrafica.info_Privacy;

        if(String.isBlank(lead.Id) || !infoPrivacy.equals(lead.Z_Informativa_Privacy__c)){

            lead.Z_Data_Sottoscrizione_Informativa__c = Datetime.now();
        }

        Savepoint savePtn = Database.setSavepoint();

        try {
    
            System.debug(debugPrefix + 'preparing lead upsert '+lead);
    
            //29/06/2022:ABorsani:added to update Z_Ruolo__c only when lead does not exist
            //                      BICSWT-1255 Bloccare modifica ruolo se il contatto che si registra è già presente a BIC
            if(!upsertLeadOperation){
                SObject sobj                = (SObject) lead;
                Map<String, Object> mapSObj = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(sObj));
                mapSObj.remove(Schema.Lead.Z_Ruolo__c.getDescribe().getName());
                lead = (Lead) JSON.deserialize(JSON.serialize(mapSObj), Schema.Lead.class);
                System.debug(debugPrefix + 'lead after JSON '+lead);
            }
            //
            
            //Try to upsert Lead
            upsert lead;
            webServiceResponse.datiEntita = new WS_IAM_CreazioneAnagrafica.DatiEntita(lead.Id, 'Lead');
            webServiceResponse.err        = new WS_IAM_CreazioneAnagrafica.Error('0', Cost.WS_Valid_Code);

            System.debug(debugPrefix+ 'Lead upserted successfully, is ' + lead);

        } catch (System.DmlException ex) {

            //Rollback data
            Database.rollback(savePtn);
            webServiceResponse.err = new WS_IAM_CreazioneAnagrafica.Error('9', 'Errore durante Upsert del Lead: ' + ex.getMessage());

            System.debug(debugPrefix+ 'exception during Lead upsert is ' + ex.getMessage() + ', ' + ex.getLineNumber());
        }

        //If daConvertire parameter is Y, start Conversion process from Lead to Account
        if ('Y'.equals(inputAnagrafica.daConvertire)) {

            System.debug(debugPrefix+ 'begin conversion to Contact/Account from here');

            //Start process
            String contactIdToUpdate = convertLead2Account(lead.Id, inputAnagrafica, webServiceResponse);
        }

        System.debug(debugPrefix+ 'done');
    }

    /**
     * Lead to Account conversion process
     * @param idLeadToConvert    [description]
     * @param webServiceResponse [description]
     */
    public static String convertLead2Account(String idLeadToConvert, WS_IAM_CreazioneAnagrafica.AnagraficaRequest request, WS_IAM_CreazioneAnagrafica.Response webServiceResponse) {
        
        String debugPrefix = '### '+CLASS_NAME+'.convertLead2Account(): ';
        
        System.debug(debugPrefix+ 'start, try to convert Lead ID ' + idLeadToConvert);

        String contactId = '';

        if (String.isNotBlank(request.accountId)) {

            contactId = TxnCreazioneAnagrafica.searchAndUpdateByAccountIdParameter(request, webServiceResponse);

            //Spostamento Portal User su Contatto
            UtilsQueryContact.updateContactOnPortalUser(String.valueOf(idLeadToConvert), String.valueOf(contactId), webServiceResponse, true);

            //Update Contact information because Lead - Account mapping fields has not Password
            List<Contact> contactList = [SELECT Id, Z_AttesaConfermaUserName__c, Z_AttesaConfermaEmail__c FROM Contact WHERE Id = :contactId];

            if(!contactList.isEmpty()){

                contactList.get(0).Z_AttesaConfermaUserName__c = false;
                contactList.get(0).Z_AttesaConfermaEmail__c    = false;
                update(contactList.get(0));
            }
        
        }else{

            List<Account> accountList = UtilsQueryAccount.getAccountListByRagioneSocialeAndComuneAndProvincia(request.ragsociale, request.localita, request.provincia);
            
            if(!UtilsSObject.isObjectBlank(accountList) && !accountList.isEmpty()){

                update(new Lead(Id = idLeadToConvert, Z_ClienteOriginale__c = accountList.get(0).Id));
            }

            Id leadId;

            try {

                leadId = (Id) idLeadToConvert;
                update(new Lead(Id = leadId, Z_AttesaConfermaUserName__c = false, Z_AttesaConfermaEmail__c = false));

                System.debug(debugPrefix+ 'Lead ID cast successfully');

            } catch (Exception ex) {

                System.debug(debugPrefix+ 'exception thrown is ' + ex.getMessage());
            }

            //Infer nullity on ID object
            if (!UtilsSObject.isObjectBlank(leadId)) {

                Database.LeadConvert leadConvertObject = new Database.LeadConvert();

                //Set Lead ID to convert
                leadConvertObject.setLeadId(leadId);

                //Get LeadStatus object
                LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted = true LIMIT 1];

                if (!UtilsSObject.isObjectBlank(convertStatus)) {

                    //Set status of conversion
                    leadConvertObject.setConvertedStatus(convertStatus.MasterLabel);
                }

                //Do not create Opportunity after Laed creation
                leadConvertObject.setDoNotCreateOpportunity(true);

                try {

                    Database.LeadConvertResult leadConvertResult = Database.convertLead(leadConvertObject);

                    //Get ContactId
                    contactId = leadConvertResult.getContactId();

                    //Update Account information because Lead - Account mapping fields has not Password
                    List<Contact> contactList = [SELECT Id, Z_PasswordTmp__c, Z_AttesaConfermaUserName__c, Z_AttesaConfermaEmail__c FROM Contact WHERE Id = :contactId];

                    if(!UtilsSObject.isObjectBlank(contactList) && !contactList.isEmpty()){

                        contactList.get(0).Z_PasswordTmp__c            = [SELECT Z_PasswordTmp__c FROM Lead WHERE Id = :leadId].Z_PasswordTmp__c;
                        contactList.get(0).Z_AttesaConfermaUserName__c = false;
                        contactList.get(0).Z_AttesaConfermaEmail__c    = false;
                        update(contactList.get(0));
                    }

                    System.debug(debugPrefix+ 'Lead converted successfully, is ' + leadConvertResult);

                } catch (Exception ex) {

                    System.debug(debugPrefix+ 'error during Lead conversion, ' + ex.getMessage() + ' ' + ex.getLineNumber());
                }
            }

            System.debug(debugPrefix+ 'contact ID generated is ' + contactId);

            //Spostamento Portal User su Contatto
            UtilsQueryContact.updateContactOnPortalUser(String.valueOf(lead.Id), contactId, webServiceResponse, false);
        }

        //Update response object
        webServiceResponse.err        = new WS_IAM_CreazioneAnagrafica.Error('0', 'Lead convertito correttamente in Account.');
        webServiceResponse.datiEntita = new WS_IAM_CreazioneAnagrafica.DatiEntita(contactId, 'Contact');

        System.debug(debugPrefix+ 'done');

        return contactId;
    }

    /**
     * Method to return COUNT of Z_PortalUser__c with specific Z_Lead__c
     * @param  leadId [description]
     * @return        [description]
     */
    public static Integer searchPortalUserByLeadId(Id leadId) {
        
        String debugPrefix = '### '+CLASS_NAME+'.searchPortalUserByLeadId(): ';
        
        System.debug(debugPrefix+ 'start');

        if (String.isBlank(leadId)) return 0;

        List<Z_PortalUser__c> portalUserList = [SELECT  Id, Z_Lead__c, Z_Contatto__c
                                                FROM    Z_PortalUser__c
                                                WHERE   Z_Lead__c = :leadId];

        integer result = (UtilsSObject.isObjectBlank(portalUserList) || portalUserList.isEmpty())? 0 : portalUserList.size();
        
        System.debug(debugPrefix+ 'done - result '+result);
        return result;
    }
}