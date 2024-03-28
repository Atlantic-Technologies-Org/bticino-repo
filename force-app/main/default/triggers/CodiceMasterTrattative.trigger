/**
 * Created by ftrapani on 20/12/2019.
 */

trigger CodiceMasterTrattative on Z_Codici_Master_Trattative__c (before insert) {
    if(Trigger.isBefore && Trigger.isInsert){

        CodiceMasterTrattativeHandler.verificaAltriInsert(Trigger.new);


    }
}