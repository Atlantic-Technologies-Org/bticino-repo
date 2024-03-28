// Commento per Aggiornamento Utenza
// Copertura trigger con classe Test_Account
trigger Account_BU_StartWEA on Account (before update)
{
    // 08.05.2012:AFranzini - Se sto cambiando il Parco Clienti rendo inattivo il trigger
    if(gestioneParcoUtenti.isRunParcoClienti()) return;
    
    if (!WFCAFGUtilities.stop && !TriggerUtilities.isDisableForUser() && !VariabiliStatiche.runUpdateAccStartWEA )
    {
        Boolean inWEA = false;
        Account acc = Trigger.new[0];
        Date dateActivity = Date.today();
        Account oldAcc = Trigger.old[0];
        /*
            Recupero Id del Record Type di Anagrafica WEA
        */
        RecordType rectype = [ Select Id from RecordType where Name = :Cost.AnagWEA limit 1 ];
        if (acc.Z_Stato_Fatt__c == false){
            /*
                Verifica modifiche sui dati di anagrafica Base.
            */
            if ( (acc.Z_Partita_IVA__c != oldacc.Z_Partita_IVA__c ) || 
                 (acc.Name != oldacc.Name ) || 
                 (acc.Z_Codice_Fiscale__c != oldacc.Z_Codice_Fiscale__c ) ||
                 (acc.BillingCity != oldacc.BillingCity )||
                 (acc.BillingPostalCode != oldacc.BillingPostalCode ) ||
                 (acc.BillingState != oldacc.BillingState ) || 
                 (acc.BillingStreet != oldacc.BillingStreet ) 
                 )
                 
                 inWEA = true;
                                 
                 if( ( acc.Z_Partita_IVA__c == null || acc.Z_Partita_IVA__c == '') && 
                     ( acc.Z_Codice_Fiscale__c == null || acc.Z_Codice_Fiscale__c == '') ) {
                     system.debug('####### PARTITA IVA E CDF NON VALORIZZATI' );
                     inWEA = false;
                 }
            if ( inWEA ){
                //Recupero elenco segretarie della region del cliente se il cliente è italia
                // altrimenti se estero seleziono GDPE
                String ruolo ;
                if ( acc.BillingCountry == 'IT' ){
                    //06/11/18: EScudo, edited for new hierarchy
                    //ruolo = Cost.RUOLO_SEG+'-R' + acc.Z_Region__c;
                    if(AccountUtilities.isMacroArea(acc.Z_MacroArea__c))
                        ruolo = Cost.RUOLO_SEG+'-' + acc.Z_MacroArea__c;
                    else
                        ruolo = Cost.RUOLO_DIY;
                } else{
                    ruolo = Cost.RUOLO_GDPE;
                } 
                
                List<User> listUser=[select id from User where isActive = true AND UserRole.Name= :ruolo];
                
                if(listUser!=null && !listUser.isEmpty()){
                    List<Task> taskList = new List<Task>();
                    for(User u: listUser){
                        Task t = new Task();    
                        t.OwnerId = u.id;
                        t.Description = 'Variazione anagrafica cliente '+acc.Name+' richiede l\' attivazione del workflow';
                        t.WhatId=acc.Id;
                        t.Subject='Attiva Estensione Anagrafica';
                        t.Priority='Alta';
                        t.Status='Non iniziata';
                        t.ActivityDate = dateActivity ;
                        taskList.add(t);
                    }
                    
                    //Inserimento task
                    insert taskList;
                }
                 /*    
                    Roberto 2020/11/20 Modifica per evitare di attribuire il tiporecord WEA alla variazione
                       di campi sensibili per i clienti fatturabili 
                
                acc.Z_Tipo_Variazione_in_WEA__c = 'Variazione Anagrafiche Standard'; 
                acc.RecordTypeId = rectype.Id;                
                VariabiliStatiche.runUpdateAccStartWEA = true;
                */
               
            }
        }
    }   
}