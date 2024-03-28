/**
*
* Autore:       Carmine Barbuto
* Data:         21/06/2011
* Descrizione:  Classe per gestire le associazioni Tariffe-CAT.
*       
**/
public class TariffaController {
	
	public List<CustomTariffa>		config			{get; set;}
	
	public Boolean					allCheck		{get; set;}
	
	public List<Account>			catList;			
	public List<Z_TariffaCAT__c>	tarList;
	public Z_Tariffa__c				tariffa;
	
	public TariffaController()
	{
		String tariffaID = ApexPages.currentPage().getParameters().get('tariffa');
		config = new List<CustomTariffa>();
		allCheck = false;
		
		// SCARICO ACCOUNT TIPO CAT E TARIFFE ESISTENTI
		tariffa = [SELECT Id, Name FROM Z_Tariffa__c WHERE Id =:tariffaID];
		catList = [SELECT Id, Name, isPartner FROM Account WHERE Z_Macrocategoria__c = :Cost.MACROCAT_CAT AND Z_Stato_Cliente__c =:Cost.cliAttivo order by Name];
		tarList = [SELECT Id, Z_CAT__c, Z_Tariffa__c FROM Z_TariffaCAT__c WHERE Z_Tariffa__c =:tariffaID];
		
		// POPOLO L'ELENCO DEI CAT ASSOCIATI
		Set<Id> prev = new Set<Id>();
		for (Z_TariffaCAT__c curr :tarList) {
			prev.add(curr.Z_CAT__c);
		}
		
		// CREO LA LISTA
		for (Account curr :catList) {
			CustomTariffa ct = new CustomTariffa(prev, curr.Id);
			ct.cat = curr;
			config.add(ct);
		}
		
	}
	
	// METODI GESTIONE MASSIVA FLAG
	public void selectAll()
	{
		for (CustomTariffa curr :config) {
			if (!curr.previous) curr.selected = true;
		}
		allCheck = true;
	}
	
	public void deselectAll()
	{
		for (CustomTariffa curr :config) {
			if (!curr.previous) curr.selected = false;
		}
		allCheck = false;
	}
	
	public Pagereference closePage() 
	{
		Pagereference pageT = new Pagereference('/' + tariffa.Id);
		return pageT;
	}
	
	// METODO CHE SALVA LE NUOVE ASSOCIAZIONI
	public Pagereference saveAll()
	{
		List<Z_TariffaCAT__c> tcat = new List<Z_TariffaCAT__c>();
		for (CustomTariffa curr :config) {
			if (curr.selected && !curr.previous) {
				Z_TariffaCAT__c temp = new Z_TariffaCAT__c();
				temp.Z_Tariffa__c = tariffa.Id;
				temp.Name = tariffa.Name;
				temp.Z_CAT__c = curr.cat.Id;
				tcat.add(temp);
			}
		}
		insert tcat;
		Pagereference pageT = new Pagereference('/'+tariffa.Id);
		return pageT;
	}
	
	// DA FARE? - Rimuovere le vecchie?? Attualmente il flag diventa read-only se presente
	
	// CLASSE CUSTOM PER GESTIRE SELEZIONE CAT DA ASSOCIARE
	public class CustomTariffa {
		
		public Boolean selected		{get; set;}
		public Boolean previous		{get; set;}
		public Account cat			{get; set;}
		
		public CustomTariffa(Set<Id> cats, String idcat)
		{
			if (cats.contains(idcat)) {
				this.selected = true;
				this.previous = true;
			} else {
				this.selected = false;
				this.previous = false;
			}
		}
		
	}
}