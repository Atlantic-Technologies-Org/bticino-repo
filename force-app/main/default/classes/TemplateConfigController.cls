/**
*
* Autore: 	   Carmine Barbuto
* Data: 	   18/11/2010
* Descrizione: Classe per la configurazione delle dipendenze 
*			   Parametri Caso - Email Template. Viene fornita
*			   una maschera per un settaggio facilitato.
*
**/
public class TemplateConfigController {
	
	public List<CustomParam>     oldConfig	{get; set;}
	public List<CustomParam> 	 newConfig	{get; set;}
	
	public Integer 	newCondCount			{get; set;}
	public Boolean	noNewCond				{get; set;}
	public Boolean	newCondSaved			{get; set;}
	
	public String	toDelete				{get; set;}
	public String	toUpdate				{get; set;}
	
	public Integer	cloneId					{get; set;}
	
	public String	folderName				{get; set;}
	
	/* COSTRUTTORE */
	public TemplateConfigController(){
		
		oldConfig	 = new List<CustomParam>();
		newConfig 	 = new List<CustomParam>();
		newCondCount = 0;
		noNewCond	 = true;
		newCondSaved = false;
		toDelete	 = '';
		toUpdate	 = '';
		
		Email__c e = Email__c.getInstance();
		folderName = e.NomeCartellaCC__c;
		
		// INIZIALIZZAZIONI
		loadParamEmailCC();
	}
	
	void loadParamEmailCC(){
		
		oldConfig.clear();
		
		//05/09/2017:ABorsani:aggiunto campo Z_NomeTemplateIAM__c per CRM-824 Gestione pre-iam per tkt preventivazione
		for (ParamEmailCC__c pecc : [SELECT Id, Nome_Template__c, Oggetto_Ticket__c, Tipo_messaggio__c,
											Z_NomeTemplateIAM__c
									FROM ParamEmailCC__c
									ORDER BY Oggetto_Ticket__c,Tipo_messaggio__c])
			oldConfig.add(new CustomParam(pecc));
				
	}
	
	/* AGGIUNGO UNA RIGA */
	public void addCond(){
		
		// Azzero contatore se ho appena salvato
		if (newCondSaved) newCondCount = 0;
		CustomParam newCond = new CustomParam(new ParamEmailCC__c());
		noNewCond = false;
		newCondCount = newCondCount + 1;
		newCond.id = newCondCount;
		newConfig.add(newCond);
		newCondSaved = false;
	}
	
	/* RIMUOVO L'ULTIMA RIGA */
	public void removeCond(){
		
		newConfig.remove(newConfig.size() - 1);
		newCondCount = newCondCount - 1;
		if (newCondCount == 0) noNewCond = true;
	}
	
	/* COSTRUISCO PICKLIST PER FACILITARE INSERIMENTO TEMPLATE */
	public List<Selectoption> getTemplateList(){
									
		List<Selectoption> pick = new List<Selectoption>();
		pick.add(new SelectOption('','-- Nessuno --'));
		
		for (EmailTemplate curr : [SELECT Id, Name, DeveloperName
									FROM EmailTemplate
									WHERE Folder.DeveloperName =: folderName])
			pick.add(new Selectoption(curr.DeveloperName, curr.Name));
		
		return pick;
	}
	
	/* COSTRUISCO PICKLIST PER FACILITARE INSERIMENTO OGGETTO */
	public List<Selectoption> getObjectList(){
		
		Schema.DescribeFieldResult fieldResult = Case.Z_Caso_Oggetto__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        
        List<Selectoption> pick = new List<Selectoption>();
		pick.add(new SelectOption('','-- Nessuno --'));
		
		for (Schema.PicklistEntry curr : ple)
			pick.add(new Selectoption(curr.getValue(), curr.getLabel()));
		
		return pick;
	}
	
	/* CLONA LA RIGA SELEZIONATA */
	public void cloneCond(){
		
		ParamEmailCC__c pecc = new ParamEmailCC__c();
		
		// Cerco riga da clonare
		for (CustomParam curr : newConfig)
			if (curr.id == cloneId){
				
				//05/09/2017:ABorsani:sostituita con clonazione per aggiungere campo Z_NomeTemplateIAM__c
				//					CRM-824 Gestione pre-iam per tkt preventivazione
				//pecc.Tipo_messaggio__c 	= origPecc.Tipo_messaggio__c;
				//pecc.Nome_Template__c	= origPecc.Nome_Template__c;
				//pecc.Oggetto_Ticket__c 	= origPecc.Oggetto_Ticket__c;
				
				ParamEmailCC__c origPecc = curr.param;
				pecc = origPecc.clone(false, false);
				//
				break;
			}
			
		// Aggiungo alla lista
		CustomParam newCond = new CustomParam(pecc);
		noNewCond = false;
		newCondCount = newCondCount + 1;
		newCond.id = newCondCount;
		newConfig.add(newCond);
		newCondSaved = false;
	}
	
	/* SALVA TUTTE LE NUOVE RIGHE */
	public void saveCond(){
		
		// Inserisco la lista
		List<ParamEmailCC__c> p = new List<ParamEmailCC__c>();
		
		for (CustomParam curr : newConfig)
			p.add(curr.param);
		insert p;
		
		// Svuoto la lista
		newConfig.clear();
		
		// Ricarico lista esistenti
		loadParamEmailCC();
		
		// Gestione contatori e booleani
		newCondSaved = true;
		noNewCond = true;
	}
	
	/* AGGIORNO LA RIGA ESISTENTE MODIFICATA */
	public void updateCond(){
		
		Boolean found = false;
		
		for (CustomParam curr : oldConfig)
			if (curr.param.Id == toUpdate){
				
				found = true;
				curr.editMode = false;	
				update curr.param;
				break;
			}
	}
	
	/* ELIMINO LA RIGA ESISTENTE SELEZIONATA */
	public void deleteCond(){
		
		Integer index = 0;
		Boolean found = false;
		
		for (CustomParam curr : oldConfig){
			
			if (curr.param.Id == toDelete){
				
				found = true;	
				delete curr.param;
				break;
			}
			index = index + 1;
		}
		
		// Elimino la riga dalla lista
		if (found) oldConfig.remove(index);
	}
	
	/* CLASSE CUSTOM PER LA GESTIONE DELLE RIGHE */
	public class CustomParam{
		
		public Boolean editMode      {get; set;}
		public Boolean cloneOK		 {get; set;}	
		public ParamEmailCC__c param {get; set;}
		public Integer	id			 {get; set;}
		
		public CustomParam(ParamEmailCC__c p){
			
			this.param = p;
			editMode = false;
		}
	}

}