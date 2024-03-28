/**
*	Autore: R.Tocchella
*	Data creazione: 14/03/2018
*	Descrizione:  Restituisce i punti vendita (prensi dall'elenco correlato Z_PuntiVendita__c) 
*	che sono classificati B2C e B2B/B2C
*
*	Portale che lo utilizza: Consumer (bticino.it)
*
*	Classe di test:
**/
global class WS_PuntiVendita {

  global static String emailpattern = '[a-zA-Z0-9\\.\\!\\#\\$\\%\\&\\*\\/\\=\\?\\^\\_\\+\\-\\`\\{\\|\\}\\~\'._%+-]+@[a-zA-Z0-9\\-.-]+\\.[a-zA-Z]+';
    
  webservice static Response SearchAnag(){
    
    Anagrafica ag = new Anagrafica();
    Error err = new Error();
    Response resp = new Response(err, ag);
    system.debug ('******** Ramona WS_PuntiVendita');   
    try{
      
          boolean isError = false;
          String soql;
          List<Account> lpv;
    
          try{   
          	 system.debug ('******** Ramona Try');  
          	 
             // Recupero l'elenco dei Punti Vendita che hanno classificazione B2C e B2B/B2C
        	 soql = 'Select id,name,BILLINGSTREET,Z_B2BB2C__c,BILLINGCOUNTRY,BILLINGCITY,BILLINGPOSTALCODE,Z_Numero_Civico__c,BILLINGSTATE,PHONE,Z_LONGITUDE_BA__C,Z_LATITUDE_BA__C from ACCOUNT where (Z_B2BB2C__c = \'B2B/B2C\' OR Z_B2BB2C__c = \'B2C\') and ISDELETED = false ';

             lpv = Database.query(soql); 
			
			 //verifico che la lista non sia vuota ma che esista almeno un punto vendita   
             if(!lpv.isEmpty()){        
	             system.debug ('******** Ramona IF if(!lpv.isEmpty()) Lista PV non vuota' + lpv)  ; 
	                  
	             //ciclo per estrarre i dati anagrafici che servono dall'account
	             for (Account tmp: lpv ){
	             	
					Anagrafica anag = new Anagrafica();
		                    
		                    if (tmp.Id != null)					anag.IDACCOUNT = tmp.Id;
		                    if (tmp.NAME != null)				anag.RAGSOCIALE = tmp.NAME;
		                    if (tmp.BILLINGCITY != null)		anag.LOCALITA = tmp.BILLINGCITY;
		                    if (tmp.BILLINGSTATE != null)		anag.PROVINCIA = tmp.BILLINGSTATE;
		                    if (tmp.BILLINGSTREET != null)		anag.INDIRIZZO = tmp.BILLINGSTREET;
		                    if (tmp.Z_Numero_Civico__c != null)	anag.NCIVICO = tmp.Z_Numero_Civico__c;
		                    if (tmp.BILLINGPOSTALCODE != null)	anag.CAP = tmp.BILLINGPOSTALCODE;
		                    if (tmp.PHONE != null)				anag.TELEFONO = tmp.PHONE;
		                    if (tmp.Z_LONGITUDE_BA__C != null)	anag.LONGITUDINE = tmp.Z_LONGITUDE_BA__C;  
		            		if (tmp.Z_LATITUDE_BA__C != null)	anag.LATITUDINE = tmp.Z_LATITUDE_BA__C;
		            		 
		                  	resp.Anagrafica.add(anag); 
  
	              } //for (Account tmp: lpv ) 
	            }//if(!lpv.isEmpty())
             else 
             {
                  invalidRecord(err, '1','Nessun installatore trovato', ag, 'regioneGeo');
             }
              
            }//try 
            
          catch(Exception e){
			err.setMsg('-123','ERRORE: ' +e);
            isError = true;
          }
           
      
    }catch(Exception e){
      err.setMsg('-1',Cost.WS_Error_DB+' '+e);
    }
    
    return resp; 
  }
  
 
  //Metodo che segnala che l'input non ha trovato alcuna corrispondenza
  static void invalidRecord(Error err, String code, String description, Anagrafica ag, String recId){
    
    ag.IDACCOUNT  = recId;
    err.setMsg(code, description);
  }

    global class Response {
      
        webservice Error err;
        //webservice Anagrafica anag;
        webservice List<Anagrafica> Anagrafica = new List<Anagrafica>();
        
        public Response(Error err, Anagrafica anag)
        {
            this.err= err;
            this.Anagrafica = Anagrafica ;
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

    webservice String IDACCOUNT;
    
    webservice String RAGSOCIALE;
    webservice String LOCALITA;
    webservice String PROVINCIA;
    webservice String INDIRIZZO;
    webservice String NCIVICO;
    webservice String CAP;
    webservice String TELEFONO;
    webservice Decimal LONGITUDINE;
    webservice Decimal LATITUDINE;
    
    public Anagrafica() {    
        IDACCOUNT = '';
        RAGSOCIALE = '';
        LOCALITA = '';
        PROVINCIA = '';
        INDIRIZZO = '';
        NCIVICO = '';
        CAP = '';
        TELEFONO = '';
        LONGITUDINE = null; 
        LATITUDINE = null;
    }
  }
}