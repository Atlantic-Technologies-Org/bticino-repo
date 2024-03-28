/**
 * Created by mmarinelli on 10/12/2020.
 */

trigger AltroClienteCoinvolto on Z_Altri_Clienti_Coinvolti_Impianto__c (before insert, before update) {
    AltroClienteCoinvoltoHandler acch = new AltroClienteCoinvoltoHandler();
    if(Trigger.isBefore){
        if(Trigger.isInsert){
            acch.populateKey(Trigger.new,null);
        }
        if(Trigger.isUpdate){
            acch.populateKey(Trigger.new,Trigger.oldMap);
        }
    }
}