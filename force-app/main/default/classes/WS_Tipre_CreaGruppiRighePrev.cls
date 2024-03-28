/*	Descrizione	: Crea gruppi e righe per un preventivo di sistema  da Bticino Academy o lo modifica
*	Autore 		: R.DellAcqua			
*   Classe test : Test_tipre.cls		
**/

global class WS_Tipre_CreaGruppiRighePrev {
	webservice static Response upsertGruppiRighe(InputGrRi RichGrRi){
		
		Error err  = new Error();
		// DatiGr datiGR = new DatiGR();
		// Response res  = new Response(err, datiGR);
		Response res  = new Response(err );
		List<Z_Offerta__c> lOff = new List<Z_Offerta__c>();
		
		set<id> setProdId = new set<id>();
		set<id> setPr2Id  = new set<id>();
		
		Z_Gruppo_offerta__c	newGrpOff;
		
		system.debug('BOBH2O : ' + RichGrRi );
		
		Savepoint sp;
		try{
				//Controllo l'esistenza del preventivo di sistema
				if ( checkPs(RichGrRi.IdPsGr, lOff ) )  {
					// Verifico che la lista non sia vuota
					
					// Mappa gruppo con il record corrispondente 
					map< String, Z_Gruppo_offerta__c> mapgr = new map< String, Z_Gruppo_offerta__c>();
					
					// Mappa il prodotto sui rispettivi gruppi di appartenenza
					map< Id, List<grRiOff>> mapPrdGr = new map< Id, List<grRiOff>>();
					
					if (checkRighe ( RichGrRi.grRiOff, setProdId, setPr2Id, mapgr, mapPrdGr,RichGrRi.IdPsGr )){
						// Recupero il listino RR di riferimento Standard Attivo
						Id lsStd = lOff[0].Z_listino_ID__c;
						Id lsExt = lOff[0].Z_Listino__c;
						
						List<sObject> listSObjs = new List<sObject>();
						
						if(!Offerta_Utils.RecuperaListinoGG(listsObjs)){
                    		err.setMsg('-20', 'Listino GG di Riferimento non esistente o non attivo');
                    	}else{
                    		
                    		List<Id> listPbs = new List<Id>();
							List<Id> listEstList = new List<Id>();
							
						    Z_Listino__c	ListExtGG = new Z_Listino__c(), estListinoFornit = new Z_Listino__c();
    						Pricebook2		PbListinoGG = new Pricebook2(), pbFornit = new Pricebook2();
    						boolean			isListinoGG;
						    Prodotto__c prodCs = Prodotto__c.getInstance();
                    		
                    		// Recupero il listino GG di riferimento e la su estenzione
                    		loadLstRif( listSObjs, listPbs, listEstList, pbListinoGG, ListExtGG );
                    		
                    		// Recupero il listino Fornitore di riferimento e la sua estensione
                    		listSObjs.Clear();
                    		Offerta_Utils.RecuperaListinoFornitori(prodCS.Z_ListFornitori__c, listSObjs);
                    		loadLstRif( listSObjs, listPbs, listEstList, pbFornit, estListinoFornit );
                    		
                    		// Aggiungo alla lista Id di listino, il listino di riferimento RR 
                    		// e la sua estensione
                    		listPbs.Add(lOff[0].Z_listino_ID__c);
							listEstList.Add(lOff[0].Z_Listino__c);
							
							// Valorizzo il savePoint per la gestione del RollBack
							sp = database.SetSavepoint();
							
							// Creazione dei Gruppi
							insert mapgr.Values();
                    		
                    		// Creo Struttura righe offerta
                    		List<Z_RigaOfferta__c> rgof = new List<Z_RigaOfferta__c>();
                    		
                    		isListinoGG = false;
                    		Z_RigaOfferta__c ro;
                    		
                    		for(Product2 Prod: [Select Id,Z_Costo_produzione__c, ProductCode,Z_NON_BT_LG__c,
            									(Select UnitPrice,Pricebook2.Name,Pricebook2Id From PricebookEntries 
                                               	 Where Pricebook2Id in :listPbs and isActive=true),
                                              	(Select Z_PrezzoVariabile__c,Z_Listino__r.Name From Estensioni_prezzi_prodotti__r
                                              	 where Z_Listino__c in :listEstList)
		                                  From Product2
		                                  Where Id IN :setProdId ]) {
		                                  	
		                                  	// Cerco il prodotto nella mappa per ottenre il gruppo di appartenenza
		                                  	if (mapPrdGr.ContainsKey(Prod.Id)) {
		                                  		List<grRiOff> gr = mapPrdGr.get(Prod.Id);
		                                  		
		                                  		For(grRiOff grup :gr)  {
		                                  			
		                                  			ro                      = new Z_RigaOfferta__c();
								                    ro.Z_Offerta__c         = RichGrRi.IdPsGr;
								                    ro.Z_Prodotto__c        = Prod.Id;
								                    ro.Z_GruppOfferta__c    = mapgr.get(grup.NomeGr).Id;
								                    ro.Z_Costo__c           = prod.Z_Costo_produzione__c;
								                    ro.Z_Posizione__c 		= grup.NPosRi;
								                    ro.Z_Quantity__c		= grup.QtaRi;
								                    
								                    
								                    if(!prod.PriceBookEntries.isEmpty()){
                        
								                        //if(!prod.ProductCode.startsWith(prodCS.Z_CodProdFornitori__c)){	//Prodotto NON associato al listino fornitori
								                        if(!prod.Z_NON_BT_LG__c){
								                        	
								                        	if(!isListinoGG){	//Il listino sull'offerta NON e' GG
								                        		
									                        	for(PriceBookEntry pbe:prod.PriceBookEntries)	
									                        		if(!pbe.Pricebook2.Name.startsWith(Cost.LISTINO_GG) && (pbFornit==null || (pbFornit!=null && pbe.Pricebook2Id!=pbFornit.Id)))
									                        			ro.Z_PrezzoListinoFisso__c = pbe.UnitPrice;
									                        		else
									                        			if(pbe.Pricebook2.Name.startsWith(Cost.LISTINO_GG))
									                        				ro.Z_ListinoGG_Fisso__c = pbe.UnitPrice;		//Prezzo del listino GG	
								                        	}else{
								                        		//Il listino sull'offerta e' GG
								                        		//for(PriceBookEntry pbe:prod.PriceBookEntries)	
									                        	//	if(pbe.Pricebook2Id!=pbFornit.Id){
									                        	//		ro.Z_PrezzoListinoFisso__c = pbe.UnitPrice;
									                        	//		ro.Z_ListinoGG_Fisso__c = pbe.UnitPrice;	//Prezzo del listino GG
									                        	//	}			
								                        	} //else if(!isListinoGG)
								                        	
								                        }else{
								                        	
								                        	//Prodotto associato al listino fornitori
								                        	for(PriceBookEntry pbe:prod.PriceBookEntries)	
									                        	if(pbe.Pricebook2Id==pbFornit.Id)
									                        		ro.Z_PrezzoListinoFisso__c = pbe.UnitPrice;	//Prezzo del listino fornitori
									                        	else
									                        		if(pbe.Pricebook2.Name.startsWith(Cost.LISTINO_GG))
									                        			ro.Z_ListinoGG_Fisso__c = pbe.UnitPrice;	//Prezzo del listino GG
								                        	
								                        }
								                        
								                        //PriceBookEntry pbe = prod.PriceBookEntries[0];
								                        //ro.Z_PrezzoListinoFisso__c = pbe.UnitPrice;
								                    } //if(!prod.PriceBookEntries.isEmpty())
								                    
								                    //20/11/2012:ABorsani: controllo esistenza prezzo listino
													if(ro.Z_PrezzoListinoFisso__c==null)
														ro.Z_NoPrezzoListino__c = true;
													
													//12/02/2013:ABorsani: controllo esistenza prezzo listino GG	
													//if(!loff[0].Z_Richiesta_Preventivo__r.Z_VenditaDiretta__c && ro.Z_ListinoGG_Fisso__c==null)   /*Dario Buitta 2023-09-08 Pulizia
				                                    if(ro.Z_ListinoGG_Fisso__c==null) ro.Z_NoPrezzoListinoGG__c = true;
								                    				
								                    /* Parte calcolo prezzo prodotti con prezzo variabile.
								                       NON devono arrivare da tipre.
								                    if(!prod.Estensioni_prezzi_prodotti__r.isEmpty()){
								                        
								                        //if(!prod.ProductCode.startsWith(prodCS.Z_CodProdFornitori__c)){ //Prodotto NON associato al listino fornitori
								                        if(!prod.Z_NON_BT_LG__c){
								                        	
								                        	if(!isListinoGG){	//Il listino sull'offerta NON e' GG
								                        		
									                        	for(Z_PriceBookEntry__c pbeEx:prod.Estensioni_prezzi_prodotti__r)
										                        	if(!pbeEx.Z_Listino__r.Name.startsWith(Cost.LISTINO_GG) && (estListinoFornit==null || ( estListinoFornit!=null  && pbeEx.Z_listino__c!=estListinoFornit.Id)))
										                        		ro.Z_PrezzoUnitarioVariabile__c = pbeEx.Z_PrezzoVariabile__c;
										                        	else
										                        		if(pbeEx.Z_Listino__r.Name.startsWith(Cost.LISTINO_GG))
										                        			ro.Z_ListinoGG_Var__c = pbeEx.Z_PrezzoVariabile__c;
								                        	}else
								                        		
								                        		//Il listino sull'offerta e' GG
								                        		for(Z_PriceBookEntry__c pbeEx:prod.Estensioni_prezzi_prodotti__r)
								                        			if(pbeEx.Z_Listino__c!=estListinoFornit.Id){
								                        				ro.Z_PrezzoUnitarioVariabile__c = pbeEx.Z_PrezzoVariabile__c;
								                        				ro.Z_ListinoGG_Var__c = pbeEx.Z_PrezzoVariabile__c;
								                        			}
								                        }else{
								                        	
								                        	//Prodotto associato al listino fornitori
								                        	for(Z_PriceBookEntry__c pbeEx:prod.Estensioni_prezzi_prodotti__r)
								                        		if(pbeEx.Z_Listino__c==estListinoFornit.Id)
								                        			ro.Z_PrezzoUnitarioVariabile__c = pbeEx.Z_PrezzoVariabile__c;	//Prezzo del listino fornitori
								                        		else
									                        		if(pbeEx.Z_Listino__r.Name.startsWith(Cost.LISTINO_GG))
									                        			ro.Z_ListinoGG_Var__c = pbeEx.Z_PrezzoVariabile__c;			//Prezzo del listino GG
								                        		
								                        }
								                        
								                    } //if(!prod.Estensioni_prezzi_prodotti__r.isEmpty())
								                    */
								                    
								                    system.debug('### ro: '+ro);
								                    rgof.add(ro);
	                                  		}
		                                  	}
		                                  } //for(Product2
		                                  
		                                  If (!rgof.IsEmpty()) {
		                                  	Insert rgof;	
		                                  	
		                                  	err.setMsg('0', Cost.WS_Valid_Code);	
		                                  } 
		                                  
                    		
						} //!Offerta_Utils.RecuperaListinoGG(listsObjs)
                   
					} else {
						// Alcuni articoli passati non sono presenti in archivio 
						err.setMsg('-10', 'Alcuni prodotti non sono presenti a DB'); 
					}
					
				}
				
		}catch(Exception e){
			
			system.debug('$$$ exception '+e);
			err.setMsg('-1', Cost.WS_Error_DB+': '+e);
			
			if(sp!=null)
				Database.rollback(sp);
		}
		
		return res;
	}
	
	// Controllo Correttezza Dell'id del Preventivo di sistema
	Static boolean checkPs( string Idps, List<Z_Offerta__c> lOff){
		boolean retval = false;
		
		List<Z_Offerta__c> lOfferta = [select id, Z_Listino__c, Z_listino_ID__c//, /*Dario Buitta 2023-09-08 Pulizia
											  //Z_Richiesta_Preventivo__r.Z_VenditaDiretta__c   /*Dario Buitta 2023-09-08 Pulizia
							 		     from Z_Offerta__c
										where id = :Idps ];
							   
		if (!lOfferta.isEmpty()) {
			lOff.Add( lOfferta[0] );
			retval = true;
		}							   
						
		return retval;
	}
			
	//Estraggo il listino standard GG e la sua estensione
	// Valorizza i listini di riferimento GG e Fornitore in base ai parametri passati. 
	Static void loadLstRif (List<Sobject> listsObjs, List<Id> listPbs, 
	                        List<Id> listEstList, Pricebook2 PbListinoGG,
	                        Z_Listino__c ListExtGG )  {

	  	for(sObject sObj: listsObjs)
    		if(sObj instanceOf Pricebook2){
    			
    			PriceBook2 tmpPb2 = (Pricebook2)sObj;
    			
    			PbListinoGG.Id = tmpPb2.id;
								    			                 	
    			listPbs.add(PbListinoGG.Id);
    		}else
    			if(sObj instanceOf Z_Listino__c){
    				
    				Z_Listino__c tmpLexGG = (Z_Listino__c) sObj;
    				
    				ListExtGG.id = tmpLexGG.id;
    				// ListExtGG.Name = tmpLexGG.Name;
					listEstList.add(ListExtGG.Id);
		}
	}
	
	// Controllo Righe Preventivo di sistema e creazione struttura gruppi
	Static boolean checkRighe( List<grRiOff> lgrri, set<id> setProdId,
							   set<id> setPr2Id,
							   map< String, Z_Gruppo_offerta__c> mapgr,
							   map< Id, List<grRiOff>> mapPrdGr,
							   Id idps ){
		boolean retval = false;
		
				
		
		if (!lgrri.isEmpty()) {
			/* 	La lista delle righe non è vuota allora valorizzo un lista con
				gli id dei prodotti che sono stai passati con il ciclo for seguente
			*/
			for ( grRiOff grri :lgrri){
				if( grri.ProRi != null && grri.NomeGr != null) {
					setProdId.add(grri.Prori);
					
					// verifico esistenza gruppo nella mappa
					if ( !mapgr.ContainsKey(grri.NomeGr) ) {
						mapgr.put(grri.NomeGr, new Z_Gruppo_offerta__c(Name=grri.NomeGr, 
						                                               Z_Descrizione__c = grri.DescGr,
						                                               Z_QuadroMontatoCablato__c = Boolean.ValueOf(grri.QmcGr) , 
						                                               Z_Quantita__c = grri.QtaGr,
						                                               Z_Offerta__c = idps ));
						mapPrdGr.put(grri.ProRi,new List<grRiOff>{grri});
					} else {
						if (!mapPrdGr.ContainsKey(grri.ProRi)) {
							mapPrdGr.put(grri.ProRi,new List<grRiOff>{grri});
						} else{
							mapPrdGr.get(grri.ProRi).Add(grri);
						}	
					}
				
				}				
			}
		
			/* 	Determinata la lista di ID, procedo a fare la select per verificare se tutti gli Id
				prodotti che sono statio passati sono presenti nella tabella dei prodotti BIC 
			*/ 	 
			List<Product2> lprod = [select id
							 		  from Product2
									 where id IN :setProdId ];
			
			/* 	A questo punto è necessario verificare che tutti gli id prodotti passati siano a sistema
				per fare questo creo un altro set con i dati risultanti della select
			*/
			if (!lprod.isEmpty()) {
				for ( Product2 pr2 :lprod){
					setPr2Id.add(pr2.id);
				}
			}
			
			/* Verifico se i set di id sono uguali
			*/
			if (setpr2Id.ContainsAll(setProdId)) {
				retval = true;
			}
		} //if (!lgrri.isEmpty())
		return retval;
	}
	
/*	static Z_RichiestaPreventivo__c generaRp(InputGrRi rp, String dSCoinv, String idFtc ){
		
		return new Z_RichiestaPreventivo__c(Z_Mercato__c = rp.Mercato,
											Z_SettoreMercato__c = rp.SettMerc,
											Z_Cliente__c  = rp.CliRich, 
											Z_Descrizione__c = rp.Descrizione,
											Z_Region__c = rp.Region,
											Z_NoCantiere__c = true,
											Z_DataRicezione__c = Date.today(),
											Z_Sistemi__c = dSCoinv,
											Z_Stato__c = cost.RP_STAGE_APERTA,
											Z_FTC__c = idFtc,
											OwnerId = idFtc );
											
	}
	*/
	
/*	static Z_Offerta__c generaPs(InputGrRi rp, String dSCoinv, String idFtc, String IdRich, String Idrp, String psName ){
		
		return new Z_Offerta__c ( Z_Stato__c = cost.OFFERTA_STAGE_ELABORATA,
								  Name = psName,
								  Z_Tipo__c  = dSCoinv,
								  OwnerId = idFtc,
								  Z_Code_Preventivazione__c = IdRich,
								  Z_Region__c = rp.Region,
								  Z_Preventivista__c = idFtc,
								  Z_Sistemi__c = rp.Sistemi,
								  Z_Richiesta_Preventivo__c = Idrp);
	}
*/								 
	
    
    static String checkList(List<Schema.PicklistEntry> lAtt , string att) {
    	string retVal = null;
    	for(Schema.PicklistEntry pe: lAtt)
            if(pe.isActive() && pe.getValue() == att){
                retVal = pe.getValue(); 
                break;
            }
            
        return retVal;
    }
	
/*	static void restituisciDatiPs(Z_RichiestaPreventivo__c rp, Z_Offerta__c ps, DatiGr datiGr, Error err){
		DatiGR.ID_Rp_SF = rp.Id;
		DatiGR.ID_Ps_SF = ps.Id;
		err.setMsg('0', Cost.WS_Valid_Code);					
	}
*/
	global class grRiOff {
			
		webservice String	NomeGr;		// Name
		webservice String	DescGr;		// Z_Descrizione__c 	
		webservice Integer  QtaGr;		// Z_Quantita__c
		webservice Boolean	QmcGr;		// Z_QuadroMontatoCablato__c 
		webservice Integer	QtaRi;		// Z_Quantity__c
		webservice Integer	NPosRi;		// Z_Posizione__c
		webservice String   ProRi;		// Z_Prodotto__c
	}

	global class InputGrRi{		
		webservice String 	IdPsGr;			 	// Z_Offerta__c
		webservice list <grRiOff> grRiOff;		// Lista per gestione gruppi e righe
				
		public InputGrRi () {
		}
	}
	
	global class Response {
    	
        webservice Error err;
        // webservice DatiGr datiGr;
        
        //public Response(Error err, DatiGr datiGr)
        public Response(Error err )
        {
            this.err	= err;
            // this.datiGr= datiGr;
        }
    }
    
   
   /*
    global class DatiGR{
    	
    	webservice String ID_Rp_SF;
    	webservice String ID_Ps_SF;

    }
*/
    global class Error {
        
        webservice String code;
        webservice String description;
        
        public void setMsg(String code, String description){
        	
        	this.code = code;
            this.description = description;
        }
    }

}