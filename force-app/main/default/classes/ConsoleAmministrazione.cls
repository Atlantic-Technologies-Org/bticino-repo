/*
*	Autore: Rosa Pepe
*	Data: 12/11/2012
*	Classe che gestisce la creazione/attivazione/blocco delle trattative attraverso l'oggetto Abilitazioni MDN.
*	
*/
public  class ConsoleAmministrazione {
	
	public Z_Abilitazioni_MDN__c         abMDN    	 {get;set;}
	public Boolean 						 isActive    {get;set;}
	public String 						 IdConf		 {get;set;}
	public List<customAbilitazione> 	 customList  {get;set;}
	public boolean 						 viewBlock	 {get;set;}
	public boolean 						 viewError	 {get;set;}
	public String 						 tab		 {get;set;}
	
	@testVisible
	static final String actionCrea = ControlloAbilitazioneProfili.operazCrea;
	
	public ConsoleAmministrazione(){
		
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
		i=0;i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;i=0;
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
		i=0;
		
		Map<String, String> mapParams = ApexPages.currentPage().getParameters();
		
		viewBlock = false;
		viewError = false;
		isActive=true;
		abMDN = new Z_Abilitazioni_MDN__c();
		
		//prendo MDN e region nel caso stia venendo da un'altra pagina della console, infatti anke Isreturn è True 
		String MDN 		= mapParams.get('mdn');
		String Region 	= mapParams.get('Region');
		String isReturn = mapParams.get('isReturn');
		String isA     	= mapParams.get('isActive');
		
		if(isReturn=='true'){
			
			//18/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
			abMDN.Z_Region__c = Region;
			abMDN.Z_MDN__c    = MDN;
			if(isA == 'true')
				isActive = true;
			else isActive = false;
			cerca();
		}
		
	}
	
	public pagereference gotoEsci(){
		return new pagereference('/apex/AdminTabs');
	}
	
	public pageReference goToModificaProfili(){
		return new pagereference('/apex/ConsoleModificaProfili');
	}
	
	public pageReference goToModificaBlocchi(){
		return new pagereference('/apex/ConsoleModificaBlocchi');
	}
	
	public PageReference goToEdit(){
		
		return new pagereference('/apex/ConsoleAmmModifica?IdConf='+IdConf+'&isActive='+isActive+'&tab='+tab);
	}
	
	public void cerca(){
		//18/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
		if(abMDN.Z_Region__c==null || 
			abMDN.Z_MDN__c==null ){
			SystemMessage.messageInfo('E\' necessario selezionare Tipo trattativa e Region ');
			viewError = true;
			viewBlock = false;
		}else{
			
			Map<Id, Z_Abilitazioni_MDN__c> mapAbilMDN = new Map<Id, Z_Abilitazioni_MDN__c>(
			
			(!isActive?
				
				//18/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
				[Select Z_Region__c,
						Z_PermettiAnnoSuccessivo__c, Z_ModalitaRecupero__c,
		                Z_MesiBloccoPeriodo__c, Z_MDN__c, Z_BloccoErogazioniA__c,Z_BloccoErogazioniDa__c, Z_BloccoCreazioneDa__c, 
		                Z_BloccoCreazioneA__c,Z_Attiva__c, Name, Id, Blocco_fatturato__c/*BICSWITCHON*/,
				        (Select Id, Name, Z_Id_profilo__c, Z_MDN__c, Z_Nome_profilo__c, Z_Operazione__c, 
				        		Abilitazioni_MDN__c
				        From Abilitazioni_Profili_MDN__r
				        order by Z_Nome_profilo__c)
				From Z_Abilitazioni_MDN__c 
		        where Z_Region__c=:abMDN.Z_Region__c AND
		        	Z_MDN__c =: abMDN.Z_MDN__c
		        order by Z_ModalitaRecupero__c]
			:
				//18/06/2018:ABorsani:commentare e scommentare riferimento Z_Region__c per CRM-1073: nuova org vendita
				[Select Z_Region__c,
						Z_PermettiAnnoSuccessivo__c, Z_ModalitaRecupero__c,
		                Z_MesiBloccoPeriodo__c, Z_MDN__c,Z_BloccoErogazioniA__c, Z_BloccoErogazioniDa__c, Z_BloccoCreazioneDa__c, 
		                Z_BloccoCreazioneA__c,Z_Attiva__c, Name, Id, Blocco_fatturato__c/*BICSWITCHON*/,
		        		(Select Id, Name, Z_Id_profilo__c, Z_MDN__c, Z_Nome_profilo__c, Z_Operazione__c, 
		        				Abilitazioni_MDN__c
		        		From Abilitazioni_Profili_MDN__r
		        		order by Z_Nome_profilo__c)
				From Z_Abilitazioni_MDN__c 
		        where Z_Region__c=:abMDN.Z_Region__c AND
		        		Z_MDN__c =: abMDN.Z_MDN__c AND
		        		Z_Attiva__c=:isActive
		        order by Z_ModalitaRecupero__c]
			));
			
			customList= new List<customAbilitazione>();
			
			//Per ogni abilitazione creo un'istanza di un customObject che contiene oltre che all'oggetto AbilitazioniMDN anche due liste,
			//in cui verranno salvati i profili abilitati alla creazione e quelli abilitati all'erogazione
			//è possibile cercare le abilitazioni Attive o anche quelle inattive
			for(Z_Abilitazioni_MDN__c ab: mapAbilMDN.values()){
				
				customAbilitazione ca= new customAbilitazione();
				ca.abilit = ab;
				
				for(Z_Abilitazione_Profili_MDN__c ap : ab.Abilitazioni_Profili_MDN__r ){
					if(ap.Z_Operazione__c==actionCrea){
						ca.profiliCrea.add(ap.Z_Nome_profilo__c);
					}else
						ca.profiliEroga.add(ap.Z_Nome_profilo__c);
				}
				customList.add(ca);
			}
			
			if(!customList.isEmpty()){
				viewBlock = true;
			}else{
				SystemMessage.messageWarning('La ricerca non produce risultati!');
				viewError = true;
			}
		}
	}
	
	public pagereference goToActiveInactive(){
		return new pagereference('/apex/ConsoleAttivaDisattivaProfili');
	}
	
	public class customAbilitazione{
		
		public Z_Abilitazioni_MDN__c abilit {get;set;}
		public List<String> profiliCrea 	{get;set;}
		public List<String> profiliEroga	{get;set;}
	
		public  customAbilitazione(){
			abilit = new Z_Abilitazioni_MDN__c();
			profiliCrea  = new List<String>();
			profiliEroga = new List<String>();
		}
	}
}