public with sharing class DynamicLookupHelperWithSharing {
    
    @AuraEnabled(cacheable=true)
    public static list<sObject> fetchLookupData(String searchKey , String sObjectApiName, String displayFields) {    
        List<sObject> returnList = new List<sObject>();
        String userSearchKey = '%' + searchKey + '%';
        String sQuery = 'SELECT Id ' + displayFields + ' FROM ' + sObjectApiName + ' WHERE Name LIKE: userSearchKey ORDER BY CreatedDate DESC LIMIT 5';
        for (sObject obj: database.query(sQuery)) {
            returnList.add(obj);
        }
        return returnList;
    }

    // Method to fetch lookup default value 
    @AuraEnabled
    public static sObject fetchDefaultRecord(String recordId , String sObjectApiName, String displayFields) {
        String sRecId = recordId;    
        String sQuery = 'SELECT Id, ' + displayFields + ' FROM ' + sObjectApiName + ' WHERE Id = : sRecId LIMIT 1';
        for (sObject obj: database.query(sQuery)) {
            return obj;
        }
        return null;
    }

    @AuraEnabled(cacheable=true)
    public static list<sObject> fetchLookupDataAdditionalFilters(String searchKey , String sObjectApiName, String displayFields, String additionalFilters) {    
        List<sObject> returnList = new List<sObject>();
        String userSearchKey = '%' + searchKey + '%';
        String sQuery = 'SELECT Id, ';
        String displayField = DynamicLookupController.getIdentifierField(sObjectApiName);
        
        sQuery += displayFields + ' FROM ' + sObjectApiName + ' WHERE ' + displayField + ' LIKE : userSearchKey AND ' +
        additionalFilters + ' ORDER BY CreatedDate DESC LIMIT 5';
        System.debug('sQuery is : ' + sQuery);
        for (sObject obj: database.query(sQuery)) {
            returnList.add(obj);
        }
        return returnList;
    }
}