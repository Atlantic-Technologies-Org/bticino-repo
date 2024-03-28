/* Classe associata alla pagina Disattiva_Impianto.
 * Serve per disattivare un Impianto verificando che esso non abbia ancora Contratti Attivati.
 */
public class DisattivaImpianto
{
    public List<Contract>                contratti {get; set;}
    public List<Z_OrdineServizio__c>     ods {get; set;} 
    public String                        idImpianto {get; set;}
    public Boolean                       tipo_clone {get; set;}
    
    public DisattivaImpianto(ApexPages.StandardController stdController){
    	
        idImpianto = ApexPages.currentPage().getParameters().get('idImpianto');

        contratti = [Select Z_Tipologia__c, Z_Telefono__c, Z_Provincia_Impianto__c, Z_Posta_Elettronica__c, Z_PIVA__c, Z_Nome_Titolare_Impianto__c, 
		                     Z_Localita_Impianto__c, Z_Indirizzo_Impianto__c, Z_Impianto__c, Z_Fax__c, Z_Data_Acquisto__c, 
		                     Z_Cognome_Titolare_Impianto__c, Z_CAP_Impianto__c, Z_Approvatore_Contratto__c, Status, StartDate, 
		                     RecordTypeId, Name, EndDate, Description, BillingStreet, BillingState, BillingPostalCode, BillingCountry, BillingCity, AccountId 
                     From Contract
                     Where Contract.Z_Impianto__c = :idImpianto and 
                     		Status = :Cost.CONTRACT_STATUS_ATTIVATO];

        ods = [Select Id
        		From Z_OrdineServizio__c
        		Where Z_Impianto__c = :idImpianto and 
        				Stato__c IN (:Cost.ODS_REGISTRATO, :Cost.ODS_INLAVORAZIONE)];
    }
    
    // Disattivazione da pulsante
    public PageReference disattivazione(){
    	
        PageReference page;
        try{
	        if(contratti.isEmpty() && ods.isEmpty()) {
	            Asset imp = [Select Id, Status From Asset Where Id = :idImpianto];
	            imp.Status = '0';
	            
				update imp;

	            page = new PageReference('/'+idImpianto);           
	        } else {
	        	
	            if(!contratti.isEmpty())
	                SystemMessage.messageError('ATTENZIONE: impossibile disattivare l\'Impianto perché esistono Contratti ancora Attivati ad esso associati!');
	                
	            if(!ods.isEmpty())
	                SystemMessage.messageError('ATTENZIONE: impossibile disattivare l\'Impianto perché esistono Ordini di Servizio Registrati o In Lavorazione ad esso associati!');
	        }
        }catch(Exception e){
        	
        	SystemMessage.messageError(e);
        }
        return page;
    }

    public PageReference backImpianto(){
    	
        PageReference page = new PageReference('/'+idImpianto);
        page.setRedirect(true);
        return page;
    }
}