/**
*	Autore: 			Andrea Borsani
*	Data di creazione: 	25/08/2011
*	Descrizione: 		Gestisce la richiesta di invio d'approvazione dei moduli intervento
*
*	Classi di test:		Test_InterventoNew
*
**/
global class Approvazione_ModInt {

	@testVisible
	static	final	String	userNotEnabled		=	'Utente non abilitato ad utilizzare il bottone';
	
	@testVisible
	static	final	String	msgBuonoRequired	=	'E\' necessario associare almeno un buono prepagato al modulo intervento '+
		    				 						'quando "Origine Servizio"=['+Cost.ModInt_OrigServiz_Buoni+']';
		    				 					
	@testVisible
	static	final	String	msgMissContoGenerico=	'Non è stato trovato il conto amministrativo per interventi generici';

	@testVisible
	static	final	String	suffixArtSostMiss	=	' NON disponibile per il CAT;\r\n';
	
	@testVisible
	static	final	String	qtyNotEnough		=	' superiore alla disponibilità effettiva ';
	
	@testVisible
	static	final	String	qtyNotRestore		=	'Non è possibile ripristinare la quantità';

	@testVisible
	static	final	String	prefixNonInGaranzia	=	'Non è possibile aggiungere articoli quando tipo garanzia risulta ';

	//Manda in approvazione il modulo intervento
	webservice static String ApproveModInt(Id modIntId){
		
		String retVal = null;
		
		User currUser = [select Id,IsPortalEnabled,ProfileId
						from	User
						where	id= :UserInfo.getUserId()];
		
		//22/02/2012:ABorsani: modificato blocco con custom setting anziché id profilo specifico
		DefaultCAT__c custSett = DefaultCAT__c.getInstance();
		
		if(!currUser.IsPortalEnabled && !custSett.SendApprReqModInt__c
									&& currUser.ProfileId!=Cost.PROFILE_ADMIN)
			retVal = userNotEnabled;
		else{
		
			Savepoint sp = Database.setSavepoint();
			
			//Recupero le informazioni sul modulo intervento
			//19/11/2012:ABorsani: aggiunto campo Z_Tipo_Amminstrativo__c
			//03/02/2015:ABorsani: aggiunto campo Z_Tipo_Garanzia__c per gestione interventi UPS
			//26/04/2019:ABorsani: aggiunto campo Z_Tipo_Intervento__c
		    Z_Intervento__c interv = [select	id,recordType.Name,Z_TipoAssistenza__c,Z_OrigineServizio__c,Z_Tipo_Amminstrativo__c,
		    									Z_CAT__c,Z_Approvazione__c, Z_Garanzia__c, Z_Tipo_Intervento__c
		    						  from		Z_Intervento__c
		    						  where		id = :modIntId for update];
		    
		    if(interv.Z_OrigineServizio__c == Cost.ModInt_OrigServiz_Buoni){
		    	
		    	List<Z_BuonoPrepagato__c> listBuoni = [	select	id
		    											from	Z_BuonoPrepagato__c 
		    											where	Z_ModuloIntervento__c = :interv.Id
		    											limit 1
		    											for update];
		    											
		    	if(listBuoni.isEmpty()){
		    		
		    		return msgBuonoRequired;	
		    	}
		    	
		    } //if(interv.Z_OrigineServizio__c
		    
			retVal = InitContoAdmin(interv);
			if(retVal==null){
				
				system.debug('$$$ interv.Id '+interv.Id+ ' - ArtSost_Stato_DaTenere '+Cost.ArtSost_Stato_DaTenere);
				  
				//Verifica che la quantità degli articoli sostituiti, con causale diversa da "da tenere"
				// NON superi la disponibilità nel conto deposito del CAT associato al modulo intervento
				//15/03/2019:ABorsani:esclusione ricambi per 
				List<Z_ArticoloSostituito__c> listAI = [Select	id, Z_Installato__c, Z_Installato__r.ProductCode, 
																Z_Installato__r.Name, Z_Quantita__c
														From	Z_ArticoloSostituito__c
														Where	Z_ModuloIntervento__c =:interv.Id and 
																isRicambio__c= false and
														  	  	Z_stato__c!=:Cost.ArtSost_Stato_DaTenere
														for update];
														
	            Set<Id> setCatProduct = new Set<Id>();
	    
			    //Verifico che le righe da elaborare appartengano ad un solo CAT
			    for(Z_ArticoloSostituito__c ai : listAI)
			        if(!setCatProduct.contains(ai.Z_Installato__c))
			        	setCatProduct.add(ai.Z_Installato__c);
	            
	            system.debug('$$$ interv.Z_CAT__c '+interv.Z_CAT__c +' - setCatProduct '+setCatProduct);
	            List<Z_ContoDeposito__c> listContDep = WithoutSharing_Utilities.getContoDepositoCAT(interv, setCatProduct);
					  
				retVal = VerificaArticoliSostituiti(interv, listContDep, listAI );
				
				try{ 
					
					//26/07/2013:Aborsani: spostato blocco IF affinché la logica sia eseguita
					// solo in presenza di disponibilità degli articoli 
					if(retVal==null){
						
						interv.Z_Approvazione__c = true;
						//Aggiornamento intervento dopo aver popolato il campo Z_ContoAmministrativo__c
						WithoutSharing_Utilities.updateRecords(new List<Z_Intervento__c> {interv});

						Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
					    req.setObjectId(interv.Id);
					                
					    Approval.process(req);
		           
			            //Abbasso il flag necessario all'avvio della richiesta di approvazione
			            interv.Z_Approvazione__c = false;
						WithoutSharing_Utilities.updateRecords(new List<Z_Intervento__c> {interv});
						
			            //Aggiornamento qta conti deposito
		            	WithoutSharing_Utilities.updateRecords(listContDep);
		            	
					} //if(retVal==null)
	 
				}catch(Exception e){
					Database.rollback(sp);
					return SystemMessage.getWellFormedMessage(e);
				}
			} //if(retVal==null)
		} //if(!currUser.IsPortalEnabled && currUser.ProfileId!=Cost.PROFILE_STC_BO_CAT
		
		return retVal;
	}
	
	//Popola il campo Z_ContoAmministrativo sul modulo intervento
	static String InitContoAdmin(Z_Intervento__c interv){
		
		//Recupero l'elenco dei conti amministrativi
		List<Z_ContoAmministrativo__c> listCa = new List<Z_ContoAmministrativo__c>(
					                                [Select	Name, Z_TipoServizio__c, Z_TipoModulo__c, Z_SottoTipoServizio__c 
					                                 From	Z_ContoAmministrativo__c
					                                 where	Z_TipoModulo__c= :interv.recordType.Name or
					                                 		Z_TipoServizio__c=null]
					                                );
                                    
        Z_ContoAmministrativo__c caGenerico;
        integer index = 0;
        boolean found = false;
        
        //Rimuovo dalla lista il record del conto amministrativo per un intervento "generico"
        for(Z_ContoAmministrativo__c ca: listCa){
        	if(ca.Z_TipoServizio__c==null){
        		found = true;
        		break;
        	}
        	
        	index++;	
        } //for(Z_ContoAmministrativo__c ca: listCa){
        
        if(found)
        	caGenerico = listCa.remove(index);
        else
	    	return msgMissContoGenerico;

	    found = false;
	    
	    //19/11/2012:ABorsani: aggiunto controllo affinché i moduli amministrativi siano filtrati diversamente dagli altri
	    //03/02/2015:ABorsani: gestione interventi UPS
	    //07/06/2016:ABorsani: gestione interventi UPS primetech usando metodo startsWith
	    
	    //26/04/2019:ABorsani: sostituito per ODS Primetech
	    //String modIntRecTypeName	=	interv.recordType.Name;
	    //String sottoTipoServizio	=	(!modIntRecTypeName.startsWith(Cost.ModInt_RtName_Ups)? interv.Z_OrigineServizio__c: interv.Z_Garanzia__c);
	    String modIntRecTypeName	=	interv.Z_Tipo_Intervento__c;
	    String sottoTipoServizio	=	(!modIntRecTypeName.startsWith(Cost.MODINT_TIPO_UPS)? interv.Z_OrigineServizio__c: interv.Z_Garanzia__c);
	    //
	    
	    //26/04/2019:ABorsani: sostituito per ODS Primetech
	    //if(interv.recordType.Name!=Cost.ModInt_RtName_Amm)
	    if(interv.Z_Tipo_Intervento__c!=Cost.MODINT_TIPO_AMM)
	    //
	        //Confronto i valori dei campi dei conti amministrativi con quelli presenti sul modulo intervento
	        for(Z_ContoAmministrativo__c ca: listCa){
	
	        	system.debug('$$$ modIntRecTypeName '+modIntRecTypeName+' - '+ca.Z_TipoModulo__c);
	        	if(String.valueOf(modIntRecTypeName).equalsIgnoreCase(ca.Z_TipoModulo__c)){
	        		
	        		system.debug('$$$ interv.Z_TipoAssistenza__c ['+interv.Z_TipoAssistenza__c+'] - ca.Z_TipoServizio__c ['+ca.Z_TipoServizio__c+']');	
	                if(interv.Z_TipoAssistenza__c == ca.Z_TipoServizio__c){
	                	
	                	system.debug('$$$ sottoTipoServizio ['+sottoTipoServizio+'] - ca.Z_SottoTipoServizio__c ['+ca.Z_SottoTipoServizio__c+']');
	                    if( sottoTipoServizio== ca.Z_SottoTipoServizio__c){
	                    	
	                    	//Corrispondenza trovata sul modulo NON AMMINISTRATIVO
	                        
	                        found = true;
	                        interv.Z_ContoAmministrativo__c = ca.Name;
	                        
	                        //22/12/2014:ABorsani:aggiunto link
                            interv.Z_ContoAmministrativoId__c = ca.Id;
	                        break; //esco dal ciclo for
	                    }
	                    else
	                        continue; //Passo all'elemento successivo della lista
	                }
	                else
	                    continue; //Passo all'elemento successivo della lista
	        	}
	            else
	                continue; //Passo all'elemento successivo della lista
	                
	        } //for(Z_ContoAmministrativo__c ca: listCa)
	    else
        	//MODULO AMMINISTRATIVO
	        for(Z_ContoAmministrativo__c ca: listCa){
	
	        	system.debug('$$$ modIntRecTypeName '+modIntRecTypeName+' - '+ca.Z_TipoModulo__c);
	        	if(String.valueOf(modIntRecTypeName).equalsIgnoreCase(ca.Z_TipoModulo__c)){
	        		
	        		system.debug('$$$ interv.Z_Tipo_Amminstrativo__c '+interv.Z_Tipo_Amminstrativo__c+' - ca.Z_TipoServizio__c '+ca.Z_TipoServizio__c);
	                if(interv.Z_Tipo_Amminstrativo__c == ca.Z_TipoServizio__c){
	                	
	                	system.debug('$$$ sottoTipoServizio '+sottoTipoServizio+' - ca.Z_SottoTipoServizio__c '+ca.Z_SottoTipoServizio__c);
	                    if(sottoTipoServizio == ca.Z_SottoTipoServizio__c){
	                    	   
							//Corrispondenza trovata sul modulo AMMINISTRATIVO
	                        
	                        found = true;
	                        interv.Z_ContoAmministrativo__c = ca.Name;
	                        
	                        //22/12/2014:ABorsani:aggiunto link
                            interv.Z_ContoAmministrativoId__c = ca.Id;
	                        break; //esco dal ciclo for
	                    }
	                    else
	                        continue; //Passo all'elemento successivo della lista
	                }
	                else
	                    continue; //Passo all'elemento successivo della lista
	        	}
	            else
	                continue; //Passo all'elemento successivo della lista
	                
	        } //for(Z_ContoAmministrativo__c ca: listCa)
	        
        //Se non è stata trovata alcuna corrispondenza, imposto il valore di default
        if(!found){
        	
        	 interv.Z_ContoAmministrativo__c = caGenerico.Name;
        	 //17/02/2016:ABorsani:aggiunta valorizzazione lookup anche per il conto amministrativo generico
        	 interv.Z_ContoAmministrativoId__c = caGenerico.Id;
        }
        
		return null;
	}
	
	static String VerificaArticoliSostituiti(Z_Intervento__c interv, 
											 List<Z_ContoDeposito__c> listContDep,
											 List<Z_ArticoloSostituito__c> listAI
											 ){
		String retVal = null;
		
        if(!listContDep.isEmpty()){
        	
            //Costruisco la mappa dei prodotti conti-deposito
            Map<Id,Z_ContoDeposito__c> mapProdContDep = new Map<Id,Z_ContoDeposito__c>();
            
            for(Z_ContoDeposito__c cd: listContDep)
                mapProdContDep.put(cd.Z_Prodotto__c, cd);
            
            //Calcolo le quantità da impostare su conti deposito
            Z_ContoDeposito__c cd;
            
            for(Z_ArticoloSostituito__c ai :listAI){
            	
                cd = mapProdContDep.get(ai.Z_Installato__c);
                system.debug('$$$ ai.Z_Installato__r.ProductCode '+ ai.Z_Installato__r.ProductCode);
                
                if(cd!=null){
                	
                	system.debug('$$$ Z_Impegnato__c '+cd.Z_Impegnato__c+ ' - ai.Z_Quantita__c '+ai.Z_Quantita__c+
								' - cd.Z_quantita__c '+cd.Z_quantita__c);
								
                    //Verifico che impegnato+qta sostituita NON superi la disponibilità effettiva
                    if(cd.Z_Impegnato__c+ai.Z_Quantita__c<=cd.Z_quantita__c){
                    	
                        system.debug('$$$ PRIMA cd.Z_Impegnato__c '+cd.Z_Impegnato__c+ ' - ai.Z_Quantita__c '+ai.Z_Quantita__c);
                        cd.Z_Impegnato__c += ai.Z_Quantita__c;
                        system.debug('$$$ DOPO cd.Z_Impegnato__c '+cd.Z_Impegnato__c+ ' - ai.Z_Quantita__c '+ai.Z_Quantita__c);
                    }
                    else
                    	if(retVal!=null)
                    		retVal += formatQtyNotEnough(ai, cd);
                        else
                        	retVal = formatQtyNotEnough(ai, cd);
  
                }else
                	if(retVal!=null)
                		retVal += formatMissArtSost(ai);
                	else
                		retVal = formatMissArtSost(ai);
                		
            } //for(Z_ArticoloSostituito__c ai
            
        } //if(!listContDep.isEmpty())
        else{
        	
        	system.debug('$$$ listAI '+listAI);
            for(Z_ArticoloSostituito__c ai : listAI)
             	if(retVal!=null)
                	retVal += formatMissArtSost(ai);
                else
                	retVal = formatMissArtSost(ai);
        }
		
		return retVal;
	}
	
	//Invoca un processo di approvazione che sblocca il record
	webservice static String RichiamaApproveModInt(Id modIntId){
		
		String retVal = null;
		
		User currUser = [select Id,IsPortalEnabled,ProfileId
						from	User
						where	id= :UserInfo.getUserId()];
		
		//22/02/2012:ABorsani: modificato blocco con custom setting anziché id profilo specifico
		DefaultCAT__c custSett = DefaultCAT__c.getInstance();
		
		//if(currUser.IsPortalEnabled || (!currUser.IsPortalEnabled && currUser.ProfileId!=Cost.PROFILE_STC_BO_CAT
		//							&& currUser.ProfileId!=Cost.PROFILE_ADMIN ))
		//	retVal = 'Utente non abilitato ad utilizzare il bottone';
		if(currUser.IsPortalEnabled || (!currUser.IsPortalEnabled && !custSett.AnnulApprModInt__c
									&& currUser.ProfileId!=Cost.PROFILE_ADMIN ))
			retVal = userNotEnabled;
		else
		{
			Savepoint sp = Database.setSavepoint();
			
			//Recupero le informazioni sul modulo intervento
		    Z_Intervento__c interv = [select	id,Z_Approvazione__c,Z_CAT__c
		    						  from		Z_Intervento__c
		    						  where		id = :modIntId
		    						  for update];
		   
			try{ 
				interv.Z_Approvazione__c = true;
				//Aggiornamento intervento dopo aver popolato il campo Z_ContoAmministrativo__c
				WithoutSharing_Utilities.updateRecords(new List<Z_Intervento__c> {interv});
				
				if(retVal==null){
					 Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
				     req.setObjectId(interv.Id);
				                
				     Approval.process(req);
				} //if(retVal==null)
		           
	            //Abbasso il flag necessario all'avvio della richiesta di approvazione
	            interv.Z_Approvazione__c = false;
				WithoutSharing_Utilities.updateRecords(new List<Z_Intervento__c> {interv});
			
			}catch(Exception e){
				Database.rollback(sp);
				return SystemMessage.getWellFormedMessage(e);
			}
		}
		
		return retVal;
	}
	
	public static String ResetArticoliSostituiti(Z_Intervento__c interv, 
													 List<Z_ContoDeposito__c> listContDep,
													 List<Z_ArticoloSostituito__c> listAI
													 ){
		String retVal = null;
		
        if(!listContDep.isEmpty())
        {
            //Costruisco la mappa dei prodotti conti-deposito
            Map<Id,Z_ContoDeposito__c> mapProdContDep = new Map<Id,Z_ContoDeposito__c>();
            
            for(Z_ContoDeposito__c cd: listContDep)
                mapProdContDep.put(cd.Z_Prodotto__c, cd);
            
            //Calcolo le quantità da impostare su conti deposito
            Z_ContoDeposito__c cd;
            
            for(Z_ArticoloSostituito__c ai :listAI)
            {
                cd = mapProdContDep.get(ai.Z_Installato__c);
                if(cd!=null)
                    if(cd.Z_Impegnato__c-ai.Z_Quantita__c>=0)
                    {
                        system.debug('$$$ PRIMA cd.Z_Impegnato__c '+cd.Z_Impegnato__c+ ' - ai.Z_Quantita__c '+ai.Z_Quantita__c);
                        cd.Z_Impegnato__c -= ai.Z_Quantita__c;
                        system.debug('$$$ DOPO cd.Z_Impegnato__c '+cd.Z_Impegnato__c+ ' - ai.Z_Quantita__c '+ai.Z_Quantita__c);
                    }
                    else
                    	if(retVal!=null)
                    		retVal += formatCannotRestoreQty(ai, cd);
                    		
                    	else
                        	retVal = formatCannotRestoreQty(ai, cd);
                else
                    if(retVal!=null)
	                	retVal += formatMissArtSost(ai);
	                else
	                	retVal = formatMissArtSost(ai);
                    
            } //for(Z_ArticoloSostituito__c ai :listAI)
            
        } //if(!listContDep.isEmpty())
        else{
            for(Z_ArticoloSostituito__c ai : listAI)
             	if(retVal!=null)
                	retVal += formatMissArtSost(ai);
                else
                	retVal = formatMissArtSost(ai);
        }
		
		return retVal;
	}
	
	static String formatQtyNotEnough(Z_ArticoloSostituito__c ai, Z_ContoDeposito__c cd){
		
		return 'Quantità ('+(cd.Z_Impegnato__c+ai.Z_Quantita__c)+')'+qtyNotEnough+'('+cd.Z_quantita__c+') per prodotto ['+
				ai.Z_Installato__r.ProductCode+'] - ['+ai.Z_Installato__r.Name+'];\r\n';
	}
	
	static String formatMissArtSost(Z_ArticoloSostituito__c ai){
		
		return 'Prodotto ['+ai.Z_Installato__r.ProductCode+'] - ['+ai.Z_Installato__r.Name+']'+suffixArtSostMiss;
	}
	
	static String formatCannotRestoreQty(Z_ArticoloSostituito__c ai, Z_ContoDeposito__c cd){
		
		return qtyNotRestore+' ('+ai.Z_Quantita__c+') più di quanto sia stata impegnata ('+cd.Z_Impegnato__c+
				') per il prodotto ['+ ai.Z_Installato__r.ProductCode+'] - ['+ai.Z_Installato__r.Name+'];\r\n';
	}
	
    webservice static String CheckModuloIntervento(Id modIntId){
	
		String retVal=null;
		try{
			update new Z_Intervento__c(Id= modIntId);    		
		}catch(Exception e){
			retVal = SystemMessage.getWellFormedMessage(e);
		}
		
		return retVal;
    }
    
    webservice static String CheckGaranzia(id modIntId){
    	
    	String retVal=null;
		try{
			
			//26/04/2019:ABorsani:sostituito campo RecordType.DeveloperName con Z_TipoIntervento__c
			Z_Intervento__c modInt =[select	id,Z_Garanzia__c, Z_Tipo_Intervento__c //RecordType.DeveloperName
									 from	Z_Intervento__c
									 where	id= :modIntId];
									 
			//19/12/2014:VRomanov: allowed 'fuori garanzia' for UPS type
			if(modInt.Z_Garanzia__c== Cost.ModInt_NonGaranzia){
				
				//26/04/2019:ABorsani:sostituito campo RecordType.DeveloperName con Z_Tipo_Intervento__c
				//if (!modInt.RecordType.DeveloperName.startsWith(Cost.ModInt_RtName_Ups))
				if (!modInt.Z_Tipo_Intervento__c.startsWith(Cost.MODINT_TIPO_UPS))
				// 
					retVal = prefixNonInGaranzia+'"'+Cost.ModInt_NonGaranzia+'"';		
			}
		}catch(Exception e){
			retVal = SystemMessage.getWellFormedMessage(e);
		}
		
		return retVal;
    }
    
}