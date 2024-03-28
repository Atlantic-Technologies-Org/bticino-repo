trigger ClientiCoinvolti on Z_Clienti_Coinvolti__c (before insert,after insert,before update,after update, before delete, after delete) {
/*	
	Classe di Test: TEST_ClientiCoinvoltiHandler
*/
    if(Trigger.isBefore){
        if(Trigger.isInsert){
            ClientiCoinvoltiHandler.valorizzaIdProgetto(Trigger.new, null);
            ClientiCoinvoltiHandler.inserisciVenditore(Trigger.new, null);
            ClientiCoinvoltiHandler.generaTeamAzione(Trigger.new, null);
        }
        if(Trigger.isUpdate){
            //ClientiCoinvoltiHandler.valorizzaExternalId(Trigger.new, Trigger.oldMap);
            ClientiCoinvoltiHandler.generaTeamAzione(Trigger.new, Trigger.oldMap); // MMARINELLI - VERIFICARE IL COMPORTAMENTO IN QUESTA POSIZIONE
        }
        if(Trigger.isDelete){
        //    ClientiCoinvoltiHandler.gestisciCCProgetto(null,Trigger.old);
        }
    }
    if(Trigger.isAfter){

        Boolean isDelete = false;
        system.debug('trigger isAfter insert');
        if(Trigger.isInsert){
            system.debug('trigger ClientiCoinvolti isAfter insert');
            //ClientiCoinvoltiHandler.generaTeamAzione(Trigger.new, null);
            //ClientiCoinvoltiHandler.gestisciCCProgetto(Trigger.new,null);
        }
        if(Trigger.isUpdate){
            ClientiCoinvoltiHandler.verificaAggiudicatari(Trigger.new, Trigger.oldMap);
        }

        if(Trigger.isDelete){
            isDelete = true;
        }

        //ClientiCoinvoltiHandler.gestisciAreaCompetenzaProgetto(Trigger.new,Trigger.old,isDelete);
    }



}