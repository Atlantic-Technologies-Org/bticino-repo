/**
*   Autore:             Ramona Tocchella  
*   Data creazione:     03/05/2017
*   Descrizione:        WS creato per il recupero delle informazioni dei membri campagna durante gli eventi Bticino.
*                   
*   Valori in input:    CodPart
*	Valori in oputput:	IdMembro
*
*   Note:               
*
*   Classe di Test:     Test_WS_DatiCampMember
**/

global class WS_DatiCampMember {
        
        //static boolean newMember;
        
        webservice static Response datiMemberCampaign(String CodPart){
        
        Error err = new Error();
        DatiCm datiCm = new DatiCm();
        Response res = new Response(err, datiCm);
        
        Savepoint sp;
        try{
                system.debug('************** sono nel try');
                
                //verifico che il CodPart non sia nullo   
                if(CodPart != '') {
					CampaignMember cM = recuperaCm(CodPart,err);
                    
                    if (cM == null) {
                    	//non ho trovato alcun CampaignMember con quel codice Partecipante
                        system.debug('WS_BAT : DOPO recuperaCm ritorno NULLO');
                        return res; 
                    }else{
                    	// Popolamento dati di output
                        restituisciDatiCm(cM, datiCm, err);
                    }    
                }//if(CodPart != null)  
                else{
                	
                	//errore perchè non può essere null
                	err.setMsg('-1', 'Specificare tutti i dati input'); 
                } 
                         
        }catch(Exception e){
            
            system.debug('$$$ exception '+e);
            err.setMsg('-1', Cost.WS_Error_DB+': '+e);
            
            if(sp!=null)
                Database.rollback(sp);
        }
        return res;
    }
    
 
    // Recupero Membro della Campagna
    static CampaignMember recuperaCm(String CodPart, Error err){
        
        system.debug('********* sono in recuperaCm');
        CampaignMember cm;
        /* Ricerco il Membro Campagna */
        string slqQuery = 'select CampaignMember.CampaignId,'+
                                  'CampaignMember.ContactId,'+
                                  'CampaignMember.LeadId,'+
                                  'CampaignMember.Status, '+
                                  'CampaignMember.Z_EV_DataEvento__c, '+
                                  'CampaignMember.Z_EV_LuogoEvento__c, '+
                                  'CampaignMember.Z_EV_TienimiAgg__c, '+
                                  'CampaignMember.Z_Codice_Partecipante__c '+
                 			'from CampaignMember '+
                 			'where Z_Codice_Partecipante__c= :CodPart ';

		system.debug('********* query recupero CampMember' + slqQuery); 
            
        List<CampaignMember> listCm = database.query(slqQuery);                       
       	        
        if(listCm.isEmpty()) {
            err.setMsg('1', 'Membro Camapagna Non trovato'); 
        } else {
            //newMember = false;
            cm=listCm[0];
        } // endif isEmpty
        system.debug('********* esco recuperaCm' + cm);   
            
        return cm;
    }

    static void restituisciDatiCm(CampaignMember cM,  DatiCm datiCm, Error err){
    
        datiCm.ID_Promo_SF = cM.CampaignId;
        //datiCm.ID_Contatto_SF = idType == 'CNT' ? cM.ContactId : cM.LeadId;
        datiCm.ID_Contatto = cM.ContactId;
        datiCm.ID_Lead = cM.LeadId;

        datiCm.Stato    = cM.Status;
        datiCm.DataEv   = cM.Z_EV_DataEvento__c;
        datiCm.LuogoEv  = cM.Z_EV_LuogoEvento__c;
        datiCm.FlagAgg  = cM.Z_EV_TienimiAgg__c;
        datiCm.NumPart  = cM.Z_Codice_Partecipante__c;
        
        
        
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
        webservice String   ID_Contatto;
        webservice String   ID_Lead;
        webservice String   Stato;
        webservice Date     DataEv;
        webservice String   LuogoEv;
        webservice Boolean  FlagAgg;
        webservice String   NumPart;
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