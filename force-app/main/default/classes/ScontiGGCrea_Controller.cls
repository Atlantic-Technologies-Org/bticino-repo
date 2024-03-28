/*
*	Autore: 		Roberto Dell'Acqua	
*	Data creazione:	20/04/2015
*	Descrizione:	Pagina di creazione/modifica delle famiglie di sconto
*   Classe di Test: Test_ConsoleFamigliaSconti
*/
public class ScontiGGCrea_Controller {
	
	public List<SelectOption>   ListCodEsic 			{get; set;}
	public List<SelectOption>   ListErCodEsic  			{get; set;}
	public List<String>			ListMFA 				{get; set;}
	public boolean 				AbS1 					{get; set;}
	public boolean 				AbS2 					{get; set;}
	public boolean 				AbS3 					{get; set;}
	public boolean 				AbS4 					{get; set;}
	public boolean 				AbSAM25 				{get; set;}
	public map<String, List<famSconto>>	maplistMfa 		{get; set;}
	public string 				LocalitaCliente			{get; set;}
	
	Id idAccount;
	Id idAccOriginale;
	Account wsAcc;
	String CodiceClienteBic;
	String CodCli;
	String CodSede;
	String CodSedePrinc;
	
	public Z_Richiesta_Sconti_GG__c RichSco{get; set;}
	
	public Prodotto__C cs_prod = Prodotto__C.getInstance();
	
	//*** DA USARSI SOLO NEI METODI DI TEST ***
	public static boolean isTest = false;
	public static Integer testCodEsic; 
	public static Integer testDestEsic;
	public static list<string> testlistFamsco;
	
	public  ScontiGGCrea_Controller(){
		
		try {
		
		// Roberto
		ListMFA = new List<String>();
		maplistMfa = new map<String,List<famSconto>>(); 
		idAccount = apexpages.currentPage().getParameters().get('idAccount');
		idAccOriginale = idAccount;
		
		// Verifico Esistenza Account
		FindAccount(idAccount);
		
		// Carico la richiesta di sconto in essere (non processata)
		loadRichSco(idAccount);
		
		// Carico Codici Esic del cliente se presenti
		loadCodEsic(0, idAccount);
		
		// Carica i dati di famiglie di sconto e relativi valori
		loadMfa();
		
		} catch (exception e) {
			systemMessage.messageError(e.getMessage());
		}
	}
	
	/*
		Ricerca il codice cliente BIC in base all'id Account e recupera 
		il codice destinazione della sede principale nel caso non sia ci siano codici esic aperti 
		su quel codice BIC 
	*/
	void FindAccount (id accId) {
		
		list <String> listcl ;
		
		wsAcc = [Select Z_IDCLIENTE__c, Z_Sede_Principale__c from Account where id = :accId];
		CodiceClienteBic = wsAcc.Z_IDCLIENTE__c;
		
		system.debug('BOBH2O In FindAccount CodiceClienteBic: ' + CodiceClienteBic);
		
		//Separo codice cliente e codice sede
		listcl = CodiceClienteBic.split('-');
		
		CodCli  = listcl[0];
		CodSede = listcl[1];
		CodSedePrinc = listcl[1];
		
		system.debug('BOBH2O In FindAccount CodCli: ' + CodCli);
		system.debug('BOBH2O In FindAccount CodSede: ' + CodSede);
		system.debug('BOBH2O In FindAccount CodSedePrinc: ' + CodSedePrinc);
		
		if (!wsAcc.Z_Sede_Principale__c ) {
			wsAcc = [Select Z_IDCLIENTE__c, Z_Sede_Principale__c
			           from Account 
			          where Z_IDCLIENTE__c like :(CodCli+'-%') 
			            and Z_Sede_Principale__c = true];
			            
			CodiceClienteBic = wsAcc.Z_IDCLIENTE__c;
			
			//Separo codice cliente e codice sede
			listcl = CodiceClienteBic.split('-');
			
			CodSedePrinc = listcl[1];
			
		} 
		
	} 
	
	// Utilizzato per richiamare il metodo loadCodEsic
	// quando viene modificato il cliente da cui ereditare gli sconti
	public void callLoadEsic() {
		loadCodEsic(1, RichSco.Z_AccEreditaSc__c);
	}
	
	// Carica i codici Esic nell'elenco di selezione dei codici ESIC
	// sia per il cliente selezionato per il cliente cliente da cui si vuole ereditare
	// Con Mode = 0 alimenta la lista di selezione del cliente selezionato
	// Con modo = 1 alimenta la lista di selezione del cliente da cui di vuole ereditare
	void loadCodEsic (Integer mode, id accId) {
			
		if (mode == 0 ) {
			ListCodEsic = new List<SelectOption>();
			ListCodEsic.Add(new SelectOption (cost.SCGG_CODESIC, cost.SCGG_CODESIC));
			LocalitaCliente='';
			
		} else {
			
			list<Account> listAcc = [Select Billingcity from Account where id = :accid];
			LocalitaCliente = ( !listAcc.IsEmpty() ? listAcc[0].Billingcity : '' );
			
			ListErCodEsic =  new List<SelectOption>();
			ListErCodEsic.Add(new SelectOption (cost.SCGG_CODESIC, cost.SCGG_CODESIC));
		}
		
		For( Z_Codice_Cliente_Bic_Esic__c CbE : [select Z_Codice_Cliente_Esic__c
												   from Z_Codice_Cliente_Bic_Esic__c
												  where Id_Account__c = :accId
												    and Z_Flag_Obsoleto_Esic__c = false ]  ) {
			
			if( mode == 0 ) {		
				ListCodEsic.Add(new SelectOption (Cbe.Z_Codice_Cliente_Esic__c, Cbe.Z_Codice_Cliente_Esic__c));
			} else {
				ListErCodEsic.Add(new SelectOption (Cbe.Z_Codice_Cliente_Esic__c, Cbe.Z_Codice_Cliente_Esic__c));
			}			
		}
		
		if (mode == 0 )
			ListCodEsic.Add(new SelectOption ('0', 'Nuovi Sconti') );
			
		system.debug('BOBH2O Eredita Da: ' + RichSco.Z_AccEreditaSc__c );		
		//
		// Se Eredita da è vaorizzato e si sta ricaricando una richiesta ancora da
		// approvare, ricarica i codici utilizzati  
		//
		if (RichSco.Z_AccEreditaSc__c != null && mode == 0 ) {
				ListErCodEsic =  new List<SelectOption>();
				For( Z_Codice_Cliente_Bic_Esic__c CbEs : [select Z_Codice_Cliente_Esic__c
												   from Z_Codice_Cliente_Bic_Esic__c
												  where Id_Account__c = :RichSco.Z_AccEreditaSc__c
												    and Z_Flag_Obsoleto_Esic__c = false ]  ) {
			
				ListErCodEsic.Add(new SelectOption (CbEs.Z_Codice_Cliente_Esic__c, CbEs.Z_Codice_Cliente_Esic__c));
												    }						    	
		}
		
		system.debug('BOBH2O loadCodEsic Account: ' + accId);
		system.debug('BOBH2O loadCodEsic Mode: ' + mode);
		system.debug('BOBH2O loadCodEsic Lista Codici ESIC: ' + ListCodEsic);	
	}
		
	/* 
		Carica la richiesta di sconto.
	*/
	void loadRichSco(id accId) {
		
		list<Z_Richiesta_Sconti_GG__c> rs = [Select id, name, Z_AccountId__c, Z_AccountId__r.Name,
													Z_AccEreditaSc__c, Z_EsicEreditaSc__c, Z_Cliente_Esic_Eredita_da__c,
													Z_CodCli_Esic__c, Z_Processata__c, Z_Canale_Vendita__c,
													(Select Z_Prodotto__r.ProductCode, Z_Sconto__c, Z_Sconto_2__c, 
													        Z_Sconto_3__c, Z_Sconto_4__c, Z_Sconto_AM25__c, 
													        Z_FSconto__c, Z_RichSco__c, Z_Sc1_Or__c, Z_Sc2_Or__c,
													        Z_Sc3_Or__c, Z_Sc4_Or__c, Z_ScAM25_Or__c, Z_Canale_Vendita__c
													   From Scontistiche_GG__r) 
											   from Z_Richiesta_Sconti_GG__c
											   where Z_AccountId__c = :accId
											   and Z_Processata__c = false];
										   
		if (!rs.IsEmpty() )  {
			RichSco = rs[0];
		} else {
			RichSco = new Z_Richiesta_Sconti_GG__c(Z_AccountId__c = accId);
			RichSco.Z_CodCli_Esic__c = null;
			RichSco.Z_EsicEreditaSc__c = null;
			RichSco.Z_Canale_Vendita__c = 'NC';
											 
		}
	}
	
	/* Imposta la pagian di gestione degli sconti caricando:
		Macrofamigie e relative famiglie di sconto
		Valori sconti presenti in BIC
		Se non ci sono valori in BIC viene richiamato il WS verso esic per 
		recuperare i dati presenti per quella cliente BIC o i dati della destinazione principale 
	*/
	public void loadMfa() {
		
		system.debug('In LoadMFA');
		
		// Pulisco la mappa e la lista delle famiglie di sconto
		ListMFA.Clear();
		maplistMfa.clear();
		
		// Verifico Esistenza Account
		// Imposta l'id Account in base alla selezione del codice Esic da cui ereditare
		system.debug('In LoadMFA - CLIENTE ORIGINALE ' + RichSco.Z_CodCli_Esic__c);
		system.debug('In LoadMFA - CLIENTE EREDITA ' + RichSco.Z_AccEreditaSc__c);
		
		if (RichSco.Z_AccEreditaSc__c == null) { 
			system.debug('BOBH2O loadMfa ID CLIENTE ORIGINALE = NULL' + RichSco.Z_AccEreditaSc__c );
			idAccount = RichSco.Z_AccountId__c;
		} else {	
			system.debug('BOBH2O loadMfa ID CLIENTE EREDITA DA <> NULL' + RichSco.Z_AccEreditaSc__c );
			idAccount =  ( RichSco.Z_CodCli_Esic__c <> cost.SCGG_CODESIC  &&  RichSco.Z_CodCli_Esic__c <> null)
						 ? RichSco.Z_AccountId__c : RichSco.Z_AccEreditaSc__c;
			system.debug('BOBH2O loadMfa ID CLIENTE EREDITA DA <> NULL' + idAccount );
		}	
		
		FindAccount(idAccount);
		
		// Mappa abilitazioni famigli di sconto
		map<String ,   Z_AbilitaFS__c > mapAbilitazioneFs = new map<String ,   Z_AbilitaFS__c>();
		// Mappa sconti presenti in BIC
		map<String , Z_Scontistica_GG__c > mapScontiGG = new map<String , Z_Scontistica_GG__c >();
		              
		List<Z_AbilitaFS__c> lfamsco = [Select id, name, Z_FSconto__c, Z_Abilitata__c , 
											   Z_Abilita_Sconto_1__c, Z_Abilita_Sconto_2__c,
											   Z_Abilita_Sconto_3__c, Z_Abilita_Sconto_4__c,
											   Z_Abilita_Sconto_AM25__c, Z_Obsoleta__c, Z_MFA__c,
											   Z_MFA__r.ProductCode
									    from Z_AbilitaFS__c
									    order by Z_MFA__r.ProductCode ];
									    
		// Imposta Variabili abilitazione colonna sconto
		if (!lfamsco.IsEmpty()) {
			setAbsetAbilitaSconti(lfamsco);
		}
		
		map<String , Z_Scontistica_GG__c > mapScEsic = new map<String , Z_Scontistica_GG__c >();
		
		// Recupero il codice ESIC di riferrimento per la chiamata al WS verso ESIC
		// Se il cliente ha già dei codici Esic Abilitati può solo ereditare da quelli
		// Se non ha codici esic abilitati, può ereditare dai codici esic del cliente specificato
		// nel campo "Eredita Da"
		String codEsic = RichSco.Z_CodCli_Esic__c <> cost.SCGG_CODESIC ? RichSco.Z_CodCli_Esic__c : RichSco.Z_EsicEreditaSc__c;
		
		system.debug('BOBH2O 1 - loadMfa Codice CLiente ESIC: ' + codEsic );
		system.debug('BOBH2O 1 - loadMfa Codice MapEsic: ' + mapScEsic );
		system.debug('BOBH2O 1 - loadMfa Costante: ' + cost.SCGG_CODESIC );
		
		if(codEsic <> cost.SCGG_CODESIC && CodEsic <> '0') {
			// Mappa sconti preseti su Esic
			system.debug('BOBH2O loadMfa Prima di Chiamata WsSconti' + codEsic );
			mapScEsic = WsSconti();
			
			system.debug('BOBH2O Mappa Esic: ' + mapScEsic );
		}
	
		// Raggruppamento Macrofamiglie/Famiglie di sconto dei dati delle richiesta Sconto 
		for (Z_Scontistica_GG__c scontiGG :RichSco.Scontistiche_GG__r ) {
			mapScontiGG.put(scontiGG.Z_Prodotto__r.ProductCode + '|' +  scontiGG.Z_FSconto__c , scontiGG );		
		}
		
		Z_Scontistica_GG__c tmpScGG;
		
		// Estrazione Famiglie di Sconto raggruppate per macrofamiglia
		for (Z_AbilitaFS__c abFsco :lfamsco ) {		
			
			if ( mapScontiGG.containsKey(abfsco.Z_MFA__r.ProductCode + '|' + abfsco.Name ) ) 
				tmpScGG = mapScontiGG.get(abfsco.Z_MFA__r.ProductCode + '|' + abfsco.Name );
			else {
				if (!mapScEsic.IsEmpty()) {
					system.debug('BOBH2O loadMfa ABILITAFAMSCONTO: ' + abfsco.name );
					system.debug('BOBH2O loadMfa CONTAINSKEY: ' + mapScEsic.containsKey(abfsco.Name) );
					
					if ( mapScEsic.containsKey(abfsco.Name))  { 
						tmpScGG = mapScEsic.get(abfsco.Name);
						tmpScGG.Z_Prodotto__c = abfsco.Z_MFA__c;
					}
					else	
						tmpScGG =  new Z_Scontistica_GG__c(Z_prodotto__c = abfsco.Z_MFA__c, Z_Fsconto__c=abfsco.Name);
				} else {
					tmpScGG =  new Z_Scontistica_GG__c(Z_prodotto__c = abfsco.Z_MFA__c, Z_Fsconto__c=abfsco.Name);
				} //if (!mapScEsic.IsEmpty())		
				System.debug('BOBH2O tmpScGG: ' + tmpScGG );
			}
			if (!maplistMfa.containsKey(abFsco.Z_MFA__r.ProductCode) ) {
				maplistMfa.put(abFsco.Z_MFA__r.ProductCode, new list<famSconto> { new famSconto (abFsco, tmpScGG ) } );
				ListMFA.Add(abFsco.Z_MFA__r.ProductCode);
			} else {
				maplistMfa.get(abFsco.Z_MFA__r.ProductCode).add(new famSconto (abFsco, tmpScGG ) );
			}
		}
	} 
	
	/* Carica Sconti Da Anagrafica Esic	
	*/
	public map<String , Z_Scontistica_GG__c > WsSconti () {
		
		list <String> listclEsic ;
		Integer CodCliEsic;
		Integer CodSedeEsic;
		
		system.debug('BOBH2O In Metodo WsSconti');
		
		// Mappa sconti presenti su ESIC
		map<String , Z_Scontistica_GG__c > mapScGGEsic = new map<String , Z_Scontistica_GG__c >();
		
		// Recupero il codice ESIC di riferrimento per la chiamata al WS verso ESIC
		// Se il cliente ha già dei codici Esic Abilitati può solo ereditare da quelli
		// Se non ha codici esic abilitati, può ereditare dai codici esic del cliente specificato
		// nel campo "Eredita Da"
		system.debug('BOBH2O In Metodo WsSconti-RichSco.Z_CodCli_Esic__c ' + RichSco.Z_CodCli_Esic__c );
		system.debug('BOBH2O In Metodo WsSconti-cost.SCGG_CODESIC ' + cost.SCGG_CODESIC );
		system.debug('BOBH2O In Metodo WsSconti-RichSco.Z_EsicEreditaSc__c ' + RichSco.Z_EsicEreditaSc__c );
		
		String codEsic = ( RichSco.Z_CodCli_Esic__c <> cost.SCGG_CODESIC &&
						   RichSco.Z_CodCli_Esic__c <> null) ? RichSco.Z_CodCli_Esic__c : RichSco.Z_EsicEreditaSc__c; 
		// Variabile utilizzata per la valorizzazione del Canale di vendita solo nel
		// caso di Codice Esic del cliente richiedente e non in fase di "eredita"				   
		Boolean valCanVen = ( RichSco.Z_CodCli_Esic__c <> cost.SCGG_CODESIC &&
						      RichSco.Z_CodCli_Esic__c <> null);
						      						   
	 	system.debug('BOBH2O In Metodo WsSconti-Codice Esic ' + codEsic );	
		if (codEsic <> null ) {
			
			// Separo il codice cliente esic dal relativo codice Sede
			
			//Separo codice cliente e codice sede
			listclEsic  = codEsic.split('-');
			CodCliEsic  = Integer.ValueOf(listclEsic[0]);
			CodSedeEsic = Integer.ValueOf(listclEsic[1]);
			
			system.debug('BOBH2O WsSconti CODESIC: ' + CodCliEsic );
			system.debug('BOBH2O WsSconti DESTESIC: ' + CodSedeEsic );
			
			system.debug('BOBH2O WsSconti CLIENTE: ' + CodCli );
			system.debug('BOBH2O WsSconti SEDE: ' + CodSede );
		
			//Dichiaro classe web service
			WS_CondizioniCliente.CondizioniClientePort ccp = new WS_CondizioniCliente.CondizioniClientePort();
			
			//Invocazione metodo e stampa risultati con cliente selezionato
			list < WS_CondizioniCliente.outputCondizioniCliente > listScEsic;
			if(!isTest)
				listScEsic = ccp.getCondAnagCliente(integer.ValueOf(CodCli), integer.ValueOf(CodSede), null);
			else{
				//*** PARTE ESEGUITA NEI METODI DI TEST ***				
				List<WS_CondizioniCliente.outputCondizioniCliente> testListOCC = new List<WS_CondizioniCliente.outputCondizioniCliente>(); 			
				WS_CondizioniCliente.outputCondizioniCliente sconto;
				
				for (integer i=0; i < testlistFamsco.size(); i++) {
					sconto = new WS_CondizioniCliente.outputCondizioniCliente();		
							
					sconto.codiceCliente = testCodEsic;
		        	sconto.codiceSede    = testDestEsic;
			        sconto.famigliaSc    = testlistFamsco[i];
			        sconto.sc1           = 10;
			        sconto.sc2           = 11;
			        sconto.sc3           = 12;
			        sconto.sc4           = 13;
			        sconto.scAm251       = 14;
			        	
		        	testListOCC.Add(sconto);
				}
				listScEsic = testListOCC;
			}
					
			system.debug('BOBH2O WsSconti LISTESIC: ' + listScEsic );
		
			if (listScEsic.isEmpty() ) 	
				//Invocazione metodo e stampa risultati con cliente sede principale
				listScEsic = ccp.getCondAnagCliente(integer.ValueOf(CodCli),integer.valueOf(CodSedePrinc),null);
			
			// Aggreghiamo i dati
			for ( WS_CondizioniCliente.outputCondizioniCliente occ :listScEsic ) {
				// Visto il il WS ritorna tutte le condizioni per tutti i clienti ESIC che 
				// hanno quel codice BIC impostato, devo verificare di prendere le 
				// condizioni corrispondenti al codice ESIC selezionato nella maschera 
				
				if (occ.codiceCliente == CodCliEsic && occ.codiceSede == CodSedeEsic ) {
					
					system.debug('BOBH2O WsSconti OCC-CODESIC: ' + occ.codiceCliente );
					system.debug('BOBH2O WsSconti CODESIC: ' + CodCliEsic );
					system.debug('BOBH2O WsSconti OCC-DESTESIC: ' + occ.codiceSede );
					system.debug('BOBH2O WsSconti DESTESIC: ' + CodSedeEsic );
					system.debug('BOBH2O WsSconti FAMIGLIASCONTO: ' + occ.famigliaSc );
					system.debug('BOBH2O WsSconti FAMIGLIASCONTO: ' + occ.sc1 );
					system.debug('BOBH2O WsSconti FAMIGLIASCONTO: ' + occ.sc2 );
					system.debug('BOBH2O WsSconti FAMIGLIASCONTO: ' + occ.sc3 );
					system.debug('BOBH2O WsSconti FAMIGLIASCONTO: ' + occ.sc4 );
					system.debug('BOBH2O WsSconti FAMIGLIASCONTO: ' + occ.scAm251 );
					system.debug('BOBH2O WsSconti CanaleVendita: ' + occ.canale );
					
					// Se lo sconto è disabilitato, imposto a zero lo sconto se è valorizzato
					setScontoZero( occ );
										
					mapScGGEsic.put( occ.famigliaSc, new  Z_Scontistica_GG__c (Z_FSconto__c = occ.famigliaSc, 
																			   Z_Sconto__c = occ.sc1, 
																			   Z_Sconto_2__c = occ.sc2, 
															        		   Z_Sconto_3__c = occ.sc3, 
															        		   Z_Sconto_4__c = occ.sc4, 
															        		   Z_Sconto_AM25__c = occ.scAm251,
															        		   Z_Sc1_Or__c = occ.sc1, 
																			   Z_Sc2_Or__c = occ.sc2, 
															        		   Z_Sc3_Or__c = occ.sc3, 
															        		   Z_Sc4_Or__c = occ.sc4, 
															        		   Z_ScAM25_Or__c = occ.scAm251,
															        		   Z_Canale_Vendita__c = valCanVen ? occ.canale : null,
															        		   Z_Esic_Eredita_Sconti_Da__c = occ.altraDestSconti));
															        		   
					// Valorizzo la destinazione Esic da cui il codice Esic eredita gli sconti
					RichSco.Z_Cliente_Esic_Eredita_da__c = occ.altraDestSconti;
																        		   
				}// if (occ.codiceCliente == CodCliEsic && occ.codiceSede == CodSedeEsic )
			}
			
		} // if(codEsic <> null)
		
		return mapScGGEsic;
	} 
	
	// Se lo sconto non è abilitato azzero il valore
	//
	public WS_CondizioniCliente.outputCondizioniCliente setScontoZero( WS_CondizioniCliente.outputCondizioniCliente occ1 ) {
		
		
		system.debug('BOBH2O setScontoZero: ' + AbS1 );
		system.debug('BOBH2O setScontoZero: ' + AbS2 );
		system.debug('BOBH2O setScontoZero: ' + AbS3 );
		system.debug('BOBH2O setScontoZero: ' + AbS4 );
		system.debug('BOBH2O setScontoZero: ' + AbSAM25 );
		
		occ1.sc1 = AbS1 ? occ1.sc1 : 0 ; 
		occ1.sc2 = AbS2 ? occ1.sc2 : 0 ;
		occ1.sc3 = AbS3 ? occ1.sc3 : 0 ;
		occ1.sc4 = AbS4 ? occ1.sc4 : 0 ;
		occ1.scAm251 = AbSAM25 ? occ1.scAm251 : 0 ;  
		
		return occ1; 
	}
	
	void setAbsetAbilitaSconti( list<Z_AbilitaFS__c> lfamsco ) {
	
		AbS1 	= lfamsco[0].Z_Abilita_Sconto_1__c;
		AbS2 	= lfamsco[0].Z_Abilita_Sconto_2__c;
		AbS3 	= lfamsco[0].Z_Abilita_Sconto_3__c;
		AbS4 	= lfamsco[0].Z_Abilita_Sconto_4__c;
		AbSAM25 = lfamsco[0].Z_Abilita_Sconto_Am25__c;
		
		
		system.debug('BOBH2O setAbsetAbilitaSconti: ' + AbS1 );
		system.debug('BOBH2O setAbsetAbilitaSconti: ' + AbS2 );
		system.debug('BOBH2O setAbsetAbilitaSconti: ' + AbS3 );
		system.debug('BOBH2O setAbsetAbilitaSconti: ' + AbS4 );
		system.debug('BOBH2O setAbsetAbilitaSconti: ' + AbSAM25 );
	} 
	
	public class famSconto {
		
		public Z_AbilitaFS__c famSco {get;set;} 
		public Z_Scontistica_GG__c scoGG {get;set;}
		
		public famSconto(Z_AbilitaFS__c famSco, Z_Scontistica_GG__c scGG ) {
			this.famSco = famSco;
			scoGG = scGG;
		}
	}
	
	public void salva(){
		
		Boolean newRich = false;
		boolean scOk;		
		list <Z_Scontistica_GG__c> listScGG = new list <Z_Scontistica_GG__c>();
		list <Z_Scontistica_GG__c> listToDelete = new list <Z_Scontistica_GG__c>();
		list <famSconto> listClonefs = new list <famSconto>();
		savepoint sp;
		
		try {
			sp = database.setSavepoint();
				
			if(RichSco.Id == null) {
				newRich = true;
				system.debug('BOBH2O Nuova richiesta');
			}
			// Salvo la testata
			upsert RichSco;
			system.debug('BOBH2O ID RICHIESTA SCONTO' + RichSco.Id );
			
			for (List <famSconto> listfs : maplistMfa.values() ) {
				system.debug('BOBH2O Lista Famiglie di sconto: ' + listfs );
				for (famSconto fs : listfs ) {
					
					//Verifico se la Famiglia di sconto non ha sconti impostati ed evito il salvataggio
					boolean fsToDelete = false;
					scOk = CheckRigaZeroSconti ( fs );
					
					system.debug('BOBH2O CheckRigaZeroSconti Riga da Cancellare : ' +  scOk );					
					system.debug('BOBH2O fs.scoGG: ' +  fs.scoGG ); 
					if ( fs.scoGG.Z_RichSco__c == null ) { 
						//system.debug('BOBH2O ZZZZZ  Valorizzo ID del padre: ' +  fs.scoGG ); 
						fs.scoGG.Z_RichSco__c = RichSco.Id;
						system.debug('BOBH2O ID del padre VALORIZZATO: ' +  fs.scoGG ); 
						listClonefs.Add(fs);
						
					} else {
						if ( fs.scoGG.Id <> null ) 
							fsToDelete = true;
					}
										
					if ( scOk ) { 
						system.debug('BOBH2O Aggiungo alla lista ' +  fs.scoGG );
						listScGG.Add(fs.scoGG);
					} else {
						if (fsToDelete) {
							system.debug('BOBH2O Aggiungo alla lista DELETE' +  fs.scoGG );
							listToDelete.Add(fs.scoGG);
						}
					system.debug('BOBH2O NON AGGIUNGO ALLA LISTA ' +  fs.scoGG );
					}		
				}		
			}
			
			// Se il Canale GG è valorizzato nelle righe, lo valorizzo anche nella testata
			RichSco.Z_Canale_Vendita__c = listScGG[0].Z_Canale_Vendita__c == null ? 'NC' :listScGG[0].Z_Canale_Vendita__c ;
			
			// Salvo le righe
			upsert listScGG;
			
			// Cancello le righe a zero 
			if (listToDelete.Size() > 0 )
				delete listToDelete;
			
			systemMessage.messageConfirm('Salvataggio avvenuto Correttamente');
			
		} catch (exception e)
		{
			if (sp <> null)
				database.rollback(sp);
				
			systemMessage.messageError(e.getMessage());
			
			if (newRich) 
				RichSco = RichSco.Clone(false,false);
				
			if (!listClonefs.IsEmpty())
				for (famSconto clfs : listClonefs ) {
					clfs.scoGG = clfs.scoGG.Clone(false,false);
					
					if (newRich)
						clfs.scogg.Z_RichSco__c=null;
				}
		}
	}
	
	// Controllo se tutti gli sconti sono a zero o nulli ed in questo caso ritorno 
	// una variabile boolean per cancellare il salvataggio della macrofamiglia.
	public boolean CheckRigaZeroSconti ( famSconto fs ) {
		boolean scOk = true;
		
		system.debug('BOBH2O CheckRigaZeroSconti FamSco : ' +  fs.scoGG.Z_FSconto__c);
		system.debug('BOBH2O CheckRigaZeroSconti Sconto1: ' +  fs.scoGG.Z_Sconto__c );
		system.debug('BOBH2O CheckRigaZeroSconti Sconto2: ' +  fs.scoGG.Z_Sconto_2__c );
		system.debug('BOBH2O CheckRigaZeroSconti Sconto3: ' +  fs.scoGG.Z_Sconto_3__c );
		system.debug('BOBH2O CheckRigaZeroSconti Sconto4: ' +  fs.scoGG.Z_Sconto_4__c );
		system.debug('BOBH2O CheckRigaZeroSconti ScontoAM25: ' +  fs.scoGG.Z_Sconto_AM25__c );

		if ( (fs.scoGG.Z_Sconto__c      == 0 || fs.scoGG.Z_Sconto__c   == null ) &&
		     (fs.scoGG.Z_Sconto_2__c    == 0 || fs.scoGG.Z_Sconto_2__c == null ) && 
		     (fs.scoGG.Z_Sconto_3__c    == 0 || fs.scoGG.Z_Sconto_2__c == null ) && 
		     (fs.scoGG.Z_Sconto_4__c    == 0 || fs.scoGG.Z_Sconto_2__c == null ) && 
		     (fs.scoGG.Z_Sconto_AM25__c == 0 || fs.scoGG.Z_Sconto_2__c == null ) ) {
			 scOk = false;
			 
			 system.debug('BOBH2O CheckRigaZeroSconti FLAG BAD RIGA: ' + scOk );
		}

		return Scok;
	}
	
	public PageReference annulla(){
		return new PageReference('/'+idAccOriginale);
	}
  	
}