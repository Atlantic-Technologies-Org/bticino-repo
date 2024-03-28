/*
*	Autore:			Andrea Borsani
*	Data creazione: 28/05/2013
*	Descrizione:	Contiene la logica per la stampa in PDF della "Richiesta Quadri"
*
**/
public with sharing class RichiestaPrev_StampaRichQuadri {

	public Opportunity 				opp				{get; set;}
	public Z_Offerta__c				off				{get; set;}
	public List<custGrpOff> 		listCustGrpOff	{get; set;}
	public Id						richPrevId		{get; set;}
	public String						prevId		{get; set;}
	public User 					usFTC			{get; set;}
	public User 					usFTCQuadri		{get; set;}
	public String fornitoreName {get; set;}
	public String fornitoreIdC {get; set;}


	
	String[] codClienteSede;
	public String		codiceCliente	{get; set;}
	public String		codiceSede		{get; set;}
	
	public String		dtConsegna		{get; set;}
	public String		dtOrd			{get; set;}
	
	public Z_Offerta__c getOfferta(){
		
		if(richPrevId!=null){

			List<Z_Offerta__c> listOff = Offerta_Utils.getOffertaQuadri(richPrevId, false, false);

			listCustGrpOff = new List<custGrpOff>();
			system.debug('prevId = ' + prevId + ' richPrevId = ' + richPrevId );
			if(!listOff.isEmpty()){

				if(prevId!=null){
					Map<Id, Z_Offerta__c> offMap = new Map<Id, Z_Offerta__c>();
					for(Z_Offerta__c prev : listOff){
						offMap.put(prev.Id,prev);
					}
					off = offMap.get(prevId);

				} else {
					off = listOff[0];
				}


				Integer countFornitori = 0;
				fornitoreName = '';
				fornitoreIdC = '';
				for(AggregateResult ar: [select Z_Fornitore__c, Z_Fornitore__r.Name namef, Z_Fornitore__r.Z_Codice_Fornitore__c idCf
				from Z_Gruppo_offerta__c
				where Z_Offerta__c=:off.Id AND Z_Fornitore__c!=null
				group by Z_Fornitore__c,  Z_Fornitore__r.Name , Z_Fornitore__r.Z_Codice_Fornitore__c]){
					countFornitori++;
					fornitoreName = (String)ar.get('namef');
					fornitoreIdC= (String)ar.get('idCf');
				}

				if(countFornitori!=1){
					fornitoreName =  '';
					fornitoreIdC = '';
				}



				//06/10/2014:ABorsani:applico ordinamento su nuovo campo
				for(Z_Gruppo_offerta__c grpOff : [Select Name, Z_Descrizione__c, Z_AccessoPost__c, Z_GradoProtezioneIP__c, Z_PosizMorset__c,Z_FormaSegreg__c, Z_ArrivoCavi__c, Z_NumPosizione__c, Z_Quantita__c,Z_DataInvio__c,Z_Totale_GG_FTC__c/*BICSWT-1013*/, Z_Fornitore__r.Name From Z_Gruppo_offerta__c where Z_Offerta__c=:off.Id and Z_QuadroMontatoCablato__c=true and Z_DaInviare__c = true order by Z_NumGruppo__c]){listCustGrpOff.add(new custGrpOff(grpOff));}

				Offerta_Utils.RichQuadri_IndTrasporto(off);
	
				usFTC = [select id, Name, Z_CodiceFTCeSic__c//Z_Cod_FTC_RM__c 
						from User 
						where id=:off.Opportunity__r.OwnerId]; 
				
                if(off.Z_FTCQuadri__c!=null){usFTCQuadri =[ select id, Name, Z_CodiceFTCeSic__c from User where id=:off.Z_FTCQuadri__c];}
                else{usFTCQuadri = usFTC;}
					
				
                if(off.Z_DataConsegna__c!=null){dtConsegna = off.Z_DataConsegna__c.format();}
                if(off.Z_DataOrdine__c!=null){dtOrd = off.Z_DataOrdine__c.format();}
                
				if(off.Z_Cliente_GGVD__c!=null){codClienteSede 	= off.Z_Cliente_GGVD__r.Z_IDCliente__c.split('-');codiceCliente = codClienteSede[0];codiceSede = codClienteSede[1];}
                else if(off.Opportunity__r.Account__c!=null){codClienteSede = off.Opportunity__r.Account__r.Z_IDCliente__c.split('-');codiceCliente = codClienteSede[0];codiceSede = codClienteSede[1];}
			}
			
		} //if(richPrevId!=null)
		
		return off;
	}
	
	public class custGrpOff{	
		public Z_Gruppo_Offerta__c grpOff{get; set;}		
		public String sDataInvio{get{ return grpOff.Z_DataInvio__c!=null? grpOff.Z_DataInvio__c.format():'';}}
        
		public custGrpOff(Z_Gruppo_Offerta__c grpOff){
            this.grpOff = grpOff;
        }
	}
}