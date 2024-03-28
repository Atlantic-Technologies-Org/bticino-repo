/*
*   Autore:         Andrea Borsani
*   Data creazione: 29/09/2010
*   Descrizione:    Invia in approvazione il cliente effettuando dei controlli preliminari
*   Classi di test: Test_Approvazione_Cliente, Test_ConsoleFamigliaSconti
*
*/
global class Approvazione_Cliente {
    
    static final String CLASS_NAME = Approvazione_Cliente.class.getName();
    
    @AuraEnabled
    webService static String ApproveAcc(Id accId){
        
        system.debug('BOBH2O - AGOSTO');
        try{
            
            //Recupero l'account da mandare eventualmente in approvazione
            //27/04/2021:ABorsani:added KYBP_ValidCheck__c for Know Your Business Partner
            //01/08/2022:ABorsani:added fields Z_MacroArea__c, OwnerId for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
            //03/02/2023:ABorsani:added field Z_AppMKO_9__c for BIC - Richieste SCONTI
            Account acc = [SELECT   id,Z_WEA_Avviato__c,BillingCountry,Z_Ragione_Sociale_Fatturazione__c,Z_Partita_IVA_Fatturazione__c,Z_Localita_Fatturazione__c,
									Z_Provincia_Fatturazione__c,Z_Indirizzo_Fatturazione__c,Z_CAP_Fatturazione__c,Z_Tipo_Variazione_in_WEA__c,
									Z_Flag_Indirizzo_Fatturazione__c, ADSF__Validation_Status__c, Z_Codice_Fiscale__c,Z_Codice_Fiscale_CC__c,
									Z_Partita_IVA__c, Z_Partita_IVA_CC__c, Z_AppMKO_1__c,Z_AppMKO_2__c, Z_AppMKO_3__c,Z_AppMKO_4__c, Z_AppMKO_5__c,
									Z_AppMKO_6__c,Z_AppMKO_7__c, Z_AppMKO_8__c, Z_AppMKO_9__c, KYC_FatturatoPotenziale__c, Z_AreaAmm__c, ApprovatoreAreaAmministrazione__c,
									KYBP_ValidCheck__c, Name, Z_MacroArea__c, OwnerId
							FROM    Account
							WHERE   id=:accId
							FOR UPDATE];
            
            Boolean piva = false, cdf=false;
            Set<string> setNazione = new Set<string>{'IT','SM'};
            String accNaz = acc.BillingCountry == null ? '' : acc.BillingCountry.toUpperCase();
            Boolean RichSconti = false;
            
            // Definisco se la richiesta di variazione deve avere una richiesta sconto o no
            //28/11/2022:ABorsani:added Cost.operWEA_NewAccWithDisc for BICSWT-1354: WEA - NUOVA DUE DILIGENCE
            if (acc.Z_Tipo_Variazione_in_WEA__c == 'Variazione Sconti' ||
                    acc.Z_Tipo_Variazione_in_WEA__c == 'Variazione Anagrafica/Condizione Pagamento/Sconti' ||
                    acc.Z_Tipo_Variazione_in_WEA__c == 'Variazioni Sconti/Listino Estero' ||
                    acc.Z_Tipo_Variazione_in_WEA__c == Cost.operWEA_NewAccWithDisc) {
                RichSconti=true;
            }
            
            // Cancello gli MKO Approvatori precedenti
            clearMkoApprover(acc);
            
            if(!acc.Z_WEA_Avviato__c){
                
                if(acc.KYC_FatturatoPotenziale__c==null){return 'Il Fatturato Potenziale non può essere nullo'; }
                
                // Verifico se Partita Iva o CDF sono popolati
                if (acc.Z_Partita_IVA__c != null && acc.Z_Partita_IVA__c != '' ) {
                    piva = true;
                } else {
                    if(acc.Z_Codice_Fiscale__c != null && acc.Z_Codice_Fiscale__c != null) {
                        cdf = true;
                    }
                }
                
                if (piva || cdf ) {
                    //Verifico se sul cliente ci sia una destinazione merce,macrofamiglia,banca fatturabile da approvare
                    List<Z_Destinazioni_Merce__c> listDestMerce = [ SELECT  id, Z_DM_TIPO_CLIENTE__c
                                                                    FROM    Z_Destinazioni_Merce__c
                                                                    WHERE   Z_Stato_DestMerce__c=FALSE AND
                                                                            Account__c=:acc.Id
                                                                    LIMIT   1];
                    
                    List<Z_Macrofamiglia_Fatturata__c> listMacroFam = [ SELECT  id
                                                                        FROM    Z_Macrofamiglia_Fatturata__c
                                                                        WHERE   Z_Stato_MacroFam__c=FALSE AND
                                                                                Z_Account__c=:acc.Id
                                                                        LIMIT   1];
                    
                    List<Z_Banca_Cliente_Fatturabile__c> listBanca = [  SELECT  id
                                                                        FROM    Z_Banca_Cliente_Fatturabile__c
                                                                        WHERE   Z_Stato_Banca__c=FALSE AND
                                                                                Z_Account__c=:acc.Id
                                                                        LIMIT 1];
                    
                    List<Z_Richiesta_Sconti_GG__c> listRs = ( RichSconti ? [SELECT  id, Z_Canale_Vendita__c
                                                                            FROM    Z_Richiesta_Sconti_GG__c
                                                                            WHERE   Z_Processata__c=FALSE AND
                                                                                    Z_AccountId__c=:acc.Id
                                                                            LIMIT   1] :
                                                            new List<Z_Richiesta_Sconti_GG__c>()
                    );
                    
                    //Valorizzo Campo Canale di vendita su Richiesta Sconto solo se esiste una richiesta
                    if(RichSconti ){
                        setCanaleVendita(acc, listDestMerce, listRs );
                    }
                    
                    String reason = 'Il cliente non può essere approvato perché \n';
                    boolean isToApprove= false;
                    
                    if(listDestMerce.isEmpty()){
                        reason +=' NON esiste alcuna destinazione merce da validare \n';
                    }else {
                        if (!RichSconti){
                            isToApprove = true;
                        }
                    }
                    
                    if(!isToApprove){
                        if(listMacroFam.isEmpty()){
                            reason +=' NON esiste alcuna macrofamiglia da validare \n';
                        }else{
                            
                            if (!RichSconti){
                                isToApprove = true;
                            }
                        }
                    }
                    
                    if(!isToApprove){
                        if(listBanca.isEmpty()){
                            reason +=' NON esiste alcuna banca da validare \n';
                        }else{
                            if(!RichSconti){
                                isToApprove = true;
                            }
                        }
                    }
                    
                    if(!isToApprove){
                        if(listRs.isEmpty()){
                            reason +=' NON esiste alcuna Richiesta Sconto da approvare \n';
                        }else{
                            //29/11/2022:ABorsani:added condition acc.Z_Tipo_Variazione_in_WEA__c == Cost.operWEA_NewAccWithDisc
                            //                  BICSWT-1354: WEA - NUOVA DUE DILIGENCE
                            if( RichSconti ||
                                acc.Z_Tipo_Variazione_in_WEA__c == 'Variazione Anagrafica/Condizione Pagamento/Sconti' ||
                                acc.Z_Tipo_Variazione_in_WEA__c == Cost.operWEA_NewAccWithDisc){
                                isToApprove = true;
                            }
                        }
                    }
                    
                    // Se esiste una Richiesta Sconto da approvare allora chiamo il metodo che determina
                    // Quali MKO devono essere coinvolti nel flusso di approvazione
                    if(!listRs.isEmpty()){
                        setMkoApprover(listRs[0].id, acc);
                    }
                    
                    // Verifica indirizzo di fatturazione Obbligatorio solo in caso di creazione destinazione
                    if(acc.Z_Flag_Indirizzo_Fatturazione__c){
                        //if(acc.BillingCountry == 'IT'  && (acc.Z_Ragione_Sociale_Fatturazione__c == null || acc.Z_Partita_IVA_Fatturazione__c == null || acc.Z_Localita_Fatturazione__c == null || acc.Z_Provincia_Fatturazione__c == null || acc.Z_Indirizzo_Fatturazione__c == null || acc.Z_CAP_Fatturazione__c == null)){
                        
                        // Modifica Roberto: 28/10/2014 per gestione San Marino
                        if( setNazione.Contains(accNaz)  &&
                                (acc.Z_Ragione_Sociale_Fatturazione__c == null || acc.Z_Partita_IVA_Fatturazione__c == null ||
                                        acc.Z_Localita_Fatturazione__c == null || acc.Z_Provincia_Fatturazione__c == null ||
                                        acc.Z_Indirizzo_Fatturazione__c == null || acc.Z_CAP_Fatturazione__c == null
                                )
                        ){
                            if(!isToApprove){
                                reason +=' Dati mancanti in INDIRIZZO FATTURAZIONE \n';
                            }else{
                                reason = 'Il cliente non può essere approvato a causa di INDIRIZZO FATTURAZIONE incompleto';
                            }
                            isToApprove = false;
                        }
                    }
                    
                    //11/02/2013:ABorsani: controllo stato validazione indirizzo
                    //if(acc.BillingCountry == 'IT' && (acc.ADSF__Validation_Status__c==Cost.ASDF_Addr_NotValidated || acc.ADSF__Validation_Status__c==null)){
                    // Modifica Roberto: 28/10/2014 per gestione San Marino
                    if(setNazione.Contains(accNaz)  && (acc.ADSF__Validation_Status__c==Cost.ASDF_Addr_NotValidated || acc.ADSF__Validation_Status__c==null)){
                        reason += ' L\'indirizzo di fatturazione DEVE essere validato';
                        isToApprove = false;
                    }
                    
                    // Ticket 00022019: Processo Clienti
                    if(setNazione.Contains(accNaz)  && (acc.KYC_FatturatoPotenziale__c <= 0.0 && acc.NumeroDestinzioniTipoOmaggio__c == 0)){
                        reason += ' Il fatturato potenziale DEVE essere maggiore di zero';
                        isToApprove = false;
                    }
                    
                    // Forzatura nel caso di Variazioni Sconti/Listino Estero
                    //if(acc.Z_Tipo_Variazione_in_WEA__c == 'Variazioni Sconti/Listino Estero' && acc.BillingCountry != 'IT')
                    // Modifica Roberto: 28/10/2014 per gestione San Marino
                    if(acc.Z_Tipo_Variazione_in_WEA__c == 'Variazioni Sconti/Listino Estero' && !setNazione.Contains(accNaz)){
                        isToApprove = true;
                    }
                    
                    //27/04/2021:ABorsani:added for Know Your Business Partner
                    if(!acc.KYBP_ValidCheck__c){
                        reason += (String.isNotBlank(reason)?' ':'') + Label.KYBP_NoSendApproval;
                        isToApprove = false;
                    }
                    //
                    
                    //10/11/2021::SLantini::BICSWT-1235 BT4U - In casi di declassifica di una sede, non deve esistere un contatto abilitato a BT4U
                    //lista con i contatti correlati all'account
                    List<Contact> cons = [SELECT    id
                                            FROM    Contact
                                            WHERE   Z_Cod_Abilitazione_Web_GG__c != NULL AND
                                                    AccountId =: acc.id];
                    
                    //Lista con le destinazioni merce esic correlate
                    List<Z_Destinazioni_Merce__c> dest = [SELECT    id
                                                            FROM    Z_Destinazioni_Merce__c
                                                            WHERE   Z_Stato_DestMerce__c = FALSE AND
                                                                    Z_Operazione_WEA__c LIKE '04%' AND
                                                                    Account__c =: acc.id];
                    //se trovo riscontro stampo l'errore
                    if(!cons.isEmpty() && !dest.isEmpty()){
                        reason +='NON è possibile continuare, si sta richiedendo la declassifica di un cliente con utenti B4B attivi \n';
                        
                        List<GroupMember> listGroupMember = [SELECT	Id,UserOrGroupId
                                                            FROM	GroupMember
                                                            WHERE	Group.DeveloperName = 'ApprovazioneClienteMessaging'];
                        Set<Id> listUserId = new Set<Id>();
                        Set<String> setEmail = new Set<String>();
                        List<User> usrs = new List<User>();
                        for(GroupMember myGroupMember : listGroupMember){
                            listUserId.add(myGroupMember.UserOrGroupId);
                        }
                        
                        if(!listUserId.isEmpty()){
                            usrs = [SELECT	Id, Email
									FROM	User
									WHERE	Id IN: listUserId];
                        }
                        
                        for(User myUser : usrs){
                            setEmail.add(myUser.Email);
                        }
                        
                        List<String> listEmail = new List<String>(setEmail);
                        
                        Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
                        message.toAddresses     =   new List<String>(listEmail);
                        message.optOutPolicy    =   'FILTER';
                        message.subject         =   'Richiesta declassifica di un cliente con utenti B4B attivi';
                        message.plainTextBody   =   'si sta richiedendo la declassifica di un cliente con utenti B4B attivi, '+
                                'verificare il cliente '+acc.name+', ed informare la segretaria dell\'operazione eseguita.';
                        Messaging.SingleEmailMessage[] messages = new List<Messaging.SingleEmailMessage> {message};
                        Messaging.sendEmail(messages);
                    }
                    //
                    
                    if(!isToApprove){
                        return reason;
                    }else{
                        //27/02/2013:ABorsani: controllo autore invio processo approvazione
                        UserPermission__c up = UserPermission__c.getInstance();
                        
                        if(up!=null){
                            
                            // Roberto 04/08/2020 il controllo deve essere valido solo per Itaia
                            if(setNazione.Contains(accNaz)) {
                                acc = AccountHandler.checkAreaAmmWEA(acc); //LATRAP
                                if(String.isBlank(acc.ApprovatoreAreaAmministrazione__c) ){
                                    return 'Approvatore non trovato per l\'area amministrazione selezionata';
                                }
                            }
                            
                            //01/08/2022:ABorsani:added for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
                            if(setNazione.Contains(accNaz)) {
                                
                                String retVal = checkDestMerceApprov(acc);
                                if(String.isNotBlank(retVal)){
                                    return retVal;
                                }
                            }
                            //
                            
                            Set<Id> setIdRole= new Set<Id>();
                            
                            // Modifica Roberto: 28/10/2014 per gestione San Marino
                            //if(acc.BillingCountry=='IT' && up.Ruoli_WEA_IT__c!=null)
                            if(setNazione.Contains(accNaz) && up.Ruoli_WEA_IT__c!=null){
                                recuperaRuoli(up.Ruoli_WEA_IT__c, setIdRole);
                            }
                            
                            // Modifica Roberto: 28/10/2014 per gestione San Marino
                            // if(acc.BillingCountry!='IT' && up.Ruoli_WEA_Estero__c!=null)
                            if(!setNazione.Contains(accNaz) && up.Ruoli_WEA_Estero__c!=null){
                                recuperaRuoli(up.Ruoli_WEA_Estero__c, setIdRole);
                            }
                            
                            //Se il custom setting possiede il flag oppure appartiene a un ruolo specifico,
                            // sia avvia il processo di approvazione
                            //if((acc.BillingCountry=='IT' && up.Anagrafica_WEA_IT__c) || (acc.BillingCountry!='IT' && up.Anagrafica_WEA_Estero__c)
                            // Modifica Roberto: 28/10/2014 per gestione San Marino
                            if( (setNazione.Contains(accNaz) && up.Anagrafica_WEA_IT__c) ||
                                    (!setNazione.Contains(accNaz) && up.Anagrafica_WEA_Estero__c) ||
                                    setIdRole.contains(userInfo.getUserRoleId())
                            ){
                                
                                //03/08/2022:ABorsani:added for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
                                acc.FaseWEA__c          = Cost.faseWEA_start;
                                acc.CondizPagamMsg__c   = null;
                                acc.OriginalAccountName__c = acc.Name;
                                //
                                
                                update acc;
                                Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
                                req.setObjectId(acc.Id);
                                Approval.process(req);
                                return '';
                            }else{
                                return 'Utente NON abilitato ad eseguire l\'operazione';
                            }
                        } else {
                            return 'Utente NON abilitato ad eseguire l\'operazione';
                        }
                    }
                } else {
                    return 'Partita Iva o Codice Fiscale sono obbligatori';
                } // if (piva || cdf )
            
            } //if(!acc.Z_WEA_Avviato__c)
            
            else{ return 'Il cliente è già stato sottoposto ad approvazione. '+
                    'Attendere l\'esito della richiesta da parte degli approvatori designati.';
            }
        
        }catch (DMLException e) {
            
            String errMsg = e.getMessage();
            System.debug('errore ' + errMsg);
            
            Integer occurence;
            String excPrefix = 'FIELD_CUSTOM_VALIDATION_EXCEPTION';
            
            if (errMsg.contains(excPrefix)){
                
                System.debug('errore con '+excPrefix);
                
                if(errMsg.startsWith(excPrefix)){
                    occurence   = errMsg.indexOf(excPrefix+',') + 34;
                    errMsg      = errMsg.mid(occurence, errMsg.length());
                    System.debug('errMsg 1 ' + errMsg);
                    
                    occurence   = errMsg.lastIndexOf(':');
                    errMsg      = errMsg.mid(0, occurence);
                    System.debug('errMsg 2 ' + errMsg);
                } else {
                    
                    errMsg      = errMsg.split(excPrefix)[1];
                    errMsg      = errMsg.substring(1,errMsg.length());
                }
                
                System.debug('errMsg 2 ' + errMsg);
            
            }else {
                System.debug('errMsg else ' + errMsg);
            }
            
            throw new AuraHandledException(errMsg);
        }
    }
    
    public static void setCanaleVendita ( Account acc, list<Z_Destinazioni_Merce__c> dm , list<Z_Richiesta_Sconti_GG__c> rs) {
        
        if (!rs.IsEmpty() ) {
            
            // Verifico se c'è una destinazione merce da approvare e 
            // recupero il canale di vendita definito, se non fosse
            // viene attribuito il canale NC
            List< ConversioneCanaleDiVendita__c > lCanVend = ConversioneCanaleDiVendita__c.getall().values();
            
            if(!dm.IsEmpty()){
                
                for( ConversioneCanaleDiVendita__c lcv : lCanVend) {
                    if(lcv.Name == dm[0].Z_DM_TIPO_CLIENTE__c){
                        rs[0].Z_Canale_Vendita__c = lcv.Z_Canale_di_Vendita__c;
                    }
                }
            
            }else {
                List<Z_Scontistica_GG__c> scgg = [SELECT	id, Z_Canale_Vendita__c
													FROM    Z_Scontistica_GG__c
													WHERE   Z_RichSco__c = :rs[0].id
													LIMIT   1];
                rs[0].Z_Canale_Vendita__c = scgg[0].Z_Canale_Vendita__c;
            }
            
            // Aggiorno la richiesta Sconti
            update rs;
            
            // Aggiorno il campo Canale di Vendita sul cliente
            acc.Z_Canale__c = rs[0].Z_Canale_Vendita__c;
            update acc;
        }
    }
    
    public static void recuperaRuoli(String ruoli, Set<Id> setIdRole){
        List<String> listRole = new List<String>();
        
        for(String val : ruoli.split(',')){
            listRole.add(val.trim());
        }
        
        if(!listRole.isEmpty()){
            for(UserRole ur: [SELECT    Id
								FROM    UserRole
								WHERE   name IN :listRole]){
                setIdRole.add(ur.Id);
            }
        }
    }
    
    static void clearMkoApprover(Account acc) {
        
        SObject sobjAcc = (SObject) acc;
        
        //03/02/2023:ABorsani:replaced for BIC - Richieste SCONTI
        //for(integer j=1 ; j < 9 ; j++){
        for(integer j=1 ; j < 10 ; j++){
        //
            sobjAcc.put('Z_AppMKO_' + j + '__c', null);
        }
    }
    
    static boolean setMkoApprover(id idRs, Account acc) {
        
        Id idMfa_prec,idMfa;
        
        Set<Id> setIdMko = new Set<Id>();
        Integer counter = 0 ;
        boolean retval = false;
        
        sobject sobjAcc = (Sobject)acc;
        
        List<Z_Scontistica_GG__c> listScGG = [  SELECT      Z_Prodotto__r.Z_MKO_Dedicato__c
												FROM        Z_Scontistica_GG__c
												WHERE       Z_Da_Approvare__c = TRUE AND
															Z_RichSco__r.Id = :idRs
												ORDER BY    Z_Prodotto__c ];
        
        if (!listScGG.isEmpty()) {
            retval = true;
            
            for (Z_Scontistica_GG__c scGG :listScGG){
                setIdMko.Add(scGG.Z_Prodotto__r.Z_MKO_Dedicato__c);
            }
            
            // Scorro Il set con tutti gli id degli MKO da riportare su Account
            system.debug('BOBH2O - ' + setIdMko );
            
            for(Id idMko :setIdMko){
                counter++;
                sobjAcc.put('Z_AppMKO_' + counter + '__c', idMko);
            }
        }
        return retval;
    }
    
    //01/08/2022:ABorsani:added for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
    public static String checkDestMerceApprov(Account acc){
        
        String debugPrefix = '### '+CLASS_NAME+'.checkDestMerceApprov ';
        
        String retVal = '';
        
        //28/11/2022:ABorsani:excluding declassifica to let the treatment of more actions within the same request
        //                      BICSWT-1354 WEA - NUOVA DUE DILIGENCE
        List<Z_Destinazioni_Merce__c> listDM = [SELECT  id, Z_DM_TIPO_CLIENTE__c
												FROM    Z_Destinazioni_Merce__c
												WHERE   Z_Stato_DestMerce__c = FALSE AND
														Account__c =: acc.id AND
                                                        Z_Operazione_WEA__c!=:Cost.destMerce_operazDeclass];
        
        if(!listDM.isEmpty()){
            
            Set<String> setTipoAcc = new Set<String>(),
                    setAreaAcc = new Set<String>();
            
            for(Z_Destinazioni_Merce__c dm: listDM){
                
                setTipoAcc.add(dm.Z_DM_TIPO_CLIENTE__c);
            }
            
            setAreaAcc.add(acc.Z_MacroArea__c);
            
            if(listDM.size()>1){
                retVal = 'Specificare per l\'approvazione una sola destinazione merce eSic';
            }else{
                
                acc.ApprovTipoClienteDM__c  = null;
                acc.TipoClienteDestMerce__c = null;
                
                checkWEAAccOwner(acc);
                
                if(acc.ApprovTipoClienteDM__c==null){
                    //Check WEA approvers based on their macroarea
                    
                    Map<String, Map<String, List<WEARespCli__mdt>>> mapTipoCliArea = new Map<String, Map<String, List<WEARespCli__mdt>>>();
                    
                    if(!setTipoAcc.isEmpty() || !setAreaAcc.isEmpty()){
                        
                        //Retrieving approvers for tipo cliente-area
                        retrieveListDMApprovers(setTipoAcc, setAreaAcc, mapTipoCliArea);
                    }
                    
                    Map<String, List<WEARespCli__mdt>> mapAreaApprov;
                    
                    String errMessage   = Account.ApprovTipoClienteDM__c.getDescribe().getLabel()+ ' non identificato. '+
                            'Contattare l\'amministratore del sistema',
                            keyTipoCli  = listDM[0].Z_DM_TIPO_CLIENTE__c;
                    
                    if(mapTipoCliArea.containsKey(keyTipoCli)) {
                        
                        mapAreaApprov = mapTipoCliArea.get(keyTipoCli);
                        
                        system.debug(debugPrefix+'mapAreaApprov.containsKey(acc.Z_MacroArea__c) '+
                                mapAreaApprov.containsKey(acc.Z_MacroArea__c));
                        
                        if (mapAreaApprov.containsKey(acc.Z_MacroArea__c)) {
                            
                            initApproverTipoCliArea(mapAreaApprov, acc.Z_MacroArea__c, acc);
                        } else {
                            
                            system.debug(debugPrefix+'mapAreaApprov.containsKey(null) '+
                                    mapAreaApprov.containsKey(null));
                            if (mapAreaApprov.containsKey(null)) {
                                
                                initApproverTipoCliArea(mapAreaApprov, null, acc);
                            } else {
                                initCampiTipoCLiDM(acc, keyTipoCli);
                            }
                        }
                    }else{
                        initCampiTipoCLiDM(acc, keyTipoCli);
                    }
                }
            }
        }else{
            initCampiTipoCLiDM(acc, null);
        }
        
        return retVal;
    }
    
    static void retrieveListDMApprovers(Set<String> setTipoAcc, Set<String> setAreaAcc,
            Map<String, Map<String, List<WEARespCli__mdt>>> mapTipoCliArea) {
        
        system.debug('### '+CLASS_NAME+'. retrieveListDMApprovers '+
                'setTipoAcc '+setTipoAcc+' - setAreaAcc '+setAreaAcc);
        
        List<WEARespCli__mdt> listWeaRespCliMdt = [ SELECT  Id, IdResp__c, Macroarea__c, TipoCliente__c
													FROM    WEARespCli__mdt
													WHERE   TipoCliente__c IN :setTipoAcc AND
															(MacroArea__c IN :setAreaAcc OR MacroArea__c = NULL) AND
															IdResp__c != NULL];
        
        for (WEARespCli__mdt wearcMdt : listWeaRespCliMdt) {
            Util_Maps.groupObjectBy2Keys(mapTipoCliArea, wearcMdt,
                    wearcMdt.TipoCliente__c, wearcMdt.Macroarea__c);
        }
    }
    
    static void initApproverTipoCliArea(Map<String, List<WEARespCli__mdt>> mapAreaResp, String area, Account acc) {
        
        WEARespCli__mdt tmpRespCli	= mapAreaResp.get(area)[0];
        acc.ApprovTipoClienteDM__c  = tmpRespCli.IdResp__c;
        acc.TipoClienteDestMerce__c = tmpRespCli.TipoCliente__c;
    }
    
    static void initCampiTipoCLiDM(Account acc, String keyTipoCli) {
        system.debug('### '+CLASS_NAME+'.initCampiTipoCLiDM keyTipoCli '+keyTipoCli);
        acc.ApprovTipoClienteDM__c  = null;
        acc.TipoClienteDestMerce__c = keyTipoCli;
    }
    
    /**
    * Checks WEA approvers based on account ownership
    *
    * @param acc: account to be checked
    **/
    static void checkWEAAccOwner(Account acc){
        
        String debugPrefix = '### '+CLASS_NAME+'.checkWEAAccOwner ';
        system.debug(debugPrefix+'START');
        
        List<WEARespCli__mdt> listWRCli = [SELECT   Id, IdResp__c
											FROM    WEARespCli__mdt
											WHERE   AccOwnerId__c= :acc.OwnerId AND
													isActive__c = TRUE];
        
        if(!listWRCli.isEmpty()){
            
            system.debug(debugPrefix+'listWRCli '+listWRCli);
            acc.ApprovTipoClienteDM__c  = listWRCli[0].IdResp__c;
            acc.TipoClienteDestMerce__c = null;
        }
        
        system.debug(debugPrefix+'END');
    }
    //
}