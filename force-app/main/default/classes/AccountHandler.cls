/**
*	Autore:			Andrea Borsani
*	Data creazione: 16/10/2018
*	Descrizione:	Contiene le logiche relative ai trigger degli account
*
*	Classi di test: Test_Account, Test_Account_New
*
**/
public class AccountHandler {

	static final String CLASS_NAME = AccountHandler.class.getName();
	
	public static Account checkAreaAmmWEA(Account acc){

		List<AP_Area_Amministrazione__mdt> areaAmmMDTList = [SELECT AreaAmministrazione__c, MailReferente__c
															FROM	AP_Area_Amministrazione__mdt];

		Set<String> setEmailReferente = new Set<String>();
		for(AP_Area_Amministrazione__mdt areaAmmWea : areaAmmMDTList){
			if(!setEmailReferente.contains(areaAmmWea.MailReferente__c)){
				setEmailReferente.add(areaAmmWea.MailReferente__c);
			}
		}

		if(!setEmailReferente.isEmpty()){

			Map<String,Id> mailIdMap = new Map<String,Id>();

			List<User> userList = [SELECT	Id, Email
									FROM	USER
									WHERE	Email IN: setEmailReferente ];
			if(!userList.isEmpty()){
				
				for(User us : userList){
					mailIdMap.put(us.Email,us.Id);
				}

				for(AP_Area_Amministrazione__mdt apAreaMDT : areaAmmMDTList){
					if(apAreaMDT.AreaAmministrazione__c==acc.Z_AreaAmm__c){
						acc.ApprovatoreAreaAmministrazione__c = mailIdMap.get(apAreaMDT.MailReferente__c);
						break;
					}
				}
			}
		}

		return acc;
	}

	public static void checkAreaAmm(List<Account> listNew, Map<Id,Account> mapOld){

    	boolean isInsert = (mapOld==null);

    	List<Account> 	listAccUpd	= new List<Account>();
    	Map<Id,Account> mapAccUpd	= new Map<Id,Account>();

    	for(Account acc:listNew){

    		if(!isInsert){
    			/*system.debug('### accHandler:checkApprovalStep:acc '+acc.Z_CheckAreaAmm__c+
    						' - mapOld.get(acc.Id).Z_CheckApprovalStep__c '+mapOld.get(acc.Id).Z_CheckAreaAmm__c);*/
			}

    		if(acc.Z_CheckAreaAmm__c &&
    		   (isInsert || acc.Z_CheckAreaAmm__c!=mapOld.get(acc.Id).Z_CheckAreaAmm__c)){

    		   		mapAccUpd.put(acc.Id, acc);
    				listAccUpd.add(new Account(Id=acc.Id));
    		   }
    	}

    	if(!listAccUpd.isEmpty()){

    		integer i=0;
    		String msg;

    		//Forzatura update per verifica su regole di convalida
    		for(Database.SaveResult sr: database.update(listAccUpd, false)){

    			if(!sr.isSuccess()){

    				msg = '';
    				for(Database.Error err: sr.getErrors()){
    					msg += (String.isBlank(msg)?'':' - ') + err.getMessage();
					}
					
    				mapAccUpd.get(listAccUpd[i].Id).addError(msg);
    			}

    			i++;
    		}
    	}
    }

    //16/10/2018:ABorsani:spostato da trigger Account_AU_KYC_Check
    public static void checkAccountKYC(List<Account> listNew, Map<Id,Account> mapOld){

    	//29/8/2017:RDellAcqua: creato metodo
		if (!WFCAFGUtilities.stop && !TriggerUtilities.isDisableForUser() && !VariabiliStatiche.runUpdateAccStartWEA){

	    	List<Account> newAccounts 		= new List<Account>();
	        Map<Id,Account> map_oldAccount 	= mapOld;
	        Map<Id, Account> accMap 		= new Map<Id,Account>(listNew);

	        integer i = 0;
	        String 	msg;

	        for(Account acc: listNew){
	            //Verifico che il flag sia stato modificato e valga "FALSE" dopo la chiusura del
	            //processo di approvazione
	            if(acc.Z_KYC_Check__c==true && acc.Z_KYC_Check__c != map_oldAccount.get(acc.Id).Z_KYC_Check__c){
	                //Memorizzo l'id dell'account
	                //setAccount.add(acc.Id);
	                newAccounts.Add(new Account (id = acc.id));
				}
			}

	        //update newAccounts;
	        for(Database.SaveResult sr: Database.update(newAccounts, false)){
	        	if(!sr.isSuccess()) {

	          		msg = '';

	         		for (Database.Error err : sr.getErrors())
	            		msg += (String.isNotBlank(msg) ? ' ' : '' ) + err.getMessage();
			            //Messaggio di errore
			            accMap.get(newAccounts[i].Id).addError(msg);
	        		}

	        	i++;
	     	 }
	    }
	    //
    }

	@testVisible
	static	String	faseWeaCheckCLE		=	'CheckCLE';

	@testVisible
	static	String	faseWeaRifiutoCLE	=	'RifiutoCLE';

	@testVisible
	static	String	embargoTotale		=	'Totale';

	@testVisible
	static	String	embargoParziale		=	'Parziale';
	
	//02/08/2022:ABorsani:added for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
	@testVisible
	public static	String	embargoNo			=	'No';
	//
	
	@testVisible
	static	String	embargoVuoto		=	'Vuoto';

	@testVisible
	static	decimal fatturatoLimite		=	1000000;

	@testVisible
	static	String	appartenenzaSi		=	'Si';

	@testVisible
	static	String	corruptToCheck		=	'Check da eseguire';

	@testVisible
	static	String	corruptChecked		=	'Check già eseguito';

	@testVisible
	static	String	corruptNotReq		=	'Non necessario';

	@testVisible
	static	String	feedbackLegalKO		=	'KO';
	
	@TestVisible
	static Id recTypeWeaId	=	Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get(Cost.ACC_RT_WEADevName).getRecordTypeId();

	public static void checkFaseWEA(list<Account> listAccount, Map<Id,Account> mapOld) {

		String debugPrefix = '### '+CLASS_NAME+'.checkFaseWEA';

		if (mapOld != null) {

			List<Account> lWEAccount = new List<Account>();
			
			for (Account acc :listAccount) {
				
				//system.debug('######@ acc.RecordTypeId: ' + acc.RecordTypeId+ ' - recTypeWeaId: ' + recTypeWeaId);

				if (acc.RecordTypeId == recTypeWeaId) {
					lWEAccount.add(acc);
				}
				//03/08/2022:ABorsani:added for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
				else{
					
					if(acc.FaseWEA__c!=mapOld.get(acc.Id).FaseWEA__c){
						lWEAccount.add(acc);
					}
				}
			}

			if(!lWEAccount.isEmpty()){
				
				/*
				Savepoint sp = Database.setSavepoint();
				List<Attachment> listAttach = [SELECT	Id, ParentId
												FROM	Attachment
												WHERE	ParentId IN :lWEAccount];
												
				Map<Id, Id> mapIdAccountIdAttach = new Map<Id, Id>();

				// Mi interessa sapere se c'è almeno un attachment per Account
				for (Attachment attch :listAttach) {
					mapIdAccountIdAttach.put(attch.ParentId, attch.Id);
				}
				*/

				//01/08/2022:ABorsani: added for for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
				Map<Id, Account> mapAccApprovTipoCli = new Map<Id, Account>();
				//
				
				for (Account acc :lWEAccount) {

					// Quando un cliente viene sottoposto a un nuovo processo è opportuno
					// inizializzare i valori dei campi
					// Appartenenza Lista KYC, Embargo Indirizzo di Spedizione, Corruption Check
					if (mapOld.get(acc.Id).RecordTypeId != recTypeWeaId) {
					 
						//29/07/2022:ABorsani:commented for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
						//// Roberto 04-02-2021 il reset non deve essere fatto per il campo feedback
						//// Perchè il feedback viene chiesto solo la prima volta.
						////acc.FeedbackUfficioLegale__c	=	null;
						//acc.FeedbackUfficioLegale__c = String.isBlank(acc.FeedbackUfficioLegale__c)?null:acc.FeedbackUfficioLegale__c;
						//
						//acc.Z_KYC_Appartenenza__c	 = null;
						//
						
						acc.KYC_CorruptionCheck__c = String.isBlank(acc.KYC_CorruptionCheck__c)?null:acc.KYC_CorruptionCheck__c;
	
						if (String.isBlank(acc.Z_KYC_Embargo__c)){
							acc.Z_KYC_Embargo__c = embargoVuoto;
						}
	
						// Roberto 19/2/2021
						if (acc.KYC_CorruptionCheck__c == corruptChecked){
							acc.Z_KYC_Embargo__c = embargoVuoto;
						}
	
						//system.debug('######@ acc.KYC_FatturatoPotenziale__c: ' + acc.KYC_FatturatoPotenziale__c);
						if (acc.KYC_CorruptionCheck__c != corruptChecked) {
							if (acc.KYC_FatturatoPotenziale__c >= fatturatoLimite) {
								acc.Z_KYC_Embargo__c		= embargoVuoto;
								acc.KYC_CorruptionCheck__c	= corruptToCheck;
							} else {
								acc.Z_KYC_Embargo__c		= embargoVuoto;
								acc.KYC_CorruptionCheck__c	= corruptNotReq;
							}
						}
	
						/* ATTENDERE VERIFICA DI ROBERTO DELL'ACQUA (2019-04-10)
						if (acc.Z_Descrizione_Nazione__c != null) {
							Z_Nazione__c zNazione = [SELECT		Id, name, Z_EmbargoTotale__c, Z_EmbargoParziale__c
														FROM	Z_Nazione__c
														WHERE	id = :acc.Z_Descrizione_Nazione__c
														LIMIT	1];
	
							if (zNazione != null) {
								if (zNazione.Z_EmbargoTotale__c) {
									acc.Z_KYC_Embargo__c		= 'Totale';
									acc.KYC_CorruptionCheck__c	= 'Non necessario';
								} else if (zNazione.Z_EmbargoParziale__c) {
									acc.Z_KYC_Embargo__c		= 'Parziale';
									acc.KYC_CorruptionCheck__c	= corruptToCheck;
								}
							}
	
						} */
					} //Roberto 04 -02- 2021
	
					String sErrorMessage = '';
	
					if (acc.FaseWEA__c == faseWEACheckCLE) {
						
						//01/08/2022:ABorsani:added for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
						//mapAccApprovTipoCli.put(acc.Id, acc);
						//
						
						//29/07/2022:ABorsani:commented for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
						//if (String.isBlank(acc.Z_KYC_Appartenenza__c)){
						//
						//	sErrorMessage += (String.isBlank(sErrorMessage)? '':' --- ')+
						//					'Il campo "Appartenenza Lista KYC" non è popolato';
						//}
						//
	
						if (String.isBlank(acc.Z_KYC_Embargo__c)) {
							sErrorMessage += (String.isBlank(sErrorMessage)? '':' --- ')+
											'Il campo "Embargo Indirizzo di Spedizione" non è popolato';
						}
						
						//29/07/2022:ABorsani:replaced for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
						//if (acc.Z_KYC_Embargo__c == embargoTotale || acc.Z_KYC_Appartenenza__c == appartenenzaSi) {
						//	sErrorMessage += (String.isBlank(sErrorMessage)? '':' --- ')+
						//					'Approvazione non possibile se l\'Embargo è totale o c\'è l\'Appartenenza alla lista KYC';
						//}
						if (acc.Z_KYC_Embargo__c == embargoTotale) {
							sErrorMessage += (String.isBlank(sErrorMessage)? '':' --- ')+
											'Approvazione non possibile se l\'embargo è totale';
						}
						//
	
						if (acc.Z_KYC_Embargo__c == embargoParziale) {
							/*
							if (String.isEmpty(acc.Description)) {
								sErrorMessage += (String.isBlank(sErrorMessage)? '':' --- ')+
												'Le Note non sono compilate';
							}
							*/
							
							//20/09/2022:ABorsani:commented for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
							//if (String.isBlank(acc.KYC_CorruptionCheck__c)) {
							//	sErrorMessage += (String.isBlank(sErrorMessage)? '':' --- ')+
							//					'Il campo "Corruption Check" non è popolato';
							//}
							//
							
							//02/08/2022:ABorsani:added for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
							system.debug(debugPrefix+'acc '+acc+'mapOld.get(acc.Id) '+mapOld.get(acc.Id));
							
							sErrorMessage += checkIsRequiredKYBP(acc, sErrorMessage, true);
							//
						}
						
						//02/08/2022:ABorsani:added for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
						if (acc.Z_KYC_Embargo__c == embargoNo || acc.Z_KYC_Embargo__c == embargoVuoto) {
							
							sErrorMessage += checkIsRequiredKYBP(acc, sErrorMessage, false);
						}
						//
						
						//if (acc.Z_KYC_Embargo__c == 'Parziale' && acc.Z_KYC_Appartenenza__c == 'No') {
						
						//29/07/2022:ABorsani:commented for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
						//if (acc.Z_KYC_Appartenenza__c != appartenenzaSi) {
						//
							/*
							if (acc.KYC_CorruptionCheck__c == null || acc.KYC_CorruptionCheck__c == '') {
								sErrorMessage = sErrorMessage == '' ? '' : (sErrorMessage += ' --- ');
								sErrorMessage += 'Il campo "Corruption Check" non è popolato';
							}
							*/
						 
							// Roberto 19/02/2021 if (acc.KYC_CorruptionCheck__c == corruptToCheck) {
							//29/07/2022:ABorsani:commented for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
							//if (acc.KYC_CorruptionCheck__c == corruptToCheck ||
							//	  acc.KYC_CorruptionCheck__c == corruptChecked) {
							//
							//	if (acc.isMailUfficioLegaleSent__c == false) {
							//		sErrorMessage = sErrorMessage == '' ? '' : (sErrorMessage += ' --- ');
							//		sErrorMessage += 'Corruption Check necessario. Prima di approvare si prega di inviare la mail all\'Ufficio legale';
							//	}
							//
							//	if (String.isBlank(acc.FeedbackUfficioLegale__c)) {
							//		sErrorMessage = sErrorMessage == '' ? '' : (sErrorMessage += ' --- ');
							//		sErrorMessage += 'Il campo "Feedback Ufficio Legale" non è popolato';
							//	}
							//
							//	if (acc.NumDocFeedbackUfficioLegale__c == 0) {
							//		sErrorMessage = sErrorMessage == '' ? '' : (sErrorMessage += ' --- ');
							//		sErrorMessage += 'Nella sezione "Documenti WEA" non è presente il documento dell\'Ufficio Legale';
							//	}
							//
							//	if (acc.FeedbackUfficioLegale__c == feedbackLegalKO && acc.NumDocFeedbackUfficioLegale__c > 0) {
							//		sErrorMessage = sErrorMessage == '' ? '' : (sErrorMessage += ' --- ');
							//		sErrorMessage += 'Approvazione non possibile se il Feedback dell\'Ufficio Legale è negativo';
							//	}
							//
							//}
						//}
						//
						
						/*
						if (mapIdAccountIdAttach.get(acc.Id) == null) {
							sErrorMessage = sErrorMessage == '' ? '' : (sErrorMessage += ' --- ');
							sErrorMessage += 'Non sono presenti allegati';
						}
						*/
					
						if(String.isBlank(acc.EmailPecSdi__c) && String.isBlank(acc.CodiceSDI__c) ) {
							sErrorMessage = sErrorMessage == '' ? '' : (sErrorMessage += ' --- ');
							sErrorMessage += 'Valorizzare la PEC SDI o il Codice SDI';
						}
						
						/*
						if (acc.CodiceSDI__c == null || acc.CodiceSDI__c == '') {
							sErrorMessage = sErrorMessage == '' ? '' : (sErrorMessage += ' --- ');
							sErrorMessage += 'Codice SDI mancante';
						}
						*/
						//system.debug('####@@@ acc.Z_AreaAmm__c: ' + acc.Z_AreaAmm__c);
						
						if (String.isBlank(acc.Z_AreaAmm__c)) {
							sErrorMessage = sErrorMessage == '' ? '' : (sErrorMessage += ' --- ');
							sErrorMessage += 'Valorizzare l\'Area Amministrativa';
						} else {
							List<MappingAreaEmailReferente__mdt> listaMAER = [SELECT	id, DescrizioneArea__c, Area__c, EmailReferente__c, Referente__c
																				FROM	MappingAreaEmailReferente__mdt
																				WHERE	Area__c = :acc.Z_AreaAmm__c];
						
							//system.debug('####@@@ listaMAER: ' + listaMAER);
							if (!listaMAER.isEmpty()) {
								acc.EmailPersonaUfficioLegale__c = listaMAER.get(0).EmailReferente__c;
							}
						}
						
						if (!String.isEmpty(sErrorMessage)) {
							acc.addError('ATTENZIONE: ' + sErrorMessage);
						}
						
					} else if (acc.FaseWEA__c == faseWeaRifiutoCLE) {
						
						//Roberto 18/02/2021 per gestione corruption check già gestito
						//02/08/2022:ABorsani:commented for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
						////if (acc.KYC_CorruptionCheck__c == corruptToCheck) {
						//if (acc.KYC_CorruptionCheck__c == corruptToCheck ||
						//	acc.KYC_CorruptionCheck__c == corruptChecked) {
						//
						//
						//	if (String.isBlank(acc.FeedbackUfficioLegale__c)) {
						//		sErrorMessage = sErrorMessage == '' ? '' : (sErrorMessage += ' --- ');
						//		sErrorMessage += 'Impossibile rifiutare se il campo "Feedback Ufficio Legale" non è popolato';
						//	}
						//
						//	if (acc.NumDocFeedbackUfficioLegale__c == 0) {
						//		sErrorMessage = sErrorMessage == '' ? '' : (sErrorMessage += ' --- ');
						//		sErrorMessage += 'Impossibile rifiutare se nella sezione "Documenti WEA" non è presente il documento dell\'Ufficio Legale';
						//	}
						//}
						//
						//	if (!String.isEmpty(sErrorMessage)) {
						//		acc.addError('ATTENZIONE: ' + sErrorMessage);
						//	}
						//
					}
				} //for (Account acc :lWEAccount)
				
				//01/08/2022:ABorsani:added for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
				//if(!mapAccApprovTipoCli.isEmpty()){
				//	detectApproverTipoCliente(mapAccApprovTipoCli);
				//}
				//
				
			} //if (!lWEAccount.isEmpty())
			
		}
	}
	
	//BICSWT-998
	public static void setDefaultSediInvio(list<Account> listAccount){
		for(Account acc : listAccount){
			if(acc.Z_MacroCat__c == Cost.MACROCAT_GG){
				
				if(acc.Sede_extrasconto__c == null){
					acc.sede_invio_extrasconto__c = true;
				}
				
				if(acc.Sede_NC__c == null){
					acc.sede_invio_NC__c = true;
				}
				
				if(acc.Z_Sede_MO__c == null){
					acc.Z_Flag_SedeOmaggio__c = true;
				}
			}
		}
	}
	//
	
	/*
    @future
    public static void setFaseWeaToSendEmailToLegalOffice(String acctId) {
    	system.debug('##### Start future');
    	Account acnt = [SELECT Id, FaseWEA__c from Account WHERE Id = :acctId limit 1];
        acnt.FaseWEA__c = 'UfficioLegale';
        update acnt;
        system.debug('##### End future');
    }
	*/

	//29/04/2021:ABorsani:added for Know Your Business Partner
	public static void InactivateContacts(List<Account> listNew, Map<Id, Account> oldMap){
		
		if(TriggerUtilities.isBypassTrigger) {

			List<Account> listAcc = new List<Account>();

			for (Account acc : listNew) {

				if (acc.Z_Stato_Cliente__c == Cost.cliNonAttivo &&
						acc.Z_Stato_Cliente__c != oldMap.get(acc.Id).Z_Stato_Cliente__c) {

					listAcc.add(acc);
				}
			}

			if (!listAcc.isEmpty()) {
				
				List<Contact> listCon =	[	SELECT	Id, RecordTypeId, Z_Stato_Nominativo__c, OwnerId, Owner.Name
											FROM	Contact
											WHERE	AccountId in :listAcc];
				
				String nomRecType = [	SELECT	Id
										FROM	RecordType
										WHERE	Name = :Cost.anagNominativoNonAttivo
										LIMIT	1].Id;
				
				for (Contact con : listCon) {

					con.RecordTypeId				= nomRecType;
					con.Z_Stato_Nominativo__c		= Cost.cliNonAttivo;
					con.Z_Titolare_Non_Attivo__c	= con.Owner.Name;
				}

				update listCon;
			}
		}
	}
	//
	
	//09//11/2021:RChinnici: added for BICSWT-1234
	public static void checkRiferimentoCodifica(List<Account> listNew){

		String debugPrefix = '### '+CLASS_NAME+'.checkRiferimentoCodifica ';
		
		Set<Id> setRifCod = new Set<Id>();

		for(Account act : listNew){
			if(act.Z_Riferimento_Codifica__c != null) {
				setRifCod.add(act.Z_Riferimento_Codifica__c);
			}
		}

		System.debug(debugPrefix+'setRifCod : '+setRifCod);

		Map<Id, Account> mapActRC = new Map<Id, Account>(!setRifCod.isEmpty()?
															[SELECT	Z_Consorzio__c, Z_Gruppo__c,
																	Z_Flag_Gruppo__c, Z_Flag_Consorzio__c
															FROM	Account
															WHERE	Id IN :setRifCod]:
															new List<Account>()
														);

		System.debug(debugPrefix+'mapActRC : '+mapActRC);

		for (Account act : listNew){
			
			if(act.Z_Riferimento_Codifica__c != null &&
					mapActRC.get(act.Z_Riferimento_Codifica__c).Z_Flag_Gruppo__c){
				act.Z_Gruppo__c = mapActRC.get(act.Z_Riferimento_Codifica__c).Id;//mapActRC.get(act.Z_Riferimento_Codifica__c).Z_Gruppo__c;
				//act.Z_Flag_Gruppo__c = true;
				System.debug(debugPrefix+'act.Z_Gruppo__c : '+act.Z_Gruppo__c);
			}else if(act.Z_Riferimento_Codifica__c != null &&
						mapActRC.get(act.Z_Riferimento_Codifica__c).Z_Gruppo__c != null){
				act.Z_Gruppo__c =mapActRC.get(act.Z_Riferimento_Codifica__c).Z_Gruppo__c;
			}
			
			if(act.Z_Riferimento_Codifica__c != null &&
					mapActRC.get(act.Z_Riferimento_Codifica__c).Z_Flag_Consorzio__c){
				act.Z_Consorzio__c = mapActRC.get(act.Z_Riferimento_Codifica__c).Id;//mapActRC.get(act.Z_Riferimento_Codifica__c).Z_Consorzio__c;
				//act.Z_Flag_Consorzio__c = true;
				System.debug(debugPrefix+'act.Z_Consorzio__c : '+act.Z_Consorzio__c);
			}else if(act.Z_Riferimento_Codifica__c != null &&
						mapActRC.get(act.Z_Riferimento_Codifica__c).Z_Consorzio__c != null){
				act.Z_Consorzio__c =mapActRC.get(act.Z_Riferimento_Codifica__c).Z_Consorzio__c;
			}
		//aggiunti gli else if
		}
	}
	//

	//09/11/2021:RChinnici: added for BICSWT-1234
	public static void checkWeaAct(List<Account> listNew, Map<Id, Account> oldMap){

		List<String> listSediPrinc	= new List<String>();
		List<Account> actToUpdate	= new List<Account>();
		String codSedePrinc = '';
		
		String debugPrefix = '### '+CLASS_NAME+'.checkWeaAct ';

		Map<String, RecordTypeInfo> mapRTInfo = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName();
		
		String angWea	= mapRTInfo.get('Anagrafica_WEA').getRecordTypeId();
		String angBase	= mapRTInfo.get('Creazione_Anagrafica_Base').getRecordTypeId();

		for(Account act : listNew){
			//Se cambia il record type da base a wea e non è sede principale
			if(	act.RecordTypeId == angWea &&
				oldMap.get(act.Id).RecordTypeId == angBase &&
				!act.Z_Sede_Principale__c &&
				!String.isBlank(act.Z_IDCliente__c)
			){
				
				codSedePrinc = act.Z_IDCliente__c.substringBefore('-')+'%';
				System.debug(debugPrefix+'codSedePrinc : '+codSedePrinc);
				listSediPrinc.add(codSedePrinc);
				actToUpdate.add(act);
			}
		}

		//Recupero sedi principali
		List<Account> listAct = !listSediPrinc.isEmpty()?
									[SELECT	Id, Z_IDCliente__c, Z_Consorzio__c, Z_Gruppo__c,
											Z_Flag_Gruppo__c, Z_Flag_Consorzio__c
									FROM	Account
									WHERE	Z_IDCliente__c LIKE :listSediPrinc AND
											Z_Sede_Principale__c = TRUE]:
									new List<Account>();

		Map<String, Account> mapAct = new Map<String, Account>();

		for (Account act : listAct){
			mapAct.put(act.Z_IDCliente__c.substringBefore('-'), act);
		}

		System.debug(debugPrefix+'mapAct : '+mapAct);

		for(Account act : actToUpdate){

			//Recupero codice cliente dell'act NON sede principale(numeri prima del trattino)
			codSedePrinc = act.Z_IDCliente__c.substringBefore('-');
			
			//Recupero Account sede principale da ralativa mappa
			Account actTmp = mapAct.get(codSedePrinc);

			System.debug(debugPrefix+'dentro for - sede principale (actTmp) : '+actTmp);
			System.debug(debugPrefix+'account NON sede princ (act) : '+act);

			if(act.Z_Gruppo__c == null
					&& actTmp.Z_Gruppo__c != null){
				act.Z_Gruppo__c = actTmp.Z_Gruppo__c;
				System.debug(debugPrefix+' if -act.Z_Gruppo__c : '+act.Z_Gruppo__c);
			}else if(act.Z_Gruppo__c == null
					&& actTmp.Z_Flag_Gruppo__c == true){
				act.Z_Gruppo__c = actTmp.Id;
				System.debug(debugPrefix+'else - act.Z_Gruppo__c : '+act.Z_Gruppo__c);
			}

			if(act.Z_Consorzio__c == null
					&& actTmp.Z_Consorzio__c != null){
				act.Z_Consorzio__c = actTmp.Z_Consorzio__c;
				System.debug(debugPrefix+'if act.Z_Consorzio__c : '+act.Z_Consorzio__c);
			}else if(act.Z_Consorzio__c == null
					&& actTmp.Z_Flag_Consorzio__c == true){
				act.Z_Consorzio__c = actTmp.Id;
				System.debug(debugPrefix+'else act.Z_Consorzio__c : '+act.Z_Consorzio__c);
			}
		}
	}
	//
	
	//02/08/2022:ABorsani:added for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
	static String checkIsRequiredKYBP(Account acc, String sErrMsg, Boolean checkIsRequired) {
		
		if (acc.KYBP_isPending__c) {
			sErrMsg	+= (String.isBlank(sErrMsg) ? '' : ' --- ') +
					'Processo KYBP ancora in corso: attendere l\'esito positivo prima di approvare';
		}else{
			
			if (acc.KYBP_Necessario__c && acc.KYBP_Esito__c != Cost.KYBP_Esito_OK){
				sErrMsg += (String.isBlank(sErrMsg) ? '' : ' --- ') +
						'Per proseguire il cliente deve essere sottoposto a ' +
						'processo KYBP con esito positivo.';
			}else{
					if(checkIsRequired && !acc.KYBP_Necessario__c){
						sErrMsg += (String.isBlank(sErrMsg) ? '' : ' --- ') +
								'Per proseguire il cliente deve essere sottoposto a ' +
								'processo KYBP con esito positivo.';
					}
			}
		}
		
		return sErrMsg;
	}
	//
	
	public static void Account_AU_WEA_Update_Dest(List<Account> listNew, Map<Id, Account> oldMap){
		
		//Blocco il trigger qualora fosse già stato eseguito
		if(!VariabiliStatiche.runUpdateDestMerce){
			
			List<Account> newAccounts =Trigger.new;
			Map<Id,Account> map_newAccount = new Map<Id, Account>(listNew);
			Map<Id,Account> map_oldAccount = oldMap;
			Set<Id> setAccount = new Set<Id>();
			
			for(Account acc: newAccounts){
				
				//Verifico che il flag sia stato modificato e valga "FALSE" dopo la chiusura del
				//processo di approvazione
				if(acc.Z_WEA_Avviato__c==false && acc.Z_WEA_Avviato__c != map_oldAccount.get(acc.Id).Z_WEA_Avviato__c){
					//Memorizzo l'id dell'account
					setAccount.add(acc.Id);
				}
			}
			
			if(!setAccount.isEmpty()){
				
				// Roberto 08/01/2018 per impostare defaul ai campi KYC e Embargo
				// nel caso in cui il tipo variazione WEA è Nuova Destinazione DiY
				List<Account> weaAccount = new List<Account>();
				
				//system.debug('BOBH2O SETACCOUNT: ' + setAccount);
				for(id acc1: setAccount){
					
					system.debug('BOBH2O Z VARIAZIONE: ' + map_oldAccount.get(acc1).Z_Tipo_Variazione_in_WEA__c);
					if (map_oldAccount.get(acc1).Z_Tipo_Variazione_in_WEA__c == Cost.WEA_VariazWEA_NuovaDest){
						weaAccount.Add(new Account (id						= acc1,
													Z_KYC_Embargo__c		= embargoNo
													//29/07/2022:ABorsani:commented for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
													//,Z_KYC_Appartenenza__c	= 'No'
													//
											)
						) ;
					}
				}
				update weaAccount;
				
				//list<Account> lac = [select id,Z_KYC_Embargo__c,Z_KYC_Appartenenza__c from Account where id IN :setAccount ];
				//system.debug('BOBH2O lac: ' + lac);
				
				//Recupero tutte le destinazioni merce degli account coinvolti nei processi di approvazione
				// senza che le destinazioni merce siano state validate (Z_Stato_DestMerce__c=false)
				List<Z_Destinazioni_Merce__c> listDestMerce=[	SELECT	Z_Stato_DestMerce__c
																FROM	Z_Destinazioni_Merce__c
																WHERE	Account__c in :setAccount AND
																		Z_Stato_DestMerce__c=false];
				
				for(Z_Destinazioni_Merce__c curr : listDestMerce){
					//Considero la destinazione merce valida
					curr.Z_Stato_DestMerce__c = true;
				}
				
				if(!listDestMerce.isEmpty()){
					
					//Imposto la variabile affinché la logica del trigger sia eseguita UNA sola volta
					VariabiliStatiche.runUpdateDestMerce = true;
					//Aggiorno le destinazioni merce
					update listDestMerce;
				}
			} //if(!setAccount.isEmpty())
		} //if(!runUpdateDestMerce)
	}
	
	//23/09/2022:ABorsani:aggiunto per BICSWT-1354 WEA - NUOVA DUE DILIGENCE
	public static void checkDafIntroApproval(List<Account> listNew, Map<Id, Account> oldMap){
	
		Set<Id> setAccId = new Set<Id>();
		
		for(Account acc: listNew){
			if(acc.FaseWEA__c==Cost.faseWEA_DafIntroApprov && acc.FaseWEA__c!= oldMap.get(acc.Id).FaseWEA__c){
				
				setAccId.add(acc.Id);
			}
		}
		
		if(!setAccId.isEmpty()){
		
			Map<Id, List<Z_Macrofamiglia_Fatturata__c>> mapAccListMF = new Map<Id, List<Z_Macrofamiglia_Fatturata__c>>();
			
			//Aggiornamento Macrofamiglie per attivare flusso
			List<Z_Macrofamiglia_Fatturata__c> listMF = [SELECT Id, Z_Account__c, Z_Macrofamiglia__c, CondizPagamOrig__c,
																Z_Condizioni_Pagamento__c
														FROM	Z_Macrofamiglia_Fatturata__c
														WHERE	Z_Account__c in :setAccId AND
																Z_Stato_MacroFam__c= FALSE];
			
			for(Z_Macrofamiglia_Fatturata__c mf: listMF){
				Util_Maps.groupObjectByKey(mapAccListMF, mf, mf.Z_Account__c);
			}
			
			String	sText = '', condizNew, condizOld;
			
			List<Account> listAcc2Upd = new List<Account>();
			
			for(Id accId: mapAccListMF.keySet()){
				
				sText = '';
				
				for(Z_Macrofamiglia_Fatturata__c mf: mapAccListMF.get(accId)){
					if(mf.Z_Condizioni_Pagamento__c!=mf.CondizPagamOrig__c && mf.CondizPagamOrig__c!=null){
						
						sText += (String.isNotBlank(sText)? '\n':'') + mf.Z_Macrofamiglia__c+
								' da '+formatCondizPagam(mf.CondizPagamOrig__c)+
								' a '+formatCondizPagam(mf.Z_Condizioni_Pagamento__c)+';';
					}
				}
				
				if(String.isNotBlank(sText)){
					listAcc2Upd.add(new Account(Id					= accId,
												CondizPagamMsg__c	= sText)
								);
				}
			}
			
			update listAcc2Upd;
			//
		}
	}
	
	static String formatCondizPagam(String sValue){
		
		return (String.isNotBlank(sValue)? '"'+sValue+'"': '[]');
	}
	
	//05/10/2022:ABorsani:aggiunto per BICSWT-1354 WEA - NUOVA DUE DILIGENCE
	public static void checkWeaAccChangeName(List<Account> listNew, Map<Id, Account> oldMap){
		
		Set<Id> setAccId = new Set<Id>();
		
		for(Account acc: listNew){
			if(acc.FaseWEA__c!= oldMap.get(acc.Id).FaseWEA__c &&
				(	acc.FaseWEA__c==faseWEACheckCLE ||
					acc.FaseWEA__c==Cost.faseWEA_FinalApprov
				)
			){
				
				setAccId.add(acc.Id);
			}
		}
		
		if(!setAccId.isEmpty()){
			
			List<Account> listAcc2Upd = new List<Account>();
			
			for(Id accId: setAccId){
				listAcc2Upd.add(new Account(Id					= accId,
											Is2CheckWEAStep__c	= true)
				);
			}
			
			update listAcc2Upd;
		}
	}
	//

	//15/12/2022::SLantini::BICSWT-1384 CLIENTE - Alla creazione da parte di FTC la titolarità deve andare al RVM del territorio
	/*
	public static void riassegnazioneAccountFTC2RVM(List<Account> listNew, Map<Id, Account> oldMap){
		
		riassegnazioneAccountFTC2RVM__c mc = riassegnazioneAccountFTC2RVM__c.getOrgDefaults();
		//
		//23/01/2023:ABorsani:added if statement to avoid impact in test methods
		if(mc!=null && String.isNotBlank(mc.Users__c) && String.isNotBlank(mc.accountMacroCat__c)){
		//
			
			List<string> WHERECOND = mc.Users__c.split(';');
			System.debug('WHERECOND ' + WHERECOND);
			
			List<String> accMacroCat = mc.accountMacroCat__c.split(';');
			
			User IT, NoIT;
			
			for(User us: [	SELECT	id, division
							FROM	User
							WHERE	username in :WHERECOND]){
				if(us.Division=='IT'){
					IT = us;
				}else{
					NOIT = us;
				}
			}
			
			for (Account acc : listNew) {
				if (accMacroCat.contains(acc.Z_MacroCat__c)) {
					if (acc.Z_MacroCat__c == 'IT') {
						
						//Monteduro
						if(IT!=null) {
							acc.ownerid = IT.id;
						}
						
					} else {
						
						//Marelli Federico
						if(noIT!=null) {
							acc.ownerid = NoIT.id;
						}
						
					}
				}
			}
		}
	}
	*/
	//
}