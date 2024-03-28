@IsTest
private class Test_UtilMaps {
    
    public static testMethod void testCoverage(){
        
        Test.StartTest();
    
        Z_CAP__c cap = [SELECT  id
                        FROM    Z_CAP__c
                        LIMIT   1];
        
        Map<Id, List<Z_CAP__c>>          mapKeyCap       = new Map<Id, List<Z_CAP__c>>();
        Map<Id, Map<Id, List<Z_CAP__c>>> mapKeyKeyCap    = new Map<Id, Map<Id, List<Z_CAP__c>>>();
        
        Map<String, List<Z_CAP__c>> mapStrCap = new Map<String, List<Z_CAP__c>>();
        Map<String, Map<String, List<Z_CAP__c>>> mapStrStrCap = new Map<String, Map<String, List<Z_CAP__c>>>();
        
        Util_Maps.groupObjectByKey(mapKeyCap, cap, cap.Id);
        Util_Maps.groupObjectByKey(mapKeyCap, cap, cap.Id);
    
        Util_Maps.groupObjectByKey(mapStrCap, cap, cap.Id);
        Util_Maps.groupObjectByKey(mapStrCap, cap, cap.Id);
        
        Util_Maps.groupObjectBy2Keys(mapKeyKeyCap, cap, cap.Id, cap.Id);
        Util_Maps.groupObjectBy2Keys(mapStrStrCap, cap, cap.Id, cap.Id);
        
        Test.StopTest();
    }
    
    @testSetup
    public static void generateData(){
    
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;
    }
    
}