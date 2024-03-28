/**
*   Autore:         	Ramona Tocchella
*   Data creazione: 	17/11/2016
*   Descrizione:    	Aggiorna i campi: Data Ultima Registrazione, Tienimi Aggiornato o 
*						crea il campiagn member se questo non era già presente nell'elenco dei membri campagna
*   				
*	Valori in input:	IdCampagna, IdContatto, Z_RP_DataUltimoAcq__c, Z_RP_TienimiAgg__c
*
*   Note:           	La variabile IdContact contiene o ID CONTATTO o ID LEAD. 
*
*   Classe di Test:     Test_WS_MyBT_SetRegProd
*/


global class WS_MyBT_SetRegProd {
        
        static boolean newMember;
        
        webservice static Response updateMemberCampaign(String IdCamp, String IdContact, Boolean FlagAgg){
        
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
            
            //Verifico che esista quella campagna            
            if(String.isNotBlank(IdCamp)){ 
            	system.debug('************** : if(String.isNotBlank(IdCamp)');
            	
                //Verifico che IdContatto o IdLead non sia nullo
                if (String.isNotBlank(IdContact)) {
                        system.debug('************** : if (String.isNotBlank(IdContact)');
                        // Verifico Esistenza del corso e che sia Aperto
                        Campaign recCrs = recuperaCorso(IdCamp, err);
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
                            CampaignMember cM = recuperaCm(IdCamp, IdContact, err, idType );
                            
                            if (cM == null) {
                                system.debug('WS_BAT : DOPO recuperaCm ritorno NULLO');
                                return res;
                            }
                            //se non è un nuovo campaign member
                            if(!newMember) {

                                    system.debug('WS_BAT : UPDATE CAMPAIGN MEMBER');
                                    system.debug('cM.Z_RP_NReg__c' + cM.Z_RP_NReg__c);
                                    
                                    cM.Z_RP_DataUltimoAcq__c = System.now();
                                    cM.Z_RP_TienimiAgg__c = FlagAgg;
                                    system.debug('***** cM.Z_RP_NReg__c 11111' + cM.Z_RP_NReg__c);
                                    cM.Z_RP_NReg__c = cM.Z_RP_NReg__c + 1;
                                     system.debug('***** cM.Z_RP_NReg__c 2' + cM.Z_RP_NReg__c);
                                    update cM;
                                       
                                    // Popolamento dati di output
                                    restituisciDatiCm(cM, datiCm, err, idType);
                                
                            } // è un nuovo membro campagna
                            else {
									cM.Z_RP_DataUltimoAcq__c = System.now();
                                    cM.Z_RP_TienimiAgg__c = FlagAgg;
                                    cM.Z_RP_DataPrimoAcq__c = System.now();
                                    system.debug('***** cM.Z_RP_NReg__c up1' + cM.Z_RP_NReg__c);
                                    cM.Z_RP_NReg__c = 1;
                                    system.debug('***** cM.Z_RP_NReg__c up2' + cM.Z_RP_NReg__c);
                                    update cM;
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
    static CampaignMember recuperaCm(String IdCamp, String IdContact, Error err, String idType ){
        
        system.debug('********* sono in recuperaCm');
        CampaignMember cm;
        string slqQuery = 'select CampaignMember.CampaignId,'+
                                  'CampaignMember.ContactId,'+
                                  'CampaignMember.LeadId,'+
                                  'CampaignMember.Z_RP_DataUltimoAcq__c,'+
                                  'CampaignMember.Z_RP_NReg__c,' +
                                  'CampaignMember.Z_RP_TienimiAgg__c '+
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
            cm = creaMembro( IdCamp, IdContact, idType) ;
        } else {
            newMember = false;
            cm=listCm[0];
        } // endif isEmpty
        system.debug('********* esco recuperaCm' + cm);
        return cm;
    }
    
    //Creo il membri campagna se non è presente 
    global static CampaignMember creaMembro(String IdCamp, String IdContact, String idType ){
        
        CampaignMember cMem = new CampaignMember();
        
        cMem.CampaignId = IdCamp;
        cMem.Status = 'Acquistato';
        cMem.Z_EV_Origine__c = 'IAM';
        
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
    global static Lead recuperaLead(String IdContact, Error err){		//Lead è collegato all'account
        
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
            err.setMsg('4', 'Campagna non trovata');
        } else {
            if(listCrs[0].Status =='Chiuso'){
                //Corso Chiuso Non permetto nessuna aggiornamento
                err.setMsg('5', 'Campagna Chiusa - Nessun Aggiornamento Possibile');
            } else {
                crs=listCrs[0];
            }       
        }
        
        return crs;
    }

    
    static void restituisciDatiCm(CampaignMember cM,  DatiCm datiCm, Error err, String idType){
    
        datiCm.ID_Corso_SF = cM.CampaignId;
        datiCm.ID_Contatto_SF = idType == 'CNT' ? cM.ContactId : cM.LeadId;

		date DataOdierna = date.today();
		
        //datiCm.NReg = cM.Z_RP_NReg__c;
        
        datiCm.FlagAgg = cM.Z_RP_TienimiAgg__c;
         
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
        
        webservice String 	ID_Corso_SF;
        webservice String 	ID_Contatto_SF;
        webservice Boolean 	FlagAgg;
        //webservice Decimal 	NReg;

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