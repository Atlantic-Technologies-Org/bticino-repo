/* Trigger che verifica se una Funzione è già presente nell'impianto MH
 * e ne impedisce l'inserimento e/o la modifica di una esistente
 *
 * ATTENZIONE: ovviamente all'inizio viene verificato che l'impianto sia di tipo MH se no impedisco l'inserimento della funzione
 *
*/
trigger Funzioni_Impianti_MH_BI_BU_Controlla_Inserimenti on Z_MH_Funzioni_Impianti__c (before insert,before update) {

    if ( TriggerUtilities.isDisableForUser() == false ) {
    
        Z_MH_Funzioni_Impianti__c fi = Trigger.New[0];
        
        // Verifico che l'impianto sia di tipo MH
        /* INIZIO - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto
        Asset imp = [Select Z_Tipo_Impianto_Descr__c, Id From Asset Where Id = :fi.Z_Asset__c];
        if(!imp.Z_Tipo_Impianto_Descr__c.contains('MH') && !imp.Z_Tipo_Impianto_Descr__c.contains('ST')) {
            fi.addError('Attenzione: impossibile inserire la Funzione perché l\'impianto non è di tipo MH o ST!');
        } else {
        FINE - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto */
            // Carico la nuova Funzione se è possibile
            List<Z_MH_Funzioni_Impianti__c> lFunzImp = [Select Z_Funzione__c, Z_Asset__c From Z_MH_Funzioni_Impianti__c Where Z_Asset__c = :fi.Z_Asset__c];
            if(!lFunzImp.isEmpty()) {
                for(Z_MH_Funzioni_Impianti__c f : lFunzImp) {
                    if(f.Z_Funzione__c == fi.Z_Funzione__c)
                        fi.addError('Attenzione: funzione già presente nell\'impianto!');
                }
            }
        
            if(trigger.isUpdate) {        
                Z_MH_Funzioni_Impianti__c fi_old = Trigger.Old[0];            
                if(fi.Z_Asset__c == fi_old.Z_Asset__c && fi.Z_Funzione__c == fi_old.Z_Funzione__c) {
                    fi.addError('Attenzione: funzione già presente nell\'impianto!');
                }
                
            }
        // } R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto
    }
}