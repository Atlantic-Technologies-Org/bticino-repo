public class CustomLeadConverterController {
    
    
    @AuraEnabled
    public static List<List<SObject>> performSOSLQuery(String searchQuery) {
        // Perform SOSL query
        return [FIND :searchQuery RETURNING Account, Contact];
    }
}