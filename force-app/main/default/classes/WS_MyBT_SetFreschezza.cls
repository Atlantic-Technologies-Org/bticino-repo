/**
*   Autore:         	Ramona Tocchella  
*   Data creazione: 	07/07/2016
*   Descrizione:    	Aggiorna i campi: Data/Ora Freschezza
*   				
*	Valori in input:	IdAccount
*
*   Classe di Test:     WS_MyBT_SetFreschezza  
**/
global class WS_MyBT_SetFreschezza {
        
    webservice static Response UpdFreschezza(String RecId){
    
    Error err = new Error();
    Response res = new Response(err);
    
    
          //Controllo che il valore dell'ID Account
          if(RecId==null || RecId==''){
                //Messaggio di errore        
                err.setMsg('8', 'Dati Obbligatori');
          }
          else{
          
              try{
               String setAccId;  
               sObject sObj;
               Id tmpId;                
               tmpId = (Id) RecId;
    
               sObj = tmpId.getSObjectType().newSObject();
               
               if(sObj instanceof Account)  //L'id fa riferimento ad un account
                  setAccId = tmpId;
               else
                {
                  //Tipo di dato non previsto
                  err.setMsg('9', 'ID SF non valido');
                } 
                
                if(setAccId <> null){
                        system.debug(' *****RAMONA - sono nell update '  ); 
                      //Aggiorno lo stato mhweb dell'account
                      update new Account(id=setAccId, Z_DataOraFreschezza__c = datetime.now(), Z_Freschezza__c = '1');
                      err.setMsg('0', 'Update OK');
    
                }//if(!setAccId.isEmpty())
                }//try 
           catch(Exception e){
               err.setMsg('8', 'Dati Obbligatori');
              }
                
              }//else 
       
     return res;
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

}