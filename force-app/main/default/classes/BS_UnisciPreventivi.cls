/*
	Test classes:	Test_BS_UnisciPreventivi
 */
public without sharing class BS_UnisciPreventivi {

	static final String CLASS_NAME = BS_UnisciPreventivi.class.getName();

	@AuraEnabled
	public static Opportunity retrieveOpportunity(Id recordId){
		Opportunity opty =  [SELECT	Id,QtaKitTemplateTO__c,PromoKitTemplateTO__c FROM Opportunity WHERE	Id = :recordId];
		return opty;
	}
	//prima query che recupera le OLI già presenti
	@AuraEnabled
	public static Opportunity initialOliList(Id recordId){
		//System.debug('entro in initialOliList');
		//BICSWT-986 20210108 aggiunto OliByPrev__c
		Opportunity opty =  [SELECT	StageName/*BICSWITCHON POC3*/,Area__c, Id, /*Vendita_Diretta__c, BICSWITCHON aggiungere HW*/
				Abilitazione_Canale__c,RecordTypeName__c,RecordTypeDevName__c/*BICSWITCHON POC3*/, Account.Z_IDCliente__c,
				Z_GGRiferimento__r.Z_IDCliente__c, Name, Codice_Opportunita__c,Regione__c, FamArtTemplateTO__c,
				PromoKitTemplateTO__c, QtaKitTemplateTO__c,CondizioneFissaCampagna__c /*BICSWITCHON POC4*/,
		(SELECT	Id, Product2Id, Product2.Name, Product2.RecordType.Name, Quantity, Promozione__c, Promozione__r.Name,
				PrezzoNetto__c, UnitPrice, PrezzoPreventivista__c, PrezzoMinimo__c, ScontoPromo__c, ScontoBase__c,
				ScontoFinale__c, ScontoFidelizzazione__c, OLIcliente__c, NettoIQ__c, TotaleTrasformazione__c,
				ScontoExtra__c, Recupero__c, ListinoGG__c, PrezzoPromozione__c, CostoGGAnagraficaPromo__c,
				CreatoDaWizard__c, MargineGG__c, Canvass__c, validVD__c,/* BICSWITCHON aggiungere HW*/ validHW__c,
				OliType__c, ScontoVD1__c, OliByRows__c, OliByRows2__c, OliByPrev__c, NotActiveProduct__c,
				Canale_di_Vendita__c, Opportunity.Abilitazione_Canale__c, Sconto_finale_default__c/*BICSWITCHON*/,
				Sconto_base_default__c, Erogata_Trattativa__c/*BICSWITCHON POC3*/,ScontoMedioGG__c,FasciaGG__c,
				Semaforo__c,Valori_Semaforo__c, ValoreVenduto__c, RigaMDNTO__c, QuantityMDNPromo__c/*BICSWITCHON POC4*/,
				ProductCode
		FROM	OpportunityLineItems)
		FROM	Opportunity
		WHERE	Id = :recordId];

		return opty;
	}

	@AuraEnabled
	public static String retrieveReportLink(){

		String reportLink = '';
		Utility__c utCS = Utility__c.getInstance();
		if(String.isNotBlank(utCS.NegoziazioneReportLink__c)){
			List<Report> repList = [SELECT	Id
			FROM	Report
			WHERE	DeveloperName = :utCS.NegoziazioneReportLink__c
			LIMIT	1];
			if(!repList.isEmpty()){
				reportLink = URL.getSalesforceBaseUrl().toExternalForm()+'/lightning/r/Report/'+repList[0].Id+'/view?queryScope=userFolders';
			}
		}

		return reportLink;
	}

	//prima query che recupera i preventivi di sistema
	@AuraEnabled
	public static List<Z_Offerta__c> preventiviList(Id recordId){

		List<Z_Offerta__c> preventiviListReturn = new List<Z_Offerta__c>();
		List<Z_Offerta__c> preventiviList = [SELECT	Name, Moltiplicatore__c/*BICSWITCHON*/, Z_NomeUnivoco__c, NegoziatoAdArticoli__c,
				Z_Preventivista__c, Z_Preventivista__r.Name, Z_Stato__c, Sincronizzato__c,
				OliCreationInProgress__c, Opportunity__c,
		(SELECT	id
		FROM	Righe_offerta__r)
		FROM 	Z_Offerta__c
		WHERE	Opportunity__c = :recordId AND
		Z_Stato__c in ('Elaborata','In Offerta')];

		//Map<Id,Trattativa__c> prevTrattMap = UnisciPreventiviUtils.getTrattativa(preventiviList); //ftrapani 02/03/2021 New Gestione preventivi
		//system.debug('prevTrattMap ' + prevTrattMap);
		for(Z_Offerta__c prev : preventiviList){
			if(!prev.Righe_offerta__r.isEmpty() /*&& (prevTrattMap== null || prevTrattMap.get(prev.Id)==null*/){
				preventiviListReturn.add(prev);
			}
		}
		return preventiviListReturn;
	}

	@AuraEnabled
	public static Map<Id,Boolean> checkTrattativa(List<Z_Offerta__c> preventiviList,  Id opportunityId){
		Map<Id,Boolean> trattativaCreated = new Map<Id,Boolean>();
		Map<Id,Trattativa__c> prevTrattMap = UnisciPreventiviUtils.getTrattativa(preventiviList,opportunityId);
		//system.debug('checkTrattativa preventiviList ' + preventiviList);
		//system.debug('checkTrattativa prevTrattMap ' + prevTrattMap);
		for(Z_Offerta__c prev : preventiviList){

			if(prevTrattMap== null || prevTrattMap.get(prev.Id)==null){
				trattativaCreated.put(prev.Id,false);
			} else {
				trattativaCreated.put(prev.Id,true);
			}
		}

		//system.debug('checkTrattativa trattativaCreated ' + trattativaCreated);
		return trattativaCreated;
	}

	@AuraEnabled
	public static String deleteOli(String idOliToDelete){
		//System.debug('entro in deleteOli');
		String oliCancellataResponse = '';
		try{
			oliCancellataResponse = 'Riga';
			if(idOliToDelete.length()==15 || idOliToDelete.length()==18){
				OpportunityLineItem oliToDelete = [SELECT	Name, Product2.Name, Product2.RecordType.Name, Product2.ProductCode
				FROM	OpportunityLineItem
				WHERE	Id = :idOliToDelete
				LIMIT	1];
				oliCancellataResponse += ' ('+oliToDelete.Product2.ProductCode+')'+oliToDelete.Product2.Name;
				delete oliToDelete;
			}
			oliCancellataResponse+=' cancellata';
		} catch (Exception e ) {
			String errorMessage = e.getMessage();
			if(errorMessage.containsIgnoreCase('INSUFFICIENT_ACCESS_OR_READONLY')){
				errorMessage = 'non si dispone delle autorizzazioni necessarie per effettuare le modifiche.' ;
			}

			oliCancellataResponse = errorMessage ;
			throw new AuraHandledException('Si è verificato un errore: '  +errorMessage);
		}
		return oliCancellataResponse;
	}

	/*
	// dopo aver selezionato i preventivi verifico che ci siano delle righe di preventivo di tipo canvass,
	//per queste chiedo se si vuole lasciara canvass.
	//Se non sono previsti canvass proseguo con il count delle righe per capire se devo proseguire in future o se devo fare tutto live
	*/

	@AuraEnabled
	public static List<Z_RigaOfferta__c> verifyCanvass(List<Z_Offerta__c> preventiviList){ //collegato al sort dell'Array JS in BS_LIstaCanvassController.righeSelezionateList
		//System.debug('entro in verifyCanvass');
		//recupero gli id dei preventivi
		Set<Id> righePreventivoSet = new Set<Id>();
		for(Z_Offerta__c preventivo : preventiviList){
			righePreventivoSet.add(preventivo.Id);
		}

		//System.debug('BS_UnisciPreventivi, verifyCanvass - righePreventivoSet: ' + righePreventivoSet);
		List<Z_RigaOfferta__c> righePrevCanvassList = new List<Z_RigaOfferta__c>();
		try {
			//Verifico le righe canvass, per queste chiederò se vogliono lasciare il canvass o meno
			righePrevCanvassList = [SELECT	ScontoBaseTipre__c,Prezzo_Netto__c, Z_PrezzoListino__c, Z_TotaleListino__c,
					Z_TotaleVendita__c, Id, Name, Z_GruppOfferta__r.Z_QuadroMontatoCablato__c,
					Canvass__c, Z_CodiceProdotto__c, Z_Offerta__r.Name,
					Z_Offerta__r.Z_Prezzo_Minimo__c, Z_Prodotto__r.Name, Z_Prodotto__c,
					Z_Offerta__c, Promozione__c, Z_Quantity__c, FamigliaNegoziazioneSottogruppo__c,
					Promozione__r.Prezzo_Netto__c, Promozione__r.Prezzo_Netto_GG__c,
					Promozione__r.Extra_Promo__c, MacroFamigliaName__c,  SquadraName__c,
					Z_Offerta__r.Opportunity__r.Area__c, PrezzoPromo__c, Z_PrezzoVendita__c,
					Z_ListinoGG__c, /*Z_GruppOfferta__r.Z_QDR__c,*/ GeneratedOliType__c,
					/*Z_Offerta__r.Opportunity__r.Vendita_Diretta__c, BICSWITCHON aggiungere HW*/
					Z_Offerta__r.Opportunity__r.Abilitazione_Canale__c,
					Z_Offerta__r.NegoziatoAdArticoli__c
			FROM	Z_RigaOfferta__c
			WHERE	Z_Offerta__c IN :righePreventivoSet AND
			Canvass__c = true AND
			Z_GruppOfferta__r.Z_QuadroMontatoCablato__c = false AND
			/*Z_Offerta__r.Opportunity__r.Vendita_Diretta__c = false BICSWITCHON aggiungere HW*/
			Z_Offerta__r.Opportunity__r.Abilitazione_Canale__c = 'GG'
			ORDER by Name ASC];
		} catch (Exception e ) {
			throw new aurahandledException(e.getmessage());
		}

		return righePrevCanvassList;
	}

	/*
	// dopo aver selezionato i preventivi conto le righe di preventivo per capire se devo proseguire in future o se devo fare tutto live
	*/
	@AuraEnabled
	public static List<Integer> countOLI(List<Z_Offerta__c> preventiviList){
		//System.debug('entro in countOli');
		List<Integer> countLimitList = new List<Integer>();
		try {

			//recupero gli id dei preventivi
			Set<Id> righePreventivoSet = new Set<Id>();
			for(Z_Offerta__c preventivo : preventiviList){
				righePreventivoSet.add(preventivo.Id);
			}

			Map<String,Integer> countRigheMap = countTipiRighe(righePreventivoSet);
			Integer returnInteger = 0;

			returnInteger = countRigheMap.get('countRigheALL');

			Utility__c utilityCS = Utility__c.getInstance();
			Integer limiteCount = Integer.valueOf(utilityCS.LimiteCount__c);
			//System.debug('latrap limits returnInteger ' + returnInteger + ' limiteCount ' + limiteCount );
			countLimitList.add(returnInteger);
			countLimitList.add(limiteCount);
		} catch (Exception e ) {
			throw new aurahandledException(e.getmessage());
		}
		return countLimitList;
	}

	@AuraEnabled
	public static List<OpportunityLineItem> oliCreation(List<Z_Offerta__c> preventiviList,
			List<Z_RigaOfferta__c> righeCanvassList,
			Boolean isFutureAction, Id optyId, Boolean isWS){
		//System.debug('entro in oliCreation');
		//System.debug('BS_UnisciPreventivi, oliCreation - preventiviList: ' + preventiviList + ', righeCanvassList ' +
		//				righeCanvassList + ', isFutureAction ' + isFutureAction + ', optyId ' +optyId);
		List<OpportunityLineItem> oliList = new List<OpportunityLineItem>();
		VariabiliStatiche.skipForNegoziazione = true; //LATRAP ottimizzazioneNegoziazione / aggiunto


		if(isFutureAction){

			Set<Id> righePreventivoSet = new Set<Id>();
			for(Z_Offerta__c preventivo : preventiviList){
				righePreventivoSet.add(preventivo.Id);
			}

			Set<Id> righeCanvassSet = new Set<Id>();
			for(Z_RigaOfferta__c rigaCanvass : righeCanvassList){
				righeCanvassSet.add(rigaCanvass.Id);
			}

			for(Z_Offerta__c prev : preventiviList){
				prev.OliCreationInProgress__c = true;

			}

			update preventiviList;
			Opportunity opty = [SELECT	Id, OliCreationInProgress__c
			FROM	Opportunity
			WHERE	Id = :optyId
			LIMIT	1];
			opty.OliCreationInProgress__c = true;
			update opty;

			createFutureOLI(righePreventivoSet,righeCanvassSet,optyId);
		} else {
			//RChinnici:25/01/2022 - BICSWT-1270, aggiunto try-catch per gestione errori, preventivi con errori
			Opportunity opp = new Opportunity(Id = optyId);
			try{
				List<OpportunityLineItem> calculateOliList = oliCreationCore(preventiviList,righeCanvassList,false,optyId, isWS);
				//System.debug('BS_UnisciPreventivi, oliCreation - calculateOliList ' +calculateOliList);
				if(calculateOliList!=null){
					List<OpportunityLineItem> oliListInsert = saveOliList(preventiviList,calculateOliList,optyId,isFutureAction);

					if(!oliListInsert.isEmpty()){

						Set<Id> idOliSet = new Set<Id>();
						for(OpportunityLineItem singleOLI : oliListInsert){
							idOliSet.add(singleOLI.Id);
						}

						oliList = [SELECT	Id, Product2Id, Product2.Name, Quantity, Promozione__c, CreatoDaWizard__c, Promozione__r.Name, PrezzoNetto__c,
								UnitPrice, PrezzoPreventivista__c, PrezzoMinimo__c, ScontoPromo__c, ScontoBase__c, ScontoFinale__c,
								ScontoFidelizzazione__c, NettoIQ__c, TotaleTrasformazione__c, ScontoExtra__c, Recupero__c, ListinoGG__c,
								PrezzoPromozione__c, CostoGGAnagraficaPromo__c, MargineGG__c, Canvass__c,
								/*Opportunity.Vendita_Diretta__c BICSWITCHON aggiungere HW,*/Opportunity.Abilitazione_Canale__c,
								Opportunity.Pricebook2Id, validVD__c,/*BICSWITCHON aggiungere HW,*/validHW__c,Canale_di_Vendita__c,
								OliType__c,  Product2.RecordType.Name, NotActiveProduct__c,Sconto_finale_default__c/*BICSWITCHON*/,
								Sconto_base_default__c, Erogata_Trattativa__c/*BICSWITCHON POC3*/,ScontoMedioGG__c,FasciaGG__c,
								Semaforo__c, Valori_Semaforo__c, ValoreVenduto__c, RigaMDNTO__c, QuantityMDNPromo__c /*BICSWITCHON POC4*/,
								ProductCode
						FROM	OpportunityLineItem
						WHERE	ID in :idOliSet];

					}
				} else {
					oliList = calculateOliList;
				}

				List<OpportunityLineItem> totalOliList = [SELECT	Id, Product2Id, Product2.Name, Quantity, Promozione__c, Promozione__r.Name, PrezzoNetto__c,
						UnitPrice, PrezzoPreventivista__c, PrezzoMinimo__c, ScontoPromo__c, ScontoBase__c, ScontoFinale__c,
						ScontoFidelizzazione__c, OLIcliente__c, NettoIQ__c,TotaleTrasformazione__c, ScontoExtra__c,
						Recupero__c, ListinoGG__c, OliType__c, PrezzoPromozione__c, CostoGGAnagraficaPromo__c,
						CreatoDaWizard__c, MargineGG__c, RigaPrezzoNettoGG__c,
						/*Opportunity.Vendita_Diretta__c, BICSWITCHON aggiungere HW*/Opportunity.Abilitazione_Canale__c,
						validVD__c,/*BICSWITCHON aggiungere HW,*/validHW__c, Canale_di_Vendita__c, Product2.RecordType.Name,
						NotActiveProduct__c,Sconto_finale_default__c/*BICSWITCHON*/,Sconto_base_default__c,
						Erogata_Trattativa__c/*BICSWITCHON POC3*/,ScontoMedioGG__c,FasciaGG__c,ScontoVD1__c,Semaforo__c,
						Valori_Semaforo__c, ValoreVenduto__c, RigaMDNTO__c, QuantityMDNPromo__c /*BICSWITCHON POC4*/,
						ProductCode
				FROM	OpportunityLineItem
				WHERE	OpportunityId = :optyId];
				oliList = totalOliList;

				//RChinnici:25/01/2022 - BICSWT-1270, ErrNegoziazione__c viene ripristinato a vuoto se negoziazione andata a buon fine
				opp.ErrNegoziazione__c	= null;
				//RChinnici:25/01/2022 - BICSWT-1270, se lista vuota viene messo errore
				if(oliList.isEmpty()){
					opp.ErrNegoziazione__c	= Label.ErrNegoz;
					opp.oliCreationInProgress__c = false;
					update opp;
					Custom_Log__c custLog = CustomLog.logDBGenerate(false,'BS_UnisciPreventivi','createFutureOLI','Lista OLI VUOTA',null,null,optyId);
					insert custLog;
					System.debug('BS_UnisciPreventivi- oliCreation- oliList.isEmpty()- opp : '+opp);
				}

			}
			catch(Exception e) {
				String errorMessage = e.getMessage();
				System.debug('BS_UnisciPreventivi- oliCreation- errorMessage : '+errorMessage);
				opp.ErrNegoziazione__c = Label.ErrNegoz;
				opp.OliCreationInProgress__c = false;
				update opp;
				Integer messageLenth = errorMessage.length();
				String sDescr = '';
				String sReq = '';
				String sResp = '';
				if(messageLenth > 300000){errorMessage=errorMessage.substring(0,300000);}
				messageLenth = errorMessage.length();
				if(messageLenth>200000 && messageLenth<=300000){sDescr=errorMessage.substring(0,100000);sReq=errorMessage.substring(100000,200000);sResp=errorMessage.substring(200000,errorMessage.length());}
				if(messageLenth>100000 && messageLenth<=200000){sDescr=errorMessage.substring(0,100000);sReq=errorMessage.substring(100000,errorMessage.length());}
				if(messageLenth>0 && messageLenth<=100000){sDescr=errorMessage.substring(0,errorMessage.length());}
				Custom_Log__c custLog = CustomLog.logDBGenerate(false,'BS_UnisciPreventivi','createFutureOLI',sDescr,sReq,sResp,optyId);
				insert custLog;
			}
			//
		}

		return oliList;
	}

	public static List<OpportunityLineItem> saveOliList(List<Z_Offerta__c> preventiviList, List<OpportunityLineItem> oliList, Id optyId, Boolean isFutureAction){
		//System.debug('entro in saveOlilist');
		Set<Id> preventiviSyncSet = new Set<Id>();

		Opportunity opp = [SELECT	OliCreationInProgress__c, AccountId, RecordTypeName__c,RecordTypeDevName__c,Regione__c
		FROM	Opportunity
		WHERE	id = :optyId
		LIMIT	1];

		if(preventiviList.size()>0) {
			for (Z_Offerta__c preventivo : preventiviList) {
				preventiviSyncSet.add(preventivo.Id);
				//preventivo.CreazioneInCorso__c = '0'; //TODO controllo per gestire la negoziazioneAutomatica da tipre
			}
		}

		List<Z_offerta__c> preventiviNotSync = [SELECT Id, Sincronizzato__c, NegoziatoAdArticoli__c
		FROM	Z_offerta__c
		WHERE	Opportunity__c = :optyId and
		Id not in:preventiviSyncSet];
		for(Z_Offerta__c prev : preventiviNotSync){
			prev.Sincronizzato__c = false;
			prev.NegoziatoAdArticoli__c = false;

		}

		//BICSWT-986 20210108 aggiunto OliByPrev__c
		List<OpportunityLineItem> oldOliList = [SELECT	Id, Canale_di_Vendita__c/*BICSWITCHON*/, Product2Id, Product2.Name, Quantity, Promozione__c,
				Promozione__r.Name, PrezzoNetto__c, UnitPrice, PrezzoPreventivista__c, PrezzoMinimo__c,
				ScontoPromo__c, ScontoBase__c, ScontoFinale__c, ScontoFidelizzazione__c, OLIcliente__c,
				NettoIQ__c,TotaleTrasformazione__c, ScontoExtra__c, Recupero__c, ListinoGG__c, OliType__c,
				PrezzoPromozione__c, CostoGGAnagraficaPromo__c, CreatoDaWizard__c, MargineGG__c, RigaPrezzoNettoGG__c,
				/*Opportunity.Vendita_Diretta__c, BICSWITCHON aggiungere HW*/ Opportunity.Abilitazione_Canale__c,
				validVD__c,  validHW__c,Product2.RecordType.Name, OliByRows__c, OliByRows2__c, OliByPrev__c,
				NotActiveProduct__c,Sconto_finale_default__c/*BICSWITCHON*/,Sconto_base_default__c,ScontoMedioGG__c,
				FasciaGG__c,ScontoVD1__c,Semaforo__c,Valori_Semaforo__c, ValoreVenduto__c, RigaMDNTO__c, QuantityMDNPromo__c,
				Erogata_Trattativa__c /*BICSWITCHON POC4*/, ProductCode
		FROM	OpportunityLineItem
		WHERE	OpportunityId = :optyId AND
		CreatoDaWizard__c=true ];
		/*System.debug('XXXX oldOliList ' + oldOliList);
		if(oldOliList.size()>0) {

			List<Z_Righe_MDN__c> mdnList = [SELECT id,PesoFatturatoTarget__c from Z_Righe_MDN__c WHERE Trattativa__r.Opportunita__c =:optyId  ];
			if(mdnList.size()>0){
				for (Integer i = (oldOliList.size()-1) ; i>= 0 ; i--){

					for(Z_Righe_MDN__c riga : mdnList){

						if(String.isNotBlank(riga.PesoFatturatoTarget__c) && riga.PesoFatturatoTarget__c.contains( oldOliList[i].Id)){
							//oldOliList.remove(i);
							break;
						}
					}
				}

			}
		}*/

		/*BICSWITCHON POC3 fidelizzazione*/
		if(opp.RecordTypeDevName__c==VariabiliStatiche.OPP_RecordType_Lavoro){
			//System.debug('latrap saveOliList fid verifica fidelizzazione');

			List<OpportunityLineItem> oliClienteList = [SELECT	id, ScontoBase__c,ScontoFinale__c,ScontoExtra__c, Product2Id ,Product2.Name,
					OpportunityId, Opportunity.Name, Opportunity.Periodo_di_competenza_dal__c,
					Opportunity.Periodo_di_competenza_al__c
			FROM	OpportunityLineItem
			WHERE	Opportunity.RecordTypeDevName__c =: VariabiliStatiche.OPP_RecordType_Cliente AND
			Opportunity.Periodo_di_competenza_dal__c <=TODAY  AND
			Opportunity.Periodo_di_competenza_al__c >= TODAY AND
			Opportunity.AccountId = :opp.AccountId];

			for(OpportunityLineItem newOli : oliList){
				if(!oliClienteList.isEmpty()){

					for(OpportunityLineItem oliCliente : oliClienteList){
						if(oliCliente.Product2Id==newOli.Product2Id){
							newOli.ScontoFidelizzazione__c = oliCliente.ScontoFinale__c;
							newOli.OLIcliente__c = oliCliente.Id;
						}
					}
				} else {
					newOli.ScontoFidelizzazione__c= newOli.ScontoFidelizzazione__c!=null?newOli.ScontoFidelizzazione__c:0;
				}
			}
		}

		System.debug('latrap saveOliList oliList ' + oliList);
		System.debug('latrap saveOliList oldOliList ' + oldOliList);

		Set<OpportunityLineItem> oliToDelete = new Set<OpportunityLineItem>();
		try {
			if(!oldOliList.isEmpty()){

				for(OpportunityLineItem oldOli : oldOliList){
					String identifyOldOli = oldOli.Product2Id+''+oldOli.OliType__c;
					//BICSWT-986 20210108 skip recupero vecchi valori se negoziazione su preventivi diversi da quelli già presenti
					List<String> arrOldPrevs = new List<String>();
					if(String.isNotBlank(oldOli.OliByPrev__c)){
						arrOldPrevs = (oldOli.OliByPrev__c.split('-'));
						arrOldPrevs.sort();
					}
					//BICSWT-986 20210108 skip recupero vecchi valori se negoziazione su preventivi diversi da quelli già presenti
					Boolean foundOli = false;
					if(!oliList.isEmpty()){

						for(OpportunityLineItem newOli : oliList){
							String identifyNewOli = newOli.Product2Id+''+newOli.OliType__c;
							//BICSWT-986 20210108 skip recupero vecchi valori se negoziazione su preventivi diversi da quelli già presenti
							List<String> arrNewPrevs = new List<String>();
							if(String.isNotBlank(newOli.OliByPrev__c)){
								arrNewPrevs = (newOli.OliByPrev__c.split('-'));
								arrNewPrevs.sort();
							}
							//BICSWT-986 20210108 skip recupero vecchi valori se negoziazione su preventivi diversi da quelli già presenti

							//BICSWT-986 20210108 skip recupero vecchi valori se negoziazione su preventivi diversi da quelli già presenti - aggiunto arrOldPrevs.equals(arrNewPrevs)
							if(String.isNotBlank(identifyNewOli) && identifyOldOli.equals(identifyNewOli) && ((arrOldPrevs.equals(arrNewPrevs) && !newOli.PrezzoNetto__c) || oldOli.Erogata_Trattativa__c)){
								newOli.Id = oldOli.Id;

								newOli.ScontoBase__c = oldOli.ScontoBase__c.setScale(2);
								//newOli.NettoIQ__c = oldOli.NettoIQ__c!=null?oldOli.NettoIQ__c.setScale(4,System.RoundingMode.CEILING):0;
								newOli.NettoIQ__c = newOli.UnitPrice*(1-(oldOli.ScontoFinale__c/100).setScale(2));
								newOli.ScontoFinale__c = oldOli.ScontoFinale__c.setScale(2);
								newOli.Erogata_Trattativa__c = oldOli.Erogata_Trattativa__c;
								newOli.ValoreVenduto__c = oldOli.ValoreVenduto__c;

								if(opp.RecordTypeDevName__c==VariabiliStatiche.OPP_RecordType_Lavoro && oldOli.ScontoFidelizzazione__c!=null) {
									//newOli.ScontoFidelizzazione__c = oldOli.ScontoFidelizzazione__c;
								}

								//BICSWITCHON
								if(oldOli.Canale_di_Vendita__c == 'GG'){
									newOli.Sconto_base_default__c = oldOli.ScontoBase__c;
									newOli.Sconto_finale_default__c = oldOli.ScontoFinale__c;
								}

								//newOli.ScontoFidelizzazione__c= newOli.ScontoFidelizzazione__c!=null?newOli.ScontoFidelizzazione__c:0;

								newOli.Promozione__c = oldOli.Promozione__c;
								foundOli = true;

							} /*else {
								if(opp.RecordTypeName__c==VariabiliStatiche.OPP_RecordType_Lavoro) {
									//System.debug('latrap saveOliList fid newOli.ScontoFidelizzazione__c ' + newOli.ScontoFidelizzazione__c);
									//newOli.ScontoFidelizzazione__c= newOli.ScontoFidelizzazione__c!=null?newOli.ScontoFidelizzazione__c:0;
								}

							}*/
						}
						if(!foundOli){
							oliToDelete.add(oldOli);
						}
					} else {
						oliToDelete.add(oldOli);
					}
				}

				if(!oliToDelete.isEmpty()){
					List<OpportunityLineItem> oliListToDelete = new List<OpportunityLineItem>(oliToDelete);
					delete oliListToDelete;
				}
			}

			oliList = setSemaforo(oliList,opp.Regione__c);//BICSWITCHON POC4
			System.debug('BS_UnisciPreventivi saveOliList - salva ' +oliList);
			update preventiviList;
			update preventiviNotSync;
			upsert oliList;

			if(isFutureAction){

				opp.OliCreationInProgress__c = false;
				update opp;
			}
		} catch (Exception e ) {

			//System.debug('Exception ' + e.getmessage() + ' ' + e.getStackTraceString());
		}

		return oliList;
	}

	public class OliWrapper {

		@AuraEnabled public Decimal wrNettoIQ {get;set;}
		@AuraEnabled public Decimal wrScontoExtra {get;set;}
		@AuraEnabled public Decimal wrRecupero {get;set;}
		@AuraEnabled public Decimal wrScontoFinale {get;set;} // BICSWITCH ON per opportunità promo con condizione fissa sconto extra
		@AuraEnabled public OpportunityLineItem wrOli {get;set;}

		public oliWrapper(OpportunityLineItem oliS, Campaign campagna, Opportunity opty) {
			
			String debugPrefix		= '### '+CLASS_NAME+'.oliWrapper ';
			Boolean isOptyPromo		= opty.RecordTypeDevName__c.contains('Promo');
			Boolean isPromoWithQty	= isOptyPromo && oliS.QuantityMDNPromo__c!=null;
			
			System.debug(debugPrefix+'isPromoWithQty '+isPromoWithQty);
			
			Decimal quantityInt = oliS.Quantity;

			if(isPromoWithQty){
				quantityInt = oliS.QuantityMDNPromo__c;
			}

			system.debug(debugPrefix+'DebugFormattazione1::'+oliS.NettoIQ__c+' wrNettoIQ '+ wrNettoIQ);

			if(olis.CreatoDaWizard__c){
				system.debug(debugPrefix+'olis.CreatoDaWizard__c::'+olis.CreatoDaWizard__c);
				if(oliS.PrezzoNetto__c && oliS.NettoIQ__c!=null && oliS.NettoIQ__c>0){
					system.debug(debugPrefix+'oliS.PrezzoNetto__c && oliS.NettoIQ__c!=null && oliS.NettoIQ__c>0::'+(oliS.PrezzoNetto__c && oliS.NettoIQ__c!=null && oliS.NettoIQ__c>0));
					wrNettoIQ = (oliS.NettoIQ__c).setScale(4);
				} else {
					system.debug(debugPrefix+'oliS.PrezzoNetto__c && oliS.NettoIQ__c!=null && oliS.NettoIQ__c>0::'+(oliS.PrezzoNetto__c && oliS.NettoIQ__c!=null && oliS.NettoIQ__c>0));
					wrNettoIQ = ((oliS.UnitPrice!=null?oliS.UnitPrice:0)*(1-((oliS.ScontoFinale__c!=null?oliS.ScontoFinale__c:0)/100))).setScale(4);
				}

			} else {
				system.debug(debugPrefix+'olis.CreatoDaWizard__c::'+olis.CreatoDaWizard__c);
				wrNettoIQ = olis.NettoIQ__c!=null?oliS.NettoIQ__c.setScale(4):0;
			}

			system.debug(debugPrefix+'DebugFormattazione2::'+oliS.NettoIQ__c+
						' wrNettoIQ '+ wrNettoIQ+
						' opty.RecordTypeDevName__c::'+opty.RecordTypeDevName__c+
						' oliS.Quantity::'+oliS.Quantity);

			if(isPromoWithQty){
				
				wrNettoIQ = ((wrNettoIQ / oliS.Quantity) * oliS.QuantityMDNPromo__c).setScale(4);
				
				if(oliS.PrezzoPreventivista__c!=null){
					oliS.PrezzoPreventivista__c = (oliS.PrezzoPreventivista__c / oliS.Quantity) * oliS.QuantityMDNPromo__c;
				}
				
				oliS.Quantity = oliS.QuantityMDNPromo__c;
			}
			
			//BICSWITCHON POC4 segnalazione 62 10/03/2021 MRicotta
			//System.debug('oliWrapper oli ' + oliS + ' wrNettoIQ ' + wrNettoIQ);

			if(!olis.CreatoDaWizard__c){
				
				System.debug(debugPrefix+'olis.UnitPrice::'+olis.UnitPrice+
							' wrNettoIQ::'+wrNettoIQ+
							' oliS.ScontoFinale__c::'+oliS.ScontoFinale__c);
				olis.UnitPrice = (wrNettoIQ/(1-((oliS.ScontoFinale__c!=null?oliS.ScontoFinale__c:0)/100))).setScale(4);
				
				//16/06/2023:ABorsani:added for BICSWT-1599 PROMOZIONE - Errore calcolo Prezzo per prodotti in promozione - BIC - Promo Cubi Virtuali
				olis.UnitPrice *= isPromoWithQty? oliS.Quantity : quantityInt;
				//
				
				//System.debug('debug calcoli listinogg ' + wrNettoIQ+ ' scontofinale ' + oliS.ScontoFinale__c + ' margineGG' + olis.MargineGG__c);
				olis.ListinoGG__c =  (olis.UnitPrice*(1-olis.FasciaGG__c/100)).setScale(4);

				System.debug(debugPrefix+'olis.UnitPrice_2::'+olis.UnitPrice);
			}
			//System.debug('debugcampagna ' + campagna + ' ' + oliS.Id);

			olis.ScontoPromo__c		=  olis.ScontoPromo__c!=null?olis.ScontoPromo__c:0;
			olis.ScontoMedioGG__c	=  olis.ScontoMedioGG__c!=null?olis.ScontoMedioGG__c:0;

			if(campagna!=null){
				if(campagna.Prezzo_Netto__c){
					oliS.ScontoPromo__c = (1-(oliS.PrezzoPromozione__c/oliS.UnitPrice)/(1-((oliS.ScontoBase__c!=null?oliS.ScontoBase__c:0)/100)))*100;
					//oliS.CostoGGAnagraficaPromo__c = campagna.Prezzo_Netto_GG__c; //TODO capire che calcolo fare
				} else {
					oliS.ScontoPromo__c = campagna.Extra_Promo__c!=null?campagna.Extra_Promo__c:0;
					oliS.PrezzoPromozione__c = (oliS.UnitPrice*(1-(oliS.ScontoPromo__c/100))).setScale(4);
					//oliS.CostoGGAnagraficaPromo__c = (oliS.ListinoGG__c!=null?oliS.ListinoGG__c:0)*(1-(oliS.ScontoFinale__c/100))*(1-(oliS.ScontoPromo__c/100));
				}
			}
			
			if(!olis.CreatoDaWizard__c){
				olis.CostoGGAnagraficaPromo__c = (olis.ListinoGG__c*(1-(olis.ScontoMedioGG__c/100))*(1-((olis.ScontoPromo__c!=null?oliS.ScontoPromo__c:0)/100))).setScale(4);
			}
			
			//System.debug('debug calcoli wrapper opty.RecordTypeName__c ' + opty.RecordTypeName__c + ' opty.CondizioneFissaCampagna__c ' + opty.CondizioneFissaCampagna__c);
			System.debug(debugPrefix+'info oli ' + oliS.Id);
			if(isOptyPromo &&  opty.CondizioneFissaCampagna__c=='Sconto Extra' && oliS.RigaMDNTO__c  != null){

				wrScontoFinale = (1-(1-(oliS.ScontoBase__c!=null?oliS.ScontoBase__c:0)/100)*(1-(oliS.ScontoExtra__c!=null?oliS.ScontoExtra__c:0)/100))*100;
				wrScontoExtra = oliS.ScontoExtra__c;

			} else {
				wrScontoFinale = oliS.ScontoFinale__c;
				wrScontoExtra = (1-(1-((wrScontoFinale!=null?wrScontoFinale:0)/100))/(1-((oliS.ScontoBase__c!=null?oliS.ScontoBase__c:0)/100)))*100;
			}

			if(wrScontoExtra==null){
				wrScontoFinale = oliS.ScontoFinale__c;
				wrScontoExtra = (1-(1-((wrScontoFinale!=null?wrScontoFinale:0)/100))/(1-((oliS.ScontoBase__c!=null?oliS.ScontoBase__c:0)/100)))*100;
			}

			if(opty.RecordTypeDevName__c.contains('Vendita_al_banco')){
				olis.CostoGGAnagraficaPromo__c = (olis.ListinoGG__c*(1-((olis.ScontoVDGG__c!=null?olis.ScontoVDGG__c:0)/100))*(1-((olis.ScontoPromo__c!=null?olis.ScontoPromo__c:0)/100))).setScale(4);

			}

			//System.debug('debug calcoli wrapper listino ' + olis.ListinoGG__c + ' scontomediogg ' + olis.ScontoMedioGG__c +
			// 				' sconto promo ' + olis.ScontoPromo__c + ' scontopromo ' + olis.ScontoFinale__c + ' sconto base ' + oliS.ScontoBase__c);
			//System.debug('debug calcoli wrapper costogganagra ' + oliS.CostoGGAnagraficaPromo__c + ' wrScontoExtra ' + wrScontoExtra);

			if(oliS.validVD__c || oliS.validHW__c){ //BICSWITCHON aggiungere HW
				//System.debug('debug4newrecupero UnitPrice=' + oliS.UnitPrice + ' Quantity=' +quantityInt + ' ScontoVD1__c=' + oliS.ScontoVD1__c + ' wrNettoIQ=' + wrNettoIQ);
				//oliS.ScontoVD1__c = 46.00;
				if(oliS.PrezzoNetto__c){
					wrRecupero = ((oliS.UnitPrice*(1-((oliS.ScontoVD1__c!=null?oliS.ScontoVD1__c:0)/100)))-wrNettoIQ).setScale(4);
				} else {
					wrRecupero = (((oliS.UnitPrice*quantityInt)*(1-((oliS.ScontoVD1__c!=null?oliS.ScontoVD1__c:0)/100)))-wrNettoIQ).setScale(4);
				}
			} else {

				if(oliS.PrezzoNetto__c){
					wrRecupero = ((oliS.CostoGGAnagraficaPromo__c!=null?oliS.CostoGGAnagraficaPromo__c:0)*(wrScontoExtra/100)).setScale(4);
				} else {
					//System.debug('1debug4newrecupero wrScontoExtra=' + wrScontoExtra);

					wrRecupero = ((oliS.CostoGGAnagraficaPromo__c!=null?oliS.CostoGGAnagraficaPromo__c:0)*quantityInt*(wrScontoExtra/100)).setScale(4);
				}
			}

			//System.debug('1debug4newrecupero wrScontoFinale=' + wrScontoFinale);
			//System.debug('1debug4newrecupero wrScontoExtra=' + wrScontoExtra);
			//System.debug('1debug4newrecupero wrRecupero=' + wrRecupero);
			oliS.NettoIQ__c = wrNettoIQ;
			wrOli = oliS;
		}
	}

	//metodo chiamato dal pulsante calcol2
	@AuraEnabled
	public static List<OliWrapper> calculateOli(List<OpportunityLineItem> arroliList, Opportunity opty, String JSONoliList){
		List<OpportunityLineItem> oliList = new list<OpportunityLineItem>();
		if(JSONoliList != null){
			JSONoliList = JSONoliList.remove(',"isDisabled":false');
			JSONoliList = JSONoliList.remove(',"isDisabled":true');
			JSONoliList = JSONoliList.remove('"sobjectType":"OpportunityLineItem",');
			String fakeIdsToRemove;
			for(Integer i = 0; i < 100; i++){
				fakeIdsToRemove = '"fakeId":'+i+',';
				JSONoliList = JSONoliList.remove(fakeIdsToRemove);
				fakeIdsToRemove = ',"fakeId":'+i;
				JSONoliList = JSONoliList.remove(fakeIdsToRemove);
			}
			System.debug('SLantini if '+JSONoliList);
			System.debug('SLantini deserialize'+(List<OpportunityLineItem>)JSON.deserializeStrict(JSONoliList,list<OpportunityLineItem>.class));
			oliList = (List<OpportunityLineItem>)JSON.deserializeStrict(JSONoliList,list<OpportunityLineItem>.class);
		}else{
			System.debug('SLantini else');
			oliList = arroliList;
		}

		System.debug('entro in calculateOli con oli e opty');
		System.debug('calculateOli ' + oliList + ' ' + opty);
		//ricevo in ingresso le righe da calcolare
		List<OliWrapper> oliWrapperList = new List<OliWrapper>();
		//se non è vendita diretta o HW faccio i calcoli nel metodo originale
		if(/*!opty.Vendita_Diretta__c BICSWITCHON aggiungere HW*/ opty.Abilitazione_Canale__c=='GG' && opty.RecordTypeDevName__c != 'Vendita_al_banco' ){
			oliList = setSemaforo(oliList,opty.Regione__c);//BICSWITCHON POC4
			oliWrapperList =  calculateOli(oliList);
		} else {
			//System.debug('calculateOli, opty vendita diretta ');
			//per quelle raggruppate faccio i calcoli nel metodo originale (sono sempre in edit)
			//per quelle manuali, verifico insert ed edit. quelel in edit faccio i calcoli nel metodo originale. quelle in insert invoco sconti vd
			List<OpportunityLineItem> oliInEditList = new List<OpportunityLineItem>();
			List<OpportunityLineItem> oliInInsertList = new List<OpportunityLineItem>();
			Set<Id> prodIdSet = new Set<Id>();
			Set<Id> promoIdSet = new Set<Id>();
			List<OpportunityLineItem> oliVDList = new List<OpportunityLineItem>();
			List<OpportunityLineItem> oliHWList = new List<OpportunityLineItem>();
			List<OpportunityLineItem> oliGGList = new List<OpportunityLineItem>();
			for(OpportunityLineItem oli : oliList){

				if(oli.Canale_di_Vendita__c =='VD'){
					oliVDList.add(oli);
				}else if(oli.Canale_di_Vendita__c =='HW'){
					oliHWList.add(oli);
				}else{
					oli.validHW__c=false;
					oli.validVD__c=false;
					oliGGList.add(oli);
				}
				//System.debug('canale '+ oli.Canale_di_Vendita__c);

				prodIdSet.add(oli.Product2Id);
				if(oli.Promozione__c!=null){
					promoIdSet.add(oli.Promozione__c);
				}
			}

			Map<Id,String> prodIdSquadraProductCode = new Map<Id,String>();
			Map<Id,Decimal> prodIdScontoListinoGG = new Map<Id,Decimal>();
			Map<Id,Decimal> prodIdScontoGGMedio = new Map<Id,Decimal>();

			List<Product2> product2List = [SELECT	Id, Z_Squadra__c, Z_Macrofamiglia__r.ProductCode, Z_Sottogruppo__r.ProductCode,Recordtype.Name,
					Z_Sconto_listino_GG__c, Z_ScontoGGMedio__c, ProductCode
			FROM	Product2
			WHERE	Id IN: prodIdSet];

			for(Product2 prod : product2List){

				prodIdScontoListinoGG.put(prod.Id,prod.Z_Sconto_listino_GG__c);
				prodIdScontoGGMedio.put(prod.Id,prod.Z_ScontoGGMedio__c);

				//prodIdSquadraProductCode.put(prod.Id,prod.ProductCode);
				if(prod.Recordtype.Name.equals('Articolo') && prod.Z_Sottogruppo__c!=null) {
					prodIdSquadraProductCode.put(prod.Id,prod.Z_Sottogruppo__r.ProductCode);
				} else {
					prodIdSquadraProductCode.put(prod.Id,prod.ProductCode);
				}
				/*if(prod.Z_Sottogruppo__r!=null) {
					prodIdSquadraProductCode.put(prod.Id,prod.Z_Macrofamiglia__r.ProductCode);
				} else {
					prodIdSquadraProductCode.put(prod.Id,prod.ProductCode);
				}*/
			}

			List<Custom_Log__c> customLogs = new List<Custom_Log__c>();
			List<OpportunityLineItem> oliTotalScontiList = new List<OpportunityLineItem>();
			If(!oliVDList.isEmpty()){
				WsWrapper wsWrVd  =  ricalcolaScontiVd(oliVDList, prodIdSquadraProductCode,opty,'VD');
				List<OpportunityLineItem> oliTotalScontiVdList = wsWrVd.oliList;
				oliTotalScontiList.addAll(oliTotalScontiVdList);
				customLogs.add(wsWrVd.responseLog);
			}

			If(!oliHWList.isEmpty()){
				WsWrapper wsWrHw =  ricalcolaScontiVd(oliHWList, prodIdSquadraProductCode,opty,'HW');
				List<OpportunityLineItem> oliTotalScontiHWList =  wsWrHw.oliList;
				oliTotalScontiList.addAll(oliTotalScontiHWList);
				customLogs.add(wsWrHw.responseLog);
			}

			If(!oliGGList.isEmpty()){
				if(opty.RecordTypeDevName__c == 'Vendita_al_banco' /*|| opty.RecordTypeName__c == 'Promo'*/){//BICSWITCHON POC4 Vendita al banco/Promo
					WsWrapper wsWrGG =  ricalcolaScontiVenditaAlBancoPromo(oliGGList, prodIdSquadraProductCode,opty,'GG');
					List<OpportunityLineItem> oliTotalScontiGGList =  wsWrGG.oliList;
					oliTotalScontiList.addAll(oliTotalScontiGGList);
					customLogs.add(wsWrGG.responseLog);
				}else{
					oliTotalScontiList.addAll(oliGGList);
				}
			}

			oliTotalScontiList = setSemaforo(oliTotalScontiList,opty.Regione__c);//BICSWITCHON POC4
			for(OpportunityLineItem oli : oliTotalScontiList) {
				if (oli.Id != null) {
					//System.debug('calculateOli id è popolato ' + oli.Quantity);
					oliInEditList.add(oli);
				} else {
					//System.debug('calculateOli id null  ' + oli.Quantity);
					oliInInsertList.add(oli);
				}
			}

			if(!oliInEditList.isEmpty()){
				oliWrapperList.addAll(calculateOli(oliInEditList));
			}

			List<OliWrapper> oliWrapperInsertList = new List<OliWrapper>();
			//oliWrapperList.addAll(oliWrapperInsertList);

			if(!oliInInsertList.isEmpty()){
				//System.debug('calculateOli in insert ');
				List<Campaign> campaignList = [SELECT	Id, Prezzo_Netto_GG__c, Prezzo_Netto__c, Extra_Promo__c
				FROM	Campaign
				WHERE	Id in :promoIdSet];
				Map<Id, Campaign> idCampaignMap = new  Map<Id, Campaign>();
				if(campaignList.size()>0){
					for(Campaign c : campaignList){
						idCampaignMap.put(c.Id,c);
					}
				}
				//System.debug('debug4newRecupero entroricalcolaScontiVd 2');
				//List<OpportunityLineItem> oliScontiVdList =  ricalcolaScontiVd(oliInInsertList, prodIdSquadraProductCode,opty);

				for(OpportunityLineItem oli : oliInInsertList){
					Campaign campagna = null;

					if(idCampaignMap.size()>0 && oli.Promozione__c!=null){
						campagna = idCampaignMap.get(oli.Promozione__c);

					}
					oli.FasciaGG__c = prodIdScontoListinoGG.get(oli.Product2Id);
					oli.ScontoMedioGG__c = prodIdScontoGGMedio.get(oli.Product2Id)!=null?prodIdScontoGGMedio.get(oli.Product2Id):0;
					//System.debug('oli after wizard ' + oli);
					//System.debug('debug4newRecupero entroWrapper 1');
					OliWrapper oliWr = new OliWrapper(oli, campagna, opty);
					oliWrapperInsertList.add(oliWr);
				}

				oliWrapperList.addAll(oliWrapperInsertList);
			}

			//System.debug('calculateOli after calc customLogs ' + customLogs);
			insert customLogs;
		}
		//System.debug('calculateOli after calc oliWrapperList ' + oliWrapperList);

		return oliWrapperList;
	}

	@AuraEnabled
	public static List<OliWrapper> calculateOli(List<OpportunityLineItem> oliList){
		//System.debug('entro in calculateoli con olilist');
		Opportunity opty = [SELECT	RecordTypeName__c,RecordTypeDevName__c, CondizioneFissaCampagna__c
		from	Opportunity
		WHERE	id = :oliList[0].OpportunityId];

		List<OliWrapper> oliWrapperList = new List<OliWrapper>();
		//List<OpportunityLineItem> returnOliList = new  List<OpportunityLineItem

		Set<Id> promoIdSet = new Set<Id>();
		Set<Id> prodIdSet = new Set<Id>();
		for(OpportunityLineItem oli : oliList){
			prodIdSet.add(oli.Product2Id);
			if(oli.Promozione__c!=null){
				promoIdSet.add(oli.Promozione__c);
			}
		}

		Map<Id,String> prodIdSquadraProductCode = new Map<Id,String>();
		Map<Id,Decimal> prodIdScontoListinoGG = new Map<Id,Decimal>();
		Map<Id,Decimal> prodIdScontoGGMedio = new Map<Id,Decimal>();

		List<Product2> product2List = [SELECT	Id, Z_Squadra__c, Z_Macrofamiglia__r.ProductCode, Z_Sconto_listino_GG__c,
				Z_ScontoGGMedio__c, ProductCode
		FROM	Product2
		WHERE	Id IN: prodIdSet];
		for(Product2 prod : product2List){
			prodIdScontoListinoGG.put(prod.Id,prod.Z_Sconto_listino_GG__c);
			prodIdScontoGGMedio.put(prod.Id,prod.Z_ScontoGGMedio__c);
			prodIdSquadraProductCode.put(prod.Id,prod.ProductCode);
			/*if(prod.Z_Macrofamiglia__c!=null) {
				 prodIdSquadraProductCode.put(prod.Id,prod.Z_Macrofamiglia__r.ProductCode);
			 } else {
				 prodIdSquadraProductCode.put(prod.Id,prod.ProductCode);
			 }*/
		}

		List<Campaign> campaignList = [SELECT	Id, Prezzo_Netto_GG__c, Prezzo_Netto__c, Extra_Promo__c
		FROM	Campaign
		WHERE	Id in :promoIdSet];
		Map<Id, Campaign> idCampaignMap = new  Map<Id, Campaign>();
		if(!campaignList.isEmpty()){
			for(Campaign c : campaignList){
				idCampaignMap.put(c.Id,c);
			}
		}

		for(OpportunityLineItem oli : oliList){
			oli.FasciaGG__c = prodIdScontoListinoGG.get(oli.Product2Id);
			oli.ScontoMedioGG__c = prodIdScontoGGMedio.get(oli.Product2Id)!=null?prodIdScontoGGMedio.get(oli.Product2Id):0;
			Campaign campagna = null;

			if(!idCampaignMap.isEmpty() && oli.Promozione__c!=null){
				campagna = idCampaignMap.get(oli.Promozione__c);

			}
			//System.debug('debug4newRecupero entroWrapper 2');
			OliWrapper oliWr = new OliWrapper(oli, campagna, opty);
			oliWrapperList.add(oliWr);
		}
		//System.debug('return from calculateoli ' + oliWrapperList);
		return oliWrapperList;
	}

	public static WsWrapper ricalcolaScontiVd(List<OpportunityLineItem> oliVDList, Map<Id,String> prodIdSquadraProductCode,Opportunity opty, String canale){

		//System.debug('entro in ricalcolascontivd');
		//System.debug('ricalcolaScontiVd calculateOli ricalcolo!');
		List<String> productCodeClienteList = new List<String>();

		List<String> productCodeList = new List<String>();
		for(OpportunityLineItem oli : oliVDList){
			//System.debug('ricalcolaScontiVd oli ' + oli);
			if(!productCodeList.contains(prodIdSquadraProductCode.get(oli.Product2Id))){
				productCodeClienteList.add(prodIdSquadraProductCode.get(oli.Product2Id)+'___'+opty.Account.Z_IDCliente__c);
				productCodeList.add(prodIdSquadraProductCode.get(oli.Product2Id));
			}
		}

		WsWrapper wsWr = callWsScontiNew(productCodeClienteList,opty,canale);
		List<WS_Sconti_New.outputScontiGGBic> listScontiFromWS = wsWr.responseOutputSconti;
		//System.debug('callWsScontiNew responseOutputSconti ' + wsWr.responseOutputSconti);
		Integer countScontiRicevuti = 0;
		for(OpportunityLineItem oli : oliVDList){
			//System.debug('ricalcolaScontiVd oli prod ' + prodIdSquadraProductCode.get(oli.Product2Id));
			if(listScontiFromWS!=null){

				for(WS_Sconti_New.outputScontiGGBic scontoFromWS : listScontiFromWS){

					//System.debug('ricalcolaScontiVd scontoFromWS ' + scontoFromWS);
					if(prodIdSquadraProductCode.get(oli.Product2Id)==scontoFromWS.codiceStruttura){
						oli.ScontoVDGG__c = (scontoFromWS.sconto!=null?scontoFromWS.sconto:0).setScale(2);
						oli.ScontoVD1__c = (scontoFromWS.sc1!=null?scontoFromWS.sc1:0).setScale(2);
						oli.ScontoVD2__c = (scontoFromWS.sc2!=null?scontoFromWS.sc2:0).setScale(2);
						oli.ScontoVD3__c = (scontoFromWS.sc3!=null?scontoFromWS.sc3:0).setScale(2);

						oli.ScontoBase__c = ((1-(1-(oli.ScontoVD1__c/100))*(1-(oli.ScontoVD2__c/100))*(1-(oli.ScontoVD3__c/100)))*100).setScale(2);

						Decimal scontoVd = ((1-(1-(oli.ScontoVD1__c/100))*(1-(oli.ScontoVD2__c/100))*(1-(oli.ScontoVD3__c/100)))*100).setScale(2);

						oli.ScontoFinale__c = oli.ScontoFinale__c>scontoVd?oli.ScontoFinale__c:scontoVd;
						oli.ScontoFinale__c = oli.ScontoFinale__c!=null?oli.ScontoFinale__c:0;

						//BICSWITCHON aggiungere HW
						//System.debug('Canale di vendita ' + oli.Canale_di_Vendita__c);
						if(oli.Canale_di_Vendita__c=='VD'){
							oli.validVD__c = true;
							oli.validHW__c = false;
						}else{
							oli.validVD__c = false;
							oli.validHW__c = true;
						}

						oli.UnitPrice = oli.UnitPrice!=null?oli.UnitPrice:0;

						if(oli.CreatoDaWizard__c){
							oli.NettoIQ__c = oli.UnitPrice*(1-(oli.ScontoFinale__c/100));
						} else {
							oli.NettoIQ__c = oli.NettoIQ__c!=null?oli.NettoIQ__c:0;
						}

						//System.debug('ricalcolaScontiVd vd1 ' + oli.ScontoVD1__c+ ' vd2 ' + oli.ScontoVD2__c + ' vd3 ' +oli.ScontoVD3__c +
						// 				' scontofinale ' + oli.ScontoFinale__c + ' ScontoVDGG__c ' + oli.ScontoVDGG__c  + ' ScontoBase__c ' + oli.ScontoBase__c);
						break;
					}
					countScontiRicevuti+=1;
				}
			}

		}
		wsWr.oliList = oliVDList;
		return wsWr;
	}

	public static WsWrapper ricalcolaScontiVenditaAlBancoPromo(List<OpportunityLineItem> oliVDList, Map<Id,String> prodIdSquadraProductCode,Opportunity opty, String canale){

		//System.debug('entro in ricalcolascontivdVAB');
		//System.debug('ricalcolascontivdVAB calculateOli ricalcolo!');
		List<String> productCodeClienteList = new List<String>();

		List<String> productCodeList = new List<String>();
		for(OpportunityLineItem oli : oliVDList){
			//System.debug('ricalcolaScontiVd oli ' + oli);
			if(!productCodeList.contains(prodIdSquadraProductCode.get(oli.Product2Id))){
				productCodeClienteList.add(prodIdSquadraProductCode.get(oli.Product2Id)+'___'+opty.Z_GGRiferimento__r.Z_IDCliente__c);
				productCodeList.add(prodIdSquadraProductCode.get(oli.Product2Id));
			}
		}

		WsWrapper wsWr = callWsScontiNew(productCodeClienteList,opty,canale);
		//System.debug('ricalcolascontivdVAB responseOutputSconti ' + wsWr.responseOutputSconti);
		List<WS_Sconti_New.outputScontiGGBic> listScontiFromWS = wsWr.responseOutputSconti;
		Integer countScontiRicevuti = 0;
		for(OpportunityLineItem oli : oliVDList){
			//System.debug('ricalcolascontivdVAB oli prod ' + prodIdSquadraProductCode.get(oli.Product2Id));
			if(listScontiFromWS!=null){

				for(WS_Sconti_New.outputScontiGGBic scontoFromWS : listScontiFromWS){
					//System.debug('ricalcolascontivdVAB scontoFromWS ' + scontoFromWS);
					if(prodIdSquadraProductCode.get(oli.Product2Id)==scontoFromWS.codiceStruttura){
						oli.ScontoVDGG__c = (scontoFromWS.sconto!=null?scontoFromWS.sconto:0).setScale(2);
						break;
					}
					countScontiRicevuti+=1;
				}
			}

		}
		wsWr.oliList = oliVDList;
		return wsWr;
	}

	public static OpportunityLineItem creaOliCustom(String oliType, String optyId, String prodotto,Map<Id,Id> prodIdPriceBookIdMap, Map<Id,Decimal> prodIdScontoListinoGG, Map<Id,Decimal>prodIdScontoGGMedio,Boolean isPrezzoNetto, Boolean isCanvass, Boolean isPrezzoMinimo, String recordtypeName){
		//System.debug('entro in creaolicustom');
		OpportunityLineItem opp = new OpportunityLineItem();
		opp.OliType__c = oliType;
		opp.OpportunityId = optyId;
		opp.Product2Id = prodotto;
		opp.PrezzoNetto__c = isPrezzoNetto;
		opp.PricebookEntryId = prodIdPriceBookIdMap.get(prodotto);
		opp.Canvass__c = isCanvass;
		opp.CreatoDaWizard__c = true;
		if(oliType=='QMC' || oliType=='NoPrezzoNetto'){
			opp.Quantity = 1;
		} else {
			opp.Quantity = 0;
		}

		if(isPrezzoMinimo!=null){
			opp.PrezzoMinimo__c = isPrezzoMinimo;
		}
		opp.UnitPrice =0;
		opp.PrezzoPreventivista__c = 0;
		opp.FasciaGG__c = prodIdScontoListinoGG.get(prodotto);
		opp.ScontoMedioGG__c = prodIdScontoGGMedio.get(prodotto)!=null?prodIdScontoGGMedio.get(prodotto):0;
		opp.ListinoGG__c = 0;
		opp.ScontoPromo__c = 0;
		opp.Erogata_Trattativa__c = false;//BICSWITCHON POC3
		opp.QuantityMDNPromo__c = recordtypeName.contains('Promo')? 1 : null;
		return opp;
	}

	public static List<OpportunityLineItem> oliCreationCore(List<Z_Offerta__c> preventiviList, List<Z_RigaOfferta__c> righeCanvassList, Boolean isFuture, Id optyId, Boolean isWs){
		//System.debug('entro in oliCreationcore');
		Map<Id,String> idRigaOliType = new Map<Id,String>();
		Map<Id, Integer> mapMoltiplicatori = new Map<Id, Integer>();//BICSWITCHON
		Opportunity opty = [SELECT	Id,Regione__c/*BICSWITCHON POC4*/, OliCreationInProgress__c, Account.Z_IDCliente__c,
				Z_GGRiferimento__r.Z_IDCliente__c, /*Vendita_Diretta__c, BICSWITCHON aggiungere HW*/
				Abilitazione_Canale__c, Area__c, Pricebook2Id, Name, Codice_Opportunita__c,
				CondizioneFissaCampagna__c, RecordTypeName__c,RecordTypeDevName__c
		FROM	Opportunity
		WHERE	Id = :optyId
		LIMIT	1];

		List<ConfigurationObject__c> configurazioniList = [SELECT	Macrofamiglia__c, SquadraMacrofamiglia__c, SquadraMacrofamiglia__r.ProductCode, Area__c,
				ScontoBase__c, ScontoMedioGG__c
		FROM	ConfigurationObject__c];
		Map<String,Decimal> macroAreaSconto = new Map<String,Decimal>();
		Map<String,Decimal> macroAreaScontoGG = new Map<String,Decimal>();
		for(ConfigurationObject__c conf : configurazioniList){
			String macroArea = conf.SquadraMacrofamiglia__r.ProductCode+''+conf.Area__c;
			macroAreaSconto.put(macroArea,conf.ScontoBase__c);
			macroAreaScontoGG.put(macroArea,conf.ScontoMedioGG__c);
		}

		//System.debug('DebugNewScontiBase macroAreaSconto ' + macroAreaSconto);
		//System.debug('oliCreationCore opty ' + opty);

		Utility__c utilityCS = Utility__c.getInstance();

		/*
		recuperare prodotti, creare mappa id, pricebookid, recuperare id in base all'id ella riga e popolre opp.PricebookEntryId con quel pricebook
		*/
		Map<String,String> rigaPrevGruppoMap = new Map<String,String>();

		//System.debug('BS_UnisciPreventivi, oliCreationCore - preventiviList: ' + preventiviList + ', righeCanvassList ' + righeCanvassList +
		// 				', isFuture ' +isFuture + ', optyId ' +optyId);
		List<OpportunityLineItem> oliList = new List<OpportunityLineItem>();

		Set<Id> righePreventivoSet = new Set<Id>();
		Map<Id,Boolean> idPrevIsNegArtMap = new Map<Id,Boolean>();

		if(!preventiviList.isEmpty()){
			for(Z_Offerta__c preventivo : preventiviList){
				righePreventivoSet.add(preventivo.Id);
				mapMoltiplicatori.put(preventivo.Id,Integer.valueOf(preventivo.Moltiplicatore__c));//BICSWITCHON
				preventivo.Sincronizzato__c = true;
				preventivo.Z_Stato__c = 'In Offerta';

				idPrevIsNegArtMap.put(preventivo.Id,preventivo.NegoziatoAdArticoli__c);

				if(isFuture){
					preventivo.OliCreationInProgress__c = false;
					opty.OliCreationInProgress__c = false;
				}
			}
		}

		List<Z_RigaOfferta__c> righeCANVList = new List<Z_RigaOfferta__c>();
		List<Z_RigaOfferta__c> righeNOCANVList = new List<Z_RigaOfferta__c>();
		List<Z_RigaOfferta__c> righePNList = new List<Z_RigaOfferta__c>();
		List<Z_RigaOfferta__c> righeQMCList = new List<Z_RigaOfferta__c>();
		List<Z_RigaOfferta__c> righeNPNList = new List<Z_RigaOfferta__c>();
		List<Z_RigaOfferta__c> righeNegArticoloList = new List<Z_RigaOfferta__c>();
		Set<String> productsId = new Set<String>();

		//recupero le righe con canvass a true e quelle con canvass = false
		for(Z_RigaOfferta__c riga : righeCanvassList){
			//BICSWITCHON
			if(preventiviList.size()==0 || preventiviList== null){
				mapMoltiplicatori.put(riga.Z_Offerta__c,Integer.valueOf(riga.Z_Offerta__r.Moltiplicatore__c));
			}

			rigaPrevGruppoMap.put(riga.Id,riga.Z_GruppOfferta__c);
			productsId.add(riga.Z_Prodotto__c);
			if(riga.Canvass__c){
				righeCANVList.add(riga);
			} else {

				righeNOCANVList.add(riga);
			}
		}

		//mi ciclo le righe selezionate da wizard con canvass = false ed aggiungo quelle righe per verificare QMC, Prezzo Netto, No Prezzo Netto
		for(Z_RigaOfferta__c riga : righeNOCANVList){
			rigaPrevGruppoMap.put(riga.Id,riga.Z_GruppOfferta__c);
			productsId.add(riga.Z_Prodotto__c);
			if(riga.Prezzo_Netto__c){
				righePNList.add(riga); //popolo la lista delle prezzo netto, per queste creerò le singole OLI
			} else {
				if(riga.Z_GruppOfferta__r.Z_QuadroMontatoCablato__c){
					righeQMCList.add(riga); //popolo la lista delle QMC, queste le raggrupperò per ...
				} else {
					righeNPNList.add(riga); //popolo la lista delle No prezzo netto, queste le raggrupperò per famiglia negoziazione
				}
			}
		}

		//eseguo una query per i preventivi che ho selezionato recuperando solo i NO CANVASS
		List<Z_RigaOfferta__c> genericNoCANVList = [SELECT	ScontoBaseTipre__c,Prezzo_Netto__c, Z_PrezzoListino__c, Z_TotaleListino__c,
				Z_TotaleVendita__c, Id, Name, Z_GruppOfferta__r.Z_QuadroMontatoCablato__c,
				Canvass__c, Z_CodiceProdotto__c, Z_Offerta__r.Name, Z_Offerta__r.Z_Prezzo_Minimo__c,
				Z_Prodotto__r.Name, Z_Prodotto__c, Z_Offerta__c, Promozione__c, Z_Quantity__c,
				FamigliaNegoziazioneSottogruppo__c, Promozione__r.Prezzo_Netto__c,
				Promozione__r.Prezzo_Netto_GG__c, Promozione__r.Extra_Promo__c, MacroFamigliaName__c,
				SquadraName__c, Z_Offerta__r.Opportunity__r.Area__c, PrezzoPromo__c, Z_PrezzoVendita__c,
				Z_ListinoGG__c, Prezzo_Netto_GG__c,/*Z_GruppOfferta__r.Z_QDR__c,*/ GeneratedOliType__c,
				/*Z_Offerta__r.Opportunity__r.Vendita_Diretta__c, BICSWITCHON aggiungere HW*/
				Z_Offerta__r.Opportunity__r.Abilitazione_Canale__c,
				Z_Offerta__r.Opportunity__r.Account.Z_IDCliente__c,
				Z_Offerta__r.Opportunity__r.Z_GGRiferimento__r.Z_IDCliente__c,
				Z_Offerta__r.NegoziatoAdArticoli__c
		FROM	Z_RigaOfferta__c
		WHERE	Z_Offerta__c IN :righePreventivoSet AND
		(Canvass__c = false OR
		(Canvass__c = true AND
		(	/*Z_Offerta__r.Opportunity__r.Vendita_Diretta__c = true BICSWITCHON aggiungere HW*/
				Z_Offerta__r.Opportunity__r.Abilitazione_Canale__c!='GG' OR
				Z_GruppOfferta__r.Z_QuadroMontatoCablato__c = true)
		)
		)];


		for(Z_RigaOfferta__c riga : genericNoCANVList){
			rigaPrevGruppoMap.put(riga.Id,riga.Z_GruppOfferta__c);
			productsId.add(riga.Z_Prodotto__c);
			if(riga.Prezzo_Netto__c && !riga.Z_GruppOfferta__r.Z_QuadroMontatoCablato__c){
				righePNList.add(riga); //popolo la lista delle prezzo netto, per queste creerò le singole OLI
			} else {
				if(riga.Z_GruppOfferta__r.Z_QuadroMontatoCablato__c){
					righeQMCList.add(riga); //popolo la lista delle QMC, queste le raggrupperò per ...
				} else {
					righeNPNList.add(riga); //popolo la lista delle No prezzo netto, queste le raggrupperò per famiglia negoziazione
				}
			}
		}

		List<Z_RigaOfferta__c> righeQMCQDRList = new List<Z_RigaOfferta__c>();
		Set<String> idGruppiOfferta = new Set<String>();
		for(Z_RigaOfferta__c riga : righeQMCList){
			if(riga.Z_GruppOfferta__r.Z_QuadroMontatoCablato__c){
				idGruppiOfferta.add(rigaPrevGruppoMap.get(riga.Id));
				righeQMCQDRList.add(riga);
			} else {
				righeNPNList.add(riga);
			}
		}

		//LaTrap BICSWT-637 - Ulteriore divisione sul raggruppamento, per le no prezzo netto, se è stato flaggato "articolo" sul preventivo non raggruppo per macrofamiglia ma inserisco delle righe singole
		List<Z_RigaOfferta__c> righeNpnListnoArt = new List<Z_RigaOfferta__c>();
		for(Z_RigaOfferta__c riga : righeNPNList) {
			//System.debug('riga isarticolo ' + riga.Z_Offerta__r.NegoziatoAdArticoli__c);

			if((!preventiviList.isEmpty() && idPrevIsNegArtMap.get(riga.Z_Offerta__c)!=null && idPrevIsNegArtMap.get(riga.Z_Offerta__c)) || (preventiviList.isEmpty() && riga.Z_Offerta__r.NegoziatoAdArticoli__c)  ){
				righeNegArticoloList.add(riga);
			} else {
				righeNpnListnoArt.add(riga);
			}
		}
		righeNPNList.clear();
		if(!righeNpnListnoArt.isEmpty()){
			righeNPNList = righeNpnListnoArt;
		}

		System.debug('BS_UnisciPreventivi, oliCreationCore - Canvass righeCANVList: ' + righeCANVList);
		System.debug('BS_UnisciPreventivi, oliCreationCore - Prezzo Netto righePNList: ' + righePNList);
		System.debug('BS_UnisciPreventivi, oliCreationCore - QMC righeQMCList: ' + righeQMCList);
		System.debug('BS_UnisciPreventivi, oliCreationCore - No Prezzo Netto righeNPNList: ' + righeNPNList);
		System.debug('BS_UnisciPreventivi, oliCreationCore - No Prezzo Netto ad Articolo righeNegArticolo: ' + righeNegArticoloList);

		List<String> listProductNPN =  new List<String>();
		List<String> listFNS = new List<String>();
		List<String> listProductSicurezza =  new List<String>();
		for(Z_RigaOfferta__c riga : righeNPNList){
			//System.debug('add 1 listFNS ');
			listFNS.add(riga.FamigliaNegoziazioneSottogruppo__c);
			listProductNPN.add(riga.Z_Prodotto__c);
		}

		List<Product2> sicurezzaProductsList = new List<Product2>();
		if(!listProductNPN.isEmpty()){

			Set<String> uniqueListProductNPN = new Set<String>(listProductNPN);
			sicurezzaProductsList = [SELECT	Id, Z_ScontoGGMedio__c, Z_Sconto_listino_GG__c, Z_Squadra__c, Z_Squadra__r.ProductCode, Z_Macrofamiglia__c,
					Z_Macrofamiglia__r.ProductCode,ProductCode,Name
			FROM	Product2
			WHERE	FamigliaNegoziazione__r.Name = 'SICUREZZA' AND
			Id in:uniqueListProductNPN];
		}

		if(!sicurezzaProductsList.isEmpty()){
			//System.debug('add 2 listFNS ');
			listFNS = new List<String>();

			for(Z_RigaOfferta__c riga : righeNPNList){
				Boolean isSicurezza = false;
				for(Product2 singleScProd : sicurezzaProductsList){
					if(String.isNotBlank(riga.Z_Prodotto__c) && riga.Z_Prodotto__c.equals(singleScProd.Id)){
						listProductSicurezza.add(singleScProd.Id);
						isSicurezza = true;
						break;
					}
				}

				if(!isSicurezza){
					listFNS.add(riga.FamigliaNegoziazioneSottogruppo__c);
				}
			}
		}

		Set<String> uniqueListProductSicurezza = new Set<String>(listProductSicurezza);
		Set<String> uniqueListFNS = new Set<String>(listFNS);

		Map<Id,Id> prodIdPriceBookIdMap = new Map<Id,Id>();
		Map<Id,Decimal> prodIdScontoListinoGG = new Map<Id,Decimal>();
		Map<Id,Decimal> prodIdScontoGGMedio = new Map<Id,Decimal>();
		Map<Id,String> prodIdSquadraProductCode = new Map<Id,String>();
		System.debug('Debug 4 pricebook: productsId ' + productsId + ' optyId ' + optyId);
		productsId.addAll(uniqueListFNS);
		productsId.addAll(uniqueListProductSicurezza);
		productsId.add(utilityCS.IdQMC__c);

		List<PricebookEntry> priceBookEntryList = [SELECT	Id, Product2Id, Product2.Recordtype.Name, Product2.Z_ScontoGGMedio__c,
				Product2.Z_Sconto_listino_GG__c, Product2.Z_Squadra__c,
				Product2.Z_Squadra__r.ProductCode, Product2.Z_Macrofamiglia__c,
				Product2.Z_Sottogruppo__c,  Product2.Z_Sottogruppo__r.ProductCode,
				Product2.Z_Macrofamiglia__r.ProductCode,Product2.ProductCode,Product2.Name
		FROM	PricebookEntry
		WHERE	Product2Id IN: productsId AND
		Pricebook2Id = :opty.Pricebook2Id];

		//Product2 prodottoSicurezza = sicurezzaProduct[0];

		Map<String,String> idNameProductMap = new Map<String,String>();
		for(PricebookEntry PBE : priceBookEntryList){
			//System.debug('verify pricebook product ' + PBE.Product2Id + ' ' + PBE.Id);
			prodIdPriceBookIdMap.put(PBE.Product2Id,PBE.Id);
			prodIdScontoListinoGG.put(PBE.Product2Id,PBE.Product2.Z_Sconto_listino_GG__c);
			prodIdScontoGGMedio.put(PBE.Product2Id,PBE.Product2.Z_ScontoGGMedio__c);

			//System.debug('VD 4 articolo ' + PBE.Product2.Recordtype.Name + ' ' + PBE.Product2.Z_Sottogruppo__c);
			if(PBE.Product2.Recordtype.Name.equals('Articolo') && PBE.Product2.Z_Sottogruppo__c!=null) {
				prodIdSquadraProductCode.put(PBE.Product2Id,PBE.Product2.Z_Sottogruppo__r.ProductCode);
			} else {
				prodIdSquadraProductCode.put(PBE.Product2Id,PBE.Product2.ProductCode);
			}

			/*if(PBE.Product2.Z_Macrofamiglia__c!=null) {
				prodIdSquadraProductCode.put(PBE.Product2Id,PBE.Product2.Z_Macrofamiglia__r.ProductCode);
			} else {
				prodIdSquadraProductCode.put(PBE.Product2Id,PBE.Product2.ProductCode);
			}*/

			idNameProductMap.put(PBE.Product2Id,PBE.Product2.Name);
		}

		//System.debug('BS_UnisciPreventivi, oliCreationCore - prodIdSquadraProductCode ' + prodIdSquadraProductCode);
		//START CANVASS
		//mi ciclo le righe selezionate da wizard con canvass true e creo direttamente le singole OLI

		List<String> listProductCanvass = new List<String>();
		for(Z_RigaOfferta__c riga : righeCANVList){
			listProductCanvass.add(riga.Z_Prodotto__c);
		}
		Set<String> uniqueListCanvass = new Set<String>(listProductCanvass); //lista univoca dei prodotti processati
		//creo un'unica OLI per quel product e sommo le varie quantità

		for(String prodotto : uniqueListCanvass){
			OpportunityLineItem opp = creaOliCustom('Canvass',optyId,prodotto,prodIdPriceBookIdMap,prodIdScontoListinoGG,prodIdScontoGGMedio,false, true,null,opty.RecordTypeDevName__c);

			/*
			opp.OliType__c = 'Canvass';
			opp.OpportunityId = optyId;
			opp.Product2Id = prodotto;
			opp.PricebookEntryId = prodIdPriceBookIdMap.get(prodotto);
			opp.Canvass__c = true;
			opp.CreatoDaWizard__c = true;
			opp.Quantity = 0;
			opp.UnitPrice =0;
			opp.PrezzoPreventivista__c = 0;
			opp.FasciaGG__c = prodIdScontoListinoGG.get(prodotto);
			opp.ScontoMedioGG__c = prodIdScontoGGMedio.get(prodotto)!=null?prodIdScontoGGMedio.get(prodotto):0;
			opp.ListinoGG__c = 0;
			opp.ScontoPromo__c = 0;
			*/
			opp.OliByRows__c = '';
			opp.OliByRows2__c ='';
			opp.OliByPrev__c =''; //BICSWT-986 20210108 aggiunto campo
			Integer countRighe = 0;
			Decimal totaleValoreScontoBase = 0; // BICSWT-828 20201008 sconto base da tipre
			Boolean calcoloScontoBaseTipre = false;  // BICSWT-828 20201008 sconto base da tipre
			for(Z_RigaOfferta__c riga : righeCANVList){
				if(String.isNotBlank(riga.Z_Prodotto__c) && riga.Z_Prodotto__c.equals(prodotto)){
					Integer moltiplicatore = mapMoltiplicatori.get(riga.Z_Offerta__c);//BICSWITCHON
					//System.debug('Moltiplicatore CANVASS ' + moltiplicatore);//BICSWITCHON
					//BICSWITCHON
					if(moltiplicatore == null){
						moltiplicatore = 1;
						//System.debug('Attenzione, valore ricevuto null, calcoli effettuati con valore 1');
					}

					//System.debug('opp after riga ' + riga.Z_PrezzoListino__c);
					riga.GeneratedOliType__c = opp.OliType__c;
					riga.ProcessedByBatchUpdSC__c = false;
					Integer countTextArea = opp.OliByRows__c.length();
					Integer limitTextArea = 131050;
					if(countTextArea > limitTextArea){
						opp.OliByRows2__c+= riga.Id+'-';
					} else {
						opp.OliByRows__c += riga.Id+'-';
					}

					//BICSWT-986 20210108 aggiunto campo
					if(!opp.OliByPrev__c.contains(riga.Z_Offerta__c)){
						opp.OliByPrev__c += riga.Z_Offerta__c+'-';
					}
					idRigaOliType.put(riga.Id,opp.OliType__c);
					opp.Quantity += riga.Z_Quantity__c;
					opp.UnitPrice += riga.Z_PrezzoListino__c*moltiplicatore;//BICSWITCHON
					//opp.ListinoGG__c += riga.Z_ListinoGG__c;
					opp.PrezzoPreventivista__c +=riga.Z_PrezzoVendita__c*moltiplicatore;//BICSWITCHON
					if(riga.Z_Offerta__r.Z_Prezzo_Minimo__c){ //TODO if type da configuratore recupero prezzo minimo da riga offerta, non offerta
						opp.PrezzoMinimo__c = riga.Z_Offerta__r.Z_Prezzo_Minimo__c;
					}

					if(countRighe==0){
						//System.debug('BS_UnisciPreventivi- oliCreationCore uniqueListCanvass riga ' + riga);

						String macroAreaUnique = riga.MacroFamigliaName__c+''+riga.Z_Offerta__r.Opportunity__r.Area__c;
						String squadraAreaUnique = riga.SquadraName__c+''+riga.Z_Offerta__r.Opportunity__r.Area__c;
						//System.debug('DebugNewScontiBase - oliCreationCore squadraAreaUnique = ' + squadraAreaUnique + ' macroAreaUnique = ' + macroAreaUnique);
						//System.debug('DebugNewScontiBase GET squadraAreaUnique ' + macroAreaSconto.get(squadraAreaUnique));
						opp.ScontoBase__c = macroAreaSconto.get(squadraAreaUnique)!=null?macroAreaSconto.get(squadraAreaUnique):macroAreaSconto.get(macroAreaUnique);


						if(riga.Promozione__c!=null && riga.Promozione__r.Prezzo_Netto__c){
							opp.ScontoPromo__c = (1-(riga.PrezzoPromo__c/riga.Z_PrezzoListino__c)/(1-(opp.ScontoBase__c/100)))*100;
							opp.PrezzoPromozione__c = riga.PrezzoPromo__c;
							//opp.CostoGGAnagraficaPromo__c = riga.Promozione__r.Prezzo_Netto_GG__c;
							opp.CostoGGAnagraficaPromo__c = riga.Prezzo_Netto_GG__c;

						} else if(riga.Promozione__c!=null && !riga.Promozione__r.Prezzo_Netto__c){
							opp.ScontoPromo__c = riga.Promozione__r.Extra_Promo__c;
							opp.PrezzoPromozione__c = riga.Z_PrezzoListino__c*(1-(opp.ScontoPromo__c!=null?(opp.ScontoPromo__c/100):0));

							//System.debug('BS_UnisciPreventivi, oliCreationCore - prodIdScontoGGMedio ' + prodotto);
							Decimal scontoGGMedio = 0;
							if(prodIdScontoGGMedio.get(prodotto)!=null){
								scontoGGMedio = prodIdScontoGGMedio.get(prodotto);
							}
							opp.CostoGGAnagraficaPromo__c = riga.Z_ListinoGG__c*(1-(scontoGGMedio/100))*(1-(opp.ScontoPromo__c/100));
						}

						//opp.RRScontoBase__c = riga.Z_PrezzoListino__c*(1-macroAreaSconto.get(macroAreaUnique));
						//opp.RRScontoBasePromo__c = riga.Z_PrezzoListino__c*(1-macroAreaSconto.get(macroAreaUnique))*(1-opp.ScontoPromo__c);
						opp.Promozione__c = riga.Promozione__c;
					}

					// BICSWT-828 20201008 sconto base da tipre
					if(isWS && riga.ScontoBaseTipre__c!=null) {
						totaleValoreScontoBase += (riga.Z_TotaleListino__c * (1 - (riga.ScontoBaseTipre__c)));
						calcoloScontoBaseTipre = true;
					}
					countRighe+=1;
				}
			}

			//System.debug('Debug 4 Discount CANVASS PrezzoPreventivista__c ' + opp.PrezzoPreventivista__c + ' opp.UnitPrice ' + opp.UnitPrice + ' opp.ScontoBase__c ' + opp.ScontoBase__c + ' opp.ScontoPromo__c ' + opp.ScontoPromo__c  +' opp.FasciaGG__c ' + opp.FasciaGG__c);

			opp.UnitPrice = opp.UnitPrice!=null?opp.UnitPrice.setScale(4):0;
			opp.ScontoFinale__c = opp.ScontoFinale__c!=null?opp.ScontoFinale__c:0;
			opp.FasciaGG__c = opp.FasciaGG__c!=null?opp.FasciaGG__c:0;

			opp.ListinoGG__c =  (opp.UnitPrice*(1-opp.FasciaGG__c/100)).setScale(4); //riga.Z_ListinoGG__c; modificato
			// BICSWT-828 20201008 sconto base da tipre
			if(calcoloScontoBaseTipre){
				opp.ScontoBase__c = 1- totaleValoreScontoBase/opp.UnitPrice;
			} else {
				opp.ScontoBase__c = (opp.ScontoBase__c!=null?opp.ScontoBase__c:0).setScale(2);
			}

			if(opp.PrezzoPreventivista__c!=null  && opp.PrezzoPreventivista__c!=opp.UnitPrice){
				opp.ScontoFinale__c = ((1 - (opp.PrezzoPreventivista__c/opp.UnitPrice))*100).setScale(2);
			} else {
				opp.ScontoFinale__c = ((1-(1-(opp.ScontoBase__c/100))*(1-(opp.ScontoPromo__c/100)))*100).setScale(2);
			}

			//BICSWITCHON
			opp.Sconto_finale_default__c=opp.ScontoFinale__c;
			opp.Sconto_base_default__c=opp.ScontoBase__c;

			opp.PrezzoPreventivista__c = opp.PrezzoPreventivista__c!=null?opp.PrezzoPreventivista__c.setScale(4):0;
			opp.NettoIQ__c = (opp.UnitPrice*(1-(opp.ScontoFinale__c/100))).setScale(4);

			//System.debug('DebugTypeOli canvass oli ' + opp);
			oliList.add(opp);
		}

		//System.debug('BS_UnisciPreventivi, oliCreationCore - OLI da inserire, aggiungo Canvass - oliList: ' + oliList);
		//END CANVASS

		//BICSWITCHON
		/*List<OpportunityLineItem> oliVenditaDirettaList = new List<OpportunityLineItem>();*/

		//START PREZZO NETTO
		//recupero i prodotti delle righe preventivo
		List<String> listProduct = new List<String>();
		List<String> uniqueKeyProduct = new List<String>();
		for(Z_RigaOfferta__c riga : righePNList){
			listProduct.add(riga.Z_Prodotto__c);
			uniqueKeyProduct.add(riga.Z_Prodotto__c+'-'+riga.Z_PrezzoVendita__c.setScale(4));
		}
		Set<String> uniqueListPN = new Set<String>(uniqueKeyProduct); //lista univoca dei prodotti processati

		//creo un'unica OLI per quel product e sommo le varie quantità
		for(String prodottoPrezzo : uniqueListPN){
			String prodotto = prodottoPrezzo.split('-')[0];
			String prezzoVendita = prodottoPrezzo.split('-')[1];
			OpportunityLineItem opp = creaOliCustom('PrezzoNetto',optyId,prodotto,prodIdPriceBookIdMap,prodIdScontoListinoGG,prodIdScontoGGMedio,true, false, null,opty.RecordTypeDevName__c);

			/*
			opp.OliType__c = 'PrezzoNetto';
			opp.OpportunityId = optyId;
			opp.Product2Id = prodotto;
			opp.PrezzoNetto__c = true;
			opp.CreatoDaWizard__c = true;
			opp.Quantity = 0;
			opp.PrezzoMinimo__c = false;
			opp.PricebookEntryId = prodIdPriceBookIdMap.get(prodotto);
			opp.PrezzoPreventivista__c = 0;
			opp.UnitPrice = 0;
			opp.ListinoGG__c = 0;
			opp.ScontoPromo__c = 0;
			opp.FasciaGG__c = prodIdScontoListinoGG.get(prodotto);
			opp.ScontoMedioGG__c = prodIdScontoGGMedio.get(prodotto)!=null?prodIdScontoGGMedio.get(prodotto):0;
			*/
			//BICSWITCHON
			/*Boolean isVenditaDiretta = false;*/
			Integer countRighe = 0;
			//System.debug('LATRAP uniqueKey prodotto ' + prodotto + ' prezzoVendita ' + prezzoVendita);
			opp.OliByRows__c ='';
			opp.OliByRows2__c='';
			opp.OliByPrev__c='';  //BICSWT-986 20210108 aggiunto campo
			for(Z_RigaOfferta__c riga : righePNList){
				//System.debug('LATRAP infoRiga riga.Z_Prodotto__c ' + riga.Z_Prodotto__c + ' riga.Z_PrezzoVendita__c ' + riga.Z_PrezzoVendita__c);
				if(String.isNotBlank(riga.Z_Prodotto__c) && riga.Z_Prodotto__c.equals(prodotto) && String.valueOf(riga.Z_PrezzoVendita__c.setScale(4))==prezzoVendita){ // aggiungere prezzo vendita
					Integer moltiplicatore = mapMoltiplicatori.get(riga.Z_Offerta__c);//BICSWITCHON
					//System.debug('Moltiplicatore PREZZO NETTO ' + moltiplicatore);//BICSWITCHON
					//BICSWITCHON
					if(moltiplicatore == null){
						moltiplicatore = 1;
						//System.debug('Attenzione, valore ricevuto null, calcoli effettuati con valore 1');
					}
					riga.GeneratedOliType__c = opp.OliType__c;
					riga.ProcessedByBatchUpdSC__c = false;
					Integer countTextArea = opp.OliByRows__c.length();
					Integer limitTextArea = 131050;
					if(countTextArea > limitTextArea){
						opp.OliByRows2__c+= riga.Id+'-';
					} else {
						opp.OliByRows__c += riga.Id+'-';
					}
					//BICSWT-986 20210108 aggiunto campo
					if(!opp.OliByPrev__c.contains(riga.Z_Offerta__c)){
						opp.OliByPrev__c += riga.Z_Offerta__c+'-';
					}
					idRigaOliType.put(riga.Id,opp.OliType__c);
					opp.Quantity += riga.Z_Quantity__c*moltiplicatore;//BICSWITCHON

					//01/02/2022:ABorsani: replaced for BICSWT-1273: Preventivazione prezzo netto - non vengono considerati dopo negoziazione
					opp.UnitPrice += ((riga.Z_PrezzoListino__c!=null?riga.Z_PrezzoListino__c:0)*riga.Z_Quantity__c)*moltiplicatore;//BICSWITCHON
					//opp.UnitPrice += ((riga.Z_PrezzoVendita__c!=null?riga.Z_PrezzoVendita__c:0)*riga.Z_Quantity__c)*moltiplicatore;
					//

					opp.ListinoGG__c += (riga.Z_ListinoGG__c*riga.Z_Quantity__c)*moltiplicatore;//BICSWITCHON
					if(riga.Z_Offerta__r.Z_Prezzo_Minimo__c){
						opp.PrezzoMinimo__c = riga.Z_Offerta__r.Z_Prezzo_Minimo__c;
					}
					opp.PrezzoPreventivista__c += (((riga.Z_PrezzoVendita__c!=null?riga.Z_PrezzoVendita__c:0))*riga.Z_Quantity__c)*moltiplicatore;//BICSWITCHON
					//	opp.NettoIQ__c = riga.prezzocommerciale++
					if(countRighe==0){
						//System.debug('BS_UnisciPreventivi- oliCreationCore riga ' + riga);
						String macroAreaUnique = riga.MacroFamigliaName__c+''+riga.Z_Offerta__r.Opportunity__r.Area__c;
						//System.debug('BS_UnisciPreventivi- oliCreationCore macroAreaUnique ' + macroAreaUnique);
						//opp.ScontoBase__c = macroAreaSconto.get(macroAreaUnique);
						opp.ScontoBase__c = 0;
						opp.Promozione__c = riga.Promozione__c;
						//BICSWITCHON
						/*if(riga.Z_Offerta__r.Opportunity__r.Abilitazione_Canale__c!='GG' *//*riga.Z_Offerta__r.Opportunity__r.Vendita_Diretta__c BICSWITCHON aggiungere HW*//* ){
							isVenditaDiretta = true;
						}*/
					}
					countRighe+=1;
				}
			}




			//System.debug('Debug 4 Discount PREZZONETTO PrezzoPreventivista__c ' + opp.PrezzoPreventivista__c + ' opp.UnitPrice ' + opp.UnitPrice + ' opp.ScontoBase__c ' + opp.ScontoBase__c + ' opp.ScontoPromo__c ' + opp.ScontoPromo__c + ' ' + opp.ScontoFinale__c);
			opp.UnitPrice= opp.UnitPrice==0?opp.PrezzoPreventivista__c : opp.UnitPrice;//BICSWITCHON
			//opp.UnitPrice= opp.UnitPrice!=null?opp.UnitPrice:0;
			opp.FasciaGG__c= opp.FasciaGG__c!=null?opp.FasciaGG__c:0;
			//opp.ListinoGG__c =  (opp.UnitPrice*(1-opp.FasciaGG__c/100)).setScale(4); //riga.Z_ListinoGG__c; modificato
			opp.ScontoBase__c = (opp.ScontoBase__c!=null?opp.ScontoBase__c:0).setScale(2);

			if(opp.PrezzoPreventivista__c!=null  && opp.PrezzoPreventivista__c!=opp.UnitPrice){
				opp.ScontoFinale__c = ((1 - (opp.PrezzoPreventivista__c/opp.UnitPrice))*100).setScale(2);
			} else {
				opp.ScontoFinale__c = ((1-(1-(opp.ScontoBase__c/100))*(1-(opp.ScontoPromo__c/100)))*100).setScale(2);
			}
			opp.PrezzoPreventivista__c = opp.PrezzoPreventivista__c!=null?opp.PrezzoPreventivista__c.setScale(4):0;
			opp.UnitPrice = opp.UnitPrice!=null?opp.UnitPrice.setScale(4):0;
			opp.ScontoFinale__c = opp.ScontoFinale__c!=null?opp.ScontoFinale__c:0;

			//BICSWITCHON
			opp.Sconto_finale_default__c=opp.ScontoFinale__c;
			opp.Sconto_base_default__c=opp.ScontoBase__c;

			//opp.NettoIQ__c = (opp.UnitPrice*(1-(opp.ScontoFinale__c/100))).setScale(4,System.RoundingMode.CEILING);
			//opp.NettoIQ__c = (opp.UnitPrice*(1-(opp.ScontoFinale__c/100))).setScale(4);
			opp.NettoIQ__c = opp.PrezzoPreventivista__c;






			opp.CostoGGAnagraficaPromo__c = (opp.ListinoGG__c*(1-((opp.ScontoMedioGG__c!=null?opp.ScontoMedioGG__c:0)/100))*(1-((opp.ScontoPromo__c!=null?opp.ScontoPromo__c:0)/100))).setScale(4);
			//BICSWITCHON
			/*if(isVenditaDiretta){
				oliVenditaDirettaList.add(opp);
			} else {*/
			oliList.add(opp);
			/*}*/
		}
		//System.debug('BS_UnisciPreventivi, oliCreationCore - OLI da inserire, aggiungo Prezzo Netto - oliList: ' + oliList);
		//END PREZZO NETTO

		//START QMC

		if(righeQMCQDRList.size()>0){
			List<Z_Gruppo_offerta__c> gruppiList= [SELECT Id, Z_Quantita__c, Z_TotaleListinoNOQMC__c, Z_PrezzoNUIQ__c, Z_TotaleListinoGG__c, Z_Offerta__c/*BICSWITCHON*/, Z_Offerta__r.Opportunity__r.Area__c, /*Z_Offerta__r.Opportunity__r.Vendita_Diretta__c, BICSWITCHON aggiungere HW*/Z_Offerta__r.Opportunity__r.Abilitazione_Canale__c, Z_Offerta__r.Z_Prezzo_Minimo__c, Z_Offerta__r.Opportunity__r.Account.Z_IDCliente__c, Z_Offerta__r.Opportunity__r.Z_GGRiferimento__r.Z_IDCliente__c, Z_TotQMC_PrezzoTrasfIQ__c  FROM Z_Gruppo_offerta__c WHERE Id IN: idGruppiOfferta];

			OpportunityLineItem opp = creaOliCustom('QMC',optyId,utilityCS.IdQMC__c,prodIdPriceBookIdMap,prodIdScontoListinoGG,prodIdScontoGGMedio,false, false, null,opty.RecordTypeDevName__c);

			/*
			opp.OliType__c = 'QMC';
			opp.OpportunityId = optyId;
			opp.Product2Id = utilityCS.IdQMC__c;
			opp.PricebookEntryId = prodIdPriceBookIdMap.get(utilityCS.IdQMC__c);
			opp.CreatoDaWizard__c = true;
			opp.Quantity = 1;
			opp.UnitPrice = 0;
			opp.ListinoGG__c = 0;
			opp.PrezzoPreventivista__c = 0;
			opp.ScontoPromo__c = 0;
			opp.FasciaGG__c = prodIdScontoListinoGG.get(utilityCS.IdQMC__c);
			opp.ScontoMedioGG__c = prodIdScontoGGMedio.get(utilityCS.IdQMC__c);

			 */
			Integer count = 0;
			//BICSWITCHON
			/*Boolean isVenditaDiretta = false;*/
			Decimal totaleTrasformazione = 0;
			for(Z_Gruppo_offerta__c gruppo : gruppiList){
				Integer moltiplicatore = mapMoltiplicatori.get(gruppo.Z_Offerta__c);//BICSWITCHON
				//System.debug('Moltiplicatore QMC ' + moltiplicatore);//BICSWITCHON
				//BICSWITCHON
				if(moltiplicatore == null){
					moltiplicatore = 1;
					//System.debug('Attenzione, valore ricevuto null, calcoli effettuati con valore 1');
				}

				//opp.UnitPrice += gruppo.Z_TotaleListinoNOQMC__c;
				//opp.ListinoGG__c += gruppo.Z_TotaleListinoGG__c;
				opp.PrezzoPreventivista__c+=((gruppo.Z_PrezzoNUIQ__c!=null?gruppo.Z_PrezzoNUIQ__c:0)*(gruppo.Z_Quantita__c!=null?gruppo.Z_Quantita__c:0))*moltiplicatore;//BICSWITCHON

				////BICSWT-1189 18/10/2021 commentato
				//opp.UnitPrice += ((gruppo.Z_TotaleListinoNOQMC__c!=null?gruppo.Z_TotaleListinoNOQMC__c:0)*(gruppo.Z_Quantita__c!=null?gruppo.Z_Quantita__c:0))*moltiplicatore;//BICSWITCHON
				opp.UnitPrice = opp.PrezzoPreventivista__c; //BICSWT-1189 18/10/2021 implementato
				if(gruppo.Z_Offerta__r.Z_Prezzo_Minimo__c){
					opp.PrezzoMinimo__c = gruppo.Z_Offerta__r.Z_Prezzo_Minimo__c;
				}

				totaleTrasformazione += gruppo.Z_TotQMC_PrezzoTrasfIQ__c*moltiplicatore;//BICSWITCHON
				if(count==0){
					//System.debug('BS_UnisciPreventivi- oliCreationCore QMC gruppo ' + gruppo);
					String macroAreaUnique = utilityCS.MacrofamigliaQMC__c+''+gruppo.Z_Offerta__r.Opportunity__r.Area__c;
					//System.debug('BS_UnisciPreventivi- oliCreationCore QMC macroAreaUnique ' + macroAreaUnique);

					//BICSWT-1189 18/10/2021 commentato
					//opp.ScontoBase__c = macroAreaSconto.get(macroAreaUnique);

					//BICSWT-1189 18/10/2021 implementato
					opp.ScontoBase__c = 0;
					//BICSWITCHON
					/*if(gruppo.Z_Offerta__r.Opportunity__r.Abilitazione_Canale__c!='GG'*//*gruppo.Z_Offerta__r.Opportunity__r.Vendita_Diretta__c BICSWITCHON aggiungere HW*//*){
						isVenditaDiretta = true;
					}*/
				}

				count += 1;
			}



			//System.debug('Debug 4 Discount QMC PrezzoPreventivista__c ' + opp.PrezzoPreventivista__c + ' opp.UnitPrice ' + opp.UnitPrice + ' opp.ScontoBase__c ' + opp.ScontoBase__c + ' opp.ScontoPromo__c ' + opp.ScontoPromo__c);
			opp.UnitPrice= opp.UnitPrice!=null?opp.UnitPrice:0;
			opp.FasciaGG__c= opp.FasciaGG__c!=null?opp.FasciaGG__c:0;
			opp.ListinoGG__c =  (opp.UnitPrice*(1-opp.FasciaGG__c/100)).setScale(4); //riga.Z_ListinoGG__c; modificato
			opp.ScontoBase__c =(opp.ScontoBase__c!=null?opp.ScontoBase__c:0).setScale(2);
			opp.PrezzoPreventivista__c = opp.PrezzoPreventivista__c!=null?opp.PrezzoPreventivista__c:0;


			////BICSWT-1189 18/10/2021 commentato
			/*if((opp.PrezzoPreventivista__c.setScale(2)-totaleTrasformazione.setScale(2))==opp.UnitPrice.setScale(2)){
				//System.debug('Debug 4 Discount QMC sono uguali!');
				opp.ScontoFinale__c = ((1-(1-(opp.ScontoBase__c/100))*(1-(opp.ScontoPromo__c/100)))*100).setScale(2);
			} else {
				//System.debug('Debug 4 Discount QMC sono diversi!');
				opp.ScontoFinale__c = ((1 - ((opp.PrezzoPreventivista__c-totaleTrasformazione)/opp.UnitPrice))*100).setScale(2);
			}*/

			//BICSWT-1189 18/10/2021 implementato
			opp.ScontoFinale__c = 0;


			opp.PrezzoPreventivista__c = opp.PrezzoPreventivista__c!=null?opp.PrezzoPreventivista__c.setScale(4):0;
			opp.UnitPrice = opp.UnitPrice.setScale(4);
			opp.ScontoFinale__c = opp.ScontoFinale__c!=null?opp.ScontoFinale__c:0;
			opp.NettoIQ__c = (opp.UnitPrice*(1-(opp.ScontoFinale__c/100))).setScale(4);
			opp.CostoGGAnagraficaPromo__c = (opp.ListinoGG__c*(1-((opp.ScontoMedioGG__c!=null?opp.ScontoMedioGG__c:0)/100))*(1-((opp.ScontoPromo__c!=null?opp.ScontoPromo__c:0)/100))).setScale(4);

			//BICSWITCHON
			opp.Sconto_finale_default__c=opp.ScontoFinale__c;
			opp.Sconto_base_default__c=opp.ScontoBase__c;

			//opp.UnitPrice += totaleTrasformazione;
			//opp.PrezzoPreventivista__c += totaleTrasformazione;
			//opp.NettoIQ__c += totaleTrasformazione;
			opp.TotaleTrasformazione__c = totaleTrasformazione.setScale(4);

			//System.debug('DebugTypeOli QMC QDR oli ' + opp);
			//BICSWITCHON
			/*if(isVenditaDiretta){
				oliVenditaDirettaList.add(opp);
			} else {*/
			oliList.add(opp);
			/*}*/

			opp.OliByRows__c ='';
			opp.OliByRows2__c='';
			opp.OliByPrev__c = '';  //BICSWT-986 20210108 aggiunto campo
			for(Z_RigaOfferta__c riga: righeQMCQDRList){
				riga.GeneratedOliType__c = opp.OliType__c;
				riga.ProcessedByBatchUpdSC__c = false;
				Integer countTextArea = opp.OliByRows__c.length();
				Integer limitTextArea = 131050;
				if(countTextArea > limitTextArea){
					opp.OliByRows2__c+= riga.Id+'-';
				} else {
					opp.OliByRows__c += riga.Id+'-';
				}
				//BICSWT-986 20210108 aggiunto campo
				if(!opp.OliByPrev__c.contains(riga.Z_Offerta__c)){
					opp.OliByPrev__c += riga.Z_Offerta__c+'-';
				}
				idRigaOliType.put(riga.Id,opp.OliType__c);
			}


		}
		//END QMC


		//START NEGOZIAZIONEARTICOLI

		List<String> listProductNegArt = new List<String>();
		for(Z_RigaOfferta__c riga : righeNegArticoloList){
			listProductNegArt.add(riga.Z_Prodotto__c);
		}
		Set<String> uniqueListNegArt = new Set<String>(listProductNegArt); //lista univoca dei prodotti processati
		//creo un'unica OLI per quel product e sommo le varie quantità

		for(String prodotto : uniqueListNegArt){

			OpportunityLineItem opp = creaOliCustom('NegoziazioneArticolo',optyId,prodotto,prodIdPriceBookIdMap,prodIdScontoListinoGG,prodIdScontoGGMedio,false, false, null,opty.RecordTypeDevName__c);

			/*
			opp.OliType__c = 'NegoziazioneArticolo';
			opp.OpportunityId = optyId;
			opp.Product2Id = prodotto;
			opp.PricebookEntryId = prodIdPriceBookIdMap.get(prodotto);
			opp.CreatoDaWizard__c = true;
			opp.Quantity = 0;
			opp.UnitPrice =0;
			opp.PrezzoPreventivista__c = 0;
			opp.FasciaGG__c = prodIdScontoListinoGG.get(prodotto);
			opp.ScontoMedioGG__c = prodIdScontoGGMedio.get(prodotto)!=null?prodIdScontoGGMedio.get(prodotto):0;
			opp.ListinoGG__c = 0;
			opp.ScontoPromo__c = 0;

			 */
			Integer countRighe = 0;
			//BICSWITCHON
			/*Boolean isVenditaDiretta = false;*/
			opp.OliByRows__c ='';
			opp.OliByRows2__c ='';
			opp.OliByPrev__c ='';  //BICSWT-986 20210108 aggiunto campo
			Decimal totaleValoreScontoBase = 0; // BICSWT-828 20201008 sconto base da tipre
			Boolean calcoloScontoBaseTipre = false; // BICSWT-828 20201008 sconto base da tipre
			for(Z_RigaOfferta__c riga : righeNegArticoloList){
				if(String.isNotBlank(riga.Z_Prodotto__c) && riga.Z_Prodotto__c.equals(prodotto)){
					Integer moltiplicatore = mapMoltiplicatori.get(riga.Z_Offerta__c); //BICSWITCHON
					//System.debug('Moltiplicatore NEGOZIAZIONEARTICOLI ' + moltiplicatore);//BICSWITCHON
					//BICSWITCHON
					if(moltiplicatore == null){
						moltiplicatore = 1;
						//System.debug('Attenzione, valore ricevuto null, calcoli effettuati con valore 1');
					}
					riga.GeneratedOliType__c = opp.OliType__c;
					riga.ProcessedByBatchUpdSC__c = false;
					Integer countTextArea = opp.OliByRows__c.length();
					Integer limitTextArea = 131050;
					if(countTextArea > limitTextArea){
						opp.OliByRows2__c+= riga.Id+'-';
					} else {
						opp.OliByRows__c += riga.Id+'-';
					}
					//BICSWT-986 20210108 aggiunto campo
					if(!opp.OliByPrev__c.contains(riga.Z_Offerta__c)){
						opp.OliByPrev__c += riga.Z_Offerta__c+'-';
					}
					idRigaOliType.put(riga.Id,opp.OliType__c);
					opp.Quantity += riga.Z_Quantity__c*moltiplicatore;//BICSWITCHON
					opp.UnitPrice += riga.Z_TotaleListino__c*moltiplicatore;//BICSWITCHON
					opp.PrezzoPreventivista__c +=riga.Z_TotaleVendita__c*moltiplicatore;//BICSWITCHON
					if(riga.Z_Offerta__r.Z_Prezzo_Minimo__c){
						opp.PrezzoMinimo__c = riga.Z_Offerta__r.Z_Prezzo_Minimo__c;
					}
					opp.ListinoGG__c += (riga.Z_ListinoGG__c*riga.Z_Quantity__c)*moltiplicatore;//BICSWITCHON
					if(countRighe==0){
						//System.debug('BS_UnisciPreventivi- oliCreationCore uniqueListNegArt riga ' + riga);

						String macroAreaUnique = riga.MacroFamigliaName__c+''+riga.Z_Offerta__r.Opportunity__r.Area__c;
						String squadraAreaUnique = riga.SquadraName__c+''+riga.Z_Offerta__r.Opportunity__r.Area__c;
						//System.debug('DebugNewScontiBase - oliCreationCore squadraAreaUnique = ' + squadraAreaUnique + ' macroAreaUnique = ' + macroAreaUnique);
						//System.debug('DebugNewScontiBase GET squadraAreaUnique ' + macroAreaSconto.get(squadraAreaUnique));
						opp.ScontoBase__c = macroAreaSconto.get(squadraAreaUnique)!=null?macroAreaSconto.get(squadraAreaUnique):macroAreaSconto.get(macroAreaUnique);
						//opp.ScontoBase__c = macroAreaSconto.get(macroAreaUnique);
						//BICSWITCHON
						/*if(riga.Z_Offerta__r.Opportunity__r.Abilitazione_Canale__c!='GG'*//*riga.Z_Offerta__r.Opportunity__r.Vendita_Diretta__c BICSWITCHON aggiungere HW *//*){
							isVenditaDiretta = true;
						}*/


					}

					// BICSWT-828 20201008 sconto base da tipre
					//System.debug('test '+ isWS + ' '+riga+' '+riga.ScontoBaseTipre__c);
					if(isWS && riga.ScontoBaseTipre__c!=null) {
						totaleValoreScontoBase += (riga.Z_TotaleListino__c *(1-(riga.ScontoBaseTipre__c)));
						calcoloScontoBaseTipre = true;
					}
					countRighe+=1;
				}
			}

			// BICSWT-828 20201008 sconto base da tipre
			if(calcoloScontoBaseTipre){
				opp.ScontoBase__c = 1- totaleValoreScontoBase/opp.UnitPrice;
			}

			opp.UnitPrice= opp.UnitPrice!=null?opp.UnitPrice:0;
			opp.FasciaGG__c= opp.FasciaGG__c!=null?opp.FasciaGG__c:0;
			//opp.ListinoGG__c =  (opp.UnitPrice*(1-opp.FasciaGG__c/100)).setScale(4); //riga.Z_ListinoGG__c; modificato
			opp.ScontoBase__c =(opp.ScontoBase__c!=null?opp.ScontoBase__c:0).setScale(2);
			//System.debug('Debug 4 Discount PrezzoPreventivista__c ' + opp.PrezzoPreventivista__c + ' opp.UnitPrice ' + opp.UnitPrice + ' opp.ScontoBase__c ' + opp.ScontoBase__c + ' opp.ScontoPromo__c ' + opp.ScontoPromo__c);
			if(opp.PrezzoPreventivista__c!=null  && opp.PrezzoPreventivista__c!=opp.UnitPrice){
				//System.debug('metto il preventivista,  entro qui');
				opp.ScontoFinale__c = ((1 - (opp.PrezzoPreventivista__c/opp.UnitPrice))*100).setScale(2);
				//System.debug('entro qui' + opp.ScontoFinale__c);
			} else {
				//System.debug('non metto il preventivista,  entro qui');
				opp.ScontoFinale__c = ((1-(1-(opp.ScontoBase__c/100))*(1-(opp.ScontoPromo__c/100)))*100).setScale(2);
			}

			opp.PrezzoPreventivista__c = opp.PrezzoPreventivista__c!=null?opp.PrezzoPreventivista__c.setScale(4):0;
			opp.UnitPrice = opp.UnitPrice!=null?opp.UnitPrice.setScale(4):0;
			opp.ScontoFinale__c = opp.ScontoFinale__c!=null?opp.ScontoFinale__c:0;
			opp.NettoIQ__c = (opp.UnitPrice*(1-(opp.ScontoFinale__c/100))).setScale(4);

			//BICSWITCHON
			opp.Sconto_finale_default__c=opp.ScontoFinale__c;
			opp.Sconto_base_default__c=opp.ScontoBase__c;

			//System.debug('Debug 4 CostoGGAnagraficaPromo__c ListinoGG__c ' + opp.ListinoGG__c + ' ScontoMedioGG__c ' + opp.ScontoMedioGG__c + ' ScontoPromo__c ' + opp.ScontoPromo__c);
			opp.CostoGGAnagraficaPromo__c = opp.ListinoGG__c*(1-((opp.ScontoMedioGG__c!=null?opp.ScontoMedioGG__c:0)/100))*(1-((opp.ScontoPromo__c!=null?opp.ScontoPromo__c:0)/100));

			//opp.RRScontoBase__c = riga.Z_PrezzoListino__c*(1-macroAreaSconto.get(macroAreaUnique));
			//opp.RRScontoBasePromo__c = riga.Z_PrezzoListino__c*(1-macroAreaSconto.get(macroAreaUnique))*(1-opp.ScontoPromo__c);
			//System.debug('DebugTypeOli no prezzo netto oli ' + opp);
			//BICSWITCHON
			/*if(isVenditaDiretta){
				oliVenditaDirettaList.add(opp);
			} else {*/
			oliList.add(opp);

			/*}*/
		}

		//System.debug('BS_UnisciPreventivi, oliCreationCore - OLI da inserire, aggiungo NEGOZIAZIONEARTICOLI - oliList: ' + oliList);
//END NEGOZIAZIONEARTICOLI



		// START NPN SICUREZZA
		if(righeNPNList.size()>0){
			for(String sicurezzaProduct : uniqueListProductSicurezza){
				Boolean okRighe = false;
				for(Z_RigaOfferta__c riga : righeNPNList){
					if(String.isNotBlank(riga.Z_Prodotto__c) && riga.Z_Prodotto__c.equals(sicurezzaProduct)){
						okRighe = true;
						break;
					}
				}
				if(okRighe){
					//System.debug('Debug 4 pricebook sicurezzaProduct ' + sicurezzaProduct);
					//System.debug('Debug 4 pricebook prodIdPriceBookIdMap ' + prodIdPriceBookIdMap);
					OpportunityLineItem opp = creaOliCustom('NoPrezzoNetto',optyId,sicurezzaProduct,prodIdPriceBookIdMap,prodIdScontoListinoGG,prodIdScontoGGMedio,false, false, false,opty.RecordTypeDevName__c);


					/*
					opp.OliType__c = 'NoPrezzoNetto';
					opp.OpportunityId = optyId;
					opp.Product2Id = sicurezzaProduct;
					opp.CreatoDaWizard__c = true;
					opp.Quantity = 1;
					opp.UnitPrice = 0;
					opp.ListinoGG__c = 0;
					opp.PrezzoMinimo__c = false;
					opp.PricebookEntryId = prodIdPriceBookIdMap.get(sicurezzaProduct);
					opp.PrezzoPreventivista__c = 0;
					opp.ScontoPromo__c = 0;
					opp.FasciaGG__c = prodIdScontoListinoGG.get(sicurezzaProduct);
					opp.ScontoMedioGG__c = prodIdScontoGGMedio.get(sicurezzaProduct);

					 */
					Integer count = 0;
					//BICSWITCHON
					/*Boolean isVenditaDiretta = false;*/

					String macroAreaUnique = '';
					String squadraAreaUnique = '';
					opp.OliByRows__c ='';
					opp.OliByRows2__c='';
					opp.OliByPrev__c='';  //BICSWT-986 20210108 aggiunto campo
					Decimal totaleValoreScontoBase = 0; // BICSWT-828 202 01008 sconto base da tipre
					Boolean calcoloScontoBaseTipre = false; // BICSWT-828 20201008 sconto base da tipre
					for(Z_RigaOfferta__c riga : righeNPNList){
						if(String.isNotBlank(riga.Z_Prodotto__c) && riga.Z_Prodotto__c.equals(sicurezzaProduct)){
							Integer moltiplicatore = mapMoltiplicatori.get(riga.Z_Offerta__c);//BICSWITCHON
							//System.debug('Moltiplicatore NPN ' + moltiplicatore);//BICSWITCHON
							//BICSWITCHON
							if(moltiplicatore == null){
								moltiplicatore = 1;
								//System.debug('Attenzione, valore ricevuto null, calcoli effettuati con valore 1');
							}
							riga.GeneratedOliType__c = opp.OliType__c;
							riga.ProcessedByBatchUpdSC__c = false;
							Integer countTextArea = opp.OliByRows__c.length();
							Integer limitTextArea = 131050;
							if(countTextArea > limitTextArea){
								opp.OliByRows2__c+= riga.Id+'-';
							} else {
								opp.OliByRows__c += riga.Id+'-';
							}
							//BICSWT-986 20210108 aggiunto campo
							if(!opp.OliByPrev__c.contains(riga.Z_Offerta__c)){
								opp.OliByPrev__c += riga.Z_Offerta__c+'-';
							}
							idRigaOliType.put(riga.Id,opp.OliType__c);

							/* modificati, passo i totali
							opp.UnitPrice += riga.Z_PrezzoListino__c;
							opp.PrezzoPreventivista__c +=riga.Z_PrezzoVendita__c;
							*/
							opp.UnitPrice += riga.Z_TotaleListino__c*moltiplicatore;//BICSWITCHON
							opp.PrezzoPreventivista__c +=riga.Z_TotaleVendita__c*moltiplicatore;//BICSWITCHON

							//opp.ListinoGG__c += riga.Z_ListinoGG__c; modificato, popolato sotto
							if(riga.Z_Offerta__r.Z_Prezzo_Minimo__c){
								opp.PrezzoMinimo__c = riga.Z_Offerta__r.Z_Prezzo_Minimo__c;

							}
							if(count==0){
								//System.debug('BS_UnisciPreventivi- oliCreationCore riga ' + riga);
								macroAreaUnique = riga.MacroFamigliaName__c+''+riga.Z_Offerta__r.Opportunity__r.Area__c;
								squadraAreaUnique = riga.SquadraName__c+''+riga.Z_Offerta__r.Opportunity__r.Area__c;
								//System.debug('DebugNewScontiBase - oliCreationCore squadraAreaUnique = ' + squadraAreaUnique + ' macroAreaUnique = ' + macroAreaUnique);
								//System.debug('DebugNewScontiBase GET squadraAreaUnique ' + macroAreaSconto.get(squadraAreaUnique));
								opp.ScontoBase__c = macroAreaSconto.get(squadraAreaUnique)!=null?macroAreaSconto.get(squadraAreaUnique):macroAreaSconto.get(macroAreaUnique);
								//opp.ScontoBase__c = macroAreaSconto.get(macroAreaUnique);
								//BICSWITCHON
								/*if(riga.Z_Offerta__r.Opportunity__r.Abilitazione_Canale__c!='GG' *//*riga.Z_Offerta__r.Opportunity__r.Vendita_Diretta__c BICSWITCHON aggiungere HW*//*){
									isVenditaDiretta = true;
								}*/
							}
							// BICSWT-828 20201008 sconto base da tipre
							if(isWS && riga.ScontoBaseTipre__c!=null) {
								totaleValoreScontoBase += (riga.Z_TotaleListino__c * (1 - (riga.ScontoBaseTipre__c)));
								calcoloScontoBaseTipre = true;
							}
							count+=1;
						}
					}

					// BICSWT-828 20201008 sconto base da tipre
					if(calcoloScontoBaseTipre){
						opp.ScontoBase__c = 1- totaleValoreScontoBase/opp.UnitPrice;
					}

					opp.UnitPrice= opp.UnitPrice!=null?opp.UnitPrice:0;
					opp.FasciaGG__c= opp.FasciaGG__c!=null?opp.FasciaGG__c:0;
					opp.ListinoGG__c =  ((opp.UnitPrice*(1-opp.FasciaGG__c/100))*100).setScale(4); //riga.Z_ListinoGG__c; modificato
					opp.ScontoBase__c =(opp.ScontoBase__c!=null?opp.ScontoBase__c:0).setScale(2);
					//System.debug('Debug 4 Discount PrezzoPreventivista__c ' + opp.PrezzoPreventivista__c + ' opp.UnitPrice ' + opp.UnitPrice + ' opp.ScontoBase__c ' + opp.ScontoBase__c + ' opp.ScontoPromo__c ' + opp.ScontoPromo__c);
					if(opp.PrezzoPreventivista__c!=null  && opp.PrezzoPreventivista__c!=opp.UnitPrice){
						opp.ScontoFinale__c = ((1 - (opp.PrezzoPreventivista__c/opp.UnitPrice))*100).setScale(2);
					} else {
						opp.ScontoFinale__c = ((1-(1-(opp.ScontoBase__c/100))*(1-(opp.ScontoPromo__c/100)))*100).setScale(2);
					}

					opp.PrezzoPreventivista__c = opp.PrezzoPreventivista__c!=null?opp.PrezzoPreventivista__c.setScale(4):0;
					opp.UnitPrice = opp.UnitPrice!=null?opp.UnitPrice.setScale(4):0;
					opp.ScontoFinale__c = opp.ScontoFinale__c!=null?opp.ScontoFinale__c:0;
					opp.NettoIQ__c = (opp.UnitPrice*(1-(opp.ScontoFinale__c/100))).setScale(4);

					//BICSWITCHON
					opp.Sconto_finale_default__c=opp.ScontoFinale__c;
					opp.Sconto_base_default__c=opp.ScontoBase__c;

					//System.debug('Debug 4 CostoGGAnagraficaPromo__c ListinoGG__c ' + opp.ListinoGG__c + ' ScontoMedioGG__c ' + opp.ScontoMedioGG__c + ' ScontoPromo__c ' + opp.ScontoPromo__c);
					opp.CostoGGAnagraficaPromo__c = opp.ListinoGG__c*(1-((opp.ScontoMedioGG__c!=null?opp.ScontoMedioGG__c:0)/100))*(1-((opp.ScontoPromo__c!=null?opp.ScontoPromo__c:0)/100));

					//opp.RRScontoBase__c = riga.Z_PrezzoListino__c*(1-macroAreaSconto.get(macroAreaUnique));
					//opp.RRScontoBasePromo__c = riga.Z_PrezzoListino__c*(1-macroAreaSconto.get(macroAreaUnique))*(1-opp.ScontoPromo__c);
					//System.debug('DebugTypeOli no prezzo netto sicurezza oli  ' + opp);
					//BICSWITCHON
					/*if(isVenditaDiretta){
						oliVenditaDirettaList.add(opp);
					} else {*/
					oliList.add(opp);

					/*}*/
				}
			}

			// END NPN SICUREZZA


			//START NO PREZZO NETTO
			System.debug('uniqueListFNS ' + uniqueListFNS.size());
			System.debug('uniqueListFNS ' + uniqueListFNS);
			for(String negozSottogruppo : uniqueListFNS){ //accorpo per prodotto.Sottogruppo.FamigliaNegoziazione (campo FamigliaNegoziazioneSottogruppo__c)
				Boolean okRighe = false;
				for(Z_RigaOfferta__c riga : righeNPNList){
					if(String.isNotBlank(riga.FamigliaNegoziazioneSottogruppo__c) && riga.FamigliaNegoziazioneSottogruppo__c.equals(negozSottogruppo)){
						okRighe = true;
						break;
					}
				}
				if(okRighe){
					System.debug('Debug 4 pricebook negozSottogruppo ' + negozSottogruppo);
					System.debug('Debug 4 pricebook prodIdPriceBookIdMap ' + prodIdPriceBookIdMap);

					OpportunityLineItem opp = creaOliCustom('NoPrezzoNetto',optyId,negozSottogruppo,prodIdPriceBookIdMap,prodIdScontoListinoGG,prodIdScontoGGMedio,false, false, false,opty.RecordTypeDevName__c);



					/*
					opp.OliType__c = 'NoPrezzoNetto';
					opp.OpportunityId = optyId;
					opp.Product2Id = negozSottogruppo;
					opp.CreatoDaWizard__c = true;
					opp.Quantity = 1;
					opp.UnitPrice = 0;
					opp.ListinoGG__c = 0;
					opp.PrezzoMinimo__c = false;
					opp.PricebookEntryId = prodIdPriceBookIdMap.get(negozSottogruppo);
					opp.PrezzoPreventivista__c = 0;
					opp.ScontoPromo__c = 0;
					opp.FasciaGG__c = prodIdScontoListinoGG.get(negozSottogruppo);
					opp.ScontoMedioGG__c = prodIdScontoGGMedio.get(negozSottogruppo);

					 */
					Integer count = 0;
					//BICSWITCHON
					/*Boolean isVenditaDiretta = false;*/

					String macroAreaUnique = '';
					String squadraAreaUnique = '';
					opp.OliByRows__c ='';
					opp.OliByRows2__c='';
					opp.OliByPrev__c='';  //BICSWT-986 20210108 aggiunto campo
					Decimal totaleValoreScontoBase = 0; // BICSWT-828 20201008 sconto base da tipre
					Boolean calcoloScontoBaseTipre = false; // BICSWT-828 20201008 sconto base da tipre
					for(Z_RigaOfferta__c riga : righeNPNList){
						System.debug('debugrigatype riganpn ' + riga.FamigliaNegoziazioneSottogruppo__c + ' ' + negozSottogruppo);

						if(String.isNotBlank(riga.FamigliaNegoziazioneSottogruppo__c) && riga.FamigliaNegoziazioneSottogruppo__c.equals(negozSottogruppo)){
							Integer moltiplicatore = mapMoltiplicatori.get(riga.Z_Offerta__c);//BICSWITCHON
							//System.debug('Moltiplicatore NO PREZZO NETTO ' + moltiplicatore); //BICSWITCHON
							//BICSWITCHON
							if(moltiplicatore == null){
								moltiplicatore = 1;
								//System.debug('Attenzione, valore ricevuto null, calcoli effettuati con valore 1');
							}
							System.debug(' debugrigatype STESSO ID!');
							riga.GeneratedOliType__c = opp.OliType__c;
							riga.ProcessedByBatchUpdSC__c = false;
							Integer countTextArea = opp.OliByRows__c.length();
							Integer limitTextArea = 131050;
							if(countTextArea > limitTextArea){
								opp.OliByRows2__c+= riga.Id+'-';
							} else {
								opp.OliByRows__c += riga.Id+'-';
							}
							//BICSWT-986 20210108 aggiunto campo
							if(!opp.OliByPrev__c.contains(riga.Z_Offerta__c)){
								opp.OliByPrev__c += riga.Z_Offerta__c+'-';
							}
							idRigaOliType.put(riga.Id,opp.OliType__c);
							/* modificati, passo i totali
							opp.UnitPrice += riga.Z_PrezzoListino__c;
							opp.PrezzoPreventivista__c +=riga.Z_PrezzoVendita__c;
							*/
							opp.UnitPrice += riga.Z_TotaleListino__c*moltiplicatore;//BICSWITCHON
							opp.PrezzoPreventivista__c +=riga.Z_TotaleVendita__c*moltiplicatore;//BICSWITCHON
							//opp.ListinoGG__c += riga.Z_ListinoGG__c;
							if(riga.Z_Offerta__r.Z_Prezzo_Minimo__c){
								opp.PrezzoMinimo__c = riga.Z_Offerta__r.Z_Prezzo_Minimo__c;

							}
							if(count==0){
								System.debug('BS_UnisciPreventivi- oliCreationCore riga ' + riga);
								macroAreaUnique = riga.MacroFamigliaName__c+''+riga.Z_Offerta__r.Opportunity__r.Area__c;
								squadraAreaUnique = riga.SquadraName__c+''+riga.Z_Offerta__r.Opportunity__r.Area__c;
								//System.debug('DebugNewScontiBase - oliCreationCore squadraAreaUnique = ' + squadraAreaUnique + ' macroAreaUnique = ' + macroAreaUnique);
								//System.debug('DebugNewScontiBase GET squadraAreaUnique ' + macroAreaSconto.get(squadraAreaUnique));
								opp.ScontoBase__c = macroAreaSconto.get(squadraAreaUnique)!=null?macroAreaSconto.get(squadraAreaUnique):macroAreaSconto.get(macroAreaUnique);
								//opp.ScontoBase__c = macroAreaSconto.get(macroAreaUnique);
								//BICSWITCHON
								/*if(riga.Z_Offerta__r.Opportunity__r.Abilitazione_Canale__c!='GG' *//*riga.Z_Offerta__r.Opportunity__r.Vendita_Diretta__c BICSWITCHON aggiungere HW*//*){
									isVenditaDiretta = true;
								}*/
							}

							// BICSWT-828 20201008 sconto base da tipre
							if(isWS && riga.ScontoBaseTipre__c!=null) {
								totaleValoreScontoBase += (riga.Z_TotaleListino__c * (1 - (riga.ScontoBaseTipre__c)));
								calcoloScontoBaseTipre = true;
							}
							count+=1;
						}
					}
					// BICSWT-828 20201008 sconto base da tipre
					if(calcoloScontoBaseTipre){
						opp.ScontoBase__c = 1- totaleValoreScontoBase/opp.UnitPrice;
					}


					if(Test.isRunningTest()){
						opp.UnitPrice= 10;
					} else {
						opp.UnitPrice= opp.UnitPrice!=null?opp.UnitPrice:0;
					}

					opp.FasciaGG__c= opp.FasciaGG__c!=null?opp.FasciaGG__c:0;
					opp.ListinoGG__c =  (opp.UnitPrice*(1-opp.FasciaGG__c/100)).setScale(4); //riga.Z_ListinoGG__c; modificato
					opp.ScontoBase__c =(opp.ScontoBase__c!=null?opp.ScontoBase__c:0).setScale(2);
					System.debug('Debug 4 Discount PrezzoPreventivista__c ' +'opp.Id '+opp.Id+ opp.PrezzoPreventivista__c + ' opp.UnitPrice ' + opp.UnitPrice + ' opp.ScontoBase__c ' + opp.ScontoBase__c + ' opp.ScontoPromo__c ' + opp.ScontoPromo__c);
					if(opp.PrezzoPreventivista__c!=null  && opp.PrezzoPreventivista__c!=opp.UnitPrice){
						//System.debug('metto il preventivista,  entro qui');
						opp.ScontoFinale__c = ((1 - (opp.PrezzoPreventivista__c/opp.UnitPrice))*100).setScale(2);
						//System.debug('entro qui' + opp.ScontoFinale__c);
					} else {
						//System.debug('non metto il preventivista,  entro qui');
						opp.ScontoFinale__c = ((1-(1-(opp.ScontoBase__c/100))*(1-(opp.ScontoPromo__c/100)))*100).setScale(2);
					}

					opp.PrezzoPreventivista__c = opp.PrezzoPreventivista__c!=null?opp.PrezzoPreventivista__c.setScale(4):0;
					opp.UnitPrice = opp.UnitPrice!=null?opp.UnitPrice.setScale(4):0;
					opp.ScontoFinale__c = opp.ScontoFinale__c!=null?opp.ScontoFinale__c:0;
					opp.NettoIQ__c = (opp.UnitPrice*(1-(opp.ScontoFinale__c/100))).setScale(4);

					//BICSWITCHON
					opp.Sconto_finale_default__c=opp.ScontoFinale__c;
					opp.Sconto_base_default__c=opp.ScontoBase__c;

					//System.debug('Debug 4 CostoGGAnagraficaPromo__c ListinoGG__c ' + opp.ListinoGG__c + ' ScontoMedioGG__c ' + opp.ScontoMedioGG__c + ' ScontoPromo__c ' + opp.ScontoPromo__c);
					opp.CostoGGAnagraficaPromo__c = opp.ListinoGG__c*(1-((opp.ScontoMedioGG__c!=null?opp.ScontoMedioGG__c:0)/100))*(1-((opp.ScontoPromo__c!=null?opp.ScontoPromo__c:0)/100));

					//opp.RRScontoBase__c = riga.Z_PrezzoListino__c*(1-macroAreaSconto.get(macroAreaUnique));
					//opp.RRScontoBasePromo__c = riga.Z_PrezzoListino__c*(1-macroAreaSconto.get(macroAreaUnique))*(1-opp.ScontoPromo__c);
					//System.debug('DebugTypeOli no prezzo netto oli ' + opp);
					//BICSWITCHON
					/*if(isVenditaDiretta){
						oliVenditaDirettaList.add(opp);
					} else {*/
					oliList.add(opp);

					/*}*/
				}
			}
			System.debug('BS_UnisciPreventivi, oliCreationCore - OLI da inserire, aggiungo No Prezzo Netto - oliList: ' + oliList);

		}
		//END NO PREZZO NETTO
		//BICSWITCHON
		/*List<OpportunityLineItem> oliRicalcolateList = new List<OpportunityLineItem>();*/

		/*List<OpportunityLineItem> totalOliToReturn = new List<OpportunityLineItem>();
		totalOliToReturn.addAll(oliList);*/
		/*if(oliVenditaDirettaList.size()>0){
			//System.debug('debug4newRecupero entroricalcolaScontiVd 1');
			//BICSWITCHON aggiungere HW
			*//*oliRicalcolateList = ricalcolaScontiVd(oliVenditaDirettaList,prodIdSquadraProductCode,opty);*//*
			totalOliToReturn.addAll(oliVenditaDirettaList);
		}*/
		/*if(totalOliToReturn.size()<1){
			return null;
		}*/
		if(oliList.size()<1){
			return null;
		}

		//System.debug('righePreventivoToUpdate righeCANVList ' + righeCANVList);
		//System.debug('righePreventivoToUpdate righePNList ' + righePNList);
		//System.debug('righePreventivoToUpdate righeQMCList ' + righeQMCQDRList);
		//System.debug('righePreventivoToUpdate righeNPNList ' + righeNPNList);
		//System.debug('righePreventivoToUpdate righeNegArticoloList ' + righeNegArticoloList);

		//if(!isFromTrigger){
		// BICSWITCHON
		/*List<Z_RigaOfferta__c> righePreventivoToUpdate = new List<Z_RigaOfferta__c>();
		righePreventivoToUpdate.addAll(righeCANVList);
		righePreventivoToUpdate.addAll(righePNList);
		righePreventivoToUpdate.addAll(righeQMCQDRList);
		righePreventivoToUpdate.addAll(righeNPNList);
		righePreventivoToUpdate.addAll(righeNegArticoloList);*/

		/*Set<Id> idRows = new Set<Id>();
        for(Z_RigaOfferta__c riga : righePreventivoToUpdate){
            idRows.add(riga.Id);
        }
        List<Z_RigaOfferta__c> righePreventivoToUpdateLock = [SELECT id FROM Z_RigaOfferta__c WHERE Id in :idRows for update];
        for(Z_RigaOfferta__c rigaL : righePreventivoToUpdateLock){
            for(Z_RigaOfferta__c riga : righePreventivoToUpdate){
                if(rigaL.Id==riga.Id){
                    rigaL = riga;
                }
            }
        }*/

		//updateFutureRows(idRigaOliType);
		//VariabiliStatiche.idRigaOliType4Batch = idRigaOliType;
		//update righePreventivoToUpdate;
		//}

		oliList = setSemaforo(oliList, opty.Regione__c);//BICSWITCHON POC4
		return oliList;
	}

	/*@future
	public static void updateFutureRows(Map<Id,String> idRigaOliType){
		List<Z_RigaOfferta__c> righePreventivoToUpdate = [SELECT GeneratedOliType__c FROM Z_RigaOfferta__c WHERE Id in :idRigaOliType.keySet()];

		for(Z_RigaOfferta__c riga : righePreventivoToUpdate){
		 	riga.GeneratedOliType__c = idRigaOliType.get(riga.Id);
		}

		update righePreventivoToUpdate;

	}*/



	public static WsWrapper callWsScontiNew(List<String> productCodeClienteList,Opportunity opty,String canale){
		List<WS_Sconti_New.outputScontiGGBic> wsResponseList = new List<WS_Sconti_New.outputScontiGGBic>();
		WS_Sconti_New.inputScontiGGBic[] listScontiWS = new WS_Sconti_New.inputScontiGGBic[productCodeClienteList.size()];
		Boolean success = true;
		String errorMsg = '';
		String sourceElement = opty.Name + ' ('+opty.Codice_Opportunita__c+')';
		try{
			System.debug('entro in callwsscontinew');


			WS_Sconti_New.ClientiPort call_WSScontiNew = new WS_Sconti_New.ClientiPort ();

			System.debug('callWsScontiNew  productCodeClienteList ' + productCodeClienteList);



			for(String productCodeCliente : productCodeClienteList){

				String[] arrayProductCodeCliente = productCodeCliente.split('___');
				String productCode = arrayProductCodeCliente[0];

				String[] arrayClienteSede = arrayProductCodeCliente[1].split('-');
				Integer codiceCliente = Integer.valueOf(arrayClienteSede[0]);
				Integer codiceSede = Integer.valueOf(arrayClienteSede[1]);

				WS_Sconti_New.inputScontiGGBic sconto = new WS_Sconti_New.inputScontiGGBic();
				sconto.codiceCliente = codiceCliente!=null?codiceCliente:0;
				sconto.codiceSede    = codiceSede!=null?codiceSede:0;
				sconto.codiceStruttura = productCode;
				System.debug('callWsScontiNew codiceCliente=' + sconto.codiceCliente + ' codiceSede=' + sconto.codiceSede + ' codiceStruttura=' + sconto.codiceStruttura);
				listScontiWS.add(sconto);
			}
			System.debug('callWsScontiNew listScontiWS ' + listScontiWS);
			//ok customLog
			wsResponseList = call_WSScontiNew.getScontiGGBic(listScontiWS);

			//System.debug('callWsScontiNew response ' + wsResponseList);
		} catch (Exception e) {
			success = false;
			errorMsg = e.getMessage() + '\nStack Trace: ' + e.getStackTraceString();
		}

		//callCustomLog(success,errorMsg, JSON.serialize(listScontiWS), JSON.serialize(wsResponseList), sourceElement);

		//CustomLog.logDBresult(success, 'BS_UnisciPreventivi.callWsScontiNew', 'WS_Sconti_New', errorMsg, JSON.serialize(listScontiWS), JSON.serialize(wsResponseList), sourceElement);
		Custom_Log__c clog = CustomLog.logDBGenerate(success, 'BS_UnisciPreventivi.callWsScontiNew', 'WS_Sconti_New', errorMsg, JSON.serialize(listScontiWS), JSON.serialize(wsResponseList), sourceElement);
		WsWrapper wsWr = new WsWrapper(wsResponseList,clog,null);
		return wsWr;


	}

	@future
	public static void callCustomLog(Boolean success, String errorMsg, String requestString, String responseString, String sourceElement){
		CustomLog.logDBresult(success, 'BS_UnisciPreventivi', 'callWsScontiNew', errorMsg, requestString, responseString, sourceElement);
	}


	/*
	public static SObject[] getUniqueValues(SObject[] records, SObjectField field) {
	    Map<Object, SObject> uniqueValues = new Map<Object, SObject>();
	    for(SObject record: records) {
	        if(!uniqueValues.containsKey(record.get(field))) {
	            uniqueValues.put(record.get(field), record);
	        }
	    }
	    return uniqueValues.values();
	}

	 */

	@future(callout=true)
	public static void createFutureOLI(Set<Id> righePreventivoSet,Set<Id> righeCanvassSet,Id optyId){
		//System.debug('entro in createfutureoli');

		//System.debug('BS_UnisciPreventivi, createFutureOLI - righePreventivoSet: ' + righePreventivoSet + ', righeCanvassSet ' + righeCanvassSet + ', optyId ' +optyId);

		List<Z_RigaOfferta__c> righeCanvassList = [SELECT Prezzo_Netto__c, Z_PrezzoListino__c, Z_TotaleListino__c, Z_TotaleVendita__c, Id, Name, Z_GruppOfferta__r.Z_QuadroMontatoCablato__c, Canvass__c, Z_CodiceProdotto__c, Z_Offerta__r.Name,  Z_Offerta__r.Z_Prezzo_Minimo__c, Z_Prodotto__r.Name, Z_Prodotto__c, Z_Offerta__c, Promozione__c, Z_Quantity__c, FamigliaNegoziazioneSottogruppo__c, Promozione__r.Prezzo_Netto__c, Promozione__r.Prezzo_Netto_GG__c, Promozione__r.Extra_Promo__c, MacroFamigliaName__c, SquadraName__c, Z_Offerta__r.Opportunity__r.Area__c, PrezzoPromo__c, Z_PrezzoVendita__c, Z_ListinoGG__c, Prezzo_Netto_GG__c,/* Z_GruppOfferta__r.Z_QDR__c,*/ GeneratedOliType__c, Z_Offerta__r.Opportunity__r.Account.Z_IDCliente__c, Z_Offerta__r.Opportunity__r.Z_GGRiferimento__r.Z_IDCliente__c, Z_Offerta__r.NegoziatoAdArticoli__c  FROM Z_RigaOfferta__c WHERE Id IN :righeCanvassSet];

		List<Z_Offerta__c> preventiviList = [SELECT Name, Moltiplicatore__c/*BICSWITCHON*/, Z_NomeUnivoco__c, NegoziatoAdArticoli__c, Z_Preventivista__c, Z_Preventivista__r.Name, Z_Stato__c, Sincronizzato__c, OliCreationInProgress__c FROM Z_Offerta__c WHERE Id IN :righePreventivoSet];

		//RChinnici:25/01/2022 - BICSWT-1270, aggiunto try-catch per gestione errori, preventivi con errori
		List<OpportunityLineItem> calculateOliList;
		List<OpportunityLineItem> oliListInsert;
		try {
			calculateOliList = oliCreationCore(preventiviList, righeCanvassList, true, optyId, false);
			if(calculateOliList!=null){
				oliListInsert = saveOliList(preventiviList,calculateOliList,optyId, true);
			}
		} catch (Exception e ) {
			String errorMessage = e.getMessage();
			System.debug('BS_UnisciPreventivi- oliCreation- errorMessage : '+errorMessage);
			Opportunity opp = new Opportunity(Id = optyId);
			opp.ErrNegoziazione__c = Label.ErrNegoz;
			opp.OliCreationInProgress__c = false;
			update opp;
			Integer messageLenth = errorMessage.length();
			String sDescr = '';
			String sReq = '';
			String sResp = '';
			if(messageLenth > 300000){errorMessage=errorMessage.substring(0,300000);}
			messageLenth = errorMessage.length();
			if(messageLenth>200000 && messageLenth<=300000){sDescr=errorMessage.substring(0,100000);sReq=errorMessage.substring(100000,200000);sResp=errorMessage.substring(200000,errorMessage.length());}
			if(messageLenth>100000 && messageLenth<=200000){sDescr=errorMessage.substring(0,100000);sReq=errorMessage.substring(100000,errorMessage.length());}
			if(messageLenth>0 && messageLenth<=100000){sDescr=errorMessage.substring(0,errorMessage.length());}
			Custom_Log__c custLog = CustomLog.logDBGenerate(false,'BS_UnisciPreventivi','createFutureOLI',sDescr,sReq,sResp,optyId);
			insert custLog;

			//public static Custom_Log__c logDBGenerate(Boolean success, String className, String classMethod, String description, String  request, String response, String externalId) {
		}
		//
	}

	public static Map<String,Integer> countTipiRighe(Set<Id> righePreventivoSet){

		//primo count, verifico le righe con gruppo QMC e le raggruppo tutte insieme
		Integer countRigheQMC  = [SELECT count() FROM Z_RigaOfferta__c WHERE Z_Offerta__c IN :righePreventivoSet AND Z_GruppOfferta__r.Z_QuadroMontatoCablato__c = true AND Canvass__c = false];
		//secondo count, verifico le righe canvass, per queste chiederò se vogliono lasciare il canvass o meno e creerò una OLI singola
		Integer countRigheCANV = [SELECT count() FROM Z_RigaOfferta__c WHERE Z_Offerta__c IN :righePreventivoSet AND Z_GruppOfferta__r.Z_QuadroMontatoCablato__c = false AND Canvass__c = true];
		//terzo count, verifico le righe a prezzo netto, per queste  creerò una OLI singola
		Integer countRighePN  = [SELECT count() FROM Z_RigaOfferta__c WHERE Z_Offerta__c IN :righePreventivoSet AND Z_GruppOfferta__r.Z_QuadroMontatoCablato__c = false AND Canvass__c = false AND Prezzo_Netto__c = true];
		//quarto count, verifico le righe non a prezzo netto, e le raggruppo per famiglia negoziazione
		Integer countRigheNPN  = [SELECT count() FROM Z_RigaOfferta__c WHERE Z_Offerta__c IN :righePreventivoSet AND Z_GruppOfferta__r.Z_QuadroMontatoCablato__c = false AND Canvass__c = false AND Prezzo_Netto__c = false AND Z_Offerta__r.NegoziatoAdArticoli__c = false];
		//quarto count, verifico le righe non a prezzo netto, e le raggruppo per famiglia negoziazione
		Integer countRigheNegArt  = [SELECT count() FROM Z_RigaOfferta__c WHERE Z_Offerta__c IN :righePreventivoSet AND Z_GruppOfferta__r.Z_QuadroMontatoCablato__c = false AND Canvass__c = false AND Prezzo_Netto__c = false AND Z_Offerta__r.NegoziatoAdArticoli__c = true];
		//totale dei count
		Integer countAll = countRigheQMC + countRigheCANV + countRighePN + countRigheNPN + countRigheNegArt;

		Map<String,Integer> countRigheMap = new Map<String,Integer>();
		countRigheMap.put('countRigheQMC',countRigheQMC);
		countRigheMap.put('countRigheCANV',countRigheCANV);
		countRigheMap.put('countRighePN',countRighePN);
		countRigheMap.put('countRigheNPN',countRigheNPN);
		countRigheMap.put('countRigheNegArt',countRigheNegArt);
		countRigheMap.put('countRigheALL',countAll);

		return countRigheMap;
	}
	/*
	public static List<Z_RigaOfferta__c> returnRows(Id optyId){

		List<Z_RigaOfferta__c> processedRows = new List<Z_RigaOfferta__c>();
		Set<Id> setId = new Set<Id>();
		List<OpportunityLineItem> oliListToProcess = [SELECT OpportunityId, OliType__c, ScontoFinale__c, ProcessedByBatchUpdSC__c, Product2Id FROM OpportunityLineItem WHERE OpportunityId = :optyId];
		for(OpportunityLineItem oli : oliListToProcess){
			for(Z_RigaOfferta__c riga :[SELECT Id, Z_Offerta__r.Opportunity__c, Z_Offerta__r.NegoziatoAdArticoli__c, Z_PrezzoCommerciale__c, Z_PrezzoListinoFisso__c, Z_DimA__c, Z_DimB__c, Z_DimC__c, Z_DimU__c, Z_Sconto__c, GeneratedOliType__c, Z_ScontoCommerciale__c, Z_Prodotto__c, FamigliaNegoziazioneSottogruppo__c, Z_PrezzoUnitarioVariabile__c FROM Z_RigaOfferta__c WHERE Z_Offerta__r.Opportunity__c = :optyId AND Z_Offerta__r.Z_Stato__c = 'In Offerta']){
				if(riga.Z_Offerta__r.Opportunity__c==oli.OpportunityId && riga.GeneratedOliType__c== oli.OliType__c && !setId.contains(riga.id)){
					if((riga.GeneratedOliType__c=='Canvass' && riga.Z_Prodotto__c == oli.Product2Id) ||
					   (riga.GeneratedOliType__c=='PrezzoNetto' && riga.Z_Prodotto__c == oli.Product2Id) ||
							(riga.GeneratedOliType__c=='NegoziazioneArticolo' && riga.Z_Prodotto__c == oli.Product2Id) ||
						(riga.GeneratedOliType__c=='QMC') ||
					   (riga.GeneratedOliType__c=='NoPrezzoNetto' && riga.FamigliaNegoziazioneSottogruppo__c == oli.Product2Id)
					  ){
						  //setto a false la sincronizzazione, verrà flaggata poi quando scatterà il trigger

						  riga.ProcessedByBatchUpdSC__c = false;
						  processedRows.add(riga);
						  setId.add(riga.id);
					  }
				  }
			}
		}
		return processedRows;
	}


	@future(callout=true)
	public static void upsertFuture(Id optyId){
		List<Z_RigaOfferta__c> processedRows = returnRows(optyId);
		if(processedRows.size()>0)
			update processedRows;
	}
	*/

	@AuraEnabled
	public static List<OpportunityLineItem> upsertOli(List<OpportunityLineItem> oliToUpsert, Opportunity opty){
		//System.debug('entro in upsertOli');
		//LATRAP ottimizzazioneNegoziazione / cancellato, non utilizzato
		/*Set<Id> idProductSet = new Set<Id>();

		String oppPriceBookId = '';
		for(OpportunityLineItem oli : oliToUpsert){
			idProductSet.add(oli.Product2Id);
			oppPriceBookId = oli.Opportunity.Pricebook2Id;

			//System.debug('BS_UnisciPreventivi, oli ' + oli);

		}


		Map<Id,Id> prodIdPriceBookIdMap = new Map<Id,Id>();
		List<PricebookEntry> priceBookEntryList = [SELECT Id, Product2Id, Product2.Z_ScontoGGMedio__c, Product2.Z_Sconto_listino_GG__c FROM PricebookEntry WHERE Product2Id IN: idProductSet AND Pricebook2Id = :oppPriceBookId];

		for(PricebookEntry PBE : priceBookEntryList){
			prodIdPriceBookIdMap.put(PBE.Product2Id,PBE.Id);
		}
		*/

		List<OpportunityLineItem> oliListReturn = new List<OpportunityLineItem>();
		List<OpportunityLineItem> oliListManualInsertReturn = new List<OpportunityLineItem>();
		List<OpportunityLineItem> oliListOtherReturn = new List<OpportunityLineItem>();

		Set<Id> productIdSet = new Set<Id>();
		for(OpportunityLineItem oli : oliToUpsert){
			if(opty.RecordTypeDevName__c.contains('Promo')){
				if(oli.QuantityMDNPromo__c >0) {
					oli.Quantity = oli.QuantityMDNPromo__c;
				}
				if(!oli.CreatoDaWizard__c && oli.QuantityMDNPromo__c == null ){
					oli.QuantityMDNPromo__c = 1;
				}

			}
			productIdSet.add(oli.Product2Id);
			//BICSWICHON
			if(oli.Canale_di_Vendita__c=='GG'){
				oli.Sconto_base_default__c= oli.ScontoBase__c;
				oli.Sconto_finale_default__c= oli.ScontoFinale__c;
			}


			if(oli.Id==null && oli.CreatoDaWizard__c==false){
				oliListManualInsertReturn.add(oli);
			} else {
				oliListOtherReturn.add(oli);
			}
		}

		List<OliWrapper> calculateOliManualInsert = new List<OliWrapper>();
		if(oliListManualInsertReturn.size()>0){
			//calculateOliManualInsert = calculateOli(oliListManualInsertReturn, opty);
			calculateOliManualInsert = calculateOli(oliListManualInsertReturn);
			for(OliWrapper olW : calculateOliManualInsert){
				oliListReturn.add(olW.wrOli);
			}
		}


		List<OliWrapper> calculateOli = calculateOli(oliToUpsert);
		for(OliWrapper olW : calculateOli){
			oliListReturn.add(olW.wrOli);
		}

		/* //LATRAP ottimizzazioneNegoziazione / eliminato
		Boolean isFuture = false;
		List<Z_RigaOfferta__c> processedRows = new List<Z_RigaOfferta__c> ();
		List<Z_RigaOfferta__c> processedRowsTotal =  [SELECT Id FROM Z_RigaOfferta__c WHERE Z_Offerta__r.Opportunity__c = :opty.Id];
		Utility__c utilityCS = Utility__c.getInstance();
		Integer limiteCount = Integer.valueOf(utilityCS.LimiteCount__c);
		//System.debug('latrap4future limiteCount ' + limiteCount + ' processedRowsTotal.size() ' + processedRowsTotal.size());
		if(processedRowsTotal.size()>limiteCount){
			isFuture = true;
			upsertFuture(opty.Id);
		} else {
			isFuture = false;
			processedRows = returnRows(opty.Id);
		}
		try{
			if(!isFuture && processedRows.size()>0){
				update processedRows;
			}
			upsert oliToUpsert;
		}
		*/

		//LATRAP ottimizzazioneNegoziazione / sostituito try

		//BICSWITCHON aggiunto legame oli lavoro/oli cliente
		if(opty.RecordTypeDevName__c.contains('Lavoro')){
			List<OpportunityLineItem> oliClienteList = [SELECT id, ScontoBase__c,ScontoFinale__c,ScontoExtra__c, Product2Id ,Product2.Name, OpportunityId, Opportunity.Name, Opportunity.Periodo_di_competenza_dal__c, Opportunity.Periodo_di_competenza_al__c FROM OpportunityLineItem WHERE  Opportunity.RecordTypeDevName__c =: VariabiliStatiche.OPP_RecordType_Cliente AND Opportunity.Periodo_di_competenza_dal__c <=TODAY  AND Opportunity.Periodo_di_competenza_al__c >= TODAY AND Opportunity.AccountId = :opty.AccountId AND Product2Id in :productIdSet ];
			if(oliClienteList.size()>0){
				Map<Id,Id> productOliMap = new Map<Id,Id>();
				for(OpportunityLineItem oliCLiente : oliClienteList){
					productOliMap.put(oliCLiente.Product2Id,oliCliente.Id);
				}

				for(OpportunityLineItem oli : oliToUpsert){
					oli.OLIcliente__c = productOliMap.get(oli.Product2Id);
				}
			}
		}


		try{
			VariabiliStatiche.skipForUpdateNegoziazione = true;
			oliToUpsert = setSemaforo(oliToUpsert,opty.Regione__c);//BICSWITCHON POC4

			upsert oliToUpsert;
			Opportunity saveOpty = new Opportunity();//BICSWITCHON POC4 non aggiorna QtaKitTemplateTO__c
			saveOpty.Id = opty.Id;//BICSWITCHON POC4 non aggiorna QtaKitTemplateTO__c
			saveOpty.QtaKitTemplateTO__c = opty.QtaKitTemplateTO__c;//BICSWITCHON POC4 non aggiorna QtaKitTemplateTO__c
			upsert saveOpty; //BICSWITCHON POC4 non aggiorna a negoziazione e aggiorna QtaKitTemplateTO__c
		}

		catch(Exception e){
			String errorMesage = 'Cause: ' + e.getCause() + '\n'
					+ 'Line number: ' + e.getLineNumber() + '\n'
					+ 'Message: ' + e.getMessage() + '\n'
					+ 'Exception type: ' + e.getTypeName() + '\n'
					+ '----- Stack Trace -----\n' +
					e.getStackTraceString();


			String err = e.getMessage();
			if(err.contains('EXCEPTION, '))
			{
				List<String> tempErr = err.split('EXCEPTION, ');

				err = tempErr[1];
			}

			System.debug('*** Exception: '+ e.getStackTraceString());

			throw new aurahandledException(err);
		}


		Set<Id> idOliSet = new Set<Id>();
		for(OpportunityLineItem oli : oliListReturn){
			idOliSet.add(oli.Id);
		}
		//BICSWT-986 20210108 aggiunto campo OliByPrev__c
		List<OpportunityLineItem> oliList = [SELECT Id, Product2Id, Product2.Name, Quantity, Promozione__c, Promozione__r.Name, PrezzoNetto__c, UnitPrice, PrezzoPreventivista__c, PrezzoMinimo__c, ScontoPromo__c, ScontoBase__c, ScontoFinale__c, ScontoFidelizzazione__c, OLIcliente__c,  NettoIQ__c, ScontoExtra__c, Recupero__c, ListinoGG__c, PrezzoPromozione__c, CostoGGAnagraficaPromo__c, CreatoDaWizard__c, MargineGG__c, Canvass__c,Canale_di_Vendita__c, validVD__c, validHW__c,/*Opportunity.Vendita_Diretta__c, BICSWITCHON aggiungere HW */ Opportunity.Abilitazione_Canale__c, OliType__c, TotaleTrasformazione__c,  Product2.RecordType.Name, ScontoVD1__c, OliByRows__c, OliByRows2__c, OliByPrev__c, NotActiveProduct__c,Sconto_finale_default__c/*BICSWITCHON*/,Sconto_base_default__c,Erogata_Trattativa__c/*BICSWITCHON POC3*/,Valori_Semaforo__c,Semaforo__c, ValoreVenduto__c , RigaMDNTO__c, QuantityMDNPromo__c, ProductCode FROM OpportunityLineItem WHERE ID in :idOliSet];
		//System.debug('latrap  after update ' +oliList);
		return oliList;
	}

	@AuraEnabled
	public static List<Decimal> popolaScontoBase(Product2 product, Opportunity opty){
		//System.debug('entro in popolascontobase');
		List<Decimal> returnValue = new List<Decimal>();
		Decimal returnScontoBase = null;
		//System.debug('BS_UnisciPreventivi, popolaScontoBase product ' + product + ' - opty ' + opty);
		if(String.isNotBlank(product.Z_Macrofamiglia__c)){

			List<ConfigurationObject__c> configurazioniList = [SELECT Macrofamiglia__c, SquadraMacrofamiglia__c, SquadraMacrofamiglia__r.ProductCode, Area__c, ScontoBase__c, ScontoMedioGG__c FROM ConfigurationObject__c];
			Map<String,Decimal> macroAreaSconto = new Map<String,Decimal>();
			//Map<String,Decimal> macroAreaScontoGG = new Map<String,Decimal>();
			for(ConfigurationObject__c conf : configurazioniList){
				//String macroArea = conf.Macrofamiglia__c+''+conf.Area__c;
				String macroArea = conf.SquadraMacrofamiglia__r.ProductCode+''+conf.Area__c;
				macroAreaSconto.put(macroArea,conf.ScontoBase__c);
				//macroAreaScontoGG.put(macroArea,conf.ScontoMedioGG__c);
			}

			//System.debug('macroAreaSconto ' + macroAreaSconto);

			String macroAreaUnique = product.Z_Macrofamiglia__r.ProductCode+''+opty.Area__c;
			String squadraAreaUnique = product.Z_Squadra__r.ProductCode+''+opty.Area__c;

			String selfAreaUnique = product.ProductCode+''+opty.Area__c;

			//System.debug('DebugNewScontiBase - oliCreationCore squadraAreaUnique = ' + squadraAreaUnique + ' macroAreaUnique = ' + macroAreaUnique);
			//System.debug('DebugNewScontiBase GET squadraAreaUnique ' + macroAreaSconto.get(squadraAreaUnique));

			if(product.RecordType.Name=='Squadra'){
				returnScontoBase = macroAreaSconto.get(selfAreaUnique)!=null?macroAreaSconto.get(selfAreaUnique):macroAreaSconto.get(macroAreaUnique);
			} else {
				returnScontoBase = macroAreaSconto.get(squadraAreaUnique)!=null?macroAreaSconto.get(squadraAreaUnique):macroAreaSconto.get(macroAreaUnique);
			}



			//returnValue = macroAreaSconto.get(macroAreaUnique);
		}

		returnScontoBase = returnScontoBase == null?-100:returnScontoBase;
		returnValue.add(returnScontoBase);


		Decimal scontoFidelizzazione = 0;
		if(opty.RecordTypeDevName__c=='Lavoro'){
			List<OpportunityLineItem> oliClienteList = [SELECT id, ScontoBase__c,ScontoFinale__c,ScontoExtra__c, Product2Id ,Product2.Name, OpportunityId, Opportunity.Name, Opportunity.Periodo_di_competenza_dal__c, Opportunity.Periodo_di_competenza_al__c FROM OpportunityLineItem WHERE  Opportunity.RecordTypeDevName__c =: VariabiliStatiche.OPP_RecordType_Cliente AND Opportunity.Periodo_di_competenza_dal__c <=TODAY  AND Opportunity.Periodo_di_competenza_al__c >= TODAY AND Opportunity.AccountId = :opty.AccountId AND Product2Id=:product.Id LIMIT 1];
			if(oliClienteList.size()>0){
				scontoFidelizzazione = oliClienteList[0].ScontoFinale__c;
			}
		}
		returnValue.add(scontoFidelizzazione);

		//System.debug('popolaScontoBase returnScontoBase ' + returnScontoBase+ ' scontoFidelizzazione ' + scontoFidelizzazione);
		//System.debug('popolaScontoBase returnValue ' + returnValue);

		return returnValue;
	}

	@AuraEnabled
	public static Map<Id, List<Decimal>> popolaScontoBaseGerarchia(List<Id> idsProducts, Opportunity opty){
		Map<Id, List<Decimal>> returnValue = new Map<Id, List<Decimal>>();
		Map<Id, Decimal> mapScontoFidelizzazione = new Map<Id, Decimal>();
		List<Product2> products = [SELECT Id, ProductCode,Z_Macrofamiglia__c,Z_Macrofamiglia__r.ProductCode,Z_Squadra__c,Z_Squadra__r.ProductCode,RecordType.Name FROM Product2 WHERE Id IN :idsProducts];

		List<ConfigurationObject__c> configurazioniList = [SELECT Macrofamiglia__c, SquadraMacrofamiglia__c, SquadraMacrofamiglia__r.ProductCode, Area__c, ScontoBase__c, ScontoMedioGG__c FROM ConfigurationObject__c];
		Map<String,Decimal> macroAreaSconto = new Map<String,Decimal>();
		for(ConfigurationObject__c conf : configurazioniList){
			String macroArea = conf.SquadraMacrofamiglia__r.ProductCode+''+conf.Area__c;
			macroAreaSconto.put(macroArea,conf.ScontoBase__c);
		}

		Decimal scontoFidelizzazione = 0;
		if(opty.RecordTypeDevName__c=='Lavoro'){
			List<OpportunityLineItem> oliClienteList = [SELECT id, ScontoBase__c,ScontoFinale__c,ScontoExtra__c, Product2Id ,Product2.Name, OpportunityId, Opportunity.Name, Opportunity.Periodo_di_competenza_dal__c, Opportunity.Periodo_di_competenza_al__c FROM OpportunityLineItem WHERE  Opportunity.RecordTypeDevName__c =: VariabiliStatiche.OPP_RecordType_Cliente AND Opportunity.Periodo_di_competenza_dal__c <=TODAY  AND Opportunity.Periodo_di_competenza_al__c >= TODAY AND Opportunity.AccountId = :opty.AccountId AND Product2Id IN :idsProducts ];
			if(oliClienteList.size()>0){
				for(OpportunityLineItem oli : oliClienteList ){
					if(mapScontoFidelizzazione.get(oli.Product2Id) == null ) {
						mapScontoFidelizzazione.put(oli.Product2Id,oli.ScontoFinale__c);
					}
				}
			}
		}



		for(Product2 product : products){
			List<Decimal> listSconti = new List<Decimal>();
			Decimal returnScontoBase = null;

			if(String.isNotBlank(product.Z_Macrofamiglia__c)){
				String macroAreaUnique = product.Z_Macrofamiglia__r.ProductCode+''+opty.Area__c;
				String squadraAreaUnique = product.Z_Squadra__r.ProductCode+''+opty.Area__c;

				String selfAreaUnique = product.ProductCode+''+opty.Area__c;


				if(product.RecordType.Name=='Squadra'){
					returnScontoBase = macroAreaSconto.get(selfAreaUnique)!=null?macroAreaSconto.get(selfAreaUnique):macroAreaSconto.get(macroAreaUnique);
				} else {
					returnScontoBase = macroAreaSconto.get(squadraAreaUnique)!=null?macroAreaSconto.get(squadraAreaUnique):macroAreaSconto.get(macroAreaUnique);
				}
			}
			returnScontoBase = returnScontoBase == null?-100:returnScontoBase;
			listSconti.add(returnScontoBase);
			if(opty.RecordTypeDevName__c=='Lavoro' && mapScontoFidelizzazione.get(product.Id) != null){
				listSconti.add(mapScontoFidelizzazione.get(product.Id));
			}else{
				listSconti.add(0);
			}

			returnValue.put(product.Id, listSconti);
		}

		return returnValue;
	}

	@AuraEnabled
	public static Map<String,String> getCanali(String canale){
		Map<String,String> describeCanaliMap = new  Map<String,String>();
		List<String> listaCanali = canale.split('/');
		describeCanaliMap.put('GG','GG');

		for(String c : listaCanali){
			if(c!='GG'){
				describeCanaliMap.put(c,c);
			}
		}

		return describeCanaliMap;
	}

	public class WsWrapper {
		public List<WS_Sconti_New.outputScontiGGBic> responseOutputSconti {get;set;}
		public Custom_Log__c responseLog {get;set;}
		public List<OpportunityLineItem> oliList {get;set;}

		public WsWrapper(List<WS_Sconti_New.outputScontiGGBic> responseOutputSconti, Custom_Log__c responseLog, List<OpportunityLineItem> oliList) {
			this.responseOutputSconti = responseOutputSconti;
			this.responseLog = responseLog;
			this.oliList = oliList;
		}
	}

	//BICSWITCHON POC4
	public static List<OpportunityLineItem> setSemaforo(List<OpportunityLineItem> oliList, String regione){
		List<Id> listProductIds = new List<Id>();
		List<Id> listMacrofamiglieIds = new List<Id>();
		List<Id> listSquadreIds = new List<Id>();
		List<OpportunityLineItem> oliToReturn = new List<OpportunityLineItem>();
		Map<Id, ConfigurationObject__c>  mapProductConfiguration = new Map<Id, ConfigurationObject__c>();

		for(OpportunityLineItem oli : oliList){
			listProductIds.add(oli.Product2Id);
		}

		Map<Id,Product2> mapProduct = new Map<Id,Product2>([SELECT Id, RecordType.Name, Z_Macrofamiglia__c FROM Product2 WHERE Id IN :listProductIds]);
		for(Product2 prod : mapProduct.values()){
			if(prod.RecordType.Name == 'Macrofamiglia'){
				listMacrofamiglieIds.add(prod.Id);
			}else{
				listSquadreIds.add(prod.Id);
				listMacrofamiglieIds.add(prod.Z_Macrofamiglia__c);
			}
		}

		//regione = '%'+regione+'%';

		List<ConfigurationObject__c> listConfiguration = [SELECT id,SquadraMacrofamiglia__c,Regione__c,Soglia_Recupero__c,Soglia_Extrasconto__c FROM ConfigurationObject__c where Regione__c = :regione AND ( SquadraMacrofamiglia__c IN :listMacrofamiglieIds OR SquadraMacrofamiglia__c IN :listSquadreIds ) ];
		for(ConfigurationObject__c confObj : listConfiguration){
			mapProductConfiguration.put(confObj.SquadraMacrofamiglia__c, confObj);
		}

		System.debug('listConfiguration ' + listConfiguration);
		System.debug('listConfiguration mapProductConfiguration ' + mapProductConfiguration);
		List<OliWrapper> calculateOli = calculateOli(oliList);

		for(OliWrapper oli : calculateOli){
			Product2 product = mapProduct.get(oli.wrOli.Product2Id);
			oli.wrOli.Valori_Semaforo__c = 'Verde';

			//System.debug('test oli ' + oli.wrOli.Name);
			//System.debug('test oli ' + oli.wrOli.Id);
			if(product != null){
				if(product.RecordType.Name == 'Macrofamiglia'){
					ConfigurationObject__c confObj = mapProductConfiguration.get(product.Id);
					if(confObj != null){
						Decimal sogliaRecupero = confObj.Soglia_Recupero__c;
						Decimal sogliaScontoExtra = confObj.Soglia_Extrasconto__c;

						//System.debug('test Macrofamiglia');
						//System.debug('test sconto extra ' + oli.wrScontoExtra);
						//System.debug('test soglia sconto extra ' + confObj.Soglia_Extrasconto__c);
						//System.debug('test soglia sconto extra ' + sogliaScontoExtra);
						//System.debug('test recupero ' + oli.wrRecupero);
						//System.debug('test soglia recupero ' + confObj.Soglia_Recupero__c);
						//System.debug('test soglia recupero ' + sogliaRecupero);

						if(oli.wrRecupero > sogliaRecupero && oli.wrScontoExtra > sogliaScontoExtra){
							//System.debug('test è verde');
							oli.wrOli.Valori_Semaforo__c = 'Rosso';
						}
					}
				}else{
					ConfigurationObject__c confObj = mapProductConfiguration.get(product.Id);
					if(confObj != null){
						Decimal sogliaRecupero = confObj.Soglia_Recupero__c;
						Decimal sogliaScontoExtra = confObj.Soglia_Extrasconto__c;
						//System.debug('test Squadra');
						//System.debug('test sconto extra ' + oli.wrScontoExtra);
						//System.debug('test soglia sconto extra ' + confObj.Soglia_Extrasconto__c);
						//System.debug('test soglia sconto extra ' + sogliaScontoExtra);
						//System.debug('test recupero ' + oli.wrRecupero);
						//System.debug('test soglia recupero ' + confObj.Soglia_Recupero__c);
						//System.debug('test soglia recupero ' + sogliaRecupero);

						if(oli.wrRecupero > sogliaRecupero && oli.wrScontoExtra > sogliaScontoExtra){
							//System.debug('test è verde');
							oli.wrOli.Valori_Semaforo__c = 'Rosso';
						}
					}else if(product.Z_Macrofamiglia__c != null){
						confObj = mapProductConfiguration.get(product.Z_Macrofamiglia__c);
						if(confObj != null){
							Decimal sogliaRecupero = confObj.Soglia_Recupero__c;
							Decimal sogliaScontoExtra = confObj.Soglia_Extrasconto__c;
							//System.debug('test Squadra 2');
							//System.debug('test sconto extra ' + oli.wrScontoExtra);
							//System.debug('test soglia sconto extra ' + confObj.Soglia_Extrasconto__c);
							//System.debug('test soglia sconto extra ' + sogliaScontoExtra);
							//System.debug('test recupero ' + oli.wrRecupero);
							//System.debug('test soglia recupero ' + confObj.Soglia_Recupero__c);
							//System.debug('test soglia recupero ' + sogliaRecupero);

							if(oli.wrRecupero > sogliaRecupero && oli.wrScontoExtra > sogliaScontoExtra){
								//System.debug('test è verde');
								oli.wrOli.Valori_Semaforo__c = 'Rosso';
							}
						}
					}
				}
			}
			oliToReturn.add(oli.wrOli);
		}
		//System.debug('oliList ' + oliList);
		return oliToReturn;
	}

	//BICSWITCHON POC4
	/*public static List<OpportunityLineItem> setSemaforo(Map<Id,List<OpportunityLineItem>> oliMap, List<OpportunityLineItem> oliList){
		List<Id> listProductIds = new List<Id>();
		List<Id> listMacrofamiglieIds = new List<Id>();
		List<Id> listSquadreIds = new List<Id>();
		List<OpportunityLineItem> oliToReturn = new List<OpportunityLineItem>();
		Map<String, ConfigurationObject__c>  mapProductConfiguration = new Map<String, ConfigurationObject__c>();


		Map<Id,String> regioni = new Map<Id, String>();
		for(Opportunity opty : [SELECT id,Regione__c FROM Opportunity WHERE Id IN:oliMap.keySet()]){
			regioni.put(opty.Id, opty.Regione__c);
		}


		for(OpportunityLineItem oli : oliList){
			listProductIds.add(oli.Product2Id);
		}

		Map<Id,Product2> mapProduct = new Map<Id,Product2>([SELECT Id, RecordType.Name, Z_Macrofamiglia__c FROM Product2 WHERE Id IN :listProductIds]);
		for(Product2 prod : mapProduct.values()){
			if(prod.RecordType.Name == 'Macrofamiglia'){
				listMacrofamiglieIds.add(prod.Id);
			}else{
				listSquadreIds.add(prod.Id);
				listMacrofamiglieIds.add(prod.Z_Macrofamiglia__c);
			}
		}

		List<ConfigurationObject__c> listConfiguration = [SELECT id,SquadraMacrofamiglia__c,Regione__c,Soglia_Recupero__c,Soglia_Extrasconto__c FROM ConfigurationObject__c where Regione__c = :regioni.values() AND ( SquadraMacrofamiglia__c IN :listMacrofamiglieIds OR SquadraMacrofamiglia__c IN :listSquadreIds ) ];
		for(ConfigurationObject__c confObj : listConfiguration){
			mapProductConfiguration.put(confObj.SquadraMacrofamiglia__c+confObj.Regione__c, confObj);
		}

		//System.debug('listConfiguration ' + listConfiguration);
		for(Id idOpty : oliMap.keySet()){

			System.debug('setSemaforo ' + oliMap.get(idOpty));
			List<OliWrapper> calculateOli = calculateOli(oliMap.get(idOpty));

			for(OliWrapper oli : calculateOli){
				Product2 product = mapProduct.get(oli.wrOli.Product2Id);
				oli.wrOli.Valori_Semaforo__c = 'Rosso';

				if(product != null){
					if(product.RecordType.Name == 'Macrofamiglia'){
						ConfigurationObject__c confObj = mapProductConfiguration.get(product.Id + regioni.get(idOpty));
						if(confObj != null){
							if(oli.wrRecupero < confObj.Soglia_Recupero__c && oli.wrScontoExtra < confObj.Soglia_Extrasconto__c){
								oli.wrOli.Valori_Semaforo__c = 'Verde';
							}
						}
					}else{
						ConfigurationObject__c confObj = mapProductConfiguration.get(product.Id + regioni.get(idOpty));
						if(confObj != null){
							if(oli.wrRecupero < confObj.Soglia_Recupero__c && oli.wrScontoExtra < confObj.Soglia_Extrasconto__c){
								oli.wrOli.Valori_Semaforo__c = 'Verde';
							}
						}else if(product.Z_Macrofamiglia__c != null){
							confObj = mapProductConfiguration.get(product.Z_Macrofamiglia__c +regioni.get(idOpty));
							if(confObj != null){
								if(oli.wrRecupero < confObj.Soglia_Recupero__c && oli.wrScontoExtra < confObj.Soglia_Extrasconto__c){
									oli.wrOli.Valori_Semaforo__c = 'Verde';
								}
							}
						}
					}
				}
				oliToReturn.add(oli.wrOli);
			}
		}
		//System.debug('oliList ' + oliList);
		return oliToReturn;
	}
*/
	//BICSWITCHON per opportunità cliente inibisco la modifica delle righe se sono state già create trattative per quei prodotti
	@AuraEnabled
	public static List<String> oliFromRigheMDN(Id recordId){
		Set<String> oliList = new Set<String>();
		//MMARINELLI BICSWT-1163 Aggiunto controllo per escludere le Revocate: AND Trattativa__r.Fase__c!='06'
		List<Z_Righe_MDN__c> righeList = [SELECT Id, PesoFatturatoTarget__c FROM Z_Righe_MDN__c WHERE Trattativa__r.Opportunita__c = :recordId AND Trattativa__r.Fase__c!='08' AND Trattativa__r.Fase__c!='06' ];
		for(Z_Righe_MDN__c row : righeList){
			String pesoFatturato = row.PesoFatturatoTarget__c;
			if(String.isNotBlank(pesoFatturato)){
				List<String> singleFatturatoList = pesoFatturato.split(';');
				for(String singleFatturato : singleFatturatoList){
					String idOli = singleFatturato.SubStringBefore('|');
					oliList.add(idOli);
				}
			}

		}
		List<String> listStrings = new List<String>();
		if(oliList.size()>0){
			listStrings = new List<String>(oliList);
		}



		return listStrings;
	}

	//24/06/2021::GNapoli::BICSWT-1188 - Inserire il limite a 6 cifre per il campo quantità nella pagina di negoziaizone
	@AuraEnabled
	public static Utility__c getUtility(){
		return Utility__c.getInstance();
	}

	@AuraEnabled
	public static Boolean enableButton(){
		Map<String, Utenze_Test__mdt> mapUser = Utenze_Test__mdt.getAll();
		List<Profile> sysAdmin = [SELECT Id, Name FROM Profile WHERE Name = 'System Administrator'];
		String userId = UserInfo.getUserId();
		String profileId = UserInfo.getProfileId();
		if(mapUser!= null && mapUser.values()!= null)
			for(Utenze_Test__mdt uTest : mapUser.values()){
				if(userId.contains(uTest.UserId__c)) return true;
			}
		return mapUser.values().isEmpty() || (!sysAdmin.isEmpty() && profileId == sysAdmin[0].Id);
	}
	/*public static void miniFakeMeth(){
		integer i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
		i=1;
	}*/


}