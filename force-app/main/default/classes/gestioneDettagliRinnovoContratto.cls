public class gestioneDettagliRinnovoContratto {

    public String     errorMessage {get;set;}
    public String     errorTitle {get;set;}
    public String     errorSeverity {get;set;}
    public Boolean    errorShow {get;set;}
    public String     idContratto {get;set;}
    public Contract   contrOrig {get;set;}
    public Boolean    pagamEff {get;set;}
    
    //11/10/2016:ABorsani:aggiunto
    UserPermission__c upCS = UserPermission__c.getInstance();
    public boolean allowSave {get; set;}
    
    public gestioneDettagliRinnovoContratto(ApexPages.StandardController stdController) {
    
    	try{
    		
    		allowSave = true;
	        idContratto = ApexPages.currentPage().getParameters().get('id');
	        contrOrig = [Select Id, Name, Z_Fax_Inviato__c, Z_Flag_Pagamento_Effettuato__c,
	        					Z_Trattativa_Rinnovo_Chiusa__c, Status, OwnerId
	                     From Contract 
	                     Where Id = :idContratto];
	        pagamEff = contrOrig.Z_Flag_Pagamento_Effettuato__c;
	    
	    	//11/10/2016:ABorsani:aggiunto controllo
			if(contrOrig.Ownerid!=userInfo.getUserId() && !upCS.Z_AbilitaPulsContr__c){
				
				systemMessage.messageError('Utente non abilitato');
				allowSave = false;
			}
			
    	}catch(Exception e){
    		
    		allowSave = false;
    		systemMessage.messageError(e);
    	}
    
    }
    
    public PageReference Save() {

        if(contrOrig.status == 'Attivato' && (contrOrig.Z_Flag_Pagamento_Effettuato__c != pagamEff)) {
            errorMessage = 'ATTENZIONE: non è possibile modificare il Flag di Pagamento Effettuato se il contratto è Attivato!';
            errorTitle = 'Dettagli di Rinnovo';
            errorSeverity = 'warning';
            errorShow = true;
            return null;
        }

        try {
            update contrOrig;
            PageReference page = new PageReference('/'+idContratto);        
            page.setRedirect(true);      
            return page;
        } catch(DMLException e){
            errorMessage = 'ATTENZIONE: '+e;
            errorTitle = 'Dettagli di Rinnovo';
            errorSeverity = 'warning';
            errorShow = true;
            return null;
        }
    }
    
    public PageReference cancel() {
        PageReference page = new PageReference('/'+idContratto);        
        page.setRedirect(true);      
        return page;  
    }

}