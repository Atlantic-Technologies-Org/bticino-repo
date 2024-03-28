/**
*	Autore:			Andrea Borsani
*	Data creazione: 24/07/2013
*	Descrizione:	trigger che contiene i metodi richiamati dal trigger omonimo
* 	
*	Modifica: R.Tocchella 24/05/2016
*				E' stata inserita la gestione della visibilità del record basandosi sul contenuto
*				del campo Z_TipoVisibRec__c
*					
*	Classe di test: Test_SegnalazioniMercato
**/
public class SegnalazioniMercato {


	//05/11/2013:ABorsani: la gestione della visibilità è la seguente:
	//
	//	Microsegnalazioni: visibile all'utente creatore con apex sharing, se questi appartiene ai prefissi dei ruoli sul custom setting
	//	Segnalazioni di Mercato: visibili ai ruoli degli utenti aventi prefisso sul custom setting, solo per stati "Pubblicato" e "In gestione"
	//
	//28/01/2016:ABorsani: apertura ai CAT
	//	Microsegnalazioni: visibile all'utente creatore con apex sharing, indipendentemente dal ruolo
	//	Segnalazioni di Mercato: visibili in lettura a tutti, tramite ragola di condivisione, per gli stati "Pubblicato" e "In gestione"
	public static void ManualSharing(List<Z_Segnalazioni_Mercato__c> listSM, Map<Id,Z_Segnalazioni_Mercato__c> mapOld){
	
		List<Z_Segnalazioni_Mercato__Share> listSMShare = new List<Z_Segnalazioni_Mercato__Share>();
		
		Utility__c utilCS = Utility__c.getInstance();
		
		Map<Id,List<Z_Segnalazioni_Mercato__c>> mapMicroSegn 	= new Map<Id,List<Z_Segnalazioni_Mercato__c>>();
		List<Z_Segnalazioni_Mercato__c> listSegnMerc 			= new List<Z_Segnalazioni_Mercato__c>();
		Z_Segnalazioni_Mercato__c oldSM;
		
		
		if(mapOld!=null){	//Aggiornamento del record
			
			for(Z_Segnalazioni_Mercato__c sm: listSM){
				
				oldSM = mapOld.get(sm.Id);

				if( oldSM.Z_UtenteCreatore__c!= sm.Z_UtenteCreatore__c || 
						(oldSM.Z_TipoVisibRec__c != sm.Z_TipoVisibRec__c && sm.Z_TipoVisibRec__c == Util_Segnalazioni.VIS_UteCrea)
				
					/* 24/05/2016:RTocchella: commentato per cambio gestione regole di visibilità dei record
					 ||(!sm.Z_MM_Microsegnalazione__c && oldSM.Z_SM_Stato__c!= sm.Z_SM_Stato__c && 
					 (sm.Z_SM_Stato__c==Cost.SM_STATO_GESTIONE || sm.Z_SM_Stato__c==Cost.SM_STATO_PUBBLICATO)
					)*/
					
				){
					
					//24/05/2016:RTocchella: if(sm.Z_MM_Microsegnalazione__c) //Microsegnalazione
						addUserToMap(mapMicroSegn, sm);
					//28/01/2016:ABorsani:commentata logica precedente: ora la condivisione della segnalazione di mercato avverrà con regola di condivisione a tutti gli utenti
					//else{ 
					//	//Segnalazione di mercato
					//	//addUserToMap(mapSegnMerc, sm);
					//	listSegnMerc.add(sm);		
					//}
				}
			}			
		}else	//Creazione del record
			for(Z_Segnalazioni_Mercato__c sm: listSM)
				
				//24/05/2016:RTocchella:if(sm.Z_MM_Microsegnalazione__c){	//Microsegnalazione
				if(sm.Z_TipoVisibRec__c == Util_Segnalazioni.VIS_UteCrea){		
					addUserToMap(mapMicroSegn, sm);
				}
				//28/01/2016:ABorsani:commentata logica precedente: ora la condivisione della segnalazione di mercato avverrà con regola di condivisione a tutti gli utenti
				//else{	//Segnalazione di mercato
				//						
				//	//addUserToMap(mapSegnMerc, sm);
				//	if((sm.Z_SM_Stato__c==Cost.SM_STATO_GESTIONE || sm.Z_SM_Stato__c==Cost.SM_STATO_PUBBLICATO))
				//		listSegnMerc.add(sm);	
				//}
				
		system.debug('$$$ mapMicroSegn '+mapMicroSegn.keySet());//+' - mapSegnMerc.keySet() '+mapSegnMerc.keySet());
		
		if(!mapMicroSegn.isEmpty()){	//Identifico il ruolo degli utenti presenti sui record
			
			//28/01/2016:ABorsani:condivisione microsegnalazione in lettura indipendentemente dal ruolo del creatore
			for(List<Z_Segnalazioni_Mercato__c> listMM: mapMicroSegn.values())
				for(Z_Segnalazioni_Mercato__c mm: listMM)
					createSegnalazioneShared(listSMShare, mm, Z_Segnalazioni_Mercato__Share.RowCause.Creator__c, mm.Z_UtenteCreatore__c);
			
			/* 28/01/2016:ABorsani:commentata logica precedente per condividere la microsegnalazione in lettura indipendentemente dal ruolo del creatore
			Set<Id> setUsers = new Set<Id>();
			setUsers.addAll(mapMicroSegn.keySet());
			//setUsers.addAll(mapSegnMerc.keySet());
			
			//Lettura prefissi ruoli FTC
			Set<String> setPrefRuoliFTC = new Set<String>();
			if(String.isNotBlank(utilCS.Z_PrefixRuoliFTC__c)){
				
				for(String s:utilCS.Z_PrefixRuoliFTC__c.split(','))
					setPrefRuoliFTC.add(s.trim().toUpperCase());
			}				
			
			boolean found;
			String tmpRuolo;
			
			for(User us:[select id,UserRole.Name
						 from User
						 where id in :setUsers 
						 		and isActive=true]){
			
				tmpRuolo = us.UserRole.Name;
				tmpRuolo = tmpRuolo!=null? tmpRuolo.toUpperCase(): '';
				
				if(String.isNotBlank(tmpRuolo)){
					found = false;
					
					system.debug('$$$ setPrefRuoliFTC '+setPrefRuoliFTC);
					
					for(String prefRuoloFTC: setPrefRuoliFTC)
						if(tmpRuolo.startsWith(prefRuoloFTC)){
							
							found=true;
							break;
						}
					
					system.debug('$$$ found '+found);
					if(found){
						
						if(mapMicroSegn.containsKey(us.Id))
							for(Z_Segnalazioni_Mercato__c sm: mapMicroSegn.get(us.Id))
								createSegnalazioneShared(listSMShare, sm, Z_Segnalazioni_Mercato__Share.RowCause.Creator__c, sm.Z_UtenteCreatore__c);
						//
						//if(mapSegnMerc.containsKey(us.Id))
						//	for(Z_Segnalazioni_Mercato__c sm: mapSegnMerc.get(us.Id))
						//		createSegnalazioneShared(listSMShare, sm, Z_Segnalazioni_Mercato__Share.RowCause.FTC_SM__c);
						//
					}
							
				} //if(String.isNotBlank(tmpRuolo))
			} //for(User us
			*/
			
		} //if(!mapMicroSegn.isEmpty() || !mapSegnMerc.isEmpty())
		
		/* //28/01/2016:ABorsani:commentata logica precedente: ora la condivisione della segnalazione di mercato avverrà con regola di condivisione a tutti gli utenti
		if(!listSegnMerc.isEmpty()){	// Seleziono gli utenti dei ruoli indicati sul customn setting
			
			//Lettura prefissi ruoli FTC
			List<String> listPrefRuoliFTC = new List<String>();
			if(String.isNotBlank(utilCS.Z_PrefixRuoliFTC__c)){
				
				for(String s:utilCS.Z_PrefixRuoliFTC__c.split(','))
					listPrefRuoliFTC.add(s.trim().toUpperCase()+'%');
					
				if(!listPrefRuoliFTC.isEmpty()){
					
					for(User us:[select id,UserRole.Name
						 from User
						 where UserRole.Name like :listPrefRuoliFTC 
						 		and isActive=true]){	
					
						for(Z_Segnalazioni_Mercato__c sm: listSegnMerc)
							createSegnalazioneShared(listSMShare, sm, Z_Segnalazioni_Mercato__Share.RowCause.FTC_SM__c, us.Id);		
					}
				}
			}
			
		}
		*/
		
		system.debug('$$$ listSMShare '+listSMShare);
		if(!listSMShare.isEmpty()){
			
			insert listSMShare;
		}
		
	} 
	
	//05/11/2013:ABorsani: creato metodo per valorizzare il campo "Z_MM_UtenteCreatore__c" quando il record
	//						NON viene creato da tablet
	public static void ValorizzaCampi(List<Z_Segnalazioni_Mercato__c> listSM, Map<Id,Z_Segnalazioni_Mercato__c> mapOld){
		
		String currUserId = UserInfo.getUserId();
		
		// Modifica Roberto 07/05/2015 per valorizzare anche il campo email utente creatore.		
		// Recupero la email dell'utente
		User us = cost.currentUser;
		
		for(Z_Segnalazioni_Mercato__c sm: listSM)
			if(!sm.Z_MM_CreaTable__c && sm.Z_UtenteCreatore__c==null)  { 
				sm.Z_UtenteCreatore__c = currUserId;
				// Modifica Roberto 07/05/2015 per valorizzare anche il campo email utente creatore.
				sm.Z_MM_MailUteCreatore__c = us.Email;
			}

	}
	
	static void createSegnalazioneShared(List<Z_Segnalazioni_Mercato__Share> listShared, Z_Segnalazioni_Mercato__c sm, String rowCause, Id userOrGroupId){
        
        Z_Segnalazioni_Mercato__Share sms = new Z_Segnalazioni_Mercato__Share(
						ParentId         = sm.Id,
						AccessLevel      = 'Read',
						RowCause         = rowCause,
						UserOrGroupId    = userOrGroupId
						);
		
		listShared.add(sms);   
    }
    
    static void addUserToMap(Map<Id,List<Z_Segnalazioni_Mercato__c>> mappa, Z_Segnalazioni_Mercato__c tmpSM){
    	
    	if(tmpSM.Z_UtenteCreatore__c!= null)
	    	if(!mappa.containsKey(tmpSM.Z_UtenteCreatore__c))
				mappa.put(tmpSM.Z_UtenteCreatore__c, new List<Z_Segnalazioni_Mercato__c>{tmpSM});
			else
				mappa.get(tmpSM.Z_UtenteCreatore__c).add(tmpSM);
    	
    }
    
    //13/12/2016:ABorsani:spostata logica dal trigger SegnalazioneMercato_BI_BU_Controllo_Installatore
	public static void Controllo_Installatore(List<Z_Segnalazioni_Mercato__c> listSM, Map<Id,Z_Segnalazioni_Mercato__c> mapOld){
		
		//tipi record microsegnalazioni
        RecordType r = Util_Segnalazioni.recTypeMM;//[select Id from RecordType where developerName = :Util_Segnalazioni.RECORD_TYPE_MM];
        RecordType r2 = Util_Segnalazioni.recTypeMM_STC;//[select Id from RecordType where developerName = :Util_Segnalazioni.RECORD_TYPE_MM_STC];
        RecordType r3 = Util_Segnalazioni.recTypeMM_ASS_STC;//[select Id from RecordType where developerName = :Util_Segnalazioni.RECORD_TYPE_MM_ASS_STC];
        
        //tipi record segnalazioni preventivo
        RecordType sp = Util_Segnalazioni.recTypeSP;//[select Id from RecordType where developerName = :Util_Segnalazioni.RECORD_TYPE_SP];
        RecordType sp1 = Util_Segnalazioni.recTypeSP_ASS_STC;//[select Id from RecordType where developerName = :Util_Segnalazioni.RECORD_TYPE_SP_ASS_STC];
               
        for(Z_Segnalazioni_Mercato__c mm: listSM){
        //Controllo che sia una MM e in questo caso controllo se è stato inserito l'installatore
            if(mm.RecordTypeId == r.Id || mm.RecordTypeId == r2.Id || mm.RecordTypeId == r3.Id) {
                //aggiunta variabile runFatturazioneCC
                if (!VariabiliStatiche.runFatturazioneCC && !WFCAFGUtilities.stop && !TriggerUtilities.isDisableForUser()){
                                String errRagSocUtenteFinale = 'Installatore obbligatorio.Uno dei due campi va compilato.';
                        if(mm.Z_MM_RagSoc__c == null && mm.Z_MM_RagSoc_UteFin__c== null){  
                            mm.Z_MM_RagSoc__c.addError(errRagSocUtenteFinale);
                            mm.Z_MM_RagSoc_UteFin__c.addError(errRagSocUtenteFinale); 
                        } //if(mm.Z_MM_RagSoc__c == null &&
                   
                }//if (!VariabiliStatiche.runFatturazioneCC && !WFCAFGUtilities.stop && !TriggerUtilities.isDisableForUser())
            }//if(mm.RecordTypeId == r.Id || mm.RecordTypeId == r2.Id || mm.RecordTypeId == r3.Id)
            
            /*
            * SEGNALZIONI PREVENTIVO
            */
            if(mm.RecordTypeId == sp.Id || mm.RecordTypeId == sp1.Id) {
                //aggiunta variabile runFatturazioneCC
                if (!VariabiliStatiche.runFatturazioneCC && !WFCAFGUtilities.stop && !TriggerUtilities.isDisableForUser()){
            
                    String errNumPrev = 'Codice preventivo o numero ticket obbligatorio.Uno dei due campi va compilato.';
                        if(mm.Z_SP_NPrev__c == null && mm.Z_SP_NTicket__c == null){  
                            mm.Z_SP_NPrev__c.addError(errNumPrev);
                            mm.Z_SP_NTicket__c.addError(errNumPrev); 
                        } //if(mm.Z_SP_NPrev__c == null &&
                   
                }//if (!VariabiliStatiche.runFatturazioneCC && !WFCAFGUtilities.stop && !TriggerUtilities.isDisableForUser())
            }//if(mm.RecordTypeId == sp.Id || mm.RecordTypeId == sp1.Id)
            
            
         } //for(Z_Segnalazioni_Mercato__c mm: Trigger.new)
	}
	
}