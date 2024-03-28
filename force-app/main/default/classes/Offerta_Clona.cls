/**
*   Autore:         Andrea Borsani
*   Data creazione: 14/09/2012
*   Descrizione:    Controllore della pagina per la clonazione/revisione dell'offerta
*
**/
public class Offerta_Clona {

	Z_Offerta__c off;
	public Enum Choice{REV_PROD, REV_NOPROD, DUPLICA_HEADOFF}

	public String selChoice                 {set; get;}
	public List<SelectOption> listChoices   {set; get;}

	public String selPb                     {set; get;}
	public List<SelectOption> listPbs       {set; get;}

	public boolean showPanel                {set; get;}
	public boolean revConProd               {set; get;}
	//MRigamonti 16/05/2019 clona Offerta On The Fly
	public boolean iswarning				{set; get;}
	public PageReference pageRefNewOff		{set; get;}
	//***

	private boolean need2RunBatch;
	boolean  duplicaTestata, revNoProd;
	public Offerta__c rpCost = Offerta__c.getInstance();
	//Mappa <id est listino>,<id pricebook2>
	Map<Id,Id> mapEstListPb = new Map<Id,Id>();

	public boolean showClona                {set; get;}
	Id  idOff;
	String msg, msgStatoOff;

	//20150807:SAnastasi: PPM - Luglio 2015 - task 80953: disabilita il clona se lo Stato Rich. Quadri e' In Approvazione
	public boolean isDisabled               {set; get;}
	String msgStatoRichQuadri;
	//

	public boolean isVariante               {set; get;}
	public boolean isCopyOrig               {set; get;}

	//02/11/2015:ABorsani:gestione e revisione
	public Enum RevType{UPD_PRICE, COPY_ORIG}
	public String selRevType                {set; get;}
	public List<SelectOption> listRevType   {set; get;}

	public String selPbGG                   {set; get;}
	public List<SelectOption> listPbsGG     {set; get;}

	public boolean hasListGG            {set; get;}
	public boolean isGGReadOnly         {set; get;}

	public final String noSelVal = '-1';
	static boolean isCheckBeforeSave = false;
	static String tmpSelPb;

	public Offerta_Clona(ApexPages.StandardController stdCtrl){

		try{
			//20150807:SAnastasi: PPM - Luglio 2015 - task 80953: disabilita il clona se lo Stato Rich. Quadri e' In Approvazione
			isDisabled		= false;
			//

			isGGReadOnly	= false;
			isVariante		= false;
			showClona		= true;
			need2RunBatch	= false;
			iswarning			= false;
			msg = 'E\' possibile effettuare una revisione solo su '+
					SObjectType.Z_Offerta__c.getLabelPlural()
					+' in stato '+rpCost.StatiClonazione__c ;

			//Elenco di selezione opzioni clonazione
			listChoices = new List<SelectOption>();
			listChoices.add(new SelectOption(Choice.REV_PROD.Name(),'Revisiona con prodotti'));
			listChoices.add(new SelectOption(Choice.REV_NOPROD.Name(),'Revisiona senza prodotti'));
			listChoices.add(new SelectOption(Choice.DUPLICA_HEADOFF.Name(),'Duplica solo la testata'));
			selChoice = ''+Choice.REV_PROD;

			listRevType = new List<SelectOption>();
			listRevType.add(new SelectOption(RevType.UPD_PRICE.Name(),'Aggiorna Listino'));
			listRevType.add(new SelectOption(RevType.COPY_ORIG.Name(),'Copia integrale'));
			selRevType = RevType.UPD_PRICE.Name();

			showPanelListini();

			//Elenco di selezione listini
			listPbs = new List<SelectOption>();
			listPbsGG = new List<SelectOption>();

			//Recupero tutte le estensioni dei listini
			for(Z_Listino__c listino: [select id, name, Z_Listino__c
									   from Z_Listino__c
									   order by name]){
				listPbs.add(new SelectOption(listino.id,listino.name));
				if(listino.Name.startsWithIgnoreCase(Cost.LISTINO_GG))
					listPbsGG.add(new SelectOption(listino.id,listino.name));
				system.debug('$$$ listino.id '+listino.id);

				mapEstListPb.put(listino.Id,listino.Z_listino__c);

			} //for(Z_Listino__c listino:

			/*
			//Recupero i listini GG ed RR attivi per impostarli come default
			List<String> listName = new List<String>{Cost.LISTINO_RR+'%', Cost.LISTINO_GG+'%'};
			for(Z_Listino__c listExt:  [select id, Name
										from Z_Listino__c
										where name like :listName and
												Z_Inizio_Validita__c<=TODAY and
												(Z_Fine_Validita__c>=TODAY or Z_Fine_Validita__c=null)]){
				system.debug('$$$ listExt.Name.startsWithIgnoreCase(Cost.LISTINO_RR) '+listExt.Name.startsWithIgnoreCase(Cost.LISTINO_RR)+' - listExt.Name '+listExt.Name);
				if(listExt.Name.startsWithIgnoreCase(Cost.LISTINO_RR) && selPB==null)
					selPb = listExt.id;
				else
					if(listExt.Name.startsWithIgnoreCase(Cost.LISTINO_GG) && selPBGG==null)
						selPbGG = listExt.id;

			}
			*/

			system.debug('$$$ selPb '+selPb+' - selPbGG '+selPbGG);

			idOff = stdCtrl.getId();

			checkOfferta();

			selPb   = off.Z_Listino__c;
			selPbGG = off.Z_ListinoGG__c;
			hasListGG = String.isNotBlank(selPbGG);

		}catch(Exception e){

			showClona = false;
			SystemMessage.messageError(SystemMessage.getWellFormedMessage(e));
		}
	}

	public void showPanelListini(){

		revConProd = (selChoice == ''+Choice.REV_PROD);
		revNoProd  = (selChoice == ''+Choice.REV_NOPROD);
		duplicaTestata = (selChoice == ''+Choice.DUPLICA_HEADOFF);
		isCopyOrig  = (selRevType == RevType.COPY_ORIG.Name());

		//showPanel = (selChoice != ''+Choice.DUPLICA_HEADOFF && !isVariante && !isCopyOrig);
		showPanel = (!isVariante && ((revConProd && !isCopyOrig) || revNoProd));
	}

	boolean checkOfferta(){
		boolean retVal = true;

		//20150807:SAnastasi: PPM - Luglio 2015 - task 80953: disabilita il clona se lo Stato Rich. Quadri e' In Approvazione: inserito campo Z_StatoRichiestaQuadri__c
		//09/09/2015:ABorsani:esclusione varianti dalla clonazione
		//11/11/2015:ABorsani: estrazione listino GG per default revisione
		off = [select id,Z_Stato__c,Z_Listino__c,Z_StatoRichiestaQuadri__c, Z_Variante_Quadri__c, Z_ListinoGG__c,Opportunity__c,Opportunity__r.OwnerId, Sistema_Origine__c
			   from Z_Offerta__c
			   where id=:idOff
			   for update];
		//
		if(string.isBlank(off.Opportunity__c)){
			systemMessage.messageError('Per clonare il preventivo è necessario creare l\'opportunità dalla richiesta di preventivo relativa al preventivo da clonare. Se la Richiesta di preventivo non è tua chiedi al titolare di creare l\'opportunità tramite apposito bottone');
			isDisabled = true;
			retVal = false;
		} else {
			String profileName=[Select Id,Name from Profile where Id=:UserInfo.getProfileId()].Name;
			String profileNameVariable= '%'+profileName;
			List<ProfiliAbilitatiClonaPreventivo__mdt> profiliAbilitatiList = [SELECT Id, ClonaPreventivo__c, ProfileName__c FROM ProfiliAbilitatiClonaPreventivo__mdt WHERE ProfileName__c LIKE :profileNameVariable AND ClonaPreventivo__c = true];

			if(off.Opportunity__r.OwnerId!=UserInfo.getUserId() && profileName!='System Administrator' && profileName!='Amministratore del sistema' && profiliAbilitatiList.size()==0){
				systemMessage.messageError('Solo il titolare dell\'opportunità e gli utenti autorizzati ad effettuare questa operazione possono clonare il preventivo');
				isDisabled = true;
				retVal = false;
			}

			/* BICSWT-774 rollback sviluppo, email margherita "preventivo H Campus Roncade EDM Italia_V1 - urgente"
			String profileName=[Select Id,Name from Profile where Id=:UserInfo.getProfileId()].Name;
			if(off.Opportunity__r.OwnerId!=UserInfo.getUserId() && profileName!='System Administrator' && profileName!='Amministratore del sistema'){
				systemMessage.messageError('Solo il titolare dell\'opportunità può clonare il preventivo');
				isDisabled = true;
				retVal = false;
			}
			*/

		}

		SystemMessage.clearMessages();

		msgStatoOff = ' Stato attuale: ['+off.Z_Stato__c+']';


		//20150807:SAnastasi: PPM - Luglio 2015 - task 80953: disabilita il clona se lo Stato Rich. Quadri e' In Approvazione
		//if (off.Z_StatoRichiestaQuadri__c == Cost.OFFERTA_RICHIESTAQUADRI_INAPPROVAZ) {
		//  msgStatoRichQuadri = 'Non e\' possibile effettuare una revisione su Preventivi di Sistema in stato richiesta quadri In Approvazione; Stato Richiesta Quadri attuale: [' + off.Z_StatoRichiestaQuadri__c + ']';

		//10/06/2016:ABorsani:modificato criterio per impedire l'operazione in presenza di richiesta quadri
		//String statoRQ = (String.isNotBlank(off.Z_StatoRichiestaQuadri__c)?off.Z_StatoRichiestaQuadri__c:'');
		String statoRQ = off.Z_StatoRichiestaQuadri__c;
		boolean hasRichQuadri = true;
		for(String sRQ: Offerta_Utils.listStatusRQ){
			if(statoRQ==sRQ){
				hasRichQuadri = false;
				break;
			}
		}
		if (hasRichQuadri){
			msgStatoRichQuadri = 'Non e\' possibile operare su Preventivi di Sistema aventi richiesta quadri; Stato Richiesta Quadri attuale: [' + statoRQ + ']';
			systemMessage.messageWarning(msgStatoRichQuadri);
			isDisabled = true;
			retVal = false;
		}else
		//
		if(!rpCost.StatiClonazione__c.containsIgnoreCase(off.Z_Stato__c)){ //off.Z_Stato__c!='In lavorazione' && off.Z_Stato__c!='Elaborata' && off.Z_Stato__c!='Non Approvata' && off.Z_Stato__c!='Richiesta revisione'){
			systemMessage.messageWarning(msg+msgStatoOff);
			isDisabled = true;
			retVal = false;
		}

		//09/09/2015:ABorsani:esclusione varianti dalla clonazione
		if(off.Z_Variante_Quadri__c){

			systemMessage.messageWarning('Revisione/Duplicazione non consentita sulle varianti');
			isVariante  = true;
			showPanel   = false;
			retVal      = false;
		}

		return retVal;
	}

	public void checkListinoRef(){

		tmpSelPb    = null;

		if(mapEstListPb.containsKey(selPb)){
			system.debug('my id ' +selPb );
			isDisabled  = false;
			List<Z_Listino__c> listEst = [select id, name, Z_Listino__c, Z_Listino_GG_Correlato__c
											from Z_Listino__c
											where id=:selPb];

			if(!listEst.isEmpty()){

				Z_Listino__c selEstList = listEst[0];
				boolean isSelListGG = selEstList.name.startsWithIgnoreCase(Cost.LISTINO_GG);
				if(isSelListGG) //Il listino selezionato è un GG, per cui forzo la selezione del listino GG sulla picklist omologa

					validSelEstList(selEstList);
				else{

					//Il listino selezionato NON è un GG, per cui verifico la presenza di un listino GG sull'estensione
					//In caso negativo, la picklist del lsitino GG rimane modificabile
					hasListGG = String.isNotBlank(selEstList.Z_Listino_GG_Correlato__c);
					if(hasListGG){

						List<Z_Listino__c> listEstGG = [select id
														from Z_Listino__c
														where Z_Listino__c=:selEstList.Z_Listino_GG_Correlato__c];
						if(!listEstGG.isEmpty())
							validSelEstList(listEstGG[0]);
						else
							//Segnalazione errore
							invalidSelEstList();
					}else{
						isGGReadOnly    = false;

						//Aggiunta di una voce nella lista per far capire che l'estensione del listino di riferimento
						//non ha il legame al listino GG
						if(!listPbsGG.isEmpty() && listPbsGG[0].getValue()!=noSelVal)
							listPbsGG.add(0, new SelectOption(noSelVal,''));
						else
							if(listPbsGG.isEmpty())
								listPbsGG.add(new SelectOption(noSelVal,''));

						if(!isCheckBeforeSave)
							selPbGG = noSelVal;
						else
							tmpSelPb = noSelVal;
					}
				}
			}else
				//Segnalazione errore: listino di riferimento non valido
				invalidSelEstList();

		}else
			//Segnalazione errore: listino di riferimento non valido
			invalidSelEstList();
	}

	//Logica da eseguire se il listino selezionato dispone di un'estensione listino gg
	void validSelEstList(Z_Listino__c estList){

		if(!listPbsGG.isEmpty() && listPbsGG[0].getValue()==noSelVal)
			listPbsGG.remove(0);

		isGGReadOnly    = true;
		selPbGG         = estList.Id;
		tmpSelPb        = selPbGG;
		system.debug('$$$ selPbGG '+selPbGG);
	}

	//Logica da eseguire se il listino selezionato NON dispone di un'estensione listino gg
	void invalidSelEstList(){

		SystemMessage.messageError('Selezionare un listino valido');
		isDisabled  = true;
		isGGReadOnly= true;
	}

	boolean areValidSelPB(){

		boolean retVal = true;

		isCheckBeforeSave = true;
		checkListinoRef();
		isCheckBeforeSave = false;

		retVal = (tmpSelPb!=null && String.isNotEmpty(selPb) && String.isNotEmpty(selPbGG) && selPbGG!=noSelVal);

		return retVal;
	}

	public PageReference clona(){

		Savepoint sp;
		PageReference retPage;
		try{
			List<RecordType>  rt = [SELECT Id FROM RecordType WHERE SobjectType='Z_Offerta__c' AND DeveloperName='AltreTipologieAperto' AND IsActive=true];
			if(!isVariante){    //09/09/2015:ABorsani:controllo aggiuntivo per bloccare revisione/duplicazione

				//In caso di revisione controllo lo stato dell'offerta
				if(!duplicaTestata && !checkOfferta())
					return null;

				//18/11/2015:ABorsani:controllo listino GG prima di procedere
				if(!areValidSelPB())
					return null;

				Z_Offerta__c offOrig = Offerta_Utils.recuperaOfferta(off.Id);
				Z_Offerta__c offCloned = offOrig.clone(false);

				//31/03/2014:ABorsani: aggiunta istruzione per pulizia campi
				Offerta_Utils.clearFieldsOffertaAfterClone(offCloned);

				//Incremento di un'unità il nome
				String nameCloned = offCloned.Name;
				integer nameLength = (offCloned.Name).length();
				List<String> nameArray = (offCloned.Name).split('_');
				integer arrayLength = nameArray.size();
				String nameLastPosition = '';
				if(arrayLength>1){
					nameLastPosition = nameArray[arrayLength-1];
				}
				// First, instantiate a new Pattern object "MyPattern"
				Pattern MyPattern = Pattern.compile('V[0-9]*');
				Matcher MyMatcher = MyPattern.matcher(nameLastPosition);

				if(MyMatcher.matches()){
					nameLastPosition = nameLastPosition.substring(1);
					integer num2Increase =integer.valueof(nameLastPosition);
					num2Increase = num2Increase + 1;
					nameCloned = '';
					for(integer i=0;i<nameArray.size()-1;i++){
						nameCloned = nameCloned + nameArray[i]+'_';
					}
					nameCloned = nameCloned+'V'+num2Increase;
					if(nameCloned.length()<=80) offCloned.Name = nameCloned;
				}
				else{
					if((offCloned.Name +'_V1').length()<=80) offCloned.Name = offCloned.Name +'_V1';
				}


				//integer pos   = offCloned.Name.lastIndexOf('-');
				//integer num;

				//String offName = offCloned.Name.subString(0,pos);
				//system.debug('$$$ offname '+offname);

				//Recupero tutte le offerte che hanno lo stesso nome ma codice diverso
				//List<Z_Offerta__c> listOff = [select id,name from Z_Offerta__c where name like :(String.escapeSingleQuotes(offName)+'%')];

				//integer valMax = 0;
				//String tmpName;
				//for(Z_Offerta__c tmpOff: listOff){
				//  tmpName = tmpOff.Name.replace(offName,'');
				//  try{
						//system.debug('$$$ tmpOff.Name.subString(pos+1) '+tmpOff.Name.subString(pos+1)+' - tmpOff.Name '+tmpOff.Name);
				//      num = Integer.valueOf(tmpOff.Name.subString(pos+1));
				//  }catch(Exception e){
				//      num = 0;
				//  }
				//  if(num>valMax)
				//      valMax = num;
				//} //for(Z_Offerta__c tmpOff: listOff)

				//valMax++;
				//offCloned.Name = offCloned.Name.subString(0,pos)+'-'+StringUtilities.Pad(''+valMax, '0', 3, true);
				//15/09/2015:ABorsani:revisione in modalità batch
				offCloned.Z_Stato__c =Cost.OFFERTA_STAGE_InLavorazione;//= (revConProd? Cost.Offerta_STAGE_DaAssegnare : Cost.OFFERTA_STAGE_InLavorazione);
				if(!rt.isEmpty()){
					offCloned.RecordTypeId=rt[0].Id;
				}

				offCloned.Z_Preventivista__c = UserInfo.getUserId();
				offCloned.OwnerId = UserInfo.getUserId();
				//Recupero il tipo record
				Offerta__c offCS = Offerta__c.getInstance();

				system.debug('$$$ selPb '+selPb+' - offOrig.Z_Listino__c '+offOrig.Z_Listino__c);
				//18/11/2015:ABorsani:commentato if
				//if(selPb!= offOrig.Z_Listino__c){

					//Impedisco la forzatura del listino RR attivo quando si crea un'offerta
					VariabiliStatiche.stopListinoOffDefault = true;
					if(!duplicaTestata){
						offCloned.Z_Listino__c = selPb;

						//18/11/2015:ABorsani:valorizzo listino GG
						offCloned.Z_ListinoGG__c = selPbGG;
					}
				//} //if(selPb!= offOrig.Z_Listino__c)

				sp = Database.setSavepoint();
				Map<Id, Integer> userAppCountMap = new Map<Id, Integer>();
				//Calculate if need2RunBatch
				for (AggregateResult aggRes : [SELECT COUNT(Id) numRighe FROM Z_RigaOfferta__c WHERE Z_Offerta__c=:offOrig.Id GROUP BY Z_Offerta__c]) {
					Integer numRighe = (Integer) aggRes.get('numRighe');
					if(numRighe > Utility__c.getInstance().LimitClonaOfferta__c)
						need2RunBatch = true;
				}

				if(!duplicaTestata){
					offCloned.Z_RichiestaPrevOrig__c = offOrig.Id;

					//15/09/2015:ABorsani:imposto il flag dell'import in corso
					if(revConProd && need2RunBatch)
						offCloned.Z_MassLoading__c = true;
				}

				offCloned.Sistema_Origine__c = 'Clonato';
				system.debug('latrap offerta clonata ' + offCloned);
				insert offCloned;

				if(!duplicaTestata){

					//Modifico lo stato dell'offerta precedente
					update new Z_Offerta__c(id = offOrig.Id,Z_Stato__c=Cost.OFFERTA_STAGE_CHIUSA_REVISIONE);

					List<Case> caseRevisoneList = [SELECT id, Status, FTCRichiedente__c, Preventivista__c, Incaricoa__c, CategoriaPreventivo__c, OwnerId, Tipo__c, Opportunity__c, TipologiaTicket__c, CaseNumber FROM Case Where OwnerId = : UserInfo.getUserId() AND TipologiaTicket__c='Richiesta Revisione' AND Status = 'In Carico' AND Opportunity__c = :offOrig.Opportunity__c];


					if(caseRevisoneList.size()>0){
						//List<Case> openAndCloseCases = new List<Case>();
						Case newCasePreventivo = caseRevisoneList[0].clone();

						newCasePreventivo.NotediSistema__c = 'Preventivo da Revisionare clonato da ' + offOrig.Z_NomeUnivoco__c;
						newCasePreventivo.PreventivoRevisione__c = offCloned.Id;
						caseRevisoneList[0].Status = 'Chiuso';
						caseRevisoneList[0].NotediSistema__c = 'Ticket chiuso per clonazione. Nuovo Preventivo: ' + offCloned.Name;
						//openAndCloseCases.add(newCasePreventivo);
						//openAndCloseCases.add(caseRevisoneList[0]);
						system.debug('latrapClonaCase ' + newCasePreventivo);
						system.debug('latrapClonaCase caseRevisoneList[0] ' + caseRevisoneList[0]);
						insert newCasePreventivo;
						update caseRevisoneList[0];
					}




					/* 15/09/2015:ABorsani: revisione con prodotti in modalità batch
					Offerta_Utils.InserisciGruppiRigheOfferta(offCloned, listCustGrp, listGrpOff, mapProd);*/
					if(revConProd) {
						if(need2RunBatch) {
							Database.executeBatch(new Batch_ClonaOfferta(new Map<Id, String>{offCloned.Id => selRevType}),1);
						}
						else {
							ClonaOffertaOtf(offCloned.Id, selRevType);
						}
					}

					//update new Z_RichiestaPreventivo__c(id= offOrig.Z_Richiesta_Preventivo__c, Z_Stato__c='Richiesta Revisione');

				} //if(!duplicaTestata)

				if(!iswarning)
					retPage = new PageReference('/'+offCloned.Id);
				else {
					pageRefNewOff = new PageReference('/'+offCloned.Id);
				}

			}//if(!isVariante)

			//Decomment for Test
			//Database.rollback(sp);

			return retPage;

		}
		catch(Exception e){

			if(sp!=null)
				Database.rollback(sp);

			SystemMessage.messageError(SystemMessage.getWellFormedMessage(e));
			return null;
		}
	}

	public PageReference goToNewOff() {
		return pageRefNewOff;
	}

	public void ClonaOffertaOtf(Id idOfferta, String selectedRevType) {
		Offerta_Utils.errorWrap result = new Offerta_Utils.errorWrap(); //Wrapper for errors
		Z_Offerta__c off = [SELECT Id, Z_RichiestaPrevOrig__c,Name, Z_Listino_ID__c, Z_Listino__c, Z_Listino__r.Z_Listino__c,
								Z_ListinoGG__c, Z_ListinoGG__r.Z_Listino__c, Z_ListinoGG_ID__c, Z_Tipo__c, /* // BICSWITCHON aggiungere HW Opportunity__r.Vendita_Diretta__c,*/ Sistema_Origine__c
							FROM Z_Offerta__c WHERE Id =: idOfferta];
		Database.QueryLocator gruppiOfferta = Offerta_Utils.retrieveGruppiOfferta(new Set<Id>{off.Z_RichiestaPrevOrig__c});
		// Get an iterator
		Database.QueryLocatorIterator goIterator =  gruppiOfferta.iterator();
		// Iterate over the records
		//MRicotta Segnalazione clonazione O-2020-061324-Quadri-006
		/*while (goIterator.hasNext())
		{
			Offerta_Utils.errorWrap res = Offerta_Utils.clonaGruppiRigheOfferta(off, (Z_Gruppo_Offerta__c)goIterator.next(), selectedRevType, result.mapOffInvalidProductId, result.mapIdOffRes);
			result.mapOffInvalidProductId = res.mapOffInvalidProductId;
			result.mapIdOffRes = res.mapIdOffRes;
		}*/
		Map<Id,Z_Gruppo_Offerta__c> mapGrpOff = new Map<Id, Z_Gruppo_offerta__c>();
		while (goIterator.hasNext())
		{
			Z_Gruppo_Offerta__c grpOff = (Z_Gruppo_Offerta__c)goIterator.next();
			mapGrpOff.put( grpOff.Id, grpOff);
		}
		Offerta_Utils.errorWrap res = Offerta_Utils.clonaGruppiRigheOfferta(off, mapGrpOff, selectedRevType, result.mapOffInvalidProductId, result.mapIdOffRes);
		result.mapOffInvalidProductId = res.mapOffInvalidProductId;
		result.mapIdOffRes = res.mapIdOffRes;

		//TestWarning
		//result.mapIdOffRes.put(off.Id, 'Prodotto scartato, messaggio di test');

		//Generazione warning di segnalazione scarti
		if(result.mapIdOffRes.containsKey(off.Id)){

			iswarning = true;
			String warningError = 'Prodotti scartati\n';
			for(String prdMsg: result.mapIdOffRes.get(off.Id).split(';'))
				warningError+='\t'+prdMsg+'\n';

			SystemMessage.messageWarning(warningError);
		}
	}

	private class CustGrpRighe{

	}
}