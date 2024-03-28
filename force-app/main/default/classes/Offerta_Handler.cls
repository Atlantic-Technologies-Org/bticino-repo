/**
*	Autore:			Andrea Borsani
*	Data creazione: 09/10/2012
*	Descrizione:	Classe che contiene i metodi richiamati dai bottoni sul layout
*
*
**/
global class Offerta_Handler {

	//Inoltra l'offerta al processo di approvazione qualora tutte le righe dell'offerta
	//abbiano quantità, prezzo e costo positivi
	webservice static String CallApprovalProcess(Id offId){
		
		String retVal;
		Savepoint sp;
		
		try{
			
			//Blocco l'offerta
			List<Z_Offerta__c> listOff = [	select id,
													/*Dario Buitta 2023-09-01 Pulizia
													Z_Richiesta_Preventivo__c,
													Z_Richiesta_Preventivo__r.Z_MonoSistema__c,
													Z_Richiesta_Preventivo__r.OwnerId, */
				                                   Z_NumeroRighe__c,
												   Z_PreventivoVeloce__c, Z_Preventivista__c, OwnerId, Z_Tipo__c
												   // 16/11/2015 -RB: Aggiunta utente approvatore
												   ,Z_Utente_Approvatore__c
												   // - end
											from Z_Offerta__c 
											where id= :offId for update];
			
			Z_Offerta__c off = listOff[0];
			
			//18/02/2014:ABorsani: aggiunto controllo chiusura CEB
			boolean isValid = true;
			if(off.Z_Tipo__c==Cost.RP_SISTEMA_CEB){
				
				String userId = UserInfo.getUserId();
				Offerta__c offCS = Offerta__c.getInstance();
				
				if(userId != off.Z_Preventivista__c && !offCS.Z_ChiusuraCEB__c){
					retVal = 'Utente NON abilitato alla chiusura del '+sObjectType.Z_Offerta__c.getLabel();
					isValid = false;
				}
			}

			// 16/11/2015 -RB: Controllo presenza utente approvatore
			if (isValid && off.Z_Tipo__c == Cost.RP_SISTEMA_CATALOGO_ESTERO && String.isBlank(off.Z_Utente_Approvatore__c)) {
				retVal = 'Utente approvatore non impostato.';
				isValid = false;
			}
			// - end

			if(isValid){
				/*Dario Buitta 2023-08-03 Pulizia
				List<Z_ProdottoServizio__c>	prodComm = [Select id
														from Z_ProdottoServizio__c 
														where Z_Offerta__c=:off.Id AND Z_Attivo__c=true
														limit 1];
														*/
				//15/02/2013:ABorsani: in caso di preventivo veloce, deve essere inoltrata la richiesta di approvazione
				//if(off.Z_NumeroRighe__c>0 || !prodComm.isEmpty() || off.Z_PreventivoVeloce__c){ //Dario Buitta 2023-08-03 Pulizia
				if(off.Z_NumeroRighe__c>0 || off.Z_PreventivoVeloce__c){
					Map<Id,List<String>> 		mapListErr 		= new Map<Id,List<String>>();
					Map<Id,Map<String,String>> 	mapOffProdErr 	= new Map<Id,Map<String,String>>();
					Map<String,String>			mapProdErr 		= new Map<String,String>();
					
					if(off.Z_NumeroRighe__c>0)
						Offerta.CheckProdotti(listOff, mapOffProdErr, mapProdErr, mapListErr);
					
					if(mapListErr.containsKey(off.Id)){
						
						boolean isFirst = true;
						mapProdErr = mapOffProdErr.get(off.Id);
						
						for(String prodRiga: mapListErr.get(off.Id)){
							
							if(!isFirst)
								retVal += '\n'+mapProdErr.get(prodRiga);
							else{
								
								retVal = 'Non è possibile effettuare la chiusura per i seguenti motivi:\n'+mapProdErr.get(prodRiga) ;
								isFirst = false;
							}	
						}			
					}else{
						
						//22/10/2012:ABorsani: la logica deve essere applicata solo dal trigger e non in fase di invio in approvazione
						//if(off.Z_Richiesta_Preventivo__r.Z_MonoSistema__c){
						//	
						//	sp = Database.setSavepoint();
						//	
						//	Z_RichiestaPreventivo__c richPrev = 
						//				new Z_RichiestaPreventivo__c(Id= off.Z_Richiesta_Preventivo__c, Z_Stato__c = 'In offerta');
						//	
						//	update richPrev;
						//	
						//	off = new Z_Offerta__c(Id= off.Id,Z_Stato__c='In offerta');
						//	update off;
						//	
						//} //if(off.Z_Richiesta_Preventivo__r.Z_MonoSistema__c)
						//else{
						
						//Determino gli approvatori
						
						
							
							//Verifico la presenza di eventuali processi di approvazione
							boolean noProcess	= false;
							boolean isError		= false;
							try{
								
								Approval.ProcessSubmitRequest req = new Approval.ProcesssubmitRequest();
								req.setObjectId(off.Id);
								Approval.process(req);
								
							}catch(Exception e){
								
								//Verifico se l'eccezione dipenda dalla mancanza di 
								//processi di approvazione
								if(e instanceOf DMLException){
									
									system.debug('$$$ e.getDmlType(0) '+e.getDmlType(0));
									
									if(e.getDmlType(0)==StatusCode.NO_APPLICABLE_PROCESS)	
										noProcess = true;
									else{
										isError = true;
										retVal = SystemMessage.getWellFormedMessage(e);
									}
								}
								else{
										isError = true;
										retVal = SystemMessage.getWellFormedMessage(e);
								}
							} //catch
							
							system.debug('$$$ noProcess '+noProcess+ ' - isError '+isError);
							
							if(noProcess){
								//L'offerta assume lo stato "Elaborata" e viene riassegnata al
								//titolare della richiesta preventivo
								off = new Z_Offerta__c(Id = off.Id,
													   Z_Stato__c = Cost.OFFERTA_STAGE_ELABORATA,
													   //OwnerId = off.Z_Richiesta_Preventivo__r.OwnerId); /*Dario Buitta 2023-09-01 Pulizia
									OwnerId = UserInfo.getUserId());
										update off;
							} //if(noProcess)
							
						//} //else di if(off.Z_Richiesta_Preventivo__r.Z_MonoSistema__c)
					} //else di //if(!listErr.isEmpty())
					
				}else 
					retVal = 'E\' necessario inserire almeno un prodotto nel preventivo per chiuderlo!' ;
			} //if(isValid)
			
		}catch(Exception e){
		
			if(sp!=null)
				Database.Rollback(sp);
				
			retVal = SystemMessage.getWellFormedMessage(e);	
		}
		
		return retVal;
	}
	
	//14/03/2017:ABorsani: aggiornato messaggio CRM-666: Gestione Feedback
	static String errMsgFeedback = 	//'Il preventivista deve coincidere con l\' utente connesso al sistema oppure nessun preventivo selezionato si trova nello stato ['+
									//Cost.OFFERTA_STAGE_ELABORATA+'] o nello stato ['+Cost.OFFERTA_STAGE_InOfferta+'] su richieste mono-sistema.';
									'Il preventivista/titolare/FTC Richiedente deve coincidere con l\' utente connesso al sistema oppure '+
									'nessun preventivo selezionato si trova negli stati ['+	Cost.OFFERTA_STAGE_ELABORATA+','+
									Cost.OFFERTA_STAGE_InOfferta+']';
	
	//22/05/2015:SAnastasi: gestione feedback preventivi approvati: il metodo
	//					    conferma l'accettazione del preventivo da parte del cliente
	webservice static String StatoPersa(List<Id> listIdOff){
		
		String retVal;
		
		if(!listIdOff.isEmpty()){
			String currUserId = UserInfo.getUserId();
			List<Z_Offerta__c> listOffUpd = new List<Z_Offerta__c>();
			
			Z_Offerta__c tmpOff;
			
			//17/09/2015:ABorsani: aggiunto campo Z_Variante_Quadri__c per invio feedback varianti
			//14/03/2017:ABorsani: l'operazione può essere effettuata anche dal titolare ed FTC richiedente dell'offerta, anche sulle offerta multi sistema
			//						CRM-666: Gestione Feedback
			for(Z_Offerta__c off: [select id, Z_Stato__c, Z_Preventivista__c, //Z_Richiesta_Preventivo__r.Z_MonoSistema__c, /*Dario Buitta 2023-09-01 Pulizia
									Z_Variante_Quadri__c
									 from Z_Offerta__c
									where id in :listIdOff
										//14/03/2017:ABorsani:sostituita condizione
									  	//and Z_Preventivista__c =: currUserId
									  	//and ((Z_Stato__c =: Cost.OFFERTA_STAGE_ELABORATA) or
									  	//		(Z_Stato__c =: Cost.OFFERTA_STAGE_InOfferta and Z_Richiesta_Preventivo__r.Z_MonoSistema__c = true))
									  	and (Z_Preventivista__c =: currUserId or OwnerId=:currUserId) // or Z_Richiesta_Preventivo__r.Z_FTC__c=:currUserId) //*Dario Buitta 2023-09-01 Pulizia
									  	and Z_Stato__c in (:Cost.OFFERTA_STAGE_ELABORATA, :Cost.OFFERTA_STAGE_InOfferta)
							   for update]) {
							   	
				tmpOff = new Z_Offerta__c(id=off.Id, Z_Stato__c = Cost.OFFERTA_STAGE_PERSA);
				
				//17/09/2015:ABorsani:gestione feedback varianti
				if(off.Z_Variante_Quadri__c){
					
					tmpOff.Z_NotificaFeedback__c 	= true;
					tmpOff.Z_FeedbackCliente__c 	= Cost.OFFERTA_FEEDBACK_PERSA;
				}
				
				listOffUpd.add(tmpOff);								  	
			}
			
			if(!listOffUpd.isEmpty())
				update listOffUpd;
			else
				retVal = errMsgFeedback;
		}
		return retVal;
	}
	
	//22/05/2015:SAnastasi:aggiunto metodo per transizione stato preventivo
	webservice static String statoOrdineAcq(List<Id> listIdOff){
		
		String retVal;
		
		if(!listIdOff.isEmpty()){
			
			String currUserId = UserInfo.getUserId();
			List<Z_Offerta__c> listOffUpd = new List<Z_Offerta__c>();
			 
			Z_Offerta__c tmpOff;
			
			//17/09/2015:ABorsani: aggiunto campo Z_Variante_Quadri__c per invio feedback varianti
			//18/11/2015:ABorsani: aggiunto campo Z_Tipo__c, Z_Num_QMC__c per feedback cliente
			//14/03/2017:ABorsani: l'operazione può essere effettuata anche dal titolare ed FTC richiedente dell'offerta, anche sulle offerta multi sistema
			//						CRM-666: Gestione Feedback
			for(Z_Offerta__c off: [select id, Z_Stato__c, Z_Preventivista__c, Z_Variante_Quadri__c, Z_Tipo__c, Z_Num_QMC__c
									 from Z_Offerta__c
									where id in :listIdOff
									  	//14/03/2017:ABorsani:sostituita condizione
									  	//and Z_Preventivista__c =: currUserId
									  	//and ((Z_Stato__c =: Cost.OFFERTA_STAGE_ELABORATA) or
									  	//		(Z_Stato__c =: Cost.OFFERTA_STAGE_InOfferta and Z_Richiesta_Preventivo__r.Z_MonoSistema__c = true))
									  	and (Z_Preventivista__c =: currUserId or OwnerId=:currUserId) // or Z_Richiesta_Preventivo__r.Z_FTC__c=:currUserId) /*Dario Buitta 2023-09-01 Pulizia
							   			and Z_Stato__c in (:Cost.OFFERTA_STAGE_ELABORATA, :Cost.OFFERTA_STAGE_InOfferta)
							   		for update]) {
							   	
				tmpOff = new Z_Offerta__c(id=off.Id, Z_Stato__c = Cost.OFFERTA_STAGE_ORDACQ);
				
				if(off.Z_Tipo__c==Cost.RP_SISTEMA_QUADRI)
					tmpOff.Z_FeedbackCliente__c = (tmpOff.Z_Num_QMC__C>0? Cost.OFFERTA_FEEDBACK_ACQ_QMC : Cost.OFFERTA_FEEDBACK_ACQ_MATERIALE);
				
				//17/09/2015:ABorsani:gestione feedback varianti
				if(off.Z_Variante_Quadri__c)	
					tmpOff.Z_NotificaFeedback__c 	= true;
				
				listOffUpd.add(tmpOff);								  	
			}
			
			if(!listOffUpd.isEmpty())
				update listOffUpd;
			else
				retVal = errMsgFeedback;
		}
		
		return retVal;
	}
	
	//30/05/2016:Aggiornamento campo In Trattativa
	webservice static String inTrattativa(List<Id> listIdOff){
		
		String retVal;
		
		try{
		
			if(!listIdOff.isEmpty()){
				
				List<Z_Offerta__c> listOffUpd = new List<Z_Offerta__c>();
				 
				Z_Offerta__c tmpOff;
				for(Z_Offerta__c off: [select id, Z_InTrattativa__c
										 from Z_Offerta__c
										where id in :listIdOff
								   for update])		
					listOffUpd.add(new Z_Offerta__c(id=off.Id, Z_InTrattativa__c = true));								  	
	
				if(!listOffUpd.isEmpty())
					update listOffUpd;
			}
			
		}catch(Exception e){
			
			SystemMessage.MessageError(e);
            
            List<ApexPages.Message> listMsg = ApexPages.getMessages();
            integer lastMsgPos = listMsg.size()-1;
            
            retVal = listMsg[lastMsgPos].getDetail();
		}
		
		return retVal;
	}
}