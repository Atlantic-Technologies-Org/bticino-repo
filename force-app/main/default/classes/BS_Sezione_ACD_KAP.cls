public without sharing class BS_Sezione_ACD_KAP {

    @auraEnabled
    public static Integer getUsePermission(){
        Id idUtente = UserInfo.getUserId();
        Integer ret = -1;
        User currUser = [SELECT Id, UserRole.Name, Profile.PermissionsModifyAllData FROM User WHERE Id =: idUtente];
        if(currUser.UserRole.Name == 'KAM-PR' || currUser.UserRole.Name == 'KAU-PR' || currUser.Profile.PermissionsModifyAllData){
            ret = 0;
        }
        return ret;
    }
    @auraEnabled
    public static Z_Progetto__c getProgetto(String parameterId){
        return  [SELECT Id,Name,Z_Anno_di_competenza__c,Z_ACD_KAP__c FROM Z_Progetto__c WHERE Id =: parameterId LIMIT 1];
    }
    @auraEnabled
    public static User getUser(String parameterId){
        User ret = new User();
        if(string.isNotBlank(parameterId)){
            ret = [SELECT Id,FirstName,LastName FROM User WHERE Id =: parameterId LIMIT 1];
        }
        return ret;
    }
    @auraEnabled
    public static List<Map<String,String>> getAnno(){

        Schema.DescribeFieldResult fieldResult = Z_Progetto__c.Z_Anno_di_competenza__c.getDescribe();
        List<Map<String,String>> resultList = new List<Map<String,String>>();
        List<Schema.PicklistEntry> values = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry v : values) {
            Map<String,String> picklistValue = new Map<String,String>();
            picklistValue.put('value',v.getValue());
            picklistValue.put('label',v.getLabel());
            resultList.add(picklistValue);
        }
        return resultList;
    }
    @auraEnabled
    public static void saveProject(Z_Progetto__c project){
        update project;
    }
    /*
    @auraEnabled
    public static void salvaProject(Id prgId,Id userId,String sAnno){
        Z_Progetto__c currentPrg = [SELECT Id,Z_Anno_di_competenza__c,Z_ACD_KAP__c FROM Z_Progetto__c WHERE Id =: prgId];
        currentPrg.Z_Anno_di_competenza__c = sAnno;
        currentPrg.Z_ACD_KAP__c = userId;
        system.debug('###MIRKOSIMONE::userId::'+userId);
        try{
            system.debug('###MIRKOSIMONE::TRY::');
            update currentPrg;
        } catch(exception e){
            system.debug('###MIRKOSIMONE::catch::'+e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }

    }
*/
    @auraEnabled
    public static String getUIThemeDescription() {
        String theme = UserInfo.getUiThemeDisplayed();
        return theme;
    }

}