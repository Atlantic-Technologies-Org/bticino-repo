/*
	Autore: Andrea Borsani
	Data creazione: 01/09/2011
	Descrizione: genera e verifica la disponibilità dei buoni prepagati
*/
public with sharing class ConsoleBuoni {

	public string nome							{get;set;}
	public List<Z_BuonoPrepagato__c> listBuoni	{get;set;}
	public string searchNome					{get;set;}
	public boolean toRender						{get;set;}

	public void create(){
		try{
			if(nome=='')
				SystemMessage.messageWarning('Specificare un valore');
			else
			{
				listBuoni = new List<Z_BuonoPrepagato__c>();
				for(integer i=1;i<6;i++)
					listBuoni.add(new Z_BuonoPrepagato__c(Name=nome+'/'+i,Z_Sequenza__c=i, 
									Z_Codifica__c=nome+'/'+i,Z_codBlocc__c = nome));
					
				insert listBuoni;
				ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Confirm, 'Blocchetto ['+nome+'] creato con successo'));
			}
		}catch(DMLException e){
			if (e.getDmlType(0) == StatusCode.DUPLICATE_VALUE)
				SystemMessage.messageError('Il codice blocchetto ['+nome+'] risulta già presente.');
			else
				SystemMessage.messageError(e.getMessage());
		}
	}
	
	public void search(){
		if(searchNome=='')
				SystemMessage.messageWarning('Specificare un valore');
		else{
			
			toRender = true;
			listBuoni = [select id,name,Z_ModuloIntervento__c 
						 from Z_BuonoPrepagato__c
						 where Z_codBlocc__c = :searchNome];
	
			if(listBuoni.isEmpty()){
				SystemMessage.messageWarning('Il blocchetto ['+searchNome+'] non risulta presente');
				toRender = false;
			}
									 
		} //if(searchNome==null)
		
	}
	
	public void deleteBuoni(){
		try{
			delete listBuoni;
			ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Confirm, 'Rimozione blocchetto avvenuta con successo'));
			
			listBuoni.clear();
			toRender = false;
		}catch(Exception e){
			SystemMessage.controllerError('ConsoleBuoni', e);
		}
	}
	
	public PageReference closePage(){
		
		return new PageReference('/apex/adminTabs');
	}
	
}