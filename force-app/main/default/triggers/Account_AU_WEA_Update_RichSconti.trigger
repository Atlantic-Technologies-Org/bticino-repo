/*
    Autore: Roberto DellAcqua
    Data creazione: 14/09/2010
*/
trigger Account_AU_WEA_Update_RichSconti on Account (after update) {
	
	//Se sto cambiando il Parco Clienti rendo inattivo il trigger
    if(gestioneParcoUtenti.isRunParcoClienti()) return;
    
    //Blocco il trigger qualora fosse già stato eseguito
    if(!VariabiliStatiche.runUpdateRichSconto)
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
            List<Z_Richiesta_Sconti_GG__c> listRichSco=[select Z_Processata__c 
                                                        from Z_Richiesta_Sconti_GG__c 
                 where Z_AccountId__c in :setAccount AND Z_Processata__c =false];
                 
            for(Z_Richiesta_Sconti_GG__c curr : listRichSco)
                //Considero la destinazione merce valida
                curr.Z_Processata__c = true;
            
            if(!listRichSco.isEmpty())
            {
                //Imposto la variabile affinché la logica del trigger sia eseguita UNA sola volta 
                VariabiliStatiche.runUpdateRichSconto = true;
                //Aggiorno le destinazioni merce
                update listRichSco;
            } //if(!listBanche.isEmpty())    
        } //if(!setAccount.isEmpty())
    } //if(!runUpdateBanca)
}