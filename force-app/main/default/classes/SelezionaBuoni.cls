/**
*
* Autore:       Andrea Borsani
* Data:         01/09/2011
* Descrizione:  Classe per associare i buoni al modulo intervento.
*  				    
**/
public with sharing class SelezionaBuoni {

	public Z_Intervento__c		modulo					{get; set;}
	
	public List<Z_BuonoPrepagato__c>	unlinkedBuoni	{get; set;}
	public List<Z_BuonoPrepagato__c>	linkedBuoni		{get; set;}
	
	public String	toLink 								{get; set;}
	public String	toUnlink							{get; set;}
	public boolean	isBlocked							{get; set;}
	public string 	searchNome							{get; set;}
	public boolean	toRender							{get; set;}
	private String	msgSelezioneBuoni;
	
	public SelezionaBuoni(ApexPages.StandardController sc){
		
		msgSelezioneBuoni = 'E\' possibile operare quando lo stato del modulo intervento corrisponde '+
				   							 'a "'+Cost.ModInt_STAGE_BOZZA+'","'+Cost.ModInt_STAGE_APERTO+'" e "'+Cost.ModInt_STAGE_RIFIUTATO+'"'+
				   							 ' e origine servizio vale "'+Cost.ModInt_OrigServiz_Buoni+'"/"'+Cost.ModInt_OrigBuoni_Cant+'"';
		toLink = '';
		toUnlink = '';
		toRender = false;
		Id moduloID = sc.getId();
		checkStato(moduloID);
		linkedBuoni = [SELECT Id, Name, Z_ModuloIntervento__c 
					   FROM Z_BuonoPrepagato__c 
					   WHERE Z_ModuloIntervento__c =:modulo.Id];

		// Scarico tutti i buoni con campo Modulo Intervento vuoto
		//unlinkedBuoni = [SELECT Id, Name, Z_ModuloIntervento__c 
		//				 FROM Z_BuonoPrepagato__c 
		//				 WHERE Z_ModuloIntervento__c = null ]; 

	}
	
	public void search(){
		
		if(searchNome=='')
				SystemMessage.messageWarning('Specificare un valore');
		else{
			
			toRender = true;
			unlinkedBuoni = [select id,name,Z_ModuloIntervento__c 
						 from Z_BuonoPrepagato__c
						 where Z_codBlocc__c = :searchNome and Z_ModuloIntervento__c =null];
	
			if(unlinkedBuoni.isEmpty()){
				SystemMessage.messageWarning('Il blocchetto ['+searchNome+'] non risulta disponibile');
				toRender = false;
			}		 
		} //if(searchNome==null)
		
	}
	
	//Verifica lo stato del modulo
	boolean checkStato(Id moduloID){
		
		modulo = [SELECT Id,Z_Stato__c,Z_OrigineServizio__c FROM Z_Intervento__c WHERE Id =:moduloID];
		
		isBlocked = ((modulo.Z_Stato__c<>Cost.ModInt_STAGE_BOZZA &&
				   modulo.Z_Stato__c<>Cost.ModInt_STAGE_APERTO &&
				   modulo.Z_Stato__c<>Cost.ModInt_STAGE_RIFIUTATO)|| 
				   (modulo.Z_OrigineServizio__c<>Cost.ModInt_OrigServiz_Buoni &&
				    modulo.Z_OrigineServizio__c<>Cost.ModInt_OrigBuoni_Cant))? true : false;
		
		//system.debug('$$$ msgSelezioneBuoni is null? ' +(msgSelezioneBuoni==null));
		if(isBlocked)
			SystemMessage.messageWarning(msgSelezioneBuoni);
		else
			SystemMessage.messageInfo(msgSelezioneBuoni);
			
		return !isBlocked;
	}
	
	// METODO CHE ASSOCIA IL BUONO AL MODULO
	public void linkBuono() 
	{
		if(checkStato(modulo.Id)){
			
			Integer i = 0;
			Boolean found = false;
			for (Z_BuonoPrepagato__c curr :unlinkedBuoni) {
				if (String.valueOf(curr.Id).substring(0,15) == toLink.substring(0,15)) {
					found = true;
					break;
				}
				i++;
			}
			
			if (found)
				try{
					Z_BuonoPrepagato__c buono = [select id,Z_ModuloIntervento__c 
									   from Z_BuonoPrepagato__c 
									   where id= :unlinkedBuoni.get(i).Id and Z_ModuloIntervento__c=null
									   for update];
					buono.Z_ModuloIntervento__c = modulo.Id;
					update buono;
				}catch(Exception e){system.debug('$$$ errore '+e);}
			
		} //if(checkStato()){

	 	reload();
	}
	
	// METODO CHE RILASCIA IL BUONO DAL MODULO
	public void unlinkBuono() 
	{
		if(checkStato(modulo.Id)){
			
			Integer i = 0;
			Boolean found = false;
			for (Z_BuonoPrepagato__c curr :linkedBuoni) {
				if (String.valueOf(curr.Id).substring(0,15) == toUnlink.substring(0,15)) {
					found = true;
					break;
				}
				i++;
			}
			if (found) {
				
				try{
					Z_BuonoPrepagato__c buono = [select id,Z_ModuloIntervento__c 
											   from Z_BuonoPrepagato__c 
											   where id= :linkedBuoni.get(i).Id and Z_ModuloIntervento__c= :modulo.Id
											   for update];
					buono.Z_ModuloIntervento__c = null;
					update buono;
				}catch(Exception e){system.debug('$$$ errore '+e);}
			}
		}

		reload();
	}
	
	public Pagereference closePage()
	{
		return new Pagereference('/' + modulo.Id);
	}
	
	private void reload()
	{
		linkedBuoni = [SELECT Id, Name, Z_ModuloIntervento__c 
					   FROM Z_BuonoPrepagato__c 
					   WHERE Z_ModuloIntervento__c =:modulo.Id];
		
		search();			   
		//unlinkedBuoni = [SELECT Id, Name, Z_ModuloIntervento__c 
		//				 FROM Z_BuonoPrepagato__c 
		//				 WHERE Z_ModuloIntervento__c = null ]; 
	}
}