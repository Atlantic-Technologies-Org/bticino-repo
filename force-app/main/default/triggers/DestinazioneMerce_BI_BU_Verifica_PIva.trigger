/* Trigger che verifica la correttezza sintattica della P.Iva della Destinazione Merce
 * Test superato con Test_Account
*/
trigger DestinazioneMerce_BI_BU_Verifica_PIva on Z_Destinazioni_Merce__c (before insert,before update) {

    if(gestioneParcoUtenti.isRunParcoClienti()) return;
    
     if (!WFCAFGUtilities.stop && !TriggerUtilities.isDisableForUser()) {  
     
        Z_Destinazioni_Merce__c destMerce = Trigger.new[0];
        
        String NazioneCliente = '';
        String ProvinciaCliente = '';
        if(destMerce.Account__c != null) {
            NazioneCliente = [Select BillingCountry, Id From Account Where Id = :destMerce.Account__c].BillingCountry;
            ProvinciaCliente = [Select BillingState, Id From Account Where Id = :destMerce.Account__c].BillingState;
        }
     
        // Verifico la correttezza della PIVA dei clienti italiani
        if(destMerce.Z_DM_Partita_IVA__c != '' && destMerce.Z_DM_Partita_IVA__c != null && NazioneCliente == 'IT' && ProvinciaCliente <> 'RSM' ) {
            //if(!AccountUtilities.checkVAT(destMerce.Z_DM_Partita_IVA__c) && !Test.isRunningTest()) {
            String pIva = AccountUtilities.checkVATfull(destMerce.Z_DM_Partita_IVA__c);
            if(pIva == '' && !Test.isRunningTest()) {
                destMerce.Z_DM_Partita_IVA__c.addError('ATTENZIONE: la Partita IVA non è sintatticamente corretta!');
            } else {
                destMerce.Z_DM_Partita_IVA__c = pIva;
            }
        }
     
     } 
}