/**Classe che gestisce le regole per l'attivazione di un Contratto:
 *    - solo l'Amministratore e chi lo ha creato può attivarlo
 *    - l'Impianto corrispondente deve essere ATTIVO
 *    - lo Stato del Contratto deve essere in Bozza
 *    - non si può attivare un Contratto UM se ne esiste già uno ATTIVO con lo stesso Serial Number
 *    - se è stato selezionato un Cliente da CRM questo prevale sul cliente inserito manualmente
 *    - il Cliente selezionato deve essere Fatturabile per alcune tipologie di Contratti
 **/
public class Attiva_Contratto {

    public String    idContract {get;set;}
    public String    idImpianto {get;set;}
    
    //11/10/2016:ABorsani:aggiunto
    UserPermission__c upCS = UserPermission__c.getInstance();
    
    public Attiva_Contratto (ApexPages.StandardController stdController){
    	
    	Map<String,String> mapParams = ApexPages.currentPage().getParameters();
    	
        idContract = mapParams.get('id');
        idImpianto = mapParams.get('idImpianto');        
    }
    
    public PageReference attivazione() {

		PageReference refPage;
		try{
			
	        Contract c = [Select Id, Status, OwnerId, Z_Tipologia__c, Z_Impianto__c, AccountId, Z_Serial_Number_UM__c,
	                      Z_Cognome_Titolare_Impianto__c, Z_Ragione_Sociale_Proprietario__c, Z_Data_Scadenza__c, 
	                      Z_Flag_Pagamento_Effettuato__c, Z_Contratto_Origine__c, Z_Vendita_su_GG__c, Z_Prodotto__c
	                      From Contract Where Id = :idContract];

	        //11/10/2016:ABorsani:sostituzione controllo
	        //PRG_RIS__c pris = PRG_RIS__c.getInstance();
	        //if(UserInfo.GetUserId() == c.OwnerId || UserInfo.GetFirstName() == pris.PRG_RIS_UTENTE_DSI__c){
			//11/10/2016:ABorsani:aggiunto controllo
	        if(c.OwnerId!=UserInfo.getUserId() && !upCS.Z_AbilitaPulsContr__c)
				systemMessage.messageError('Utente non abilitato');
			else{
				
	        
	            // Verifico che l'Impianto corrispondente sia ATTIVO
	            Asset imp = [Select Id, Status
	            				From Asset
	            				Where Id = :idImpianto];
	            
	            if(imp.Status == '0') {
	                SystemMessage.messageWarning('ATTENZIONE: Impossibile attivare il Contratto dal momento che l\'Impianto è Disattivo!');
	                //return null;
	            } else {
	            
	            	/* 12/02/2016:ABorsani:commentata logica e sostituita con regole di convalida
	                // Verifico che la Data di Scadenza sia stata inserita
	                if(c.Z_Data_Scadenza__c == null) {
	                    SystemMessage.messageWarning('ATTENZIONE: per Attivare il Contratto il campo Data Scadenza è obbligatorio!');
	                    return null;    
	                }
	                
	                
	                // Verifico per Contratto UM che il Prodotto BT sia stato inserito
	                if(c.Z_Tipologia__c.substring(0,4)=='UM -' && c.Z_Prodotto__c == null) { //DELETE --> validation rule?
	                    SystemMessage.messageWarning('ATTENZIONE: per attivare il contratto è necessario specificare il Prodotto BT corrispondente al Serial Number inserito!');
	                    return null;
	                }
					
	                        
	                // Verifico per Contratto UM che si tratti di un Rinnovo (che non posso Attivare finché il contratto
	                // originale non risulta Scaduto)
	                Boolean contrUMRinnovato = false;
	                if(c.Z_Tipologia__c.substring(0,4)=='UM -' && c.Z_Contratto_Origine__c != null) { //DELETE --> validation rule?
	                    Contract co = [Select Id, Status, Z_Data_Scadenza__c From Contract Where Id = :c.Z_Contratto_Origine__c];
	                    if(co.Status == Cost.CONTRACT_STATUS_SCADUTO) {
	                        contrUMRinnovato = true;       
	                    } 
	                } 
	
	                // Verifico lo Stato attuale del Contratto
	                if(c.Status == Cost.CONTRACT_STATUS_ATTIVATO) {
	                    system.debug('ALB - attivaz: '+c);  
	                    SystemMessage.messageWarning('ATTENZIONE: il contratto è già Attivo!');
	                    //return null;
	                    
	                    //return new PageReference('/'+c.Id);
	                } else {
	
	                    if(c.Status != Cost.CONTRACT_STATUS_BOZZA) { 
	                        SystemMessage.messageWarning('ATTENZIONE: impossibile attivare un contratto che non sia in stato Bozza!');
	                        //return null;                    
	                    } else {
	                    
	                        // Se contratto UM e si tratta di un Rinnovo devo verificare che il pagamento sia stato effettuato
	                        if(contrUMRinnovato && !c.Z_Flag_Pagamento_Effettuato__c) {
	                            SystemMessage.messageWarning('ATTENZIONE: impossibile attivare il contratto perché il Pagamento non risulta effettuato!');
	                            //return null;                 
	                        } else {
	                        
	                            // Verifico che sia Cessato/Scaduto il Contratto d'origine in seguito ad una Cessazione/Rinnovo
	                            Boolean errorState = false;
	                            String statoOrig;
	                            if(c.Z_Contratto_Origine__c != null) {
	                                Contract co = [Select Id, Status From Contract Where Id = :c.Z_Contratto_Origine__c];
	                                if(co.Status != Cost.CONTRACT_STATUS_CESSATO && co.Status != Cost.CONTRACT_STATUS_SCADUTO) {
	                                    statoOrig = co.Status;
	                                    errorState = true;  
	                                }   
	                            }
	                                                   
	                            if(errorState) {
	                                SystemMessage.messageWarning('ATTENZIONE: impossibile attivare il contratto perché il Contratto Originale di provenienza risulta '+statoOrig+'!');
	                                //return null;                    
	                            } else {    
					*/
	                                // Se è stato selezionato un Cliente da CRM questo prevale sul cliente inserito manualmente
	                                if(c.AccountId != null) { // Qualcosa deve esserci sempre!!!    
	                                    Account acc = [Select Id From Account Where Z_IDCliente__c = :Cost.CLINONACRM and Z_Macrocategoria__c = :Cost.MACROCAT_CFI];
	                                    if(c.AccountId != acc.Id) { // Cli NON 7777-001 'fittizio'
	                              
	                                        // Non posso attivare alcune tipologie di Contratto se il Titolare NON è FATTURABILE
	                                        // a meno che sia alzato il Flag di Vendita su GG
	                                        Account cliCRM = [Select Id, Z_Stato_Fatt__c From Account Where Id = :c.AccountId];                          
	                                        if(cliCRM.Z_Stato_Fatt__c && !c.Z_Vendita_su_GG__c) {   // Cli a CRM NON FATT + NO VENDITA su GG
	                                            String tipoContr = c.Z_Tipologia__c; //DELETE --> validation rule?
	                                            /* 12/02/2016:ABorsani:commentata logica
	                                            if(tipoContr=='MH - Commissioning Intermediato' || tipoContr=='ST - Commissioning Diretto' || 
	                                               tipoContr=='MH - Canone MyHome' || tipoContr=='MH - Garanzie Estese Prodotti MyHome') {
	                                                SystemMessage.messageWarning('ATTENZIONE: impossibile attivare il contratto perché il cliente titolare non è fatturabile e non è una Vendita diretta su GG!');
	                                                //return null; 
	                                             
	                                            // Per UM il Titolare deve essere a CRM anche se alzo il flag Vendita su GG ma non occorre che sia Fatturabile
	                                            //} else if(tipoContr.substring(0,4)=='UM -') {
	                                                //SystemMessage.messageWarning('');
	                                                //ApexPages.addMessage(m);
	                                                //return null;                                          
	                                            } else {
	                                             */   
	                                                //
	                                                //// ATTIVAZIONE
	                                                //c.Status = Cost.CONTRACT_STATUS_ATTIVATO;
	                                                //try {
	                                                //    update c;
	                                                //    
	                                                //    PageReference page = new PageReference('/'+idContract);
	                                                //    page.setRedirect(true);
	                                                //    return page;
	                                                //} catch(System.Exception e) {
	                                                //    SystemMessage.controllerError('ERRORE in Attivazione Contratto 2:', e);
	                                                //}
	                                                //return null;
	                                                //
	                                                
	                                                //12/02/2016:ABorsani:sostituzione logica con unico metodo di attivazione
	                                            	refPage = activateContract(c);
	                                            //}
	                                        } else { // Cli a CRM, FATT oppure NON FATT ma VENDITA su GG
	                                                          
	                                            //// ATTIVAZIONE
	                                            //c.Status = Cost.CONTRACT_STATUS_ATTIVATO;
	                                            //try {
	                                            //    update c;
	                                            //
	                                            //    PageReference page = new PageReference('/'+idContract);
	                                            //    page.setRedirect(true);
	                                            //    return page;                                       
	                                            //} catch(System.Exception e) {
	                                            //    SystemMessage.messageError(e);
	                                            //}
	                                            //return null;
	                                            //
	                                            
	                                            //12/02/2016:ABorsani:sostituzione logica con unico metodo di attivazione
	                                            refPage = activateContract(c);
	                                        }
	                                    } else { // Cli è '7777-001' NON FATT
	                                    
	                                        // Non posso attivare alcune tipologie di Contratto se il Titolare NON è FATTURABILE (quindi neanche a CRM)
	                                        // a meno che sia alzato il Flag di Vendita su GG
	                                        String tipoContr = c.Z_Tipologia__c; //DELETE --> validation rule?
	                                        if(!c.Z_Vendita_su_GG__c) { // NO VENDITA su GG
	                                        	
	                                        	/*12/02/2016:ABorsani:commentata logica
	                                            if(tipoContr=='MH - Commissioning Intermediato' || tipoContr=='ST - Commissioning Diretto' || 
	                                               tipoContr=='MH - Canone MyHome' || tipoContr=='MH - Garanzie Estese Prodotti MyHome') {
	                                                SystemMessage.messageWarning('ATTENZIONE: impossibile attivare il contratto perché il cliente titolare non è fatturabile!');
	                                                //return null;
	                                            } else if(tipoContr.substring(0,4)=='UM -') {
	                                                SystemMessage.messageWarning('ATTENZIONE: impossibile attivare il contratto perché il cliente Proprietario non è a CRM!');
	                                                //return null;                                 
	                                            } else {
	                                            */                   
	                                                //// ATTIVAZIONE
	                                                //c.Status = Cost.CONTRACT_STATUS_ATTIVATO;
	                                                //try {
	                                                //    update c;
	                                                //    
	                                                //    PageReference page = new PageReference('/'+idContract);
	                                                //    page.setRedirect(true);
	                                                //    return page; 
	                                                //} catch(System.Exception e) {
	                                                //    SystemMessage.controllerError('ERRORE in Attivazione Contratto 4:', e);
	                                                //}
	                                                //return null;
	                                                //12/02/2016:ABorsani:sostituzione logica con unico metodo di attivazione
	                                            	refPage = activateContract(c);
	                                            //}
	                                         } else { // VENDITA su GG
	                                        
	                                        	/* 12/02/2016:ABorsani:commentata logica
	                                            // Per UM il Cliente deve comunque essere a CRM
	                                            if(tipoContr.substring(0,4)=='UM -') {
	                                                SystemMessage.messageWarning('ATTENZIONE: impossibile attivare il contratto perché per UPS-Metasystem il cliente titolare deve essere a CRM!');
	                                                return null;    
	                                            }
	                                            */
	
	                                            //// ATTIVAZIONE
	                                            //c.Status = Cost.CONTRACT_STATUS_ATTIVATO;
	                                            //try {
	                                            //    update c;
	                                            //    
	                                            //    PageReference page = new PageReference('/'+idContract);
	                                            //    page.setRedirect(true);
	                                            //    return page; 
	                                            //} catch(System.Exception e) {
	                                            //    SystemMessage.controllerError('ERRORE in Attivazione Contratto 1:', e);
	                                            //}
	                                            //return null;
	                                            
	                                            //12/02/2016:ABorsani:sostituzione logica con unico metodo di attivazione
	                                            refPage = activateContract(c);  
	                                       }
	                                   }
	                               }
	                               //return null;
	                         //  }         
	                       // }
	                   //}
	               //}
	    		//}
	        }
	    	}
	            
        }catch(Exception e){
        	
        	SystemMessage.messageError(e);
        }
        
        return refPage;
    }
    
    PageReference activateContract(Contract contr){
    	
    	PageReference page;
    	
    	// ATTIVAZIONE
        contr.Status = Cost.CONTRACT_STATUS_ATTIVATO;
        try {
        	
            update contr;
            
            page = new PageReference('/'+contr.Id);
            page.setRedirect(true);
        } catch(Exception e) {
            SystemMessage.messageError(e);
        }
        
        return page;
    }
    
    public PageReference cancel() {
        PageReference page = new PageReference('/'+idContract);
        page.setRedirect(true);
        return page; 
    }
    
}