/**
*   Author:         Andrea Borsani
*   Company:        Atlantic Technologies S.P.A. - atlantic-technologies.com
*   Creation Date:  11/04/2024
*   Description:
*   Test classes:   Test_InputLookupCtrl
*
**/
public without sharing class InputLookupCtrl {
	
	static final String CLASS_NAME = InputLookupCtrl.class.getName();
	
	@AuraEnabled
	public static List<SObject> fetchRecords(String objectName, List<String> filterFields,
			String searchString) {
		
		String debugPrefix = '### '+CLASS_NAME+'.fetchRecords ';
		
		System.debug(debugPrefix+'searchString: ' + searchString);
		
		List<SObject> retListSObj = new List<SObject>();
		
		if(String.isNotBlank(searchString)){
			
			String  filterFieldsString  = String.join(filterFields,',');
			String  value2Search = '%' + searchString.trim() + '%' ;
			
			String SOSLQuery =  'FIND :searchString IN NAME FIELDS RETURNING ' + objectName +
					' (' + filterFieldsString +
					' WHERE Name LIKE :value2Search '+
					'ORDER BY Name ASC )';
			
			System.debug(debugPrefix+'value2Search '+value2Search+'\nSOSLquery '+SOSLQuery);
			
			List<List<SObject>> searchList = Search.query(SOSLQuery);
			retListSObj.addAll(searchList[0]);
		}
		
		return retListSObj;
	}
}