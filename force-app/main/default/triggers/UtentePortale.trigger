/**
* Autore:   Lorenzo Senesi
* Data:     10 Ottobre 2019
*
* DESCRIZIONE: Contiene le logiche relative al Z_PortalUser__c
*
**/

trigger UtentePortale on Z_PortalUser__c (before insert, before update, before delete, after insert, after update, after delete, after undelete) {

    if (Trigger.isAfter) {
        if (Trigger.isUpdate) {
            UtentePortaleHandler.disablePortalUser(Trigger.newMap, Trigger.oldMap);
        }
    }
}