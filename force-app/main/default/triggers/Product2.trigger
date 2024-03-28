/**
 * Created by ftrapani on 20/01/2020.
 */

trigger Product2 on Product2 (after update, before insert) {
    if(Trigger.isAfter){
        if(Trigger.isUpdate) {
            ProductHandler.updateField4Rollup(Trigger.new,Trigger.oldMap);
        }
    } else if(Trigger.isBefore){
        if(Trigger.isInsert) {
            ProductHandler.prepopulateMR(Trigger.new);
        }
    }
}