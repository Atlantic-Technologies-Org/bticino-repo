/*	Descrizione	: Crea Richiesta Preventivo in BIC 
*	Autore 		: R.DellAcqua	
*   Classe test : Test_tipre.cls				
**/
global class WS_Tipre_CreaRichPrev {
	
	webservice static Response upsertRichPrev(InputRp RichPrev){
		
		Error err = new Error();
		DatiRp datiRp = new DatiRp();
		Response res = new Response(err, datiRp);
		
		Savepoint sp;
		try{
			//Inserimento nuova Richiesta Preventivo
				
			// Recupera Descrizione Sistema Coinvolto in base al parametro
			String dSCoinv = descSCoinv(RichPrev);	
			system.debug('H2O Sistema Coinvolto: ' + dSCoinv);	
			
			/*	Se la descrizione del Sistema Coinvolto é vuota, significa che il metodo passa una 
				un valore non corretto */	
				if (dSCoinv != null)  {
					string idFtc = getFtcId( RichPrev );
					if (idFtc != null)  {
						string idAcc = GetAccId(RichPrev);
						if (idAcc != null) {
							string idTs = checkTipoStruttura(RichPrev);
							if (idTs != null) {
								string idCP = checkCatPreventivo(RichPrev);
								if (idCP != null ) {
									string idReg = checkRegion(RichPrev);
									if (idReg != null) {
										string idMer = checkMercato(RichPrev);	
										if(idMer != null) {
											string idSme = checkSettMer(RichPrev);	
											if( idSme != null) {
												string sis = '';
												/* Check Sistemi per Sistema MyHome, Terziario Generico
												  e Terziario Alberghiero
												*/ 
												if (string.IsNotBlank(RichPrev.Sistemi) && 
													( RichPrev.SCoinv == '1' || RichPrev.SCoinv == '4' || RichPrev.SCoinv == '5') ) {
													sis = checkSistemi(RichPrev);
												}											
													
												if (sis != null) {
													
													//Generazione Richiesta Preventivo
													//Z_RichiestaPreventivo__c rp = generaRp( RichPrev, dSCoinv, idFtc );   /*Dario Buitta 2023-09-08 Pulizia
													
													savepoint pSavepoint = database.setSavepoint();

													/*Dario Buitta 2023-09-08 Pulizia
													try {
														insert rp;
													} catch ( Exception e ) {
															
														database.rollback(pSavepoint);
														err.setMsg('-1', cost.WS_Error_DB + ' Errore in inserimento Richiesta di Preventivo.' + e);
														return res;								
													}*/
		
													// Recupero Id Richiedente
													string idRich = getRichId();
																								
													// Definisco Nome Preventivo di sistema
													string psN = Datetime.now().format('yyyy-MM-dd HHmmss'); //getPsName(rp.id); /*Dario Buitta 2023-09-08 Pulizia
													system.debug('H2O Nome Preventivo di Sistema: ' + psN);
													string psName = offerta_utils.generaNomeOfferta(psN, dSCoinv );
														
													// Creazione Preventivo di Sistema
													Z_Offerta__c ps = generaPs( RichPrev, dSCoinv, idFtc, idRich, 'rp.Id', psName ); ///*Dario Buitta 2023-09-08 Pulizia
													try {
														insert ps;
													} catch ( Exception e ) {
														database.rollback(pSavepoint);
														err.setMsg('-1', cost.WS_Error_DB + ' Errore in inserimento Preventivo di Sistema.' + e);
													}
													
													//Popolamento dati di output
													//restituisciDatiRp(rp, ps, DatiRp, err); /*Dario Buitta 2023-09-08 Pulizia
													restituisciDatiRp(ps, DatiRp, err);
												} else {
													err.setMsg('-70', 'I sistemi di MyH presenta almeno un valore non ammesso');
												}	
											} else {
												err.setMsg('-60', 'Il codice Settore di Mercato non è tra quelli ammessi');
											} //if( idSme != null)
											
										} else {
											err.setMsg('-50', 'Il codice Mercato non è tra quelli ammessi');
										} // if(idMer != null)
									} else {
										err.setMsg('-40', 'Il codice Region non è tra quelli ammessi');
									} //if (idReg != null)
								} else {
									err.setMsg('-37', 'Valore Categoria Preventivo non è tra quelli ammessi');
								} //if (idCP != null )
							} else {
								err.setMsg('-35', 'Valore Tipo Struttura non è tra quelli ammessi');
							} //if (idTs != null)		
						} else  {
							err.setMsg('-30', 'Il codice Cliente può essere Non Attivo/Cancellato o Non Corretto');
						} //if (idAcc != null)
							
					} else {
						err.setMsg('-20', 'Il codice FTC non è corretto');
					}//if (idFtc != null)
				} else {
					err.setMsg('-10', 'Il Valore del Sistema Coinvolto non è corretto'); 
				} // if (dSCoinv <> '')
		}catch(Exception e){
			
			system.debug('$$$ exception '+e);
			err.setMsg('-1', Cost.WS_Error_DB+': '+e);
			
			if(sp!=null)
				Database.rollback(sp);
		}
		
		return res;
	}

	/*Dario Buitta 2023-09-08 Pulizia
	static Z_RichiestaPreventivo__c generaRp(InputRp rp, String dSCoinv, String idFtc ){
		
		return new Z_RichiestaPreventivo__c(Z_Mercato__c 			= rp.Mercato,
											Z_SettoreMercato__c 	= rp.SettMerc,
											Z_Cliente__c  			= rp.CliRich, 
											Z_Descrizione__c 		= rp.Descrizione,
											//25/06/2018:ABorsani:sostituzione campo Z_Region__c on Z_Area__c per CRM-1073: nuova org vendita
											//Z_Region__c 			= rp.Region,
											Z_Area__c				= rp.Region,
											//
											Z_NoCantiere__c 		= true,
											Z_CAPCantiere__c 		= 'ND',
											Z_CittaCantiere__c		= 'ND',
											Z_ProvinciaCantiere__c	= 'ND',
											Z_NazioneCantiere__c	= 'Italia',
											Z_MonoSistema__c 		= true,
											Z_DataRicezione__c 		= Date.today(),
											Z_Sistemi__c 			= dSCoinv,
											Z_Stato__c 				= cost.RP_STAGE_APERTA,
											Z_FTC__c 				= idFtc,
											Z_Tipologia_Struttura__c = rp.TipoStr,
											Z_CategoriaOfferta__c 	= rp.CatPrev,
											OwnerId 				= idFtc ,
											Z_Origine__c 			= 'TIPRE');
	}*/
	
	static Z_Offerta__c generaPs(InputRp rp, String dSCoinv, String idFtc, String IdRich, String Idrp, String psName ){
		
		return new Z_Offerta__c ( Z_Stato__c 		= cost.OFFERTA_STAGE_InLavorazione,
								  Name 				= psName,
								  Z_Tipo__c  		= dSCoinv,
								  OwnerId 			= idFtc,
								  Z_Code_Preventivazione__c = IdRich,
								  //25/06/2018:ABorsani:sostituzione campo Z_Region__c on Z_Area__c per CRM-1073: nuova org vendita
								  //Z_Region__c 	= rp.Region,
								  Z_Area__c			= rp.Region,
								  //
								  Z_Preventivista__c = idFtc,
								  Z_Sistemi__c 		= rp.Sistemi,
								  Z_Quantita_QMC__c = rp.QtaQua//,
								  //Z_Richiesta_Preventivo__c = Idrp        /*Dario Buitta 2023-09-08 Pulizia
		);
	}
								 
	
	// Determino la descrizione del Sistema Coinvolto
	Static String descSCoinv( InputRp rp ){
		String descSCoinv = '';
		
		if( rp.SCoinv == '1' ) {
			descSCoinv = 'My Home';
		} else if (rp.SCoinv == '2') {
			descSCoinv = 'Quadri';
		} else if (rp.SCoinv == '3') {
			descSCoinv = 'Terziario Ospedaliero';
		} else if (rp.SCoinv == '4') {
			descSCoinv = 'Terziario Alberghiero';
		} else if (rp.SCoinv == '5') {
			descSCoinv = 'Terziario Generico';
		} else if (rp.SCoinv == '6') {
			descSCoinv = 'BMS';
		} else if (rp.SCoinv == '7') {
			descSCoinv = 'Integrazione terze parti';
		} else {
			descSCoinv = null;			
		}
		return descSCoinv;
	}
	
	// Determimo l'ID del funzionario in base al suo codice FTC
	Static String getFtcId( InputRp rp ){
		String idFtc = null;
		
		List<User> lFtc = [select id
							 from User
							where Z_Cod_FTC_RM__c = :rp.codFTC
							  and IsActive = true
							  and Z_Dimissionario__c = false ];
							   
		if (!lFtc.isEmpty()) {
			idFtc = lFtc[0].id;
		}							   
						
		return idFtc;
	}

	/*Dario Buitta 2023-09-08 Pulizia
	Static String getPsName(Id rpId) {
		string nameRp;
		list<Z_RichiestaPreventivo__c> lrp = [select Name
							 					from Z_RichiestaPreventivo__c		
											   where Id = :rpId ];
		
		if(!lrp.isEmpty()) {
			nameRp = lrp[0].Name;
		}
		
		return nameRp;
	}	*/
	
	// Controllo Correttezza Del Cliente
	Static string getAccId( InputRp rp ){
		String idCli = null;
		
		List<Account> lAcc = [select id
							 from Account
							where id = :rp.CliRich
							  and IsDeleted = false
							  and Z_Stato_Cliente__c = :cost.cliAttivo ];
							   
		if (!lAcc.isEmpty()) {
			idCli = lAcc[0].id;
		}							   
						
		return idCli;
	}
	
	// Recupero ID del richiedente da attribuire al campo "IN CARICO A" del preventivo di sistema
	Static String getRichId( ){
		Offerta__c OffCs = Offerta__c.getInstance(); 
		
		string idrich = offerta_Utils.getCodaRichiedenteId(offCS.Z_CodaRichiedente__c);
		
		if (idRich == null)
			throw new MyException('Non esistono la coda del Richiedente/Preventivista: contattare l\'amministratore del sistema');
				
		return idrich;
	}
	
	// Check Sistemi per il sistema MyHome
	static string checkSistemi(InputRp rp) {
	
		String sis = rp.Sistemi;
		
		List<String> lsis = sis.split(';');
		
		List<Schema.PicklistEntry> listSis = Z_Offerta__c.Z_Sistemi__c.getDescribe().getPicklistValues();
		for (string ls  :lsis) {
			if (checkList(listSis , ls) == null) {
				sis = null;
			}
		}
		
		return sis;	
	}
	
	// Controllo correttezza Region
	static String checkRegion(InputRp rp){
        
        String retVal = null;
        
        //25/06/2018:ABorsani:sostituzione campo Z_Region__c on Z_Area__c per CRM-1073: nuova org vendita
        //List<Schema.PicklistEntry> listRe = Z_RichiestaPreventivo__c.Z_Region__c.getDescribe().getPicklistValues();
        //List<Schema.PicklistEntry> listRe = Z_RichiestaPreventivo__c.Z_Area__c.getDescribe().getPicklistValues(); /*Dario Buitta 2023-09-08 Pulizia
		List<Schema.PicklistEntry> listRe = ConfigurationObject__c.Area__c.getDescribe().getPicklistValues();
        //
        
        return checkList(listRe , rp.Region);
    }
	
	
	// Controllo correttezza Mercato
	static String checkMercato(InputRp rp){
        
        String retVal = null;
        
        //List<Schema.PicklistEntry> listMe = Z_RichiestaPreventivo__c.Z_Mercato__c.getDescribe().getPicklistValues(); /*Dario Buitta 2023-09-08 Pulizia

		if(rp.Mercato=='INDUSTRIALE' || rp.Mercato=='RESIDENZIALE' || rp.Mercato=='TERZIARIO'){retVal = rp.Mercato;}
                    
        return retVal;
    }
	
	// Controllo correttezza Settore di Mercato
	static String checkSettMer(InputRp rp){
        
        String retVal = null;
        
        //List<Schema.PicklistEntry> listSme = Z_RichiestaPreventivo__c.Z_SettoreMercato__c.getDescribe().getPicklistValues();  /*Dario Buitta 2023-09-08 Pulizia
		List<Schema.PicklistEntry> listSme = Z_Progetto__c.Z_Settore_di_Mercato__c.getDescribe().getPicklistValues();
               
        return checkList(listSme , rp.SettMerc);
    }
    
    // Controllo correttezza Tipologia Struttura
	static String checkTipoStruttura(InputRp rp){
        
        String retVal = null;

		/*Dario Buitta 2023-09-08 Pulizia
        List<Schema.PicklistEntry> listTstr = Z_RichiestaPreventivo__c.Z_Tipologia_Struttura__c.getDescribe().getPicklistValues(); 
               
        return checkList(listTstr , rp.TipoStr);*/

		if(rp.TipoStr== 'Privato' || rp.TipoStr == 'Pubblico'){retVal = rp.TipoStr;}
		return retval;
    }
    
    // Controllo correttezza Categoria Preventivo
	static String checkCatPreventivo(InputRp rp){
        
        String retVal = null;
        
        //List<Schema.PicklistEntry> listCatPrev = Z_RichiestaPreventivo__c.Z_CategoriaOfferta__c.getDescribe().getPicklistValues(); /*Dario Buitta 2023-09-08 Pulizia
		List<Schema.PicklistEntry> listCatPrev = Z_Offerta__c.CategoriaPreventivo__c.getDescribe().getPicklistValues();

		return checkList(listCatPrev , rp.CatPrev);
    }
    
    // Controlla se il valore passato nel WS è presente nella PickList 
    static String checkList(List<Schema.PicklistEntry> lAtt , string att) {
    	string retVal = null;
    	for(Schema.PicklistEntry pe: lAtt)
            if(pe.isActive() && pe.getValue() == att){
                retVal = pe.getValue(); 
                break;
            }
            
        return retVal;
    }
	
	//static void restituisciDatiRp(Z_RichiestaPreventivo__c rp, Z_Offerta__c ps, DatiRp datiRp, Error err){ ///*Dario Buitta 2023-09-08 Pulizia
	static void restituisciDatiRp(Z_Offerta__c ps, DatiRp datiRp, Error err){
		//datiRp.ID_Rp_SF = rp.Id;  /*Dario Buitta 2023-09-08 Pulizia
		datiRp.ID_Ps_SF = ps.Id;
		err.setMsg('0', Cost.WS_Valid_Code);					
	}

	global class rigOff {
		string gruppo;
		string idProd;
		integer qtapro;
	}

	global class InputRp{		
		webservice String 	Id_RichPrev_Sf; 	// Z_RichiestaPreventivo__c.ID
		Webservice String	codFTC;				// Codice Ftc per 	
		webservice String 	Mercato;			// Mercato (Z_Mercato__c)
		webservice String 	SettMerc;			// Settore di Mercato (Z_SettoreMercato__c)
		webservice String 	CliRich;			// Cliente Richiedente (Z_Cliente__c ) 
		webservice String	Descrizione;		// Descrizione (Z_Descrizione__c)
		webservice String	Region;				// Region (Z_Region__c)
		webservice String	SCoinv;				// Sistema Coinvolto (Z_Sistemi__c)
		webservice String   Sistemi;			// Sistemi per il Sistema MyHome (Z_Sistemi__c su oggetto Z_Offerta__c)
		webservice String   TipoStr;			// Tipologia Struttura (Z_Tipologia_Struttura__c)
		webservice String   CatPrev;			// Categoria Preventivo (Z_CategoriaOfferta__c)
		webservice Integer  QtaQua;				// Quantità Quadri QMC (Z_Quantita_QMC__c su oggetto Z_Offerta__c)
		
		// webservice list <rigoff> rigoff;		// Lista per gestione gruppi e righe
				
		public InputRp () {
		}
	}
	
	global class Response {
    	
        webservice Error err;
        webservice DatiRp datiRp;
        
        public Response(Error err, DatiRp datiRp)
        {
            this.err	= err;
            this.datiRp= datiRp;
        }
    }
    
   
    global class DatiRp{
    	
    	//webservice String ID_Rp_SF;   /*Dario Buitta 2023-09-08 Pulizia
    	webservice String ID_Ps_SF;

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