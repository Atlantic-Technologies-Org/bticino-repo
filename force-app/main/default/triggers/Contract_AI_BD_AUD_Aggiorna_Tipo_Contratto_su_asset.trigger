/* Trigger che aggiorna il campo Tipo Contratto sull'impianto associato.
 * Non ragiono in update perché il Tipo Contratto non è un campo modificabile
 */
trigger Contract_AI_BD_AUD_Aggiorna_Tipo_Contratto_su_asset on Contract (after insert,before delete,after undelete) {

    if (!TriggerUtilities.isDisableForUser()) {
        /* INIZIO - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto
        // Se inserisco/ripristino un contratto...
        if(trigger.isInsert || trigger.isUndelete) {
        
            Contract c = Trigger.new[0];  
            
            String tipiContratto; 
            
            // ...aggiungo la sua tipologia in tipoContratto sull'impianto corrispondente se non è già presente
            if(c.Z_Impianto__c != null) {
            
                Asset a = [select Id, Z_Tipo_Contratto__c from Asset where Id = :c.Z_Impianto__c];                 
                List<Contract> lCon = [select Id, Z_Tipologia__c from Contract where Z_Impianto__c = :a.Id];                
                if(!lCon.isEmpty()) {
                    for(Contract co : lCon) {
                                              
                        if(tipiContratto == null || tipiContratto == '') {
                            tipiContratto = co.Z_Tipologia__c;
                        } else if(!tipiContratto.contains(co.Z_Tipologia__c)) {
                            tipiContratto = tipiContratto + '; ' + co.Z_Tipologia__c;
                        }
                        
                    }
                    a.Z_Tipo_Contratto__c = tipiContratto;
                    update a;
                }
            }
        	
        // Se cancello un contratto... 
        } else if(trigger.isDelete) {
        
            Contract cOld = Trigger.old[0]; 
            
            String tipiContratto;
            
            if(cOld.Z_Impianto__c != null) {
            
                // ...aggiorno la lista dei Tipi Contratto sull'impianto corrispondente
                Asset a = [select Id, Z_Tipo_Contratto__c from Asset where Id = :cOld.Z_Impianto__c];
                List<Contract> lCon = [select Id, Z_Tipologia__c from Contract where Z_Impianto__c = :a.Id];
                if(!lCon.isEmpty()) {
                    for(Contract co : lCon) {
                    
                        // Non considero il contratto che sto cancellando
                        if(co.Id != cOld.Id) { 
                            if(tipiContratto == '' || tipiContratto == null) {
                                tipiContratto = co.Z_Tipologia__c;
                            } else if(!tipiContratto.contains(co.Z_Tipologia__c)) {
                                tipiContratto = tipiContratto + '; ' + co.Z_Tipologia__c;
                            }
                        }
                    }
                    a.Z_Tipo_Contratto__c = tipiContratto;
                    update a;
                }

            }        
        }
        FINE - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto */
    }  
    
}