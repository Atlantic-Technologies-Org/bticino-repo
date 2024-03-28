/************************************************************************
createdDate: 13/11/2018
author: FTp
description: classe controller del component BS_RicercaProdottiComponent
Classe di Test: TEST_BS_RicercaProdotti
************************************************************************/

public class BS_RicercaProdotti{

    @AuraEnabled
    public static List<Product2> getProdotti(String searchFilter, List<Product2> notInListProducts, String searchByLetter, Boolean isMetel) {

        system.debug('*****getProdotti - searchFilter: ' + searchFilter + ' notInListProducts: ' + notInListProducts );
        List<Product2> productList = new List<Product2>();
        String limitQuery = ' LIMIT 800';

        try {
            String queryString = 'SELECT Id, Name, Z_Sottogruppo__c, Z_Sottogruppo__r.ProductCode, ProductCode, Z_Costo_produzione__c, Z_Sconto_listino_GG__c, Z_ScostamentoMax__c, Z_Quantit_confezione__c';

            if(isMetel){
                queryString += ', (SELECT Id FROM PricebookEntries WHERE Z_Flag_Metel__c = true AND IsActive = true)';
            }

            queryString+=' FROM Product2 WHERE IsActive = true AND RecordTypeId In (SELECT Id FROM RecordType WHERE DeveloperName = \'PH05_ARTICOLO\') AND Family IN (\'1\',\'3\',\'7\',\'11\',\'20\')';

            if(String.isNotBlank(searchFilter)){
                queryString+= ' AND (Name LIKE \'%'+searchFilter+'%\' OR ProductCode LIKE \'%'+searchFilter+'%\')';
            } else if(String.isNotBlank(searchByLetter)){
                queryString+= ' AND Name LIKE \''+searchByLetter+'%\'';
                //limitQuery='';
            }


            if(notInListProducts.size()>0){
                Set<Id> listNotInQuery = new Set<Id>();
                for(Product2 prod : notInListProducts){
                    listNotInQuery.add(prod.Id);
                }
                queryString+= ' AND Id NOT IN :listNotInQuery';
            }

            queryString+= ' ORDER BY Name';
            queryString+= limitQuery;

            system.debug('*****getProdotti - queryString ' + queryString);

            List<Product2> returnList = Database.query(queryString);

            if(isMetel){
                for (Product2 prod:returnList){
                    if(prod.PricebookEntries.size()>0)
                        productList.add(prod);
                }
            } else {
                productList =  returnList;
            }



        } catch (Exception e) {
            throw new AuraHandledException('Something went wrong: '  + e.getMessage());
        }

        system.debug('*****getProdotti - productList ' + productList);
        return productList;
    }
}