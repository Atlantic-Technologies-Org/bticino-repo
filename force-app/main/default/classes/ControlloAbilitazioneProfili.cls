/*
	Autore:			Rosa Pepe / MRigamonti
	Data creazione:	24/10/2012 - 01/04/2019 Modifica
	Descrizione:	Questa classe gestisce l'erogazione del MO per le trattative One Shot
	Modifiche:		Controlla in modo preliminare se l'utente è abilitato all'erogazione
*/
global class ControlloAbilitazioneProfili
{
	public static String operazErog		= 'Erogazione';
	public static String operazCrea		= 'Creazione';
	public static String errMsgNoErog	= 'Errore: Non sei abilitato a Erogare trattative!';
	public static String errMsgNoTratt	= 'Errore: Trattativa non valida!';
	public static String errMsgNoUser	= 'Errore: Id utente non trovato!';

	//Mappa modalità di recupero
	public static Map<String, String> mdrMap
	{
		get{
			if(mdrMap==null){
				mdrMap = new Map<String, String>();
				//Estrazione modalità di recupero
				for(Z_MDN__c curr: [SELECT Z_Codice__c, Name FROM Z_MDN__c WHERE RecordTypeId=:Cost.RECORD_TYPE_MDR])
					mdrMap.put(curr.Name, curr.Z_Codice__c);
			}
			return mdrMap;
		}

		set;
	}

	webservice static String checkProfile(Id idTrattativa)
	{
		String retVal = '';
		List<Trattativa__c> lstTrattative = [SELECT Id, Name, OwnerId,Tipo_Trattativa__c,Modalita_recupero__c, Canale__c,Erogazione_Terminata__c FROM Trattativa__c WHERE Id=:idTrattativa LIMIT 1];

		Id idUtente = UserInfo.getUserId();
		User utente = checkUser(IdUtente);

		if(lstTrattative.size() != 1){
			retVal = errMsgNoTratt;
		}
		else if(utente == null){
			retVal = errMsgNoUser;
		}
		else{     
			Trattativa__c trat = lstTrattative[0];
			String regionUtente = checkRegion(utente);		
			if(detectProfilesToCheck(utente)){
				List<String> listTipoTratt	= new List<String>();
				List<String> listMdrTratt	= new List<String>();
				
				Map<Id,Trattativa__c> mapTratt = new Map<Id,Trattativa__c>{trat.Id => trat};
				
				//Estrazione tipo e modalità reucpero trattative per estrarre successivamente solo le abilitazioni specifiche
				getListTipoTratt(mapTratt.values(), listTipoTratt, listMdrTratt);
				
				//Estrazione abilitazione profili
				Map<String, Z_Abilitazione_Profili_MDN__c> mapAPMdn = extractEnabledProfiles(utente, regionUtente, listTipoTratt, listMdrTratt);
				//Estrazione abilitazione trattative
				Map<String, Z_Abilitazioni_MDN__c> mapAbilMdn = extractEnabledMdn(utente, regionUtente, listTipoTratt, listMdrTratt);
				//Controllo trattative
				Map<Id,String> mapErrors = checkTrattative(new List<Trattativa__c>{trat}, mapAPMdn, mapAbilMdn);
				
				if(!mapErrors.isEmpty()){
					for(Id tratId: mapErrors.keySet())
						retVal = mapErrors.get(tratId);
				}
			}
						
		}
					
		return retVal;
	}
	
	public static User checkUser(String userId){
		User utente = null;
		List<User> lstUtente = [SELECT Z_Area__c, ProfileId, Profile.Name, Name FROM User WHERE Id =:userId];
		if(lstUtente.size() == 1)
			utente = lstUtente[0];
		return utente;
	}

	public static String checkRegion(User utente){
		return utente.Z_Area__c;
	}

	public static boolean detectProfilesToCheck(User utente){
	  return (utente.Profile.Name!='Amministratore del sistema' && utente.Profile.Name!='Z_DCI' && utente.Profile.Name!='System Administrator');
	}

	//Estrazione abilitazioni profili sulle MDN
	public static Map<String, Z_Abilitazione_Profili_MDN__c> extractEnabledProfiles(User utente,String regionUtente, List<String> listTipoTratt, List<String> listMdrTratt){
		Map<String, Z_Abilitazione_Profili_MDN__c> mapApMdn = new Map<String, Z_Abilitazione_Profili_MDN__c>();

		for(Z_Abilitazione_Profili_MDN__c apMdn : [SELECT Z_Operazione__c, Z_Nome_profilo__c, Z_MDN__c, Z_Id_profilo__c,
							Abilitazioni_MDN__r.Z_Attiva__c, Abilitazioni_MDN__r.Z_ModalitaRecupero__c,
							//19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
							Abilitazioni_MDN__r.Z_Region__c, Abilitazioni_MDN__r.Z_MDN__c, Abilitazioni_MDN__c
						FROM Z_Abilitazione_Profili_MDN__c
						WHERE Z_Nome_profilo__c=:utente.Profile.Name AND Abilitazioni_MDN__r.Z_MDN__c in :listTipoTratt AND
							Z_Operazione__c= :operazErog AND Abilitazioni_MDN__r.Z_Region__c=:regionUtente AND
							Abilitazioni_MDN__r.Z_Attiva__c=true AND Abilitazioni_MDN__r.Z_ModalitaRecupero__c in :listMdrTratt])
		{
			mapApMdn.put(generateKey(apMdn),apMdn);
		}
		return mapApMdn;
	}

	//Estrazione abilitazioni MDN
	public static Map<String, Z_Abilitazioni_MDN__c> extractEnabledMdn(User utente, String regionUtente, List<String> listTipoTratt, List<String> listMdrTratt){
		Map<String, Z_Abilitazioni_MDN__c> mapAbMdn = new Map<String, Z_Abilitazioni_MDN__c>();

		//18/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
		for(Z_Abilitazioni_MDN__c abMdn : [SELECT Z_Region__c, Z_PermettiAnnoSuccessivo__c, Z_ModalitaRecupero__c,
							Z_MesiBloccoPeriodo__c, Z_MDN__c, Z_BloccoErogazioniA__c,Z_BloccoErogazioniDa__c,
							Z_BloccoCreazioneDa__c, Z_BloccoCreazioneA__c,Z_Attiva__c, Name, Id,
							(SELECT Id, Name, Z_Id_profilo__c, Z_MDN__c, Z_Nome_profilo__c, Z_Operazione__c, Abilitazioni_MDN__c
							FROM Abilitazioni_Profili_MDN__r
							WHERE Z_Nome_profilo__c=:utente.Profile.Name AND Z_Operazione__c= :operazErog)
						FROM Z_Abilitazioni_MDN__c
						WHERE Z_Region__c= :regionUtente AND Z_MDN__c in :listTipoTratt AND
							Z_Attiva__c = true AND Z_ModalitaRecupero__c in :listMdrTratt])
		{
			mapAbMdn.put(generateKey(abMdn),abMdn);
		}

		return mapAbMdn;
	}

	public static Map<Id,String> checkTrattative(List<Trattativa__c> listOpp,Map<String, Z_Abilitazione_Profili_MDN__c> mapAPMdn, Map<String, Z_Abilitazioni_MDN__c> mapAbilMdn){
		Map<Id,String> mapErrors = new Map<Id,String>();
		String key;
		Z_Abilitazioni_MDN__c abilMdn;
		Date dtToday = date.today();
		//Scorrimento trattative
		for(Trattativa__c opp: listOpp){
			key = generateKey(opp);
			if(mapAPMdn.containsKey(key)){
				//Se esiste un'abilitazione allora si verifica la presenza di blocchi
				if(mapAbilMdn.containsKey(key)){
					abilMdn = mapAbilMdn.get(key);
					if((abilMdn.Z_BloccoErogazioniA__c!=null || abilMdn.Z_BloccoErogazioniDa__c!=null) && (abilMdn.Z_BloccoErogazioniDa__c<=dtToday && abilMdn.Z_BloccoErogazioniA__c>=dtToday)){
						mapErrors.put(opp.Id, createMsgBlocco(abilMdn, opp));
					}
				}
			}
			else{
				mapErrors.put(opp.Id, errMsgNoErog);
			}
		}
		return mapErrors;
	}

	public static String generateKey(Z_Abilitazioni_MDN__c abmdn){
		return abMdn.Z_MDN__c+'_'+ abMdn.Z_ModalitaRecupero__c;
	}

	public static String generateKey(Z_Abilitazione_Profili_MDN__c apmdn){
		return apMdn.Abilitazioni_MDN__r.Z_MDN__c+'_'+apMdn.Abilitazioni_MDN__r.Z_ModalitaRecupero__c;
	}

	public static String generateKey(Trattativa__c opp){
		return opp.Tipo_Trattativa__c+'_'+ opp.Modalita_Recupero__c;
	}

	public static void getListTipoTratt(List<Trattativa__c> listOpp, List<String> listTipoTratt, List<String> listMdrTratt){
		Set<String> setTipo = new Set<String>();
		Set<String> setMdr = new Set<String>();
		String value;

		for(Trattativa__c opp: listOpp){
			value = opp.Tipo_Trattativa__c;
			if(String.isNotBlank(value)){
				setTipo.add(value.toLowerCase());
			}
			value = opp.Modalita_recupero__c;
			if(String.isNotBlank(value)){
				setMdr.add(value);
			}
		}
		listTipoTratt.addAll(setTipo);
		listMdrTratt.addAll(setMdr);
	}

	public static String createMsgBlocco(Z_Abilitazioni_MDN__c abilMdn, Trattativa__c opp){
		return 'Errore: Fino al '+abilMdn.Z_BloccoErogazioniA__c.format()+' non è possibile erogare trattative di tipo '+abilMdn.Z_MDN__c+' con modalità di recupero '+opp.Modalita_recupero__c;
	}

	//MRigamonti fare switch su oggetto Trattativa__c
	//11/12/2017:ABorsani:aggiunto per CRM-606: Inserire nel blocco trattative sulla configurazione le trattative di tipo oneshot nota credito
	public static void checkErogazione(Map<Id,Trattativa__c> mapTratt){
		
		if(!mapTratt.isEmpty()){
			String userId = userInfo.getUserId();
			User utente = checkUser(userId);
			String regionUtente = checkRegion(utente);
			
			//Si controllano le abilitazioni per i profili NON amministrativi sulle trattative
			if(detectProfilesToCheck(utente)){
				List<String> listTipoTratt 	= new List<String>();
				List<String> listMdrTratt	= new List<String>();
				//Estrazione tipo e modalità reucpero trattative per estrarre successivamente solo le abilitazioni specifiche
				getListTipoTratt(mapTratt.values(), listTipoTratt, listMdrTratt);
				//Estrazione abilitazione profili
				Map<String, Z_Abilitazione_Profili_MDN__c> mapAPMdn = extractEnabledProfiles(utente, regionUtente, listTipoTratt, listMdrTratt);
				//Estrazione abilitazione trattative
				Map<String, Z_Abilitazioni_MDN__c> mapAbilMdn = extractEnabledMdn(utente, regionUtente, listTipoTratt, listMdrTratt);
				//Controllo trattative
				Map<Id,String> mapErrors = checkTrattative(mapTratt.values(), mapAPMdn, mapAbilMdn);
				if(!mapErrors.isEmpty()){
					for(Id oppId: mapErrors.keySet()){
						mapTratt.get(oppId).addError(mapErrors.get(oppId));
					}
				}
			} //if(detectProfilesToCheck(utente))	
		} //if(!mapTratt.isEmpty())
		
	}
	public static void checkErogazione(Map<Id,Opportunity> mapTratt){
	}
}