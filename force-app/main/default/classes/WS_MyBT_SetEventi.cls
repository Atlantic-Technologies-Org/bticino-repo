/**
*   Autore:             Ramona Tocchella  
*   Data creazione:     21/03/2017
*   Modifica:           Ramona Tocchella - Inserimento CellEventi 31/07/20
*   Descrizione:        WS creato per la gestione dei memmbri campagna durante gli eventi Bticino.
*                       Aggiorna il campo Stato, data evento, luogo evento, Flag tienimi aggiornato,numero partecipanti o 
*                       crea il campiagn member se questo non era già presente nell'elenco dei membri campagna
*                   
*   Valori in input:    IdCampagna, IdContatto, Stato, DataEvento, LuogoEvento, FalgTienimiAgg, NumPartecipanti, CellEventi

*   Note:               La variabile IdContact contiene o ID CONTATTO o ID LEAD. 
*
*   Classe di Test:     Test_WS_MyBT_SetEventi  
**/
global class WS_MyBT_SetEventi {
        
        static boolean newMember;
        
        webservice static Response updateMemberCampaign(String IdPromo, String IdContact, String Stato, Date DataEv, String LuogoEv, Boolean FlagAgg, String NumPart, String CellEventi){
        
        Error err = new Error();
        DatiCm datiCm = new DatiCm();
        Response res = new Response(err, datiCm);
        newMember = false;
        String idType ;
        Set<String> setConId = new Set<String>();
        Set<String> setLeaId = new Set<String>();
        
        Savepoint sp;
        try{
              
            boolean updcM = false;
            
            system.debug('$$$ IdPromo '+ IdPromo+' - IdContact '+IdContact+' - DataEv '+DataEv+
                        ' - LuogoEv '+LuogoEv+' - FlagAgg '+FlagAgg+' - NumPart '+NumPart+' - CellEventi'+CellEventi);
            
            //Verifico che esista quella campagna            
            if(String.isNotBlank(IdPromo)){ 
                system.debug('************** : if(String.isNotBlank(IdCamp)');
                
                //Verifico che IdContatto o IdLead non sia nullo
                if (String.isNotBlank(IdContact)) {
                        system.debug('************** : if (String.isNotBlank(IdContact)');
                        // Verifico Esistenza del corso e che sia Aperto
                        Campaign recCrs = recuperaCorso(IdPromo, err);
                        if(recCrs==null) {
                             system.debug('************** : if(recCrs==null) ');
                            return res;
                        }
                        
                        // Verifica se IdContact é un ID SF e se é un ID Contatto o Prospect
                        checkIdSF(IdContact, err, setConId, setLeaId ) ;
                        
                        if (!setConId.IsEmpty()) {
                            // Verifico Esistenza dell'utente e che sia Attivo
                            Contact recCnt = recuperaContatto(IdContact, err);
                            if(recCnt==null) {
                                system.debug('************** : 1 ');
                                return res;
                            } else {
                                system.debug('************** : 2) ');
                                idType = 'CNT';
                            }
                        } else {
                            if (!setLeaId.IsEmpty()) {
                                // Verifico Esistenza dell'utente e che sia Attivo
                                Lead recLea = recuperaLead(IdContact, err);
                                if(recLea==null) {
                                    return res;
                                }else {
                                    idType = 'LEA';
                                }
                            }   
                        }
                            
                        //Ho trovato o un contatto o un lead    
                        if(idType != null) {
                            /* Recupero il record Membro Campagna 
                                per eseguire Update dello Stato */
                            CampaignMember cM = recuperaCm(IdPromo, IdContact, err, idType, Stato, DataEv, LuogoEv, FlagAgg, NumPart, CellEventi);
                            
                            if (cM == null) {
                                system.debug('WS_BAT : DOPO recuperaCm ritorno NULLO');
                                return res;
                            }
                            //se non è un nuovo campaign member
                            if(!newMember) {
                                /* Verifica Compatibilità Passaggio di Stato */

                                    system.debug('WS_BAT : UPDATE CAMPAIGN MEMBER' + Stato);
                                    
                                    cM.Z_EV_DataEvento__c = DataEv;
                                    cM.Z_EV_LuogoEvento__c = LuogoEv;
                                    cM.Z_EV_TienimiAgg__c = FlagAgg;
                                    cM.Z_EV_NPart__c = NumPart;
                                    cM.Status = Stato;
                                    cM.CellEventi__c = CellEventi;
                                    
                                    update cM;
                                    
                                    // Popolamento dati di output
                                    restituisciDatiCm(cM, datiCm, err, idType);
                                
                            } // è un nuovo membro campagna
                            else {
                                    //cM.Z_EV_DataEvento__c = DataEv;
                                    //cM.Z_EV_LuogoEvento__c = LuogoEv;
                                    //cM.Z_EV_TienimiAgg__c = FlagAgg;
                                    //cM.Z_EV_NPart__c = NumPart;
                                    //update cM;
                                    
                                    // Popolamento dati di output
                                    restituisciDatiCm(cM, datiCm, err, idType);
                            } //if(!newMember)
                        } //if(idType != null)  
                   // } //if (string.isNotBlank(Status))              
                } // endif if (String.isNotBlank(IdContact))
            } // endif if(String.isNotBlank(IdCamp))                           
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
    static CampaignMember recuperaCm(String IdCamp, String IdContact, Error err, String idType, String Stato, Date DataEv, String LuogoEv, Boolean FlagAgg, String NumPart, String CellEventi ){
        
        system.debug('********* sono in recuperaCm');
        CampaignMember cm;
        string slqQuery = 'select CampaignMember.CampaignId,'+
                                  'CampaignMember.ContactId,'+
                                  'CampaignMember.LeadId,'+
                                  'CampaignMember.Status, '+
                                  'CampaignMember.Z_EV_DataEvento__c, '+
                                  'CampaignMember.Z_EV_LuogoEvento__c, '+
                                  'CampaignMember.Z_EV_TienimiAgg__c, '+
                                  'CampaignMember.Z_EV_NPart__c, '+
                                  'CampaignMember.CellEventi__c '+
                             'from CampaignMember '+
                             'where CampaignId= :IdCamp '+
                             ( idType == 'CNT' ? ' and ContactId= :IdContact' : 'and LeadId = :IdContact') ;

        system.debug('********* metà recuperaCm' + slqQuery); 
        List<CampaignMember> listCm = database.query(slqQuery);                       
          system.debug('********* 111111 metà recuperaCm'); 
        if(listCm.isEmpty()) {
            //err.setMsg('1', 'Membro Camapagna Non trovato');
            // Se il contatto non esiste lo creo
            newMember = true;
            cm = creaMembro( IdCamp, IdContact, idType, Stato, DataEv, LuogoEv, FlagAgg, NumPart, CellEventi ) ;
        } else {
            newMember = false;
            cm=listCm[0];
        } // endif isEmpty
        system.debug('********* esco recuperaCm' + cm);
        return cm;
    }
    
    //Creo il membri campagna se non è presente 
    static CampaignMember creaMembro(String IdCamp, String IdContact, String idType, String Stato, Date DataEv, String LuogoEv, Boolean FlagAgg, String NumPart, String CellEventi ){
        
        CampaignMember cMem = new CampaignMember();
        
        cMem.CampaignId = IdCamp;
        
        system.debug('********* RAMONA STATO' + Stato);
        cMem.Status = Stato;
        cMem.Z_EV_DataEvento__c = DataEv;
        cMem.Z_EV_LuogoEvento__c = LuogoEv;
        cMem.Z_EV_TienimiAgg__c = FlagAgg;
        cMem.Z_EV_NPart__c = NumPart;
        cMem.Z_EV_Origine__c = 'WEB';
        cMem.CellEventi__c = CellEventi;
        
        if (idType == 'CNT') 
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
    static Campaign recuperaCorso(String IdCamp, Error err){
        
        Campaign crs;
        List<Campaign> listCrs = [select id, Status 
                                    from Campaign
                                   where id=:IdCamp ];
        if(listCrs.isEmpty()) {
            err.setMsg('4', 'Promozione non trovata');
        } else {
            if(listCrs[0].Status =='Chiusa'){
                //Promozione Chiusa Non permetto nessuna aggiornamento
                err.setMsg('5', 'Promozione Chiusa - Nessun Aggiornamento Possibile');
            } else {
                crs=listCrs[0];
            }       
        }
        
        return crs;
    }

    
    static void restituisciDatiCm(CampaignMember cM,  DatiCm datiCm, Error err, String idType){
    
        datiCm.ID_Promo_SF = cM.CampaignId;
        datiCm.ID_Contatto_SF = idType == 'CNT' ? cM.ContactId : cM.LeadId;

       
        datiCm.DataEv   = cM.Z_EV_DataEvento__c;
        datiCm.LuogoEv  = cM.Z_EV_LuogoEvento__c;
        datiCm.FlagAgg  = cM.Z_EV_TienimiAgg__c;
        datiCm.NumPart  = cM.Z_EV_NPart__c;
        datiCm.Stato    = cM.Status;
        datiCm.CellEventi = cM.CellEventi__c;
        
        
        err.setMsg('0', Cost.WS_Valid_Code);    
        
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
        
        webservice String   ID_Promo_SF;
        webservice String   ID_Contatto_SF;
        webservice Date     DataEv;
        webservice String   LuogoEv;
        webservice Boolean  FlagAgg;
        webservice String   NumPart;
        webservice String   Stato;
        webservice String   CellEventi;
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