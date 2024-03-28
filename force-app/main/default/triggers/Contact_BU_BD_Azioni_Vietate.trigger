// Commento per Aggiornamento Utenza
/*
 * Il trigger controlla che le operazioni di spostamento e cancellazione di un nominativo avvengano ...
 * ... solo se il campo "Codice Abilitazione Web GG" è valorizzato
 */

trigger Contact_BU_BD_Azioni_Vietate on Contact (before update,before delete)
{    
    // 08.05.2012:AFranzini - Se sto cambiando il Parco Clienti rendo inattivo il trigger
    if(gestioneParcoUtenti.isRunParcoClienti()) return;

    //29/08/2011:ABorsani: aggiunta condizione var statica runCodiceServizi
    //07/12/2011:ABorsani: rimossa condizione
    if (!WFCAFGUtilities.stop)// && !VariabiliStatiche.runCodiceServizi)
    {
        Contact c = new Contact();
        Contact oldC = new Contact();

        if (Trigger.isUpdate)
        {
            c = Trigger.new[0];
            oldC = Trigger.old[0];
        }

        if (Trigger.isDelete)
            c = oldC = Trigger.old[0];

        if (c.Z_Cod_Abilitazione_Web_GG__c != null)
        {
            if (Trigger.isUpdate && c.AccountId != oldC.AccountId)
                c.addError('Non è possibile spostare un nominativo con codice web GG assegnato.');
            if (Trigger.isDelete)
                c.addError('Non è possibile cancellare un nominativo con codice web GG assegnato.');
        }
        // Commentato da Roberto il 23/03/2011 in seguito a modifiche su trigger
        // Contact_BI_BU_Valorizza_Campi on Contact dove se si sposta un contatto, 
        // questo viene spostato sempre come nominativo NON principale
        //if (Trigger.isUpdate && c.AccountId != oldC.AccountId && c.Z_Nominativo_Principale__c != oldC.Z_Nominativo_Principale__c)
        //    c.addError('Non è possibile far diventare principale un contatto e assegnarlo ad un altro cliente contemporaneamente');
    }
}