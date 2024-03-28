@isTest
public class Test_Util {
    static testMethod void TestQueryObject(){
		Map<String, Schema.SobjectField> accField = Schema.SObjectType.Cost__c.fields.getMap();
        //List<Schema.SObjectField> resultList = M.values();
        Test.startTest();
        Util.createQueryWritableFields(accField);
        Test.stopTest();
        //Util.createQueryWritableFields(accField);
    }

    static testMethod void TestPermission(){

        Boolean whoAreYou = Util.isSandboxOrg;
        Util.PermissionReport pReport = Util.HasCreatePermission('Z_WEA_Documenti__c', UserInfo.getUserId());
    }

    static testMethod void TestUserRole(){
        UserRole ur = null;
        ur = Util.URoleSegKap;

    }
    static testMethod void TestNoRecordNeed(){
        String val = 'Test1,Test2';
        Set<String> setObj = new Set<String>();
        Test.startTest();
        Util.isSandbox();
        
        Util.getEmailTemplate('Test');
        Util.getMetodiPagamento_eCommerce();
        Util.initSetFromField(setObj, val);
        Test.stopTest();
    }
    static testMethod void TestCustomSetting(){
        Cost__c cost = new Cost__c();
        cost.Name = 'Test';
        cost.CostValue__c = 'Test';
        insert cost;
		Test.startTest();
		Util.getMapFromCost();
        Test.stopTest();        
    }
    static testMethod void TestRoleAndRecordType(){
        list<RecordType> rt = [Select DeveloperName From RecordType Where sobjecttype ='Account' Limit 1];
        UserRole par = new UserRole();
        par.Name = 'TestPar';
        insert par;
        UserRole chi = new UserRole();
        chi.Name = 'TestChi';
        chi.ParentRoleId = par.Id;
        insert chi;
        Set<Id> SetChildId = new Set<Id>();
        SetChildId.add(chi.Id);
        Set<Id> SetParId = new Set<Id>();
        SetParId.add(par.Id);        
        
        Test.startTest();
        Util.retrieveRecordType(rt[0].DeveloperName, 'Account');
        Util.getParentRoleId(SetChildId);
        Util.getAllSubRoleIds(SetParId);
        Test.stopTest();
    }
}