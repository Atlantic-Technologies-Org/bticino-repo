/*
    Test Class: Test_BS_AccordoStudio_Controller
*/

global class BS_AccordoStudio_Controller {
    @auraEnabled
    public static Z_Accordo_Studio__c retrieveAccordo(id idAccStudio) {
        return [Select id, Z_Stato__c, CreatedById from Z_Accordo_Studio__c where id = :idAccStudio];
    }
    
    
    @auraEnabled
    public static Boolean retrieveStampaPermission() {
        UserPermission__c usp = UserPermission__c.getInstance();
        Boolean isOk = usp.CreaDocumentoAccordoStudio__c;
        return isOk;
    }
    
    @auraEnabled
    public static Boolean retrieveCreaSchedaPermission() {
        UserPermission__c usp = UserPermission__c.getInstance();
        Boolean isOk = usp.CreaSchedaChiusuraAccordoStudio__c;
        return isOk;
    }
    
}