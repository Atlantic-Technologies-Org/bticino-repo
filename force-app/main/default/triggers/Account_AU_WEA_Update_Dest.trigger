/*
    Autore: Andrea Borsani
    Data creazione: 14/09/2010
    CLASSE DI TEST: Test_Account
*/
trigger Account_AU_WEA_Update_Dest on Account (after update) {

    // 08.05.2012:AFranzini - Se sto cambiando il Parco Clienti rendo inattivo il trigger
    if(gestioneParcoUtenti.isRunParcoClienti()) return;
    
	/* 03/08/2022:ABorsani:moved into class AccountHandler
	
    //Blocco il trigger qualora fosse già stato eseguito
    if(!VariabiliStatiche.runUpdateDestMerce){
		
        List<Account> newAccounts =Trigger.new;
        Map<Id,Account> map_newAccount = Trigger.newMap;
        Map<Id,Account> map_oldAccount = Trigger.oldMap;
        Set<Id> setAccount = new Set<Id>();
        
        for(Account acc: newAccounts)
            //Verifico che il flag sia stato modificato e valga "FALSE" dopo la chiusura del
            //processo di approvazione
            if(acc.Z_WEA_Avviato__c==false && acc.Z_WEA_Avviato__c != map_oldAccount.get(acc.Id).Z_WEA_Avviato__c)
                //Memorizzo l'id dell'account
                setAccount.add(acc.Id);
        
        if(!setAccount.isEmpty()){
			
        	// Roberto 08/01/2018 per impostare defaul ai campi KYC e Embargo
        	// nel caso in cui il tipo variazione WEA è Nuova Destinazione DiY 
 			 List<Account> weaAccount = new list<Account>();
 			 //system.debug('BOBH2O SETACCOUNT: ' + setAccount);
 			 for(id acc1: setAccount)	{
 			 	system.debug('BOBH2O Z VARIAZIONE: ' + map_oldAccount.get(acc1).Z_Tipo_Variazione_in_WEA__c);
 			 	if (map_oldAccount.get(acc1).Z_Tipo_Variazione_in_WEA__c == 'Nuova Destinazione DiY'){
 			 		weaAccount.Add(new Account (id						= acc1,
												Z_KYC_Embargo__c		= 'No'
												//29/07/2022:ABorsani:commented for BICSWT-1354 WEA - NUOVA DUE DILIGENCE
												//,Z_KYC_Appartenenza__c	= 'No'
												//
									)
					) ;
				}
 			 }
		     update weaAccount;
		     
		     //list<Account> lac = [select id,Z_KYC_Embargo__c,Z_KYC_Appartenenza__c from Account where id IN :setAccount ];
		     //system.debug('BOBH2O lac: ' + lac);
		     
            //Recupero tutte le destinazioni merce degli account coinvolti nei processi di approvazione
            // senza che le destinazioni merce siano state validate (Z_Stato_DestMerce__c=false)
            List<Z_Destinazioni_Merce__c> listDestMerce=[select Z_Stato_DestMerce__c 
                                                        from Z_Destinazioni_Merce__c 
                 where Account__c in :setAccount AND Z_Stato_DestMerce__c=false];
                 
            for(Z_Destinazioni_Merce__c curr : listDestMerce)
                //Considero la destinazione merce valida
                curr.Z_Stato_DestMerce__c = true;
            
            if(!listDestMerce.isEmpty())
            {
                //Imposto la variabile affinché la logica del trigger sia eseguita UNA sola volta 
                VariabiliStatiche.runUpdateDestMerce = true;
                //Aggiorno le destinazioni merce
                update listDestMerce;
            } //if(!listDestMerce.isEmpty())    
        } //if(!setAccount.isEmpty())
    } //if(!runUpdateDestMerce)
    */
    
}