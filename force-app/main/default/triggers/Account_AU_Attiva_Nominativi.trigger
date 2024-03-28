trigger Account_AU_Attiva_Nominativi on Account (after update ) {
    
    // 08.05.2012:AFranzini - Se sto cambiando il Parco Clienti rendo inattivo il trigger
    if(gestioneParcoUtenti.isRunParcoClienti()) return;
    
    //05/02/2016:ABorsaniaggiunto isBypassTrigger
    if (!WFCAFGUtilities.stop && (!TriggerUtilities.isDisableForUser() || TriggerUtilities.isBypassTrigger))
    {
        // E' possibile disattivare solo clienti non fatturabili (vedi regola di convalida)
        Account acc = Trigger.new[0];
        Account accOld = Trigger.old[0];
        
        // Solo gli amministratori possono RIATTIVARE un cliente perché solo a loro è aperto quel campo nel layout NON ATTIVO
        if (acc.Z_Stato_Cliente__c == 'Attivo' && accOld.Z_Stato_Cliente__c == 'Non Attivo') {
                                    
            // Riattivo i nominativi corrispondenti
            List<Contact> lnom = [Select Id, RecordTypeId, Z_Stato_Nominativo__c from Contact where AccountId = :acc.Id];
            String nomRecType = [ Select Id from RecordType where Name = :Cost.anagNominativoAttivo limit 1 ].Id;
            for(Contact c : lnom) {            
                c.RecordTypeId = nomRecType;
                c.Z_Stato_Nominativo__c = 'Attivo';             
            }
            if(!lnom.isEmpty())
                update lnom;     
        }
    }
}