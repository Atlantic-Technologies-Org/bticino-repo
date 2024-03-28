/**
*	Autore:			Andrea Borsani
*	Data creazione:	22/09/2011
*	Descrizione:	Crea un modulo intervento affinché si popoli il campo Z_Tipo_Intervento__c
*					per filtrare, dall'interfaccia utente, le tariffe disponibili per il CAT 
*
*	Classi di test:	Test_Intervento
*
**/
public class CreaModulo {

	public	Z_Intervento__c	modInt			{get; set;} 
	public	String			modIntSelected	{get; set;}
	public	Event			evt				{get; set;}
	public	Contact			con				{get; set;}
	public	boolean			error			{get; set;}
	
	public	List<SelectOption>	listSOTipi	{get; set;}
	
	public CreaModulo(ApexPages.StandardController stdCtrl){
		
		modInt			=	new Z_Intervento__c();
		String accId	=	ApexPages.currentPage().getParameters().get('accId');
		
		listSOTipi		=	new	List<SelectOption>();
		getTipiModuli();
		
		DefaultCAT__c defCat = DefaultCAT__c.getInstance();
	
		//try{
		
			if(accId!=null){
				
				//Verifico che l'account appartenga alle macrocatgorie e sia italiano
				List<Account>	listAcc = [	select	id
											from	Account 
										 	where	id= :accId and
										 			Z_Macrocategoria__c in :defCat.FiltroMacroCAT__c.split('-')
											for update];
											
				if(listAcc.isEmpty()){
					
					SystemMessage.messageWarning('Cliente non appartenente alle macrocategorie '+ defCat.FiltroMacroCAT__c );
					error = true;
				}else{
					
					error	= false;
					con		= new Contact (accountId = accId);
				}
			}
			
		//}catch(Exception e){
		//	SystemMessage.getWellFormedMessage(e);
		//		error = true;
		//}
	}
	
	public List<SelectOption> getTipiModuli(){
		
		listSOTipi.clear();
		
		Schema.DescribeFieldResult pickListField = Z_Intervento__c.Z_tipo_intervento__c.GetDescribe();
		 
		for(Schema.PickListEntry pe: pickListField.GetPickListValues())
			if(pe.isActive())
				listSOTipi.add(new SelectOption(pe.getValue(), pe.getLabel()));
		
		return listSOTipi;
    }
    
    public PageReference save(){
    	
    	PageReference	retPage;
    	
    	//Recupero il tipo di record tramite l'etichetta
    	List<RecordType> listRT = [	select	id
    								from	RecordType
    								where	name= :(modIntSelected==Cost.ModInt_RtName_Amm? Cost.ModInt_RtName_Amm:  (modIntSelected+' (Draft)')) and
    										SobjectType='Z_Intervento__c'];

    	if(!listRt.isEmpty()){
    		
    		modInt.recordTypeId				=	listRT[0].Id;
    		modInt.Z_Tipo_Intervento__c		=	modIntSelected;
    		
    		if(con!=null)
    			modInt.Z_Installatore__c	=	con.AccountId;
    		
    		try{
    			
    			insert modInt;
    			return new PageReference('/'+modInt.Id+'/e?retURL=%2F'+modInt.Id);
    			
    		}catch(Exception e){
    			
    			SystemMessage.messageError(SystemMessage.getErrorString('CreaModulo', e));
    		}
    			
    	}else{
    		
    		SystemMessage.messageError('Non esiste il tipo record per il tipo intervento ['+modIntSelected+
    									']. Contattare immediatamente l\'amministratore');
    	}
    	
    	return retPage;
    }

	public pageReference cancel(){
		
		if(con!=null)
			return new PageReference('/'+con.AccountId);
		else
			return null;
	}
}