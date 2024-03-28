/**
*	Autore:			Andrea Borsani
*	Data creazione:	27/07/2012
*	Descrizione:	Permette di cambiare il preventivista dopo
*					una prima assegnazione dell'offerta
*
*	Modifica:	13/09/2013:ABorsani: rimossa clausola with sharing per consentire
*				recupero code di preventivazione in modo corretto
*
**/
public /*with sharing*/ class Offerta_CambiaPreventivista {

	Z_Offerta__c offerta;

	public List<Selectoption> 	listPrev 	{get; set;}
	public String				selPrev		{get; set;}
	public boolean 				isError		{get; set;}
	public boolean				isRemovePrev{get; set;}

	Map<Id,Z_Preventivista__c>	mapPrev		{get; set;}

	Enum InCarico	{Richiedente, Preventivista}
	Id codaRichedId, codaPreventivistaId;

	public Offerta_CambiaPreventivista(ApexPages.StandardController stdCtrl){

		try{
			isRemovePrev = false;
			isError 	= false;

			//03/02/2014:ABorsani: aggiunto campo Z_Code_Preventivazione__c e Z_Code_Preventivazione__r.Namess
			//25/06/2018:ABorsani: sostituzione campo Z_Region__c con Z_Area__c CRM-1073: nuova org vendita
			offerta = [select id,Z_tipo__c,
                       		  Opportunity__c,
							  //Z_Richiesta_Preventivo__r.Z_Region__c,
							  //Z_Richiesta_Preventivo__r.Z_Area__c,
							  Opportunity__r.OwnerId,
							  Opportunity__r.Owner.Name,
							Opportunity__r.Area__c,
                       		Z_Preventivista__c, Z_Preventivista__r.Name,
							  Z_Code_Preventivazione__c, Z_Code_Preventivazione__r.Name
				   	   from Z_Offerta__c
				   	   where id= :stdCtrl.getId()];

			//Identifico i preventivisti a cui inoltrare l'offerta

			listPrev = new List<Selectoption>();
			mapPrev = new Map<Id,Z_Preventivista__c>();

			List<Z_Preventivista__c> listPrevCode = new List<Z_Preventivista__c>();
			Offerta__c offCS = Offerta__c.getInstance();

			//Recupero il riferimento alla coda fittizia "Richiedente"
			system.debug('debug1712 ');
			codaRichedId = Offerta_Utils.getCodaRichiedenteId(offCS.Z_CodaRichiedente__c);

			//Recupero il riferimento alla coda "Ente preventivatore" da associare al preventivista
			//25/06/2018:ABorsani: sostituzione campo Z_Region__c con Z_Area__c CRM-1073: nuova org venditaa
			List<Z_Preventivista__c> listCodaPreventivista =[select id, Name, Z_Area__c, //Z_Region__c,
																	Z_Ente__c, Z_Funzione__c
														  from Z_Preventivista__c
														  where Name= :offCS.Z_CodaPreventivista__c
                                                             and Z_Ente__c=:offerta.Z_Tipo__c
														  //Mi assicuro che esista un ente preventivatore per la region dell'offerta
														  //order by Z_Region__c NULLS FIRST
														  order by Z_Area__c NULLS FIRST
														  ];

			//25/06/2018:ABorsani: sostituzione campo Z_Region__c con Z_Area__c CRM-1073: nuova org vendita
			//String offRegion = offerta.Z_Richiesta_Preventivo__r.Z_Area__c;
			String offRegion = offerta.Opportunity__r.Area__c;
			//25/06/2018:ABorsani: sostituzione campo Z_Region__c con Z_Area__c CRM-1073: nuova org vendita
			for(Z_Preventivista__c coda : listCodaPreventivista)
				//if(coda.Name==offCS.Z_CodaPreventivista__c && (coda.Z_Region__c==null || coda.Z_Region__c==offRegion)){
				if(coda.Name==offCS.Z_CodaPreventivista__c && (coda.Z_Area__c==null || coda.Z_Area__c==offRegion)){
					codaPreventivistaId = coda.Id;
					break;
				}

			system.debug('mydeb codaRichedId=' + codaRichedId + ' codaPreventivistaId ' + codaPreventivistaId);
			if(codaRichedId==null || codaPreventivistaId==null){
				systemMessage.messageError('Non esistono la coda del Richiedente/Preventivista: contattare l\'amministratore del sistema');
				isError = true;
				return;
			}

			if(offerta.Z_Code_Preventivazione__c == codaRichedId){//Richiedente

				//25/06/2018:ABorsani: sostituzione campo Z_Region__c con Z_Area__c CRM-1073: nuova org vendita
				listPrevCode = [Select Id, Z_Funzione__c,OwnerId
								From Z_Preventivista__c
								where Z_Preventivista__c = true and
									  (Z_Ente__c = :offerta.Z_tipo__c or Z_ente__c =null)
									  //and (Z_Region__c = :offerta.Z_Richiesta_Preventivo__r.Z_Region__c or Z_Region__c=null)
									  //and (Z_Area__c = :offerta.Z_Richiesta_Preventivo__r.Z_Area__c or Z_Area__c=null)
									and (Z_Area__c = :offerta.Opportunity__r.Area__c or Z_Area__c=null)
                                order by Name];

				addPreventivista();

			}else{

				//Verifico se "In carico a" comprende una coda sia un ente di preventivazione (ad es. "Ente Preventivatore")
				//25/06/2018:ABorsani: sostituzione campo Z_Region__c con Z_Area__c CRM-1073: nuova org vendita
				List<Z_Preventivista__c>  listPrevPrev= [Select Id, Z_Funzione__c,OwnerId
													 	From Z_Preventivista__c
													 	where id =:offerta.Z_Code_Preventivazione__c and Z_Preventivista__c = true and
													 		(Z_Ente__c = :offerta.Z_tipo__c or Z_ente__c =null) and
								  							//(Z_Region__c = :offerta.Z_Richiesta_Preventivo__r.Z_Region__c or Z_Region__c=null)
								  							//(Z_Area__c = :offerta.Z_Richiesta_Preventivo__r.Z_Area__c or Z_Area__c=null)
                                                         	(Z_Area__c = :offerta.Opportunity__r.Area__c or Z_Area__c=null)
													 	];

				if(!listPrevPrev.isEmpty()){//"In carico a" è un ente di preventivazione

						addRichiedente();
						getCodeWorkflow(listPrevCode, offerta.Z_Code_Preventivazione__c);
				}else
					//Devo recuperare il padre della coda selezionata
					getCodeWorkflow(listPrevCode, offerta.Z_Code_Preventivazione__c);
			}

			mapPrev.clear();


			Map<String, Schema.PickListEntry>   mapFunzioneEntry    = new Map<String, Schema.PickListEntry>();

		   for(Schema.PicklistEntry pe:    Z_Preventivista__c.Z_Funzione__c.getDescribe().getPicklistValues()){

			   if(pe.isActive()){

				   mapFunzioneEntry.put(pe.getValue().toLowerCase(), pe);
			   }
		   }

		   String tmpFunzValue, tmpFunzLbl;
		   for(Z_Preventivista__c prev: listPrevCode){

			   //18/01/2019:ABorsani: sostituita versione per "22294 - Sistemi Preventivazione"
			   //listPrev.add(new Selectoption(prev.Id,prev.Z_Funzione__c));
			   tmpFunzValue    = String.isNotBlank(prev.Z_Funzione__c)?prev.Z_Funzione__c.toLowerCase(): '';
			   tmpFunzLbl      = mapFunzioneEntry.containsKey(tmpFunzValue)? mapFunzioneEntry.get(tmpFunzValue).getLabel(): '';
			   //system.debug('### tmpFunzLbl '+tmpFunzLbl+' - tmpFunzValue '+tmpFunzValue+ '- mapFunzioneEntry.keySet() '+mapFunzioneEntry.keySet());

			   listPrev.add(new Selectoption(prev.Id,String.isNotBlank(tmpFunzLbl)?tmpFunzLbl: prev.Z_Funzione__c));
			   //system.debug('### sistema '+sistema+' - defaultFunzioneEnte '+defaultFunzioneEnte+' - prev.Z_Funzione__c '+prev.Z_Funzione__c);
			   //

			   mapPrev.put(prev.Id, prev);
		   }

			/*
			for(Z_Preventivista__c prev: listPrevCode){
				listPrev.add(new Selectoption(prev.Id,prev.Z_Funzione__c));
				mapPrev.put(prev.Id, prev);
			}*/

		}catch(Exception e){
			isError = true;
			SystemMessage.MessageError(e);
		}

	}

	void addRichiedente(){
		listPrev.add(new Selectoption(InCarico.Richiedente.name(),Cost.RP_FUNZIONE_RICHIEDENTE+': '+offerta.Opportunity__r.Owner.Name));
		//listPrev.add(new Selectoption(InCarico.Richiedente.name(),Cost.RP_FUNZIONE_RICHIEDENTE+': '+offerta.Z_Richiesta_Preventivo__r.Owner.Name));
	}

	void addPreventivista(){

		if(offerta.Z_Preventivista__c!=null)
			listPrev.add(new Selectoption(InCarico.Preventivista.name(),Cost.RP_FUNZIONE_PREVENTIVISTA+': '+ offerta.Z_Preventivista__r.Name));
	}

	void getCodeWorkflow(List<Z_Preventivista__c> listPrevCode, Id idCodaPrev){

		boolean showPrev = false;

		system.debug('$$$ idCodaPrev '+idCodaPrev);

		//25/06/2018:ABorsani: sostituzione campo Z_Region__c con Z_Area__c CRM-1073: nuova org vendita
		for(Z_WorkflowCoda__c wc: [Select Id, Z_PreventivistaA__c, Z_PreventivistaA__r.Z_Funzione__c,
										  Z_PreventivistaA__r.OwnerId, Z_MostraPreventivista__c
								   From Z_WorkflowCoda__c
								   where Z_PreventivistaDa__c=:idCodaPrev and
								   		(Z_PreventivistaA__r.Z_Ente__c = :offerta.Z_tipo__c or Z_PreventivistaA__r.Z_ente__c =null)
								  		 //and (Z_PreventivistaA__r.Z_Region__c = :offerta.Z_Richiesta_Preventivo__r.Z_Region__c or Z_PreventivistaA__r.Z_Region__c=null)
								  //and (Z_PreventivistaA__r.Z_Area__c = :offerta.Z_Richiesta_Preventivo__r.Z_Area__c or Z_PreventivistaA__r.Z_Area__c=null)
                                   and (Z_PreventivistaA__r.Z_Area__c = :offerta.Opportunity__r.Area__c or Z_PreventivistaA__r.Z_Area__c=null)
								   ]){

			if(wc.Z_MostraPreventivista__c)
				showPrev = true;

			listPrevCode.add(new Z_Preventivista__c(id=wc.Z_PreventivistaA__c,
													Z_Funzione__c=wc.Z_PreventivistaA__r.Z_Funzione__c,
													OwnerId = wc.Z_PreventivistaA__r.OwnerId
													));
		}

		if(showPrev)
			addPreventivista();
	}

	public PageReference CambiaPreventivista(){

		PageReference retPage;

		try{

			//Z_Offerta__c off = new Z_Offerta__c(Id=offerta.Id,Z_Preventivista__c=null);
			Z_Offerta__c off = new Z_Offerta__c(Id=offerta.Id);//,Z_Stato__c=Cost.OFFERTA_STAGE_DaAssegnare

			if(isRemovePrev)
				off.Z_Preventivista__c=null;

			//Assegno l'offerta al richiedente
			if(selPrev==InCarico.Richiedente.name()){

				//off.ownerId = offerta.Z_Richiesta_Preventivo__r.OwnerId;
				off.ownerId = offerta.Opportunity__r.OwnerId;
				//04/02/2014:ABorsani: aggiunto filtro sull'assegnazione del titolare
				off.Z_Code_preventivazione__c= codaRichedId;

			}else
				//Assegno l'offerta al preventivista
				if(selPrev==InCarico.Preventivista.name()){

					off.ownerId = offerta.Z_Preventivista__c;
					//05/02/2014:ABorsani: commentato
					//off.Z_Code_Preventivazione__c = null;
					off.Z_Code_Preventivazione__c = codaPreventivistaId;

				}//Assegno l'offerta per il valore selezionato
				else{

				Z_Preventivista__c tmpPrev = mapPrev.get(selPrev);

				//04/02/2014:ABorsani: aggiunto filtro sull'assegnazione del titolare
				//off.ownerId = (tmpPrev.Id==codaRichedId? offerta.Z_Richiesta_Preventivo__r.OwnerId: tmpPrev.OwnerId);
				off.ownerId = (tmpPrev.Id==codaRichedId? offerta.Opportunity__r.OwnerId: tmpPrev.OwnerId);
				//off.ownerId = tmpPrev.OwnerId;
				//Aggiorno il campo "In carico a", riassegnando il record all'eventuale coda
				off.Z_Code_Preventivazione__c = tmpPrev.Id;
			}

			//13/09/2013:ABorsani:l'aggiornamento dell'offerta avviene solo se
			// l'utente ha i permessi per modificare il record: in questo modo
			//impedisco che l'offerta possa essere ripresa da chiunque
			//non abbia più la visibilità del record
			//update off;
			WithSharing_Utilities.updateOfferta(off);

			retPage = new PageReference('/'+offerta.Id);
		}catch(Exception e){

			SystemMessage.messageError(e);
		}

		return retPage;
	}


}