/* Trigger che verifica che i BATCH di aggiornamento dei Clienti Coinvolti e del Team Azione in Gestione Parco siano terminati
 * Solo in quel caso elimina il Custom Setting del utente che impediva l'esecuzione di trigger e reg. di convalida
 * ed elimina il record per quel utente in modo da non occupare spazio in memoria
 */
trigger GestioneParcoClienti_AU_Verifica_Termine_BATCH on Z_GestioneParcoClienti_BATCH__c (after update) {
    
    if (TriggerUtilities.isDisableForUser() == false) {
    
        Z_GestioneParcoClienti_BATCH__c gpc = Trigger.New[0];
        
        // Se i BATCH sono entrambi terminati ed anche l'aggiornamento di Cli e Nom è terminato...
        if(gpc.Z_flag_Batch_PRG_CC_ATTIVO__c == FALSE && gpc.Z_flag_Batch_PRG_TAz_ATTIVO__c == FALSE && gpc.Z_flag_Aggiornam_Cli_Nom_ATTIVO__c == FALSE) {
        
            // ... cancello il Custom Setting che blocca trigger e reg. di convalida per quel utente
            List<GestioneParcoClienti__c> gpcExist = [select Id, setupOwnerId , flag_disattiva_trigger_e_reg_conv__c
                                                      from GestioneParcoClienti__c 
                                                      where setupOwnerId = :UserInfo.getUserId()];                                                     
            if(!gpcExist.isEmpty()) {
                delete gpcExist;    
            }
            
            // ... cancello il record di quel utente sull'oggetto
            List<Z_GestioneParcoClienti_BATCH__c> gpcBatchList = [select Id, Z_UserId__c
                                                                  from Z_GestioneParcoClienti_BATCH__c
                                                                  where Z_UserId__c = :UserInfo.getUserId()];
            if(!gpcBatchList.isEmpty()) {
                delete gpcBatchList;   
            }
       
        }    
    }
}