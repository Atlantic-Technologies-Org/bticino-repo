/*  
    Test Class: Test_Progetto
*/
trigger Potenziale on Potenziale__c (before insert, before update, before delete ) {
    if(Trigger.isBefore){
        if(Trigger.isInsert){
            PotenzialeHandler.popolaIdProgetto(Trigger.new, null);
        }
        if(Trigger.isUpdate){
            PotenzialeHandler.popolaIdProgetto(Trigger.new, Trigger.oldMap);
        }
        if(Trigger.isDelete){
            PotenzialeHandler.preventDeletePotenziale(Trigger.old);//BICSWT-969 MRicotta
        }
    }
}