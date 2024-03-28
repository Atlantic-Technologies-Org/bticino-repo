/**
 * Auto Generated and Deployed by the Declarative Lookup Rollup Summaries Tool package (dlrs)
 **/
trigger dlrs_Z_Gruppo_offertaTrigger on Z_Gruppo_offerta__c
    (before delete, before insert, before update, after delete, after insert, after undelete, after update)
{
    dlrs.RollupService.triggerHandler(Z_Gruppo_offerta__c.SObjectType);
}