public with sharing class CLC_Controller {
    @AuraEnabled
    public static CLC_Wrappers.MainUiWrapper checkRecord(String recordId) {
        CLC_Wrappers.MainUiWrapper toReturn = new CLC_Wrappers.MainUiWrapper();

        Lead currentLead = 
            [   SELECT    Id, Company, Street, 
                          PostalCode, City, 
                          State, Z_Partita_IVA__c,
                          Duplicati_BO__c
                FROM Lead 
                WHERE Id =: recordId
            ];
        if(currentLead != null ) {
            if(currentLead.Duplicati_BO__c) {
                toReturn.isError = true;
                toReturn.errorMessage = 'Campo BO impostato a true ...';
                return toReturn;
 
            }
            toReturn.currentLead = currentLead;
            // Map<Integer, String> keys = generateKeys(currentLead);
            toReturn.accounts = [  SELECT Id, Name, BillingCity,
                                        BillingCountry, BillingGeocodeAccuracy, 
                                        BillingPostalCode, BillingState, BillingStreet,
                                        (SELECT Id, Name, FirstName, LastName, Email, Phone, MobilePhone FROM Contacts)
                                    FROM Account 
                                    WHERE Z_Partita_IVA__c =: currentLead.Z_Partita_IVA__c
                                    OR  ( Name =: currentLead.Company                    AND 
                                           BillingStreet =: currentLead.Street            AND
                                           BillingPostalCode =: currentLead.PostalCode    AND
                                           BillingCity =: currentLead.City                AND
                                           BillingState =: currentLead.State                      
                                        )
                                    
                                    
                                    ORDER BY CreatedDate DESC
                                    LIMIT 100
            ];
            // (Z_Stato_Fatt__c = false OR JK_Certificato__c = true) AND 

            if(toReturn.accounts.isEmpty()) {
                toReturn.isError = true;
                toReturn.errorMessage = System.Label.Error_NoMatchesAccount;
                return toReturn;
            }

            for(Integer i = 0; i<toReturn.accounts.size(); i++ ) {
                Account account = toReturn.accounts[i];
                if(i==0) {toReturn.filterAccountWhere = ' Id IN ('; }
                toReturn.filterAccountWhere += '\'' + account.Id + '\'';
                if(i!=toReturn.accounts.size() -1 ) {toReturn.filterAccountWhere += ', ';}

                CLC_Wrappers.AccountSchemaWrapper asw = new CLC_Wrappers.AccountSchemaWrapper();
                asw.account = account;
                asw.contacts = account.Contacts;
                toReturn.accountWrapper.add(asw);
            }
            
            toReturn.filterAccountWhere.removeEnd(', ');
            toReturn.filterAccountWhere += ')';
        }
        return toReturn;
    }

    @AuraEnabled
    public static void forwardToBO(Lead currentLead, String accountId) {
        if(currentLead != null) {
            currentLead.Duplicati_BO__c = true;
            update currentLead;
            
            createBOCase(accountId);
        }
    }

    private static void createBOCase(String accountId) {
        Case ticket = new Case();
        ticket.Status = Cost.Caso_Status_Chiuso;
        ticket.Origin = Cost.Caso_Origin_ServAut;
        ticket.Z_Caso_Oggetto__c = Cost.Deduplica;
        ticket.Z_Caso_Servizio__c = Cost.Caso_Servizio_AnagCli;
        ticket.AccountId = accountId;
        insert ticket;
    }

    @AuraEnabled
    public static void convertLead(Lead currentLead, Account currentAccount, Contact currentContact) {
        
        
    }
}