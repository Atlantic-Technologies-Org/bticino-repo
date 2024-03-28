/**
*   Author:         Andrea Borsani
*   Company:        Atlantic Technologies S.P.A. - www.atlantic-technologies.com
*   Creation Date:  02/10/2020
*   Description:    Used as invocable action to retrieve labels from picklist item API name
*	Test Classes:	Test_InvokePicklistDescribe
*
**/
global class Invoke_PicklistDescribe {
    
    @InvocableMethod(label      =   'Get picklist item label'
                    description =   'Retrives labels from picklist item API Name')
    global static List<RequestResult> getPicklistLabels(List<RequestResult> listRR){
        
        DescribeSObjectResult dsor;
        Map<String,  SObjectField> mapFields;
        List<Schema.PicklistEntry> listPE;
        
        for(RequestResult rr: listRR){
            
            system.debug('### Invoke_PicklistDescribe:getPicklistLabels - rr '+rr);
            
            dsor        =   Schema.getGlobalDescribe().get(rr.objectApiName).getDescribe();
            mapFields   =   dsor.fields.getMap();
            listPE      =   mapFields.get(rr.fieldApiName).getDescribe().getPicklistValues();
            
            for(PicklistEntry pe: listPE){
                if(pe.getValue()==rr.requestValueApiName){
                    
                    rr.resultLabel = pe.getLabel();
                }
            }
            
            system.debug('### Invoke_PicklistDescribe:getPicklistLabels - rr '+rr);
        }
        
        return listRR;
    }
    
    global class RequestResult {
        
        @InvocableVariable
        global String objectApiName;
        
        @InvocableVariable
        global String fieldApiName;
        
        @InvocableVariable
        global String requestValueApiName;
        
        @InvocableVariable
        global String resultLabel;
    }


}