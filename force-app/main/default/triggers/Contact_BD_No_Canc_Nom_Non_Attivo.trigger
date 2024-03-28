/*
 * Alberto: 16.11.2010
 * Impedisce che venga cancellato un nominativo di un cliente Non Attivo
 */
trigger Contact_BD_No_Canc_Nom_Non_Attivo on Contact (before delete) {
/*
    // 08.05.2012:AFranzini - Se sto cambiando il Parco Clienti rendo inattivo il trigger
    if(gestioneParcoUtenti.isRunParcoClienti()) return;

    if (!WFCAFGUtilities.stop)
    {              
        Contact oldC = new Contact();
        Integer nCon ;

        oldC = Trigger.old[0];
        
        // Se il nominativo non è principale (di cui c'é già il controllo) ed ha il campo di stato Non Attivo non si può cancellare
        if (!oldC.Z_Nominativo_Principale__c && oldC.Z_Stato_Nominativo__c == 'Non Attivo')
        {
            oldC.addError('Non è possibile eliminare un nominativo di un cliente Non Attivo');
        }
    }
*/
}