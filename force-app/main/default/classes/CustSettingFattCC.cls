/*
*	Autore: 			Andrea Borsani
*   Data creazione:     26/01/2012
*   Descrizione:        Controllore pagina VF omonima per consentire agli amministratori del
*                       call center di modificare le configurazioni per la fatturazione dei ticket
*   Classi di test:     Test_FatturatoCC
*
*/
public class CustSettingFattCC {

	public CostiCC__c   costiCC     {get; set;}
	public String       fattNum     {get; set;}	//Numero della fattura modificabile dall'utente NON amministratore
	public Boolean      error       {get; set;}
	public List<CostiWrapper> listCostiWrappers {get; set;}
	
	public CustSettingFattCC(){
  
		List<CostiCC__c> listCostiCC =  [   SELECT  Id, SetupOwner.Name, SetupOwnerId, isBackOffice__c, systemmodstamp
                                            FROM    CostiCC__c
                                            WHERE   SetupOwnerId != :UserInfo.getOrganizationId()
                                            ORDER BY SetupOwner.Name];
        
		List<CostiCC__c> costiCCDefault = [SELECT   Id, NumOrdine__c, RT_TariffaTicket__c, RT_VoceSpesa__c, systemmodstamp
                                            FROM    CostiCC__c
                                            WHERE   SetupOwnerId = :UserInfo.getOrganizationId() LIMIT 1];
		error = false;

		listCostiWrappers = new List<CostiWrapper>();
		for(CostiCC__c costo : listCostiCC){
			CostiWrapper costiWrapper;
			if(costo.SetupOwnerId.getSobjectType() == User.getSObjectType()){
				costiWrapper = new CostiWrapper(costo.SetupOwnerId, costo.SetupOwner.Name, 'User', costo.isBackOffice__c);
			} else if(costo.SetupOwnerId.getSobjectType() == Profile.getSObjectType()){
				costiWrapper = new CostiWrapper(costo.SetupOwnerId, costo.SetupOwner.Name, 'Profile', costo.isBackOffice__c);
			}
			listCostiWrappers.add(costiWrapper);
		}

		if(!costiCCDefault.isEmpty()){
			costiCC = costiCCDefault.get(0);
			fattNum = costiCC.NumOrdine__c;
		} else {
			SystemMessage.messageError('Non è stata specificata alcuna configurazione delle fatture CC. Contattare l\'amministratore.');
			error = true;	
		}
	}
	
	public PageReference save(){
		PageReference pg = null;
		try{
			CostiCC__c tmpCostiCC =
				[SELECT Id, NumOrdine__c, SystemModstamp
					FROM CostiCC__c
					WHERE SetupOwnerId = :UserInfo.getOrganizationId() FOR UPDATE];
			
			if(tmpCostiCC.SystemModstamp == costiCC.SystemModstamp){
				update new CostiCC__c(Id= costiCC.Id, NumOrdine__c= fattNum);
				pg = cancel();
			} else
				SystemMessage.messageWarning('E\' avvenuta una modifica nel frattempo, pertanto ricaricare la pagina ');
		} catch(Exception e){
			SystemMessage.messageError(''+e);
		}
		return pg;
	}
	
	public PageReference cancel(){
		return new PageReference('/apex/AdminTabs');
	}

	public class CostiWrapper{
		public Id costoId { get; set; }
		public String nameCosto { get; set; }
		public String typeCosto { get; set; }
		public Boolean isBackOffice { get; set; }

		public CostiWrapper(Id costoId, String name, String type, Boolean isBackOffice){
			this.costoId = costoId;
			this.nameCosto = name;
			this.typeCosto = type;
			this.isBackOffice = isBackOffice;
		}
	}
}