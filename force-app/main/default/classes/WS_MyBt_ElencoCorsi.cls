/*
	Autore 		= BobH2o Aprile 12, 2017
	Descrizione	= My Bticino Ritorno dei corsi disponibili con stato diverso da Chiuso
	Input 		= Mode (0= tutti i corsi 
	                    1=Corsi In Aula 
	                    2=Corsi Online 
	                    3=Quiz)
	Output 		= elenco corsi disponibili 
	Classe di test = TEST_WS_BTA
*/
global class WS_MyBt_ElencoCorsi {
	
 global class MtBtCorsiRequest
    {
        webservice Integer mode;
        //webservice String  IdContact;
		
        //public MtBtCorsiRequest(Integer mode, String IdContact)
        public MtBtCorsiRequest(Integer mode )
        {
            this.mode = mode;
            
            //if(IdContact != null)
            //	this.IdContact = IdContact;
        }
    }
    
    global class Response
    {
        webservice Error err;
        webservice List<Corsi> IdCorsi;
        
        public Response(Error err, List<Corsi> IdCorsi)
        {
        	this.err= err;
        	this.IdCorsi= IdCorsi;
        }
    }

	global class Error{
		
		webservice String Code;
		webservice String description;
		
		public Error(integer code, String description)
		{
			this.code= String.valueOf(code);
			this.description= description;
		}
	}
	
	global class Corsi{
		
		webservice String 	IdCorso;		//Campaign.Id
		webservice String 	Stato;			//Campaign.Status
		webservice Date 	DataInizio;  	//Campaign.StartDate
		webservice String 	TipoCorso;	    //Campaign.Z_CF_TipoCorso__c
		webservice String 	Region;	    	 // 12/06/18, EScudo: changed Z_TargetRegion__c with Z_TargetArea__c
		webservice String 	Livello;	    //Campaign.Z_CF_Livello__c
		webservice String	Argomento;	    //Campaign.Z_CF_Argomento__c
		webservice String	Relatore;	    //Campaign.Z_CF_Docenza__c
		webservice String	LinkAcademy;    //Campaign.Z_LINK_PORTALE__C
		webservice String	Provincia;      //Campaign.Z_Sigla_Provincia__c
		webservice String	Localita;       //Campaign.Z_CF_Localita__c
		webservice String	Luogo;       	//Campaign.Z_CF_Location__c
		webservice String	Indirizzo;    	//Campaign.Z_CF_IndCorso__c
				
		public Corsi( String Idcorso, String Stato, Date DataInizio, String TipoCorso, 
					  String Region, String Livello, String	Argomento, String	Relatore,
					  String LinkAcademy, String Provincia,String Localita, String	Luogo,
					  String Indirizzo )
		{
			this.Idcorso = Idcorso;
			this.Stato = Stato;
			this.DataInizio = DataInizio;
			this.TipoCorso = TipoCorso;
			this.Region = Region;
			this.Livello = Livello;
			this.Argomento = Argomento;
			this.Relatore = Relatore;
			this.LinkAcademy = LinkAcademy;
			this.Provincia = Provincia;
			this.Localita = Localita;
			this.Luogo = Luogo;
			this.Indirizzo = Indirizzo;
		}
	}
	
    webservice static Response ElencoCorsi(MtBtCorsiRequest MyBtcr)
    {
    	List<Corsi> cr = new List<Corsi>();
	    Error err=null;
	    String tCampagna = 'Corso di Formazione';
	    String cChiuso = 'Chiuso';
	    String tCorso  = '';
		List<Campaign> lco = new List<Campaign>();
		    
		// Determino la data di validità dei corsi
		Date oggi = date.today();
		Integer Anno = oggi.Year() - 4;
		Date endDate =  date.newInstance(anno, 12, 31);
		//system.debug('BOBH2O END DATE = ' + endDate);
		
    	try{
    		// Verifico i Paramentri in Input
			if ( MyBtcr.mode >= 0 && MyBtcr.mode < 4 ) {
					
				tCorso = (MyBtcr.mode == 1 ? 'In Aula' : MyBtcr.mode == 2  ? 'Online' : 'Quiz') ;
					
				string slqQuery = 'select 	id, Status, StartDate, Z_CF_TipoCorso__c,'+
	                              'Z_TargetArea__c, Z_CF_Livello__c,'+
	                              'Z_CF_Argomento__c, Z_CF_Docenza__c,'+  
	                              'Z_Link_Portale__c, Z_Sigla_Provincia__c,'+
	                              'Z_CF_Localita__c, Z_CF_Location__c,'+
	                          	  'Z_CF_IndCorso__c '+
	                        	  'from Campaign '+
	                       		  'where type= :tCampagna '+
	                              'and status <> :cChiuso ' + 
	                              'and enddate > :endDate ' +
	                              ( MyBtcr.mode <> 0 ? ' and Z_CF_TipoCorso__c = :tCorso' : '');
	                                  
	            //Eseguo la query
   				lco = database.query(slqQuery);           
   					 
			} //if ( MyBtcr.mode >= 0 && MyBtcr.mode < 4 )
		    						
			if( !lco.isEmpty())	{
			    integer a = lco.size();
				    
				// Corsi Trovati compilo la risposta
				for(Campaign cm: lco ){
					cr.Add(new Corsi (cm.Id, cm.Status, cm.StartDate,cm.Z_CF_TipoCorso__c, 
				  					  cm.Z_TargetArea__c, cm.Z_CF_Livello__c, 
				  					  cm.Z_CF_Argomento__c, cm.Z_CF_Docenza__c,
				  					  cm.Z_Link_Portale__c, cm.Z_Sigla_Provincia__c,
				  					  cm.Z_CF_Localita__c, cm.Z_CF_Location__c,
				  					  cm.Z_CF_IndCorso__c  ));
				}
					
				err =new Error(0,'Codice Valido - Trovati n.' + string.valueOf(a) + ' corsi');
				
			} else {
				// Errore Nessun corso per l'utente selezionato
				err =new Error(1,'Nessun Corso disponibile di tipo: ' + MyBtcr.mode + ' - ' + tCorso );	
			} //if( !lco.isEmpty())
	
		} catch(Exception e)
		{
			err= new Error(-1,Cost.WS_Error_DB+' '+e);
		}
    	
        return new Response(err,Cr);
    }

}