@IsTest
private class Test_PicklistValuesController {

    @IsTest
    static void testCoverage() {
        PicklistValuesController.getWrapperToDisplayJSON('Opportunity', 'Z_Settmerc__c', 'Categoria_Progetto__c');
        PicklistValuesController.getPickListValuesIntoList('Opportunity', 'StageName');
    }

}