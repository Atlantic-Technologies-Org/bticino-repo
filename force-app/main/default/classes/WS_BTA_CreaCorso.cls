/**
*	Autore			: Roberto Dell'Acqua	
*	Data creazione	: 01/10/2014
*	Descrizione 	: Crea un corso da Bticino Academy o lo modifica		 
*	Autore			: R.DellAcqua			
*   Classe di Test	: Test_WS_BTA.cls	
**/
global class WS_BTA_CreaCorso {
	
		webservice static Response upsertCorso(InputCorso BtaCorso){
		
		Error err = new Error();
		DatiCorso datiCor = new DatiCorso();
		Response res = new Response(err, datiCor);
		
		Savepoint sp;
		try{

			if(BtaCorso!=null  && string.isnotBlank (BtaCorso.Titolo) ){
				// Aggiornamento del Corso
				system.debug('$$$ custImp '+BtaCorso);
				
				boolean isInsert = true;
				
				if(String.isNotBlank(BtaCorso.Id_Corso_Sf)){	//Verifico la possibilità di aggiornamento del corso
					
					isInsert = false;
										
					//Controllo esistenza Corso
                	Campaign recCrs = recuperaCorso(BtaCorso, err);
                	if(recCrs==null)
                    	return res;
                    
                    // Update Corso
                    Campaign btaCrsUpd = generaCorso( BtaCorso );
					btaCrsUpd.Id = BtaCorso.Id_Corso_Sf;
													
					update btaCrsUpd;
					
					//Popolamento dati di output
					restituisciDatiCorso(btaCrsUpd , datiCor, err);
					
				}else{
					//Inserimento nuovo Corso
								
					//Generazione Corso
					Campaign crs = generaCorso( BtaCorso );
					
					insert crs;
					
					//Popolamento dati di output
					restituisciDatiCorso(crs, datiCor, err);
					
				} //else di if(custImp.ID_SF_IMP!=null)
				
			}else
				err.setMsg('8', 'Dati obbligatori');
		
		}catch(Exception e){
			
			system.debug('$$$ exception '+e);
			err.setMsg('-1', Cost.WS_Error_DB+': '+e);
			
			if(sp!=null)
				Database.rollback(sp);
		}
		
		return res;
	}
	
	//Verifica la validità del corso
    static Campaign recuperaCorso(InputCorso btaCorso, Error err){
        
        Campaign crs;
        List<Campaign> listCrs = [select id, Status 
							        from Campaign
							       where id=:btaCorso.Id_Corso_Sf ];
        if(listCrs.isEmpty()) {
            err.setMsg('1', 'Corso non trovato');
        } else {
            if(listCrs[0].Status =='Chiuso'){
            	//Corso Chiuso Non permetto nessuna aggiornamento
                err.setMsg('6', 'Corso Chiuso - Nessun Aggiornamento Possibile');
            } else {
            	crs=listCrs[0];
            }   	
        }
        
        return crs;
    }
    
	static Campaign generaCorso(InputCorso BtaCrs ){
		
		return new Campaign(Description 			= BtaCrs.Descr,
							Name					= BtaCrs.Titolo,
							Z_CF_Programma__c		= BtaCrs.Prog,
							Type 					= 'Corso di Formazione',
							Status					= BtaCrs.Stato,
							Z_CF_DataInizioIscri__c = BtaCrs.Dt_ApIs,
							Z_CF_DataFineIscr__c 	= BtaCrs.Dt_ChIs,
							StartDate 				= BtaCrs.Dt_Ic,
							EndDate 				= BtaCrs.Dt_Fc,
							Z_CF_MaxPart__c			= Btacrs.NumPart,
							// Modifica per gestione corso di tipo quiz
							// il campo seguente viene dismesso e sostituito 
							// da Z_CF_TipoCorso
							//Z_CF_Corso_Online__c	= BtaCrs.Online, 
							Z_CF_TipoCorso__c		= BTACrs.TipoCorso,
							Z_CF_Corso_Aperto__c	= BtaCrs.Aperto,
							Z_CF_Macrocat_Abil__c	= BtaCrs.Macrocat,
							Z_CF_Area__c			= BtaCrs.Area,
							Z_CF_IndCorso__c		= BtaCrs.Indi,
							Z_CF_Localita__c		= BtaCrs.Localita,
							Z_CF_Docenza__c			= BtaCrs.Relatore,
							Z_CF_Correlatori__c		= BtaCrs.Correlatori,
							Z_CF_Destinatario__c	= BtaCrs.Destinatario,
							Z_CF_Argomento__c		= BtaCrs.Argomento,
							Z_CF_Livello__c			= BtaCrs.Livello,
							// Modifica del 01/10/2014
							Z_CF_Provincia__c		= BtaCrs.Provincia,
							Z_CF_Location__c        = BtaCrs.Location,
							// Modifica del 06/11/2014
							Z_Link_Portale__c		= BtaCrs.LinkPortal,
							Z_CF_RilPresMobile__c	= BtaCrs.RilMobile, 
							Z_CF_CAP__c 			= BtaCrs.CAP
							);
	}
	
	static void restituisciDatiCorso(Campaign crs, DatiCorso datiCrs, Error err){
	
		datiCrs.ID_Corso_SF = crs.Id;
		datiCrs.Descrizione = crs.Description;
		datiCrs.Nome = crs.Name;
		err.setMsg('0', Cost.WS_Valid_Code);					
	}

	global class InputCorso{		
		webservice String 	Id_Corso_Sf; 		// Campaign.ID
		webservice String 	Titolo;				// Campaign.Name
		webservice String 	Descr;				// Campaign.Description
		webservice String 	Stato;				// Campaign.Status
		webservice String	Prog;				// Campaign.z_cf_programma__c
		webservice Date		Dt_ApIs;			// Campaign.Z_CF_DataInizioIscri__c
		webservice Date		Dt_ChIs;			// Campaign.Z_CF_DataFineIscr__c
		webservice Date		Dt_Ic;				// Campaign.StartDate
		webservice Date		Dt_Fc;				// Campaign.EndDate
		webservice Integer	NumPart;			// Campaign.Z_CF_MaxPart__c	
		// Modifica per gestione corso di tipo quiz
	    // il campo seguente viene dismesso e sostituito 
	    // da Z_CF_TipoCorso
		//webservice boolean 	Online;				// Campaign.Z_CF_Corso_Online__c
		webservice boolean 	Aperto;				// Campaign.Z_CF_Corso_Aperto__c
		webservice String 	Macrocat;			// Campaign.Z_CF_Macrocat_Abil__c
		webservice String 	Area;				// Campaign.Z_CF_Area__c 0=Residenziale 1=Terziario 2=Distribuzione Elettrica
		webservice String 	Indi;				// Campaign.Z_CF_IndCorso__c
		webservice String 	Localita;			// campaign.Z_CF_Localita__c
		// Roberto Modifica 12/04/2017 inserito CAP
		webservice String   CAP;			    // Campaign.Z_CF_CAP
		webservice String 	Relatore;			// Campaign.Z_CF_Docenza__c
		webservice String 	Correlatori;		// Campaign.Z_CF_Correlatori__c
		webservice String 	Destinatario;		// Campaign.Z_CF_Destinatario__c
		webservice String 	Argomento;			// Campaign.Z_CF_Argomento__c
		webservice String 	Livello;			// Campaign.Z_CF_Livello__c
		// Modifica 01/10/2014
		webservice String   Provincia;	        // Campaign.Z_CF_Provincia__c
		webservice String   Location;	        // Campaign.Z_CF_Location__c 
		// Modifica 06/11/2014
		webservice String   LinkPortal;		    // Campaign.Z_Link_Portale__c
		// Modifica 14/04/2015
		webservice boolean  RilMobile;		    // Campaign.Z_CF_RilPresMobile__c
		webservice String   TipoCorso;			// Campaign.Z_CF_TipoCorso
		
		public InputCorso () {
		}
		
	}
	
	global class Response {
    	
        webservice Error err;
        webservice DatiCorso datiCor;
        
        public Response(Error err, DatiCorso datiCor)
        {
            this.err	= err;
            this.datiCor= datiCor;
        }
    }
    
   
    global class DatiCorso{
    	
    	webservice String ID_Corso_SF;
		webservice String Nome;
		webservice String Descrizione;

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