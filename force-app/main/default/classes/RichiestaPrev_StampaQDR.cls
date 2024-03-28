/*
*	Autore:			Andrea Borsani
*	Data creazione: 25/09/2017
*	Descrizione:	Contiene la logica per la stampa in PDF dei QDR
*	Classi di test:	Test_RichiestaPrevNew
*
**/
public with sharing class RichiestaPrev_StampaQDR {

 	public Z_Offerta__c 	off			{get; set;}
 	public List<CustGruppo> listCustGrp	{get; set;}

 	public CustGruppo custGrp	{get; set;}

 	Id rpId, fornId, idPrev;

 	public String ftcFirstName	{get; set;}
 	public String ftcLastName	{get; set;}
 	public String ftcCodice		{get; set;}
 	public String ftcEmail		{get; set;}
 	public String prevRegion	{get; set;}
 	public String tipoTrasp		{get; set;}
 	public String sSconto		{get; set;}
 	public String sManOraria	{get; set;}
 	public String commessa		{get; set;}

 	//public String sTotPrezzoRR		{get; set;}
	//public String sTotNettoMatQDR	{get; set;}
	//public String sTotCostoTrasf	{get; set;}
	//public String sTotPrezzoVendUnit{get; set;}
	public String sTotPrezzoVendTot	{get; set;}

	public String sTotPos			{get; set;}
	public String sTotQty			{get; set;}

	public	String	emailCertSchemi	{get; set;}

	public RichiestaPrev_StampaQDR(ApexPages.StandardController stdCtrl){

		try{

			listCustGrp = new List<CustGruppo>();

			Map<String, String> mapParams = ApexPages.currentPage().getParameters();

			for(String key: mapParams.keySet()){
				if(key.toLowerCase()==RichiestaPrev_PreviewStampaQDR.paramFornId)
					fornId = mapParams.get(key);
				if(key.toLowerCase()=='idprev')
					idPrev = mapParams.get(key);

			}


			rpId = stdCtrl.getId();

			system.debug('$$$ rpId '+rpId+' - fornId '+fornId + ' idPrev ' + idPrev + ' RichiestaPrev_PreviewStampaQDR.statusOff ' + RichiestaPrev_PreviewStampaQDR.statusOff + 'tipo ' + Cost.RP_SISTEMA_QUADRI);

			//25/06/2018:ABorsani: commentare e scommentare riferimento per campo Z_Region__c CRM-1073: nuova org vendita
			List<Z_Offerta__c> listOff = [select id,
												/*Dario Buitta 2023-12-01 Pulizia
												Z_Richiesta_Preventivo__r.Name, Z_Richiesta_Preventivo__r.Z_ViaCantiere__c, Z_Richiesta_Preventivo__r.Z_FTC__r.FirstName,
												Z_Richiesta_Preventivo__r.Z_FTC__r.LastName, Z_Richiesta_Preventivo__r.Z_FTC__r.Email,
												Z_Richiesta_Preventivo__r.Z_FTC__r.Z_Cod_FTC_RM__c,*/
												Z_TrasportoTipo__c, Z_Sconto__c,
                                                Opportunity__r.Name,Opportunity__r.Cantiere_via__c,Opportunity__r.Owner.FirstName,Opportunity__r.Owner.LastName,Opportunity__r.Owner.Email,
                                                Opportunity__r.Owner.Z_Cod_FTC_RM__c,
												Z_Area__c, Z_PersonaContatto__c, Z_TrasportoCAP__c,Z_TrasportoCitta__c,Z_TrasportoIndirizzo__c, //, Z_Region__c
												Z_TrasportoTelefono__c, Z_DescrLavoro__c, Z_CittaCantiere__c, Z_IndirizzoCantiere__c,
												Z_TrasportoProvincia__c, Z_DataConsegna__c, Z_NumCommessa__c, Z_EmailCertSchemi__c, Z_ConsegnaPresso__c
											from Z_Offerta__c
											where Opportunity__c = :rpId and
													Z_tipo__c=:Cost.RP_SISTEMA_QUADRI and
													Z_Stato__c in :RichiestaPrev_PreviewStampaQDR.statusOff];
			System.debug('LATRAP my listoff ' + listOff);

			if(!listOff.isEmpty()){

				if(idPrev!=null){
					Map<Id, Z_Offerta__c> offMap = new Map<Id, Z_Offerta__c>();
					for(Z_Offerta__c prev : listOff){
						offMap.put(prev.Id,prev);
					}
					off = offMap.get(idPrev);

				} else {
					off = listOff[0];
				}

				commessa		=	off.Z_NumCommessa__c;
				emailCertSchemi	=	off.Z_EmailCertSchemi__c;

				//01/04/2021:ABorsani:	added to avoid ERR_RESPONSE_HEADERS_MULTIPLE_CONTENT_DISPOSITION
				// 						00045935 Errore BIC
				String oppName = off.Opportunity__r.Name;
				oppName = String.isNotBlank(oppName)? oppName.replaceAll(',','.'): oppName;
				//

				Apexpages.currentPage().getHeaders().put('content-disposition', 'attachment; filename=QDR_'+oppName+'.pdf');

				tipoTrasp 	= StringUtilities.removeNull(off.Z_TrasportoTipo__c);
				sSconto		= String.valueOf(Util_Decimal.getFieldValue(off.Z_Sconto__c));

				//Estrazione dati FTC
				User ftcUser = off.Opportunity__r.Owner;

				ftcFirstName	= (ftcUser!=null? StringUtilities.removeNull(ftcUser.firstName):'');
				ftcLastName		= (ftcUser!=null? StringUtilities.removeNull(ftcUser.lastName):'');
				ftcEmail		= (ftcUser!=null? StringUtilities.removeNull(ftcUser.Email):'');
				ftcCodice		= (ftcUser!=null? 'Cod. '+StringUtilities.removeNull(ftcUser.Z_Cod_FTC_RM__c):'');

				//25/06/2018:ABorsani: sostituzione campo Z_Region__c con Z_Area__c CRM-1073: nuova org vendita
				prevRegion		= StringUtilities.removeNull(off.Z_Area__c);//Z_Region__c);

				decimal maxValue, totPrezzoVendTot=0, totPos=0, totQty=0;

				//Estrazione gruppi offerta QDR e calcolo dei totali da mostrare in tabella
				//15/01/2019:ABorsani: sostituzione campo Z_CostoTrasformazioneQDR__c con Z_CostoTrasf__c
				//						00022372 - Sostituzione Costo Trasformazione Stampa QDR
				for(Z_Gruppo_offerta__c grpOff: [select Z_Fornitore__c, Z_Fornitore__r.Name, Z_Fornitore__r.Z_Posta_Elettronica__c,
														Z_Fornitore__r.BillingStreet, Z_Fornitore__r.BillingState,
														Z_Fornitore__r.ADSF__HouseNumber__c, Z_Fornitore__r.BillingCity,
														Z_Descrizione__c, Z_Quantita__c, Z_TotaleListino__c, Z_PrezNetMatQDR__c,
														Z_PrezzoAcqFornitoreQDR__c, TotPrezzoAcqFornitoreQDR__c,
														Z_CostoTrasf__c, //Z_CostoTrasformazioneQDR__c,
														Z_PrezzoAcqForn__c, Z_TotPrezzoAcqForn__c,
														Z_MaxCostoManodoperaSTC__c, Z_ODL__c
												from Z_Gruppo_offerta__c
												where Z_Offerta__c=:off.Id and
														Z_QuadroMontatoCablato__c=true and
														Z_QDR__c = true and
														Z_Fornitore__c=:fornId
												order by Z_IdGruppo__c]){

					totPos++;
					custGrp = new CustGruppo(grpOff, (integer)totPos);
					listCustGrp.add(custGrp);

					maxValue = (maxValue==null? grpOff.Z_MaxCostoManodoperaSTC__c:
									(grpOff.Z_MaxCostoManodoperaSTC__c>maxValue? grpOff.Z_MaxCostoManodoperaSTC__c : maxValue));

					totPrezzoVendTot 	+= custGrp.prezzoVendTot;
					totQty 				+= custGrp.qty;

				} //for(Z_Gruppo_offerta__c grpOff

				String myDecSep = '.',
					 	myThSep = ',';

				sTotPos				= StringUtilities.formatValueCustomSep(Util_Decimal.getFieldValue(totPos), 2, myDecSep, myThSep);
				sTotQty 			= StringUtilities.formatValueCustomSep(Util_Decimal.getFieldValue(totQty), 2, myDecSep, myThSep);

				system.debug('$$$ totPrezzoVendTot '+totPrezzoVendTot);
				sTotPrezzoVendTot 	= StringUtilities.formatValueCustomSep(Util_Decimal.getFieldValue(totPrezzoVendTot), 2, myDecSep, myThSep);
				system.debug('$$$ sTotPrezzoVendTot '+sTotPrezzoVendTot);

				sManOraria = (maxValue!=null? StringUtilities.formatLocalValue(maxValue, 2, '.'): null);

			}else
				custGrp = new CustGruppo(new Z_Gruppo_offerta__c(), 0);

		}catch(Exception e){

			systemMessage.messageError(e);
		}
	}

	public class CustGruppo{

		public String sPrezzoRR			{get; set;}
		public String sNettoMatQDR		{get; set;}
		public String sCostoTrasf		{get; set;}
		public String sPrezzoVendUnit	{get; set;}
		public String sPrezzoVendTot	{get; set;}

		public String sPos				{get; set;}
		public String descr				{get; set;}
		public String sQty				{get; set;}
		public String sNumODL			{get; set;}

		public String fornName			{get; set;}
		public String fornBillStreet	{get; set;}
		public String fornBillCityState	{get; set;}
		public String fornEmail			{get; set;}

		public decimal prezzoVendTot;
		public decimal qty;

		public CustGruppo(Z_Gruppo_offerta__c grpOff, integer pos){

			descr = grpOff.Z_Descrizione__c;
			pos++;

			String myDecSep = '.',
					myThSep = ',';

			sPos 			= 'Pos. '+(pos>9?'':'0')+ String.valueOf(pos);

			qty				= Util_Decimal.getFieldValue(grpOff.Z_Quantita__c);
			sQty 			= StringUtilities.formatValueCustomSep(qty, 2, myDecSep, myThSep);

			sNumODL			= StringUtilities.removeNull(grpOff.Z_ODL__c);

			sPrezzoRR 		= StringUtilities.formatValueCustomSep(Util_Decimal.getFieldValue(grpOff.Z_TotaleListino__c), 2, myDecSep, myThSep);
			sNettoMatQDR 	= StringUtilities.formatValueCustomSep(Util_Decimal.getFieldValue(grpOff.Z_PrezNetMatQDR__c), 2, myDecSep, myThSep);

			//15/01/2019:ABorsani: sostituzione campo Z_CostoTrasformazioneQDR__c con Z_CostoTrasf__c
			//						00022372 - Sostituzione Costo Trasformazione Stampa QDR
			//sCostoTrasf		= StringUtilities.formatValueCustomSep(Util_Decimal.getFieldValue(grpOff.Z_CostoTrasformazioneQDR__c), 2, myDecSep, myThSep);
			sCostoTrasf		= StringUtilities.formatValueCustomSep(Util_Decimal.getFieldValue(grpOff.Z_CostoTrasf__c), 2, myDecSep, myThSep);
			//
			//LATRAP 27.11.2019 prima veniva passato sempre grpOff.Z_PrezzoAcqForn__c
			sPrezzoVendUnit = grpOff.Z_PrezzoAcqFornitoreQDR__c!=null?StringUtilities.formatValueCustomSep(grpOff.Z_PrezzoAcqFornitoreQDR__c, 2, myDecSep, myThSep):StringUtilities.formatValueCustomSep(Util_Decimal.getFieldValue(grpOff.Z_PrezzoAcqForn__c), 2, myDecSep, myThSep);

			//LATRAP 27.11.2019 prima veniva passato sempre grpOff.Z_TotPrezzoAcqForn__c
			prezzoVendTot	= grpOff.TotPrezzoAcqFornitoreQDR__c!=null?grpOff.TotPrezzoAcqFornitoreQDR__c:Util_Decimal.getFieldValue(grpOff.Z_TotPrezzoAcqForn__c);
			sPrezzoVendTot	= StringUtilities.formatValueCustomSep(prezzoVendTot, 2, myDecSep, myThSep);

			fornName		= grpOff.Z_Fornitore__r.Name;

			String value	= grpOff.Z_Fornitore__r.ADSF__HouseNumber__c;
			fornBillStreet	= StringUtilities.removeNull(grpOff.Z_Fornitore__r.BillingStreet);
			fornBillStreet	+= (String.isNotBlank(fornBillStreet)? ' ':'') + StringUtilities.removeNull(value);

			value 			= grpOff.Z_Fornitore__r.BillingState;
			fornBillCityState = StringUtilities.removeNull(grpOff.Z_Fornitore__r.BillingCity);
			fornBillCityState += (String.isNotBlank(fornBillCityState)? ' ':'')+ (String.isNotBlank(value)? ' - '+value:'');

			value = grpOff.Z_Fornitore__r.Z_Posta_Elettronica__c;
			fornEmail		= StringUtilities.removeNull(value);
		}
	}

}