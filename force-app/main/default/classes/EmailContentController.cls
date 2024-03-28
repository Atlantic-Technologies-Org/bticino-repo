/**
*
*   Autore:         Carmine Barbuto
*   Data:           08/11/2010
*   Descrizione:    Classe per la gestione dell'invio Email personalizzato.
*                   Vengono selezionati in automatico Template e Destinatari.
*                   L'utente può modificare le informazioni prepopolate.
*
*   Classi di test: Test_CallCenter_NoData
*
**/
public class EmailContentController {

    //-Liste-----------------------------------------------
    public List<Attachment>         allegati    {get; set;}
    public List<String>             allegatiID  {get; set;}
    public List<ParamEmailCC__c>    param       {get; set;}
    public List<custAttach>         listCustAtt {get; set;}
    public List<custFile>         listCustFile {get; set;}

    //-Oggetti---------------------------------------------
    public EmailMessage     email       {get; set;}
    public Attachment       file        {get; set;}
    public Case             tkt          {get; set;}

    //-Custom-Setting------------------------------
    public Email__c         ec          {get; set;}

    //-Stringhe------------------------------------
    public String           caseID      {get; set;}
    public String           faxEmail    {get; set;}
    public String           smsEmail    {get; set;}
    public String           emailType   {get; set;}
    public String           addedEmail  {get; set;}
    public String           removedEmail{get; set;}

    //-Variabili-di-controllo----------------------
    public Boolean          isSuccess   {get; set;}
    public Boolean          isEmail     {get; set;}
    public Boolean          isFax       {get; set;}
    public Boolean          isSms       {get; set;}
    public Boolean          isCliente   {get; set;}

    //27/03/2019:ABorsani: commentato per 23929 - Info procedura THR
    //public Boolean          isNominat   {get; set;}
    //

    //28/03/2017:ABorsani:aggiunta variabile per CRM-588: modifica priorità dei campi cellulare contact/account
    public Boolean          isNominatCC {get; set;}
    public Boolean          nomAddCC    {get; set;}

    public Boolean          isInstall   {get; set;}
    public Boolean          isGrossista {get; set;}
    public Boolean          isFinale    {get; set;}

    public  Boolean isFTC       {get; set;}

    public Boolean          cliAdd      {get; set;}
    public Boolean          nomAdd      {get; set;}
    public Boolean          installAdd  {get; set;}
    public Boolean          grossAdd    {get; set;}
    public Boolean          finAdd      {get; set;}
    public Boolean          ftcAdd      {get; set;}
    //Ramona 29/04/2011
    public Boolean          fin2Add     {get; set;}
    public Boolean          isFinale2   {get; set;}
    //Escudo
    public boolean          EmailCC     {get; set;}
    public boolean          EmailCCadd  {get; set;}
    //29/11/2011:ABorsani
    public Boolean          tblAttRender {get;set;}
    public Boolean          error        {get;set;}

    //07/09/2017:ABorsani: aggiunto per gestione pre-iam per tkt preventivazione
    public static boolean   iamContactCheck = false;
    //

    public static String paramCaseId    = 'caseId';
    public static String typeEmail      = 'Email';
    public static String typeSms        = 'Sms';
    public static String typeFax        = 'Fax';

    //Used to send email as a fake recipient
    public static String fakeContactLastName = 'FAKE-EMAIL';

    /**COSTRUTTORE**/
    public EmailContentController(){

        try{

            // INIZIALIZZAZIONI
            isSuccess       = false;
            isEmail         = true;
            isFax           = false;
            isSms           = false;
            cliAdd          = false;
            nomAdd          = false;
            nomAddCC        = false;
            finAdd          = false;
            ftcAdd          = false;
            tblAttRender    = false;
            error           = false;

            email       = new EmailMessage();
            file        = new Attachment();
            allegati    = new List<Attachment>();
            allegatiID  = new List<String>();
            listCustAtt = new List<CustAttach>();
            listCustFile = new List<CustFile>();
            ec          = Email__c.getInstance();

            Map<String, String> mapParams = ApexPages.currentPage().getParameters();

            caseID      = mapParams.get(paramCaseId);
            //contentID = mapParams.get('contentId');

            //Ramona 29/04/2011
            fin2Add     = false;
            EmailCCadd  = false;
            System.debug ('-----------> sono prima del tkt');
            // IMPOSTAZIONI
            //28/03/2017:ABorsani: rimosso campi Contact.Z_Cellulare__c, Z_Account_Telefono__c, Z_Cell_FTC__c, Z_Tel_Installatore__c, Z_Telefono_GG__c
            //                      e aggiunto campi Z_CellulareNominativo_CC__c, Z_Cell_Nominativo__c
            //                      per CRM-588: modifica priorità dei campi cellulare contact/account
            //27/03/2019:ABorsani: rimosso campo Z_Cell_Nominativo__c per 23929 - Info procedura THR
            tkt              =  [SELECT Id, CaseNumber, ContactId, Origin, Contact.Email,
                    AccountId, Z_Email_FTC__c,
                    Z_Account_Email__c, Z_Caso_Oggetto__c,
                    Z_Utente_Finale_Email__c, Z_Email_UteFin_2__c, Z_Account_Fax__c,
                    Z_Utente_Finale_Fax__c, Z_Utente_Finale_Telefono__c, Z_EmailCC__c,
                    Z_CellulareNominativo_CC__c//, Z_Cell_Nominativo__c
            FROM    Case
            WHERE   Id=:caseID];

            //
            //Telefono cliente          --> Z_Account_Telefono__c
            //Cellulare nominativo      --> Contact.Z_Cellulare__c
            //Telefono Installatore     --> Z_Tel_Installatore__c aggiungere
            //Telefono GG               --> Z_Telefono_GG__c aggiungere
            //Telefono Utente finale    --> Z_Utente_Finale_Telefono__c
            //

            email.ParentId  =   caseID;

            System.debug('------------> Userinfo.getProfileId '+ Email__c.getInstance());
            // IMPOSTO BCC DEFAULT
            if (ec.IDProfiloBO__c!=null && Userinfo.getProfileId().substring(0, 15) == ec.IDProfiloBO__c.substring(0,15)){

                User boUser = [SELECT Email
                FROM User
                WHERE Id = :UserInfo.getUserId()];
                email.BccAddress = boUser.Email + ';';
            }

            //param     =   [SELECT Nome_Template__c
            //              FROM ParamEmailCC__c
            //              WHERE Tipo_messaggio__c =:typeEmail AND
            //                      Oggetto_Ticket__c =:tkt.Z_Caso_Oggetto__c];
            //if (param != null && param.size() > 0)
            //template  =   [SELECT Id, Body, Subject FROM EmailTemplate WHERE developerName =:param.get(0).Nome_Template__c];
            // IMPOSTO TIPOLOGIA FIRMA
            //firma     =   [SELECT Body FROM EmailTemplate WHERE developerName =:ec.FirmaEmail__c];


            //if (template != null)
            //{
            //email.TextBody    = template.Body + firma.Body;
            //email.Subject     = template.Subject + ' [Ticket: ' + tkt.CaseNumber + ']';
            //}

            //29/11/2011:ABorsani: gestione allegati multipli
            newAttachments=new List<Attachment>();
            for(integer i=0;i<NUM_ATTACHMENTS_TO_ADD;i++)
                newAttachments.add(new Attachment());

            // IMPOSTO EMAIL PRESENTI
            /*
            //if (tkt.Z_Account_Emai__cl != null) isCliente = true;
            //else isCliente = false;
            //if (tkt.Contact.Email != null) isNominat = true;
            //else isNominat = false;
            //if (tkt.Z_Utente_Finale_Email__c != null) isFinale = true;
            //else isFinale = false;
            //if (tkt.Z_Email_FTC__c != null) isFTC = true;
            //else isFTC = false;
            */

            // INIZIALIZZO TIPOLOGIA EMAIL
            //07/11/2017:ABorsani:sostituita dal metodo PostController
            //                      CRM-824:Gestione pre-iam per tkt preventivazione
            //setEmailType(typeEmail, true);

        }catch(Exception e){

            SystemMessage.messageError(e);
            error = true;
        }
    }

    /**IMPOSTO I PARAMETRI IN BASE ALLA TIPOLOGIA DI INVIO**/
    //08/09/2017:ABorsani:aggiunto parametro per CRM-824:Gestione pre-iam per tkt preventivazione
    public void setEmailType(String msgType, boolean toReset){
        System.debug('###MIRKO SECONDO');
        resetFlags(toReset);
        System.debug('###MIRKO TERZO');
        componiEmail(msgType);
        configuraTipiInvio();
        System.debug('###MIRKO03');
    }

    void configuraTipiInvio(){

        if (isEmail)
            configuraTipoEmail();
        else if (isFax)
            configuraTipoFax();
        else if (isSms)
            configuraTipoSms();
    }

    void resetFlags(boolean toReset){

        if(toReset){
            // RESET EMAIL DESTINATARIO
            cliAdd = false;
            nomAdd = false;
            finAdd = false;
            ftcAdd = false;

            //Ramona 29/04/2011
            fin2Add = false;
            EmailCCadd = false;

            //28/03/2017:ABorsani:CRM-588: modifica priorità dei campi cellulare contact/account
            isNominatCC = false;
            nomAddCC    = false;
        }
    }

    void componiEmail(String msgType){

        //07/09/2017:ABorsani:sostituita con metodo per CRM-824 Gestione pre-iam per tkt preventivazione
        //EmailTemplate template = new EmailTemplate();
        //template.Body = '[Template non presente]';

        //
        //param       =   [SELECT Nome_Template__c
        //              FROM ParamEmailCC__c
        //              WHERE Tipo_messaggio__c =:et AND
        //                      Oggetto_Ticket__c =:tkt.Z_Caso_Oggetto__c];
        //if (!param.isEmpty())
        //    template    =   [SELECT id, Body, Subject
        //                  FROM EmailTemplate
        //                  WHERE developerName =:param.get(0).Nome_Template__c];
        System.debug('###MIRKO001::msgType::'+msgType);
        EmailTemplate template = loadTemplate(msgType);
        System.debug('###MIRKO001::template::'+template);
        //

        //07/11/2017:ABorsani:aggiunta simulazione invio mail per sostituzione campi merge
        //                      CRM-824 Gestione pre-iam per tkt preventivazione
        Messaging.Singleemailmessage semMail = sendFakeEmail(template);
        System.debug('###MIRKO001::semMail::'+semMail);
        //

        // IMPOSTO TIPOLOGIA FIRMA - NON NEL CASO SMS
        EmailTemplate firma = recuperaFirma(msgType);
        System.debug('###MIRKO001::firma::'+firma);

        setBodyAndSubject(template, firma, semMail);
        System.debug('###MIRKO002');
        //SLantini::19/11/2021::BICSWT-1231 Invio mail da azione custom usando un modello mail con allegati
        addTemplateAttachment(template);
    }

    //SLantini::19/11/2021::BICSWT-1231 Invio mail da azione custom usando un modello mail con allegati
    void addTemplateAttachment(EmailTemplate template){
        System.debug('SLantini proderror 0: '+template);
        Attachment[] attaches = [select Name,ContentType, Body From Attachment where parentId = :template.Id];
        System.debug('SLantini proderror 1: '+attaches);
        if(!attaches.isEmpty()){ 
            System.debug('SLantini proderror 2');
            // ciclo sugli allegati del template e gli aggiungo agli allegati sulla pagina, copiando da addAttachment
            for(Integer i = 0; i<attaches.size(); i++){
                if (attaches[i].Name != null && attaches[i].Body != null) {

                    // Gestisco due liste, una di attachment e una di ID per problema Max View State (128k)
                    Attachment temp = attaches[i].clone();
                    temp.ParentId = tkt.Id;
                    temp.IsPrivate = true;
                    temp.OwnerId = UserInfo.getUserId();
                    allegati.add(temp);
                    System.debug('SLantini proderror 3: '+temp);
                    // Inserisco l'allegato sotto il Case per tenerlo in memoria - problema Max View State (128k)


                    //MARINELLI 20200915 tolto insert dell'attachment inserito il file
                    //insert temp;
                    //documentTitle = documentTitle +'-00' + currentQuote[0].DocumentVersion__c;
                    ContentVersion conVer = new ContentVersion();
                    conVer.ContentLocation = 'S'; // S specify this document is in SF, use E for external files
                    conVer.PathOnClient = attaches[i].Name; // The files name, extension is very important here which will help the file in preview.
                    conVer.Title = attaches[i].Name; // Display name of the files
                    conVer.VersionData = attaches[i].Body;
                    System.debug('SLantini proderror 4: '+conVer);
                    insert conVer;

                    //Id conDoc = [SELECT Id,ContentDocumentId FROM ContentVersion WHERE Id =:conVer.Id].Id;


                    Id conDoc = [SELECT Id,ContentDocumentId FROM ContentVersion WHERE Id = :conVer.Id].ContentDocumentId;
                    ContentDocumentLink cDe = new ContentDocumentLink();
                    cDe.ContentDocumentId = conDoc;
                    cDe.LinkedEntityId = tkt.Id; // you can use objectId,GroupId etc
                    cDe.ShareType = 'I'; // Inferred permission, checkout description of ContentDocumentLink object for more details
                    cDe.Visibility = 'AllUsers';
                    System.debug('SLantini proderror 5: '+cDe);
                    insert cDe;


                    listCustAtt.add(new custAttach(new Attachment(id = temp.Id, name = attaches[i].Name)));
                    listCustFile.add(new custFile(new ContentDocumentLink(id = cDe.Id),attaches[i].Name));

                    // Aggiorno la lista ID per la SELECT prima dell'invio Email
                    allegatiID.add(temp.ID);
                    // Annullo Body per problema Max View State (128k)
                    temp.Body = null;
                    // Resetto il file per evitare problema allegati duplicati
                    attaches[i].Body = null;
                    attaches[i].Name = null;
                    tblAttRender = true;
                }
            }
        }
    }
    //

    // IMPOSTO TIPOLOGIA FIRMA - NON NEL CASO SMS
    EmailTemplate recuperaFirma(String msgType){

        EmailTemplate retVal;

        if(msgType != typeSms){

            String tipoFirma = '';

            if  (msgType == typeEmail)
                tipoFirma = (tkt.Origin == Cost.TktOrigin_Internet?
                        ec.FirmaInternet__c:
                        ec.FirmaEmail__c);
            else if (msgType == typeFax)
                tipoFirma = ec.FirmaFax__c;

            try{

                retVal   =   [SELECT Body,HtmlValue
                FROM EmailTemplate
                WHERE developerName =:tipoFirma];
            }catch (Exception ex){
                //Apexpages.addMessage('ATTENZIONE: Template firma ' + tipofirma + ' mancante.');
            }
        }

        return retVal;
    }

    //07/11/2017:ABorsani:aggiunto parametro "semMail" per CRM-824 Gestione pre-iam per tkt preventivazione
    void setBodyAndSubject(EmailTemplate template, EmailTemplate firma, Messaging.Singleemailmessage semMail){
        System.debug('##MIRKO::template.Id::'+template.Id);
        System.debug('##MIRKO::template.Body::'+template.Body);
        System.debug('##MIRKO::template.HtmlValue::'+template.HtmlValue);
        System.debug('##MIRKO::semMail::'+semMail);
        
        email.Subject = '[Ticket: ' + tkt.CaseNumber + '] ';
        
        //Se non esiste template resetto i campi
        if(template.Id == null){
            System.debug('##MIRKO::IF::');   
            email.TextBody  = template.Body;
            email.Subject += (template.Subject != null? template.Subject : '');
        }else{

            //07/11/2017:ABorsani:aggiunto blocco else per differenziare la composizione in caso di merge field
            //                      CRM-824 Gestione pre-iam per tkt preventivazione

            //Precompilazione oggetto e corpo email
            //MARINELLI CAMBIATO PER GESTIONE TEMPLATE LIGHTINING
            //email.TextBody    = semMail.getPlainTextBody();
            System.debug('##MIRKO::email.TextBody1::'+email.TextBody);
            email.TextBody = String.isNotBlank(semMail.getHtmlBody()) ? semMail.getHtmlBody() : semMail.getPlainTextBody();
            //AL MOMENTO I TEMPLATE EMAIL LIGHTINING CON Campi REFERENZIATI ALL'INTERNO NON FUNZIONA
            //APERTO CASO A SALESFORCE MARINELLI 20210119
            //email.TextBody = email.TextBody.stripHtmlTags();
            email.Subject   += semMail.getSubject();
            System.debug('##MIRKO::ELSE::');
            System.debug('##MIRKO::email.TextBody::'+email.TextBody);
        }

        email.TextBody = (String.isNotBlank(email.TextBody)? email.TextBody : '')+
                (firma != null? '\n\n' +firma.Body: '');
        System.debug('##MIRKO::email.TextBody::'+email.TextBody);
        email.Subject += (String.isNotBlank(email.Subject)? ' ':'');
    }

    void configuraTipoEmail(){

        // IMPOSTO EMAIL PRESENTI
        if (tkt.Z_Account_Email__c != null) isCliente = true;
        else isCliente = false;

        //25/02/2014:ABorsani: rimosso in quanto NON necessario solo per le mail
        //27/11/15 Ramona: scommentato per test mail contatto
        //27/03/2019:ABorsani: commentato campo Contact.Email per dismissione 23929 - Info procedura THR
        //if (tkt.Contact.Email != null) isNominat = true;
        //else isNominat = false;

        if (tkt.Z_Utente_Finale_Email__c != null) isFinale = true;
        else isFinale = false;

        if (tkt.Z_Email_FTC__c != null) isFTC = true;
        else isFTC = false;

        //Ramona 29/04/2011
        if (tkt.Z_Email_UteFin_2__c != null) isFinale2 = true;
        else isFinale2 = false;

        //Escudo 21/10/2016
        if (tkt.Z_EmailCC__c != null) EmailCC = true;
        else EmailCC = false;

        //
        //    //29/11/2011:ABorsani: rimossa valorizzazione campo destinatario
        //
        //    if (tkt.Z_Account_Email__c != null)              {email.ToAddress = tkt.Z_Account_Email__c + ';'; cliAdd = true;}
        //    else if (tkt.Contact.Email != null)              {email.ToAddress = tkt.Contact.Email + ';'; nomAdd = true;}
        //    else if (tkt.Z_Utente_Finale_Email__c != null)   {email.ToAddress = tkt.Z_Utente_Finale_Email__c + ';'; finAdd = true;}
        //    else if (tkt.Z_Email_FTC__c != null)             {email.ToAddress = tkt.Z_Email_FTC__c + ';'; ftcAdd = true;}
        //    //Ramona 29/04/2011
        //    else if (tkt.Z_Email_UteFin_2__c != null)        {email.ToAddress = tkt.Z_Email_UteFin_2__c + ';'; fin2Add = true;}
        //

        //29/11/2011:ABorsani: forzo il campo a vuoto
        //08/09/2017:ABorsani:si ignora in caso di selezione di un contatto
        if(!iamContactCheck)
            email.ToAddress = null;
    }

    void configuraTipoFax(){

        // IMPOSTO FAX PRESENTI
        if (tkt.Z_Account_Fax__c != null) isCliente = true;
        else isCliente = false;

        if (tkt.Z_Utente_Finale_Fax__c != null) isFinale = true;
        else isFinale = false;

        /*
        //29/11/2011:ABorsani: rimossa valorizzazione campo destinatario
        if (tkt.Z_Account_Fax__c != null){
            email.ToAddress = tkt.Z_Account_Fax__c.replace('/','').replace('-','')
                                                    .replace(' ','') + ec.DominioFax__c + ';';
            cliAdd = true;

        }else if(tkt.Z_Utente_Finale_Fax__c != null){
            email.ToAddress = tkt.Z_Utente_Finale_Fax__c.replace('/','').replace('-','')
                                                        .replace(' ','') + ec.DominioFax__c + ';';
            finAdd = true;

        }
        //19/04/2011:ABorsani: aggiunta condizione: se i numeri di fax non sono stati specificati,
        //scrivo il dominio per il fax
        else
            email.ToAddress = ec.DominioFax__c + ';';
        */

        //29/11/2011:ABorsani: valorizzazione dominio
        email.ToAddress = ec.DominioFax__c + ';';

    }

    void configuraTipoSms(){

        // IMPOSTO SMS PRESENTI

        //31/01/2013:ABorsani: sostituzione riferimenti
        //if (tkt.Contact.Z_Cellulare__c != null) isCliente = true;
        //else isCliente = false;

        //31/01/2013:ABorsani: nuovo elenco variabili
        //28/03/2017:ABorsani: nascondo campi vecchi -  CRM-588: modifica priorità dei campi cellulare contact/account
        isCliente   =   false;//(tkt.Z_Account_Telefono__c!=null);

        //27/03/2019:ABorsani:commentato per 23929 - Info procedura THR
        //isNominat   =   false;//(tkt.Contact.Z_Cellulare__c!=null);
        //

        isInstall   =   false;//(tkt.Z_Tel_Installatore__c!=null);
        isGrossista =   false;//(tkt.Z_Telefono_GG__c!=null);
        //

        isFinale = (tkt.Z_Utente_Finale_Telefono__c != null);

        //28/03/2017:ABorsani: mostro campo nuovi -  CRM-588: modifica priorità dei campi cellulare contact/account
        isNominatCC = (tkt.Z_CellulareNominativo_CC__c!=null);

        //27/03/2019:ABorsani:commentato per 23929 - Info procedura THR
        //isNominat = (tkt.Z_Cell_Nominativo__c!=null);
        //

        //28/03/2017:ABorsani: nascondo campi vecchi -  CRM-588: modifica priorità dei campi cellulare contact/account
        //if (tkt.Z_Cell_FTC__c != null) isFTC = true;
        //else isFTC = false;
        //

        //01/02/2013:Aborsani: rimossa valorizzazione default campo
        //29/11/2011:ABorsani: valorizzazione dominio
        //email.ToAddress = ec.DominioSms__c + ';';
        email.ToAddress = '';
    }

    EmailTemplate loadTemplate(String tipoMsg){

        EmailTemplate templ;

        //07/09/2017:ABorsani: aggiunto campo Z_NomeTemplateIAM__c per CRM-824:Gestione pre-iam per tkt preventivazione
        param       =   [SELECT Nome_Template__c, Z_NomeTemplateIAM__c
        FROM ParamEmailCC__c
        WHERE Tipo_messaggio__c =:tipoMsg AND
        Oggetto_Ticket__c =:tkt.Z_Caso_Oggetto__c];

        String templName = (!param.isEmpty()? param[0].Nome_Template__c : null);

        system.debug('$$$ templName before '+templName+' - iamContactCheck '+iamContactCheck+' - tipoMsg '+tipoMsg);
        system.debug('$$$ param '+param+' - tipoMsg '+tipoMsg+' - tkt.Z_Caso_Oggetto__c '+tkt.Z_Caso_Oggetto__c);

        //08/09/2017:ABorsani: aggiunto per CRM-824:Gestione pre-iam per tkt preventivazione
        //10/12/2020:ABorsani:sostituita per 00042329 - Problema caricamento testo mail corretto in "Invia messaggio" su tkt
        //if(iamContactCheck && !param.isEmpty() && String.isNotBlank(param[0].Z_NomeTemplateIAM__c)){
        if(tkt.ContactId!=null && !param.isEmpty() && String.isNotBlank(param[0].Z_NomeTemplateIAM__c)){
            //

            //Ricerca presenza portal user attiva per il contatto del caso
            for(Contact con:[select id,(Select Id, Z_Inattivo_x_decorrenza__c, Z_isEnabled__c
            From Portal_Users__r
            where Z_isEnabled__c= true and Z_Inattivo_x_decorrenza__c=false)
            from Contact
            where id =:tkt.ContactId]){

                //Scelta template IAM, in presenza di portal user attivi
                if(!con.Portal_Users__r.isEmpty())
                    templName = param[0].Z_NomeTemplateIAM__c.trim();

                break;
            }
        }
        //

        system.debug('$$$ templName after '+templName);

        if (String.isNotBlank(templName))
            templ    =   [SELECT id, Body, Subject,HtmlValue
            FROM EmailTemplate
            WHERE developerName =:templName];
        else
                templ = new EmailTemplate(Body = '[Template non presente]');

        return templ;
    }

    Messaging.Singleemailmessage sendFakeEmail(EmailTemplate emTempl){

        Savepoint sp = Database.setSavepoint();
        Messaging.Singleemailmessage mail;

        try{

            //resetFlags(true);

            //EmailTemplate emTempl = loadTemplate(typeEmail);

            if(emTempl.Id!=null){
                //Individuato template esistente

                mail = new Messaging.Singleemailmessage();

                Id contactIdFakeSend;

                Database.DMLOptions dml = preventDuplicate();

                //CREO CONTATTO BACKGROUND se non presente nel ticket
                system.debug('contatto: '+tkt.ContactId);
                //system.debug('email contatto: '+tkt.Contact.Email);
                system.debug('email cc tkt: '+tkt.Z_EmailCC__c);
                if(tkt.ContactId==null){

                    Contact con     = new Contact(AccountId   = tkt.AccountId,
                            LastName    = fakeContactLastName,
                            Email       = 'test@email.org',
                            Z_Nominativo_Principale__c = false);

                    Database.insert(con, dml);

                    contactIdFakeSend = con.Id;
                }else{

                    //Se il nominativo non possiede l'email non è possibile effettuare la simulazione d'invio:
                    //  si riutilizza la mail CC o se ne aggiunge una fittizia
                    if(String.isBlank(tkt.Contact.Email)){

                        //Il contatto è sprovvisto di email: si recupera dalla email CC o se ne imposta una fittizia
                        /*
                        CRM-1215 04/12/2019 latrap: eliminata logica di popolamento con email fittizia
                        START OLDCODE
                            Contact con = new Contact(  Id      = tkt.ContactId,
                                                        Email   = (String.isNotBlank(tkt.Z_EmailCC__c)?
                                                                    tkt.Z_EmailCC__c: Cost.EMAIL_DEFAULT)
                            );
                        END OLDCODE
                        */

                        Contact con = new Contact(  Id      = tkt.ContactId,
                                Email   = (String.isNotBlank(tkt.Z_EmailCC__c)?
                                        tkt.Z_EmailCC__c: Cost.EMAIL_DEFAULT)
                        );




                        system.debug('§§§ prima update: '+con);
                        Database.update(con, dml);
                        system.debug('§§§ dopo update: '+con);
                    }

                    contactIdFakeSend = tkt.ContactId;
                }
                //List<String> listToAddress    = new List<String>();
                //listToAddress.add('test@email.org');
                // IMPOSTO PARAMETRI
                mail.setTargetObjectId(contactIdFakeSend);
                //mail.setToAddresses(listToAddress);
                mail.setWhatId(tkt.Id);
                mail.setTemplateId(emTempl.Id);
                System.debug('###MIRKO sendEmailFake 1::contactIdFakeSend::'+contactIdFakeSend);

                //Invio mail fittizia annullato immediatamente per recuperare il testo con la sostituzione dei campi di merge
                Messaging.sendEmail(new Messaging.SingleEmailMessage[] {mail});
                System.debug('###MIRKO sendEmailFake 2');
                //ANNULLAMENTO OPERAZIONE
                Database.rollback(sp);

                //Precompilazione oggetto e corpo email
                //email.Subject = mail.getSubject();
                //email.TextBody    = mail.getPlainTextBody();

            } //if(et.Id!=null)

            //configuraTipiInvio();

        }catch(Exception e){

            if(sp!=null)
                Database.rollback(sp);

            error = true;
            mail = null;

            system.debug('$$$ exc '+e);

            systemMessage.messageError('Si è verificato un problema nella compilazione della mail. '+
                    'Contattare l\'amministratore');
        }

        return mail;
    }

    //06/11/2017:ABorsani:logica per precomilazione email
    //              CRM-824:Gestione pre-iam per tkt preventivazione
    public void postController(){

        try{
            System.debug('###MIRKO PRIMO');
            System.debug('###MIRKO PRIMO::typeEmail::'+typeEmail);
            if(!error){
                setEmailType(typeEmail, true);
            }


        }catch(Exception e){

            error = true;

            system.debug('$$$ exc '+e);
            systemMessage.messageError('Si è verificato un problema nella compilazione della mail. '+
                    'Contattare l\'amministratore');
        }
    }

    //29/03/2016:ABorsani:gestione deduplica
    Database.DMLOptions preventDuplicate(){

        Database.DMLOptions dml = new Database.DMLOptions();
        dml.DuplicateRuleHeader.allowSave   = true;
        dml.optAllOrNone                    = true;

        return dml;
    }

    /**IMPOSTO INVIO TRAMITE EMAIL**/
    public void templateEmail(){

        isEmail = true;
        isFax   = false;
        isSms   = false;
        setEmailType(typeEmail, true);
    }

    /**IMPOSTO INVIO TRAMITE FAX**/
    public void templateFax(){

        try{

            isEmail = false;
            isFax   = true;
            isSms   = false;
            setEmailType(typeFax, true);

            // Rimuovo eventuali allegati caricati
            //if(!allegati.isEmpty()){
            //    delete allegati;
            //    allegati.clear();
            //}
            //MARINELLI RICHIAMARE LA FUNZIONE nuova per rimuovere gli allegati che sono diventati file.
            //TOLTO PERCHE' PARE SI POSSANO INVIARE FILE VIA FAX
            //removeAllAttachment();
            /*
            List<Attachment> listAttachToDel = new List<Attachment>();
            for(custAttach custAtt: listCustAtt)
                listAttachToDel.add(custAtt.att);

            if(!listAttachToDel.isEmpty()){
                delete listAttachToDel;

                listCustAtt.clear();
                allegati.clear();
                allegatiID.clear();
                tblAttRender = false;
            }
            */


        }catch(Exception e){

            SystemMessage.messageError(e);
        }

    }

    /**IMPOSTO INVIO TRAMITE SMS**/
    public void templateSms(){

        try{

            isEmail = false;
            isFax   = false;
            isSms   = true;
            setEmailType(typeSms, true);

            // Rimuovo eventuali allegati caricati
            //delete allegati;
            //allegati.clear();
            //MARINELLI RICHIAMARE LA FUNZIONE nuova per rimuovere gli allegati che sono diventati file.
            removeAllAttachment();
            /*
            List<Attachment> listAttachToDel = new List<Attachment>();
            for(custAttach custAtt: listCustAtt)
                listAttachToDel.add(custAtt.att);

            if(!listAttachToDel.isEmpty()){
                delete listAttachToDel;
                listCustAtt.clear();
                allegati.clear();
                allegatiID.clear();
                tblAttRender = false;
            }
            */

        }catch(Exception e){SystemMessage.messageError(e);}

    }

    /**AGGIUNGO EMAIL**/
    public void addEmail(){

        // Normalizzazione numeri di telefono
        if (isFax || isSms)
            addedEmail = addedEmail.replace('/', '').replace('-','').replace(' ','');

        if (email.ToAddress == null)
            email.ToAddress = addedEmail + ';';
        else
                email.ToAddress = email.ToAddress + addedEmail + ';';

        system.debug('$$$ nomAdd '+nomAdd+' - nomAddCC '+nomAddCC+' - isContactSelectedEmail() '+isContactSelectedEmail());
        //07/09/2017:ABorsani:aggiunto per CRM-824:Gestione pre-iam per tkt preventivazione
        if(isContactSelectedEmail()){

            iamContactCheck = true;
            setEmailType(typeEmail, false);
        }else
                iamContactCheck = false;
        //
    }

    boolean isContactSelectedEmail(){

        return (nomAdd || EmailCCadd);
    }

    /**RIMUOVO EMAIL**/
    public void removeEmail(){
        System.debug('###MIRKO::removedEmail1::'+removedEmail);
        // Normalizzazione numeri di telefono
        if (isFax || isSms){
            removedEmail = removedEmail.replace('/', '').replace('-','').replace(' ','');
        }

        //System.debug('###MIRKO::removedEmail::'+removedEmail);

        if(String.isNotBlank(email.ToAddress)){
            System.debug('###MIRKO::removedEmail2::'+removedEmail);
            System.debug('###MIRKO::email.ToAddress1::'+email.ToAddress);
            email.ToAddress = email.ToAddress.replace(removedEmail+';','');
            System.debug('###MIRKO::email.ToAddress2::'+email.ToAddress);
        }


        //07/09/2017:ABorsani:aggiunto per CRM-824:Gestione pre-iam per tkt preventivazione
        iamContactCheck = false;

        if(isEmail && !isContactSelectedEmail()){
            setEmailType(typeEmail, false);
        }
        //
    }

    /**INVIO LA MAIL**/
    public Pagereference sendEmail(){

        // DESTINATARI
        List<String> to     = new List<String>();
        List<String> cc     = new List<String>();
        List<String> bcc    = new List<String>();
        if (email.ToAddress != null){to.addAll(email.ToAddress.split(';'));}
        if (email.CcAddress != null){cc.addAll(email.CcAddress.split(';'));}
        if (email.BccAddress != null){bcc.addAll(email.BccAddress.split(';'));}

        if(!to.isEmpty()){

            //20/09/2011:ABorsani: creato blocco try-catch e gestione rollback
            Savepoint sp = Database.setSavepoint();

            try{

                // CREO CONTATTO BACKGROUND
                Contact con     = new Contact(AccountId     = tkt.AccountId,
                        LastName    = fakeContactLastName,
                        Email       = to.get(0),
                        Z_Nominativo_Principale__c = false);

                Database.DMLOptions dml = preventDuplicate();
                WFCAFGUtilities.stop = true;
                try{

                    Database.insert(con, dml);

                }catch(Exception exc){
                    SystemMessage.messageError(exc);
                    return null;
                }

                to.remove(0); // Rimuove indirizzo email Contatto generato poichè già impostato in automatico

                // INIZIALIZZO EMAIL
                Messaging.Singleemailmessage mail = new Messaging.SingleEmailMessage();

                // IMPOSTO PARAMETRI
                mail.setToAddresses(to);
                mail.setCcAddresses(cc);
                mail.setBccAddresses(bcc);
                mail.setReplyTo(ec.EmailMittente__c);
                mail.setOrgWideEmailAddressId(ec.IDMittenteBIC__c);
                mail.setTargetObjectId(con.Id);
                mail.setWhatId(tkt.Id);
                mail.setSubject(email.Subject);
                mail.setPlainTextBody(email.TextBody);

                // AGGIUNGO ALLEGATI ALLA MAIL
                List<Messaging.EmailFileAttachment> attachs = new List<Messaging.EmailFileAttachment>();


                List<ContentDocumentLink> contDocLink2Send = new List<ContentDocumentLink>();
                List<ContentDocumentLink> contDocLink4DocId = new List<ContentDocumentLink>();
                Set<Id> setConDocId = new Set<Id>();
                List<ContentVersion> contVersion2Send = new List<ContentVersion>();
                Set<Id> setContDocLinkId = new Set<Id>();
                for(custFile custAtt: listCustFile){
                    if(!custAtt.selected){
                        contDocLink2Send.add(custAtt.att);
                    }
                }
                for(ContentDocumentLink myCDL : contDocLink2Send){
                    setContDocLinkId.add(myCDL.Id);
                }
                if(!setContDocLinkId.isEmpty()){
                    contDocLink4DocId = [SELECT Id,ContentDocumentId FROM ContentDocumentLink WHERE Id IN: setContDocLinkId];
                }
                for(ContentDocumentLink myCDL :contDocLink4DocId){
                    setConDocId.add(myCDL.ContentDocumentId);
                }
                //contDocLink4DocId
                if(!setConDocId.isEmpty()){
                    contVersion2Send = [SELECT Id,Title,VersionData FROM ContentVersion WHERE ContentDocumentId IN: setConDocId];
                }


                for(ContentVersion myContVersion :contVersion2Send){
                    Messaging.EmailFileAttachment fileAttach = new Messaging.EmailFileAttachment();
                    //Blob blobText = Blob.valueOf(myContVersion.VersionData);
                    fileAttach.setFileName(myContVersion.Title);
                    fileAttach.setBody(myContVersion.VersionData);
                    attachs.add(fileAttach);
                }


                // Ottengo gli allegati precedentemente inseriti
                //allegati = [SELECT Body, Name, ContentType FROM Attachment WHERE Id IN :allegatiID];

                //MARINELLI TOLTA GESTIONE Attachment e messa gestione FILE
                /*
                for (Attachment curr: [SELECT Body, Name, ContentType
                                        FROM Attachment
                                        WHERE Id IN :allegatiID]){//allegati)
                    Messaging.Emailfileattachment temp = new Messaging.Emailfileattachment();
                    temp.setBody(curr.Body);
                    temp.setFileName(curr.Name);
                    temp.setContentType(curr.ContentType);
                    attachs.add(temp);
                    // Annullo Body per problema Max View State (128k)
                    curr.Body = null;
                }
                */



                mail.setFileAttachments(attachs);

                // INVIO
                List<Messaging.Sendemailresult> results;
                try{
                    results = Messaging.sendEmail(new Messaging.SingleEmailMessage[] {mail});
                }catch(Exception e){
                    SystemMessage.messageError(e);

                    //20/09/2011:ABorsani: aggiunta istruzione di rollback per ripristinare lo stato del db
                    Database.rollback(sp);
                    return null;
                }

                // GESTIONE RESULT
                isSuccess = results.get(0).isSuccess();
                system.debug('$$$ contact.Id '+contact.Id);
                //15/10/2013:ABorsani: il task generato dalla mail viene slegato dal contatto fittizio, affinché con la rimozione del contatto
                //                      il task rimanga sul ticket
                List<Task> listTask = [select id,whoId
                from Task
                where whoId=:con.Id];
                if(!listTask.isEmpty()){

                    for(Task tas: listTask)
                        tas.whoId = null;

                    update listTask;
                }

                // ELIMINO CONTATTO BACKGROUND
                delete con;

                // ELIMINO SEMPRE GLI ALLEGATI
                // Verranno salvati insieme alla mail se l'invio va a buon fine
                //MARINELLI UTILIZZATA removeAllAttachment
                //delete allegati;
                removeAllAttachment();

                // REDIRECT
                return Page.emailContent2;

            }catch(Exception e){

                Database.rollback(sp);
                SystemMessage.messageError(e);
                return null;
            }

        } //if(!to.isEmpty())
        else{

            SystemMessage.messageWarning('Specificare un indirizzo email valido');
            return null;
        }

    }

    /**AGGIUNGO UN ALLEGATO**/
    public Pagereference addAttachment(){

        Savepoint sp = Database.setSavepoint();
        try {

            for (Attachment newAtt : newAttachments){
                if (newAtt.Name != null && newAtt.Body != null) {

                    // Gestisco due liste, una di attachment e una di ID per problema Max View State (128k)
                    Attachment temp = newAtt.clone();
                    temp.ParentId = tkt.Id;
                    temp.IsPrivate = true;
                    temp.OwnerId = UserInfo.getUserId();
                    allegati.add(temp);
                    // Inserisco l'allegato sotto il Case per tenerlo in memoria - problema Max View State (128k)


                    //MARINELLI 20200915 tolto insert dell'attachment inserito il file
                    //insert temp;
                    //documentTitle = documentTitle +'-00' + currentQuote[0].DocumentVersion__c;
                    ContentVersion conVer = new ContentVersion();
                    conVer.ContentLocation = 'S'; // S specify this document is in SF, use E for external files
                    conVer.PathOnClient = newAtt.Name; // The files name, extension is very important here which will help the file in preview.
                    conVer.Title = newAtt.Name; // Display name of the files
                    conVer.VersionData = newAtt.Body;
                    insert conVer;

                    //Id conDoc = [SELECT Id,ContentDocumentId FROM ContentVersion WHERE Id =:conVer.Id].Id;


                    Id conDoc = [SELECT Id,ContentDocumentId FROM ContentVersion WHERE Id = :conVer.Id].ContentDocumentId;
                    ContentDocumentLink cDe = new ContentDocumentLink();
                    cDe.ContentDocumentId = conDoc;
                    cDe.LinkedEntityId = tkt.Id; // you can use objectId,GroupId etc
                    cDe.ShareType = 'I'; // Inferred permission, checkout description of ContentDocumentLink object for more details
                    cDe.Visibility = 'AllUsers';
                    insert cDe;


                    listCustAtt.add(new custAttach(new Attachment(id = temp.Id, name = newAtt.Name)));
                    listCustFile.add(new custFile(new ContentDocumentLink(id = cDe.Id),newAtt.Name));

                    // Aggiorno la lista ID per la SELECT prima dell'invio Email
                    allegatiID.add(temp.ID);
                    // Annullo Body per problema Max View State (128k)
                    temp.Body = null;
                    // Resetto il file per evitare problema allegati duplicati
                    newAtt.Body = null;
                    newAtt.Name = null;
                    tblAttRender = true;
                }
            }//FINE DEL FOR

            /**
            List<Attachment> tmpListAtt = new List<Attachment>();

            for (Attachment newAtt : newAttachments)
            {
                if (file.Name != null && file.Body != null){
                    newAtt.ParentId       = tkt.Id;
                    newAtt.IsPrivate      = true;
                    newAtt.OwnerId        = UserInfo.getUserId();
                    tmpListAtt.add(newAtt);
                }

            } //for (Attachment newAtt : newAttachments)

            if(!tmpListAtt.isEmpty())
                insert newAttachments;

            for (Attachment newAtt : tmpListAtt){

                    // Aggiorno la lista ID per la SELECT prima dell'invio Email
                    allegatiID.add(newAtt.ID);
                    // Annullo Body per problema Max View State (128k) e Resetto il file per evitare problema allegati duplicati
                    newAtt.Body = null;
                    newAtt.Name = null;

            }
            **/
        }catch(Exception e){
            if(sp!=null)
                Database.rollback(sp);
            SystemMessage.messageError(e);
        }

        return null;
    }

    /**RIMUOVO UN ALLEGATO**/
    /*
    public Pagereference removeAttachment()
    {
        String fileId = ApexPages.currentPage().getParameters().get('fileId');
        Integer i = 0;
        for (Attachment curr:allegati)
        {
            if (curr.Name == fileId) break;
            else i ++;
        }
        // Cancello il file inserito sul Case
        delete allegati.get(i);
        // Rimuovo l'allegato dalla lista
        allegati.remove(i);

        return null;
    }
    */
    public void removeAllAttachment(){
        try{
            List<Integer> listToDel = new List<Integer>();
            List<ContentDocumentLink> listAttachToDel = new List<ContentDocumentLink>();
            Integer i = 0;

            for(custFile custAtt: listCustFile){
                if(!listToDel.isEmpty()){listToDel.add(0,i);}
                else{listToDel.add(i);}
                listAttachToDel.add(custAtt.att);
                i++;
            }
            Set<String> setContentDocumentId = new Set<String>();
            Set<String> setContentDocumentLinkId = new Set<String>();
            List<ContentDocument> listContentDocument = new List<ContentDocument>();
            List<ContentDocumentLink> listContentDocumentLink = new List<ContentDocumentLink>();

            for(ContentDocumentLink myCDL : listAttachToDel){
                setContentDocumentLinkId.add(myCDL.Id);
            }
            if(!setContentDocumentLinkId.isEmpty()){
                listContentDocumentLink = [SELECT Id,ContentDocumentId FROM ContentDocumentLink WHERE Id IN: setContentDocumentLinkId];
            }
            for(ContentDocumentLink myCDL : listContentDocumentLink){
                setContentDocumentId.add(myCDL.ContentDocumentId);
            }

            if(!setContentDocumentId.isEmpty()){
                listContentDocument = [SELECT Id FROM ContentDocument WHERE Id IN: setContentDocumentId];
            }
            if(!listContentDocument.isEmpty()){
                delete listContentDocument;
            }

            listCustFile.clear();
            listCustAtt.clear();
            allegati.clear();
            allegatiID.clear();
            tblAttRender = false;
        }
        catch(Exception e){
            SystemMessage.messageError(e);
        }
    }
    public void removeAttachment(){
        try{

            List<Integer> listToDel = new List<Integer>();
            List<ContentDocumentLink> listAttachToDel = new List<ContentDocumentLink>();
            Integer i = 0;

            for(custFile custAtt: listCustFile){
                if(custAtt.selected){

                    if(!listToDel.isEmpty())
                        listToDel.add(0,i);
                    else
                            listToDel.add(i);

                    listAttachToDel.add(custAtt.att);
                } //if(custAtt.selected)

                i++;
            } //for(custAttach custAtt: listCustAttach)

            Set<String> setContentDocumentId = new Set<String>();
            Set<String> setContentDocumentLinkId = new Set<String>();


            List<ContentDocument> listContentDocument = new List<ContentDocument>();
            List<ContentDocumentLink> listContentDocumentLink = new List<ContentDocumentLink>();

            for(ContentDocumentLink myCDL : listAttachToDel){
                //setContentDocumentId.add(myCDL.ContentDocumentId);
                setContentDocumentLinkId.add(myCDL.Id);
            }
            if(!setContentDocumentLinkId.isEmpty()){
                listContentDocumentLink = [SELECT Id,ContentDocumentId FROM ContentDocumentLink WHERE Id IN: setContentDocumentLinkId];
            }
            for(ContentDocumentLink myCDL : listContentDocumentLink){
                setContentDocumentId.add(myCDL.ContentDocumentId);
            }

            if(!setContentDocumentId.isEmpty()){
                listContentDocument = [SELECT Id FROM ContentDocument WHERE Id IN: setContentDocumentId];
            }
            if(!listContentDocument.isEmpty()){
                delete listContentDocument;
            }

            if(!listAttachToDel.isEmpty()){
                delete listAttachToDel;
                for(Integer pos: listToDel){
                    listCustFile.remove(pos);
                    // Rimuovo l'allegato dalla lista
                    allegati.remove(pos);
                    allegatiID.remove(pos);
                }

                tblAttRender = !listCustFile.isEmpty();

            } //if(!setAttachToDel.isEmpty())

        }catch(Exception e){
            SystemMessage.messageError(e);
        }
    }
    /*
    public void removeAttachmentOLD(){

        try{

            List<Integer> listToDel = new List<Integer>();
            List<Attachment> listAttachToDel = new List<Attachment>();
            Integer i = 0;

            for(custAttach custAtt: listCustAtt){
                if(custAtt.selected){

                    if(!listToDel.isEmpty())
                        listToDel.add(0,i);
                    else
                        listToDel.add(i);

                    listAttachToDel.add(custAtt.att);
                } //if(custAtt.selected)

                i++;
            } //for(custAttach custAtt: listCustAttach)

            if(!listAttachToDel.isEmpty()){
                delete listAttachToDel;

                for(Integer pos: listToDel){
                    listCustAtt.remove(pos);
                    // Rimuovo l'allegato dalla lista
                    allegati.remove(pos);
                    allegatiID.remove(pos);
                }

                tblAttRender = !listCustAtt.isEmpty();

            } //if(!setAttachToDel.isEmpty())

        }catch(Exception e){
            SystemMessage.messageError(e);
        }

    }
    */

    /**RITORNO ALLA PAGINA DEL CASO**/
    public Pagereference backToCase(){

        return new Pagereference('/' + caseID);
    }

    public Pagereference cancel(){

        // Elimino gli eventuali allegati prima di uscire
        //delete allegati;
        removeAllAttachment();
        return new Pagereference('/' + caseID);
    }

    // list of new attachments to add
    public List<Attachment> newAttachments {get; set;}

    // the number of new attachments to add to the list when the user clicks 'Add More'
    public static final Integer NUM_ATTACHMENTS_TO_ADD=5;

    public class custAttach{

        public boolean selected     {get;set;}
        public Attachment att   {get;set;}

        public custAttach(Attachment att){
            this.att = att;
            selected = false;
        }

    }
    public class custFile{

        public boolean selected     {get;set;}
        public ContentDocumentLink att   {get;set;}
        public String name {get;set;}

        public custFile(ContentDocumentLink att,String name){
            this.att = att;
            selected = false;
            this.name = name;
        }

    }

}