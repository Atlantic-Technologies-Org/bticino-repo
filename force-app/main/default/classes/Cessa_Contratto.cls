/**
*	Autore:			Alberto Franzini
*	Data creazione:	-
*	Descrizione:	Effettua la cessazione del contratto	
*
*	Modifica:		11/10/2016:Aborsani: gestione blocco pulsanti
*
**/
public class Cessa_Contratto {

    public String    idContract {get;set;}
    public String    idImpianto {get;set;}
    
    //11/10/2016:ABorsani:aggiunto
    UserPermission__c upCS = UserPermission__c.getInstance();
    
    public Cessa_Contratto (ApexPages.StandardController stdController){
    	
        idContract = ApexPages.currentPage().getParameters().get('id');
        idImpianto = ApexPages.currentPage().getParameters().get('idImpianto');       
    }
    
    public PageReference cessazione() {

		PageReference retPage;
		
		try{
			
	        Contract c = [Select Id, Status, OwnerId, Z_Tipologia__c, Z_Impianto__c, AccountId, Z_Serial_Number_UM__c,
	                      		Z_Cognome_Titolare_Impianto__c, Z_Ragione_Sociale_Proprietario__c, Z_Data_Scadenza__c, 
	                      		Z_Flag_Pagamento_Effettuato__c, Z_Contratto_Origine__c, Z_Vendita_su_GG__c, Z_Prodotto__c
	                      From Contract
	                      Where Id = :idContract
	                      for update];
	    
	    	//11/10/2016:ABorsani:aggiunto controllo
	        if(c.OwnerId!=UserInfo.getUserId() && !upCS.Z_AbilitaPulsContr__c){
				systemMessage.messageError('Utente non abilitato');
	        	return retPage;       
	        }
	    
	        // Verifico che l'Impianto corrispondente sia ATTIVO
	        Asset imp = [Select Id, Status
	        			From Asset
	        			Where Id = :idImpianto];
	        			
	        if(imp.Status == '0')
	            SystemMessage.messageWarning('ATTENZIONE: Impossibile cessare il Contratto dal momento che l\'Impianto è disattivo');
	        else
	            if(c.Status=='Attivato') { 
	        
	                // CESSAZIONE
	                c.Status = 'Cessato';
					update c;
	                    
	                retPage = new PageReference('/'+idContract);
	                retPage.setRedirect(true);
	                       
	            }else 
	                SystemMessage.messageWarning('ATTENZIONE: è possibile cessare il contratto solo se questo è Attivato');

		} catch(System.Exception e) {
            SystemMessage.messageError(e);
        }
        
        return retPage;
    }
    
    public PageReference cancel() {
        PageReference page = new PageReference('/'+idContract);
        page.setRedirect(true);
        return page; 
    }
}