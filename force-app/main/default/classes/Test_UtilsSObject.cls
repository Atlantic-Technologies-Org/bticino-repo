/**
 * Test class for UtilsSObject.cls
 *
 * @lastUpdate 22/02/2017
 * @author  Gianluca Tessitore
 */
@isTest
private class Test_UtilsSObject {
	
	/**
	 * Test Object Class
	 */
	private class TestObjectClass{
		public TestObjectClass(){}
	}

	/**
	 * Test method to initialize test data
	 */
	@testSetup
	public static void initializeTestData(){
		
		//Inserimento custom setting campagne
		Campaign__c campCS = TestMethod_Data.createCampaignCustomSetting();

		Lead lead        = new Lead();
        lead.Lastname    = UtilsSObject.generateString(10);
        lead.Firstname   = UtilsSObject.generateString(10);
        lead.Salutation  = 'Sig.';
        lead.Company     = UtilsSObject.generateString(10);
        lead.Street      = UtilsSObject.generateString(10);
        lead.City        = 'Milano';
        lead.State       = 'MI';
        lead.PostalCode  = '20126';
        lead.Country     = 'IT';

        insert(lead);
	}

	/**
	 * Test method for isObjectBlank(SObject obj) method
	 */
	@isTest
	public static void testIsObjectBlank(){
		Test.startTest();

		Case currentCase = null;
		System.assert(UtilsSObject.isObjectBlank(currentCase));

		//Object blank, expected true
		System.assert(UtilsSObject.isObjectBlank(new Case()));

		List<Case> caseList = new List<Case>();
		caseList.add(new Case());
		caseList.add(new Case());

		//Expected false, because list contains item
		System.assert(!UtilsSObject.isObjectBlank(caseList));

		caseList = new List<Case>();

		//Expected true, because list is empty
		System.assert(UtilsSObject.isObjectBlank(caseList));

		//Object null, expected false
		System.assert(!UtilsSObject.isObjectBlank(new TestObjectClass()));

		//Create list of Object
		List<TestObjectClass> testObjectList = new List<TestObjectClass>();
		testObjectList.add(new TestObjectClass());
		testObjectList.add(new TestObjectClass());

		//List<TestObjectClass>, expected false because List is initilaized
		System.assert(!UtilsSObject.isObjectBlank(testObjectList));

		testObjectList = null;

		//Expected true, because list is null
		System.assert(UtilsSObject.isObjectBlank(testObjectList));

		testObjectList = new List<TestObjectClass>();

		//Expected true, beacuse list is empty
		System.assert(UtilsSObject.isObjectBlank(testObjectList));

		//Object not blank, expected false
		System.assert(UtilsSObject.isObjectBlank([SELECT Id FROM Lead LIMIT 1]) == false);

		Set<String> setId = new Set<String>();
		setId.add([SELECT Id FROM Lead LIMIT 1].Id);

		List<Lead> leadList = (List<Lead>) UtilsSObject.getObjectByIdForUpdate([SELECT Id FROM Lead LIMIT 1].Id);
		leadList 			= (List<Lead>) UtilsSObject.getObjectListById('Lead', setId);
		leadList 			= (List<Lead>) UtilsSObject.getObjectListById('Lead', setId, new Set<String>{'Z_Segnalatore__r.AccountId'});
		leadList 			= (List<Lead>) UtilsSObject.getObjectByNameAndField('Lead', 'Status', 'New', new Map<String, String>());

		Test.stopTest();
	}

}