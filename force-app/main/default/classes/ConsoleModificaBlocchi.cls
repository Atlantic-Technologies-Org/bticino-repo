/*
*	Autore Rosa PEPE
*	Data 12/11/12
*	La classe consente di modificare le date in cui gli utenti con un determinato profilo saranno bloccati a creare le trattative con una data MDN-MDR-Region
*
*/
public with sharing class ConsoleModificaBlocchi {
	
	public List<Z_Abilitazioni_MDN__c> lAbilit     {get;set;}
	public Z_Abilitazioni_MDN__c 	   abil        {get;set;}
	public List<customBlocchi>         cblocchi    {get;set;}
	public List<String>                region      {get;set;}
	public boolean 					   viewErr     {get;set;}
	public boolean 					   viewInfo    {get;set;}
	
	public ConsoleModificaBlocchi(){
		
		viewErr 	= false;
		viewInfo	= false;
		cblocchi 	= new List<customBlocchi> ();
		abil 		= new Z_Abilitazioni_MDN__c();
		
		//Scarico le abiloitazioni esistenti
		//19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
		lAbilit=[Select Z_Region__c,
						Z_PermettiAnnoSuccessivo__c, Z_ModalitaRecupero__c,
		                Z_MesiBloccoPeriodo__c, Z_MDN__c, Z_BloccoErogazioniA__c,Z_BloccoErogazioniDa__c, Z_BloccoCreazioneDa__c, 
		                Z_BloccoCreazioneA__c,Z_Attiva__c, Name, Id
		       	From Z_Abilitazioni_MDN__c 
		        where Z_Attiva__c=true order by Z_MDN__c,Z_ModalitaRecupero__c];
		        
		Map<String, Z_Abilitazioni_MDN__c> mappaAbil 	= new Map<String, Z_Abilitazioni_MDN__c>();
		Map<String,List<String>> 			MDN_MDR 	= new Map<String,List<String>>();
		Map<String,String> 					mdrPresente = new Map<String,String>();
		
		// ciclo le abilitazioni per creare una mappa che associa ad ogni MDN-MDR la modalità di recupero corrispondente
		for(Z_Abilitazioni_MDN__c ab: lAbilit){
			if(MDN_MDR.containsKey(ab.Z_MDN__c)){
				if(!mdrPresente.containsKey(ab.Z_MDN__c+'-'+ab.Z_ModalitaRecupero__c)){
					List<String> lista = MDN_MDR.get(ab.Z_MDN__c);
					lista.add(ab.Z_ModalitaRecupero__c);
					mdrPresente.put(ab.Z_MDN__c+'-'+ab.Z_ModalitaRecupero__c,ab.Z_ModalitaRecupero__c);
				}
			}else{
				List<String> l = new List<String>();
				l.add(ab.Z_ModalitaRecupero__c);
				MDN_MDR.put(ab.Z_MDN__c, l);
			}
		}
		
		system.debug('$$$ lAbilit: '+lAbilit);     
		system.debug('$$$ MDN_MDR: '+MDN_MDR);
		system.debug('$$$ mdrPresente: '+mdrPresente);
		
		//Creo per ogni abilitazione un'istanza di un customObject
		for(Z_Abilitazioni_MDN__c abi :  lAbilit){
			if(!mappaAbil.containsKey(abi.Z_MDN__c)){
				
				customBlocchi cb = new customBlocchi();
				cb.AbMDN = new Z_Abilitazioni_MDN__c();
				cb.AbMDN.Z_MDN__c = abi.Z_MDN__c;
				
				for(String x : mdrPresente.KeySet()){
					if(x.split('-').get(0)==abi.Z_MDN__c )
						cb.MDRAttive.add(new SelectOption(x.split('-').get(1),x.split('-').get(1)));
				}
				
				cb.MDRAttive.sort();
				cblocchi.add(cb);
				mappaAbil.put(abi.Z_MDN__c, abi);
			}
		}
		
		region = new List<String>();
		
		getListRegion(region);
	}
	
	public static void getListRegion(List<String> listReg){
		
		//18/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
		Schema.DescribeFieldResult fieldResult = Z_Abilitazioni_MDN__c.Z_Region__c.getDescribe();
  		List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
  		for( Schema.PicklistEntry f : ple)
      		listReg.add(f.getLabel());
      	//listReg.addAll(TestMethod_Data.getListRegionTrattativa());
      	//
	}
	
	//applica a tutti i record la data inserita nel campo generico
	public void toCreaAll(){
		
    	system.debug('$$$ abil.Z_BloccoCreazioneDa__c: '+abil.Z_BloccoCreazioneDa__c);
        for(customBlocchi curr :cblocchi)
            curr.AbMDN.Z_BloccoCreazioneDa__c = abil.Z_BloccoCreazioneDa__c;
             SystemMessage.clearMessages();        
    }
    
    //applica a tutti i record la data inserita nel campo generico
    public void toErogaAll(){
    	   for(customBlocchi curr :cblocchi)
            curr.AbMDN.Z_BloccoErogazioniDa__c = abil.Z_BloccoErogazioniDa__c;
             SystemMessage.clearMessages();
	}
	
	// applica a tutti i record la data inserita nel campo generico
	public void FromCreaAll(){
		
        for(customBlocchi curr :cblocchi)
            curr.AbMDN.Z_BloccoCreazioneA__c = abil.Z_BloccoCreazioneA__c;
             SystemMessage.clearMessages();
            
    }
    
	// applica a tutti i record la data inserita nel campo generico
    public void FromErogaAll (){
    	
		for(customBlocchi curr :cblocchi)
	    	curr.AbMDN.Z_BloccoErogazioniA__c = abil.Z_BloccoErogazioniA__c;
		SystemMessage.clearMessages();
	}
	
	//applica a tutti i record true o false in base a ciò ke è stato inserito nel campo generico
	public void NextYearAll(){
		
		for(customBlocchi curr :cblocchi)
            curr.AbMDN.Z_PermettiAnnoSuccessivo__c = abil.Z_PermettiAnnoSuccessivo__c;
             SystemMessage.clearMessages();
	}
	
	public void saveAll(){
		
		Integer Err =0;
		for(customBlocchi curr :cblocchi){
			if(curr.AbMDN.Z_BloccoCreazioneDa__c > curr.AbMDN.Z_BloccoCreazioneA__c){
				curr.AbMDN.Z_BloccoCreazioneDa__c.addError('Data non corretta!');
				Err++;
			} 
			if(curr.AbMDN.Z_BloccoErogazioniDa__c>curr.AbMDN.Z_BloccoErogazioniA__c){
				curr.AbMDN.Z_BloccoErogazioniDa__c.addError('Data non corretta!');
				Err++;
			}
		}
		
		system.debug('$$$ err: '+Err);
		
		if(Err==0){
			viewInfo = true;
			List<Z_Abilitazioni_MDN__c> toUpd = new List<Z_Abilitazioni_MDN__c>();
			
			for(Z_Abilitazioni_MDN__c a: lAbilit){
				for(customBlocchi curr :cblocchi){
					for(SelectOption s: curr.MDRSel){
						for(String r: region){
							if(a.Z_MDN__c == curr.AbMDN.Z_MDN__c &&
								//19/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
								a.Z_Region__c == r &&
								//
								a.Z_ModalitaRecupero__c== s.getLabel()){
									a.Z_BloccoCreazioneA__c = curr.AbMDN.Z_BloccoCreazioneA__c;
									a.Z_BloccoCreazioneDa__c= curr.AbMDN.Z_BloccoCreazioneDa__c;
									a.Z_BloccoErogazioniA__c = curr.AbMDN.Z_BloccoErogazioniA__c;
									a.Z_BloccoErogazioniDa__c= curr.AbMDN.Z_BloccoErogazioniDa__c;
									a.Z_PermettiAnnoSuccessivo__c = curr.AbMDN.Z_PermettiAnnoSuccessivo__c;
									toUpd.add(a);
							}
						}
					}
				}
			}
			
			system.debug('$$$ toUpd: '+toUpd);
			SystemMessage.messageInfo('Dati salvati correttamente!');
			update toUpd;
			toUpd.clear();
		}
	}
	
	
	public pageReference closePage(){ 
		return new Pagereference('/apex/ConsoleAmministrazione');
	}
	
	public class customBlocchi{
		
		public List<SelectOption>   	MDRAttive 	{get; set;}
		public List<SelectOption>   	MDRSel 		{get; set;}
		public Z_Abilitazioni_MDN__c 	AbMDN    	{get;set;} 
		
		public customBlocchi(){
			MDRAttive	= new List<SelectOption> ();
		   	MDRSel		= new List<SelectOption> ();
		   	AbMDN		= new Z_Abilitazioni_MDN__c();
		}
	}
}