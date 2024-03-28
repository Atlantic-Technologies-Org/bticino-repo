/**
*	Autore:			Alberto Franzini
*	Data creazione:	-
*	Descrizione:	Consente di modificare i campi del contratto	
*
*	Modifica:		11/10/2016:Aborsani: gestione blocco pulsanti
*
**/
public class Aggiorna_Manutenzione_Contratto {

    public String     errorMessage {get;set;}
    public String     errorTitle {get;set;}
    public String     errorSeverity {get;set;}
    public Boolean    errorShow {get;set;}

    public String    idContract {get;set;}
    public String    idImpianto {get;set;}
    public String    codContratto {get;set;}
    public String    codImpianto {get;set;}
    public Contract  contratto {get;set;}
    public Contract  c;
    
    //11/10/2016:ABorsani:aggiunto
    UserPermission__c upCS = UserPermission__c.getInstance();
    public boolean allowSave {get; set;}
    
    public Aggiorna_Manutenzione_Contratto (ApexPages.StandardController stdController){
    	
    	try{
	    	allowSave = true;
	    	
	        idContract = ApexPages.currentPage().getParameters().get('id');
	        idImpianto = ApexPages.currentPage().getParameters().get('idImpianto'); 
	        codContratto = [select Id, Name
	        				from Contract
	        				where Id = :idContract].Name;  
	        codImpianto = [select Id, Z_Cod_Impianto__c
	        				from Asset
	        				where Id = :idImpianto].Z_Cod_Impianto__c;
	        contratto = new Contract();
	        
	        errorMessage = '';

	        c = [Select Id, Status, OwnerId, Z_Tipologia__c, Z_Impianto__c, AccountId, 
	                        Z_Cognome_Titolare_Impianto__c, Z_Nome_Titolare_Impianto__c, Z_Ragione_Sociale_Proprietario__c, 
	                        Z_Indirizzo_Proprietario__c, Z_Provincia_Proprietario__c, Z_CAP_Proprietario__c, Z_Localita_Proprietario__c,
	                        Z_Telefono_Proprietario__c, Z_Email_Proprietario__c, Z_Codice_Fiscale_Proprietario__c, Z_Fax_Proprietario__c,
	                        Z_Flag_Pagamento_Effettuato__c, Z_Contratto_Origine__c, Z_Vendita_su_GG__c,
	                        Z_Num_Intervento_I_Manut__c, Z_Num_Intervento_II_Manut__c, Z_Data_Prima_Manutenzione__c, Z_Data_Seconda_Manutenzione__c,
	                        Z_Alert_prima_Manutenzione__c, Z_Alert_seconda_Manutenzione__c, Z_Note_I_Manutenzione__c, Z_Note_II_Manutenzione__c                        
				From Contract
				Where Id = :idContract];
	
			if(c.OwnerId!=UserInfo.getUserId() && !upCS.Z_AbilitaPulsContr__c){
				
				systemMessage.messageError('Utente non abilitato');
				allowSave = false;
			}else{
		        // Riporto i dati attualmente presenti
		        contratto.Z_Data_Prima_Manutenzione__c 		= c.Z_Data_Prima_Manutenzione__c;
		        contratto.Z_Data_Seconda_Manutenzione__c 	= c.Z_Data_Seconda_Manutenzione__c;
		        contratto.Z_Alert_prima_Manutenzione__c 	= c.Z_Alert_prima_Manutenzione__c;
		        contratto.Z_Alert_seconda_Manutenzione__c 	= c.Z_Alert_seconda_Manutenzione__c;
		    	contratto.Z_Num_Intervento_I_Manut__c 		= c.Z_Num_Intervento_I_Manut__c;
		        contratto.Z_Num_Intervento_II_Manut__c 		= c.Z_Num_Intervento_II_Manut__c;
		        contratto.Z_Note_I_Manutenzione__c 			= c.Z_Note_I_Manutenzione__c;
		        contratto.Z_Note_II_Manutenzione__c 		= c.Z_Note_II_Manutenzione__c;
			}
			
    	}catch(Exception e){
    	
    		systemMessage.messageError(e);
    		allowSave = false;	
    	}
    }
    
    public PageReference save() {
 
 		PageReference retPage;
 
 		//11/10/2016:Aborsani: spostato controllo nel controllore
        //PRG_RIS__c pris = PRG_RIS__c.getInstance();
        //if(UserInfo.GetUserId() == c.OwnerId || UserInfo.GetFirstName() == pris.PRG_RIS_UTENTE_DSI__c) {
        
            // Ricavo l'Impianto corrispondente e verifico che sia ATTIVO
            Asset imp = [ Select Id, Status, Z_Flag_Installatore_Titolare__c, AccountId, Z_Cliente_Finale__c, Z_Ragione_Sociale_Proprietario__c,
		                          Z_Cognome_Cliente_Finale__c, Z_Nome_Cliente_Finale__c, Z_Indirizzo_Proprietario__c, Z_CAP_Proprietario__c, 
		                          Z_Localita_Proprietario__c, Z_Provincia_Proprietario__c, Z_Telefono_Proprietario__c, Z_Fax_Proprietario__c,
		                          Z_Codice_Fiscale_Proprietario__c, Z_Email_Proprietario__c, Z_Localita_Impianto__c                    
                          From Asset
                          Where Id = :idImpianto];
            if(imp.Status == '0')
                SystemMessage.messageWarning('ATTENZIONE: Impossibile aggiornare il Contratto dal momento che l\'Impianto corrispondente è Disattivo!');
            else{
            
                // Verifico che il Contratto sia ATTIVATO
                /*if(c.Status != 'Attivato') {
                    SystemMessage.messageWarning('ATTENZIONE: questo pulsante consente di aggiornare i dati di Manutenzione solo di Contratti Attivati!');
                    return null;
                }*/
             
                // Aggiorno i dati di manutenzione
                c.Z_Data_Prima_Manutenzione__c 		= contratto.Z_Data_Prima_Manutenzione__c;
                c.Z_Data_Seconda_Manutenzione__c 	= contratto.Z_Data_Seconda_Manutenzione__c;
                c.Z_Alert_prima_Manutenzione__c 	= contratto.Z_Alert_prima_Manutenzione__c;
                c.Z_Alert_seconda_Manutenzione__c 	= contratto.Z_Alert_seconda_Manutenzione__c;
                c.Z_Num_Intervento_I_Manut__c 		= contratto.Z_Num_Intervento_I_Manut__c;
                c.Z_Num_Intervento_II_Manut__c 		= contratto.Z_Num_Intervento_II_Manut__c;
                c.Z_Note_I_Manutenzione__c 			= contratto.Z_Note_I_Manutenzione__c;
                c.Z_Note_II_Manutenzione__c 		= contratto.Z_Note_II_Manutenzione__c;
                
                try {
                	
                    update c;
                    retPage = new PageReference('/'+idContract);
                } catch(System.Exception e) {
                    SystemMessage.messageError(e);
                }
            }
        //}

        return retPage;
    }
    
    public PageReference cancel() {
        PageReference page = new PageReference('/'+idContract);
        page.setRedirect(true);
        return page; 
    }
}