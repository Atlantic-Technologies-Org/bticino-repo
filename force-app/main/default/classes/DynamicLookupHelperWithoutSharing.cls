public without sharing class DynamicLookupHelperWithoutSharing {
    public static list<sObject> fetchLookupData(String searchKey , String sObjectApiName) {    
        List < sObject > returnList = new List < sObject > ();
        String sWildCardText = '%' + searchKey + '%';
        String sQuery = 'Select Id,Name From ' + sObjectApiName + ' Where Name Like : sWildCardText order by createdDate DESC LIMIT 5';
        for (sObject obj: database.query(sQuery)) {
            returnList.add(obj);
        }
        return returnList;
    }

    // Method to fetch lookup default value 
    @AuraEnabled
    public static sObject fetchDefaultRecord(string recordId , string sObjectApiName) {
        string sRecId = recordId;    
        string sQuery = 'Select Id,Name From ' + sObjectApiName + ' Where Id = : sRecId LIMIT 1';
        for (sObject obj: database.query(sQuery)) {
            return obj;
        }
        return null;
    }

    @AuraEnabled(cacheable=true)
    public static list<sObject> fetchLookupDataAdditionalFilters(String searchKey , String sObjectApiName, String additionalFilters) {    
        List<sObject> returnList = new List<sObject>();
        String userSearchKey = '%' + searchKey + '%';
        String sQuery = 'SELECT Id, ';
        String displayField = '';
        
        switch on (sObjectApiName) {
            when 'Task' {
                displayField += 'Subject';
            }
            when 'Event' {
                displayField += 'Subject';
            }
            when 'ServiceAppointment' {
                displayField += 'AppointmentNumber ';
            }
            when else {
                displayField += 'Name';
            }
        }
        sQuery += displayField + ' FROM ' + sObjectApiName + ' WHERE ' + displayField + ' LIKE : userSearchKey AND ' +
        additionalFilters + ' ORDER BY CreatedDate DESC LIMIT 5';
        for (sObject obj: database.query(sQuery)) {
            returnList.add(obj);
        }
        return returnList;
    }
}