/* Trigger che aggiorna il N.Totale dei solleciti e la Data dell'ultimo sollecito sul Contratto corrispondente */
trigger Sollecito_Contratto_AI_AU_AD_AUD_Aggiorna_Totale_e_Ultima_Data on Z_Sollecito_Contratto__c (after insert,after update,after delete,after undelete) {

     if ( TriggerUtilities.isDisableForUser() == false ) {

        // Se l'evento è legato alla cancellazione (after delete, after undelete) esiste solo Trigger.Old.
        Contract c = new Contract();
        Id idContract;
        if(trigger.isInsert || trigger.isUndelete) {
            Z_Sollecito_Contratto__c sollCo =  Trigger.new[0]; 
            idContract = sollCo.Z_Contratto__c;
            c = [select Id, Z_Num_Chiamate_Sollecito__c, Z_Data_ultimo_sollecito__c from Contract where Id = :idContract];  
        } else if(trigger.isUpdate) {
            Z_Sollecito_Contratto__c sollCo =  Trigger.new[0];
            Z_Sollecito_Contratto__c sollCoOld =  Trigger.old[0];
            idContract = sollCoOld.Z_Contratto__c;
            c = [select Id, Z_Num_Chiamate_Sollecito__c, Z_Data_ultimo_sollecito__c from Contract where Id = :idContract];
        } else if (trigger.isDelete) {
            Z_Sollecito_Contratto__c sollCoOld =  Trigger.old[0];
            idContract = sollCoOld.Z_Contratto__c;
            c = [select Id, Z_Num_Chiamate_Sollecito__c, Z_Data_ultimo_sollecito__c from Contract where Id = :idContract];
        }
   
        // Ricavo il N° dei solleciti già esistenti e la Data più recente
        List<Z_Sollecito_Contratto__c> lSollCo = [select Id, Z_Data_Sollecito__c 
                                                  from Z_Sollecito_Contratto__c 
                                                  where Z_Contratto__c = :idContract
                                                  Order By Z_Data_Sollecito__c DESC];
        Integer numSoll = 0;
        Date dtUltimoSoll = null;
        if(!lSollCo.isEmpty()) {
            for(Z_Sollecito_Contratto__c sc : lSollCo) {
                numSoll++;
            }
            for(Z_Sollecito_Contratto__c sc : lSollCo) {               
                if(dtUltimoSoll == null) {
                    dtUltimoSoll = sc.Z_Data_Sollecito__c;
                } else {
                    if(dtUltimoSoll < sc.Z_Data_Sollecito__c) {
                        dtUltimoSoll = sc.Z_Data_Sollecito__c;
                    }
                }               
            }
        }
   
        // Aggiorno il N. dei Solleciti e la Data di Ultimo Sollecito
        if(trigger.isUpdate) { // Per modificare il N.Solleciti anche nel caso in cui il contratto sia scaduto
            c.Z_Num_Chiamate_Sollecito__c = -1;
            update c;            
        }
        c.Z_Data_ultimo_sollecito__c = dtUltimoSoll;
        c.Z_Num_Chiamate_Sollecito__c = numSoll;         
        update c;
    }
}