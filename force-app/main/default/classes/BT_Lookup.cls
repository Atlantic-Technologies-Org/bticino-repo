public class BT_Lookup {
	@AuraEnabled
    public static List<Account> getAccount(String searchValue){
        System.debug('---search string '+searchValue);
        if(String.isBlank(searchValue)) return [select Id,Name from Account where
                                                 Z_Stato_Cliente__c !='Non Attivo' AND
                                                ((Z_Stato_Fatt__c=FALSE  AND
                                                Z_Macrocategoria__c ='GG') OR Z_Macrocategoria__c ='RIV')
                                                LIMIT 20];

        searchValue=searchValue+'*';
        List<List<Account>> searchList = [FIND :searchValue IN ALL FIELDS RETURNING Account (Id, Name where 
                                                                                             Z_Stato_Cliente__c !='Non Attivo'
                                                                                            AND ((Z_Stato_Fatt__c=FALSE  AND
											                                                Z_Macrocategoria__c ='GG') OR Z_Macrocategoria__c ='RIV')
                                                                                             LIMIT 20)  LIMIT 20 ];
        return searchList[0];
    }
}