/**
*	Autore:			Andrea Borsani
*	Data creazione: 18/04/2014
*	Descrizione:	Restituisce le anagrafiche dei nominativi presenti in BIC, utilizzando come input
*					- l'id di contact o lead
*					- l'email del contato/lead
*
**/
global class WS_IAM_AnagNom {

	global static String emailpattern = '[a-zA-Z0-9\\.\\!\\#\\$\\%\\&\\*\\/\\=\\?\\^\\_\\+\\-\\`\\{\\|\\}\\~\'._%+-]+@[a-zA-Z0-9\\-.-]+\\.[a-zA-Z]+';
    
	webservice static Response SearchAnag(AnagRequest ar){
		
		Anagrafica ag = new Anagrafica();
		Error err = new Error();
		Response resp = new Response(err, ag);
		
		try{
			
			//Controllo che la lista non sia vuota
			if(ar==null || ar.idNominativo==null || ar.tipo==null)
				//Messaggio di errore
				err.setMsg('-1','Specificare tutti i dati input');
			else{
				
				Id tmpId;
				String sKey;
				
				boolean isError = false;
				Set<String> setConId = new Set<String>();
				Set<String> setLeaId = new Set<String>();
						
				if(ar.tipo=='1'){		//Verifico che l'id sia valido
					
					try{
					
						tmpId = (Id) ar.idNominativo;
						sKey = tmpId;
						
					}catch(Exception e){

						invalidRecord(err, '9','ID nominativo non valido', ag, ar.idNominativo);
						isError = true;
					}
				
					if(!isError){	//L'id è valido per salesforce, pertanto controllo a quale oggetto si rfierisce
						
						sObject sObj = tmpId.getSObjectType().newSObject();

						if(sObj instanceof Contact){	//L'id fa riferimento ad un contatto
							searchContact(err, ag, tmpId);
						}else
							if(sObj instanceof Lead){	//L'id fa riferimento ad un lead
								searchLead(err, ag, tmpId);
							}
						else{
							//Tipo di dato non previsto
							invalidRecord(err, '9','ID nominativo non valido', ag, ar.idNominativo);
						}
					} //if(!isError)
					
				}else
					if(ar.tipo=='2'){	//Verifico che la mail sia valida
						
						Pattern pat 		= Pattern.compile(emailpattern);
						
						sKey 				= ar.idNominativo;
						Matcher match 		= pat.matcher(sKey);
        				if(match.matches()){
        					
        					//Ricerca portale utente
        					List<Z_PortalUser__c> listPU = [Select Id, Z_Login__c, Z_Contatto__c, Z_Lead__c, Z_isEnabled__c
        													  From Z_PortalUser__c
        													  where Z_Login__c=:sKey];
        					if(!listPU.isEmpty()){
        						
        						Z_PortalUser__c pu;
        						for(Z_PortalUser__c tmpPU: listPU){
        							
        							if(!tmpPU.Z_isEnabled__c){
        								
        								invalidRecord(err, '1','Utente portale non attivo', ag, ar.idNominativo);
        								isError = true;
        							}else
        								pu = tmpPU;
        								
        							//Mi fermo al primo utente portale trovato
        							break;
        						}
        						
        						if(!isError){
        							
        							if(pu.Z_Contatto__c!=null && pu.Z_Lead__c==null){	//L'utente portale è un contatto
										searchContact(err, ag, pu.Z_Contatto__c);
        							}else
										if(pu.Z_Lead__c!=null && pu.Z_Contatto__c==null){	//L'utente portale è un lead
											searchLead(err, ag, pu.Z_Lead__c);	
										}else{
											//Tipo di dato non previsto
											invalidRecord(err, '9','ID nominativo non valido', ag, ar.idNominativo);
										}		
								}
        					}else
        						invalidRecord(err, '1','Utente portale non esistente', ag, ar.idNominativo);
        				}else
        					//Mail non valida
        					invalidRecord(err, '1','Email non valida', ag, ar.idNominativo);
					}
				else	//Tipo non valido
					invalidRecord(err, '1','Tipo non valido', ag, ar.idNominativo);
				
			}
			
		}catch(Exception e){
			err.setMsg('-1',Cost.WS_Error_DB+' '+e);
		}
		
		return resp;
	}
	
	//Ricerca il contatto
	static void searchContact(Error err, Anagrafica ag, String conId){
				
		List<Contact> listCon = [select id, FirstName, LastName, Z_Cellulare__c,Z_Email__c,Z_Stato_Nominativo__c, 
										Account.Phone, Account.Name, Account.Z_Stato_Cliente__c,Z_RichiestaCanc__c
								from Contact
								where id =:conId];
		
		if(!listCon.isEmpty())
			//Salvataggio in struttura dati da restituire
			populateContact(err, ag, listCon[0]);
		else
			//Verifico la presenza di record non più esistenti/cancellati
			invalidRecord(err,'1', Cost.WS_Rec_Not_Found, ag, conId);

	}
	
	//Ricerca il lead
	static void searchLead(Error err, Anagrafica ag, String leaId){
					
		List<Lead> listLea = [select id, FirstName, LastName, Company,
								Z_Cellulare_Contatto__c, Z_Telefono_Contatto__c, Z_Email__c
							  from Lead
							  where id =:leaId];			
		
		if(!listLea.isEmpty())
			//Salvataggio in struttura dati da restituire
			populateLead(err, ag, listLea[0]);
		else
			//Verifico la presenza di record non più esistenti/cancellati
			invalidRecord(err,'1', Cost.WS_Rec_Not_Found, ag, leaId);

	}
	
	//Valorizza i campi del contatto identificato
	static void populateContact(Error err, Anagrafica ag, Contact con){
		
		ag.IDSalesforce = con.Id;
		
		if(con.Z_Stato_Nominativo__c==Cost.cliAttivo){
			
			if(!con.Z_RichiestaCanc__c){
				
				ag.RAGSOCIALE 	= con.Account.Name;
				ag.EMAIL		= con.Z_Email__c;
				ag.NOME			= con.FirstName;
				ag.COGNOME		= con.LastName;
				ag.TELEFONO		= con.Account.Phone;
				ag.CELL			= con.Z_Cellulare__c;

				err.setMsg('0', Cost.WS_Valid_Code);
				
			}else
				err.setMsg('1', 'Richiesta cancellazione');
		}else
			err.setMsg('6','Cliente non attivo');

	}
	
	//Valorizza i campi del lead identificato
	static void populateLead(Error err, Anagrafica ag, Lead lea){
		
		ag.IDSalesforce	= lea.Id;
		ag.RAGSOCIALE 	= lea.Company;
		ag.EMAIL		= lea.Z_Email__c;
		ag.NOME			= lea.FirstName;
		ag.COGNOME		= lea.LastName;
		ag.TELEFONO		= lea.Z_Telefono_Contatto__c;
		ag.CELL			= lea.Z_Cellulare_Contatto__c;
		
		err.setMsg('0', Cost.WS_Valid_Code);
	}
	
	//Metodo che segnala che l'input non ha trovato alcuna corrispondenza
	static void invalidRecord(Error err, String code, String description, Anagrafica ag, String recId){
		
		ag.IDSalesforce	= recId;
		err.setMsg(code, description);
	}

	global class AnagRequest
    {   
        webservice String idNominativo;
        webservice String tipo;
        
        public AnagRequest(String idNominativo, String tipo) {
        	
        	this.idNominativo 	= idNominativo;
        	this.tipo 			= tipo;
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

		webservice String IDSalesforce;
		
		webservice String RAGSOCIALE;
		webservice String EMAIL;
		webservice String NOME;
		webservice String COGNOME;
		webservice String TELEFONO;
		webservice String CELL;

	}
}