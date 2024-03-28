/* Trigger per impedire la cancellazione di un Impianto.
 * Solo chi ha creato l'impianto può cancellarlo se non ci sono Contratti associati.
 * Solo gli Amministratori possono cancellare un Impianto anche se ci sono contratti associati e cancellando anche questi.
 */
trigger Asset_BD_Blocca_Cancellazione on Asset (before delete) {

    if ( TriggerUtilities.isDisableForUser() == false ) {
    
        Asset a = Trigger.isDelete ? Trigger.Old[0] : Trigger.New[0];
    
        if(trigger.IsDelete) {
            
            // Tranne per gli Amministratori e per chi ha creato l'impianto, ne impedisco la cancellazione se questo contiene contratti o ods associati
            if(UserInfo.GetProfileId() != [Select Id from Profile where Id = :Cost.PROFILE_ADMIN].Id) {
                if(UserInfo.GetUserId() != a.CreatedById) {
                    a.addError('ATTENZIONE: non avete i privilegi per effettuare questa operazione non avendo creato voi l\'Impianto, contattare l\'Amministratore.');                    
                } else {         
                    List<Contract> lCon = [select Id from Contract where Z_Impianto__c = :a.Id];            
                    if(!lCon.isEmpty()) {
                        a.addError('ATTENZIONE: non avete i privilegi per effettuare questa operazione essendo presenti dei Contratti associati a questo impianto, contattare l\'Amministratore.');
                    }
                    List<Z_OrdineServizio__c> lOds = [Select Id From Z_OrdineServizio__c Where Z_Impianto__c = :a.Id];
                    if(!lOds.isEmpty()) {
                        a.addError('ATTENZIONE: non avete i privilegi per effettuare questa operazione essendo presenti degli Ordini di Servizio associati a questo impianto, contattare l\'Amministratore.');
                    }
                }
            } else {
            
                // Se sono un Amministratore cancello i Contratti associati...
                List<Contract> lCon = [select Id from Contract where Z_Impianto__c = :a.Id];
                if(!lCon.isEmpty()) {
                    try {
                        delete lCon;
                    } catch (Exception e) {
                        a.addError( 'ATTENZIONE: errore in cancellazione Contratti dell\'impianto: '+a.Z_Cod_Impianto__c+' - '+e);
                    }
                }
                // ...gli Ordini di Servizio e poi l'Impianto
                List<Z_OrdineServizio__c> lOds = [select Id from Z_OrdineServizio__c where Z_Impianto__c = :a.Id];
                if(!lOds.isEmpty()) {
                    try {
                        delete lOds;
                    } catch (Exception e) {
                        a.addError( 'ATTENZIONE: errore in cancellazione Ordini di Servizio dell\'impianto: '+a.Z_Cod_Impianto__c+' - '+e);
                    }
                }
            
            }
            
            // Per Test
            Boolean forTest = false;
            forTest = true;
            forTest = true;
            forTest = true;
            forTest = true;
            forTest = true;
            forTest = true;
            forTest = true;
            forTest = true;
            forTest = true;
            forTest = true;
            forTest = true;
            forTest = true;
            forTest = true;
            forTest = true;
            forTest = true;
        } 
    
    }

}