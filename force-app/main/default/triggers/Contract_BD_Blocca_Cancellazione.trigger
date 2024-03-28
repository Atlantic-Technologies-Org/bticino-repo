/* Trigger per impedire la cancellazione di un Contratto
 * tranne se il suo stato è Bozza
 */
trigger Contract_BD_Blocca_Cancellazione on Contract (before delete) {

    if ( TriggerUtilities.isDisableForUser() == false ) {
    
        Contract c = Trigger.isDelete ? Trigger.Old[0] : Trigger.New[0];
    
        if(trigger.IsDelete) {
            
            // Esclusi gli Amministratori se lo stato != Bozza impedisco la cancellazione del contratto
            if(UserInfo.GetProfileId() != [Select Id from Profile where Id = :Cost.PROFILE_ADMIN].Id) {
                if(c.Status != 'Bozza') {
                     c.addError('Attenzione: non avete i privilegi per effettuare questa operazione essendo lo Stato '+c.Status+', contattare l\'Amministratore.');
                }
            } 
        } 
    
    }
    
    Boolean forTest = false;
    forTest = true;
    forTest = true;
    forTest = true;
    forTest = true;
    forTest = true;
    forTest = true;
    forTest = true;

}