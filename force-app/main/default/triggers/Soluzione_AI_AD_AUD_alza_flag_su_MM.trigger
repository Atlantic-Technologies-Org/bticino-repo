/* Trigger che aggiorna un flag sulla MM CHIUSA per indicare se questa è stata risolta direttamente 
senza associarla ad una SM
Quando alzo il flag Chiusura diretta vado ad impostare il titolare della MM con il nome del FTC 
che l ha creata.
Inoltre è necessario impostare il tipo record chiuso*/

trigger Soluzione_AI_AD_AUD_alza_flag_su_MM on Z_Soluzione_MM__c (after insert, after delete, after undelete) {
    
    //Gestione inserimento/cancellazione di una soluzione
    if(Trigger.isDelete) {
    
        // Se CANCELLO una soluzione
        Z_Soluzione_MM__c solMMOld = Trigger.old[0];
        
        // Se non esistono altre soluzioni abbasso il flag sulla MM corrispondente
        List<Z_Soluzione_MM__c> lAltreSolMM = [Select Id From Z_Soluzione_MM__c Where Id != :solMMOld.Id and Z_Microsegnalazione__c = :solMMOld.Z_Microsegnalazione__c];
        if(lAltreSolMM.isEmpty()) {        
            Z_Segnalazioni_Mercato__c segnMM = [Select Z_MM_Soluz_Diretta__c From Z_Segnalazioni_Mercato__c Where Id = :solMMOld.Z_Microsegnalazione__c];
            segnMM.Z_MM_Soluz_Diretta__c = false;
            update segnMM;
        }
        
    } else if(Trigger.isInsert || Trigger.isUndelete) {
        
        // Se CREO o RIPRISTINO una soluzione alzo il flag sulla MM corrispondente
        Z_Soluzione_MM__c solMM = Trigger.new[0];
        Z_Segnalazioni_Mercato__c segnMM = [Select Z_MM_Soluz_Diretta__c, Z_SM_Stato__c From Z_Segnalazioni_Mercato__c Where Id = :solMM.Z_Microsegnalazione__c];
        segnMM.Z_MM_Soluz_Diretta__c = true;
        segnMM.Z_SM_Stato__c = 'Chiuso';
        update segnMM;
    }
    }
    
    //Cambio titolarità MM nel caso di passaggio di stato "Chiuso"
    //viene forzato l'utente che ha inserito la MM   e lo stato della MM in Chiuso
   // Z_Segnalazioni_Mercato__c MM = [Select Status From Z_Segnalazioni_Mercato__c Where Id = :solMM.Z_Microsegnalazione__c];