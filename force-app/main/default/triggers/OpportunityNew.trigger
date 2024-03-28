// Test Class: TEST_OpportunityHandler
trigger OpportunityNew on Opportunity (before insert, before update, before delete, after update, after insert ) {
    if(!VariabiliStatiche.skipForNegoziazione && !VariabiliStatiche.skipForAggCheckOpty ) {
        if (Trigger.isBefore) {
            if (Trigger.isInsert) {
                OpportunityHandler.inserisciOwner(Trigger.new, null);
                OpportunityHandler.updateFromProjectInfo(Trigger.New, null); //LaTrap Bicswt-701
                OpportunityHandler.bloccaOptyClientePeriodoCompetenza(Trigger.new);//BICSWITCHON POC3
                OpportunityHandler.setPeriodoCompetenzaOptyCliente(Trigger.new);//BICSWITCHON POC3
                OpportunityHandler.setRegione(Trigger.new);//BICSWITCHON POC4 region per calcolo del semaforo in negoziazione
                //OpportunityHandler.setBloccoCreazioneTrattativa(Trigger.new);//BICSWITCHON POC4 setta blocco creazione trattativa
            }
            if (Trigger.isUpdate) {
                OpportunityHandler.inserisciOwner(Trigger.new, Trigger.oldMap);
                OpportunityHandler.updateFromProjectInfo(Trigger.new, Trigger.oldMap); //LaTrap Bicswt-701
                OpportunityHandler.bloccaOptyClientePeriodoCompetenza(Trigger.new);//BICSWITCHON POC3
                OpportunityHandler.setPeriodoCompetenzaOptyCliente(Trigger.new);//BICSWITCHON POC3
                OpportunityHandler.setFieldsCloseOpty(Trigger.new,Trigger.oldMap);//BICSWITCHON POC3
                OpportunityHandler.setRegione(Trigger.new);//BICSWITCHON POC4 region per calcolo del semaforo in negoziazione
                OpportunityHandler.setCloseDate(Trigger.new,Trigger.oldMap);//BICSWITCHON POC4 region per calcolo del semaforo in negoziazione
            } 
            if (Trigger.isDelete) {
                OpportunityHandler.bloccaDelete(Trigger.Old);
            }
        }else if(Trigger.isAfter){//BICSWITCHON POC3
            if (Trigger.isInsert) {
                OpportunityHandler.creaNegoziazione(Trigger.new);//BICSWITCHON POC4 genera negoziazione per opportunità Promo
            }
            if (Trigger.isUpdate) { 
                OpportunityHandler.resetCheckAggiornamentoManuale(Trigger.new);//BICSWITCHON POC3
                OpportunityHandler.setProgetto(Trigger.new,Trigger.oldMap);//BICSWT-978
            }
        }
    }
}