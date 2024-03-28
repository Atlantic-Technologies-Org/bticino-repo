/**
*	Autore:			Andrea Borsani
*	Data creazione: 19/02/2013
*	Descrizione:	Contiene i metodi richiamati dall'omonimo trigger 
*   Classe di Test: Test_Contact
**/
public class Contatto {

	//19/02/2013:ABorsani: normalizza nome e cognome del contatto appena inserito
	//					per la ricerca del contatto del blog professionisti
	public static void Normalizza(List<Contact> listCon, Map<Id,Contact> mapOld){
		
		if(mapOld==null)	//Creazione
			for(Contact con: listCon){
				
				if(con.firstName!=null)
					con.Z_FirstNameNorm__c = Normalization.NormalizeName(con.FirstName);
				
				con.Z_LastNameNorm__c = Normalization.NormalizeName(con.LastName);
				// 11/12/2015 Commentato da ROberto per eliminazione campo Email Blog Professionisti
				// perchè non più utilizzato in IAM 2.0
				// con.Z_EmailBlogProf__c = con.Z_EmailBlogProf__c==null? con.Email : con.Z_EmailBlogProf__c;
				
				//20151119:SAnastasi:Ticket da contatto:aggiunti campi telefono, cellulare, localita e provincia 
				if (con.Z_Telefono__c != null) {
					con.Z_TelefonoNorm__c = Normalization.BasicNormalize(con.Z_Telefono__c);
				}
				
				if (con.Z_Cellulare__c != null) {
					con.Z_CellulareNorm__c = Normalization.BasicNormalize(con.Z_Cellulare__c);
				}
                
                if (con.Phone != null) {
					con.Z_Phone_Norm__c = Normalization.BasicNormalize(con.Phone);
				}
                
                if (con.MobilePhone != null) {
					con.Z_MobilePhone_Norm__c = Normalization.BasicNormalize(con.MobilePhone);
				}
				
				if (con.MailingCity != null) {
					con.Z_LocalitaNorm__c = Normalization.BasicNormalize(con.MailingCity);
				}
				
				if (con.MailingState != null) {
					con.Z_ProvinciaNorm__c = Normalization.BasicNormalize(con.MailingState);
				}
				//
			}
		else			//Aggiornamento
			for(Contact con: listCon){
				
				//Confronto i campi da normalizzare: forzo la normalizzazione 
				//se il campo normalizzato risulta vuoto		
			
				if(con.FirstName!= mapOld.get(con.Id).FirstName || con.Z_FirstNameNorm__c==null)
					con.Z_FirstNameNorm__c = Normalization.NormalizeName(con.FirstName);
				
				if(con.LastName!= mapOld.get(con.Id).LastName || con.Z_LastNameNorm__c==null)
					con.Z_LastNameNorm__c = Normalization.NormalizeName(con.LastName);
				// 11/12/2015 Commentato da ROberto per eliminazione campo Email Blog Professionisti
				// perchè non più utilizzato in IAM 2.0
				// con.Z_EmailBlogProf__c = con.Z_EmailBlogProf__c==null? con.Email : con.Z_EmailBlogProf__c;
				
				//20151119:SAnastasi:Ticket da contatto:aggiunti campi telefono, cellulare, localita e provincia 
				if (con.Z_Telefono__c != mapOld.get(con.Id).Z_Telefono__c || con.Z_TelefonoNorm__c == null) {
					con.Z_TelefonoNorm__c = Normalization.BasicNormalize(con.Z_Telefono__c);
				}
				
				if (con.Z_Cellulare__c != mapOld.get(con.Id).Z_Cellulare__c || con.Z_CellulareNorm__c == null) {
					con.Z_CellulareNorm__c = Normalization.BasicNormalize(con.Z_Cellulare__c);
				}
                
                if (con.Phone != mapOld.get(con.Id).Phone || con.Z_Phone_Norm__c == null) {
					con.Z_Phone_Norm__c = Normalization.BasicNormalize(con.phone);
				}
                
                if (con.MobilePhone != mapOld.get(con.Id).MobilePhone || con.Z_MobilePhone_Norm__c == null) {
					con.Z_MobilePhone_Norm__c = Normalization.BasicNormalize(con.MobilePhone);
				}
				
				if (con.MailingCity != mapOld.get(con.Id).MailingCity || con.Z_LocalitaNorm__c == null) {
					con.Z_LocalitaNorm__c = Normalization.BasicNormalize(con.MailingCity);
				}
				
				if (con.MailingState != mapOld.get(con.Id).MailingState || con.Z_ProvinciaNorm__c == null) {
					con.Z_ProvinciaNorm__c = Normalization.BasicNormalize(con.MailingState);
				}
				
			}
	}
	
	//13/01/2014:ABorsani: aggiunto metodo per prevenire la cancellazione dei contatti
	//						associati a utenti del portale 
	public static void checkPortalUser(Map<Id,Contact> mapOld){
		
		for(Z_PortalUser__c pu: [select id,Z_Contatto__c 
								from Z_PortalUser__c 
								where Z_Contatto__c in :mapOld.keySet() and
										Z_isEnabled__c = true])
			mapOld.get(pu.Z_Contatto__c).addError('Contatto associato ad un\'utenza portale');
	
	}
	
	//20140221:SAnastasi: copia i dati UE del Contatto sull'Account associato
	public static void copyEUDataToAccount(List<Contact> triggerNew, Map<Id,Contact> triggerOldMap) { 
		
		if (!VariabiliStatiche.stopCopyEUDataToAccount) {
		
			Set<Id> accountIds = new Set<Id>();
			for (Contact c : triggerNew) 
	       		accountIds.add(c.AccountId);
			
			Map<Id, Account> accounts = new Map<Id, Account>([SELECT Id, Z_Partita_IVA__c, Z_Stato_Fatt__c, Z_isPartitaIvaValid__c, createdDate //EScudo 28/08/17 added createdDate
																FROM Account
																WHERE Id IN :accountIds]);
			List<Account> accountsToUpdate = new List<Account>{};
			
			List<Contact> contactsToUpdate = new List<Contact>{};
			
			// Update
			for (Contact newC : triggerNew) {
				Contact oldC = triggerOldMap.get(newC.Id);
				
				//if ((newC.Z_PIVA_UE__c != null && newC.Z_PIVA_UE__c != '') || (newC.Z_PIVA_WEB__c != null && newC.Z_PIVA_WEB__c != '')) {
					//if ((newC.Z_PIVA_UE__c != oldC.Z_PIVA_UE__c) || (newC.Z_PIVA_WEB__c != oldC.Z_PIVA_WEB__c)) {
						//Contatto.copyEUDataToAccount(Trigger.new, Trigger.oldMap);
						
						if ((newC.Z_PIVA_UE__c != null && newC.Z_PIVA_UE__c != '') && (newC.Z_PIVA_UE__c != oldC.Z_PIVA_UE__c)) {
							system.debug('--UE--');
							Account a = accounts.get(newC.AccountId);
							if (newC.Z_PIVA_UE__c != a.Z_Partita_IVA__c) {
								if (a.Z_Stato_Fatt__c) {
									// Account non fatturabile
									a.Z_Partita_IVA__c = newC.Z_PIVA_UE__c;
									a.Z_isPartitaIvaValid__c = true;
								} else {
									// Account fatturabile
									// P.IVA da verificare
									Contact tmpC = new Contact(Id = newC.Id, Z_PIVA_da_Verificare__c = true);
									contactsToUpdate.add(tmpC);
								}
							} else {
								if (!a.Z_isPartitaIvaValid__c) {
									a.Z_isPartitaIvaValid__c = true;
								}
							}
							accountsToUpdate.add(a);
						} 
						else if ((newC.Z_PIVA_WEB__c != null && newC.Z_PIVA_WEB__c != '') && (newC.Z_PIVA_WEB__c != oldC.Z_PIVA_WEB__c)) {
							system.debug('--WEB--');
							Account a = accounts.get(newC.AccountId);
							if (newC.Z_PIVA_WEB__c != a.Z_Partita_IVA__c) {
								if (a.Z_Stato_Fatt__c) {
									// Account non fatturabile
									a.Z_Partita_IVA__c = newC.Z_PIVA_WEB__c;
									a.Z_isPartitaIvaValid__c = false;
								} else {
									// Account fatturabile
									// P.IVA da verificare
									Contact tmpC = new Contact(Id = newC.Id, Z_PIVA_da_Verificare__c = true);
									contactsToUpdate.add(tmpC);
								}
							} else {
								if (!a.Z_isPartitaIvaValid__c) {
									a.Z_isPartitaIvaValid__c = false;
								}
							}
							//a.Z_Partita_IVA__c = newC.Z_PIVA_WEB__c;
							//a.Z_isPartitaIvaValid__c = false;
							accountsToUpdate.add(a);
						}	
									
					//}
				//}
				
			}
			
			if (!contactsToUpdate.isEmpty()) {
				system.debug('contactsToUpdate: ' + contactsToUpdate);
				VariabiliStatiche.stopCopyEUDataToAccount = true;
				update contactsToUpdate;
			}	
				
			if (!accountsToUpdate.isEmpty()) {
				system.debug('accountsToUpdate: ' + accountsToUpdate);
				update accountsToUpdate;
			}	
			
		}
	}
	
	/* 30/10/2017:ABorsani:commentato perché non più utilizzato in seguito a dismissione sullo IAM un anno prima
	
	//06/06/2014:ABorsani:per i nominativi associati a clienti finali
	// la modifica della ragione sociale deve essere applicata anche al cliente
	public static void updateNameClientiFinali(List<Contact> triggerNew, Map<Id,Contact> triggerOldMap){
		
		Map<Id,List<Contact>> mapClienti = new Map<Id,List<Contact>>();
		
		Contact oldCon;
		for(Contact con: triggerNew){
			
			oldCon = triggerOldMap.get(con.Id);
			
			//Si verifica la variazione sulla ragione sociale
			if(con.FirstName!=oldCon.FirstName || con.LastName!=oldCon.LastName)
				if(!mapClienti.containsKey(con.AccountId))
					mapClienti.put(con.AccountId, new List<Contact>{con});
				else
					mapClienti.get(con.AccountId).add(con);
		} //for(Contact con:
		
		if(!mapClienti.isEmpty()){
			
			Utility__c utCS = Utility__c.getInstance();
			
			List<Account> listAccUpd = new List<Account>();
			
			List<Contact> tmpListCon;
			for(Account acc: [select id,Name
							 from Account
							 where id in :mapClienti.keySet() and Z_Macrocategoria_BT__c=:utCS.IAM_CATEGORIA_PRIVATI__c]){
			
				tmpListCon = mapClienti.get(acc.Id);
				if(tmpListCon.size()>1)
					//Segnala un caso che non dovrebbe verificarsi: un account di macrocategoria "CFI" possiede più di un nominativo  
					for(Contact con: tmpListCon)
						con.addError('Il cliente ['+acc.Id+'] avente macrocategoria ['+utCS.IAM_CATEGORIA_PRIVATI__c+'] possiede più di un nominativo');
				else
					//Aggiorno la ragione sociale del cliente con macrocategoria "CFI" con quella del contatto 	
					listAccUpd.add(new Account(Id=acc.Id,Name=tmpListCon[0].FirstName+' '+tmpListCon[0].LastName));
			}
				
			if(!listAccUpd.isEmpty())
				update listAccUpd;			 
		}
	}
	*/
	
	//25/05/2017:ABorsani:spostata logica dal trigger Contact_BI_BU_Valorizza_Campi
	//			CRM-634-Flag Principale - Impostare a false in fase di creazione contatto
	public static void ValorizzaCampi (List<Contact> listNew, Map<Id,Contact> mapOld){
		
		boolean isInsert = (mapOld==null);
		
		// 08.05.2012:AFranzini - Se sto cambiando il Parco Clienti rendo inattivo il trigger
	    if(gestioneParcoUtenti.isRunParcoClienti()&& !VariabiliStatiche.runLeadConversionBatch) return;
	    
	    //29/08/2011:ABorsani: aggiunta condizione var statica runCodiceServizi
	    //07/12/2011:ABorsani: commentato if e sostituito
	    // if ( !TriggerUtilities.isDisableForUser() && !VariabiliStatiche.runCodiceServizi)
	    //04/03/2016 - Rotatori - Aggiunta condizione TriggerUtilities.isBypassTrigger per allineamento Macrocategoria
	    if ( (!TriggerUtilities.isDisableForUser()  || TriggerUtilities.isBypassTrigger) || 
	            (!WFCAFGUtilities.stop && VariabiliStatiche.runLeadConversionBlogProf)||
	            (!WFCAFGUtilities.stop && VariabiliStatiche.runLeadConversionBatch)){
	            	   
	        Contact c = listNew[0];
	        Contact oldC = !isInsert? mapOld.values()[0] : new Contact();
	             
	        // Se il contatto NON E' ATTIVO non si può fare nulla
	        if (c.Z_Stato_Nominativo__c != cost.cliNonAttivo && !VariabiliStatiche.runDisattivaCliente ) {
	        
	            // Il trigger viene eseguito se:
	            //     - non ho stop da altri trigger (ad esempio il WF di creazione anagrafica)
	            //     OPPURE
	            //     - sto inserendo un contatto originato da un prospect
	            // Ciò si è reso necessario perché nella conversione Lead-Account le operazioni di inserimento Account (e relativi trigger) ...
	            // ... e inserimento Contact (e relativi trigger) fanno parte del medesimo contesto il che comporta che la variabile stop settata a ...
	            // ... true in Account_AI_Deduplica per evitare inneschi infiniti di trigger in Account, non permette l'esecuzione dei trigger in Contact ...
	            // ... se condizionati semplicemente sul valore sella variabile stessa
	            system.debug('ALB - CS 2 -'+WFCAFGUtilities.stop );
	            
	            //01/03/2013:ABorsani: aggiunto criterio per blog professionisti (Trigger.isUpdate && VariabiliStatiche.runLeadConversionBlogProf)
	            //20/03/2013:ABorsani: aggiunto criterio per conversione batch (Trigger.isUpdate && VariabiliStatiche.runLeadConversionBatch)
	            if (!WFCAFGUtilities.stop || (isInsert && c.Z_Da_Prospect__c) || (!isInsert && VariabiliStatiche.runLeadConversionBlogProf)||
	                    (Trigger.isUpdate && VariabiliStatiche.runLeadConversionBatch) ){
	                    	               
	                //03/11/2011:ABorsani: all'interno della stessa interrogazione devo recuperare anche l'account precedente
	                Set<Id> setAcc = new Set<Id>{};
	                if(c.AccountId != null)     setAcc.add(c.AccountId);
	                if(oldC.AccountId != null)  setAcc.add(oldC.AccountId);
	                
	                //EScudo 28/08/17 added createdDate 
	                Map<Id,Account> mapAcc = new Map<Id,Account>([	select 	Id,OwnerId,Z_Codice_Servizi__c,Z_MacroCat__c,Z_Macrocategoria__c,
	                														Z_Partita_Iva__c, createdDate 
	                                      							from 	Account
	                                      							where 	Id in :setAcc]);
	
	                Account acc     =   mapAcc.get(c.AccountId);
	                Account accOld  =   mapAcc.get(oldC.AccountId);
	                
	                if(acc!=null){
	                	
	                    c.OwnerId = acc.OwnerId;
	                    
	                    //04/03/2016 - Rotatori - Assegnazione necessaria per Regola Convalida su Contact "Aggiornamento Macrocategoria"
	                    //18/07/2018:ABorsani: aggiunto if per CRM-1104: Bloccare modifica macrocategoria per i dipendenti BT
	                    if(acc.Z_Partita_IVA__c	!=	Cost.Bticino_PIVA)
	                    	c.Z_MacroCat__c	=	acc.Z_MacroCat__c;
	                    //
	                    
	                    if(isInsert){   //Inserimento contatto
	
	                        //if(!VariabiliStatiche.runCodiceServizi)   
	                            CodiceServizi.checkCSContatto(acc,accOld,c);
	                    }else{ //Trigger.IsUpdate
	                    
	                        oldC = mapOld.values()[0];
	                        
	                        if(c.AccountId != oldC.AccountId){
	                        
	                            if(!VariabiliStatiche.runCodiceServizi){
	                                system.debug('$$$ cambio cs per variazione acc');
	                                CodiceServizi.checkCSContatto(acc,accOld,c);    
	                            }
	                            
	                            // Modifica Roberto 23/03/2011
	                            List<Contact> oldContatti =[select id
	                            							from Contact
	                            							where AccountId = :oldC.AccountId];
	                            							
	                            List<Contact> listContattiPrinc =[select id
	                            									from Contact
	                            									where AccountId = :c.AccountId and
	                            											Z_Nominativo_Principale__c = true];
	                            
	                            // Se esiste un solo contatto, è possibile spostarlo anche se principale
	                            if (oldContatti.Size() == 1 ){
	                            	
	                                // Se esiste un nominativo principale, forzo il flag principale del nuovo nominativo a false
	                                // Modifica Roberto del 23/03/2011
	                                c.Z_Nominativo_Principale__c = !listContattiPrinc.IsEmpty()? false : true;
	                                                  
	                                bicFutureClass.AccountUpdate( oldC.AccountId );
	                            } else  
	                                // Non è possibile spostare il nominativo principale in presenza di altri nominativi
	                                if (oldc.Z_Nominativo_Principale__c==true )
	                                    c.addError('Non è possibile spostare il nominativo principale in presenza di altri nominativi');
	                                else
	                                    // Se esiste un nominativo principale, forzo il flag principale del nuovo nominativo a false
	                                    // Modifica Roberto del 23/03/2011
	                                    c.Z_Nominativo_Principale__c = !listContattiPrinc.IsEmpty()? false : true;

	                        }else{  //c.AccountId == oldC.AccountId
	                        
	                            //if(!VariabiliStatiche.runCodiceServizi)
	                            //01/03/2013:ABorsani: aggiunto criterio per blog professionisti (Trigger.isUpdate && VariabiliStatiche.runLeadConversionBlogProf)
	                            //12/01/2016 - Rotatori - Cambiato campo Z_Macrocategoria__c con Z_MacroCat__c
                                if((CodiceServizi.checkMacroCatOldNOCatAge(acc))
                                    || (Trigger.isUpdate && VariabiliStatiche.runLeadConversionBlogProf))
                                        c.Z_Codice_Servizi_Contatto__c = acc.Z_Codice_Servizi__c;
                                else
                                    if(c.Z_Codice_Servizi_Contatto__c==null)
                                        c.addError('Specificare un valore per codice servizi');
	                        }
	                
							// Roberto 24/08/2017 per gestione richiesta cancellazione 
	                        if ( c.Z_Stato_Nominativo__c == Util_Contact.Stato_RichEliminazione) {	
	                        	// Roberto 12/01/2018 per permettere la cancellazione anche con motivo "NON DEFINITO"
	                       		//if(c.Z_RicEli_Motivo__c == Util_Contact.Motivo_Eliminazione || c.Z_RicEli_Motivo__c == '' || 
	                       		//   c.Z_RicEli_Motivo__c == null )
	                       		if(c.Z_RicEli_Motivo__c == '' || c.Z_RicEli_Motivo__c == null ) {
	                       	    	c.addError(Util_Contact.Error_RichEliminazione);
	                       		} else {
	                       			if (c.Z_RicEli_Utente__c == null ) {
	                       				c.Z_RicEli_Data__c = system.today();
	                       				c.Z_RicEli_Utente__c = UserInfo.getUserId();
	                       			}
	                       		}
	                       }	                
	                
	                    }
	                    
	                    // Gestione Nominativo Principale
	                    // Se sto convertendo un prospect, il contatto creato sarà il principale
	                    // Se sto inserendo un nuovo nominativo principale oppure sto elevando a principale un nominativo che non lo era (anche contestualmente allo spostamento), ...
	                    // ... oppure sto spostando un nominativo principale, devo controllare che non esista già un nominativo principale fra quelli legati al cliente di riferimento.
	                    // Il tutto tenendo conto che, in inserimento, il contatto da cui parto non è ancora presente nel DB e che, quindi, non occorre condizionare particolarmente la query
	                    //Edit EScudo 28/08/17 considero anche il caso di conversione lead su cliente esistente, confrontando data/ora di creazione del cliente con data/ora attuale
	                    Long dt1Long = acc.CreatedDate.getTime();
                        Long dt2Long = DateTime.now().getTime();
                        Long milliseconds = dt2Long - dt1Long;
                        Long seconds = milliseconds / 1000;
                        if (isInsert && c.Z_Da_Prospect__c && seconds < 30)
	                        c.Z_Nominativo_Principale__c = true;
	        
	                    if (!isInsert && !c.Z_Nominativo_Principale__c && oldC.Z_Nominativo_Principale__c && c.AccountId == oldC.AccountId)
	                        c.addError('Non è possibile passare da nominativo principale a secondario');
	        
	                    if ((isInsert && c.Z_Nominativo_Principale__c) ||
	                    	(!isInsert && ((c.Z_Nominativo_Principale__c && !oldC.Z_Nominativo_Principale__c)))){
	                    		
		                        Contact[] otherCs = [select Id
		                        					from Contact
		                        					where AccountId = :c.AccountId AND
		                        							Id <> :c.Id
		                        					for update];
		        
		                        for (Contact otherC : otherCs)
		                            otherC.Z_Nominativo_Principale__c = false;
		        
		                        WFCAFGUtilities.stop = true;
		                        update otherCs;
	                    }
	
	                } //if(acc!=null)
	            } //if (!WFCAFGUtilities.stop || (Trigger.IsInsert && c.Z_Da_Prospect__c))        
	        } 
	        // 02/10/2019:ABorsani:commentato per 29694 - Regola di convalida contatto
	        //else
	        //	//07/02/2019:ABorsani:aggiunta variabile bypassInactiveContact per 23011 - Batch_DeleteContactLead
	        //	if(!VariabiliStatiche.runDisattivaCliente && !VariabiliStatiche.bypassInactiveContact){
	        //	//	
	        //		c.addError('******** Non è possibile gestire un nominativo NON ATTIVO **********');
	        //	}
			//
			
	    } //if ( !TriggerUtilities.isDisableForUser() && !VariabiliStatiche.runCodiceServizi)
	}
	
	//25/05/2017:ABorsani:creato per forzare il primo nominativo inserito come principale
	//			CRM-634-Flag Principale - Impostare a false in fase di creazione contatto
	public static void checkNominativo(List<Contact> listNew){
		
		Map<Id,List<Contact>> mapAccCon = new Map<Id,List<Contact>>();
		Set<Id> setAccMainCon = new Set<Id>();
		
		for(Contact con: listNew)
			if(con.AccountId!=null){
				
				//Raggruppamento nominativi per cliente
				
				if(mapAccCon.containsKey(con.AccountId)){
				
					mapAccCon.get(con.AccountId).add(con);
					
					//Se nel caricamento massivo è indicato un nominativo principale, allora non si forzerà
					// il nominativo principale
					if(con.Z_Nominativo_Principale__c)
						setAccMainCon.add(con.AccountId);
					
				}else
					mapAccCon.put(con.AccountId, new List<Contact>{con});
			}
			
		if(!mapAccCon.isEmpty()){
			
			for(Account acc: [select id, (select id
										 from Contacts
										 limit 1)
								from Account
								where id in :mapAccCon.keySet()
								for update])
				if(acc.Contacts.isEmpty()){
				
					//Qualora non ci sono altri nominativi sul cliente, allora il primo nominativo sarà principale,
					// SOLO se nel caricamento massivo NON è presente il nominativo principale
					if(!setAccMainCon.contains(acc.Id)){
						
						Contact con = mapAccCon.get(acc.Id)[0];
						con.Z_Nominativo_Principale__c = true;
						system.debug('$$$ con main '+con);
					}
				}
			
		} //if(!mapAccCon.isEmpty())
				
	}
	// Roberto 11/09/2017
	// Gestione richiesta eliminazione.
	// Commentata il 22/09 per incompatibilità con WF di approvazione.
	//public static void EliminaSuRichiesta (List<Contact> listNew, Map<Id,Contact> mapOld) {
	//	List<Contact> listCon = new List<Contact>();		
	//	for(Contact con: listNew)
	//		if(con.Z_ElimApprove__c && con.Z_ElimApprove__c != mapOld.get(con.id).Z_ElimApprove__c) {
	//			listCon.Add(con.Clone(true,true));
	//		}	
	//	delete listCon;
	//}
	
	// Roberto 11/09/2017
	// In caso di update, se richiesta eliminazione, si verifica che ci sia più di un contatto per il 
	// cliente
	public static void CheckNumContatti(List<Contact> listNew, Map<Id,Contact> mapOld) {
		
		List<Contact> listCon = new List<Contact>();
		set<id> setAccId = new set<id>();
		map<id,list<Contact>> mapAccCont = new  map<id,list<Contact>>();
		
		for(Contact con: listNew)
			if(con.Z_Stato_Nominativo__c == Util_Contact.Stato_RichEliminazione
			   && con.Z_Stato_Nominativo__c != mapOld.get(con.id).Z_Stato_Nominativo__c) {
				
				listCon.Add(con.Clone(true,true));
			    setAccId.Add(con.AccountId);
			    
			    if(!mapAccCont.ContainsKey(con.AccountId)) {
			    	mapAccCont.Put(con.AccountId,new list<Contact>{con} );
			    } else {
			    	mapAccCont.Get(con.AccountId).add(con);
			    }
			}
		
		if (!listCon.isEmpty()) {
			
			for(AggregateResult ar: [Select count(id) numCont, AccountId 
			                    from Contact
			                   where AccountId in :setAccId 
			                group by AccountId] ) {
			                
				integer nc = (integer)ar.get('numCont');                
			    string acc = (String)ar.get('AccountId');
			    
			   if (nc == 1) {
			   		for ( Contact con: mapAccCont.Get(acc))
			   			con.adderror('Non è permesso richiedere l\'eliminaizone di tutti i nominativi del cliente');
			   }             
			                
			}
		}
	}
		
	//10/10/2017:ABorsani:spostata logica dal trigger Contact_AI_Privacy
	//Gestisce l'invio dell'informativa della privacy e associa il contatto
	//	a una delle campagne riferite alla privacy dell'anno in corso.
	//Imposta sul contatto il riferimento all'ultima Campagna a cui è
	// associato (Necessario per filtro su report Email rimbalzate)
	public static void PrivacyHandler(List<Contact> listNew, Map<Id,Contact> mapOld){
		
		// 08.05.2012:AFranzini - Se sto cambiando il Parco Clienti rendo inattivo il trigger
	    //11/04/2013:ABorsani: blocco trigger in caso di creazione del nominativo da portali web o conversione lead
	    if(gestioneParcoUtenti.isRunParcoClienti() || VariabiliStatiche.runCreazioneNominativoWeb
	    	|| VariabiliStatiche.runLeadConversionBlogProf)
	    	return;
	      
	    List<CampaignMember> listCM = new List<CampaignMember>();
	    
	    Id mailCamp, cartCamp;
	    String msg=null;
	    
	    Campaign__c campCS 				= Campaign__c.getInstance();
	    Util_Campagna.PrivacyData pd 	= Util_Campagna.retrievePrivacyData(campCS);
		msg = pd.msg;
		mailCamp = pd.mailCamp;
		cartCamp = pd.cartCamp;
	
	    if(msg!=null){
	        msg +='\n\nDi conseguenza, i seguenti contatti non risultano associati sulle campagne:\n';
	        
	        for(Contact c: listNew)
	            msg += '['+c.Id+']\n\n';
	        
	        Util_Campagna.sendEmailErrorPrivacy(campCS, msg);
	        
	    }else{   //Entrambe le campagne esistono
	        
	        //30/10/2017:ABorsani:aggiunto
	        Set<Id> setContCampEmail = new Set<Id>();
	        //
	        
	        Map<Contact,Id>	mapContAcc		= new Map<Contact,Id>();
	        Account tmpAcc;
	        
	        //05/09/2011:ABorsani:Verifico che il contatto NON appartenga al cliente Bticino 
	        //			attraverso il controllo della partita iva
	        Map<Id,List<Contact>> mapAccCon = new Map<Id,List<Contact>>();
	        List<Contact> tmpListCon;
	        
	        //Estrazione mansioni da escludere dalla campagna privacy
	        Set<String> setNomeMansContEscluse = new Set<String>();
	        if(String.isNotBlank(campCS.MansConExcluded__c)){
	        	
	            for(String mans: campCS.MansConExcluded__c.split(','))
	                setNomeMansContEscluse.add(mans.trim().toLowerCase());                       
	                
	        } //if
	        
	        String tmpRuolo, tmpEmail;
	        boolean isPaperCampEmailCC, isPaperCampEmailFTC;
	        
	        //Scorro i contatti per determinare il loro account a cui sono associati
	        for(Contact con: listNew){
	        	
	        	//11/12/2018:ABorsani:aggiunto per GDPR - Parte I
	        	if(con.Z_Macrocat__c!=Cost.Macrocat_AGE && con.Z_Macrocat__c!=Cost.MACROCAT_CAT && !con.Z_IsRunMerge__c){
	        	//	
		        	tmpRuolo = (String.isNotBlank(con.Z_Ruolo__c)? con.Z_Ruolo__c.toLowerCase():'');
		        	
		            //20/09/2011:ABorsani: escludo il contatto fittizio creato nell'invio della mail sul caso
		            //28/02/2012:ABorsani: controllo che la mansione NON appartenga a quelle escluse
		            //30/10/2017:ABorsani: controllo della mansione avviene sul campo Z_Ruolo__c
		            //if(con.LastName != 'FAKE-EMAIL' && !setIdMansContEscluse.contains(con.Z_Qualifica_Contatto__c))
		            //if(con.LastName != 'FAKE-EMAIL' && !setNomeMansContEscluse.contains(con.Z_Ruolo__c))
		            if(con.LastName != 'FAKE-EMAIL' && !setNomeMansContEscluse.contains(tmpRuolo))
		                if(!mapAccCon.containsKey(con.AccountId))
		                    mapAccCon.put(con.AccountId,new List<Contact>{con});
		                else
		                    mapAccCon.get(con.AccountId).add(con);
	        	}
	            //
	              
	        } //for
	        
	        if(!mapAccCon.isEmpty()){
	        	
	        	//11/12/2018:ABorsani:aggiunto per GDPR - Parte I
	        	List<String> listNazGdpr = Util_Nazione.listCountryGdpr;
	        	//
	        	
	        	if(!listNazGdpr.isEmpty()){
	        		
	        		//Recupero la partita iva degli account
			        //11/12/2018:ABorsani: rimozione partita iva - GDPR Parte I - esclusione clienti estero/Bticino/Comdata
			        Map<Id,Account> mapCheckAccount = new Map<Id,Account>(
			                                                [select id//, Z_Partita_IVA__c
			                                                 from Account
			                                                 where id in :mapAccCon.keySet() and
			                                                 		BillingCountry in :listNazGdpr and
			                                                 		Z_ExcludeGdpr__c=false
			                                                 		]);
			        //
			        
			        tmpListCon = new List<Contact>();
			        
			        //Verifico che gli account NON corrispondano al cliente Bticino
			        for(id idAcc: mapAccCon.keySet()){
			        	
			        	//11/12/2018:ABorsani: rimozione partita iva - GDPR Parte I - esclusione clienti estero/Bticino/Comdata
			            //tmpAcc = mapCheckAccount.get(idAcc);
			            //if(tmpAcc.Z_Partita_IVA__c != Cost.Bticino_PIVA)
			            if(mapCheckAccount.containsKey(idAcc))
			                tmpListCon.addAll(mapAccCon.get(idAcc));
			            //
			        } //for
			        
			        //Nel caso ci siano solamenente contatti Bticino, il trigger termina
			        if(!tmpListCon.isEmpty()){
			        	
			        	List<Contact> listContUpd= new List<Contact>();
			        	Contact contTmp;
			        	
			        	//27/11/2018:ABorsani: aggiunto per GDPR - Parte I
			        	boolean isInsert = (mapOld==null);
			        	String emailCC, emailFTC;
			        	//
			        	
			            //for(Contact con: listCont) {
			            for(Contact con: tmpListCon){
			            	
			            	//27/11/2018:ABorsani:commentata versione originale in quanto l'email CC non è più necessaria
			            	//			per le campagne GDPR - Parte I
			            	//////Si controlla nell'ordine l'email del call center quindi quella del FTC
			            	//isPaperCampEmailCC 	= Util_Campagna.isEmailPaperCamp(con.Z_Email__c);
			            	//isPaperCampEmailFTC	= Util_Campagna.isEmailPaperCamp(con.Email);
			            	//Util_Contatto.gestioneCampagneGdpr(isPaperCampEmailCC,isPaperCampEmailFTC, mapContAcc, con, cartCamp,
		    				//									listContUpd, listCM,setContCampEmail, mailCamp);
			            	
			            	if((isInsert || (con.Email!=mapOld.get(con.Id).Email))){
			            		
			            		emailFTC 	= con.Email;
			            	
			            		isPaperCampEmailFTC = Util_Campagna.isEmailPaperCamp(emailFTC);
			            		
			            		Util_Contatto.gestioneCampagneGdpr(isPaperCampEmailFTC, mapContAcc, con, cartCamp,
		    														listContUpd, listCM, setContCampEmail, mailCamp);
			            	}
			            	//
			                
			            } //for(Contact c: listCont) {
			            
			            //Recupero gli indirizzi mail degli account creati dal wizard
			            if(!mapContAcc.isEmpty()){
			            	
			                Map<Id,Account> mapAccEmail = new Map<Id,Account>([select id,Z_Posta_Elettronica__c 
										                                         from Account
										                                         where id in :mapContAcc.values()]);
							
			                system.debug('$$$ mapAccEmail '+mapAccEmail);                        
			                if(!mapAccEmail.isEmpty())
			                    Util_Contatto.processContactsWithEmail(mapContAcc, mapAccEmail, cartCamp, mailCamp,
			                    										setContCampEmail, listContUpd, listCM);
			                else
			                    Util_Contatto.processContactsWithoutEmailWizard(mapContAcc, cartCamp, setContCampEmail, listContUpd, listCM);
			                    
			            } //if
			            
			            update listContUpd;
			            
			      		Util_Contatto.createCmAndGetExistingCm(new Map<Id, Contact>(listNew), listCM);
			            
			        	Util_Contatto.sendEmailBatch(setContCampEmail, listCM);
			        
			        } //if(!tmpListCon.isEmpty())
		        
	        	} //if(!listNazGdpr.isEmpty())
	        	
	        } //if(!mapAccCon.isEmpty())
	        
	        
	    } //else di if(msg!=null)
	    
	}
    
}