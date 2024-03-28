/*
 * Trigger che richiama il ricalcolo del numero delle sedi attive e disattive di un cliente e delle sue sedi
 * in seguito ad una disattivazione, alla cancellazione o al ripristino di uno di essi.
 * ATTENZIONE: in ACCOUNT_AI_DEDUPLICA e ACCOUNT_AU_SEDE_PRINCIPALE è gestito quel ricalcolo in fase di inserimento
 * e di cambio sede principale
 */
trigger Account_AU_AD_AUD_Disattivazione_Aggiorna_Numero_Sedi on Account (after update,after delete,after undelete) {

    // 08.05.2012:AFranzini - Se sto cambiando il Parco Clienti rendo inattivo il trigger
    if(gestioneParcoUtenti.isRunParcoClienti()) return;

    if(Trigger.isUpdate) {

        Account acc = Trigger.new[0];
        Account accOld = Trigger.old[0];
        
        // Se cambio lo STATO del cliente
        if(acc.Z_Stato_Cliente__c != accOld.Z_Stato_Cliente__c) {           
            CalcolaNumeroSedi.getNumeroSedi(acc);            
        }
        
    } else if(Trigger.isDelete) {
    
        // Se CANCELLO un cliente
        Account accOld = Trigger.old[0];
        CalcolaNumeroSedi.getNumeroSedi(accOld);

    } else if(Trigger.isUndelete) {
        
        // Se RIPRISTINO un cliente
        Account acc = Trigger.new[0];
        CalcolaNumeroSedi.getNumeroSedi(acc);
    
    }
}