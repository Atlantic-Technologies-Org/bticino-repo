/*
 * Controlla che le Tipologie Impianto selezionate siano congruenti con i Contratti esistenti.
 * In inserimento il controllo è fatto dalla classe.
 *
 * ATTENZIONE: è possibile avere un Impianto senza Contratto ma non viceversa,
 * però se esiste un Contratto di un certo tipo non è possibile eliminare quella 
 * tipologia dall'impianto senza prima aver cancellato il contratto. 
 * Inoltre almeno un Tipo Impianto deve essere specificato sempre.
 */
trigger Asset_BU_Verifica_Congruenze_Tipologie on Asset (before update) {
	/* INIZIO - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto
    String msg;
    String tipoImp;
    String lTipoContr;
    
    if ( TriggerUtilities.isDisableForUser() == false ) {

        // Ricavo l'oggetto Impianto corrente
        Asset a = Trigger.New[0];
        
        // Ricavo le Tipologie di Impianto ed 'eventuali' Contratti corrispondenti esistenti
        
        tipoImp = a.Z_Tipo_Impianto_Descr__c;
        
        // E' necessario specificare almeno una tipologia impianto
        if(tipoImp == null || tipoImp == '') {
            msg = 'ATTENZIONE: E\' necessario inserire almeno una Tipologia Impianto!';                    
            a.Z_Tipo_Impianto_Descr__c.addError(msg);
        }
        
        List<Contract> lContr = [Select Z_Tipologia__c From Contract Where Z_Impianto__c = :a.Id and Status IN ('Attivato','Bozza')];

        // Verifico eventuali incongruenze
        if(!lContr.isEmpty()) {      
            for(Contract c : lContr) {                       
                if(!tipoImp.Contains(c.Z_Tipologia__c.substring(0,2))) {
                    msg = 'E\' necessario inserire la Tipologia Impianto '+c.Z_Tipologia__c.substring(0,2)+' essendo presente almeno un Contratto associato dello stesso tipo ed in Stato Bozza o Attivato';                    
                    a.Z_Tipo_Impianto_Descr__c.addError(msg);     
                }
            }
        }
            
    }
    FINE - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto */
}