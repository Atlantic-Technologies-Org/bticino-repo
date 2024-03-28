/*   Autore:       A. Franzini
 *   Data:         04/03/2013
 *   Funzionamento: Premendo il pulsante RICHIEDI FATTURAZIONE
 *   Descrizione:  Avvia un processo di approvazione fittizio per impedire modifiche degli utenti NON amministratori 
 *                 In testata il processo modifica lo Stato in Chiuso ed imposta la Data di Chiusura mentre la classe
 *                 alza il flag di Fatturazione se il Tipo di Servizio prevede la fatturazione ed analogamente
 *                 sulla riga imposta la Data di richiesta Fatturazione ed alza il Flag corrispondente
 *   OSS:          Per utilizzare il metodo da pulsante è necessario implementarlo in una classe WS 
 * 	 Edit:			EScudo, 18/01/2016: aggiunto metodo PresaInCarico per nuovo pulsante
*/

global class OrdServizio_Handler {

    webservice static String closeOSxCAT(Id osId){
    
        // L'Ods è già Fatturato quindi 'blocco' solo il record con il processo di approvazione fittizio
        Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
        req.setObjectId(osId);
        Approval.ProcessResult result = Approval.process(req);   
        
        return null;

    }
    
    webservice static String closeOS(Id osId){
    
        String forTest1;
        String forTest2;
        String forTest3;
        String retMSG;
        Savepoint sp;
        
        try{
            Z_OrdineServizio__c os = [Select id, Stato__c, Z_Data_Chiusura__c, Z_TipoServizio__c, Z_Fatturazione__c, Z_Cliente__c, Z_Prodotto_BT__c, Z_Serial_Number__c 
                                      From Z_OrdineServizio__c 
                                      Where id = :osId for update];
            
            if(os.Stato__c == Cost.ODS_CHIUSO) {
                retMSG = 'ATTENZIONE: l\'Ordine di Servizio risulta già Chiuso';
            } else if(os.Stato__c == Cost.ODS_ANNULLATO) {
                retMSG = 'ATTENZIONE: impossibile fatturare un Ord.Servizio Annullato';
            } else if(os.Z_Fatturazione__c == true) {
                retMSG = 'ATTENZIONE: l\'Ordine di Servizio risulta già fatturato!';
            } else if(os.Z_Prodotto_BT__c == null && os.Z_Serial_Number__c != null) {
                retMSG = 'ATTENZIONE: è necessario specificare il Prodotto BT!';
            } else{

                // Verifico la fatturabilità del Cliente
                Account acc = [Select Id, Z_Stato_Fatt__c From Account Where Id = :os.Z_Cliente__c];
                if(acc.Z_Stato_Fatt__c) {
                    retMSG = 'ATTENZIONE: il Cliente non è Fatturabile! Impossibile avviare la fatturazione.';                  
                } else {
            
                    sp = Database.setSavepoint();
                
                    List<Z_RigaOrdineServizio__c> lRos = [Select Id, Z_DataRichiestaFatturazione__c, Z_RichiestaFatturazione__c
                                                         From Z_RigaOrdineServizio__c
                                                         Where Z_Ordine_di_servizio__c = :os.Id];                           
                    if(!lRos.isEmpty() && os.Z_TipoServizio__c != Cost.ODS_TIPOSERV_UM_EXC) {
                        for(Z_RigaOrdineServizio__c ros : lros) {
                            ros.Z_DataRichiestaFatturazione__c = Date.Today(); ros.Z_RichiestaFatturazione__c = true;
                        }
                        // Update riga
                        update lRos;
                        
                        // Update testata
                        os.Z_Fatturazione__c = true; 
                        update os;
                    }
                                    
                    //Avvio il processo di approvazione fittizio che 'blocca il record'
                    Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
                    req.setObjectId(os.Id);
                    Approval.ProcessResult result = Approval.process(req);  
                    
                    // *** La CHIUSURA viene gestita dal Processo di Approvazione 'Chiusura Ordine di Servizio' ***
                    
                }         
            }
        } catch(Exception e){            
            if(sp!=null)
                Database.rollback(sp);
                
            retMSG = SystemMessage.getErrorString('OrdServizio_Handler',e);
        }
        
        return retMSG;
    }

	//20/04/2015:ABorsani: creato metodo per annullamento ODS
	webservice static String annullaODS(List<Id> listIdOds){
		
		String retVal;
		
		if(!listIdOds.isEmpty()){
			
			UserPermission__c upCS = UserPermission__c.getInstance();
			if(upCS.Z_AnnullaODS__c){
			
				List<Z_OrdineServizio__c> listODSUpd = new List<Z_OrdineServizio__c>();               
				try{
				 
					for(Z_OrdineServizio__c ods: [select id, Stato__c
												 From Z_OrdineServizio__c
	               								 Where id in :listIdOds and Stato__c=:Cost.ODS_PREVENTIVATO
												 for update])
						listODSUpd.add(new Z_OrdineServizio__c(id=ods.Id, Stato__c=Cost.ODS_ANNULLATO));
					
					if(!listODSUpd.isEmpty())
						update listODSUpd;
					else
						retVal = 'Selezionare almeno un ODS dove lo stato corrisponde a ['+Cost.ODS_PREVENTIVATO+']';
					
				}catch(Exception e){
					
					retVal = SystemMessage.getWellFormedMessage(e);
				}
			}else
				retVal = 'Utente non abilitato ad utilizzare il pulsante';
		}
		
		return retVal;
	}
	//20/04/2015:EScudo: creato metodo per presa in carico OdS da parte di Primetech CAT
	webservice static String PresaInCarico(Id OdsId, Id UserId){
		
		String retVal;
		
		if(OdsId != null && UserId!= null){
			Z_OrdineServizio__c Ods = [Select id, Stato__c, Z_Data_presa_in_carico__c, Z_Gestione_partner__c, OwnerId
                                      From Z_OrdineServizio__c 
                                      Where id = :OdsId for update];
            
            Ods.Stato__c = cost.ODS_RECALL;
            Ods.Z_Data_presa_in_carico__c = date.today();
            Ods.Z_Gestione_partner__c = true;
            Ods.OwnerId = UserId;
            
			update Ods;		
		}
		
		return retVal;
	}
   
}