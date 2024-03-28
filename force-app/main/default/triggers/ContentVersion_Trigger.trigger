/**
*   Autore:         Andrea Borsani
*   Data creazione: 07/10/2014
*   Descrizione:    Trigger che gestisce tutti gli eventi relativi all'oggetto ContentVersion
*
**/
trigger ContentVersion_Trigger on ContentVersion (after delete, after insert, after undelete, 
                                        after update, before delete, before insert, before update) {
    if(TriggerUtilities.isDisableForUser()){return;}
    if(Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate || Trigger.isUnDelete)){
        
        //07/10/2014:ABorsani: verifico presenza del flag ultima versione una sola volta
        ContentVersion_Class.CheckUltimaVersionePrev(Trigger.new, Trigger.oldMap);
        ContentVersion_Class.HandleTicketPreventivazione(Trigger.new, Trigger.newMap);
    }
    if(Trigger.isBefore){
        if(Trigger.isInsert){
            //ContentVersion_Class.HandleTicketPreventivazione(Trigger.new, Trigger.newMap);
        }                                            
    }
}