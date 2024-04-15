public with sharing class DynamicLookupController {
   
    @AuraEnabled(cacheable=true)
    public static list<sObject> fetchLookupData(String searchKey , String sObjectApiName, String displayFields, Boolean useSharing, String additionalFilters) {    
        System.debug('useSharing are : ' + useSharing);
        if ( useSharing) {
            System.debug('additionalFilters are : ' + additionalFilters);
            if (String.isNotBlank(additionalFilters) ) {
                return DynamicLookupHelperWithSharing.fetchLookupDataAdditionalFilters(searchKey, sObjectApiName, displayFields, additionalFilters);
            } else {
                return DynamicLookupHelperWithSharing.fetchLookupData(searchKey, sObjectApiName, displayFields);
            }
        } else {
            if (String.isNotBlank(additionalFilters) ) {
                return DynamicLookupHelperWithoutSharing.fetchLookupDataAdditionalFilters(searchKey, sObjectApiName, additionalFilters);
            } else {
                return DynamicLookupHelperWithoutSharing.fetchLookupData(searchKey, sObjectApiName);
            }

        }
    }
    
    // Method to fetch lookup default value 
    @AuraEnabled
    public static sObject fetchDefaultRecord(string recordId , string sObjectApiName, String displayFields, Boolean useSharing) {
        if ( useSharing) {
            return DynamicLookupHelperWithSharing.fetchDefaultRecord(recordId, sObjectApiName, displayFields);
        } else {
            return DynamicLookupHelperWithoutSharing.fetchDefaultRecord(recordId, sObjectApiName);
        }
    }

    public static String getIdentifierField(String sObjectApiName) {
        String identifier = '';
        switch on (sObjectApiName) {
            when 'Task' {
                identifier += 'Subject';
            }
            when 'Event' {
                identifier += 'Subject';
            }
            when 'ServiceAppointment' {
                identifier += 'AppointmentNumber ';
            }
            when else {
                identifier += 'Name';
            }
        }
        return identifier;
    }
}