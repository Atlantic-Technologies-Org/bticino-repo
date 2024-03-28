/**
 * 	Autore:			Roberto Scarcali
 * 	Data Creazione:	09/07/2019
 * 	Descrizione:	Controllore pagina visualforce omonima
 * 	Classi di test:	Test_InviaMailUfficioLegale
 **/
public class InviaMailUfficioLegale {
    
    public Boolean  			errorLogShow			{get;set;}	
    public String  				sErrorMessage			{get;set;}
    public String   			sErrorLevel				{get;set;}	
    public PageReference		startingPage			{get;set;}
    
    @testVisible
    list<Account> listAcc;
    
    @testVisible
    static final String paramId = 'id';
    
    public InviaMailUfficioLegale() {
    	startingPage = ApexPages.currentPage();
    	
    	listAcc = [select 	id, FaseWEA__c, Z_AreaAmm__c, isMailUfficioLegaleSent__c 
                   from 	Account 
                   where 	id = :startingPage.getParameters().get(paramId)];
    }

	public PageReference postConstructorAction() {
		PageReference pageRef;
    	
    	try {
	    	if(!listAcc.isEmpty()) {
	 			
	    		Account acc = listAcc.get(0);
                String areaAmm = acc.Z_AreaAmm__c;
	    		
	    		if (acc.isMailUfficioLegaleSent__c == true) {
					errorLogShow	= true;
					sErrorMessage	= 'Attenzione: la mail all\'Ufficio Legale è già stata inviata'; 
					sErrorLevel		= 'info';	    			
	    		} else {
		    		
		    		if (String.isNotBlank(areaAmm)) {
						list<MappingAreaEmailReferente__mdt> listaMappingAreaEmailReferente = [SELECT 	id, DescrizioneArea__c, Area__c, EmailReferente__c, Referente__c 
																								FROM 	MappingAreaEmailReferente__mdt 
																								WHERE 	Area__c = :areaAmm];
						
						acc.EmailPersonaUfficioLegale__c = listaMappingAreaEmailReferente.get(0).EmailReferente__c;
                        acc.isMailUfficioLegaleSent__c = true;
                        update acc;
                        
                        
						sErrorMessage	= 'La mail all\'Ufficio Legale è stata inviata correttamente'; 
						sErrorLevel		= 'info';
                    }else{
                        
                        sErrorMessage	= 'Per inviare la mail, indicare '+ Account.Z_AreaAmm__c.getDescribe().getLabel()+' sul cliente'; 
						sErrorLevel		= 'warning';
                    }
                    
                    
                    errorLogShow	= true;
	    		}

	    	}    		

    	} catch (Exception exc) {
			errorLogShow = true;
			sErrorMessage = exc.getMessage(); 
			sErrorLevel = 'error';    		
    	}
	
		return pageRef;
	}

    public PageReference back() {
    	startingPage.setRedirect(true);
        return  new PageReference('/' + startingPage.getParameters().get(paramId));
    }
    
}