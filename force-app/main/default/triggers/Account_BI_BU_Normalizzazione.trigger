// Commento per Aggiornamento Utenza
trigger Account_BI_BU_Normalizzazione on Account (before insert, before update)
{
    // 08.05.2012:AFranzini - Se sto cambiando il Parco Clienti rendo inattivo il trigger
    if(gestioneParcoUtenti.isRunParcoClienti()) return;    
    
    //05/02/2016:ABorsaniaggiunto isBypassTrigger
    if (!WFCAFGUtilities.stop && (!TriggerUtilities.isDisableForUser() || TriggerUtilities.isBypassTrigger))
    {
        Account acc = Trigger.new[0];
        
        if (Trigger.isInsert)
        {
            acc.Z_Name_Norm__c = Normalization.BasicNormalize(acc.Name);
            acc.Z_BillingStreet_Norm__c = Normalization.NormalizeAddress(acc.BillingStreet);
            acc.Z_BillingCity_Norm__c = Normalization.BasicNormalize(acc.BillingCity);
            acc.Z_Phone_Norm__c = Normalization.BasicNormalize(acc.Phone);
        }
        else if (Trigger.isUpdate)
        {
            Account oldAcc = Trigger.old[0];
            
            //if (acc.Name != oldAcc.Name)
                acc.Z_Name_Norm__c = Normalization.BasicNormalize(acc.Name);
            //if (acc.BillingStreet != oldAcc.BillingStreet)
                acc.Z_BillingStreet_Norm__c = Normalization.NormalizeAddress(acc.BillingStreet);
            //if (acc.BillingCity != oldAcc.BillingCity)
                acc.Z_BillingCity_Norm__c = Normalization.BasicNormalize(acc.BillingCity);
            //if (acc.Phone != oldAcc.Phone)
                acc.Z_Phone_Norm__c = Normalization.BasicNormalize(acc.Phone);
        }
    }
}