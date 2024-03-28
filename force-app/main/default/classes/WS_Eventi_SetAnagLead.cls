/**
*   Autore:         R. Tocchella
*   Data creazione: 01/08/2017
*   Descrizione:    WS creato per aggiornare l'anagrafica dei lead presenti a BIC dove, dati in input
*                   IdLead, Indirizzo, Numero Civico, CAP, Località, Provincia, Ragione Sociale,
*					Partita Iva, Macrocategoria, Ruolo. Verrà aggiornato anche il flag "Attesa conferma Macrocat"
*					impostandolo a false.
*					Nel WS viene verificata la presenta dell'utente in BIC
*                   - se presente viene modificata l'anagrafica e viene restituito: 
*                           0 - Anagrafica modificata
*                   - se non presente viene inserito un errore:        
*                           1- anagrafica non presente
*
*   Classe di Test: Test_WS_Eventi_SetAnagLead
**/


global class WS_Eventi_SetAnagLead {
  
    webservice static Response UpdAnag(Request req ){
    
    Error err = new Error();
    Response res = new Response(err);
    
    
          //Controllo che il valore dell'ID Account
          if(req.SF_lead_Id==null || req.SF_lead_Id==''){
                //Messaggio di errore        
                err.setMsg('8', 'Dati Obbligatori');
          }
          else{
              //L'ID passato non è vuoto
              try{
              	
              system.debug(' *****RAMONA - req' + req );	
              	
               String setLeaId;  
               sObject sObj;
               Id tmpId;                
               tmpId = (Id) req.SF_lead_Id;
    
               sObj = tmpId.getSObjectType().newSObject();
               
               if(sObj instanceof Lead)  //L'id fa riferimento ad un lead
                  setLeaId = tmpId;
               else
                {
                  //Tipo di dato non previsto
                  err.setMsg('9', 'ID SF non valido');
                } 
                
                if(setLeaId <> null){
                    //Verifico che il lead sia attivo
                    List<Lead> listLea= [Select id, Status, Z_Macrocategoria__c, Z_Ruolo__c, Z_MacrocatVerifica__c, Company
                          from Lead
                          where id=: string.ValueOf(req.SF_lead_Id)];
    
                    Lead lea = listLea.get(0);   
                    //Boolean MacroCatV = false;
                          
						 //Verifico se la Macrocat è vuota. Se lo è non la aggiorno. Se è popolata vado in update                        
                         if((req.Macrocat==null || req.Macrocat=='') && (req.Ruolo==null || req.Ruolo==''))
                         {
                         	 system.debug(' *****RAMONA - req.Macrocat ' + req.Macrocat );

                         	req.Macrocat = lea.Z_Macrocategoria__c;
                         	req.Ruolo	= lea.Z_Ruolo__c;
                         	//MacroCatV	= true;            	
                         }

                        update new Lead(
                            id 						= lea.Id, 
                            Z_Macrocategoria__c		= req.Macrocat,
                            Z_Ruolo__c				= req.Ruolo,
                            Company					= (req.RagSoc == ''? lea.Company : req.RagSoc),
                            Z_Partita_IVA__c		= req.PIva,
                            Street					= req.Ind,
                            ADSF__HouseNumber__c	= req.NCiv,
                            City					= req.Loc,
                            State					= req.Prov,
                            PostalCode				= req.Cap
                            //Z_MacrocatVerifica__c	= MacroCatV
 
                            );
                        err.setMsg('0', 'Update OK');
                 }//if(setLeaId <> null)   
                }//try 
           catch(Exception e){
               err.setMsg('11', 'Errore aggiornamento');
              } 
           }//else 

     return new Response(err);
   } //webservice static Response upsertStatoMHWeb
    
  
  //output della richiesta
  global class Response
  {
    webservice Error err;

    public Response(Error err)
    {
      this.err = err;
    }
  }    

  //gestione errori  
    global class Error {
        
        webservice String code;
        webservice String description;
        
        public void setMsg(String code, String description){
          
          this.code = code;
            this.description = description;
        }
    }

     static void restituisciDatiUpd(Error err){
        err.setMsg('0', 'Update OK');          
      }
    
    global class Request
    {  
       webservice String SF_lead_Id;
       webservice String Macrocat;
       webservice String Ruolo;
       webservice String RagSoc;
       webservice String PIva;
       webservice String Ind;
       webservice String NCiv; 
       webservice String Loc; 
       webservice String Cap; 
       webservice String Prov; 

           
       
       public Request(String SF_lead_Id, String Macrocat, String RagSoc, String PIva, String NCiv, String Cap, String Ruolo, String Loc, String Ind, String Prov){
         this.SF_lead_Id  = SF_lead_Id;
         this.Macrocat = Macrocat;
         this.Ruolo = Ruolo;
         this.RagSoc = RagSoc;
         this.PIva = PIva;     
         this.Ind = Ind;
         this.NCiv = NCiv;
         this.Loc = Loc;
         this.Cap = Cap;
         this.Prov = Prov;
 

       }
     } 
}