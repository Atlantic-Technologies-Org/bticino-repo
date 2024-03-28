/*
*	Autore: Rosa Pepe
*	Data:   12/11/2012
*
*	La classe gestisce l'attivazione e la disattivazione delle abilitazioni. E' possibile ricercare le abitizioni attraverso vari filtri.
*/
public class ConsoleAttivaDisattivaProfili {
	
	public Z_Abilitazioni_MDN__c              filtro  {get;set;}
	public List<Z_Abilitazioni_MDN__c>         abMDN  {get;set;}
	public List<customAbilit> 				   labil  {get;set;}
	public boolean 						   viewTable  {get;set;}
	public boolean 						   viewtutti  {get;set;}
	public boolean 						 viewnessuno  {get;set;}
	public List<SelectOption>           filtroAttivo  {get;set;}
	public String 						   filtroAtt  {get;set;}
	
	@testVisible
	static final String optAll 			= 'Tutti'; 
	
	@testVisible
	static final String optAllActive 	= 'Attive'; 
	
	@testVisible
	static final String optAllInactive 	= 'Non Attive'; 
	
	public ConsoleAttivaDisattivaProfili(){
		
		filtro 			= new Z_Abilitazioni_MDN__c();
		abMDN 			= new List<Z_Abilitazioni_MDN__c>();
		labil 			= new List<customAbilit>();
		viewTable		= false;
		viewtutti		= true;
		viewnessuno		= false;
		filtroAttivo 	= new List<SelectOption>();
		filtroAttivo.add(new SelectOption(optAll, optAll));
		filtroAttivo.add(new SelectOption(optAllActive, optAllActive));
		filtroAttivo.add(new SelectOption(optAllInactive, optAllInactive));
	}
	
	boolean isNotBlank(String value){
		
		return String.isNotBlank(value);
	}
	
	String andOp(String value){
		
		return (String.isNotBlank(value)? ' AND ': '');
	}
	
	public void cerca(){
		
		system.debug('$$$ filtroAtt : '+filtroAtt);
		
		//Creo la query in base ai filtri selezionati
		String query='Select Z_Region__c, Z_PermettiAnnoSuccessivo__c, Z_ModalitaRecupero__c,Z_MesiBloccoPeriodo__c,'+
						'Z_MDN__c, Z_BloccoErogazioniA__c,Z_BloccoErogazioniDa__c, Z_BloccoCreazioneDa__c,Z_BloccoCreazioneA__c,'+
						'Z_Attiva__c, Name, Id '+
					'From Z_Abilitazioni_MDN__c';
		
		//19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
		boolean isRegSpec 		= isNotBlank(filtro.Z_Region__c),
				isMDNSpec		= isNotBlank(filtro.Z_MDN__c),
				isModRecSpec 	= isNotBlank(filtro.Z_ModalitaRecupero__c);
		
		String	mdn 		= filtro.Z_MDN__c,
				//19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
				region		= filtro.Z_Region__c,
				modRec		= filtro.Z_ModalitaRecupero__c,
				whereClause = '';
		
		if(isRegSpec || isMDNSpec || filtroAtt!=optAll || isModRecSpec){
			
			if(isMDNSpec)
				whereClause += andOp(whereClause)+ ' Z_MDN__c = :mdn';	 
		    
			if(isRegSpec)
				whereClause += andOp(whereClause)+' Z_Region__c = :region';
						
			if(filtroAtt==optAllActive)
				whereClause+= andOp(whereClause)+ ' Z_Attiva__c = true';
			else
				if(filtroAtt==optAllInactive)
					whereClause+= andOp(whereClause)+' Z_Attiva__c = false';
								
			if(isModRecSpec) 
				whereClause += andOp(whereClause)+' Z_ModalitaRecupero__c = :modRec';
		}
		
		query += (isNotBlank(whereClause)?' where '+whereClause :'');
		query += ' order by Z_Region__c, Z_MDN__c,Z_ModalitaRecupero__c';
		system.debug('$$$ query ' +query);
		
		labil.clear();
		abMDN = Database.query(query);
		
		if(!abMDN.isEmpty())
			viewTable=true;
	    else{
	    	viewTable=false;
			SystemMessage.messageInfo('La ricerca non produce risultati!');
		}
	    
		for(Z_Abilitazioni_MDN__c ca: abMDN){
			customAbilit c 	= new customAbilit();
			c.abil 			= ca;
			c.isSelect 		= false;
			labil.add(c);
		}
	}
	
	public void goTo(){
	
	}
	
	// permette di selezionare tutti i risultati
	public void tutti(){
		
		selectAllValues(true);
	}
	
	// permette di deselezionare tutti i risultati
	public void nessuno(){
		
		selectAllValues(false);
	}
	
	void selectAllValues(boolean isSel){
		
		for(customAbilit a: labil)
			a.isSelect = isSel;
			
		viewnessuno	= isSel;
		viewtutti	= !isSel;
	}
	
	public PageReference gotoEsci(){
		return new Pagereference('/apex/ConsoleAmministrazione');
	}
	
	//attraverso questo metodo, tutti i record selezionati verranno attivati impostando su ogni record dell'oggetto Abilitazioni MDN il flag Z_Attiva__c a true
	public void goToActive(){
		
		updateAbilitazioni(true);
	}
	
	//attraverso questo metodo, tutti i record selezionati verranno disattivati impostando su ogni record dell'oggetto Abilitazioni MDN il flag Z_Attiva__c a false
	public void goToInactive(){
		
		updateAbilitazioni(false);
	}
	
	void updateAbilitazioni(boolean isActive){
		
		List<Z_Abilitazioni_MDN__c> toUpd = new List<Z_Abilitazioni_MDN__c>();
		
		for(customAbilit ca: labil){
			if(ca.isSelect){
				
				Z_Abilitazioni_MDN__c a = ca.abil.clone(true,false);
				a.Z_Attiva__c = isActive;
				toUpd.add(a);
			}
		}
		
		system.debug('$$$ toUpd' + toUpd);
		update toUpd;
		
		cerca();
		
		viewnessuno	= false;
		viewtutti	= true;
	}
	
	public class customAbilit{
		
		public Z_Abilitazioni_MDN__c 	abil 		{get; set;}
	 	public Boolean 					isSelect  	{get; set;}
	 	
	 	public customAbilit(){
	 		
	 		abil = new Z_Abilitazioni_MDN__c();
	 	}
	}
}