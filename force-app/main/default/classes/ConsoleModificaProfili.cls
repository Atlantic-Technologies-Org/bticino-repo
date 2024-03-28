/**
*	Autore: Rosa Pepe	
*	Data: 12/11/12
*	
*	Classe che consente la modifica dei profili abilitati alla creazione/Erogazione di trattative.
*	Data una certa MDN vengono filtrate le sole MDR attive per tale trattativa. Al salvataggio la modifica viene attivata su tutte le Region esistenti.
*
*/
public class ConsoleModificaProfili {
	
	Map <String, Id> profCrea;
	Map <String, Id> profEroga;
	public List<Z_Abilitazioni_MDN__c> 	lAbilit 			{get;set;}
	public List<String> 				modalitaRec			{get; set;}
	public List<SelectOption> 			lModRec				{get; set;}
	public List<SelectOption> 			lModRecSel			{get; set;}
	public List<SelectOption> 			abScelta			{get; set;}
	public List<Profile> 				listaProf 			{get; set;}
	public Z_Abilitazioni_MDN__c 		abil 				{get; set;}
	public Map<String,String> 			Allpr				{get; set;}
	public List<SelectOption> 			listProfSelCrea 	{get; set;}
	public List<SelectOption> 			listProfSelEroga 	{get; set;}
	public String 						filtroSelezionato   {get; set;}
	public String 						filtro              {get; set;}
	public List<String>   				listProfCrea 		{get; set;}
	public List<SelectOption>   		AllProf 			{get; set;}
	public List<String>  				listProfErog 	    {get; set;} 
	public List<customProfile>  		listaCustom 		{get; set;}
	public boolean 						viewPanel			{get; set;}
	
	@testVisible
	static final String sep = '-';
	
	@testVisible
	static final String actionCrea = ControlloAbilitazioneProfili.operazCrea;
	
	@testVisible
	static final String actionEroga = ControlloAbilitazioneProfili.operazErog;
	
	public ConsoleModificaProfili(){
		
		integer i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		
		viewPanel 	= false;
		abil		= new Z_Abilitazioni_MDN__c();
		AllProf 	= new List<SelectOption>();
		Allpr 		= new Map<String,String>();
		listaProf 	= [Select Id, Name From Profile order by Name];
			
		for(Profile p : listaProf){
			if(p.Name.startsWith('Z_')){
				AllProf.add(new selectOption(p.Id, p.Name));
				Allpr.put(p.Id,p.Name);
			}
		}
		
		listProfSelCrea = new  List<SelectOption>();
		listProfSelEroga  = new  List<SelectOption>();
		
		Schema.DescribeFieldResult fieldResult =  Z_Abilitazioni_MDN__c.Z_ModalitaRecupero__c.getDescribe();
   		List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
   		lModRec 	= new List<SelectOption>();
   		lModRecSel 	= new List<SelectOption>();
   		modalitaRec = new List<String>();
   		
   		for(Schema.PicklistEntry pe : ple){
			lModRec.add(new selectOption(pe.getLabel(),pe.getLabel()));
			system.debug('$$$ lRegion: '+ lModRec);
		}
		
		system.debug('$$$ MDR selezionata= '+abScelta);
		system.debug('$$$ profili crea selezionati= '+listProfSelCrea);
		system.debug('$$$ profili Eroga selezionati= '+listProfSelEroga);
	}
	
	public PageReference salvaProfili(){
		
		Savepoint sp;
		PageReference retPage;
		
		try{
			system.debug('$$$$ abil.Z_MDN__c= '+ abil.Z_MDN__c);
			system.debug('$$$$ MDR selezionata abScelta= '+abScelta); 
			system.debug('$$$$ profili crea selezionati= '+listProfSelCrea);
			system.debug('$$$$ profili Eroga selezionati= '+listProfSelEroga);
			system.debug('$$$$ sono nel salva');
			
			List<String> filtroMDRSel = new List<String>();
			for(SelectOption so: lModRecSel){
				filtroMDRSel.add(so.getLabel());
			}
			
			//18/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
			lAbilit=[Select Z_Region__c,
							Z_PermettiAnnoSuccessivo__c, Z_ModalitaRecupero__c,
				                Z_MesiBloccoPeriodo__c, Z_MDN__c, Z_BloccoErogazioniA__c,Z_BloccoErogazioniDa__c, Z_BloccoCreazioneDa__c, 
				                Z_BloccoCreazioneA__c,Z_Attiva__c, Name, Id, 
				        (Select Id, Name, Z_Id_profilo__c, Z_MDN__c, Z_Nome_profilo__c, Z_Operazione__c, 
				        		Abilitazioni_MDN__c From Abilitazioni_Profili_MDN__r)
						From Z_Abilitazioni_MDN__c 
				        where Z_MDN__c =: abil.Z_MDN__c AND
				        		Z_ModalitaRecupero__c IN:filtroMDRSel AND
				        		Z_Attiva__c=true];
			system.debug('$$$ lAbilit:  '+ lAbilit);
			
			Map<String,Z_Abilitazioni_MDN__c> mapTripletta = new Map<String,Z_Abilitazioni_MDN__c>();
			for(Z_Abilitazioni_MDN__c mdn :lAbilit){
				
				//18/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
				if(!mapTripletta.containsKey(mdn.Z_Region__c+
											sep+mdn.Z_MDN__c+sep+mdn.Z_ModalitaRecupero__c)){
					mapTripletta.put(mdn.Z_Region__c+
									sep+mdn.Z_MDN__c+sep+mdn.Z_ModalitaRecupero__c, mdn);
				}
			}
			
			sp = Database.setSavepoint();
			delete lAbilit;
			
			List<String> modalitaRec = new List<String>();
	   		for(SelectOption so : lModRecSel){
				modalitaRec.add(so.getLabel());
			}
			
			List<String> lRegion = new List<String>();
			ConsoleModificaBlocchi.getListRegion(lRegion);
			
			List<Z_Abilitazione_Profili_MDN__c> lprof 		= new List<Z_Abilitazione_Profili_MDN__c>();
			List<Z_Abilitazioni_MDN__c> 		toInsert 	= new List<Z_Abilitazioni_MDN__c>();
			Z_Abilitazioni_MDN__c fakeAbilMdn = new Z_Abilitazioni_MDN__c();
			
			for(String region: lRegion){
				for(String modRec: modalitaRec){
					if(mapTripletta.containsKey(region+sep+abil.Z_MDN__c+sep+modRec)){
						
						abil.Z_Region__c = region;
						Z_Abilitazioni_MDN__c toIns = ConsoleAmmModifica.generaAbilitazioneMDN(fakeAbilMdn, modrec, abil);
						toInsert.add(toIns);
						
						ConsoleAmmModifica.generaAbilitazioneProfilo(lprof, listProfSelCrea, actionCrea, modRec, abil);
						ConsoleAmmModifica.generaAbilitazioneProfilo(lprof, listProfSelEroga, actionEroga, modRec, abil);
						
						/*
						for(SelectOption soc:listProfSelCrea){
							system.debug('$$$ soc '+soc);
							
							Z_Abilitazione_Profili_MDN__c prof = new Z_Abilitazione_Profili_MDN__c();
							prof.Z_ExternalID__c=s+sep+abil.Z_MDN__c+sep+x+sep+soc.getLabel()+'-Creazione';
							system.debug('$$$ prof.Z_ExternalID__c : '+prof.Z_ExternalID__c);
							prof.Abilitazioni_MDN__r = new Z_Abilitazioni_MDN__c(Z_ExternalID__c=s+sep+abil.Z_MDN__c+sep+x);
							system.debug('$$$ Allpr.get(soc); : '+soc.getLabel());
							prof.Z_Id_profilo__c =soc.getValue();
							prof.Z_Nome_profilo__c = soc.getLabel();
							prof.Z_Operazione__c = 'Creazione';
							system.debug('$$$ prof '+prof);
							lprof.add(prof);
						
						}
						
						for(SelectOption soe:listProfSelEroga){
							
							Z_Abilitazione_Profili_MDN__c prof = new Z_Abilitazione_Profili_MDN__c();
							prof.Z_ExternalID__c=s+sep+abil.Z_MDN__c+sep+x+sep+soe.getLabel()+'-Erogazione';
							system.debug('$$$$$$$$$$$$  prof.Z_ExternalID__c : '+prof.Z_ExternalID__c);
							prof.Abilitazioni_MDN__r = new Z_Abilitazioni_MDN__c(Z_ExternalID__c=s+sep+abil.Z_MDN__c+sep+x);
							prof.Z_Id_profilo__c = soe.getValue() ;
							prof.Z_Nome_profilo__c = soe.getLabel();
							prof.Z_Operazione__c = 'Erogazione';
							system.debug('$$$ prof '+prof);
							lprof.add(prof);
							
						}
						*/
					}
				}
				
			}
			
			system.debug('$$$ toInsert : '+ toInsert);
			insert toInsert;
			
			system.debug('$$$ toInsert : '+ toInsert);
			insert lprof;
				
			toInsert.clear();
			lprof.clear();
			listProfSelCrea.clear();
			listProfSelEroga.clear();
			
			retPage = new PageReference('/apex/ConsoleAmministrazione?isReturn=true&mdn='+abil.Z_MDN__c+
											'&Region='+(String.isNotBlank(abil.Z_Region__c)?abil.Z_Region__c:'')
										);
			
		}catch(Exception e){
			
			if(sp!=null)
				Database.setSavepoint();
				
			systemMessage.messageError(e);
		}
		
		return retPage;
	}
	
	public pagereference Annulla(){
		return new PageReference('/apex/ConsoleAmministrazione');
	}
	
	public void filtraMDR(){
		
		abScelta = new List<SelectOption>();
		Map<String,String> mappa = new Map<String,String>();
		
		for(Z_Abilitazioni_MDN__c a: [Select Z_ModalitaRecupero__c			     
										From Z_Abilitazioni_MDN__c 
								        where Z_MDN__c =: abil.Z_MDN__c AND Z_Attiva__c=true]){
			if(!mappa.containsKey(a.Z_ModalitaRecupero__c)){
				mappa.put(a.Z_ModalitaRecupero__c,a.Z_ModalitaRecupero__c);
				abScelta.add(new SelectOption(a.Z_ModalitaRecupero__c, a.Z_ModalitaRecupero__c));
			}
			
		}
		
		viewPanel =  true;
		system.debug('$$$ onselect abScelta: '+ abScelta);
		lModRecSel.clear();
		listProfSelCrea.clear(); 		
	    listProfSelEroga.clear();
	}
	
	public void changeProfCrea(){
		
		listProfCrea.clear();
		getProf();
	}
	
	public List<Selectoption> getProf(){
		
		listProfCrea.clear();
		filtroSelezionato = '%\'%'+filtroSelezionato+'%\'';
		List<Selectoption> opt = new List<Selectoption>();
		
		for(Z_Abilitazione_Profili_MDN__c op: [Select Id, Name, Z_Id_profilo__c, Z_MDN__c, Z_Nome_profilo__c, Z_Operazione__c,Abilitazioni_MDN__c 
			        						   From Z_Abilitazione_Profili_MDN__c
			        						   where Z_Operazione__c=:actionCrea AND
			        						   		Z_Nome_profilo__c like: filtroSelezionato
			        						   order by Z_Nome_profilo__c])
			listProfCrea.add(op.Z_Nome_profilo__c);
					
		system.debug('$$$ listProfCrea: '+listProfCrea);
		system.debug('$$$ options: '+opt);
		
		return opt;
	}
	
	public class customProfile{
		
		public List<SelectOption>   	tuttiProf 	{get; set;}
		public List<SelectOption>   	lProfCrea 	{get; set;}
		public List<SelectOption>   	lProfErog 	{get; set;}
		public Z_Abilitazioni_MDN__c 	AbMDN		{get;set;} 
		
		public customProfile(){
			
			AbMDN 		= new Z_Abilitazioni_MDN__c();
			lProfErog 	= new List<SelectOption>();
		    lProfCrea	= new List<SelectOption>();
			tuttiProf	= new List<SelectOption>();
		}
		
	}
}