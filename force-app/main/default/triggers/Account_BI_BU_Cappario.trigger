// Commento per Aggiornamento Utenza
// Classe di test: Test_Account_New - Test_Account
trigger Account_BI_BU_Cappario on Account (before insert, before update) 
{   
    // 08.05.2012:AFranzini - Se sto cambiando il Parco Clienti rendo inattivo il trigger
    if(gestioneParcoUtenti.isRunParcoClienti()) return;
    			
    if (!WFCAFGUtilities.stop && (!TriggerUtilities.isDisableForUser() || VariabiliStatiche.runLeadConversionBlogProf || TriggerUtilities.isBypassTrigger))
    {  
        Account acc = Trigger.new[0];
        
        // Roberto 22.09.2014
        // Forzo la Provincia in Maiuscolo
        if(acc.BillingState!=null)
        	acc.BillingState = acc.BillingState.toUpperCase(); 
               
        //*** Mod.Alberto 10.05.2010 ***
        if (trigger.isupdate) {
            Account old_acc = Trigger.old[0];
        
            // Se il campo Descrizione Nazione non è nullo effettuo l'aggiornamento di BillingCountry 
            if (acc.Z_Descrizione_Nazione__c != null) {                     
                Z_Nazione__c Nazione = [select Id, OwnerId, Name, Z_Codice__c from Z_Nazione__c where Id = :acc.Z_Descrizione_Nazione__c limit 1];
                acc.BillingCountry = Nazione.Z_Codice__c;
            } else {
                // Se Descrizione Nazione é nullo ma è specificato BillingCountry verifico che esista e in tal caso riporto la Descrizione Nazione corrispondente
                if (acc.BillingCountry != null) {
                	
                    //12/06/2014:ABorsani:commentata versione precedente
                    //Integer nazCount = [select count() from Z_Nazione__c where Z_Codice__c = :acc.BillingCountry];
                    //if (nazCount > 0) {
                    //    Z_Nazione__c Nazione = [select Id, OwnerId, Name, Z_Codice__c from Z_Nazione__c where Z_Codice__c = :acc.BillingCountry limit 1];
                    //    acc.Z_Descrizione_Nazione__c = Nazione.Id;
                    //}
                	
                	List<Z_Nazione__c> listNaz = [select Id, OwnerId, Name, Z_Codice__c 
                								  from Z_Nazione__c 
                								  where Z_Codice__c = :acc.BillingCountry limit 1];
                	acc.Z_Descrizione_Nazione__c = listNaz[0].Id;
                }
            } // Se entrambi sono nulli scatta il controllo più avanti sull'obbligatorietà di BillingCountry
        } else {
                Z_Nazione__c Nazione;
                // Se il campo Descrizione Nazione è nullo forzo Italia e IT in BillingCountry
                if (acc.Z_Descrizione_Nazione__c == null) {
                	
                	system.debug('$$$ acc.BillingCountry '+acc.BillingCountry+ ' - VariabiliStatiche.runLeadConversion '+VariabiliStatiche.runLeadConversion);
                	
                	//12/06/2014:ABorsani:aggiunta distinzione per conversione lead
                	if(!VariabiliStatiche.runLeadConversion)
                    	Nazione = [select Id, OwnerId, Name, Z_Codice__c from Z_Nazione__c where Z_Codice__c = 'IT' limit 1];
                    else
                    	nazione =  [select Id, OwnerId, Name, Z_Codice__c from Z_Nazione__c where Z_Codice__c = :acc.BillingCountry limit 1];
                    	
                    acc.Z_Descrizione_Nazione__c = Nazione.Id;
                } else {
                	system.debug('$$$ acc Nazione ' + acc.Z_Descrizione_Nazione__c );
                    // Se il campo Descrizione Nazione non è nullo riporto la sigla corrispondente in BillingCountry
                    Nazione = [select Id, OwnerId, Name, Z_Codice__c from Z_Nazione__c where Id = :acc.Z_Descrizione_Nazione__c limit 1]; 
                }
                acc.BillingCountry = Nazione.Z_Codice__c;
                system.debug('BOB H2O Codice Nazione ' + Nazione.Z_Codice__c );
        } 
        //*** Fine modifica ***
        
    //Ramona 22/10/09: Obbligatorietà campo Via
    /*RD    if(acc.BillingStreet == null)
           acc.BillingStreet.addError('Via è un campo obbligatorio');
        if(acc.BillingCity == null)
           acc.BillingCity.addError('Città è un campo obbligatorio');
        if(acc.BillingPostalCode == null)
           acc.BillingPostalCode.addError('CAP è un campo obbligatorio');
        if(acc.BillingState == null)
           acc.BillingState.addError('Provincia è un campo obbligatorio');
        if(acc.BillingCountry == null)
           acc.BillingCountry.addError('Nazione è un campo obbligatorio');
        else
        {       */ 
            // Controllo della correttezza della nazione inserita
            //Z_Liste_Valori__c[] nazioni = [select Z_Codice__c from Z_Liste_Valori__c where Z_Codice__c = :acc.BillingCountry];
            Z_Nazione__c[] nazioni = [select Z_Codice__c from Z_Nazione__c where Z_Codice__c = :acc.BillingCountry];

            if (nazioni.size() == 0)
                 acc.BillingCountry.addError('Il codice nazione inserito non è presente nella tabella Nazioni');
       //RD }

     /*RD   if(acc.BillingPostalCode != null && acc.BillingCity != null && acc.BillingState != null && acc.BillingCountry == 'IT')
        {
            Integer capAndLocalit = [SELECT count() FROM Z_CAP__c WHERE Name = :acc.BillingPostalCode AND Z_Localit__c = :acc.BillingCity AND Z_Provincia__c = :acc.BillingState];

            if (capAndLocalit == 0)
            {
                Z_CAP__c[] localit = [SELECT Z_Localit__c,Z_Provincia__c FROM Z_CAP__c WHERE Name = :acc.BillingPostalCode ORDER BY Z_Localit__c];
                Integer localitSize = localit.size();

                if (localitSize == 0)
                    acc.BillingPostalCode.addError('Il CAP indicato non è presente in anagrafica.');
                else
                {
                    String locs = '';
                    for(Z_CAP__c loc :localit)
                       locs += loc.Z_Localit__c + ' (' + loc.Z_Provincia__c + ') ' + ', ';
                    locs = locs.substring(0,locs.length() - 2);

                    acc.BillingPostalCode.addError('Il CAP non corrisponde a località e provincia indicate. Quelle disponibili sono: ' + locs);
                }
            }
        }*/
    }
}