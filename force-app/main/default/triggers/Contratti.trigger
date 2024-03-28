/**
*  Autore:          MVitamia
*  Data creazione:  09/01/2018
*  Descrizione:     Gestisce tutti gli eventi relativi all'oggetto Contract
*
* Edit: EScudo 18/01/2019
**/ 
trigger Contratti on Contract (Before Insert, After Insert, Before Update, After Update, Before Delete, After Delete) {

    /* CHIAMATA AL PACCHETTO GESTITO Declarative Lookup Rollup Summaries Tool package (dlrs)
    * PER LA ROLLUP NUMERO CONTRATTI SULL'ACCOUNT
    * CLASSE DI TEST: dlrs_ContractTest*/
    dlrs.RollupService.triggerHandler(Contract.SObjectType);

    /* Before Insert */
    if(Trigger.isInsert && Trigger.isBefore) {
        
    }
    /* After Insert */
    else if(Trigger.isInsert && Trigger.isAfter) {
        //ContrattiHandler.AggiornaCodiceContratto(Trigger.New, null);
    }
    /* Before Update */
    else if(Trigger.isUpdate && Trigger.isBefore) {
        ContrattiHandler.AggiornaCodiceContratto(Trigger.New, Trigger.OldMap);
    }
    /* After Update */
    else if(Trigger.isUpdate && Trigger.isAfter) {
        
    }
    /* Before Delete */
//    else if(Trigger.isDelete && Trigger.isBefore) {
        
//    }
    /* After Delete */
//    else if(Trigger.isDelete && Trigger.isAfter) {
        
//    }
}