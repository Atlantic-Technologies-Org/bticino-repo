/**
*   Autore:         R. Tocchella
*   Data creazione: 28/02/2017
*   Descrizione:    WS creato per la gestione di eventi da parte della DCI dove, dati in input
*                   Nome, Cognome, Email, Macrocategoria viene verificata la presenta dell'utente in BIC
*                   - se presente viene notificato dando in output: 
*                           IdAccount, IdContatto,IdLead, Nome, Cognome, Email, PresenzaBIC
*                   - se non presente viene inserito come lead e vengono restituiti i seguenti dati:        
*                           IdAccount, IdContatto,IdLead, Nome, Cognome, Email, PresenzaBIC
*
*   Classe di Test: Test_WS_MyBT_RegEventi
**/


global class WS_MyBT_RegEventi {
 
    webservice static Response SearchAnag(AnagRequest ar){
        
        Anagrafica ag = new Anagrafica();
        Error err = new Error();
        Response resp = new Response(err, ag);
        
        try{
            
            system.debug(' *****RAMONA - AnagRequest ar' + ar );
            
            //Controllo che la lista non sia vuota
            if(ar==null || ar.Nome==null || ar.Cognome==null || ar.Email==null )
                //Messaggio di errore
                err.setMsg('-1','Specificare tutti i dati input');
            else{
                
                Id tmpId;
                String sKey;
                
                boolean isError = false;
                Set<String> setConId = new Set<String>();
                Set<String> setLeaId = new Set<String>();   
        
                //Primo controllo - Verifico che esista una PU con quella mail
                //Ricerca portale utente
                /*List<Z_PortalUser__c> listPU = [Select Id, Z_Login__c, Z_Contatto__c, Z_Lead__c, Z_isEnabled__c
                                                  From Z_PortalUser__c
                                                  where Z_Login__c=:ar.Email
                                                  ];
                system.debug(' *****RAMONA - listPU' + listPU );
                
                
                if(!listPU.isEmpty()){
                    
                    Z_PortalUser__c pu;
                    for(Z_PortalUser__c tmpPU: listPU){
                        
                        pu = tmpPU;
                            
                        if(!tmpPU.Z_isEnabled__c){
                                    
                            invalidRecord(err, '3','Utente portale non attivo', ag, ar.Email);
                            isError = true;
                        }   
                          
                                                   
                        //Mi fermo al primo utente portale trovato
                        break;
                        
                    }//for(Z_PortalUser__c tmpPU: listPU)
                        
                        
                    if(!isError){
                        
                        if(pu.Z_Contatto__c!=null && pu.Z_Lead__c==null){   //L'utente portale è un contatto
                            searchContact(err, ag, pu.Z_Contatto__c,ar.Nome, ar.Cognome, ar.Email);
                        }else
                            if(pu.Z_Lead__c!=null && pu.Z_Contatto__c==null){   //L'utente portale è un lead
                                searchLead(err, ag, pu.Z_Lead__c, ar.Nome, ar.Cognome, ar.Email);  
                            }else{
                                //Tipo di dato non previsto
                                invalidRecord(err, '9','ID nominativo non valido', ag, ar.Email);
                            }       
                    } //if(!isError)
                }//if(!listPU.isEmpty())
                */
               // else {
                    //Non ho una PortalUser quindi lo cerco tra i contatti (email FtC e CC) e i lead (Email FTC e CC)
                    
                    List<Contact> listCon = [select id, FirstName, LastName, Z_Email__c, AccountID, 
                                        Z_Stato_Nominativo__c, Z_RichiestaCanc__c
                                from Contact
                                where (Email =:ar.email or Z_Email__c =:ar.email)
                                        and FirstName =:ar.Nome
                                        and LastName =:ar.Cognome];
        
                    if(!listCon.isEmpty())
                        //Salvataggio in struttura dati da restituire
                        populateContact(err, ag, listCon[0]);
                    else
                    {
                        //Verifico la presenza della email data in input tra le mail dei lead
                        List<Lead> listLea = [select id, FirstName, LastName, Z_Email__c
                              from Lead
                              where (Email =:ar.email or Z_Email__c =:ar.email)
                              and isConverted = false
                              and FirstName =:ar.Nome
                              and LastName =:ar.Cognome ];
                              
                        if(!listLea.isEmpty())
                            //Salvataggio in struttura dati da restituire
                            populateLead(err, ag, listLea[0]);  
                        else
                        //Non è presente a BIC ne come account ne come lead. Devo creare il lead e restituire i dati
                        {
                            //Verifico se la macrocat in input è popolata o meno
                            String mcat = (String.isNotBlank(ar.Macrocat)? ar.Macrocat : cost.MACROCAT_IQ);
                            // Creo il lead
                                
                            Lead lead = new Lead(   Email                   = ar.Email,
                                                    Z_Email__c              = ar.Email,
                                                    FirstName               = ar.Nome,
                                                    LastName                = ar.Cognome,
                                                    Company                 = ar.Nome + ' ' + ar.Cognome,
                                                    Z_Macrocategoria__c     = mcat,
                                                    //Z_Macrocategoria__c     = 'IQ',
                                                    Z_Area_Competenza__c    = 'WEB - Portale Web',
                                                    Z_Ruolo__c              = 'Titolare/Amministratore',
                                                    Z_MacrocatVerifica__c   = true
                                                    );                  
                            insert lead;
                            
                            populateLead(err, ag, lead);
                                
                            
                        }   //else      
                                
                    } //else
               // }//else
    
            } //else
            
        }catch(Exception e){
            err.setMsg('-1',Cost.WS_Error_DB+' '+e);
        }
        
        return resp;
    }
    
    //Creazione nuovo lead
    static void newLead(Error err, Anagrafica ag, String Nome, String Cognome, String Mail)
    {
        // Creo il lead
            Lead lead = new Lead(   Email                   = Mail,
                                    Z_Email__c              = Mail,
                                    FirstName               = Nome,
                                    LastName                = Cognome,
                                    Company                 = Nome + ' ' + Cognome,
                                    Z_Macrocategoria__c     = 'IQ',
                                    Z_Area_Competenza__c    = 'WEB - Portale Web',
                                    Z_Ruolo__c              = 'Titolare/Amministratore',
                                    Z_MacrocatVerifica__c   = true
                                    );                  
            insert lead;
            populateLead(err, ag, lead);
        
    }
    
    
    
    
    //Ricerca il contatto
  /*  static void searchContact(Error err, Anagrafica ag, String conId, String Nome, String Cognome, String Mail){
                
        List<Contact> listCon = [select id, FirstName, LastName, Z_Email__c, AccountID, 
                                        Z_Stato_Nominativo__c, Z_RichiestaCanc__c
                                from Contact
                                where id =:conId
                                    and FirstName =:Nome
                                    and LastName =:Cognome
                                    and (Z_Email__c =:Mail or Email =:Mail)
                                ];
        
        if(!listCon.isEmpty())
            //Salvataggio in struttura dati da restituire
            populateContact(err, ag, listCon[0]);
        //else {
            //Se il contatto differisce nel nome e nel cognome creo il lead
          //  newLead (err, ag, Nome, Cognome, Mail);
           
        }

    }
    
    //Ricerca il lead
    static void searchLead(Error err, Anagrafica ag, String leaId, String Nome, String Cognome, String Mail){
                    
        List<Lead> listLea = [select id, FirstName, LastName, Z_Email__c
                              from Lead
                              where id =:leaId
                                and FirstName =:Nome
                                and LastName =:Cognome
                                and (Z_Email__c =:Mail or Email =:Mail)
                                ];            
        
        if(!listLea.isEmpty())
            //Salvataggio in struttura dati da restituire
            populateLead(err, ag, listLea[0]);
        else
            //Verifico la presenza di record non più esistenti/cancellati
            //invalidRecord(err,'1', Cost.WS_Rec_Not_Found, ag, leaId);
            newLead (err, ag, Nome, Cognome, Mail);

    }*/
    
    //Valorizza i campi del contatto identificato
    static void populateContact(Error err, Anagrafica ag, Contact con){

        if(con.Z_Stato_Nominativo__c==Cost.cliAttivo){
            
            if(!con.Z_RichiestaCanc__c){
                
                ag.IDACCOUNT    = con.AccountID;
                ag.IDCONTACT    = con.Id;
                ag.IDLEAD       = '';
                ag.EMAIL        = con.Z_Email__c;
                ag.NOME         = con.FirstName;
                ag.COGNOME      = con.LastName;
                ag.PresenzaBIC  = '1';

                err.setMsg('0', Cost.WS_Valid_Code);
                
            }else
                err.setMsg('1', 'Richiesta cancellazione');
        }else
            err.setMsg('3','Utente non attivo');

    }
    
    //Valorizza i campi del lead identificato
    static void populateLead(Error err, Anagrafica ag, Lead lea){
        
        ag.IDACCOUNT    = '';
        ag.IDCONTACT    = '';
        ag.IDLEAD       = lea.Id;
        ag.EMAIL        = lea.Z_Email__c;
        ag.NOME         = lea.FirstName;
        ag.COGNOME      = lea.LastName;
        ag.PresenzaBIC  = '1';
        
        err.setMsg('0', Cost.WS_Valid_Code);
    }
    
    //Metodo che segnala che l'input non ha trovato alcuna corrispondenza
    static void invalidRecord(Error err, String code, String description, Anagrafica ag, String recId){
        
        ag.IDContact    = recId;
        err.setMsg(code, description);
    }

    global class AnagRequest
    {   
        //webservice String idNominativo;
        //webservice String tipo;
        webservice String Nome;
        webservice String Cognome;
        webservice String Email;
        webservice String Macrocat;
        
        public AnagRequest(String Nome, String Cognome, String Email, String Macrocat) {
            
            this.Nome       = Nome;
            this.Cognome    = Cognome;
            this.Email      = Email;
            this.Macrocat   = Macrocat;
            
        }
    }
    
    global class Response {
        
        webservice Error err;
        webservice Anagrafica anag;
        
        public Response(Error err, Anagrafica anag)
        {
            this.err= err;
            this.anag= anag;
        }
    }

    global class Error {
        
        webservice String code;
        webservice String description;
        
        public void setMsg(String code, String description){
            
            this.code = code;
            this.description = description;
        }
    }
    
    global class Anagrafica{

        webservice String IDAccount;
        webservice String IDContact;
        webservice String IDLead;
        webservice String Email;
        webservice String Nome;
        webservice String Cognome;
        webservice String PresenzaBic;

    }
}