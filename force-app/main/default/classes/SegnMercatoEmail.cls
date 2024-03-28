/**
*   Autore:         Andrea Borsani
*   Data creazione: 05/04/2016
*   Descrizione:    Utilizzato dalla pagina ominima per inviare le mail ed aggiungere
*                   gli allegati nell'elenco correlato
*
**/
public class SegnMercatoEmail {

    //-Liste-----------------------------------------------
    List<Id>                        listAttachId    {get; set;}
    public List<custAttach>         listCustAtt     {get; set;}
    List<Id>                        listNoteId      {get; set;}
    public List<custNote>           listCustNote    {get; set;}

    //28/06/2019:SLantini:aggiunto per ticket 00026770
    List<Id>                        listFileId      {get; set;}
    public List<custFile>           listCustFile    {get; set;}

    //-Oggetti---------------------------------------------
    public EmailMessage     email           {get; set;}
    public Z_Segnalazioni_Mercato__c    sm  {get; set;}

    //-Custom-Setting------------------------------
    public Email__c         emailCS     {get; set;}

    //-Stringhe------------------------------------
    public String           smID      {get; set;}

    //-Variabili-di-controllo----------------------
    public Boolean          isSuccess   {get; set;}

    //29/11/2011:ABorsani
    public Boolean          tblAttRender {get;set;}
    public Boolean          error        {get;set;}

    //19/07/2016:ABorsani:compilazione automatica email
    EmailTemplate           etSM, etMM;
    boolean                 usingET;
    
    public Boolean isHtmlEmail {get;set;}

    public SegnMercatoEmail(ApexPages.StandardController stdCtrl){

        try{

            usingET     = false;
            smID        = stdCtrl.getId();

            // INIZIALIZZAZIONI
            isSuccess       = false;
            tblAttRender    = false;
            error           = false;

            emailCS     = Email__c.getInstance();
            email       = new EmailMessage();

            listAttachId    = new List<Id>();
            listCustAtt     = new List<CustAttach>();
            listNoteId      = new List<Id>();
            listCustNote    = new List<custNote>();

            //28/06/2019:SLantini:aggiunto per ticket 00026770
            listFileId      = new List<Id>();
            listCustFile    = new List<custFile>();

            loadAttachments();

            //13/12/2016:ABorsani:aggiunto per CRM-597
            loadNotes();

            //28/06/2019:SLantini:aggiunto per ticket 00026770
            System.debug('Pre-LoadFiles');
            loadFiles();
            System.debug('Post-LoadFiles');
            newAttachments=new List<Attachment>();
            for(integer i=0;i<NUM_ATTACHMENTS_TO_ADD;i++)
                newAttachments.add(new Attachment());

            // IMPOSTAZIONI
            //19/07/2016:ABorsani:aggiunto campo Z_MM_Microsegnalazione__c
            sm              =   [SELECT Id, Z_MM_RagSoc__c, Z_MM_Microsegnalazione__c
                                 FROM Z_Segnalazioni_Mercato__c
                                 WHERE Id=:smID];

            //Verifica presenza email template
            List<String> listETName = new List<String>();
            String etSMDevName, etMMDevName;

            if(emailCS.EmailTemplMMInvio__c!=null){

                etMMDevName = emailCS.EmailTemplMMInvio__c.toLowercase();
                listETName.add(etMMDevName);
            }

            if(emailCS.EmailTemplSMInvio__c!=null){

                etSMDevName = emailCS.EmailTemplSMInvio__c.toLowercase();
                listETName.add(etSMDevName);
            }

            if(!listETName.isEmpty()){

                usingET = true;

                //Associazione template per segnalazione e microsegnalazione di mercato
              system.debug('listETName ' + listETName);
                for(EmailTemplate et: [select id, developerName
                                                 from EmailTemplate
                                                 where developerName in :listETName])
                    if(etMMDevName == et.developerName.toLowerCase())
                        etMM = et;
                    else
                        if(etSMDevName == et.developerName.toLowerCase())
                            etSM = et;
            }

        }catch(Exception e){

            SystemMessage.messageError(e);
            error = true;
        }
    }

    //19/07/2016:ABorsani:logica per precomilazione email
    public void postController(){

        Savepoint sp;
        try{

            if(sm!=null && usingET){

                EmailTemplate et;

                //Se il template specificato per MM non esiste, non viene applicata la logica
                if(sm.Z_MM_Microsegnalazione__c && emailCS.EmailTemplMMInvio__c!=null)
                        if(etMM==null){
                            systemMessage.messageWarning('Non è disponibile il modello di posta per la compilazione automatica delle microsegnalazioni');
                            return;
                        }else
                            et = etMM;

                //Se il template specificato per SM non esiste, non viene applicata la logica
                if(!sm.Z_MM_Microsegnalazione__c && emailCS.EmailTemplSMInvio__c!=null)
                    if(etSM==null){
                        systemMessage.messageWarning('Non è disponibile il modello di posta per la compilazione automatica delle segnalazioni di mercato');
                        return;
                    }else
                        et = etSM;

                if(et!=null){

                    Messaging.Singleemailmessage mail = new Messaging.Singleemailmessage();

                    //CREO CONTATTO BACKGROUND
                    Contact contact     = new Contact(
                                                    AccountId   = sm.Z_MM_RagSoc__c,
                                                    LastName    = 'FAKE-EMAIL',
                                                    Email       = 'test@email.org',
                                                    Z_Nominativo_Principale__c = false);

                    //29/03/2016:ABorsani:gestione deduplica
                    Database.DMLOptions dml = new Database.DMLOptions();
                    dml.DuplicateRuleHeader.allowSave   = true;
                    dml.optAllOrNone                    = true;
                    //

                    sp = Database.setSavepoint();
                    Database.insert(contact, dml);

                    // IMPOSTO PARAMETRI
                    mail.setTargetObjectId(contact.Id);
                    mail.setWhatId(sm.Id);
                    mail.setTemplateId(et.Id);

                    // INVIO
                    List<Messaging.Sendemailresult> results = Messaging.sendEmail(new Messaging.SingleEmailMessage[] {mail});

                    //ANNULLAMENTO OPERAZIONE
                    Database.rollback(sp);

                    //Precompilazione oggetto e corpo email
                    email.Subject   = mail.getSubject();
                    //email.TextBody    = mail.getPlainTextBody();
                    isHtmlEmail = false;
          if(String.isNotBlank(mail.getPlainTextBody())){
              email.TextBody  = mail.getPlainTextBody();
          } else if(mail.getHTMLBody()!=null){
               email.TextBody  = mail.getHTMLBody();
               isHtmlEmail = true;
          }
           
          
           
                }
            }
        }catch(Exception e){

            if(sp!=null)
                Database.rollback(sp);
            system.debug('$$$ exc '+e);
            systemMessage.messageError('Si è verificato un problema nella compilazione della mail. '+
                                        'Contattare l\'amministratore');
        }
    }

    void loadAttachments(){

        listCustAtt.clear();
        //13/12/2016:ABorsani:commentato per CRM-595
        //listAttachId.clear();
        List<Z_RichiestaRisarcimento__c> listRichRisarcimento = [select Id from Z_RichiestaRisarcimento__c WHERE Z_Segn__c = :smID];
        Set<Id> idSet = new Set<Id>();
        idSet.add(smID);
        for(Z_RichiestaRisarcimento__c ricRis : [select Id from Z_RichiestaRisarcimento__c WHERE Z_Segn__c = :smID]){
            idSet.add(ricRis.Id);

        }

        for(Attachment att: [SELECT Id, Name
                            FROM Attachment
                            WHERE parentId in :idSet]){
            listCustAtt.add(new custAttach(new Attachment(id=att.Id,name = att.Name)));

            //13/12/2016:ABorsani:commentato per CRM-595
            //listAttachId.add(att.Id);
        }

       
    }

    //13/12/2016:ABorsani:aggiunto per CRM-597
    public void loadNotes(){

        for(Note currNote: [select id, Title
                            from Note
                            where parentId = :smId and
                                    isPrivate = false])
            listCustNote.add(new CustNote(currNote));
    }

    //28/06/2019:SLantini:aggiunto per ticket 00026770
    public void loadFiles(){

        /*for(Note currFile: [SELECT 	ContentDocumentId, LinkedEntityId,ContentDocument.title
                            FROM 	ContentDocumentLink 
                            WHERE 	LinkedEntityId =: smId
                            AND 	LinkedEntity.Type='Z_Segnalazioni_Mercato__c'])
            listCustFile.add(new custFile(currFile));*/

        List<id> ContentDocumentids = new List<id>();

        for(contentDocumentLink CDLink : [SELECT 	ContentDocumentId
                                            FROM 	ContentDocumentLink 
                                            WHERE 	LinkedEntityId =: smId
                                            AND 	LinkedEntity.Type='Z_Segnalazioni_Mercato__c'])
        {
            ContentDocumentids.add(CDLink.ContentDocumentid);  
        }
        for ( ContentVersion cversion : [SELECT title, 
                                                FileType 
                                            FROM contentversion 
                                            WHERE ContentDocumentId IN :ContentDocumentids])
        {
            listCustFile.add(new custFile(cversion));
        }
        System.debug('SegnMercatoEmail::LoadFiles::listCustFile '+listCustFile);
    }

    public Pagereference sendEmail(){

        systemMessage.clearMessages();

        PageReference retPage;
        String msg = 'Specificare valore';

        boolean isMissing = false;

        if(String.isBlank(email.ToAddress)){

            email.ToAddress.addError(msg);
            isMissing = true;
        }

        if(String.isBlank(email.Subject)){

            email.Subject.addError(msg);
            isMissing = true;
        }

        if(String.isBlank(email.TextBody)){

            email.TextBody.addError(msg);
            isMissing = true;
        }

        //Campi obbligatori specificati, procedo all'invio della mail
        if(!isMissing){

            //DESTINATARI
            List<String> to     = new List<String>();

            if(String.isNotBlank(email.ToAddress))
                to.addAll(email.ToAddress.split(';'));

            if(!to.isEmpty()){

                //20/09/2011:ABorsani: creato blocco try-catch e gestione rollback
                Savepoint sp;
                try{

                    // CREO CONTATTO BACKGROUND
                    Contact contact     = new Contact(
                                                AccountId   = sm.Z_MM_RagSoc__c,
                                                LastName    = 'FAKE-EMAIL',
                                                Email       = to.get(0),
                                                Z_Nominativo_Principale__c = false);

                    //29/03/2016:ABorsani:gestione deduplica
                    Database.DMLOptions dml = new Database.DMLOptions();
                    dml.DuplicateRuleHeader.allowSave   = true;
                    dml.optAllOrNone                    = true;
                    //

                    sp = Database.setSavepoint();
                    Database.insert(contact, dml);

                    to.remove(0); // Rimuove indirizzo email Contatto generato poichè già impostato in automatico

                    // INIZIALIZZO EMAIL
                    Messaging.Singleemailmessage mail = new Messaging.Singleemailmessage();

                    List<OrgWideEmailAddress> listOWEA = [Select Id
                                                        From OrgWideEmailAddress
                                                        where address=:emailCS.senderEmailSM__c];
                    if(!listOWEA.isEmpty())
                        mail.setOrgWideEmailAddressId(listOWEA[0].Id);

                    // IMPOSTO PARAMETRI
                    mail.setToAddresses(to);
                    mail.setReplyTo(emailCS.senderEmailSM__c);
                    mail.setTargetObjectId(contact.Id);
                    mail.setWhatId(sm.Id);
                    mail.setSubject(email.Subject);

                    mail.setPlainTextBody((email.TextBody).stripHtmlTags());
                    mail.setHTMLBody(email.TextBody);

                    // AGGIUNGO ALLEGATI ALLA MAIL
                    List<Messaging.Emailfileattachment> attachs = new List<Messaging.Emailfileattachment>();

                    //13/12/2016:ABorsani:aggiunto per CRM-595
                    checkSelectedAttachNotes();

                    Messaging.Emailfileattachment tempEfa;

                    // Ottengo gli allegati precedentemente inseriti
                    if(!listAttachId.isEmpty()){

                        //13/12/2016:ABorsani:invio solo gli allegati selezionati per CRM-595
                        for (Attachment curr: [SELECT Body, Name, ContentType
                                                FROM Attachment
                                                WHERE Id IN :listAttachId]){

                            tempEfa = new Messaging.Emailfileattachment();
                            tempEfa.setBody(curr.Body);
                            tempEfa.setFileName(curr.Name);
                            tempEfa.setContentType(curr.ContentType);
                            attachs.add(tempEfa);

                            // Annullo Body per problema Max View State (128k)
                            curr.Body = null;
                        }

                        mail.setFileAttachments(attachs);
                    }

                    //13/12/2016:ABorsani:aggiunto per CRM-597
                    //Aggiungo le note
                    if(!listNoteId.isEmpty()){
                        for(Note cNote: [select Body, title
                                        from Note
                                        where id in :listNoteId]){

                            tempEfa = new Messaging.Emailfileattachment();
                            tempEfa.setBody(Blob.valueOf(String.isNotBlank(cNote.Body)?cNote.Body:cNote.title));
                            tempEfa.setFileName(cNote.title+'.txt');
                            attachs.add(tempEfa);

                            // Annullo Body per problema Max View State (128k)
                            cNote.Body = null;
                        }
                        mail.setFileAttachments(attachs);
                    }

                    //28/06/2019:SLantini:aggiunto per ticket 00026770
                    if(!listFileId.isEmpty()){
                        for(ContentVersion cFile: [SELECT   title, 
                                                            FileExtension,
                                                            versiondata 
                                                    FROM    contentversion 
                                                    WHERE   id in: listFileId]){

                            tempEfa = new Messaging.Emailfileattachment();

                            //blob file = cFile.versiondata;
                            tempEfa.setFileName(cFile.title+'.'+cFile.FileExtension);
                            tempEfa.setBody(cFile.versiondata);
                            attachs.add(tempEfa);

                            // Annullo Body per problema Max View State (128k)
                            cFile.versiondata = null;
                            system.debug('Debug ViewState cFile.versiondata '+cFile.versiondata);
                        }
                        mail.setFileAttachments(attachs);
                    }

                    // INVIO
                    List<Messaging.Sendemailresult> results = Messaging.sendEmail(new Messaging.SingleEmailMessage[] {mail});

                    // GESTIONE RESULT
                    isSuccess = results.get(0).isSuccess();
                    system.debug('$$$ contact.Id '+contact.Id);
                    //15/10/2013:ABorsani: il task generato dalla mail viene slegato dal contatto fittizio, affinché con la rimozione del contatto
                    //                      il task rimanga sul ticket
                    List<Task> listTask = [select id,whoId
                                            from Task
                                            where whoId=:contact.Id];
                    if(!listTask.isEmpty()){

                        for(Task tas: listTask)
                            tas.whoId = null;

                        update listTask;
                    }

                    // ELIMINO CONTATTO BACKGROUND
                    delete contact;

                    // REDIRECT
                    //retPage = Page.emailContent2;

                    SystemMessage.messageConfirm('Invio avvenuto con successo');

                }catch(Exception e){
                    Database.rollback(sp);
                    SystemMessage.messageError(e);
                }

            } //if

        }

        return retPage;

    }

    //13/12/2016:ABorsani:aggiunto per CRM-595: seleziona gli allegati da spedire
    void checkSelectedAttachNotes(){

        listAttachId.clear();
        listNoteId.clear();

        //28/06/2019:SLantini:aggiunto per ticket 00026770
        listFileId.clear();

        for(custAttach cAtt :listCustAtt)
            if(cAtt.sel)
                listAttachId.add(cAtt.att.Id);

        for(CustNote cNote: listCustNote)
            if(cNote.sel)
                listNoteId.add(cNote.noteObj.Id);

        //28/06/2019:SLantini:aggiunto per ticket 00026770
        for(CustFile cFile: listCustFile)
            if(cFile.sel)
                listFileId.add(cFile.file.Id);
    }

    public void addAttachment(){

        Savepoint sp = Database.setSavepoint();
        try{

            Id currUserId = UserInfo.getUserId();

            for (Attachment newAtt : newAttachments)
              if (newAtt.Name != null && newAtt.Body != null){

                    // Gestisco due liste, una di attachment e una di ID per problema Max View State (128k)
                    Attachment temp     = new Attachment();
                    temp                = newAtt.clone();
                    temp.ParentId       = sm.Id;
                    temp.IsPrivate      = true;
                    temp.OwnerId        = currUserId;

                    // Inserisco l'allegato per tenerlo in memoria - problema Max View State (128k)
                    insert temp;

                    listCustAtt.add(new custAttach(new Attachment(id=temp.Id,name = newAtt.Name)));

                    // Aggiorno la lista ID per la SELECT prima dell'invio Email
                    //13/12/2016:ABorsani:commentato per CRM-595
                    //listAttachId.add(temp.ID);

                    // Annullo Body per problema Max View State (128k)
                    temp.Body = null;

                    // Resetto il file per evitare problema allegati duplicati
                    newAtt.Body = null;
                    newAtt.Name = null;
                    tblAttRender = true;
                }

        }catch(Exception e){
            if(sp!=null)
                Database.rollback(sp);
            SystemMessage.messageError(e);
        }

    }

    public void removeAttachment(){

        try{

            List<Integer> listToDel = new List<Integer>();
            List<Attachment> listAttachToDel = new List<Attachment>();
            Integer i = 0;

            for(custAttach custAtt: listCustAtt){
                if(custAtt.sel){

                    if(!listToDel.isEmpty())
                        listToDel.add(0,i);
                    else
                        listToDel.add(i);

                    listAttachToDel.add(custAtt.att);
                } //if(custAtt.selected)

                i++;
            } //for(custAttach

            if(!listAttachToDel.isEmpty()){
                delete listAttachToDel;

                for(Integer pos: listToDel){
                    listCustAtt.remove(pos);

                    //13/12/2016:ABorsani:commentato per CRM-595
                    //listAttachId.remove(pos);
                }

                tblAttRender = !listCustAtt.isEmpty();

            } //if

            loadAttachments();

        }catch(Exception e){
                SystemMessage.messageError(e);
        }

    }

    // list of new attachments to add
    public List<Attachment> newAttachments {get; set;}

    // the number of new attachments to add to the list when the user clicks 'Add More'
    public static final Integer NUM_ATTACHMENTS_TO_ADD=5;

    public class custAttach{

        public boolean sel      {get;set;}
        public Attachment att   {get;set;}

        public custAttach(Attachment att){
            this.att = att;
            sel      = false;
        }

    }

    public class custNote{

        public boolean  sel     {get; set;}
        public Note     noteObj {get; set;}

        public custNote(Note noteObj){

            this.noteObj    = noteObj;
            sel             = false;
        }
    }

    //28/06/2019:SLantini:aggiunto per ticket 00026770
    public class custFile{

        public boolean             sel     {get; set;}
        public ContentVersion     file    {get; set;}

        public custFile(ContentVersion file){

            this.file    = file;
            sel          = false;
        }
    }

}