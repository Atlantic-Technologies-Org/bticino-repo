/**
*   Autore:         Riccardo Rotatori
*   Data creazione: 10/02/2016
*   Descrizione:    Cancella tutti i Contact ed i Lead che hanno il flag Z_DaCancellare__c = true
*                   e solo se sono stati creati dalla Web App; i contatti/lead creati in precedenza 
*                   da utenti del sistema BIC (es. Forza vendita) non devono essere cancellati.
*
*   Classi di test: Test_Batch_DeleteContactLead
*
*   PER SCHEDULAZIONE:
*   String sched = '0 0 3 * *  ?';
*   System.schedule('Sched_DeleteContactLead', sched, new Sched_DeleteContactLead());
*
**/

global class Batch_DeleteContactLead implements Database.Batchable<SObject>, Database.Stateful, Database.AllowsCallouts,
        Sched_DeleteContactLead.IScheduleDispatched {

    Integer numRec = 20;
    List<String> inValueTo_createdById;
    List<Integer> badStatusCodes = new List<Integer>{
            401, 404, 500, 503
    };

    Id currUserId = UserInfo.getUserId();
    Group groupLDAP;

    //Metodo dell'interfaccia "IScheduleDispatched" presente classe schedulata
    global void runBatch(SchedulableContext sc) {

        Database.executeBatch(new Batch_DeleteContactLead(), numRec);
    }

    global Params param;

    global Batch_DeleteContactLead() {

        param = new Params();
        param.deletePUCont = true;

        initParams();
    }

    global Batch_DeleteContactLead(Params param) {

        this.param = param;
        initParams();
    }

    void initParams() {
        Utility__c utCS = Utility__c.getInstance();
        String idUtenteWebAPP = utCS.IamUser__c;

        List<String> frontBack = idUtenteWebAPP.split(',');

        inValueTo_createdById = new List<String>();

        for (String s : frontBack) {
            inValueTo_createdById.add(s);
        }

        String nameOrg = Util.isSandboxOrg ? 'dev' : 'prod';

        REST_Callout__mdt restCallout = [
                SELECT  Id, Token__c, EndPoint__c, ContentType__c, Method__c, IsSandbox__c
                FROM    REST_Callout__mdt
                WHERE DeveloperName =: ('deleteUserFromLDAP'+nameOrg)
                LIMIT 1
        ];
        param.token = restCallout.Token__c;
        param.endPoint = restCallout.EndPoint__c;
        param.contentType = restCallout.ContentType__c;
        param.method = restCallout.Method__c;

        this.groupLDAP = [SELECT Id, (SELECT Id, UserOrGroupId FROM GroupMembers) FROM Group WHERE DeveloperName = 'Notifiche_LDAP' LIMIT 1];
    }

    global Database.QueryLocator start(Database.BatchableContext bc) {

        setBypassLookupFilters(true);

        if (param.deletePUCont) {

            if (param.listDelPUCont.isEmpty()) {
                return Database.getQueryLocator([
                        SELECT Id, Z_isEnabled__c, Z_Login__c, Z_Contatto__c
                                FROM Z_PortalUser__c
                                WHERE (Z_Contatto__r.Z_DaCancellare__c = TRUE
                                        OR
                                        Z_Contatto__r.Z_RichiestaCanc__c = TRUE) //and
                        //CreatedById IN :inValueTo_createdById
                ]);
            } else {
                return Database.getQueryLocator([
                        SELECT Id, Z_isEnabled__c, Z_Login__c, Z_Contatto__c
                                FROM Z_PortalUser__c
                                WHERE Id IN :param.listDelPUCont
                                        AND
                                        (Z_Contatto__r.Z_DaCancellare__c = TRUE
                                                OR
                                                Z_Contatto__r.Z_RichiestaCanc__c = TRUE) //and
                        //CreatedById IN :inValueTo_createdById
                ]);
            }
        } else if (param.updateContacts) {

            if (param.listUpdCont.isEmpty()) {
                return Database.getQueryLocator([
                        SELECT Id, Z_Nominativo_Principale__c, (
                                SELECT Id
                                        FROM Portal_Users__r
                        )
                                FROM Contact
                                WHERE (Z_DaCancellare__c = TRUE
                                        OR
                                        Z_RichiestaCanc__c = TRUE) //and
                        //CreatedById IN :inValueTo_createdById
                ]);
            } else {
                return Database.getQueryLocator([
                        SELECT Id, Z_Nominativo_Principale__c, (
                                SELECT Id
                                        FROM Portal_Users__r
                        )
                                FROM Contact
                                WHERE Id IN :param.listUpdCont
                                        AND
                                        (Z_DaCancellare__c = TRUE
                                                OR
                                                Z_RichiestaCanc__c = TRUE) //and
                        //CreatedById IN :inValueTo_createdById
                ]);
            }

        } else if (param.deletePULead) {

            if (param.listDelPULead.isEmpty()) {
                return Database.getQueryLocator([
                        SELECT Id, Z_isEnabled__c, Z_Login__c, Z_Lead__c
                                FROM Z_PortalUser__c
                                WHERE (Z_Lead__r.Z_DaCancellare__c = TRUE
                                        OR
                                        Z_Lead__r.Z_RichiestaCanc__c = TRUE)
                                        AND
                                        Z_Lead__r.IsConverted = FALSE //and
                        //CreatedById IN :inValueTo_createdById
                ]);
            } else {
                return Database.getQueryLocator([
                        SELECT Id, Z_isEnabled__c, Z_Login__c, Z_Lead__c
                                FROM Z_PortalUser__c
                                WHERE Id IN :param.listDelPULead
                                        AND
                                        (Z_Lead__r.Z_DaCancellare__c = TRUE
                                                OR
                                                Z_Lead__r.Z_RichiestaCanc__c = TRUE)
                                        AND
                                        Z_Lead__r.IsConverted = FALSE //and
                        //CreatedById IN :inValueTo_createdById
                ]);
            }

        } else if (param.updateLeads) {

            if (param.listUpdLead.isEmpty()) {
                return Database.getQueryLocator([
                        SELECT Id, (
                                SELECT Id
                                        FROM Portal_Users__r
                        )
                                FROM Lead
                                WHERE (Z_DaCancellare__c = TRUE
                                        OR
                                        Z_RichiestaCanc__c = TRUE)
                                        AND
                                        IsConverted = FALSE //and
                        //CreatedById IN :inValueTo_createdById
                ]);
            } else {
                return Database.getQueryLocator([
                        SELECT Id, (
                                SELECT Id
                                        FROM Portal_Users__r
                        )
                                FROM Lead
                                WHERE Id IN :param.listUpdLead
                                        AND
                                        (Z_DaCancellare__c = TRUE
                                                OR
                                                Z_RichiestaCanc__c = TRUE)
                                        AND
                                        IsConverted = FALSE //and
                        //CreatedById IN :inValueTo_createdById
                ]);
            }
        } else {
            return Database.getQueryLocator([
                    SELECT Id
                            FROM Z_PortalUser__c
                            WHERE Id = '000000000000000'
            ]);
        }
    }

    global void execute(Database.BatchableContext BC, List<SObject> listSobj) {

        //07/02/2019:ABorsani:aggiunto per 23011 - Batch_DeleteContactLead
        byPassInactiveContact();
        //
        try {
            List<String> replacedStrings = new List<String>();
            Map<String, String> mapLogins = new Map<String, String>();
            Map<String, String> mapActiveUsers = new Map<String, String>();
            if (param.deletePUCont || param.deletePULead) {
                checkActivePortalUser(listSobj, replacedStrings, mapLogins, mapActiveUsers);
                param.statusCode = callWebServiceLDAP(mapLogins);
                if (!mapActiveUsers.isEmpty()) {
                    sendEmailMessageActiveUser(mapActiveUsers);
                }
            }
        } catch (Exception e) {
            if (e instanceof CalloutException) {
                System.debug('Exception TIMEOUT Callout ' + e.getMessage());
                param.timeoutCallout = true;
            } else {
                System.debug('Exception ' + e.getMessage() + ' - line: ' + e.getLineNumber());
            }
        }

        System.debug('### listObject ' + listSobj);

        /** SE LA CHIAMATA E' ANDATA A BUON FINE E NON HA RICEVUTO ERRORI DI TIMEOUT ALLORA ESEGUO LA LOGICA */
        if (!badStatusCodes.contains(param.statusCode) || !param.timeoutCallout) {
            if (param.updateContacts) {
                List<Contact> listConUpd = new List<Contact>();

                for (Contact con : (List<Contact>) listSobj)
                //Svuotamento info privacy GDPR
                {
                    listConUpd.add(new Contact(Id = con.Id,
                            Z_AttesaConfermaEmail__c = false,
                            Z_AttesaConfermaUserName__c = false,
                            Z_DaCancellare__c = false,
                            Z_DataAccessoPortale__c = null,
                            Z_DataInvioMailReg__c = null,
                            Z_DataRichiestCanc__c = null,
                            Z_Data_Sott_NL__c = null,
                            Z_Data_Sottoscrizione_Informativa__c = null,
                            Z_Disiscrizione_NL__c = null,
                            Z_EmailTmp__c = null,
                            Z_Facebook_ID__c = null,
                            Z_IAMOldLogin__c = null,
                            Z_Informativa_Privacy__c = null,
                            Z_LanguageLocaleKey__c = null,
                            Z_Newsletter__c = null,
                            Z_NewsletterTMP__c = null,
                            Z_Password__c = null,
                            Z_PasswordTmp__c = null,
                            Z_PortaleReg__c = null,
                            Z_PortalUserLogin__c = null,
                            Z_Privacy__c = null,
                            Z_PrivacyPubblicita__c = null,
                            Z_Privacy_InfoTerzi__c = null,
                            Z_PwdTmpChiaro__c = null,
                            Z_RichiestaCanc__c = false,
                            Z_UtentePortale__c = false)
                    );
                }

                update listConUpd;
            } else if (param.updateLeads) {
                List<Lead> listLeadUpd = new List<Lead>();

                for (Lead lea : (List<Lead>) listSobj) {
                    if (lea.Portal_Users__r.isEmpty()) {
                        listLeadUpd.add(new Lead(Id = lea.Id,
                                Z_AttesaConfermaEmail__c = false,
                                Z_AttesaConfermaUserName__c = false,
                                Z_DaCancellare__c = false,
                                Data_Richiesta_Accesso_Portale__c = null,
                                Z_DataInvioMailReg__c = null,
                                Z_DataRichiestCanc__c = null,
                                Z_Data_Sott_NL__c = null,
                                Z_Data_Sottoscrizione_Informativa__c = null,
                                Z_Disiscrizione_NL__c = null,
                                Z_EmailTmp__c = null,
                                Z_Facebook_ID__c = null,
                                Z_Informativa_Privacy__c = null,
                                Z_LanguageLocaleKey__c = null,
                                Z_Newsletter__c = null,
                                Z_NewsletterTMP__c = null,
                                Z_PasswordTmp__c = null,
                                Z_PortaleReg__c = null,
                                Z_PortalUserLogin__c = null,
                                Z_Privacy__c = null,
                                Z_PrivacyPubblicita__c = null,
                                Z_Privacy_InfoTerzi__c = null,
                                Z_PwdTmpChiaro__c = null,
                                Z_RichiestaCanc__c = false,
                                Z_UtentePortale__c = false)
                        );
                    }
                }

                update listLeadUpd;

            } else {
                inactivePortalUsers(listSobj);
                delete listSobj;
            }
        }
    }

    void inactivePortalUsers(List<SObject> listSobj) {

        List<Z_PortalUser__c> listPUUpd = new List<Z_PortalUser__c>();

        for (Z_PortalUser__c pu : (List<Z_PortalUser__c>) listSobj) {
            if (pu.Z_isEnabled__c) {
                listPUUpd.add(new Z_PortalUser__c(Id = pu.Id,
                        Z_isEnabled__c = false));
            }
        }

        update listPUUpd;
    }

    //07/02/2019:ABorsani:creato per 23011 - Batch_DeleteContactLead
    static void byPassInactiveContact() {

        VariabiliStatiche.bypassInactiveContact = true;
    }
    //

    global void finish(Database.BatchableContext BC) {

        setBypassLookupFilters(false);

        if (param.performAllSteps && !param.timeoutCallout) {

            if (param.deletePUCont) {

                //Rilancio batch per passaggio successivo
                param.deletePUCont = false;
                param.updateContacts = true;
                Database.executeBatch(new Batch_DeleteContactLead(param), numRec);
            } else if (param.updateContacts) {

                //Rilancio batch per passaggio successivo
                param.updateContacts = false;
                param.deletePULead = true;
                Database.executeBatch(new Batch_DeleteContactLead(param), numRec);
            } else if (param.deletePULead) {

                //Rilancio batch per passaggio successivo
                param.deletePULead = false;
                param.updateLeads = true;
                Database.executeBatch(new Batch_DeleteContactLead(param), numRec);
            }
        }
    }

    void setBypassLookupFilters(Boolean isBypass) {

        //Used to bypass temporarily/restore lookup filters at least on contact.AccountId field for inactive accounts
        update new User(Id = currUserId,
                Z_BypassLookupFilter__c = isBypass);
    }

    private void checkActivePortalUser(List<SObject> listSobj, List<String> replacedStrings, Map<String, String> mapLogins, Map<String, String> mapActiveUsers) {
        for (Z_PortalUser__c tmpPortalUser : (List<Z_PortalUser__c>) listSobj) {
            String replaced = convertStringRegex(tmpPortalUser.Z_Login__c);
            replacedStrings.add(replaced);
        }

        List<Z_PortalUser__c> utentiAttivi = [SELECT Id, Z_Login__c, Z_isEnabled__c FROM Z_PortalUser__c WHERE Z_Login__c IN :replacedStrings AND Z_isEnabled__c = TRUE];
        Map<String, String> mapEmailLoginsActiveUsers = new Map<String, String>();
        for (Z_PortalUser__c tmpPortalUser : utentiAttivi) {
            mapEmailLoginsActiveUsers.put(tmpPortalUser.Z_Login__c, tmpPortalUser.Z_Login__c);
        }

        /** PER TUTTI GLI UTENTI DA CANCELLARE, CERCO SE ESISTE UNA COPIA DI UNO ATTIVO. SE ESISTE NON LO CANCELLO DA LDAP*/
        for (Z_PortalUser__c tmpPortalUser : (List<Z_PortalUser__c>) listSobj) {
            String replaced = convertStringRegex(tmpPortalUser.Z_Login__c);
            Boolean existsActiveUser = mapEmailLoginsActiveUsers.get(replaced) != null;
            if (existsActiveUser) {
                mapActiveUsers.put(tmpPortalUser.Id, tmpPortalUser.Z_Login__c);
            } else {
                if (param.deletePUCont) {
                    mapLogins.put(tmpPortalUser.Z_Login__c, tmpPortalUser.Z_Contatto__c);
                } else if (param.deletePULead) {
                    mapLogins.put(tmpPortalUser.Z_Login__c, tmpPortalUser.Z_Lead__c);
                }
            }
        }
    }

    private Integer callWebServiceLDAP(Map<String, String> mapLogins) {
        Boolean ignoreNotFound = false;
        JSONGenerator jsonGen = JSON.createGenerator(true);
        jsonGen.writeStartObject();
        jsonGen.writeFieldName('users');
        jsonGen.writeStartArray();
        for (String tmpEmail : mapLogins.keySet()) {
            jsonGen.writeString(tmpEmail);
        }
        jsonGen.writeEndArray();
        jsonGen.writeObjectField('ignoreNotFound', ignoreNotFound);
        jsonGen.writeEndObject();

        System.debug('### json body ' + jsonGen.getAsString());

        HttpRequest req = new HttpRequest();
        req.setHeader('Content-Type', param.contentType);
        req.setHeader('Authorization', 'Bearer ' + param.token);
        req.setEndpoint(param.endPoint);
        req.setMethod(param.method);
        req.setBody(jsonGen.getAsString());
        req.setTimeout(30000);

        System.debug('### ' + req.getBody());

        Http http = new Http();
        HttpResponse response = http.send(req);
        System.debug('### responseLog BODY: ' + response.getBody());
        System.debug('### responseLog STATUS: ' + response.getStatusCode());

        if (response.getStatusCode() == 400) {
            sendEmailMessageErrors(response, mapLogins);
        }
        return response.getStatusCode();
    }

    private void sendEmailMessageErrors(HttpResponse response, Map<String, String> mapLogins){
        List<Id> userIds = new List<Id>();
        for (GroupMember tmpMember : this.groupLDAP.GroupMembers) {
            userIds.add(tmpMember.UserOrGroupId);
        }

        List<User> users = [SELECT Id, Name FROM User WHERE Id IN :userIds];
        System.debug('### users: ' + users);
        List<Messaging.SingleEmailMessage> emailsToSend = new List<Messaging.SingleEmailMessage>();
        Messaging.EmailFileAttachment csvAttachment = createCSV(response, mapLogins);
        System.debug('### csvAttachment: ' + csvAttachment);
        if (csvAttachment != null) {
            for (User tmpUser : users) {
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                String subject = param.deletePUCont ? 'Contatti' : 'Lead';
                email.setSubject('Errori LDAP Cancellazione Portal Users ' + subject);
                email.setPlainTextBody('Ciao ' + tmpUser.Name + ',\n\nIn allegato la lista di Utenti Portale che non sono stati cancellati su LDAP. \n\n' +
                        'Non è richiesta alcuna ulteriore azione, in quanto gli Utenti Portale non sono mai esistiti oppure sono stati cancellati in precedenza.');
                email.setFileAttachments(new Messaging.EmailFileAttachment[]{
                        csvAttachment
                });
                email.setTargetObjectId(tmpUser.Id);
                email.setSaveAsActivity(false);
                emailsToSend.add(email);
            }
            System.debug('### emailToSend: ' + emailsToSend);
            Messaging.SendEmailResult [] r = Messaging.sendEmail(emailsToSend);
        }
    }

    private Messaging.EmailFileAttachment createCSV(HttpResponse response, Map<String, String> mapLogins){
        Messaging.EmailFileAttachment csvAttachment;
        try {
            Map<String, Object> jsonObject = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
            System.debug('### JSON Deserialize Body: ' + jsonObject);
            List<Object> emailErrors = (List<Object>) jsonObject.get('emailNotDeleted');
            if (emailErrors!=null) {
                String header = 'Email, SalesforceId \n';
                String finalString = header;
                for (Object tmpEmail : emailErrors) {
                    String idSalesforce = mapLogins.get(String.valueOf(tmpEmail)) != null ? mapLogins.get(String.valueOf(tmpEmail)) : '';
                    String recordString = String.valueOf(tmpEmail) + ',' + idSalesforce + '\n';
                    finalString += recordString;
                }
                csvAttachment = new Messaging.EmailFileAttachment();
                Blob csvBlob = Blob.valueOf(finalString);
                String csvname = 'EmailErrorsLDAP.csv';
                csvAttachment.setFileName(csvname);
                csvAttachment.setBody(csvBlob);
                System.debug('### creating csv...');
            }
            return csvAttachment;
        } catch (Exception e){
            System.debug('Exception:' + e.getMessage() + ' - line: ' + e.getLineNumber());
            return null;
        }
    }

    private void sendEmailMessageActiveUser(Map<String, String> mapActiveUsers){
        List<Id> userIds = new List<Id>();
        for (GroupMember tmpMember : this.groupLDAP.GroupMembers) {
            userIds.add(tmpMember.UserOrGroupId);
        }

        List<User> users = [SELECT Id, Name FROM User WHERE Id IN :userIds];
        List<Messaging.SingleEmailMessage> emailsToSend = new List<Messaging.SingleEmailMessage>();
        Messaging.EmailFileAttachment csvAttachment = createCSVActiveUser(mapActiveUsers);
        System.debug('### csvAttachment: ' + csvAttachment);
        if (csvAttachment != null) {
            for (User tmpUser : users) {
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                email.setSubject('Portal Users non cancellati da LDAP ');
                email.setPlainTextBody('Ciao ' + tmpUser.Name + ',\n\nIn allegato la lista di Utenti Portale che non sono stati cancellati su LDAP poichè su Salesforce esiste almeno un Portal User attivo.');
                email.setFileAttachments(new Messaging.EmailFileAttachment[]{
                        csvAttachment
                });
                email.setTargetObjectId(tmpUser.Id);
                email.setSaveAsActivity(false);
                emailsToSend.add(email);
            }
            System.debug('### emailToSend: ' + emailsToSend);
            Messaging.SendEmailResult [] r = Messaging.sendEmail(emailsToSend);
        }
    }

    private Messaging.EmailFileAttachment createCSVActiveUser(Map<String, String> mapActiveUser){
        Messaging.EmailFileAttachment csvAttachment;
        try {
            String header = 'Email, SalesforceId \n';
            String finalString = header;
            for (String tmpIdEmailActive : mapActiveUser.keySet()) {
                String recordString = mapActiveUser.get(String.valueOf(tmpIdEmailActive)) + ',' + tmpIdEmailActive + '\n';
                finalString += recordString;
            }
            csvAttachment = new Messaging.EmailFileAttachment();
            Blob csvBlob = Blob.valueOf(finalString);
            String csvname = 'UtentiPortaleAttivi.csv';
            csvAttachment.setFileName(csvname);
            csvAttachment.setBody(csvBlob);
            System.debug('### creating csv...');
            return csvAttachment;
        } catch (Exception e) {
            System.debug('Exception:' + e.getMessage() + ' - line: ' + e.getLineNumber());
            return null;
        }
    }

    private String convertStringRegex(String login){
        String replaced = login.replaceAll('_[0-9]{2}:[0-9]{2}:[0-9]{2}Z_DEL','');
        replaced = replaced.replaceAll('_[0-9]{2}_[0-9]{2}_[0-9]{2}Z_DEL','');
        return replaced;
    }

    global class Params {

        public List<Id> listDelPUCont = new List<Id>();
        public List<Id> listUpdCont = new List<Id>();
        public List<Id> listDelPULead = new List<Id>();
        public List<Id> listUpdLead = new List<Id>();

        public Boolean performAllSteps = true;
        public Boolean deletePUCont = false;
        public Boolean updateContacts = false;
        public Boolean deletePULead = false;
        public Boolean updateLeads = false;
        public Boolean timeoutCallout = false;

        public String endPoint = '';
        public String token = '';
        public String method = '';
        public String contentType = '';

        public Integer statusCode = 0;
    }
}