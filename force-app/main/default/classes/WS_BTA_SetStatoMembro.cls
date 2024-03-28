/**
*   Autore:         Roberto Dell'Acqua  
*   Data creazione: 01/10/2014
*   Descrizione:    Cambia stato al partecipante ad un corso o lo crea se questo non era 
*                   stato precedentemente invitato.
*   Modifica:       10/02/2015 per gestione iscrizione Lead 
*                   13/04/2015 per gestione QrCode e Codice Partecipante
*   Note:           La variabile IdContact contiene o ID CONTATTO o ID LEAD. Non è stata rinominata per evitare 
*                   la ridistribuzione del WS    
*   Classe di Test: Test_WS_BTA          
**/
global class WS_BTA_SetStatoMembro {
        
        static boolean newMember;
        
        webservice static Response updateMemberCampaign(String IdCorso, String IdContact, String Status, Integer PuntiQ ){
        
        Error err = new Error();
        DatiCm datiCm = new DatiCm();
        Response res = new Response(err, datiCm);
        newMember = false;
        String idType ;
        Set<String> setConId = new Set<String>();
        Set<String> setLeaId = new Set<String>();
        
        Savepoint sp;
        try{
            /*system.debug('$$$ IdCorso '+ IdCorso);
            system.debug('$$$ IdContact '+ IdContact);
            system.debug('$$$ Stsatus '+ Status);
            */  
            boolean updcM = false;
            
            /* Imposto a zero il punteggio se passato come null */
           if (PuntiQ == null)
           		PuntiQ = 0;
                        
            if(String.isNotBlank(IdCorso)){ //Verifico la possibilità di aggiornamento dell'impianto
                system.debug('WS_BAT : Corso NON NULLO');
                if (String.isNotBlank(IdContact)) {
                    system.debug('WS_BAT : Contatto NON NULLO');    
                    if (string.isNotBlank(Status)) {
                        system.debug('WS_BAT : Stato NON NULLO');
                        // Verifico Esistenza del corso e che sia Aperto
                        Campaign recCrs = recuperaCorso(IdCorso, err);
                        if(recCrs==null) {
                            system.debug('WS_BAT : DOPO recuperaCorso ritorno NULLO');
                            return res;
                        }
                        
                        // Verifica se IdContact é un ID SF e se é un ID Contatto o Prospect
                        checkIdSF(IdContact, err, setConId, setLeaId ) ;
                        
                        if (!setConId.IsEmpty()) {
                            // Verifico Esistenza dell'utente e che sia Attivo
                            Contact recCnt = recuperaContatto(IdContact, err);
                            if(recCnt==null) {
                                system.debug('WS_BAT : DOPO recuperaCoontatto ritorno NULLO');
                                return res;
                            } else {
                                idType = 'CNT';
                            }
                        } else {
                            if (!setLeaId.IsEmpty()) {
                                // Verifico Esistenza dell'utente e che sia Attivo
                                Lead recLea = recuperaLead(IdContact, err);
                                if(recLea==null) {
                                    system.debug('WS_BAT : DOPO recuperaLead ritorno NULLO');
                                    return res;
                                }else {
                                    idType = 'LEA';
                                }
                            }   
                        }
                            
                        if(idType != null) {
                            /* Recupero il record Membro Campagna 
                                per eseguire Update dello Stato */
                            CampaignMember cM = recuperaCm(idCorso, IdContact, err, idType, PuntiQ );
                            
                            if (cM == null) {
                                system.debug('WS_BAT : DOPO recuperaCm ritorno NULLO');
                                return res;
                            }
                            if(!newMember) {
                            	// Modifica 06/04/2017
                            	// Se la campagna non è di tipi Corso Formazione, non
                            	// vengono effettuati i controlli
                            	//
                            	if (recCrs.Type != 'Corso di Formazione' ) {
                            		updcM = true;
                            	} else {
	                                /* Verifica Compatibilità Passaggio di Stato */
	                                system.debug('WS_BAT : Non è un nuovo membro -> Stato del membro=' + cM.Status);
	                                if (cM.Status == 'Invitato') {
	                                    system.debug('WS_BAT : Stato INVITATO');
	                                    /* Gli stati possibili sono: Iscrizione/Declinato/Waiting List */
	                                    if (Status == 'Declinato' || Status == 'Iscrizione' || Status == 'Waiting List') {
	                                        system.debug('WS_BAT : Stato INVITATO - Impostato Nuovo che può essere DECLINATO/ISCRIZIONE/WAITINGLIST');
	                                        updcM = true;
	                                    }
	                                } else if (cM.Status == 'Iscrizione')  {
	                                    system.debug('WS_BAT : Stato ISCRIZIONE');
	                                    /* Gli stati ammessi sono: Disiscrizione 
	                                     20/03/2007 Roberto Modifica per gestire il ritorno dello stato
	                                     Pasrtecipato per il la campagna TiraCanestro
	                                    */
	                                    if (Status == 'Disiscrizione' || Status == 'Partecipato' || Status == 'Partecipazione') {
	                                        system.debug('WS_BAT : Stato POSSIBILE DISISCRIZIONE e PARTECIAPTO');
	                                        updcM = true;
	                                    }
	                                } else if (cM.Status == 'Disiscrizione') {
	                                    system.debug('WS_BAT : Stato ISCRIZIONE');
	                                    /* Gli stati ammessi sono: Iscrizione */
	                                    if (Status == 'Iscrizione') {
	                                        system.debug('WS_BAT : Stato POSSIBILE ISCRIZIONE');
	                                        updcM = true;
	                                    }
	                                } else if (cM.Status == 'Waiting List')  {
	                                    system.debug('WS_BAT : Stato WAITING LIST');
	                                    /* Gli stati Ammessi sono: Iscrizione/Disicrizione/Declina */
	                                    if (Status == 'Iscrizione' || Status == 'Disicrizione') {
	                                        system.debug('WS_BAT : Stato possibile ISCRIZIONE/Disiscrizione');
	                                        updcM = true;
	                                    }
	                                }
                            	}    
                                /* Se UpdcM é true eseguo update */
                                if ( updcM ) { 
                                    system.debug('WS_BAT : UPDATE CAMPAIGN MEMBER');
                                    cM.Status = Status;
                                    cM.Z_Punteggio_Quiz__c = PuntiQ;
                                    update cM;
                                    
                                    // Popolamento dati di output
                                    restituisciDatiCm(cM, datiCm, err, idType);
                                } else {
                                    system.debug('WS_BAT : PASSAGGIO STATO NON COMPATIBILE');
                                    err.setMsg('7', 'Passaggio di stato non possibile per Incompatibilità. Stato Originale: ' + cM.Status + ' Nuovo Stato = ' + Status);
                                    return res;
                                }
                            } else {
                                // Popolamento dati di output
                                restituisciDatiCm(cM, datiCm, err, idType);
                            } //if(!newMember)
                        } //if(idType != null)  
                    } //if (string.isNotBlank(Status))              
                } // endif if (String.isNotBlank(IdContact))
            } // endif if(String.isNotBlank(IdCorso))                           
        }catch(Exception e){
            
            system.debug('$$$ exception '+e);
            err.setMsg('-1', Cost.WS_Error_DB+': '+e);
            
            if(sp!=null)
                Database.rollback(sp);
        }
        return res;
    }
    
    // Verifico che tipo di ID viene passato, Contatto o Prospect
    static void checkIdSF ( string idrec, Error err, Set<String> setConId, Set<String> setLeaId) {
        sObject sObj;
        Id tmpId;
                    
        try{
            
            tmpId = (Id) idrec;
            sObj = tmpId.getSObjectType().newSObject();
                        
            if(sObj instanceof Contact) //L'id fa riferimento ad un contatto
                setConId.add(tmpId);
            else
                if(sObj instanceof Lead)    //L'id fa riferimento ad un lead
                    setLeaId.add(tmpId);
                else
                    //Tipo di dato non previsto
                    err.setMsg('10','ID SF Diverso da Contatto o Prospect');
        }catch(Exception e){
            err.setMsg('9','ID SF non valido');     
        }
    }
    
    // Recupero Membro della Campagna
    static CampaignMember recuperaCm(String idCorso, String IdContact, Error err, String idType, Integer PuntiQ ){
        
        CampaignMember cm;
        string slqQuery = 'select CampaignMember.CampaignId,'+
                                  'CampaignMember.ContactId,'+
                                  'CampaignMember.LeadId,'+  
                                  'CampaignMember.Status,'+
                                  'CampaignMember.Z_QrCode_BarCode__c,'+
                                  'CampaignMember.Z_Codice_Partecipante__c, '+
                                  'CampaignMember.Z_Punteggio_Quiz__c '+
                             'from CampaignMember '+
                             'where CampaignId= :IdCorso '+
                             ( idType == 'CNT' ? ' and ContactId= :IdContact' : 'and LeadId = :IdContact') ;

        

        List<CampaignMember> listCm = database.query(slqQuery);                       
                                 
        if(listCm.isEmpty()) {
            //err.setMsg('1', 'Membro Camapagna Non trovato');
            // Se il contatto non esiste lo creo
            newMember = true;
            cm = creaMembro( idCorso, IdContact, idType, PuntiQ) ;
        } else {
            newMember = false;
            cm=listCm[0];
        } // endif isEmpty
        return cm;
    }
    
    //Creo il membri campagna se non è presente 
    static CampaignMember creaMembro(String idCorso, String IdContact, String idType, Integer PuntiQ ){
        
        Campaign cmp = [SELECT Id, Type FROM Campaign WHERE Id =: idCorso];

        CampaignMember cMem = new CampaignMember();
        
        cMem.CampaignId = idCorso;
        cMem.Status = 'Iscrizione';
        cMem.Z_Punteggio_Quiz__c = PuntiQ;

        if(cmp.Type == 'Corso di Formazione'){
            cMem.Z_EV_Origine__c = 'IAM';
        }
        
        if ( idType == 'CNT') 
            cMem.ContactId = IdContact;
        else    
            cMem.LeadId = IdContact;
            
        insert cMem;
        
        return  cMem;   
    }
    
    //Verifica la validità dell'utente
    static Contact recuperaContatto(String IdContact, Error err){
        
        Contact cnt;
        List<Contact> listCnt = [select id, Z_Stato_Nominativo__c from Contact where id=:IdContact]; 
                                 
        if(listCnt.isEmpty()) {
            err.setMsg('2', 'Contatto non trovato');
        } else {
            if(listCnt[0].Z_Stato_Nominativo__c == Cost.cliNonAttivo ){
                //Utente Non Attivo
                err.setMsg('3', 'Utente NON ATTIVO');
            } else {
                    cnt=listCnt[0];
                } // endif Utente Attivo
            } // endif Lista Utenti Vuota 
        return  cnt;    
    }
    
    //Verifica la validità del lead
    static Lead recuperaLead(String IdContact, Error err){
        
        Lead lea;
        List<Lead> listLea = [select id from Lead where id=:IdContact]; 
                                 
        if(listLea.isEmpty()) 
            err.setMsg('12', 'Lead non trovato');
        else
            lea=listLea[0];
 
        return  lea;    
    }
    
    
    //Verifica la validità del corso
    static Campaign recuperaCorso(String IdCorso, Error err){
        
        Campaign crs;
        List<Campaign> listCrs = [select id, Status , Type
                                    from Campaign
                                   where id=:IdCorso ];
        if(listCrs.isEmpty()) {
            err.setMsg('4', 'Corso non trovato');
        } else {
        	// Roberto 03/05/2017 
        	// Commentato per permettere l'aggiornamento dello stato del Campaign 
        	// member in modo massivo quando un corso è chiuso
        	//
            //if(listCrs[0].Status =='Chiuso'){
                //Corso Chiuso Non permetto nessuna aggiornamento
            //    err.setMsg('5', 'Corso Chiuso - Nessun Aggiornamento Possibile');
            //} else {
                crs=listCrs[0];
            //}       
        }
        
        return crs;
    }

    
    static void restituisciDatiCm(CampaignMember cM,  DatiCm datiCm, Error err, String idType){
    
        datiCm.ID_Corso_SF = cM.CampaignId;
        datiCm.ID_Contatto_SF = idType == 'CNT' ? cM.ContactId : cM.LeadId;
        datiCm.Stato = cM.Status;
        datiCm.QrCode = cM.Z_QrCode_BarCode__c;
        datiCm.CodePart = cM.Z_Codice_Partecipante__c; 
        err.setMsg('0', Cost.WS_Valid_Code);    
        
        system.debug('WS_BAT Restituisci DatiCm CorsoID ' + cM.CampaignId);     
        system.debug('WS_BAT Restituisci DatiCm ID_Contatto_SF ' + cM.ContactId);
        system.debug('WS_BAT Restituisci DatiCm datiCM.Stato ' + cM.Status);
        system.debug('WS_BAT Restituisci DatiCm datiCm.QrCode ' + datiCm.QrCode );
        system.debug('WS_BAT Restituisci DatiCm datiCm.CodePart ' + datiCm.CodePart );
    }
    
    global class Response {
        
        webservice Error err;
        webservice DatiCm datiCm;
        
        public Response(Error err, DatiCm datiCm)
        {
            this.err    = err;
            this.datiCm = datiCm;
        }
    }
    
   
    global class DatiCm{
        
        webservice String ID_Corso_SF;
        webservice String ID_Contatto_SF;
        webservice String Stato;
        webservice String QrCode;
        webservice String CodePart;

    }

    global class Error {
        
        webservice String code;
        webservice String description;
        
        public void setMsg(String code, String description){
            
            this.code = code;
            this.description = description;
        }
    }
}