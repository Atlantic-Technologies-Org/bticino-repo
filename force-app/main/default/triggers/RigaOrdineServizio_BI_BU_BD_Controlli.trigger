/**
*	Autore:			Alberto Franzini
*	Data creazione:	-
*	Descrizione:	Trigger che impedisce qualunque intervento su righe d'ordine di un Ordine di Servizio che non sia in stato BOZZA o PREVENTIVATO
*					e recupera il Prezzo di Listino del Prodotto inserito manualmente sulla riga per i Tipi Servizio consentiti
*	Classi di test:	Test_Ordini_di_Servizio_Trigger
*
*/
trigger RigaOrdineServizio_BI_BU_BD_Controlli on Z_RigaOrdineServizio__c (before insert,before update,before delete) {
 
    if (!TriggerUtilities.isDisableForUser()) {
		
		list<Z_RigaOrdineServizio__c> listaRigheODS = trigger.isDelete ? trigger.old : trigger.new;
		
		list<Id> listaIdODS = new list<Id>();
		  
		for (Z_RigaOrdineServizio__c r_ods :listaRigheODS) {
			listaIdODS.add(r_ods.Z_Ordine_di_Servizio__c);
		}

		Map<Id, Z_OrdineServizio__c> mapODS = new Map<Id, Z_OrdineServizio__c>([Select Id, Stato__c, OwnerId, Z_TipoServizio__c 
																				From Z_OrdineServizio__c 
																				Where Id in :listaIdODS]);			
   		system.debug('##### mapODS: ' + mapODS);
   		
    	for (Z_RigaOrdineServizio__c ros :listaRigheODS) {
    		Z_OrdineServizio__c os = mapODS.get(ros.Z_Ordine_di_Servizio__c);
    		
	        if(UserInfo.GetProfileId() == [Select Id from Profile where Id = :Cost.PROFILE_ADMIN].Id || UserInfo.GetProfileId() == os.OwnerId) {
	            
	            // E' impossibile cancellare una riga d'ods
	            if(trigger.isdelete) {
	                ros.addError('ATTENZIONE: operazione non consentita!');
	            } else {
	            	
	            	//06/11/2014:ABorsani:aggiunto filtro sullo stato registrato per consentire generazione fatture
	                // Posso inserire o modificare una riga Ods solo in stato BOZZA, PREVENTIVATO o IN LAVORAZIONE o REGISTRATO
	                if(os.Stato__c!=Cost.ODS_BOZZA && os.Stato__c!=Cost.ODS_PREVENTIVATO && os.Stato__c!=Cost.ODS_INLAVORAZIONE && os.Stato__c!=Cost.ODS_REGISTRATO) {
	                    ros.addError('ATTENZIONE: operazione non consentita essendo l\'Ordine di Servizio in stato '+os.Stato__c+'!');
	                } else {
	                    
	                    // La riga viene inserita solo in creazione dell'Ods mediante trigger sull'Ods
	                    
	                    // Gestione MODIFICA Prodotto
	                    if(trigger.isUpdate) {
	                    	
	                        // Se cambio il Prodotto...
	                        if(ros.Z_Prodotto__c != Trigger.oldMap.get(ros.Id).Z_Prodotto__c){
	                        	
	                            // Se l'Ods è una Sostituzione F.G. o un Exchange recupero il Prezzo di Listino del Prodotto selezionato sulla riga
	                            //28/01/2019:ABorsani:aggiunto controllo su tipi Primetech per "22013 - ODS gestiti da Primetec"
								//SLantini::2/2/2023::Aggiunto tipo servizio UM - Permuta
	                            if(os.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_SOSTFG || os.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_EXC ||
	                            	os.Z_TipoServizio__c == Cost.ODS_TIPOSERV_PTASSTEC || os.Z_TipoServizio__c == Cost.ODS_TIPOSERV_PTMESSFUNZ
										|| os.Z_TipoServizio__c == Cost.ODS_TIPOSERV_UM_PERMUTA) {
	                            //
	                                // Recupero (se esistente) il prezzo di listino RR per l'articolo
	                                String tipoListino = Cost.LISTINO_RR + '%';
	                                List<Z_Listino__c> lListino = [	SELECT	Id, Name, Z_Listino__c, Z_Stato__c
	                                								FROM	Z_Listino__c 
	                                                               	WHERE	Name LIKE :tipoListino and
	                                                               			Z_Stato__c = 'Attivo'];
	                                                               			
	                                if(!lListino.isEmpty()) {
	                                    for(Z_Listino__c l : lListino) {
	                                        List<PricebookEntry> lprezzo = [SELECT Product2Id, ProductCode, UnitPrice, Pricebook2Id FROM PricebookEntry 
	                                                                        Where Pricebook2Id = :l.Z_Listino__c and Product2Id = :ros.Z_Prodotto__c];                
	                                        if(!lprezzo.isEmpty()) {
	                                            for(PricebookEntry pbe : lprezzo)
	                                                ros.Z_Prezzo_di_Listino__c = pbe.UnitPrice;   // Dovrebbe essercene solo 1
	                                        } else 
	                                            ros.Z_Prezzo_di_Listino__c = 0;
	                                    }
	                                }
	                                
	                                // Modifico la descrizione per l'articolo (anche se poi non la faccio vedere)
	                                Product2 prd = [Select Name, Z_Gruppo__r.Name From Product2 Where Id = :ros.Z_Prodotto__c];
	                                ros.Z_Desc_Prodotto__c = prd.Z_Gruppo__r.Name +' - '+ prd.Name;
	                            
	                            } else {
	                                ros.addError('ATTENZIONE: non é consentito cambiare il Prodotto per Ordini di Servizio di Tipo '+os.Z_TipoServizio__c+'!');
	                            }
	                        }
	                    }
	                }
	            }
	        }    		
    		
    	}
        
    }
    
}