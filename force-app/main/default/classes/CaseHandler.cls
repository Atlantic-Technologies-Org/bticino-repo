/**
*   Author:         Ettore Scudo
*   Company:        Atlantic Technologies S.P.A. - www.atlantic-technologies.com
*   Creation Date:  13/12/2017
*   Description:    Trigger Handler for trigger Caso
*   TestClass: Test_ContentVersion / TestCaseHandler
**/
public class CaseHandler {

    public static boolean AU1Run = true;
    private Boolean m_isExecuting = false;
    private Integer m_size=0;

    public CaseHandler(boolean isExecuting,Integer size){
        m_isExecuting = isExecuting;
        m_size=size;
    }
    public void onAfterInsert(List<Case> triggerNew,Map<Id, Case> triggerOldMap){
        system.debug('CaseHandler::onAfterInsert::triggerNew: '+triggerNew);
        startManualAssignmentRule(triggerNew,triggerOldMap);
    }

    public void manageProductHieranchy(List<Case> newCases, Map<Id, Case> triggerOldMap){
        Set<Id> setProdId = new Set<Id>();
        List<Product2> listProd = new List<Product2>();
        List<Case> listCase2Populate = new List<Case>();

        for(Case myCase : newCases){
            /** Caso update record **/
            if(triggerOldMap != null) {
                if (myCase.MacroFamiglia__c != triggerOldMap.get(myCase.Id).MacroFamiglia__c && String.isNotBlank(myCase.Articolo__c) && myCase.Articolo__c == triggerOldMap.get(myCase.Id).Articolo__c) {
                    myCase.addError('Prima di cambiare la Macrofamiglia, togliere l\'articolo');
                }
                if (myCase.Squadra__c != triggerOldMap.get(myCase.Id).Squadra__c && String.isNotBlank(myCase.Articolo__c) && myCase.Articolo__c == triggerOldMap.get(myCase.Id).Articolo__c) {
                    myCase.addError('Prima di cambiare la Squadra, togliere l\'articolo');
                }
                if (myCase.Gruppo__c != triggerOldMap.get(myCase.Id).Gruppo__c && String.isNotBlank(myCase.Articolo__c) && myCase.Articolo__c == triggerOldMap.get(myCase.Id).Articolo__c) {
                    myCase.addError('Prima di cambiare la Gruppo, togliere l\'articolo');
                }
                if (myCase.Macrofamiglia__c != triggerOldMap.get(myCase.Id).Macrofamiglia__c && String.isBlank(myCase.Articolo__c)) {
                    myCase.Squadra__c = null;
                    myCase.Gruppo__c = null;
                    myCase.Sottogruppo__c = null;
                }
                if (myCase.Squadra__c != triggerOldMap.get(myCase.Id).Squadra__c && String.isBlank(myCase.Articolo__c)) {
                    myCase.Gruppo__c = null;
                    myCase.Sottogruppo__c = null;
                }
                if (myCase.Gruppo__c != triggerOldMap.get(myCase.Id).Gruppo__c && String.isBlank(myCase.Articolo__c)) {
                    myCase.Sottogruppo__c = null;
                }
                if (myCase.Sottogruppo__c != triggerOldMap.get(myCase.Id).Sottogruppo__c && String.isBlank(myCase.Articolo__c)) {
                    myCase.Articolo__c = null;
                }
                if (myCase.Articolo__c != triggerOldMap.get(myCase.Id).Articolo__c && String.isNotBlank(myCase.Articolo__c)) {
                    setProdId.add(myCase.Articolo__c);
                    listCase2Populate.add(myCase);
                }
                if (myCase.Articolo__c != triggerOldMap.get(myCase.Id).Articolo__c && String.isBlank(myCase.Articolo__c)) {
                    myCase.Macrofamiglia__c = null;
                    myCase.Squadra__c = null;
                    myCase.Gruppo__c = null;
                    myCase.Sottogruppo__c = null;
                }
            }
            /** Caso insert record **/
            else{
                if (String.isNotBlank(myCase.Articolo__c)) {
                    setProdId.add(myCase.Articolo__c);
                    listCase2Populate.add(myCase);
                }
            }
        }
        if(!setProdId.isEmpty()){
            listProd = [SELECT Id, Z_Macrofamiglia__r.ProductCode,Z_Macrofamiglia__c,Z_Squadra__c,Z_Gruppo__c,Z_Sottogruppo__c FROM Product2 WHERE Id IN: setProdId];
        }

        for(Case myCase : listCase2Populate){
            for(Product2 myProd : listProd){
                if(myCase.Articolo__c == myProd.Id){
                    myCase.Articolo__c = myProd.Id;
                    myCase.Sottogruppo__c = myProd.Z_Sottogruppo__c;
                    myCase.Gruppo__c = myProd.Z_Gruppo__c;
                    myCase.Squadra__c = myProd.Z_Squadra__c;
                    myCase.MacroFamiglia__c = myProd.Z_Macrofamiglia__c;

                }
            }
        }
    }
    public static void startManualAssignmentRule(List<Case> newCases, Map<Id, Case> triggerOldMap){
        List<Id> caseIds = new List<Id>();
        for(Case theCase:newCases){
            Case oldCase = triggerOldMap.get(theCase.Id);
            if(theCase.AssegnaConRegole__c && theCase.Z_Caso_Oggetto__c!=oldCase.Z_Caso_Oggetto__c){
                caseIds.add(theCase.Id);
            }
        }

        if(caseIds.size()>0){
            List<Case> cases = new List<Case>();
            for(Case c :[Select Id from Case where Id in :caseIds]){
                Database.DMLOptions dmo = new Database.DMLOptions();
                dmo.assignmentRuleHeader.useDefaultRule = true;
                c.setOptions(dmo);
                c.AssegnaConRegole__c = false;
                cases.add(c);
            }
            Database.upsert(cases);
        }
    }

    public void onBeforeUpdate(List<Case> triggerNew, Map<Id, Case> triggerOldMap){
        system.debug('CaseHandler::onBeforeUpdate::triggerNew: '+triggerNew);
        notificaPreventivo(triggerNew, triggerOldMap);

    }

    public void aggiornaStatusCambioOwner(List<Case> newCases, Map<Id,Case> oldCases){
        System.debug('------------------> aggiornaStatusCambioOwner');
        for(Case c : newCases) {
            String ownerId = String.valueOf(c.OwnerId);
            String oldOwnerId = String.valueOf(oldCases.get(c.Id).OwnerId);
            if (c.OwnerId != oldCases.get(c.Id).OwnerId) {
                if (ownerId.startsWith('005') && oldOwnerId.startsWith('00G')) {
                    System.debug('------------------> USER');
                    c.Status = 'In Carico';
                    LockTicket.varInCarico = false;
                    System.debug('------------------> STATUS ' + c.Status);
                }
                else if (ownerId.startsWith('00G')  && oldOwnerId.startsWith('005')) {
                    System.debug('------------------> QUEUE');
                    c.Status = 'Da Assegnare';
                    System.debug('------------------> STATUS ' + c.Status);
                }
            }
        }
    }

    public static void notificaPreventivo(List<Case> newCases, Map<Id, Case> triggerOldMap){
        //14/02/2012:Aborsani: aggiunta variabile runFatturazioneCC
        system.debug('VariabiliStatiche.runFatturazioneCC: '+VariabiliStatiche.runFatturazioneCC);
        system.debug('§§§WFCAFGUtilities.stop: '+WFCAFGUtilities.stop);
        system.debug('TriggerUtilities.isDisableForUser(): '+TriggerUtilities.isDisableForUser());
        system.debug('VariabiliStatiche.runNotificaPrev: '+VariabiliStatiche.runNotificaPrev);

        if (!VariabiliStatiche.runFatturazioneCC && !WFCAFGUtilities.stop && !VariabiliStatiche.runNotificaPrev ){

            system.debug('ççççççç in ');
            String  tmpServizio;
            String  tmpOggetto;
            String  tmpTipoPrev;
            Decimal tmpCostValPrev;
            Date dateActivity = Date.today();

            Map<Id,List<Case>> mapIdAccTkt = new Map<Id,List<Case>>();
            //Mappa che gestisce la relazione tkt preventivo
            Map<Id,custPreventivo> mapTktCustPrev = new Map<Id,custPreventivo>();

            for(Case tkt: newCases){
                // Edit EScudo: entro nel trigger solo se è stato alzato il flag 'File Preventivo caricato' (dal trigger ContentVersion_trigger)
                system.debug('§§§tkt.Z_Valorizzazione__c: '+tkt.Z_Valorizzazione__c);
                if (tkt.Z_Valorizzazione__c != null && tkt.AccountId != null && tkt.Status == 'Chiuso'
                    && tkt.Z_FilePrevCaricato__c && !triggerOldMap.get(tkt.Id).Z_FilePrevCaricato__c)
                {
                    system.debug('ççççççç in 2');
                    tmpServizio = tkt.Z_Caso_Servizio__c;
                    tmpOggetto  = tkt.Z_Caso_Oggetto__c;

                    if( tmpServizio == Cost.ServPrevMH ){
                        tmpCostValPrev = Cost.ValPrevMH;
                        tmpTipoPrev = Cost.ServPrevMH;
                        System.debug ('*** RAMONA costValPrev  ' + tmpCostValPrev );
                        System.debug ('*** TipoPrev ' + tmpTipoPrev );
                    }

                    if( tmpServizio == Cost.ServPrevQuadri ){
                        tmpCostValPrev = Cost.ValPrevQuadri;
                        tmpTipoPrev = Cost.ServPrevQuadri;
                    }
                    if( tmpServizio == Cost.ServPrevVideo ){
                        if( tmpOggetto == Cost.OggPrevTVCC )
                        {
                            tmpCostValPrev = Cost.ValPrevTVCC;
                            tmpTipoPrev = Cost.ServPrevVideo + ' - ' + Cost.OggPrevTVCC;
                            System.debug ('*** tmpCostValPrev ' + tmpCostValPrev );
                            System.debug ('*** TipoPrev ' + tmpTipoPrev );
                        }
                        else{
                            tmpCostValPrev = Cost.ValPrevVideo;
                            tmpTipoPrev = Cost.ServPrevVideo;
                            System.debug ('*** tmpCostValPrev ' + tmpCostValPrev );
                            System.debug ('*** TipoPrev ' + tmpTipoPrev );
                        }
                    }
                    //verifico che il valore del campo Valorizzazione sia maggiore o uguale a uno
                    //  dei parametri stabiliti per i vari preventivi
                    system.debug('tmpCostValPrev: '+tmpCostValPrev);
                    if (tkt.Z_Valorizzazione__c >= tmpCostValPrev){
                        //
                        //   Recupero il cliente legato al preventivo
                        //
                        if(!mapIdAccTkt.containsKey(tkt.AccountId))
                            mapIdAccTkt.put(tkt.AccountId,new List<Case>{tkt});
                        else
                            mapIdAccTkt.get(tkt.AccountId).add(tkt);

                        //Inserisco nella mappa i dati del preventivo
                        system.debug('$$$ tmpCostValPrev '+tmpCostValPrev+' - tmpTipoPrev '+tmpTipoPrev);
                        mapTktCustPrev.put(tkt.Id, new custPreventivo(tmpCostValPrev, tmpTipoPrev));

                    } //if (tkt.Z_Valorizzazione__c >= tmpCostValPrev)
                    tkt.Z_FilePrevCaricato__c = false;
                } //if (caso.Z_Valorizzazione__c != null && caso.AccountId != null && caso.Status == 'Chiuso')
            } //for(Case tkt: Trigger.new)
            system.debug('@@@ mapIdAccTkt: '+mapIdAccTkt);
            if(!mapIdAccTkt.isEmpty()){

                List<Messaging.SingleEmailMessage> emailList = new List<Messaging.SingleEmailMessage>();
                List<EmailMessage> attachedEmailList = new List<EmailMessage>();
                custPreventivo tmpCustPrev;

                Id emailTemplateId = [Select Id, name From Emailtemplate
                                      where developerName = 'Notifica_ticket_Preventivazione'].Id;
                Id contId = [select id from contact limit 1].Id;
                utility__c ut = utility__c.getInstance();
                string concAdminEmails = ut.Z_EmailAdminTicketPreventivo__c == null? '': ut.Z_EmailAdminTicketPreventivo__c;
                List<String> bccAddresses = concAdminEmails != ''? concAdminEmails.split(';'): new List<String>();
                List<AccountWrapper> accWrapList = getAccountWrappers(mapIdAccTkt.keySet());
                system.debug('§§§accWrapList: '+accWrapList);
                //Recupero la lista dei coordinatori e creo una mappa <Ruolo>==><Lista id coord>
                Map<String,Set<Id>> mapRuoloRMAcc = new Map<String,Set<Id>>();
                Map<String,List<User>> mapRuoloRM     = new Map<String,List<User>>();
                for(accountWrapper aw: accWrapList){
                    //19/06/18 EScudo: changed Ruolo_RM to RUolo_RV and Region to MacroArea
                    //String ruoloRM = Cost.RM_STARTS_WITH+'R'+ aw.acc.Z_Region__c;
                    String ruoloRM = Cost.RV_STARTS_WITH + aw.acc.Z_MacroArea__c;
                        if(!mapRuoloRMAcc.containsKey(ruoloRM))
                            mapRuoloRMAcc.put(ruoloRM, new Set<Id>{aw.acc.Id});
                        else
                            mapRuoloRMAcc.get(ruoloRM).add(aw.acc.Id);
                }
                system.debug('§§§mapRuoloRMAcc: '+mapRuoloRMAcc);
                for(User us: [select id,UserRole.Name, Email from User
                                    where isActive = true AND
                                    UserRole.Name in :mapRuoloRMAcc.keySet()]){

                    string tmpRuolo = us.UserRole.Name;

                    if(tmpRuolo!=null){
                        if(!mapRuoloRM.containsKey(tmpRuolo))
                            mapRuoloRM.put(tmpRuolo,new List<User>{us});
                        else
                            mapRuoloRM.get(tmpRuolo).add(us);

                    } //if(tmpRuolo!=null)
                } // for(User us:
                system.debug('§§§mapRuoloRM: '+mapRuoloRM);
                for(AccountWrapper accWrap: accWrapList){
                   //metodo che manda mail massive passando lista di tkt

                        // Se il titolare è un FTC, allora creo un task;
                    if(accWrap.acc.Owner.UserRole.Name.startsWith(Cost.FTC_STARTS_WITH))
                        for(Case tkt: mapIdAccTkt.get(accWrap.acc.Id)){
                            system.debug('§§§caso email a FTC');
                            Messaging.SingleEmailMessage email = createEmail(emailTemplateId, tkt.Id, contId, new List<String>{accWrap.acc.Owner.Email});
                            system.debug('§§§email: '+email);
                            if(!bccAddresses.isEmpty())
                                email.setBccAddresses(bccAddresses);
                            emailList.add(email);
                        } //for(Case tkt: mapIdAccTkt.get(acc.Id))
                        else{
                            if(!accWrap.coordinatori.isEmpty()){

                                for(Case tkt: mapIdAccTkt.get(accWrap.acc.Id)){
                                //mail a coordinatori se ci sono, se no a RM e System admin

                                    List<String> toAddresses = new List<String>();
                                    for(User us: accWrap.coordinatori )
                                        toAddresses.add(us.Email);
                                    Messaging.SingleEmailMessage email = createEmail(emailTemplateId, tkt.Id, contId, toAddresses);
                                    if(!bccAddresses.isEmpty())
                                        email.setBccAddresses(bccAddresses);
                                    emailList.add(email);
                                }
                            }
                            else{
                                // non ci sono coordinatori sul territorio di questo account, mail all'RM (copia agli amministratori)
                                String ruoloRM = Cost.RM_STARTS_WITH+'R'+ accWrap.acc.Z_Region__c;
                                List<User> RMtoSend = new List<user>();
                                if(!mapRuoloRM.isEmpty() && mapRuoloRM.keySet().contains(ruoloRM))
                                    RMtoSend = mapRuoloRM.get(ruoloRM);

                                List<Id> toAddresses = new List<Id>();


                                for(User us: RMtoSend )
                                    toAddresses.add(us.Id);
                                for(Case tkt: mapIdAccTkt.get(accWrap.acc.Id)){
                                    Messaging.SingleEmailMessage email = createEmail(emailTemplateId, tkt.Id, contId, toAddresses);
                                    if(!bccAddresses.isEmpty()){
                                        email.setBccAddresses(bccAddresses);
                                        emailList.add(email);
                                    }
                                }
                            }
                        } //else di if(acc.Owner.UserRole.Name.startsWith(Cost.FTC_STARTS_WITH))

                } //for(Account acc:

                if(!emailList.isEmpty()){
                    try {
                        system.debug('§§§invio email');
                        Messaging.sendEmail(emailList,false);
                        VariabiliStatiche.runNotificaPrev = true;
                        system.debug('§§§§§§§subject: '+emailList[0].getSubject());
                        system.debug('§§§§§§§body: '+emailList[0].getHtmlBody());
                        system.debug('§§§§§§§body: '+emailList[0].getPlainTextBody());
                    } catch (Exception e) {
                        System.debug('Errore nell\' invio mail di notifica per preventivo su caso chiuso: ' +e.getMessage());
                    }
                    for(Messaging.SingleEmailMessage emailSent: emailList){
                        EmailMessage attachedEmail = attachEmail(emailSent);
                        attachedEmailList.add(attachedEmail);
                    }
                } //if(!emailList.isEmpty())
                if(!attachedEmailList.isEmpty()){
                    try {
                        system.debug('§§§allego email');
                        insert attachedEmailList;

                    } catch (Exception e) {
                        System.debug('Errore nell\' attachment della mail al ticket preventivazione: ' +e.getMessage());
                    }
                }
            } //if(!mapIdAccTkt.isEmpty())

        } //if (!VariabiliStatiche.runFatturazioneCC &&
    }
    //metodo che manda mail massive passando lista di tkt
    public static Messaging.SingleEmailMessage createEmail(Id TemplateId, Id ticketIt, Id contactId, List<String> toAddresses){
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        email.templateid = TemplateId;
        email.setWhatId(ticketIt);
        email.targetobjectid = contactId;
        email.setTreatTargetObjectAsRecipient(false);
        // try to attach to case activity. Non funziona!
        //email.setSaveAsActivity(true);
        if(!toAddresses.isEmpty()){
            email.setToAddresses(toAddresses);
        }
        return email;
    }

    public static EmailMessage attachEmail(Messaging.SingleEmailMessage emailSent){
        EmailMessage email = new EmailMessage();
        email.toAddress = emailSent.getToAddresses()[0];
        email.parentId = emailSent.getWhatId();
        email.TextBody = emailSent.getPlainTextBody();
        email.subject = emailSent.getSubject();
        email.MessageDate = system.now();
        //email.setWhatId(ticketIt);
        //email.targetobjectid = contactId;
        //email.setTreatTargetObjectAsRecipient(false);
        // try to attach to case activity. Non funziona!
        //email.setSaveAsActivity(true);
        return email;
    }

    public static List<accountwrapper> getAccountWrappers(Set<Id> accountIds) {
        System.debug ('caseHandler::getAccountWrappers::begin ');

        List<AccountWrapper> list_acc_wrapper = new List<AccountWrapper>();

        Map<Id, List<Account> > map_group_account = new Map<Id, List <Account> >();
        for (Account a : [ select id, name, OwnerId, Owner.UserRole.Name, Owner.Email, Z_Region__c, Z_Macrocategoria__c, Z_MacroArea__c,
                            (Select UserOrGroupId From Shares)
                          from Account where id in: accountIds ] ) {
                system.debug('°§°°§°§° a: '+a);
                for (AccountShare ashare : a.Shares) {
                    List<Account> list_account = map_group_account.get(ashare.UserOrGroupId);
                    if ( list_account == null ) {
                        list_account = new List< Account >();
                        map_group_account.put( ashare.UserOrGroupId, list_account );
                    }
                    list_account.add(a);
                }
        }

        Map<Id, Id> map_group = new Map<Id, Id>();
        for (Group g : [ select Id, RelatedId from Group
                        where Id in :map_group_account.keySet() and Type = 'Territory' ] ) {
                map_group.put(g.RelatedId, g.Id);
        }
        Map<Id, Set<Id>> UsersIdByTerritoryId = new Map<Id, Set<Id>>();

        Set<Id> userIds = new Set<Id>();
        for(UserTerritory2Association usterr: [Select id, userId, Territory2Id from UserTerritory2Association
                                   where isActive = true And Territory2Id in: map_group.keySet()]){
            userIds.add(usterr.UserId);
            if(UsersIdByTerritoryId.keySet().contains(usterr.Territory2Id))
                UsersIdByTerritoryId.get(usterr.Territory2Id).add(usterr.userId);
            else
                UsersIdByTerritoryId.put(usterr.Territory2Id, new Set<Id>{usterr.userId});
        }
        system.debug('§§§');
        List<User> userInTerrioriesList = [ select id, name, email, userrole.name from user
                                           where isActive = true and id in: userIds and userrole.name LIKE 'COO-%'];
        Map<Id, List<User>> CoordinatoriByTerritoryId = new Map<Id, List<User>>();
        for(Id terrId: UsersIdByTerritoryId.keyset()){
            for(User us: userInTerrioriesList){
                if(UsersIdByTerritoryId.get(terrId).contains(us.Id)){
                    if(CoordinatoriByTerritoryId.keyset().contains(terrId))
                        CoordinatoriByTerritoryId.get(terrId).add(us);
                    else
                        CoordinatoriByTerritoryId.put(terrId, new List<User>{us});
                }
            }
        }

        for (Territory2 t : [select Id, Name from Territory2
                            where id in :map_group.keySet() order by Name ] ) {
                for ( Account a : map_group_account.get( map_group.get( t.Id ) ) ) {
                    List<User> coordinatori = new List<User>();
                    if(CoordinatoriByTerritoryId.keySet().contains(t.Id))
                        coordinatori = CoordinatoriByTerritoryId.get(t.Id);
                    list_acc_wrapper.add( new AccountWrapper(a, t, coordinatori ));
                }
        }/*Migrazione Territory CHECK*/

    return list_acc_wrapper;
    }
    public class AccountWrapper {

        public Account acc { get; set; }
        public Territory2 territory { get; set; }/*Migrazione Territory CHECK*/
        public List<User> coordinatori { get; set; }

        public AccountWrapper(Account a, Territory2 t,/*Migrazione Territory CHECK*/ List<User> us)  {
            this.acc = a;
            this.territory = t;
            this.coordinatori = us;
        }
    }
    //27/03/2012:ABorsani: creata classe per gestire massivamente le chiusure dei ticket
    class custPreventivo{

        public decimal valPrev  {get; set;}
        public String  tipoPrev {get; set;}

        public custPreventivo(decimal valPrev, String tipoPrev){
            this.valPrev    = valPrev;
            this.tipoPrev   = tipoPrev;
        }
    }

    public void changeParentStatus(List<Case> triggerNew, Map<Id,Case> oldMap){

        Set<Id> setParentId = new Set<Id>();
        List<Case> listParentCase = new List<Case>();
        List<Case> listCase2Upd = new List<Case>();
        for(Case myCase:triggerNew){
            if(String.isNotBlank(myCase.ParentId) && myCase.Status == 'Chiuso' && oldMap.get(myCase.Id).Status != myCase.Status){
                setParentId.add(myCase.ParentId);
            }
        }
        if(!setParentId.isEmpty()){
            listParentCase = [SELECT Id,Status,OwnerId FROM Case WHERE Id IN: setParentId];
        }
        for(Case myCase : listParentCase){
            //String myIdPrefix = String.valueOf(recordIdOrPrefix).substring(0,3);
            if(myCase.Status == 'Inoltra a FO' && String.valueOf(myCase.OwnerId).substring(0,3) == '005'){
                myCase.Status = 'In Carico';
                listCase2Upd.add(myCase);
            }
        }
        if(!listCase2Upd.isEmpty()){update listCase2Upd;}

    }
/*
    public static void manageNoteNumber(List<ContentDocumentLink> newCDL, List<ContentDocument> oldCD){
        //Set<Id> setCDIdNew = new Set<Id>();
        Set<Id> setCDIdOld = new Set<Id>();
        List<ContentDocumentLink> listCDLDelete = new List<ContentDocumentLink>();
        Set<Id> setCaseIdOld = new Set<Id>();
        List<Case> case2UpdOld = new List<Case>();

        Map<Id,Id> mapNotaCasoAdd = new Map<Id,Id>();
        Set<Id> setCaseIdNew = new Set<Id>();
        Set<Id> setNoteId2Add = new Set<Id>();
        List<ContentDocumentLink> listCDLAdd = new List<ContentDocumentLink>();
        Set<Id> setCaseIdUpdNew = new Set<Id>();
        List<Case> case2UpdNew = new List<Case>();


        List<Case> case2Upd = new List<Case>();
        System.debug('###MIRKO::setCDIdOld::'+setCDIdOld);

        if(newCDL != null){
            for(ContentDocumentLink myCDL : newCDL){
                if(String.valueOf(myCDL.LinkedEntityId).startsWith('500')){
                    setNoteId2Add.add(myCDL.Id);
                    mapNotaCasoAdd.put(myCDL.Id,myCDL.LinkedEntityId);
                    setCaseIdNew.add(myCDL.LinkedEntityId);
                }
            }
        }

        if(!setNoteId2Add.isEmpty()){
            listCDLAdd = [SELECT Id,LinkedEntityId, ContentDocumentId,ContentDocument.FileType FROM ContentDocumentLink WHERE LinkedEntityId IN: setCaseIdNew AND Id IN: setNoteId2Add AND ContentDocument.FileType = 'SNOTE'];
        }

        for(ContentDocumentLink myCDL : listCDLAdd){
            if(mapNotaCasoAdd.get(myCDL.Id)==myCDL.LinkedEntityId){
                setCaseIdUpdNew.add(myCDL.LinkedEntityId);
            }
        }
        if(!setCaseIdUpdNew.isEmpty()){
            case2UpdNew =[SELECT Id,NoteNumber__c FROM Case WHERE Id IN: setCaseIdUpdNew];
        }
        for(Case myCase : case2UpdNew){
            if(myCase.NoteNumber__c != null){myCase.NoteNumber__c=myCase.NoteNumber__c +1;}
            else{myCase.NoteNumber__c = 1;}
        }
        if(!case2UpdNew.isEmpty()){update case2UpdNew;}

        if(oldCD != null){
            for(ContentDocument myCD : oldCD){
                if(myCD.FileType=='SNOTE'){
                    setCDIdOld.add(myCD.Id);
                }
            }
        }
        if(!setCDIdOld.isEmpty()){
            listCDLDelete = [SELECT Id,ContentDocumentId,LinkedEntityId FROM ContentDocumentLink WHERE ContentDocumentId IN:setCDIdOld];
        }
        for(ContentDocumentLink myCDL : listCDLDelete){
            if(String.valueOf(myCDL.LinkedEntityId).startsWith('500')){
                setCaseIdOld.add(myCDL.LinkedEntityId);
            }
        }
        if(!setCaseIdOld.isEmpty()){
            case2UpdOld =[SELECT Id,NoteNumber__c FROM Case WHERE Id IN: setCaseIdOld];
        }
        for(Case myCase : case2UpdOld){
            if(myCase.NoteNumber__c != null){myCase.NoteNumber__c=myCase.NoteNumber__c -1;}
            else{myCase.NoteNumber__c = -1;}
        }
        if(!case2UpdOld.isEmpty()){update case2UpdOld;}


        System.debug('###MIRKO::setCDIdOld::'+setCDIdOld);
        //SELECT ArchivedById,ArchivedDate,ContentAssetId,ContentModifiedDate,ContentSize,CreatedById,CreatedDate,Description,FileExtension,FileType,Id,IsArchived,IsDeleted,LastModifiedById,LastModifiedDate,LastReferencedDate,LastViewedDate,LatestPublishedVersionId,OwnerId,ParentId,PublishStatus,SharingOption,SharingPrivacy,SystemModstamp,Title FROM ContentDocument

    }
*/

}