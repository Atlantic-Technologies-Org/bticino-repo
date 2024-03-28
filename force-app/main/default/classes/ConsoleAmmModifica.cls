/*
* 	Autore: Rosa Pepe
*	Data: 12/11/2012
*	La classe controlla la modeifica di una abilitazione. Selezionando una tripletta MDR-MDN-Region, viene data la possibilità all'utente di settare
	quali sono i profili abilitati alla creazione di quel tipo di trattativa e è profili abilitati alla sua creazione.
	E' inoltre possibile inserire le date di blocco e il flag permetti anno successivo.
*
*/
public class ConsoleAmmModifica {
	
	public String 						idConfig	{get;set;}
	public Z_Abilitazioni_MDN__c 		abil		{get;set;}
	
	Map<String, Id>	profCrea;
	Map<String, Id> profEroga;
	List<Profile> 	listaProf;
	
	public Integer				cont				{get;set;}
	public List<Tab> 			listaTab		  	{get;set;}
	public List<String> 		listProfSelCrea 	{get; set;}
	public List<String> 		listProfSelEroga 	{get; set;}
	public String 				filtroSelezionato   {get; set;}
	public String 				filtro              {get; set;}
	public List<String>         listProfCrea 		{get; set;}
	public List<String>   		listProfErog 		{get; set;}
	public String        		isActive			{get; set;}
	public String        		TabSel				{get; set;}
	public Integer 				numtab				{get; set;}
	
	@testVisible
	static final String sep = '-';
	
	@testVisible
	static final String actionCrea = ControlloAbilitazioneProfili.operazCrea;
	
	@testVisible
	static final String actionEroga = ControlloAbilitazioneProfili.operazErog;
	
	public ConsoleAmmModifica(){
		
		Map<String, String> mapParams = ApexPages.currentPage().getParameters();
		
		idConfig 	=  mapParams.get('IdConf');
		isActive	=  mapParams.get('isActive');
		//mi serve per capire quale tab attivare in base a quale MDR è stata selezionata per la modifica
		TabSel		=  mapParams.get('tab');
		
		//scarico il record che ho selezionato nella pagina precedente tramite il suo id
		//18/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
		abil = [Select Z_Region__c,
							Z_PermettiAnnoSuccessivo__c, Z_ModalitaRecupero__c,
			                Z_MesiBloccoPeriodo__c, Z_MDN__c, Z_BloccoErogazioniA__c,Z_BloccoErogazioniDa__c, Z_BloccoCreazioneDa__c, 
			                Z_BloccoCreazioneA__c,Z_Attiva__c, Name, Id, Blocco_fatturato__c/*BICSWITCHON*/
			   	From Z_Abilitazioni_MDN__c 
			    where Id =:idConfig];
		
		//scarico la lista di tutti i profili da visualizzare nella pagina per poter creare le abilitazioni
 		listaProf = [Select Id, Name From Profile];
 		
		//creo una mappa con le abilitazioni esistenti da usare nel for di costruzione dehli oggetti custom	        
		Map<String, Z_Abilitazione_Profili_MDN__c> abAttive = new Map<String, Z_Abilitazione_Profili_MDN__c>();
		
		//18/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
		for(Z_Abilitazione_Profili_MDN__c op: [Select Id, Name, Z_Id_profilo__c, Z_MDN__c, Z_Nome_profilo__c, Z_Operazione__c,
														Abilitazioni_MDN__r.Z_Region__c,
														Abilitazioni_MDN__r.Z_ModalitaRecupero__c 
			        						   	From Z_Abilitazione_Profili_MDN__c
			        						   	where Z_MDN__c=:abil.Z_MDN__c AND
														Abilitazioni_MDN__r.Z_Region__c=:abil.Z_Region__c
												order by Z_Nome_profilo__c ]){
			abAttive.put(op.Z_Nome_profilo__c+sep+op.Abilitazioni_MDN__r.Z_ModalitaRecupero__c+sep+op.Z_Operazione__c,op);       						   	
		}
		
		List<String> modRecupero= new List<String>();
		
       	// Creo tanti TAB quante sono le modalità di recupero attive
        Integer cont=0;
        listaTab = new List<Tab>();
        
        Map<String, Integer> conteggio 		= new Map<String, Integer>();
        Map<String,Tab> mappainsTab 		= new Map<String,Tab>();
        Map<String,String> confrontoCrea 	= new Map<String,String>(); 
        Map<String,String> confrontoEroga 	= new Map<String,String>(); 
        
        // Ciclo tutte le abilitazioni in modo da creare i tab, per ognuno di esso associo i profili che possono creare e quelli che possono erogare
        //18/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
		for( Z_Abilitazioni_MDN__c f : [Select 	Z_Region__c,
												Z_PermettiAnnoSuccessivo__c, Z_ModalitaRecupero__c,
								                Z_MesiBloccoPeriodo__c, Z_MDN__c, Z_BloccoErogazioniA__c,
								                Z_BloccoErogazioniDa__c, Z_BloccoCreazioneDa__c, 
								                Z_BloccoCreazioneA__c,Z_Attiva__c, Name, Id, Blocco_fatturato__c/*BICSWITCHON*/,
										        (Select Id, Name, Z_Id_profilo__c, Z_MDN__c, Z_Nome_profilo__c, Z_Operazione__c, 
										        		Abilitazioni_MDN__c
										        From Abilitazioni_Profili_MDN__r
										        order by Z_Nome_profilo__c)
										From Z_Abilitazioni_MDN__c 
								        where Z_Region__c=:abil.Z_Region__c AND
								        		Z_MDN__c =: abil.Z_MDN__c AND
								        		Z_Attiva__c=true
								        order by Z_ModalitaRecupero__c]){
			
			String s = f.Z_ModalitaRecupero__c;
			
		  	if(!mappainsTab.containsKey(s)){
	    		
		    	Tab newtab = new Tab();
		    	Z_Abilitazioni_MDN__c newAb = new Z_Abilitazioni_MDN__c();
		    	newtab.AbMDN 		= f;
		    	newtab.etichetta 	= s;
		    	conteggio.put(s,cont);
		    	
				for(Z_Abilitazione_Profili_MDN__c a:f.Abilitazioni_Profili_MDN__r)
					if(a.Z_Operazione__c ==actionCrea){
						confrontoCrea.put(s+sep+a.Z_Nome_profilo__c,s+sep+a.Z_Nome_profilo__c);
						newtab.lProfCrea.add(new selectOption(a.Z_Id_profilo__c,a.Z_Nome_profilo__c));
						system.debug('$$$ newtab:  '+ newtab);
					}else{
						confrontoEroga.put(s+sep+a.Z_Nome_profilo__c,s+sep+a.Z_Nome_profilo__c);
						newtab.lProfErog.add(new selectOption(a.Z_Id_profilo__c, a.Z_Nome_profilo__c));
					}
				
				for(Profile p: listaProf)
					if(p.Name.startsWith('Z_')) {
						
						if(!confrontoCrea.containsKey(s+sep+p.Name))
							newtab.tuttiProfCrea.add(new SelectOption(p.Id,p.Name));
							
						if(!confrontoEroga.containsKey(s+sep+p.Name))
							newtab.tuttiProfEroga.add(new SelectOption(p.Id,p.Name));							
					}
				
	    		listaTab.add(newtab);
	    		cont++;
	    		mappainsTab.put(s,newTab);
	    	}
	    }
	    
	    numtab = conteggio.get(TabSel);
	} 
	
	public void changeProfCrea(){
		
		listProfCrea.clear();
		getProf();
	}
	
	public List<Selectoption> getProf(){
		
		listProfCrea.clear();
		filtroSelezionato = '%\'%'+filtroSelezionato+'%\'';
		List<Selectoption> options = new List<Selectoption>();
		
		for(Z_Abilitazione_Profili_MDN__c op: [Select Id, Name, Z_Id_profilo__c, Z_MDN__c, Z_Nome_profilo__c, Z_Operazione__c,Abilitazioni_MDN__c 
			        						   From Z_Abilitazione_Profili_MDN__c
			        						   where  Z_Operazione__c=:actionCrea AND
			        						   			Z_Nome_profilo__c like: filtroSelezionato])
			listProfCrea.add(op.Z_Nome_profilo__c);
		system.debug('$$$ options: '+options);
		return options;
	}
	
	public PageReference save(){
		
		Savepoint sp;
		PageReference retPage;
		
		try{
			
			List<Z_Abilitazioni_MDN__c> 		listAbilToIns 	= new List<Z_Abilitazioni_MDN__c>();
			List<Z_Abilitazione_Profili_MDN__c> lprof 			= new List<Z_Abilitazione_Profili_MDN__c>();
			
			//18/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
			List<Z_Abilitazioni_MDN__c> abilitazioniEsistenti= new List<Z_Abilitazioni_MDN__c>(
					[Select Z_Region__c,
							Z_PermettiAnnoSuccessivo__c, Z_ModalitaRecupero__c,
							Z_MesiBloccoPeriodo__c, Z_MDN__c, Z_BloccoErogazioniA__c,Z_BloccoErogazioniDa__c, Z_BloccoCreazioneDa__c, 
							Z_BloccoCreazioneA__c,Z_Attiva__c, Name, Id, Blocco_fatturato__c/*BICSWITCHON*/
				      From Z_Abilitazioni_MDN__c 
				      where Z_Region__c=:abil.Z_Region__c AND
				      		Z_MDN__c =: abil.Z_MDN__c AND
				      		Z_Attiva__c =true]);
			
			Integer Err =0;
			for(Tab t: listaTab) {
				
				system.debug('$$$ t '+t.AbMDN);
				if(t.AbMDN.Z_BloccoCreazioneDa__c > t.AbMDN.Z_BloccoCreazioneA__c){
					t.AbMDN.Z_BloccoCreazioneDa__c.addError('Data non corretta!');
					Err++;
				}
				
				if(t.AbMDN.Z_BloccoErogazioniDa__c>t.AbMDN.Z_BloccoErogazioniA__c){
					t.AbMDN.Z_BloccoErogazioniDa__c.addError('Data non corretta!');
					Err++;
				}
				
				if(Err==0){
					
					Z_Abilitazioni_MDN__c toIns = generaAbilitazioneMDN(t.AbMDN, t.etichetta, abil);										
					system.debug('$$$ toIns '+toIns);
					
					generaAbilitazioneProfilo(lprof, t.lProfCrea, actionCrea, t.etichetta, abil);
					
					generaAbilitazioneProfilo(lprof, t.lProfErog, actionEroga, t.etichetta, abil);
					listAbilToIns.add(toIns);
				}
			}
			
			system.debug('$$$ listAbilToIns : '+ listAbilToIns);
			
			if(Err==0){
				
				sp = Database.setSavepoint();
				
				delete abilitazioniEsistenti;
				insert listAbilToIns;
				insert lprof;
				
				listAbilToIns.clear();
				lprof.clear();
				
				//18/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
				retPage = new PageReference('/apex/ConsoleAmministrazione?isReturn=true&mdn='+abil.Z_MDN__c+
											'&Region='+abil.Z_Region__c+
											'&isActive='+isActive);
			}
		
		}catch(Exception e){
				
			systemMessage.messageError(e);	
			
			if(sp!=null)
				Database.rollback(sp);
		}
		
		return retPage;
	}
	
	public static Z_Abilitazioni_MDN__c generaAbilitazioneMDN(Z_Abilitazioni_MDN__c AbMDN, String label,
															Z_Abilitazioni_MDN__c abil){
			 	
		//18/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
	 	return new Z_Abilitazioni_MDN__c(Z_Attiva__c 			= true,
										Z_BloccoCreazioneA__c 	= AbMDN.Z_BloccoCreazioneA__c,
										Z_BloccoCreazioneDa__c 	= AbMDN.Z_BloccoCreazioneDa__c,
										Z_BloccoErogazioniA__c 	= AbMDN.Z_BloccoErogazioniA__c,
										Z_BloccoErogazioniDa__c = AbMDN.Z_BloccoErogazioniDa__c,
										Z_MesiBloccoPeriodo__c  = AbMDN.Z_MesiBloccoPeriodo__c,
										Z_PermettiAnnoSuccessivo__c = AbMDN.Z_PermettiAnnoSuccessivo__c,
										Blocco_fatturato__c 	= AbMDN.Blocco_fatturato__c,//BICSWITCHON
										Z_ModalitaRecupero__c  	= label,
										Z_MDN__c 				= abil.Z_MDN__c
										,Z_Region__c 			= abil.Z_Region__c
										);
	}
	
	public static void generaAbilitazioneProfilo(List<Z_Abilitazione_Profili_MDN__c> lprof, List<SelectOption> listSOProfili,
												String action, String etichetta, Z_Abilitazioni_MDN__c abil){
		
		for(SelectOption so: listSOProfili){
					
			//18/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
			Z_Abilitazione_Profili_MDN__c prof 	= new Z_Abilitazione_Profili_MDN__c(
							Z_ExternalID__c		= abil.Z_Region__c+
													sep+abil.Z_MDN__c+sep+etichetta+sep+so.getLabel()+sep+action,
							Z_Id_profilo__c 	= so.getValue(),
							Z_Nome_profilo__c 	= so.getLabel(),
							Z_Operazione__c 	= action,
							Abilitazioni_MDN__r = new Z_Abilitazioni_MDN__c(Z_ExternalID__c	= abil.Z_Region__c+
																								sep+abil.Z_MDN__c+sep+etichetta));
							
			system.debug('$$$ prof   '+prof);
			lprof.add(prof);
		}
	}
	
	public PageReference annulla(){
		
		//18/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
		return new PageReference('/apex/ConsoleAmministrazione?isReturn=true&mdn='+abil.Z_MDN__c+
								'&Region='+abil.Z_Region__c+
								'&isActive='+isActive);
	}
	
	public class Tab{
		
		public List<SelectOption>   tuttiProfCrea 	{get; set;}
		public List<SelectOption>   tuttiProfEroga 	{get; set;}
		public List<SelectOption>   lProfCrea 		{get; set;}
		public List<SelectOption>   lProfErog 		{get; set;}
		public Integer   			posit 			{get; set;}
		public Z_Abilitazioni_MDN__c AbMDN    		{get; set;} 
		public String 				etichetta 		{get; set;}
		
		public Tab(){
			
			lProfErog 		= new List<SelectOption>();
		    lProfCrea		= new List<SelectOption>();
			tuttiProfCrea	= new List<SelectOption>();
			tuttiProfEroga	= new List<SelectOption>();
		}
	}
}