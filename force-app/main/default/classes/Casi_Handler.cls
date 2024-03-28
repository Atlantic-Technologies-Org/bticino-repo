/*
*   Autore:         Andrea Borsani
*   Data creazione: 17/02/2012
*   Descrizione:    Classe che viene richiamata da bottoni sul layout
*
*   Modifica:       29/07/2013:ABorsani: gestito messaggio di notifica qualora il ticket abbia prioriità diversa
*                                   da quella attesa oppure ticket rimosso
*
*   Classe di test: Test_CallCenter_NoData
*/
global class Casi_Handler {


    webservice static String ClienteNonReperibile(Id tktId){
        
        String retVal;
        Savepoint sp;
        String clienteNonRep = 'Cliente non reperibile';
        
        try{
            
            Casi__c custSett = Casi__c.getInstance();
            LockTicket.varInCarico = false;
            
            //Estraggo i tkt con priorità Alta o Standard (Bassa)
            //02/09/2014:ABorsani:aggiunto campi Z_MHPRO_Urgente__c e Z_Tel_Installatore__c
            //09/09/2014:ABorsani: rimosso riferimento al campo Z_MaxClosedDate__c, in quanto l'incremento 
            //          sarà calcolato sull'ora attuale
            //22/02/2016:ABorsani:aggiunto campi Z_Cell_Nominativo__c, Z_Account_Telefono__c, Z_Utente_Finale_Telefono__c ma 
            //              rimosso Z_Tel_Installatore__c in quanto in disuso
            //28/03/2017:ABorsani: commentati campi Z_Cell_Nominativo__c, Z_Account_Telefono__c
            //                     aggiunti campi Z_CellulareNominativo_CC__c, Z_Cell_Nominativo__c
            //                     CRM-588: modifica priorità dei campi cellulare contact/account
            List<Case> listTkt = [select id, Priority, Z_NumTentativi__c, isClosed, //Z_MaxClosedDate__c,
                                         CreatedDate, Z_MHPRO_Urgente__c, //Z_Tel_Installatore__c 
                                         //Z_Cell_Nominativo__c, Z_Account_Telefono__c
                                         Z_CellulareNominativo_CC__c, Z_Cell_Nominativo__c, Z_Utente_Finale_Telefono__c 
                                    from Case
                                    where id =:tktId
                                    for update];
            
            System.debug ('*******RAMONA - tktId = ' + tktId );
            
            if(!listTkt.isEmpty()){
                
                Case tkt = listTkt[0];
                
                //29/07/2013:ABorsani:controllo validità priorità
                //25/03/2014:ABorsani:i campi del custom setting sono un elenco di valori, affinché più voci possano essere trattate allo stesso modo
                Set<String> setPriorityHigh = new Set<String>();
                Util.initSetFromField(setPriorityHigh, custSett.PriorityHigh__c);
                
                Set<String> setPriorityLow = new Set<String>();
                Util.initSetFromField(setPriorityLow, custSett.PriorityLow__c);
                
                String priority = (tkt.Priority!=null? tkt.Priority.trim().toLowerCase() : '');
                boolean isHigh = setPriorityHigh.contains(priority);
                boolean isLow  = setPriorityLow.contains(priority);
                
                //25/03/2014:ABorsani: commentata versione precedente
                //if(tkt.Priority==custSett.PriorityHigh__c || tkt.Priority==custSett.PriorityLow__c ){
                if(isHigh || isLow){
                    
                    if(!tkt.isClosed){
                        
                        if(tkt.Z_NumTentativi__c==null)
                            tkt.Z_NumTentativi__c = 0;
                            
                        tkt.Z_NumTentativi__c += 1;
                        
                        //09/09/2014:ABorsani: rimosso riferimento al campo Z_MaxClosedDate__c, in quanto l'incremento 
                        //          sarà calcolato sull'ora attuale
                        //DateTime dtMaxClosed = (tkt.Z_MaxClosedDate__c!=null? tkt.Z_MaxClosedDate__c : tkt.CreatedDate);
                        DateTime dtMaxClosed = DateTime.now();
                        
                        if(tkt.Z_NumTentativi__c< custSett.MaxNumTentativi__c){
        
                            //02/09/2014:ABorsani: commentata logica precedente
                            //
                            //if(isHigh)    //if(tkt.Priority == custSett.PriorityHigh__c)
                            //    dtMaxClosed = dtMaxClosed.addMinutes(Integer.valueOf(custSett.ExtendMinutesHigh__c));
                            //else
                            //    if(isLow) //if(tkt.Priority == custSett.PriorityLow__c)
                            //        dtMaxClosed = dtMaxClosed.addMinutes(Integer.valueOf(custSett.ExtendMinutesLow__c));
                            //
                            
                            dtMaxClosed = (tkt.Z_MHPRO_Urgente__c? dtMaxClosed.addMinutes(Integer.valueOf(custSett.ExtendMinutesUrgent__c)): 
                                            (isHigh? dtMaxClosed.addMinutes(Integer.valueOf(custSett.ExtendMinutesHigh__c)):
                                                (isLow? dtMaxClosed.addMinutes(Integer.valueOf(custSett.ExtendMinutesLow__c)): 
                                                    dtMaxClosed)));
                            //system.debug('$$$ dtMaxClosed '+dtMaxClosed+' - custSett.ExtendMinutesHigh__c '+custSett.ExtendMinutesHigh__c);
                               
                            sp= Database.setSavepoint();
                            
                            Case tktUpd = new Case(Id= tktId, Z_MaxClosedDate__c= dtMaxClosed, 
                                                Z_NumTentativi__c = tkt.Z_NumTentativi__c);
                            
                            //02/09/2014:ABorsani:gestione invio SMS
                            //22/02/2016:ABorsani:sostituzione logica in quanto il campo "Z_Tel_Installatore__c" non è più in uso
                            //28/03/2017:ABorsani:sostituzione campi per CRM-588: modifica priorità dei campi cellulare contact/account 
                            /** BICSWT-1015 - modificata logica
                            String sms = (String.isNotBlank(tkt.Z_CellulareNominativo_CC__c)? tkt.Z_CellulareNominativo_CC__c: //String.isNotBlank(tkt.Z_Cell_Nominativo__c)? tkt.Z_Cell_Nominativo__c:
                                            (String.isNotBlank(tkt.Z_Cell_Nominativo__c)? tkt.Z_Cell_Nominativo__c://String.isNotBlank(tkt.Z_Account_Telefono__c)? tkt.Z_Account_Telefono__c:
                                                    String.isNotBlank(tkt.Z_Utente_Finale_Telefono__c)? tkt.Z_Utente_Finale_Telefono__c: ''));
                            **/
                            String sms = ( String.isNotBlank(tkt.Z_Utente_Finale_Telefono__c) ? tkt.Z_Utente_Finale_Telefono__c :
                                    (String.isNotBlank(tkt.Z_CellulareNominativo_CC__c) ? tkt.Z_CellulareNominativo_CC__c: '') );

                            if(String.isNotBlank(sms)){  //if(tkt.Z_Tel_Installatore__c!=null){
                                Email__c emailCS = Email__c.getInstance();
                                
                                //22/02/2016:ABorsani:sostituzione logica
                                //tktUpd.Z_SMSCliNonRep__c = tkt.Z_Tel_Installatore__c.replaceAll('[^0-9]*','')+emailCs.DominioSms__c;
                                tktUpd.Z_SMSCliNonRep__c = sms.replaceAll('[^0-9]*','')+emailCs.DominioSms__c;
                            }
                            //
                            
                            update tktUpd;
                                                
                            //Creo un commento sul tkt
                            insert new CaseComment(parentId= tktId, IsPublished=true, commentBody=clienteNonRep);   
                               
                                            
                        } //if(tkt.Z_NumTentativi__c+1< custSett.MaxNumTentativi__c)
                        else{
                            retVal = 'Raggiunto numero massimo di tentativi di contatto, chiudere il caso';
        
                            sp= Database.setSavepoint();
                            
                            update new Case(Id= tktId, Z_NumTentativi__c = tkt.Z_NumTentativi__c);
                                                
                            //Creo un commento sul tkt
                            insert new CaseComment(parentId= tktId, IsPublished=true, commentBody=clienteNonRep);
                        }
                                            
                    } //if(!tkt.isClosed)
                    else
                        retVal = 'Operazione inibita causa avvenuta chiusura del '+sObjectType.Case.Fields.Priority.getLabel();
                }else
                    //29/07/2013:ABorsani:controllo validità priorità
                    retVal = sObjectType.Case.Fields.Priority.getLabel()+' del '+sObjectType.Case.getLabel()+ 
                            ' non specificata o non corrispondente a ['+custSett.PriorityHigh__c+'] o ['+
                            custSett.PriorityLow__c+']: ['+(tkt.Priority!=null? tkt.Priority: '')+
                            ']. Contattare l\'amministratore del sistema.';

            }else
                //29/07/2013:ABorsani:controllo esistenza ticket
                retVal = sObjectType.Case.getLabel()+' non più esistente. Contattare l\'amministratore del sistema.';
                
        }catch(Exception e){
            
            if(sp!=null)
                Database.rollback(sp);
               
            retVal = SystemMessage.getErrorString('Casi_Handler',e);
        }
        
        return retVal;
    }
    
    /*
    //25/03/2013:ABorsani: creato per formattare le priorità
    static void formatTktPriorities(Set<String> setPriortity, String value){
        
        if(value!=null){
                    
            String tmpString;
            for(String s: value.split(',')){
                
                tmpString = s.trim().toLowerCase(); //Formattazione della voce
                
                if(String.isNotBlank(tmpString))
                    setPriortity.add(tmpString);
            }
        }
        
    }
    */
    
    //09/07/2012:ABorsani: invia la mail di iscrizione al club myHomePro
    //                      tramite regola di flusso
    webservice static String SendMyHomeProEmail(Id tktId){
        
        String retVal = null;
        Savepoint sp;
        
        try{
            sp = Database.setSavepoint();
            
            //Estraggo il tkt
            List<Case> listTkt = [select id,Z_MyHomePro__c, Z_Email_UteFin_2__c,
                                         Z_Account_Email__c
                                    from Case
                                    where id =:tktId
                                    for update];    
            
            if(!listTkt.isEmpty()){
                
                Case tkt = listTkt[0];
                
                if(tkt.Z_Email_UteFin_2__c!=null || tkt.Z_Account_Email__c!=null){
                
                    //Alzo varibaile statica per far scattare trigger Task_BI_MailMhPro
                    VariabiliStatiche.runMailMHPro = true;
                    
                    //Alzo il flag affinché possa scattare la regola di flusso
                    tkt.Z_MyHomePro__c = true;
                    update tkt;
                    
                }else
                    retVal = 'Specificare l\'indirizzo di posta sui campi "Posta elettronica"'+
                            ' della sezione Cliente o Dati Contatto/Preventivo.';
                
                
            }else
                retVal = 'Ticket NON più esistente';

        }catch(Exception e){
            
            Database.rollback(sp);
            retVal = SystemMessage.getErrorString('Casi_Handler',e);
        }
        
        return retVal;
    }

    /*Dario Buitta 2023-09-07 Pulizia
    //18/03/2014:ABorsani: generazione richiesta preventivo da tkt
    webservice static String createRichPrev(Id tktId){
        
        String retVal;
        Savepoint sp;
        
        try{
            
            //Verifico lo stato del ticket
            //16/12/2016:ABorsani: aggiunto campo Account.Z_Descrizione_Nazione__c.Name
            List<Case> listTkt = [  select id, Status, Z_Caso_Servizio__c, Z_RichiestaPreventivo__c, Subject,
                                            Z_Cantiere__c, Z_Referente_Cognome__c, Z_Email_FTC__c, 
                                            Z_Esigenza_Cliente__c, Z_NumQuadriLoc__c, Z_Caso_Rif_Cliente__c, 
                                            Z_CliFinale__c, AccountId, Account.Z_Region__c, Account.Z_MacroArea__c, Account.OwnerId,
                                            Account.Owner.UserRole.Name, CaseNumber, Account.Z_Descrizione_Nazione__r.Name
                                    from Case
                                    where id=:tktId for update];
            if(!listTkt.isEmpty()){
            
                Case tkt = listTkt[0];
                
                String noteGen;
                
                if(tkt.Status==Cost.Caso_Status_InCarico && 
                        (tkt.Z_Caso_Servizio__c==Cost.tktServ_PrevQuadri || tkt.Z_Caso_Servizio__c==Cost.ServPrevMH)){
                    
                    //13/05/2014:ABorsani: gestione preventivi My Home
                    boolean isQuadri = false, isMyHome = false;
                    String codaEntePrevName;
                    
                    Offerta__c offCS = Offerta__c.getInstance();
                    RichPrevCost__c rpcCS = RichPrevCost__c.getInstance();
                    
                    system.debug('db4bug offCS ' + offCS );
                    system.debug('db4bug tkt.Z_Caso_Servizio__c ' + tkt.Z_Caso_Servizio__c + ' costante ' + Cost.tktServ_PrevQuadri);
                    
                    String mercato, settMercato, sistemi, utenteAlternativo;
                    if(tkt.Z_Caso_Servizio__c==Cost.tktServ_PrevQuadri){
                        
                        isQuadri            = true;
                        codaEntePrevName    = offCS.Z_CodaEntePrevQuadri__c;
                        mercato             = Cost.mercato_Industriale;
                        settMercato         = Cost.settore_Infrasttr;
                        sistemi             = Cost.RP_SISTEMA_QUADRI;
                        utenteAlternativo   = rpcCS.Z_AlternFTCTkt__c;
                    }else
                        if(tkt.Z_Caso_Servizio__c==Cost.ServPrevMH){
                        
                        isMyHome            = true;
                        codaEntePrevName    = offCS.Z_CodaEntePrevMyHome__c;
                        mercato             = Cost.mercato_Residenziale;
                        settMercato         = Cost.settore_Abitazione;
                        sistemi             = Cost.RP_SISTEMA_MYHOME;
                        utenteAlternativo   = rpcCS.Z_AlternFTCTktMyHome__c;
                    }
                    
                    noteGen = (tkt.Z_Esigenza_Cliente__c!=null? tkt.Z_Esigenza_Cliente__c +'<br/><br/>':'')+
                             (isQuadri?'N° quadri: '+(tkt.Z_NumQuadriLoc__c!=null? tkt.Z_NumQuadriLoc__c:0)+'<br/>':'')+
                             sObjectType.Case.Fields.Z_Caso_Rif_Cliente__c.getLabel()+': '+(tkt.Z_Caso_Rif_Cliente__c!=null? tkt.Z_Caso_Rif_Cliente__c: '')+'<br/>'+
                             sObjectType.Case.Fields.Z_CliFinale__c.getLabel()+': '+(tkt.Z_CliFinale__c!=null? tkt.Z_CliFinale__c: '');
                    
                    //Ricavo il titolare della richiesta preventivo
                    system.debug('db4bug codaEntePrevName ' + codaEntePrevName);
                    
                    Id ownerIdRP;
                    if(codaEntePrevName!=null){
                        
                        List<QueueSobject>  listQSObj= [Select QueueId  
                                                        From QueueSobject
                                                        where Queue.DeveloperName = :codaEntePrevName];
                        
                        if(!listQSObj.isEmpty())
                            ownerIdRP = listQSObj[0].QueueId;
                    }
                    system.debug('db4bug ownerIdRP ' + ownerIdRP);
                    
                    if(ownerIdRP==null)
                        retVal = 'Non e\' stato trovato il titolare predefinito della richiesta preventivo: contattare l\'amministratore del sistema';
                    else{
                    
                        //Determino il FTC richiedente
                        Id ftcRichId;
                        
                        if(tkt.Z_Referente_Cognome__c!=null){
                            system.debug('$$$ tkt.Z_Email_FTC__c '+tkt.Z_Email_FTC__c);
                            List<User> listUs = [select id 
                                                 from User
                                                 where email=:tkt.Z_Email_FTC__c and isActive=true];    
                            
                            ftcRichId = (!listUs.isEmpty()? listUs[0].Id : detectFTCRichiedente(tkt));
                        }else
                            ftcRichId = detectFTCRichiedente(tkt);

                        if(ftcRichId==null){
                            //Recupero l'utente predefinito se non è stato individuato qualcuno da impostare nel campo "FTC Richiedente"
                            
                            List<User> listUs = [select id
                                                 from User
                                                 where userName=:utenteAlternativo and isActive=true];
                            if(!listUs.isEmpty())
                                ftcRichId = listUs[0].Id;
                            else{
                                retVal = 'NON esiste o NON risulta attivo l\'utente da impostare su "'+sObjectType.Z_RichiestaPreventivo__c.Fields.Z_FTC__c.getLabel()+
                                        '": contattare l\'amministratore del sistema';
                                return retVal;
                            }
                        }
                        
                        //30/08/2018:ABorsani:sostituita per nuova gerarchia vendita
                        String region = tkt.Account.Z_MacroArea__c; //'R'+tkt.Account.Z_Region__c;
                        //
                        system.debug('$$$ region '+region);
                        //Generazione richiesta preventivo
                        Z_RichiestaPreventivo__c rp = new Z_RichiestaPreventivo__c( Z_Mercato__c            = mercato,
                                                                                    Z_SettoreMercato__c     = settMercato,
                                                                                    Z_Cliente__c            = tkt.AccountId,
                                                                                    //30/08/2018:ABorsani:sostituita per nuova gerarchia vendita
                                                                                    //Z_Region__c             = region,
                                                                                    Z_Area__c                = region,
                                                                                    //
                                                                                    Z_Descrizione__c        = (tkt.Subject!=null? tkt.Subject:'Generato da ticket'),
                                                                                    Z_ViaCantiere__c        = tkt.Z_Cantiere__c,
                                                                                    //16/12/2016:ABorsami:aggiunta nazione per verificare embargo
                                                                                    Z_NazioneCantiere__c    = (String.isNotBlank(tkt.Account.Z_Descrizione_Nazione__r.Name)?
                                                                                                                                tkt.Account.Z_Descrizione_Nazione__r.Name:'IT'),
                                                                                    Z_Sistemi__c            = sistemi,
                                                                                    Z_Note_Generali__c      = noteGen,
                                                                                    Z_Stato__c              = Cost.RP_STAGE_APERTA,
                                                                                    Z_Ticket__c             = tkt.Id,
                                                                                    OwnerId                 = ownerIdRP,
                                                                                    Z_FTC__c                = ftcRichId
                                                                                );
                        sp = Database.setSavepoint();
                        insert rp;
                        
                        //Recupero il nome del preventivo, affinché l'offerta abbia come prefisso il nome del preventivo
                        Z_RichiestaPreventivo__c tmpRP = [  select id, Name
                                                            from Z_RichiestaPreventivo__c
                                                            where id=:rp.Id];
                        
                        //Generazione offerta
                        Z_Offerta__c off = new Z_Offerta__c(Z_Stato__c  = Cost.OFFERTA_STAGE_DaAssegnare,
                                                            Z_Tipo__c   = sistemi,
                                                            Name        = Offerta_Utils.generaNomeOfferta(tmpRP.Name,sistemi),
                                                            OwnerId     = ownerIdRP,
                                                            Z_Richiesta_Preventivo__c = rp.Id
                                                            );
                        
                        //Imposto il campo "In carico a" per successive riassegnazioni dell'offerta
                        //Offerta_Utils.impostaInCaricoRichiedente(off, offCs);
                        Offerta_Utils.impostaInCaricoPreventivista(off, offCS, new List<String>{sistemi}, region);
                        insert off;
                        
                        
                        //Recupero i documenti legati al tkt da riportare sui preventivi 
                        List<ContentVersion> listCV = [select id,Z_RichiestaPreventivo__c, Z_Offerta__c
                                                       from ContentVersion
                                                       where Content_Caso__c=:tkt.Id and title like :(tkt.CaseNumber+' - prev_%')];
                        for(ContentVersion cv: listCV){
                            cv.Z_RichiestaPreventivo__c = rp.Id;
                            cv.Z_Offerta__c             = off.Id;
                        }
                        
                        if(!listCV.isEmpty()){
                            //07/10/2014:ABorsani:sostituzione
                            //update listCV;
                            WithoutSharing_Utilities.updateContentVersion(listCV);   
                        }
                            
                        
                        //Recupero gli allegati e li importo sulla richiesta preventivo
                        List<Attachment> listAtt = [select id, Body, Name
                                                    from Attachment
                                                    where parentId=:tkt.Id];
                        
                        if(!listAtt.isEmpty()){
                        
                            //verifico la disponibilità dell'area di lavoro del preventivo
                            List<ContentWorkspace> listAreaLavoro = Util_Content.getAreaLavoroPrev(rpcCS, region);
                            if(listAreaLavoro.isEmpty())
                                throw new MyException('Nessuna area di lavoro disponibile per la region ['+
                                            region+']. Contattare l\'amministratore del sistema');
                            else{
                                
                                Id areaLavoroId = listAreaLavoro[0].Id;
                                
                                List<ContentVersion> listCVNew = new List<ContentVersion>();
                                for(Attachment att: listAtt)    
                                    listCVNew.add(new ContentVersion(VersionData = att.Body,
                                                                    FirstPublishLocationId = areaLavoroId,
                                                                    PathOnClient = att.Name,
                                                                    title = att.Name,
                                                                    Z_Offerta__c = off.Id,
                                                                    Z_RichiestaPreventivo__c = rp.Id,
                                                                    Content_Caso__c = tkt.Id));
                                
                                //Svuoto la lista per non occupare heap space
                                listAtt = null;
                                
                                if(!listCVNew.isEmpty()){
                                    insert listCVNew;
                                    listCVNew = null;   
                                }
                            }
                        } //if(!listAtt.isEmpty())
                        
                        tkt.Z_RichiestaPreventivo__c = rp.Id;
                
                //Modifica Ramona 11/09/2014        
                        /*Forziamo la chiusura del tkt Impostando le seguenti regole:
                          i ticket di preventivazione quadri vanno chiusi con la seguente canalizzazione:
                           Servizio: Preventivi Quadri
                           Oggetto: Preventivo Quadri
                            
                          i ticket di preventivazione my home vanno chiusi con la seguente canalizzazione:
                           Servizio:Preventivi My Home
                           Oggetto: Progetto BO MH
                        */
    /*Dario Buitta 2023-09-07 Pulizia
                                 
                        if(tkt.Z_Caso_Servizio__c==Cost.tktServ_PrevQuadri)
                        {
                             tkt.Status = 'Chiuso';
                             tkt.Z_Caso_Servizio__c = 'Preventivi Quadri';
                             tkt.Z_Caso_Oggetto__c = 'Preventivo Quadro';
                             tkt.Z_Valorizzazione__c = 1;
                             
                        }         
                        else //E' un MyHome
                        {
                            tkt.Status = 'Chiuso';
                            tkt.Z_Caso_Servizio__c = 'Preventivi My Home';
                            tkt.Z_Caso_Oggetto__c = 'Progetto BO MH';
                            tkt.Z_Valorizzazione__c = 1;
                            
                        }
                  //Fine Modifica Ramona
                                                    
                        update tkt;
                    }
                }else
                    retVal = 'Operazione disponibile quando "'+sObjectType.Case.Fields.Status.getName()+'"=['+Cost.Caso_Status_InCarico+'] e "'+
                                sObjectType.Case.Fields.Z_Caso_Servizio__c.getName()+'"=['+Cost.tktServ_PrevQuadri+
                                '] o ['+Cost.ServPrevMH+'] e NON e\' stata generata in precedenza alcuna richiesta preventivo';
                    
            }else
                retVal = 'Operazione non disponibile in quanto il ticket e\' stato cancellato';
            
        }catch(Exception e){
            
            if(sp!=null)
                Database.rollback(sp);
            
            retVal = SystemMessage.getWellFormedMessage(e);
        }
        
        return retVal;
    }*/
    
    static Id detectFTCRichiedente(Case tkt){
        
        Id retVal;
        
        //Verifico se il cliente sia seguito dal FTC
        String tmpRole = tkt.Account.Owner.UserRole.Name;
        if(tmpRole!=null && tmpRole.startsWith(Cost.FTC_STARTS_WITH))
            retVal = tkt.Account.OwnerId;
        else{
                //Utente assegnato alla region
            
            //Cerco i coordinatori della region: alcune region possono avere più di un coordinatore attivo
            List<User> listUs = [select id,UserRole.Name 
                                from User 
                                where isActive = true and 
                                        //19/06/18, EScudo: changed Z_Region__c with MacroArea
                                        //UserRole.Name= :(Cost.COO_STARTS_WITH+'R' + tkt.Account.Z_Region__c)];
                                        UserRole.Name= :(Cost.COO_STARTS_WITH + tkt.Account.Z_MacroArea__c)];
            
            integer numCOO = listUs.size();
            if(numCOO==1)
                retVal = listUs[0].Id;          
        }
            
        return retVal;
    }
}