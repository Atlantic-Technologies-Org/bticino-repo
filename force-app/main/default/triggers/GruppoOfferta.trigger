trigger GruppoOfferta on Z_Gruppo_offerta__c (after insert, after update, before update, before insert ) {
    if(!VariabiliStatiche.skipForNegoziazione && !VariabiliStatiche.skipForReopen ) {
        if (Trigger.isInsert) {
            if (Trigger.isBefore) {
                GruppoOffertaHandler.valorizzaOrdineStampa(Trigger.new, null);
            }
            if (Trigger.isAfter) {

                GruppoOffertaHandler.valorizzaFlagVariato(Trigger.new, null);
                GruppoOffertaHandler.valorizzaQMCsuRighe(Trigger.new, null);
            }
        }
        if (Trigger.isUpdate) {
            if (Trigger.isBefore) {
                GruppoOffertaHandler.valorizzaOrdineStampa(Trigger.new,Trigger.oldMap);
            }
            if (Trigger.isAfter) {

                GruppoOffertaHandler.valorizzaQMCsuRighe(Trigger.new,Trigger.oldMap);
            }
        }
    }
}