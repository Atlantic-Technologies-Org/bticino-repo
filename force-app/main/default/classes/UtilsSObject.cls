/**
 * Utility class to check nullity on objects
 *
 * @lastUpdate 10/03/2017
 * @author Gianluca Tessitore
 * 
 */
public without sharing class UtilsSObject {
	
	/**
	 * Method to check nullity on Sobject
	 * @param  sObj [description]
	 * @return void [description]
	 */
	public static Boolean isObjectBlank(SObject sObj){
		if(sObj == null) return true;

		return String.isBlank(sObj.Id);
	}

	/**
	 * Method to check nullity on Sobject List
	 * @param  sObject [description]
	 * @return void    [description]
	 */
	public static Boolean isObjectBlank(List<SObject> sObjectList){
		if(sObjectList == null || sObjectList.isEmpty()){
			return true;
		}

		return false;
	}

	/**
	 * Method to check nullity on object
	 * @param  obj    [description]
	 * @return void   [description]
	 */
	public static Boolean isObjectBlank(Object obj){
		return obj == null;
	}

	/**
	 * Method to check nullity on object List
	 * @param  object [description]
	 * @return void   [description]
	 */
	public static Boolean isObjectBlank(List<Object> objectList){
		return (objectList == null || objectList.isEmpty());
	}

	/**
	 * Method to generate random string, also for test methods
	 * @param  length [description]
	 * @return        [description]
	 */
	public static String generateString(Integer length){
		final String chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789abcdefghijklmnopqrstuvwxyz';
	    String randStr = '';

	    while (randStr.length() < length) {
	       Integer idx = Math.mod(Math.abs(Crypto.getRandomInteger()), chars.length());
	       randStr += chars.substring(idx, idx + 1);
	    }

	    return randStr; 
	}

	/**
	 * Get Object with all fields by ID
	 * @param  objectId [description]
	 * @return          [description]
	 */
	public static List<SObject> getObjectById(Id objectId){
		//Get Object description by ID value
		DescribeSObjectResult describeResult = objectId.getSObjectType().getDescribe();

		//Get fields name by Describe Result object
		List<String> fieldNames = new List<String>(describeResult.fields.getMap().keySet());

		//Build query
		String query =
		  ' SELECT ' +
		      String.join(fieldNames, ',') +
		  ' FROM ' +
		      describeResult.getName() +
		  ' WHERE Id = :objectId';

		// return generic list of sobjects or typecast to expected type
		List<SObject> records = Database.query(query);

		return records;
	}

	/**
	 * Get Object with all fields by ID
	 * @param  objectId [description]
	 * @return          [description]
	 */
	public static List<SObject> getObjectByIdForUpdate(Id objectId){
		//Get Object description by ID value
		DescribeSObjectResult describeResult = objectId.getSObjectType().getDescribe();

		//Get fields name by Describe Result object
		List<String> fieldNames = new List<String>(describeResult.fields.getMap().keySet());

		//Build query
		String query =
		  ' SELECT ' +
		      String.join(fieldNames, ',') +
		  ' FROM ' +
		      describeResult.getName() +
		  ' WHERE Id = :objectId FOR UPDATE';

		// return generic list of sobjects or typecast to expected type
		List<SObject> records = Database.query(query);

		return records;
	}

	public static List<SObject> getObjectListById(String objectApiName, Set<String> idSet){
		//Get Object by API Name
		SObjectType sobjType = Schema.getGlobalDescribe().get(objectApiName);

		//Get Object description by SObjectType
		DescribeSObjectResult describeResult = sobjType.getDescribe();

		//Get fieldsName
		List<String> fieldNames = new List<String>(describeResult.fields.getMap().keySet());

		//Build query
		String query =
		  ' SELECT ' +
		      String.join(fieldNames, ',') +
		  ' FROM ' +
		      describeResult.getName() +
		  ' WHERE Id IN :idSet ';

		// return generic list of sobjects or typecast to expected type
		List<SObject> records = Database.query(query);

		return records;
	}

	public static List<SObject> getObjectListById(String objectApiName, Set<String> idSet, Set<String> optionalFields){
		//Get Object by API Name
		SObjectType sobjType = Schema.getGlobalDescribe().get(objectApiName);

		//Get Object description by SObjectType
		DescribeSObjectResult describeResult = sobjType.getDescribe();

		String optFields = String.join(new List<String>(optionalFields), ',');

		//Get fieldsName
		List<String> fieldNames = new List<String>(describeResult.fields.getMap().keySet());

		//Build query
		String query =
		  ' SELECT ' +
		      String.join(fieldNames, ',') + ', ' + optFields + ' ' +
		  ' FROM ' +
		      describeResult.getName() +
		  ' WHERE Id IN :idSet ';

		// return generic list of sobjects or typecast to expected type
		List<SObject> records = Database.query(query);

		return records;
	}

	/**
	 * Method to get Object recors by API Name, field name and field value
	 * @param  objectApiName [description]
	 * @param  fieldName     [description]
	 * @param  fieldValue    [description]
	 * @return               [description]
	 */
	public static List<SObject> getObjectByNameAndField(String objectApiName, String fieldName, String fieldValue, Map<String, String> andStatementMap){
		//Get Object by API Name
		SObjectType sobjType = Schema.getGlobalDescribe().get(objectApiName);

		//Get Object description by SObjectType
		DescribeSObjectResult describeResult = sobjType.getDescribe();

		//Get fieldsName
		List<String> fieldNames = new List<String>(describeResult.fields.getMap().keySet());

		//Build query
		String query =
		  ' SELECT ' +
		      String.join(fieldNames, ',') +
		  ' FROM ' +
		      describeResult.getName();

		if(String.isNotBlank(fieldName) && String.isNotBlank(fieldValue)){
			query = query + ' WHERE ' + fieldName + ' = :fieldValue';
		}

		for(String field: andStatementMap.keySet()){
			if(String.isNotBlank(andStatementMap.get(field))){
				query = query + ' AND ' + field + ' = \'' + andStatementMap.get(field) + '\'';
			}
		}

		System.debug('UtilsSObject.getObjectByNameAndField(): query is '+ query);

		// return generic list of sobjects or typecast to expected type
		List<SObject> records = Database.query(query);

		return records;
	}

}