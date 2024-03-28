/*
 * Trigger che alza il flag di presenza Commenti all'interno di un Caso
 */
trigger Commenti_Caso_AI_Visualizza_Led on CaseComment (after insert) {
    if ( TriggerUtilities.isDisableForUser() == false ) {
        if (Trigger.isInsert) {
            CaseComment commenti = Trigger.New[0];    
            Case caso = [select id, Z_Commenti_Caso__c from Case where id = :commenti.ParentId limit 1];
   
            //Alzo il flag Commenti Caso all'interno del tkt
            caso.Z_Commenti_Caso__c = true;
            
            WFCAFGUtilities.stop = true;
            update caso;
        }
    }
}