/*
*   Autore:         R.Tocchella
*   Data creazione: 12/10/2017
*   Descrizione:    WS creato per l'aggiornamento della liberatoria e del regolamento da parte del portale MHPro
*                   L'oggetto che va ad aggiornare è lo Storico Accessi Portali (Z_Storico_Accessi_Portale__c) 
*
*   Classe di test: Test_WS_MHPro
*
*/
global class WS_MHPro_SetLibReg {

    global class Request
    {
        
        webservice string   regolamento;
        webservice boolean  liberatoria;
        webservice string   ID_SF_Contact;
        webservice string   param;
        
        public Request(boolean liberatoria, string regolamento, string ID_SF_Contact, String param){
            this.liberatoria        = liberatoria;
            this.regolamento        = regolamento;
            this.ID_SF_Contact      = ID_SF_Contact;
            this.param              = param;
        }
    }

    global class Response
    {
        webservice Error err;
        
        public Response(Error err)
        {
            this.err= err;
        }
    }

    global class Error{
        
        webservice String Code;
        webservice String description;
        
        webservice boolean liberatoria;
        webservice String regolamento;
        
        public Error(integer code, String description, boolean liberatoria, String regolamento)
        {
            this.code= String.valueOf(code);
            this.description= description;
            this.liberatoria= liberatoria;
            this.regolamento= regolamento;
        }
    }

	@testvisible
	Static Id idPortaleTest;

    webservice static Response updateLiberRegolam (Request req){
        
        Error err=null;
        Set<String> setConId = new Set<String>();
        sObject sObj;
        Id tmpId;
        
        System.debug ('****************prima del try ' +req ); 
        
        try{
             
             tmpId = (Id) req.ID_SF_Contact;
             sObj = tmpId.getSObjectType().newSObject(); 
            
                System.debug ('****************tmpId ' + tmpId );           
            
             if(sObj instanceof Contact)  //L'id fa riferimento ad un contatto
                  setConId.add(tmpId);
              else
             {
                  //Tipo di dato non previsto
                  err = new Error(9,'ID SF non valido',null, null);
              }         
            
            System.debug ('****************prima di if '+ setConId );
            
            //se l'ID è valido recupero i dati del contatto
            if(!setConId.isEmpty()){                        
                    //Individuo il contatto mediante l'ID SF contact
                    List<Contact> listCon= [Select id,Z_Stato_Nominativo__c, (Select Id From Portal_Users__r), AccountId
                                            from Contact 
                                            where id=: string.ValueOf(req.ID_SF_Contact)];                      
                    
                    System.debug ('*************** Lista contatti  ' + listCon);
                    
                    //Salvataggio in struttura dati da restituire
                    //Contact con = listCon[0];
                    
                    if(listCon.isEmpty())
                        err= new Error(1,Cost.WS_Rec_Not_Found,null,null);
                    else{
                            
                            Contact con= listCon.get(0);
                            
                            if(con.Z_Stato_Nominativo__c==Cost.cliAttivo){
                                
                                //blocco trigger deduplica account
                                VariabiliStatiche.stopAccountDuplicateCheck = true;
                                
                                //Se il contatto risulta attivo risalgo all'accesso portale del MyBT
                                
                                /*Imposto l'ID portale del MYBT in quanto il campo liberatoria è sull'oggetto Accessi storico portale e serve
                                per forza un record di un portale per poter gestire il flag. Sicuramente l'utente per gestire il flag ha fatto
                                accesso al portale MyBT e di conseguenza si ha sempre una riga per quel portale. */
                                
                                //Id SVILUPPO
                                //String idPortal = 'a1u5700000266Sz'; 
                                
                                //ID PRODUZIONE
                                String idPortal = !Test.isRunningTest()?'a1u57000001VOMP':(''+idPortaleTest);
                                                                                    
                                System.debug ('*********con.POrtal_users__r  ' + con.Portal_users__r);     
                                System.debug ('*********id.POrtal   ' + idPortal);                                           
                                                                                    
                                // Per il contatto ricerco l'accesso al portale specifico.
                                List<Z_Storico_Accessi_Portale__c> lsStPort = [Select Id, Z_Regolamento__c, Z_Liberatoria__c
                                                                                    From Z_Storico_Accessi_Portale__c 
                                                                                   where Z_portale_web__c = :idPortal
                                                                                     and Z_UtentePortale__c = :con.Portal_Users__r[0].id];

                                System.debug ('****************Query storico portale ' + lsStPort);  
                                
                                Z_Storico_Accessi_Portale__c sap= lsStPort.get(0);
                                
                                
                                /*Recupero l'account in modo da abbassare il flag anche li indipendentemente se uno dei nominativi di quella ragione sociale
                                ha o meno il flag a true */
                                
                                List<Account> listAcc= [Select id,Z_Liberatoria__c
                                            from Account 
                                            where id=: con.AccountId]; 
                                
                                System.debug ('****************Query account ' + listAcc);
                                Account acc= listAcc.get(0);
                                
                                //controllo che la richiesta sia di tipo 1=ricerca o 2=aggiornamento
                                if (req.param == '1')
                                {
                                    //restituisco i dati richiesti
                                    err= new Error(0,Cost.WS_UpdateOK, sap.Z_Liberatoria__c, sap.Z_Regolamento__c);
                                }
                                else
                                {   
                                    //Se il contatto risulta attivo, allora lo aggiorno con i dati di input
                                    update new Z_Storico_Accessi_Portale__c (   Id                  = sap.Id, 
                                                                                Z_Regolamento__c    = req.regolamento,
                                                                                Z_Liberatoria__c    = req.liberatoria
                                                                             );
                                    err= new Error(0,Cost.WS_UpdateOK, sap.Z_Liberatoria__c, sap.Z_Regolamento__c);   
                                    
                                    update new Account (  Id = acc.Id,
                                    					Z_Liberatoria__c    = req.liberatoria );
                                    //err= new Error(0,Cost.WS_UpdateOK, acc.Z_Liberatoria__c);                                   
                                }
                                
                        
                    } //if(acc.Z_Stato_Cliente__c==Cost.cliAttivo)
                    else
                        err = new Error(6,Cost.WS_Account_NotActive,null,null);
                    }//if(!setConId.isEmpty()){
            } //if(listAcc.isEmpty())
            
            
        }catch(Exception e){
            
            err= new Error(-1,Cost.WS_Error_DB+' '+e, null, null);
            System.debug ('****************catch ' + e); 
        }
        return new Response(err);
    }
}