@IsTest
private class Test_InvokePicklistDescribe {
    
    @IsTest
    static void Invoke_PicklistDescribe() {
    
        List<Invoke_PicklistDescribe.RequestResult> listRR = new List<Invoke_PicklistDescribe.RequestResult>();
    
        Invoke_PicklistDescribe.RequestResult rr = new Invoke_PicklistDescribe.RequestResult();
        rr.objectApiName            =   Z_Offerta__c.getSObjectType().getDescribe().getName();
        
        DescribeFieldResult dfr     =   Z_Offerta__c.Z_Tipo__c.getDescribe();
        rr.fieldApiName             =   dfr.getName();
        
        List<PicklistEntry> listPE  =   dfr.getPicklistValues();
        rr.requestValueApiName      =   listPE[0].getValue();
    
        listRR.add(rr);
        
        List<Invoke_PicklistDescribe.RequestResult> listRRFin = Invoke_PicklistDescribe.getPicklistLabels(listRR);
        Invoke_PicklistDescribe.RequestResult rrFn = listRRFin[0];
        
        String expectedLabel = listPE[0].getLabel();
        system.assert(rrFn.resultLabel==expectedLabel,'Expected label ['+expectedLabel+'] instead of ['+rrFn.resultLabel+']');
    }

}