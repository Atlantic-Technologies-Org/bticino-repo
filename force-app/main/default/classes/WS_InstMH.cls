/**
*  Autore: R.Tocchella/R.dell'Acqua  
*  Data creazione: 12/05/2014
*  Descrizione:  Restituisce le anagrafiche degli installatori MH di classe A (con liberatoria a True)
*  e classe B presenti in BIC, 
*  utilizzando come input
*        •   ID Salesforce
*
**/
global class WS_InstMH {

  global static String emailpattern = '[a-zA-Z0-9\\.\\!\\#\\$\\%\\&\\*\\/\\=\\?\\^\\_\\+\\-\\`\\{\\|\\}\\~\'._%+-]+@[a-zA-Z0-9\\-.-]+\\.[a-zA-Z]+';
    
  webservice static Response SearchAnag(){
    
    Anagrafica ag = new Anagrafica();
    Error err = new Error();
    Response resp = new Response(err, ag);
    system.debug ('BOBH20 WS_INSTMH');   
    try{
      
          boolean isError = false;
          String soql;
          List<Account> lacc;
    
          try{   
          	 //system.debug ('BOBH20 DELLA SELECT');  
             // Recupero l'elenco degli account che hanno classe MH = A e liberatoria = True e classe MH = B
             soql = 'select ID, NAME, BILLINGSTREET, BILLINGCITY, BILLINGPOSTALCODE,BILLINGSTATE, PHONE, FAX, Z_CLASSE_MYHOME__C,Z_CODICE_SERVIZI__C, Z_Punteggio_MHPro__c, Z_POSTA_ELETTRONICA__C, Z_TipoEsposizione__c from ACCOUNT where Z_CLASSE_MYHOME__C = \'A\' OR (Z_CLASSE_MYHOME__C = \'B\' AND Z_LIBERATORIA__C = true)  ';
             lacc = Database.query(soql); 
             //system.debug ('BOBH20 DOPO SELECT'); 
             //verifico che la lista non sia vuota ma che esista almeno un account    
                 
             if(!lacc.isEmpty()){
  
	             List<String> listaCap = new List<String>();
	             List<String> listaCity = new List<String>();   
	             List<String> listaProv = new List<String>();
             
	             //system.debug ('BOBH2O sono in iF = ')  ;      
	             //ciclo per estrarre solo quelli che hanno rGeo uguale al dato in input
	             for (Account tmp: lacc ){
	             	
					// Modifica Roberto 19/02/2016 
					if (tmp.BILLINGPOSTALCODE != null) {
						listaCap.Add(tmp.BILLINGPOSTALCODE);
						system.debug ('BOBH2O tmp.POSTALCODE = ' + tmp.BILLINGPOSTALCODE)  ;
					}
					if (tmp.BillingCity != null) {
						listaCity.Add(tmp.BillingCity);
						system.debug ('BOBH2O tmp.BillingCity = ' + tmp.BillingCity)  ;
					}
					//system.debug ('BOBH2O tmp.BillingCity = ' + tmp.BillingCity)  ;
					//system.debug ('BOBH2O tmp.BillingPostalCode = ' + tmp.BillingPostalCode)  ;  
	              } //for (Account tmp: lacc )
	                  
	              //Per ogni account recupero la regione geografica 
	              List<Z_CAP__C> rGeo = [select Z_RGeo_Desc__c, Z_Localit__c, Name, Z_Provincia__c 
	                                      from Z_CAP__c 
	                                      where Z_LOCALIT__C IN :listaCity and NAME IN :listaCap];
	              
	              //system.debug ('BOBH2O Rgeo = ' + rGeo);
	              Map<String,String> mapRegion = new Map<String,String>();
	                
	              //creo una mappa che contiene tutte le 
	              for(Z_CAP__C tmpCap: rGeo)
	              {
	                  mapRegion.put( tmpCap.Z_Localit__C.toLowerCase() + '|' + tmpCap.Name, tmpCap.Z_RGeo_Desc__c);      
	              }               //Conmpongo la chiave di ricerca "località+cap"   
	              //system.debug ('BOBH2O MapRegion = ' + mapRegion);  
	              for (Account tmp: lacc ){      
	              	if ( tmp.BILLINGPOSTALCODE != null && tmp.BillingCity != null) {
	              		String Key = tmp.BillingCity.toLowerCase()+'|'+tmp.BillingPostalCode;
	              	
		                //system.debug ('BOBH2O for (Account tmp: lacc )');
		                Boolean bKey = mapRegion.containsKey(Key);
	                
		               	if(bKey) {
		                	//system.debug ('************ if(mapRegion.containsKey(Key))');
		                    String RGeografica = mapRegion.get(Key); 
		                         
		                    Anagrafica anag = new Anagrafica();
		                    
		                    if (tmp.Id != null)                        anag.IDSalesforce = tmp.Id;
		                    if (tmp.NAME != null)                      anag.RAGSOCIALE = tmp.NAME;
		                    if (tmp.BILLINGCITY != null)               anag.LOCALITA = tmp.BILLINGCITY;
		                    if (tmp.BILLINGSTATE != null)              anag.PROVINCIA = tmp.BILLINGSTATE;
		                    if (tmp.Z_CLASSE_MYHOME__C != null)        anag.CLASSE_MH = tmp.Z_CLASSE_MYHOME__C;
		                    if (RGeografica != null)                   anag.R_GEO = RGeografica;     
		                    if (tmp.Z_Punteggio_MHPro__c != null)      anag.PUNTEGGIO = tmp.Z_Punteggio_MHPro__c.toPlainString();
		                    if (tmp.Z_TipoEsposizione__c != null)      anag.TIPO_ESPOSIZIONE = tmp.Z_TipoEsposizione__c;
		            
		                  	resp.Anagrafica.add(anag);
		                    //system.debug ('************ ho trovato la RGeo ora creo la struttura dati');                    
		                  }//if(bKey)
	              		}      
	                }//for (Account tmp: lacc )    
	              //}  // if(ar.ClasseMH=='A')  
	              
	            }//if(!lacc.isEmpty())
             else 
             {
                  invalidRecord(err, '1','Nessun installatore trovato', ag, 'regioneGeo');
             }
              
            }//try 
            
          catch(Exception e){
			err.setMsg('-123','BOBH2O ERRORE: ' +e);
			
            // invalidRecord(err, '3','Classe MH non valida :', ag, 'classemh');
            
            isError = true;
          }
           
      
    }catch(Exception e){
      err.setMsg('-1',Cost.WS_Error_DB+' '+e);
    }
    
    return resp; 
  }
  
 
  //Metodo che segnala che l'input non ha trovato alcuna corrispondenza
  static void invalidRecord(Error err, String code, String description, Anagrafica ag, String recId){
    
    ag.IDSalesforce  = recId;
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

    webservice String IDSalesforce;
    
    webservice String RAGSOCIALE;
    webservice String LOCALITA;
    webservice String PROVINCIA;
    webservice String CLASSE_MH;
    webservice String R_GEO;
    webservice String PUNTEGGIO;
    webservice String TIPO_ESPOSIZIONE;
    
    public Anagrafica() {    
        IDSalesforce = '';
        RAGSOCIALE = '';
        LOCALITA = '';
        PROVINCIA = '';
        CLASSE_MH = '';
        R_GEO = '';
        PUNTEGGIO = ''; 
        TIPO_ESPOSIZIONE = '';
    }
  }
}