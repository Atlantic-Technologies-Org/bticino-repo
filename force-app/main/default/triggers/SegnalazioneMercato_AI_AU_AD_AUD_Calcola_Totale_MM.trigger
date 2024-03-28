/* Trigger che aggiorna il numero totale delle MM associate alla SM */
trigger SegnalazioneMercato_AI_AU_AD_AUD_Calcola_Totale_MM on Z_Segnalazioni_Mercato__c (after insert, after update,after delete,after undelete) {
    
    User us = new User();
    us = [Select Profile.Name From User where Id =:UserInfo.getUserId()];    
    
    if (!TriggerUtilities.isDisableForUser() || us.Profile.Name == Cost.Profile_Name_Amm ) {

        Integer cont = 0;
        
        if(Trigger.isUndelete) {
        
            // Se inserisco una SM aggiorno il totale delle MM associate
            Z_Segnalazioni_Mercato__c sm = Trigger.new[0];
            
            if(sm.Z_MM_Microsegnalazione__c) {
                List<Z_Segnalazioni_Mercato__c> lMM = [select Id from Z_Segnalazioni_Mercato__c Where Z_MM_SM__c = :sm.Id and Z_MM_Microsegnalazione__c = true];
                if(!lMM.isEmpty()) {
                    cont = lMM.size();
                } else {
                    cont = 0;
                }
                // Per evitare errore se SM non esiste per la MM cerco la lista e aggiorno il totolare solo se SM esiste
                List<Z_Segnalazioni_Mercato__c> lSegnM = [select Id, Z_MM_Num_Totale__c from Z_Segnalazioni_Mercato__c Where Id = :sm.Id];
                if(!lSegnM.isEmpty()) {
                    for(Z_Segnalazioni_Mercato__c lS : lSegnM) {
                        lS.Z_MM_Num_Totale__c = cont;
                        update lS;
                    }
                }
            }
        } else if( Trigger.isUpdate  ) { 
                
            Z_Segnalazioni_Mercato__c sm = Trigger.new[0];
            
            // Se associo una MM aggiorno il totale delle MM associate sulla SM
            if(sm.Z_MM_Microsegnalazione__c && sm.Z_MM_SM__c!=null) {
            
                // Se aggiorno/associo una MM aggiorno il totale delle MM alla sua SM associata
                List<Z_Segnalazioni_Mercato__c> lMM = [select Id from Z_Segnalazioni_Mercato__c Where Z_MM_SM__c = :sm.Z_MM_SM__c and Z_MM_Microsegnalazione__c = true];
                if(!lMM.isEmpty()) {
                    cont = lMM.size();
                } else {
                    cont = 0;
                }
                // Per evitare errore se SM non esiste per la MM cerco la lista e aggiorno il totolare solo se SM esiste
                List<Z_Segnalazioni_Mercato__c> lSegnM = [select Id, Z_MM_Num_Totale__c from Z_Segnalazioni_Mercato__c Where Id = :sm.Z_MM_SM__c];
                if(!lSegnM.isEmpty()) {
                    for(Z_Segnalazioni_Mercato__c lS : lSegnM) {
                        lS.Z_MM_Num_Totale__c = cont;
                        update lS;
                    }
                }
            }
            
        } else if(Trigger.isDelete) {
            
            // Se cancello una MM aggiorno il totale delle MM sulla SM corrispondente
            Z_Segnalazioni_Mercato__c smOld = Trigger.old[0];
            
            if(smOld.Z_MM_Microsegnalazione__c) {
                List<Z_Segnalazioni_Mercato__c> lMM = [select Id from Z_Segnalazioni_Mercato__c Where Z_MM_SM__c = :smOld.Z_MM_SM__c and Z_MM_Microsegnalazione__c = true];
                if(!lMM.isEmpty()) {
                    cont = lMM.size();
                } else {
                    cont = 0;
                }
                // Per evitare errore se SM non esiste per la MM cerco la lista e aggiorno il totolare solo se SM esiste
                List<Z_Segnalazioni_Mercato__c> lSegnM = [select Id, Z_MM_Num_Totale__c from Z_Segnalazioni_Mercato__c Where Id = :smOld.Z_MM_SM__c];
                if(!lSegnM.isEmpty()) {
                    for(Z_Segnalazioni_Mercato__c lS : lSegnM) {
                        lS.Z_MM_Num_Totale__c = cont;
                        update lS;
                    }
                }
            }
            
        }

    }

}