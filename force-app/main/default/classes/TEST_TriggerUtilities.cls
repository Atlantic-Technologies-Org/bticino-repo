@isTest
public class TEST_TriggerUtilities {
	@isTest
    public static void Test00(){
        UserPermission__c userper = new UserPermission__c();
        userper.Z_BypassDisattivaTrigger__c = true;
        //boolean isBypassTrigger = true;
		//TriggerUtilities.isBypassTrigger = isBypassTrigger;
        
        TriggerUtilities.isBicUser();
        TriggerUtilities.isDisableForUser();
        boolean val = TriggerUtilities.isBypassTrigger;
        TriggerUtilities.isDisableOggettoZed();
    }
}