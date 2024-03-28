/**
*	Autore:			Alberto Franzini
*	Data Creazione:
*	Descrizione:	Gestisce l'invio dei Documenti per un Ordine di Servizio mediante mail
*	Classi di test:	Test_Ordini_di_Servizio_Classi
*
* 	Ultima Modifica: EScudo:23/01/2017: Aggiunti documenti di contratto assistenza Primetech.
*					ABorsani: 01/02/2019: 22013 - ODS gestiti da Primetech
*
*/
public class invioDocOrdiniDiServizioController {

    public Boolean error { get; set; }
    public Boolean showBcc {get; set;}
    public String odsID { get; set; }
    public Z_OrdineServizio__c ods { get; set; }

    public String destMail { get; set; }
    public String emailText { get; set; }
    public String toCc { get; set; }
    public String toBcc {get; set;}
    public String oggetto { get; set; }
    public Boolean condizPagamBonifico { get; set; }
    public Boolean flagDocOfferta { get; set; }

    //public List<Attachment> newAttachments { get; set; }
    public List<ContentVersion> newAttachments { get; set; }
    //public List<Attachment> newDocAttachments { get; set; }   //COMMENTO PER MIGRAZIONE A FILE -- GVitanza
    //public List<Attachment> allegati { get; set; }    //COMMENTO PER MIGRAZIONE A FILE -- GVitanza
    public List<ContentVersion> files { get; set; }
    //public List<custAttach> listCustAtt { get; set; }     //COMMENTO PER MIGRAZIONE A FILE -- GVitanza
    public List<custFiles> listCustFiles { get; set; }
    public List<Attachment> listDocAtt { get; set; }
    public List<ContentVersion> listDocFiles { get; set; }
    public List<String> allegatiID { get; set; }
    public Boolean tblAttRender { get; set; }
    public Boolean tblAttDocRender { get; set; }

    // Numero di attachments gestibili
    public static final Integer NUM_ATTACHMENTS_TO_ADD = 1;

    public List<Messaging.EmailFileAttachment> lefa { get; set; }

    Email__c emailCS;

    static Id idOds;

    public static String paramId = 'id';
    //ftrapani 20180725 per bonifico anticipato recupero risorsa statica con dati pagamento
    public static String descrPagamAnt = 'PAGAMENTO ANTICIPATO';

    public static String moduloAccettazione = 'ModuloAccettazione.pdf';
    public static String moduloOfferta = 'Offerta.pdf';

    Boolean isPrimetech = false;

    //20230829 - MARINELLI BICSWT-1602 INIZIO
    public List<SelectOption> addressOption{get;set;}
    public String selectedAddress{get;set;}
    public List<String> allowedAddresses{get;set;}
    //20230829 - MARINELLI BICSWT-1602 FINE
    public invioDocOrdiniDiServizioController() {

        error = false;
        showBcc = false;
        toBcc='';
        odsID = ApexPages.currentPage().getParameters().get(paramId);

        //20230829 - MARINELLI BICSWT-1602 INIZIO
        emailCS = Email__c.getInstance();
        allowedAddresses = (emailCS.PossibleSenderEmailODSDoc__c).split(';');


        List<OrgWideEmailAddress> listOWEA = [SELECT Id, DisplayName FROM OrgWideEmailAddress WHERE DisplayName IN: allowedAddresses]; //
        addressOption = new List<SelectOption>();

        for(OrgWideEmailAddress orgAdd : listOWEA) {
            addressOption.add(new SelectOption(orgAdd.Id,orgAdd.DisplayName));
        }
        System.debug('###MIRKO::addressOption::'+addressOption);
        //20230829 - MARINELLI BICSWT-1602 FINE

        //01/02/2019:ABorsani:aggiunto campo Z_Cliente__r.Z_MacroArea__c per "22013 - ODS gestiti da Primetech"
        //24/09/2019:Slantini:aggiunto campo Selezione_Modulo__c per "25144 - ODS Terziario"
        ods = [
                SELECT Z_TipoServizio__c, Z_Telefono_Intervento__c, Z_Telefono_Cliente__c, Z_Societa_Intervento__c, Z_Servizio__c, Z_Tipo_Contratto__c,
                        Z_Serial_Number__c, Z_Provincia_Intervento__c, Z_Provincia_Cliente__c, Z_Prodotto_BT__c, Z_Posta_Elettronica_Intervento__c,
                        Z_Posta_Elettronica_Cliente__c, Z_Materiale_Inviato__c, Z_Importo__c, Z_Fatturazione__c, Z_Difetto__c, Z_Contatto_Intervento__c,
                        Z_Condizioni_di_Pagamento__c, Z_Cliente__c, Z_Cap_Intervento__c, Z_Cap_Cliente__c, Z_Articoli_da_Sostituire__c, Stato__c, Name, Id,
                        Z_Provenienza__c, Z_IDTicket__c, Z_Codice_Reso_Esic__c,Z_Combo__c, Z_Cliente__r.Z_MacroArea__c, Z_Selezione_Articolo_Servizio__c,
                        Z_Data_Acquisto__c, Z_Cliente__r.Name, Selezione_Modulo__c,
                        //ftrapani 20180801 modificata query per controlli pagamenti bonifico
                (
                        SELECT Z_DescrizioneCondizionePagamento__c
                                FROM Codici_di_Fatturazione__r
                                WHERE Z_Selezionato__c = TRUE
                )
                //
                        FROM Z_OrdineServizio__c
                        WHERE Id = :odsID
        ];

        idOds = ods.Id;



        System.debug('### invioDocOrdiniDiServizioController:ods.Z_TipoServizio__c - isPrimetech ' + ods.Z_TipoServizio__c + ' - ' + isPrimetech );
        isPrimetech = (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_PTASSTEC ||
                ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_PTMESSFUNZ);

        oggetto = 'Documentazione per Ordine di Servizio: ' + ods.Name + ' // ' + ods.Z_TipoServizio__c;

        // L'indirizzo email proposto dipende dalla provenienza
        //15/12/2015:ABorsani: spostata logica nel metodo
        destMail = Util_ODS.recuperaEmail(ods);

        //29/07/2015:SAnastasi: PPM Luglio 2015 - ticket 82662
        //04/11/2014:ABorsani: recupero testo email default

        if(ods.Z_TipoServizio__c == 'UM - Permuta'){showBcc=true; toBcc=emailCS.BccOdsUmPermuta__c;}
        List<EmailTemplate> listTempl; // =  Util.getEmailTemplate(emailCS.EmailODSDoc__c);

        if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_ASSONSITEFG) {
            listTempl = Util.getEmailTemplate(emailCS.Template_ODS_UM_Ass_On_Site_FG_Email_Doc__c);
        } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_CONTRATTI) {
            listTempl = Util.getEmailTemplate(emailCS.Template_ODS_UM_Contratti_Email_Doc__c);
        } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_EXC) {
            listTempl = Util.getEmailTemplate(emailCS.Template_ODS_UM_Exchange_Email_Doc__c);
        } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_INTVERTECN) {
            listTempl = Util.getEmailTemplate(emailCS.Template_ODS_UM_Int_Ver_Tec_Email_Doc__c);
        } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_MESINFUNZ) {
            listTempl = Util.getEmailTemplate(emailCS.Template_ODS_UM_Messa_In_Funz_Email_Doc__c);
        } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_RIPARAZ) {
            listTempl = Util.getEmailTemplate(emailCS.Template_ODS_UM_Riparazione_Email_Doc__c);
        } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_VISMANPREV) {
            listTempl = Util.getEmailTemplate(emailCS.Template_ODS_UM_Vis_Man_Prev_Email_Doc__c);
        } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_PERMUTA) {
            listTempl = Util.getEmailTemplate(emailCS.Template_ODS_UM_Permuta_Email_Doc__c);
        } else {
            listTempl = Util.getEmailTemplate(emailCS.EmailODSDoc__c);
        }
        //
        emailText = !listTempl.isEmpty() ? listTempl[0].Body : null;

        flagDocOfferta = true;
        error = false;
        //listCustAtt = new List<custAttach>();     //COMMENTO PER MIGRAZIONE A FILE -- GVitanza
        listCustFiles = new List<custFiles>();
        listDocAtt = new List<Attachment>();
        listDocFiles = new List<ContentVersion>();
        tblAttRender = false;
        tblAttDocRender = false;
        //allegati = new List<Attachment>();    //COMMENTO PER MIGRAZIONE A FILE -- GVitanza
        files = new List<ContentVersion>();
        allegatiID = new List<String>();

        newAttachments = new List<ContentVersion>();
        for (Integer i = 0; i < NUM_ATTACHMENTS_TO_ADD; i++) {
            newAttachments.add(new ContentVersion());
        }

        /* newDocAttachments = new List<Attachment>();  //COMMENTO PER MIGRAZIONE A FILE -- GVitanza
        for (Integer i = 0; i < NUM_ATTACHMENTS_TO_ADD; i++) {
            newDocAttachments.add(new Attachment());
        } */

        // Se l'articolo corrispondente al Serial Number non è specificato impedisco l'invio
        if (!error) {
            if (ods.Z_Prodotto_BT__c == null) {
                SystemMessage.messageError('ATTENZIONE: occorre specificare l\'Articolo BT per inviare la documentazione!');
                error = true;
            }
        }

        // Verifico che sia stato specificato un PRODOTTO sulla riga d'ordine (es. in Sost. F.G. o Exchange)
        if (!error) {

            for (Z_RigaOrdineServizio__c rods : listROS) {

                if (rods.Z_Prodotto__c == null) {
                    SystemMessage.messageWarning('Occorre specificare il PRODOTTO sulla riga d\'ordine!');
                    error = true;
                    break;
                }

                //28/01/2019:ABorsani:aggiunto campo Z_Combo__c per "22013 - ODS gestiti da Primetec"
                if (!error) {
                    if (rods.Z_Articolo_non_fatturabile__c && ods.Z_Combo__c &&
                            (rods.Z_ImportoContratto__c == null || rods.Z_ImportoContratto__c == 0 ||
                                    rods.Z_Importo_ricambi__c == null || rods.Z_Importo_ricambi__c == 0
                            ) &&
                            (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_PTASSTEC ||
                                    ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_PTMESSFUNZ)) {
                        SystemMessage.messageError('ATTENZIONE: occorre specificare l\'importo del contratto e/o dei ricambi!');
                        error = true;
                    }
                }
                //

            }
        }

        // Verifico che sia stato specificato un PREZZO DI VENDITA (tranne per Exchange)
        if (!error)
        //28/01/2019:ABorsani:aggiunta condizione su Primetech "22013 - ODS gestiti da Primetec"
        {
            if (ods.Z_Importo__c == 0 && ods.Z_TipoServizio__c != Cost.ODS_TIPOSERV_UM_EXC && ods.Z_TipoServizio__c != Cost.ODS_TIPOSERV_UM_CONTRATTI &&
                    ods.Z_TipoServizio__c != Cost.ODS_TIPOSERV_PTASSTEC && ods.Z_TipoServizio__c != Cost.ODS_TIPOSERV_PTMESSFUNZ) {
                SystemMessage.messageWarning('Occorre specificare un PREZZO VENDITA sull\'articolo fatturabile!');
                error = true;
            }
        }

        /*
        // Per Exchange verifico che sia stato specificato il Codice di Reso Esic
        if(!error) {
            if(ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_EXC) {
                if(ods.Z_Codice_Reso_Esic__c == null || ods.Z_Codice_Reso_Esic__c == '') {
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Warning,'Occorre specificare il CODICE di RESO ESIC!'));
                    error = true;
                }
            }
        }
        */
    }

    //25/07/2017:ABorsani:aggiunto per ridurre il numero di query sulle righe dell'ordine di servizio
    static List<Z_RigaOrdineServizio__c> listROS {

        get {
            if (listROS == null)
            //25/07/2017: aggiunto campi Z_NoStampa__c, Z_Articolo_non_fatturabile__c
            {
                listROS = [
                        SELECT Id, Z_Prodotto__c, Z_NoStampa__c, Z_Articolo_non_fatturabile__c,
                                Z_ImportoContratto__c, Z_Importo_ricambi__c
                                FROM Z_RigaOrdineServizio__c
                                WHERE Z_Ordine_di_servizio__c = :idOds
                ];
            }

            return listROS;
        }

        set;
    }

    public PageReference sendEmail() {
System.debug('###MIRKO::sendEmail');
        // Se l'Ods è negli stati seguenti non è possibile inviare documentazione
        if (ods.Stato__c == Cost.ODS_REGISTRATO || ods.Stato__c == Cost.ODS_INLAVORAZIONE || ods.Stato__c == Cost.ODS_CHIUSO || ods.Stato__c == Cost.ODS_ANNULLATO) {
            SystemMessage.messageWarning('Non è possibile inviare Documentazione se lo stato dell\'Ordine è ' + ods.Stato__c);
            return null;
        }

        List<String> dest = new List<String>();
        List<String> to = new List<String>();
        List<String> bcc = new List<String>();
        if (String.isNotBlank(destMail)) dest.addAll(destMail.split(';'));
        if (String.isNotBlank(toCc)) to.addAll(toCc.split(';'));
        if (String.isNotBlank(toBcc) && showBcc) bcc.addAll(toBcc.split(';'));

        // E' necessario specificare almeno un destinatario della email
        if (dest.isEmpty() && to.isEmpty()) {
            SystemMessage.messageWarning('Occorre specificare almeno un destinatario!');
            return null;
        }

        //25/11/2015:ABorsani:commentata per attivazione aggiornamento critico getContent() e getContentAsPDF()
        //Savepoint sp = Database.setSavepoint();
        Savepoint sp;
System.debug('###MIRKO::sendEmail::'+selectedAddress);
        try {

            // Creo il messaggio da inviare
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();

            // Imposto i parametri
            if (!dest.isEmpty()) mail.setToAddresses(dest);
            if (!to.isEmpty()) mail.setCcAddresses(to);
            if (!bcc.isEmpty()) mail.setBccAddresses(bcc);

            //01/02/2019:ABorsani:aggiunta per "22013 - ODS gestiti da Primetech"
            addDestinatariCcn(mail);

            //

            //29/10/2014:ABorsani:sosituzione mittente
            //mail.setSenderDisplayName(Userinfo.getName());

            //20230829 - MARINELLI BICSWT-1602 INIZIO
            mail.setOrgWideEmailAddressId(selectedAddress);
            /*List<OrgWideEmailAddress> listOWEA = [
                    SELECT Id
                            FROM OrgWideEmailAddress
                            WHERE Address = :emailCS.SenderEmailODSDoc__c
            ];
            if (!listOWEA.isEmpty()) {
                mail.setOrgWideEmailAddressId(listOWEA[0].Id);
            }*/

            //20230829 - MARINELLI BICSWT-1602 FINE
            mail.setSubject(oggetto);
            mail.setPlainTextBody(emailText);
            mail.setUseSignature(false);
            mail.setSaveAsActivity(false);

            // AGGIUNGO ALLEGATI ALLA MAIL
            List<Messaging.EmailFileAttachment> attachs = new List<Messaging.EmailFileAttachment>();

            // Recupero gli allegati precedentemente inseriti

            /* if (!allegatiID.isEmpty()) {        //COMMENTO PER MIGRAZIONE A FILE -- GVitanza
                for (Attachment curr : [
                        SELECT Body, Name, ContentType
                                FROM Attachment
                                WHERE Id IN :allegatiID
                ]) {
                    Messaging.EmailFileAttachment temp = new Messaging.EmailFileAttachment();
                    temp.setBody(curr.Body);
                    temp.setFileName(curr.Name);
                    temp.setContentType(curr.ContentType);
                    attachs.add(temp);
                    curr.Body = null; // Annullo Body per problema Max View State (128k)
                }
            } */

            if (!allegatiID.isEmpty()) {
                for (ContentVersion curr : [
                        SELECT VersionData, Title, FileType
                        FROM ContentVersion
                        WHERE Id IN :allegatiID
                ]) {
                    Messaging.EmailFileAttachment temp = new Messaging.EmailFileAttachment();
                    temp.setBody(curr.VersionData);
                    temp.setFileName(curr.Title);
                    attachs.add(temp);
                    curr.VersionData = null; // Annullo Body per problema Max View State (128k)
                }
            }

            // *** Aggiungo agli allegati i pdf del Documento Offerta ***
            lefa = new List<Messaging.EmailFileAttachment>();
            lefa = addAttachmentDocOfferta();
            if (!lefa.isEmpty()) {
                for (Messaging.EmailFileAttachment efa : lefa) {
                    attachs.add(efa);
                }
            }

            //ftrapani 20180725 per bonifico anticipato recupero risorsa statica con dati pagamento
            Boolean isBonificoFromCodiceFatturazione = verificaPagamentoCodiciFatturazione();
            if (ods.Z_Condizioni_di_Pagamento__c == Cost.ODS_CONDPAGAM_BONIFICO || isBonificoFromCodiceFatturazione) {

                Boolean isOk4DatiBonifico = verificaTipologiaEdEscludiStampa();
                if (isOk4DatiBonifico) {

                    Messaging.EmailFileAttachment efaDP = new Messaging.EmailFileAttachment();

                    efaDP = addDatiPagamento();
                    if (efaDP.body != null) {
                        attachs.add(efaDP);
                    }
                }
            }

            mail.setFileAttachments(attachs);

            //25/11/2015:ABorsani:aggiunta per attivazione aggiornamento critico getContent() e getContentAsPDF()
            sp = Database.setSavepoint();

            // INVIO
            List<Messaging.SendEmailResult> results;
            try {
                results = Messaging.sendEmail(new Messaging.SingleEmailMessage[]{
                        mail
                });
            } catch (Exception e) {

                SystemMessage.messageError(e);
                System.debug('catch INVIO EMAIL ---> ' + e.getMessage());

                // Aggiunta istruzione di rollback per ripristinare lo stato del db
                Database.rollback(sp);
                return null;
            }

            // L'invio della mail potrebbe non essere andato a buon fine
            Boolean success = true;
            for (Messaging.SendEmailResult ser : results) {
                if (!ser.isSuccess()) {
                    success = false;
                    break;
                }
            }

            if (success) {

                // Aggiungo la MAIL nell'elenco correlato dedicato
                Z_Email_Contratti_Servizi__c emailContr =
                        new Z_Email_Contratti_Servizi__c(Z_Ordine_di_Servizio__c = ods.Id,
                                Z_Indirizzo_To__c = destMail,
                                Z_Indirizzi_CC__c = toCc,
                                Z_Oggetto__c = oggetto,
                                Z_Testo__c = emailText);
                //emailContr.Z_Contratto__c = ods.Id;
                insert emailContr;

                // INSERISCO GLI ALLEGATI nell'elenco Note e Allegati dell'elenco correlato dedicato
                /* if (!allegatiID.isEmpty()) {     //COMMENTO PER MIGRAZIONE A FILE -- GVitanza
                    for (Attachment newAtt : [
                            SELECT Body, Name, ContentType
                                    FROM Attachment
                                    WHERE Id IN :allegatiID
                    ])

                    {
                        if (newAtt.Name != null && newAtt.Body != null) {
                            Attachment attEmailContr;
                            attEmailContr = newAtt.clone();
                            attEmailContr.ParentId = emailContr.Id;
                            attEmailContr.IsPrivate = false;
                            attEmailContr.OwnerId = UserInfo.getUserId();
                            attEmailContr.Body = newAtt.Body;
                            attEmailContr.Name = newAtt.Name;
                            attEmailContr.ContentType = newAtt.ContentType;
                            insert attEmailContr;
                            newAtt.Body = null; // Annullo Body per problema Max View State (128k)
                        }
                    }
                } */

                // INSERISCO GLI ALLEGATI nell'elenco Note e Allegati dell'elenco correlato dedicato
                if (!allegatiID.isEmpty()) {
                    for (ContentVersion newAtt : [
                            SELECT VersionData, Title, FileType
                            FROM ContentVersion
                            WHERE Id IN :allegatiID
                    ])

                    {
                        if (newAtt.Title != null && newAtt.VersionData != null) {
                            ContentVersion attEmailContr;
                            attEmailContr = newAtt.clone();
                            attEmailContr.ContentBodyId = null;
                            attEmailContr.FirstPublishLocationId = emailContr.Id;
                            attEmailContr.OwnerId = UserInfo.getUserId();
                            attEmailContr.VersionData = newAtt.VersionData;
                            attEmailContr.Title = newAtt.Title;
                            attEmailContr.PathOnClient = newAtt.Title;
                            insert attEmailContr;
                            newAtt.VersionData = null; // Annullo Body per problema Max View State (128k)
                        }
                    }
                }

               /* // *** Inserisco come allegato anche il Documento per l'Offerta inviato ***   //COMMENTO PER MIGRAZIONE A FILE -- GVitanza
                if (!lefa.isEmpty()) {
                    for (Messaging.EmailFileAttachment efa : lefa) {
                        Attachment attPdf = new Attachment(ParentId = emailContr.Id,
                                IsPrivate = false,
                                OwnerId = UserInfo.getUserId(),
                                Body = efa.body,
                                Name = efa.fileName,
                                ContentType = efa.contentType);
                        insert attPdf;
                    }
                }

                // ELIMINO SEMPRE GLI ALLEGATI dall'Os
                delete allegati; */

                // *** Inserisco come allegato anche il Documento per l'Offerta inviato ***
                if (!lefa.isEmpty()) {
                    for (Messaging.EmailFileAttachment efa : lefa) {
                        ContentVersion attPdf = new ContentVersion(FirstPublishLocationId = emailContr.Id,
                                OwnerId = UserInfo.getUserId(),
                                VersionData = efa.body,
                                Title = efa.fileName,
                                PathOnClient = efa.fileName);
                        insert attPdf;
                    }
                }

                // ELIMINO SEMPRE GLI ALLEGATI dall'Os
                List<ContentVersion> conDocList = [SELECT ContentDocumentId FROM ContentVersion WHERE Id IN :files];
                Set<Id> conDocId = new Set<Id>();
                for(ContentVersion cv : conDocList){
                    conDocId.add(cv.ContentDocumentId);
                }
                List<ContentDocument> contentDocuments = [SELECT Id FROM ContentDocument WHERE Id IN :conDocId];
                delete contentDocuments;

                // Cambio lo stato dell'Ods, salvo le Date di Offerta e Scadenza e torno all'Ods
                Date dtToday = Date.today();
                ods.Stato__c = 'Preventivato';
                ods.Z_Data_Invio_Offerta__c = dtToday;
                ods.Z_Data_Scadenza_Offerta__c = dtToday + 30;
                update ods;

                PageReference pageCS = new PageReference('/' + odsID);
                return pageCS;

            } else {
                SystemMessage.messageWarning('Specificare almeno un indirizzo email valido');
                return null;
            }

        } catch (Exception e) {

            if (sp != null) {
                Database.rollback(sp);
            }

            SystemMessage.messageError(e);
            System.debug('ERRORE:: ' + e.getMessage());
            return null;
        }
    }

    //01/02/2019:ABorsani:aggiunta per "22013 - ODS gestiti da Primetech"
    void addDestinatariCcn(Messaging.SingleEmailMessage mail) {

        System.debug('### invioDocOrdiniDiServizioController:addDestinatariCcn - isPrimetech ' + isPrimetech);

        if (isPrimetech || Test.isRunningTest()) {

            List<String> listDestCC = new List<String>();

            List<User> listUs = [
                    SELECT Id,Email
                            FROM User
                            WHERE Z_TipoODS__c INCLUDES (:ods.Z_TipoServizio__c)
                                    AND
                                    Z_AreaODS__c INCLUDES (:ods.Z_Cliente__r.Z_MacroArea__c)
                                    AND
                                    IsActive = TRUE
            ];

            for (User us : listUs) {

                listDestCC.add(us.Email);
            }

            mail.setBccAddresses(listDestCC);

            System.debug('### invioDocOrdiniDiServizioController:addDestinatariCcn - mail ' + mail);
        }
    }
    //

    public PageReference cancel() {
        PageReference pageCS = new PageReference('/' + odsID);
        return pageCS;
    }

    //ftrapani 20180725 per bonifico anticipato recupero risorsa statica con dati pagamento
    public Boolean verificaPagamentoCodiciFatturazione() {

        Boolean isBonifico = false;

        for (Z_CodiceFatturazione__c codFatt : ods.Codici_di_Fatturazione__r) {

            if (codFatt.Z_DescrizioneCondizionePagamento__c == descrPagamAnt) {

                isBonifico = true;
                break;
            }

        }

        return isBonifico;
    }

    //ftrapani 20180913 se tiposervizio diverso da quelli indicati e prodotto bticino con escludi stampa, non invio il doc datiBonifico
    public Boolean verificaTipologiaEdEscludiStampa() {

        Boolean isOk = true;

        //28/01/2019:ABorsani:aggiunta condizione per escludere contratti Primetech "22013 - ODS gestiti da Primetec"
        if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_EXC ||
                ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_ASSONSITEGAR ||
                ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_MANDACONTR ||
                isPrimetech) {

            isOk = false;
        }

        if (isOk) {

            for (Z_RigaOrdineServizio__c rods : listROS) {

                System.debug('verificaEscludiStampa rods nostampa ' + rods.Z_NoStampa__c + ' no bticino ' + rods.Z_Articolo_non_fatturabile__c);

                if (rods.Z_NoStampa__c && !rods.Z_Articolo_non_fatturabile__c) {

                    isOk = false;
                    break;
                }
            }
        }

        return isOk;
    }

    //ftrapani 20180725 per bonifico anticipato recupero risorsa statica con dati pagamento
/*    public Attachment addAttachmentDatiPagamento() {      //COMMENTO PER MIGRAZIONE A FILE -- GVitanza

        Attachment attDP = new Attachment();
        Messaging.EmailFileAttachment efa = addDatiPagamento();

        if (efa.body != null) {

            attDP.ParentId = ods.Id;
            attDP.IsPrivate = false;
            attDP.OwnerId = UserInfo.getUserId();
            attDP.Body = efa.body;
            attDP.Name = efa.fileName;

            try {

                insert attDP;

            } catch (Exception e) {

                SystemMessage.controllerError('invioDocOrdiniDiServizioController', e);
            }

            efa.body = null;
            efa.fileName = null;

        }

        return attDP;
    }
 */
    public ContentVersion addAttachmentDatiPagamento() {

        ContentVersion attDP = new ContentVersion();
        Messaging.EmailFileAttachment efa = addDatiPagamento();

        if (efa.body != null) {

            attDP.FirstPublishLocationId = ods.Id;
            attDP.OwnerId = UserInfo.getUserId();
            attDP.VersionData = efa.body;
            attDP.Title = efa.fileName;
            attDP.PathOnClient = efa.fileName;

            try {

                insert attDP;

            } catch (Exception e) {

                SystemMessage.controllerError('invioDocOrdiniDiServizioController', e);
            }

            efa.body = null;
            efa.fileName = null;

        }

        return attDP;
    }

    public Messaging.EmailFileAttachment addDatiPagamento() {

        Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();

        List<StaticResource> sr = [
                SELECT Name, Id, Body
                        FROM StaticResource
                        WHERE Name = 'DatiBonifico'
                        LIMIT 1
        ];

        if (!sr.isEmpty()) {

            Blob tempBlob = sr[0].Body;
            efa.setBody(tempBlob);
            efa.setFileName('DatiBonifico.pdf');
        }

        return efa;
    }

    void addPdfToSend(List<Messaging.EmailFileAttachment> lefaLoc, PageReference pageRef, String name) {

        pageRef.getParameters().put('idOds', ods.Id);
        pageRef.setRedirect(true);
        Blob b1;

        if (!Test.isRunningTest()) {
            b1 = pageRef.getContent();
        }

        Messaging.EmailFileAttachment efa = new Messaging.EmailFileAttachment();
        efa.setFileName(name);

        if (!Test.isRunningTest()) {
            efa.setBody(b1);
        } else {
            efa.setBody(Blob.valueOf('xyz'));
        }

        lefaLoc.add(efa);
    }

    // Metodo che crea il pdf e restituisce l'Attachment da allegare alla mail
    public List<Messaging.EmailFileAttachment> addAttachmentDocOfferta() {

        List<Messaging.EmailFileAttachment> lefaLoc = new List<Messaging.EmailFileAttachment>();

        //24/09/2019:SLantini:Aggiunto per 25144 - ODS Terziario
        String modulo;

        // Verifico le CONDIZIONI DI PAGAMENTO
        condizPagamBonifico = false;
        if (ods.Z_Condizioni_di_Pagamento__c == Cost.ODS_CONDPAGAM_BONIFICO) {
            condizPagamBonifico = true;
        }

        // Allego i Documenti per Offerta e Accettazione

        //25/07/2017:ABorsani:aggiunta estrazione righe ODS
        idOds = ods.Id;
        Boolean printRigaFatt = true,
                printRigaNoFatt = true;

        for (Z_RigaOrdineServizio__c rods : listROS)
        //18/07/2017:ABorsani:aggiunto per stampare solo gli articoli di interesse
        {
            if (rods.Z_NoStampa__c) {

                if (!rods.Z_Articolo_non_fatturabile__c) {
                    printRigaFatt = false;
                } else {
                    printRigaNoFatt = false;
                }
            }
        }
        //

        System.debug('$$$ printRigaFatt ' + printRigaFatt +
                ' - printRigaNoFatt ' + printRigaNoFatt);

        //25/07/2017:ABorsani: aggiunto filtro sulla stampa in base agli articoli fatturaibil/non fatturabili
        if (printRigaFatt) {

            // OFFERTA
            PageReference pdf1;

            if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_ASSONSITEFG) {
                pdf1 = Page.odsUMOffAssOnSiteFG;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_SOSTFG) {
                pdf1 = Page.odsUMOffSostFG;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_VISMANPREV) {
                pdf1 = Page.odsUMOffVisManutPrev;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_ASSTECN) {
                pdf1 = Page.odsUMOffAssTecn;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_MESINFUNZ) {
                pdf1 = Page.odsUMOffMesInFunz;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_PERMUTA) {//MARINELLI
                pdf1 = Page.odsUMOffPermuta;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_RIPARAZ) {
                pdf1 = Page.odsUMOffRiparaz;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_INTVERTECN) {
                pdf1 = Page.odsUMOffIntervPerVerifTecn;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_EXC) {
                pdf1 = Page.odsUMOffExc;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_CONTRATTI) {
                pdf1 = Page.odsUMOffContratti;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_PTASSTEC || ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_PTMESSFUNZ) {
                pdf1 = new PageReference('/apex/odsPrimetechATMF');
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_ST_TERZ) {
            	
                if (ods.Z_Selezione_Articolo_Servizio__c == 'BT-3543LV' ||
                    ods.Z_Selezione_Articolo_Servizio__c == 'BT-3543SV' ||
                    ods.Z_Selezione_Articolo_Servizio__c == 'BT-3546V') {
                    	
                    pdf1 = Page.odsTerziarioOspedaliero;
                    moduloOfferta = 'Modulo Ospedaliero.pdf';
                    //24/09/2019:SLantini:Aggiunto per controllo modulo - 25144 - ODS Terziario
                    modulo=Cost.ModuloOspedaliero;
                    
                } else if (ods.Z_Selezione_Articolo_Servizio__c == 'BT-V/HRMSERV') {
                	
                    pdf1 = Page.odsTerziarioHotel;
                    moduloOfferta = 'Modulo Hotel.pdf';
                    //24/09/2019:SLantini:Aggiunto per controllo modulo - 25144 - ODS Terziario
                    modulo=Cost.ModuloHotel;
                    
                } else if (ods.Z_Selezione_Articolo_Servizio__c == 'BT-V/OSPSERV') {
                	
                    pdf1 = Page.odsTerziarioOspedaliero;
                    moduloOfferta = 'Modulo Ospedaliero.pdf';
                    //24/09/2019:SLantini:Aggiunto per controllo modulo - 25144 - ODS Terziario
                    modulo=Cost.ModuloOspedaliero;
                }
            }

            //24/09/2019:SLantini:Aggiunto if per allegare solo il pdf riguardante il modulo di interesse - 25144 - ODS Terziario
            if(String.isBlank(ods.Selezione_Modulo__c) || ods.Selezione_Modulo__c == modulo){
                addPdfToSend(lefaLoc, pdf1, moduloOfferta);
            }
            //addPdfToSend(lefaLoc, pdf1, moduloOfferta);
            //
            
        }

        // MODULO ACCETTAZIONE
        //25/07/2017:ABorsani: aggiunto filtro sulla stampa in base agli articoli fatturaibil/non fatturabili
        if (printRigaFatt) {

            PageReference pdf2;
            if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_ASSONSITEFG) {
                pdf2 = Page.odsUMAccettazAssOnSiteFG;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_SOSTFG) {
                pdf2 = Page.odsUMAccettazSostFG;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_VISMANPREV) {
                pdf2 = Page.odsUMAccettazVisManutPrev;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_ASSTECN) {
                pdf2 = Page.odsUMAccettazAssTecn;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_MESINFUNZ) {
                pdf2 = Page.odsUMAccettazMesInFunz;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_RIPARAZ) {
                pdf2 = Page.odsUMAccettazRiparaz;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_INTVERTECN) {
                pdf2 = Page.odsUMAccettazIntervPerVerifTecn;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_EXC) {
                // Nessun modulo per l'Accettazione
                //pdf2 = Page.odsUMAccettazExc;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_CONTRATTI) {
                pdf2 = Page.odsUMAccettazContratti;
            } else if (ods.Z_TipoServizio__c == Cost.ODS_TIPOSERV_ST_TERZ) {
            	
                if (ods.Z_Selezione_Articolo_Servizio__c == 'BT-3543LV' ||
                    ods.Z_Selezione_Articolo_Servizio__c == 'BT-3543SV' ||
                    ods.Z_Selezione_Articolo_Servizio__c == 'BT-3546V') {
                    	
                    pdf2 = Page.odsTerziarioHotel;
                    moduloAccettazione = 'Modulo Hotel.pdf';
                    modulo=Cost.ModuloHotel;
                    
                }                
            }

            //24/09/2019:SLantini:Aggiunto if per allegare solo il pdf riguardante il modulo di interesse - 25144 - ODS Terziario
            //if (ods.Z_TipoServizio__c != Cost.ODS_TIPOSERV_UM_EXC && !isPrimetech && pdf2 != null && ods.Selezione_Modulo__c == modulo) {
            if (ods.Z_TipoServizio__c != Cost.ODS_TIPOSERV_UM_EXC && !isPrimetech && pdf2 != null &&
            	(String.isBlank(ods.Selezione_Modulo__c) ||ods.Selezione_Modulo__c == modulo)) {
                addPdfToSend(lefaLoc, pdf2, moduloAccettazione);
            }
            //addPdfToSend(lefaLoc, pdf2, moduloAccettazione);
            //
        }

        PageReference pdf;

        // OFFERTA Contratto assistenza Primetech
        //25/07/2017:ABorsani: aggiunto filtro sulla stampa in base agli articoli fatturaibil/non fatturabili
        if (printRigaNoFatt && !isPrimetech) {

            if (ods.Z_Tipo_Contratto__c != null) {
                pdf = Page.odsContrAssistenza;
                addPdfToSend(lefaLoc, pdf, 'OffertaAssistenza.pdf');
            }
        } //if(printRigaNoFatt)

        // MODULO ACCETTAZIONE contratto assistenza Primetech
        //25/07/2017:ABorsani: aggiunto filtro sulla stampa in base agli articoli fatturaibil/non fatturabili
        if (printRigaNoFatt && !isPrimetech) {

            if (ods.Z_Tipo_Contratto__c != null) {

                pdf = Page.OdsAccettazioneContrAss;
                //if(ods.Z_TipoServizio__c != Cost.ODS_TIPOSERV_UM_EXC)
                addPdfToSend(lefaLoc, pdf, 'ModuloAccettazioneAssistenza.pdf');
            }
        } //if(printRigaNoFatt)

        System.debug('$$$ lefaLoc.size() ' + lefaLoc.size());

        return lefaLoc;
    }

    // Metodo che visualizza nella pagina della mail i files pdf che verranno inviati
    public PageReference addAttachmentMailOfferta() {

        List<Messaging.EmailFileAttachment> lefa = addAttachmentDocOfferta();

        /* if (!lefa.isEmpty()) {       //COMMENTO PER MIGRAZIONE A FILE -- GVitanza

            tblAttDocRender = true;

            for (Messaging.EmailFileAttachment efa : lefa) {
                Attachment temp = new Attachment(ParentId = ods.Id,
                        IsPrivate = false,
                        OwnerId = UserInfo.getUserId(),
                        Body = efa.body,
                        Name = efa.fileName);
                try {
                    insert temp;
                } catch (Exception e) {
                    SystemMessage.controllerError('invioDocOrdiniDiServizioController', e);
                }

                listDocAtt.add(new Attachment(Id = temp.Id, Name = temp.Name));

                ContentVersion newV = new ContentVersion();
                newV.FirstPublishLocationId = ods.Id;
                newV.Title = efa.fileName;
                newV.PathOnClient  = efa.fileName;
                newV.VersionData  = efa.body;
                insert newV;

                temp.Body = null;
                efa.body = null;
                efa.fileName = null;
            } //for(Messaging.EmailFileAttachment efa
        } */

        if (!lefa.isEmpty()) {

            tblAttDocRender = true;

            for (Messaging.EmailFileAttachment efa : lefa) {
                ContentVersion temp = new ContentVersion(FirstPublishLocationId = ods.Id,
                        OwnerId = UserInfo.getUserId(),
                        VersionData = efa.body,
                        Title = efa.fileName,
                        PathOnClient = efa.fileName
                );
                try {
                    insert temp;
                } catch (Exception e) {
                    SystemMessage.controllerError('invioDocOrdiniDiServizioController', e);
                }

                listDocFiles.add(new ContentVersion(Id = temp.Id, Title = temp.Title, PathOnClient = temp.PathOnClient));

                temp.VersionData = null;
                efa.body = null;
                efa.fileName = null;
            }
        }
        //ftrapani 20180725 per bonifico anticipato recupero risorsa statica con dati pagamento .. Z_Condizioni_di_Pagamento__c
/*        Boolean isBonificoFromCodiceFatturazione = verificaPagamentoCodiciFatturazione();     //COMMENTO PER MIGRAZIONE A FILE -- GVitanza
        if (ods.Z_Condizioni_di_Pagamento__c == Cost.ODS_CONDPAGAM_BONIFICO || isBonificoFromCodiceFatturazione) {
            Boolean isOk4DatiBonifico = verificaTipologiaEdEscludiStampa();
            System.debug('isOk4DatiBonifico -----> ' + isOk4DatiBonifico);
            if (isOk4DatiBonifico) {
                Attachment attDP = addAttachmentDatiPagamento();
                System.debug('BONIFICO');
                if (attDP != null) {
                    listDocAtt.add(attDP);
                    attDP.Body = null;
                }
            }
        } */
        Boolean isBonificoFromCodiceFatturazione = verificaPagamentoCodiciFatturazione();
        if (ods.Z_TipoServizio__c != Cost.ODS_TIPOSERV_UM_PERMUTA && (ods.Z_Condizioni_di_Pagamento__c == Cost.ODS_CONDPAGAM_BONIFICO || isBonificoFromCodiceFatturazione)) {
            Boolean isOk4DatiBonifico = verificaTipologiaEdEscludiStampa();
            System.debug('isOk4DatiBonifico -----> ' + isOk4DatiBonifico);
            if (isOk4DatiBonifico) {
                ContentVersion attDP = addAttachmentDatiPagamento();
                System.debug('BONIFICO');
                if (attDP != null) {
                    listDocFiles.add(attDP);
                    attDP.VersionData = null;
                }
            }
        }
        return null;
    }

    /* public PageReference addAttachment() {               //GESTIONE CON ATTACHMENTS COMMENTATA -- GVitanza

        Savepoint sp = Database.setSavepoint();
        try {
            for (Attachment newAtt : newAttachments) {
                if (newAtt.Name != null && newAtt.Body != null) {
                    // Gestisco due liste, una di attachment ed una di ID per problema Max View State (128k)
                    Attachment temp = new Attachment();
                    temp = newAtt.clone();
                    temp.ParentId = ods.Id;
                    temp.IsPrivate = false;
                    temp.OwnerId = UserInfo.getUserId();
                    allegati.add(temp);

                    // Inserisco l'allegato sotto l'Ods per tenerlo in memoria - problema Max View State (128k)
                    insert temp;

                    listCustAtt.add(new custAttach(new Attachment(Id = temp.Id, Name = newAtt.Name)));

                    // Aggiorno la lista ID per la SELECT prima dell'invio Email
                    allegatiID.add(temp.Id);

                    // Annullo Body per problema Max View State (128k)
                    temp.Body = null;

                    // Resetto il file per evitare problema allegati duplicati
                    newAtt.Body = null;
                    newAtt.Name = null;
                    tblAttRender = true;
                }
            }

        } catch (Exception e) {
            if (sp != null) {
                Database.rollback(sp);
            }
            SystemMessage.messageError('' + e);
        }

        return null;
    } */

    public PageReference addAttachment() {

        Savepoint sp = Database.setSavepoint();
        try {
            for (ContentVersion newAtt : newAttachments) {
                if (newAtt.Title != null && newAtt.VersionData != null) {
                    newAtt.PathOnClient = newAtt.Title;
                    // Gestisco due liste, una di attachment ed una di ID per problema Max View State (128k)
                    ContentVersion temp = new ContentVersion();
                    temp = newAtt.clone();
                    temp.FirstPublishLocationId = ods.Id;
                    temp.OwnerId = UserInfo.getUserId();
                    files.add(temp);

                    // Inserisco l'allegato sotto l'Ods per tenerlo in memoria - problema Max View State (128k)
                    insert temp;

                    listCustFiles.add(new custFiles(new ContentVersion(Id = temp.Id, Title = newAtt.Title)));

                    // Aggiorno la lista ID per la SELECT prima dell'invio Email
                    allegatiID.add(temp.Id);

                    // Annullo Body per problema Max View State (128k)
                    temp.VersionData = null;

                    // Resetto il file per evitare problema allegati duplicati
                    newAtt.VersionData = null;
                    newAtt.Title = null;
                    tblAttRender = true;
                }
            }

        } catch (Exception e) {
            if (sp != null) {
                Database.rollback(sp);
            }
            SystemMessage.messageError('' + e);
        }

        return null;
    }

    /* public PageReference removeAttachment() {        //COMMENTO PER MIGRAZIONE A FILE -- GVitanza

        try {
            List<Integer> listToDel = new List<Integer>();
            List<Attachment> listAttachToDel = new List<Attachment>();
            Integer i = 0;
            for (custAttach custAtt : listCustAtt) {
                if (custAtt.selected) {
                    if (!listToDel.isEmpty()) {
                        listToDel.add(0, i);
                    } else {
                        listToDel.add(i);
                    }

                    listAttachToDel.add(custAtt.att);
                }
                i++;
            }

            if (!listAttachToDel.isEmpty()) {
                delete listAttachToDel;

                // Rimuovo l'allegato dalla lista nella mail
                for (Integer pos : listToDel) {
                    listCustAtt.remove(pos);
                    allegati.remove(pos);
                    allegatiID.remove(pos);
                }
                tblAttRender = !listCustAtt.isEmpty();
            }

        } catch (Exception e) {
            SystemMessage.messageError('' + e);
        }
        return null;
    } */

    public PageReference removeAttachment() {

        try {
            List<Integer> listToDel = new List<Integer>();
            List<ContentVersion> listAttachToDel = new List<ContentVersion>();
            List<Id> cdId = new List<Id>();
            Integer i = 0;
            for (custFiles custF : listCustFiles) {
                if (custF.selected) {
                    if (!listToDel.isEmpty()) {
                        listToDel.add(0, i);
                    } else {
                        listToDel.add(i);
                    }

                    listAttachToDel.add(custF.file);
                }
                i++;
            }

            List<ContentVersion> conDocList = [SELECT ContentDocumentId FROM ContentVersion WHERE Id IN :listAttachToDel];
            Set<Id> conDocId = new Set<Id>();
            for(ContentVersion cv : conDocList){
                conDocId.add(cv.ContentDocumentId);
            }
            List<ContentDocument> contentDocuments = [SELECT Id FROM ContentDocument WHERE Id IN :conDocId];

            System.debug('conDocId -----> ' + conDocId);
            System.debug('contentDocuments -----> ' + contentDocuments);
            System.debug('listAttachToDel -----> ' + listAttachToDel);

            if (!listAttachToDel.isEmpty()) {
                delete contentDocuments;
                // Rimuovo l'allegato dalla lista nella mail
                for (Integer pos : listToDel) {
                    listCustFiles.remove(pos);
                    allegatiID.remove(pos);
                }
                tblAttRender = !listCustFiles.isEmpty();
            }

        } catch (Exception e) {
            System.debug('catch ----');
            SystemMessage.messageError('' + e);
        }
        return null;
    }

    /* public class custAttach {        //COMMENTO PER MIGRAZIONE A FILE -- GVitanza

        public Boolean selected { get; set; }
        public Attachment att { get; set; }

        public custAttach(Attachment att) {
            this.att = att;
            selected = false;
        }

    } */

    public class custFiles {

        public Boolean selected { get; set; }
        public ContentVersion file { get; set; }

        public custFiles(ContentVersion file) {
            this.file = file;
            selected = false;
        }

    }

}