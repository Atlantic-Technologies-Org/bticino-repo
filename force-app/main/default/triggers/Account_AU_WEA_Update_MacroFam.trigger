/*
    Autore: Roberto DellAcqua
    Data creazione: 24/09/2010
*/
trigger Account_AU_WEA_Update_MacroFam on Account (after update) {

    // 08.05.2012:AFranzini - Se sto cambiando il Parco Clienti rendo inattivo il trigger
    if(gestioneParcoUtenti.isRunParcoClienti()) return;
    
    //Blocco il trigger qualora fosse già stato eseguito
    if(!VariabiliStatiche.runUpdateMacroFam)
    {
        List<Account> newAccounts =Trigger.new;
        Map<Id,Account> map_oldAccount = Trigger.oldMap;
        Set<Id> setAccount = new Set<Id>();
        
        for(Account acc: newAccounts)
            //Verifico che il flag sia stato modificato e valga "FALSE" dopo la chiusura del
            //processo di approvazione
            if(acc.Z_WEA_Avviato__c==false && acc.Z_WEA_Avviato__c != map_oldAccount.get(acc.Id).Z_WEA_Avviato__c)
                //Memorizzo l'id dell'account
                setAccount.add(acc.Id);
        
        if(!setAccount.isEmpty())
        {
            //Recupero tutte le destinazioni merce degli account coinvolti nei processi di approvazione
            // senza che le destinazioni merce siano state validate (Z_Stato_DestMerce__c=false)
            List<Z_Macrofamiglia_Fatturata__c> listMacroFam=[select Z_Stato_MacroFam__c 
                                                        from Z_Macrofamiglia_Fatturata__c 
                 where Z_Account__c in :setAccount AND Z_Stato_MacroFam__c=false];
                 
            for(Z_Macrofamiglia_Fatturata__c curr : listMacroFam)
                //Considero la destinazione merce valida
                curr.Z_Stato_MacroFam__c = true;
            
            if(!listMacroFam.isEmpty())
            {
                //Imposto la variabile affinché la logica del trigger sia eseguita UNA sola volta 
                VariabiliStatiche.runUpdateMacroFam = true;
                //Aggiorno le destinazioni merce
                update listMacroFam;
            } //if(!listDestMerce.isEmpty())    
        } //if(!setAccount.isEmpty())
    } //if(!runUpdateDestMerce)
    
    
}