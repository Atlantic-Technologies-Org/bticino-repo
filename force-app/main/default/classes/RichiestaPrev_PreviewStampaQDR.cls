/*
*	Autore:			Andrea Borsani
*	Data creazione: 25/09/2017
*	Descrizione:	Contiene la logica per l'anteprima di stampa in PDF dei QDR
*
**/
public with sharing class RichiestaPrev_PreviewStampaQDR {

    Id rpId;
    Set<Id> setFornId = new Set<Id>();

    public static String noSel = '-1';
    public boolean error 				{get; set;}
    public List<SelectOption> listSO 	{get; set;}
    public String soSel					{get; set;}

    public String urlPage				{get; set;}
    public boolean showScript			{get; set;}

	public List<SelectOption> listQdr 	{get; set;}
	public String qdrSel					{get; set;}

    public static String paramFornId = 'fornId';

    public static List<String> listStatusRP = new List<String>{Cost.RP_STAGE_ORDACQ,
																Cost.RP_STAGE_ACCETTATA_NOTRATT,
																Cost.RP_STAGE_APPROVATA,
																Cost.RP_STAGE_PERSA};

	public static List<String> statusOff = new List<String>{Cost.OFFERTA_STAGE_InOfferta,
															Cost.OFFERTA_STAGE_ORDACQ,
															Cost.OFFERTA_STAGE_ACCRICHVAR};

	public static List<String> statoRichiestaQDROff = new List<String>{Cost.OFFERTAQDR_APPROVATA};

	public Boolean bDisableAll {get;set;} // BICSWT-1099 18-03-2021

    public RichiestaPrev_PreviewStampaQDR(ApexPages.StandardController stdCtrl){

    	try{

    		error 		= false;
    		showScript 	= false;
			bDisableAll = false; // BICSWT-1099 18-03-2021

    		listSO = new List<SelectOption>();
			soSel = noSel;
			listQdr = new List<SelectOption>();


    		rpId = stdCtrl.getId();

    		//Estrazione offerte quadro da poter stampare 
    		List<Z_Offerta__c> listOff = [SELECT id, Name, Z_NomeUnivoco__c, Opportunity__r.OliCreationInProgress__c, Opportunity__r.OLIProcessesByBatchUpdSC__c, Opportunity__r.Stato__c, Opportunity__r.RecordTypeDevName__c  FROM Z_Offerta__c WHERE Opportunity__c=: rpId  AND Z_tipo__c=:Cost.RP_SISTEMA_QUADRI AND Z_Stato__c IN :statusOff ];
			//AND
			//											Z_StatoRichiestaQuadri__c IN :statoRichiestaQDROff

    		//Si procede all'estrazione dei gruppi QDR in presenza di almeno un'offerta valida (dovrebbe essercene al massimo 1 sola)
            system.debug('DEBUG4PRINT listOff ' + listOff);
			Id fornId;
    		if(!listOff.isEmpty()){
				// START BICSWT-1099 18-03-2021
				if(listOff[0].Opportunity__r.OliCreationInProgress__c){
					bDisableAll = true;
					systemMessage.messageWarning(System.Label.NegoziazioneInCorso);
				}
				if(listOff[0].Opportunity__r.OLIProcessesByBatchUpdSC__c>0){
					bDisableAll = true;
					systemMessage.messageWarning(System.Label.ScontiInCorso);
				}
				// END BICSWT-1099 18-03-2021
				//START BICSWT-1223: 22/10/2021
				if(listOff[0].Opportunity__r.Stato__c=='Gara' && (listOff[0].Opportunity__r.RecordTypeDevName__c).contains('Lavoro')){
					bDisableAll = true;
					systemMessage.messageWarning(System.Label.No_Richiesta_Quadri_Gara);
				}
				//END  BICSWT-1223: 22/10/2021
				Integer countOfferta = 0;
				for(Z_Offerta__c off : listOff){


					//Z_Offerta__c off = listOff[0];

					String supplFieldName = sObjectType.Z_Gruppo_offerta__c.Fields.Z_Fornitore__c.Name;


					//Map<Id, Account> mapAccForn = new Map<Id, Account>();


					listQdr.add(new SelectOption(''+off.Id,off.Z_NomeUnivoco__c));


					//Raggruppmamento fornitori
					for(AggregateResult ar: [select id, name, Z_Fornitore__c, Z_Fornitore__r.Name namef
											from Z_Gruppo_offerta__c
											where Z_Offerta__c=:off.Id and
													Z_QuadroMontatoCablato__c=true and
													Z_QDR__c = true and
													Z_Fornitore__c!=null
											group by Z_Fornitore__c, Z_Fornitore__r.Name, Name, id]){
						countOfferta++;

						//if(countOfferta==1){/*BICSWt-1113*/
							fornId = (ID)ar.get(supplFieldName);

							setFornId.add(fornId);
							//mapAccForn.put(fornId, (String)ar.get('name'));
							listSO.add(new SelectOption(''+fornId+'_'+off.Id,(String)ar.get('namef')));
							//listSO.add(new SelectOption(''+fornId+'_'+off.id,(String)ar.get('namef')+ ' ' + (String)ar.get('name')));
						if(countOfferta==1){/*BICSWt-1113*/
							soSel = fornId+'_'+off.Id;
						}


					}
					if(countOfferta==0){
						listSO = new List<SelectOption>{new SelectOption(noSel, 'Nessun fornitore trovato')};
						soSel = noSel;
					}

				}
				qdrSel = listQdr[0].getValue();
    		} //if(!listOff.isEmpty())

    	}catch(Exception e){

    		error = true;
    		systemMessage.messageError(e);
    	}
    }




	public void ricalcolaFornitori(){
		//Raggruppmamento fornitori
		listSO = new List<SelectOption>();
		String supplFieldName = sObjectType.Z_Gruppo_offerta__c.Fields.Z_Fornitore__c.Name;
		Integer countGroup = 0;
		for(AggregateResult ar: [select Z_Fornitore__c, Z_Fornitore__r.Name namef from Z_Gruppo_offerta__c where Z_Offerta__c=:qdrSel and Z_QuadroMontatoCablato__c=true and Z_QDR__c = true and Z_Fornitore__c!=null  group by Z_Fornitore__c, Z_Fornitore__r.Name]){

			countGroup++;
			Id fornId = (ID)ar.get(supplFieldName);

			setFornId.add(fornId);
			//mapAccForn.put(fornId, (String)ar.get('name'));

			listSO.add(new SelectOption(''+fornId+'_'+qdrSel,(String)ar.get('namef')));
			if(countGroup == 1)
				soSel = fornId+'_'+qdrSel;

		}
		if(countGroup == 0){
			listSO = new List<SelectOption>{new SelectOption(noSel, 'Nessun fornitore trovato')};
			soSel = noSel;
		}
	}

    public void invokePrint(){

		String idForn = soSel;
		String idPreventivo = '';

		if(soSel.contains('_')){
			String[] soSelList = soSel.split('_');
			 idForn = soSelList[0];
			 idPreventivo = soSelList[1];
		}





    	PageReference retPage = new PageReference('/apex/RichiestaPrev_StampaQDR?idPrev='+idPreventivo+'&id='+rpId+'&'+paramfornId+'='+idForn);

    	if(soSel!=noSel){

    		urlPage 	= Url.getSalesforceBaseUrl().toExternalForm()+ retPage.getUrl();
    		showScript 	= true;
    	}else{

    		urlPage 	= null;
    		showScript 	= false;
    	}

    	system.debug('$$$ invokePrint '+urlPage);
    }

	public void invokePrintQDR(){
		//action="{!URLFOR('/apex/RichiestaPrev_StampaRichQuadri', null, [id=Opportunity.Id])}"

		PageReference retPage = new PageReference('/apex/RichiestaPrev_StampaRichQuadri?id='+rpId+'&qdrId='+qdrSel);

		urlPage 	= Url.getSalesforceBaseUrl().toExternalForm()+ retPage.getUrl();
		showScript 	= true;

		system.debug('$$$ invokePrintQDR '+urlPage);
	}
	
    public void hideScript(){

    	showScript = false;
    }
}