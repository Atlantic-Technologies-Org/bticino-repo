/*
*   Autore:         Andrea Borsani
*   Data creazione: 07/02/2012
*   Descrizione:    Aggiorna il conteggio degli impianti attivi sull'account
*                   poiché la relazione account-asset non consente la creazione
*                   di campi di rollup
*           
*   Batch size:     200 record
*
*/
trigger Asset_AI_AU_RollupAccount on Asset (after insert, after update) {


    Set<Id> setAcc = new Set<Id>();
    
    for(Asset imp: Trigger.new)
        if(!setAcc.contains(imp.AccountId))
            setAcc.add(imp.AccountId);
            
    List<Account> listAccToUpd = new List<Account>();
    
    if(!setAcc.isEmpty()){
        
        //Determino per ogni account il numero totale degli impianti attivi
        for(AggregateResult ar: [select count(id) tot ,accountId 
                                 from Asset
                                 where accountId in :setAcc and Status=:Cost.Asset_Stato_Attivo
                                 group by accountId])
            listAccToUpd.add(new Account(Id= (Id)ar.get('accountId'), Z_Tot_Imp_MHAttivi__c = (Integer)ar.get('tot') ));
        
        VariabiliStatiche.stopAccountDuplicateCheck = true;
        update listAccToUpd;
    } //if(!setAcc.isEmpty())
}