public without sharing class InputLookupAuraController {

    @AuraEnabled
    public static Z_Progetto__c fetchStartProgetto(String idProgetto) {

        Z_Progetto__c progetto = [select id, Name,Z_ACD_KAP__c from Z_Progetto__c where Id = :idProgetto];

        return progetto;
    }

    @AuraEnabled
    public static Account fetchStartAccount(String idAccount) {

        Account account = [select id, Name, BillingCity, BillingStreet, Z_IDCliente__c, Owner.Firstname, Owner.Lastname from Account where Id = :idAccount];

        return account;
    }

    @AuraEnabled
    public static Campaign fetchStartCampaign(String idCampagna) {

        Campaign campagna = [select id, Name from Campaign where Id = :idCampagna];

        return campagna;
    }

    @AuraEnabled
    public static Product2 fetchStartProduct(String idProdotto) {

        Product2 prodotto = [select id, Name, ProductCode, RecordType.Name from Product2 where Id = :idProdotto ORDER BY ProductCode ASC];

        return prodotto;
    }

    @AuraEnabled
    public static User fetchStartUser(String idUser) {

        User u = [select id, FirstName, LastName from User where Id = :idUser];

        return u;
    }

    @AuraEnabled
    public static List<Account> fetchAccount(String searchKeyWord, Map<String, Object> mapAccountFilters) {
        /*String searchKey = searchKeyWord + '%';
        List<Account> returnList = new List<Account>();
        List<Account> lstOfAccount = [select id, Name, BillingCity, BillingStreet, Z_IDCliente__c, Owner.Firstname, Owner.Lastname from account where Name LIKE: searchKey  Order By  Name, BillingCity asc LIMIT 500];
        for (Account acc:lstOfAccount){
            returnList.add(acc);
        }
        return returnList;*/


        System.debug('fetchAccount mapAccountFilters ' + JSON.serialize(mapAccountFilters));

        List<String> splitHashtag = new List<String>();
        String hashtagName = '';
        String hashtagCity = '';
        if(searchKeyWord.contains(',') && searchKeyWord.length()>2){
            splitHashtag =  searchKeyWord.split(',');
            system.debug('splitHashtag ' + splitHashtag);
            hashtagName = splitHashtag[0];
            if(splitHashtag.size()>0){
                hashtagCity = splitHashtag[1];
            }
            system.debug('fetchAccount splitHashtag ' + hashtagName + ' , ' + hashtagCity);
        }

        String queryString = 'select id, Name, BillingCity, BillingStreet, Z_IDCliente__c, Owner.Firstname, Owner.Lastname from Account where ';

        if(String.IsNotBlank(hashtagCity)){
            hashtagName = '%' + hashtagName + '%';
            hashtagCity = '%' + hashtagCity + '%';
            queryString += 'Name LIKE: hashtagName AND BillingCity LIKE: hashtagCity';
        } else {
            String searchKey = '%'+searchKeyWord + '%';
            queryString += 'Name LIKE: searchKey';
        }


        if(mapAccountFilters!=null){
            for(String campo : mapAccountFilters.keySet()){
                Boolean isBoolean = mapAccountFilters.get(campo) instanceof Boolean;
                if(isBoolean){
                    queryString += ' AND '+campo+' = ' +mapAccountFilters.get(campo);
                } else {

                    queryString += ' AND '+campo+' = \'' +mapAccountFilters.get(campo)+'\'';
                }


            }
        }

        queryString+=' Order By  Name, BillingCity asc  LIMIT 50';

        system.debug('queryString ' + queryString);
        List<Account> returnList = Database.query(queryString);

        return returnList;

    }

    @AuraEnabled
    public static List<Account> fetchAccountMacrocategoria(String searchKeyWord, String accountMacrocatFilters) {
        List<String> splitHashtag = new List<String>();
        String hashtagName = '';
        String hashtagCity = '';
        if(searchKeyWord.contains(',') && searchKeyWord.length()>2){
            splitHashtag =  searchKeyWord.split(',');
            system.debug('splitHashtag ' + splitHashtag);
            hashtagName = splitHashtag[0];
            if(splitHashtag.size()>0){
                hashtagCity = splitHashtag[1];
            }
            system.debug('fetchAccountMacrocategoria splitHashtag ' + hashtagName + ' , ' + hashtagCity);
        }


        String queryString = 'SELECT Id, Name, BillingCity, BillingStreet, Z_IDCliente__c, Owner.Firstname, Owner.Lastname FROM Account WHERE ';
        if(String.IsNotBlank(hashtagCity)){
            hashtagName = '%' + hashtagName + '%';
            hashtagCity = '%' + hashtagCity + '%';

            queryString+='Name LIKE: hashtagName AND BillingCity LIKE: hashtagCity AND Z_MacroCat__c=:accountMacrocatFilters ';


        } else {
            String searchKey = '%'+searchKeyWord + '%';
            queryString+='Name LIKE: searchKey AND Z_MacroCat__c=:accountMacrocatFilters ';

        }

        if(accountMacrocatFilters=='GG'){
            queryString+='AND Z_Stato_Fatt__c = false ';
        }

        queryString+='Order By  Name, BillingCity asc  LIMIT 50';

        List<Account> returnList = Database.query(queryString);
        return returnList;
    }

    @AuraEnabled
    public static List<Campaign> fetchCampaign(String searchKeyWord) {
        List<Campaign> returnList = new List<Campaign>();
        try{
            returnList = WithSharing_Utilities.fetchCampaign(searchKeyWord);
        } catch (Exception e ) {
            throw new aurahandledException(e.getmessage());
        }
        return returnList;
    }

    @AuraEnabled
    public static List<Campaign> fetchCampaignTrattative(String searchKeyWord, String idAccount) {
        List<Campaign> returnList = new List<Campaign>();
        try{
            List<Account> accGG = [SELECT Id,BillingState,Z_MacroArea__c,Z_Macrocategoria__c FROM Account WHERE Id =:idAccount];
            String searchKey = '%' + searchKeyWord + '%';
            List<Campaign> lstOfCampaign= [select id, Name
            from Campaign
            where Name LIKE: searchKey AND
            Type = 'Promozione' AND
            IsActive=true and
            Status='Aperta' and
            (
                    Template_Promo_TO__c = null OR
                    Template_Promo_TO__r.Fase__c = '07'

            ) AND
            (
                    Z_TargetTipo__c = 'Tutti' OR ( Z_TargetTipo__c  = 'Criteri'

                    AND Z_TargetMacrocategoria__c INCLUDES (:accGG[0].Z_Macrocategoria__c)
                    AND Z_TargetArea__c INCLUDES (:accGG[0].Z_MacroArea__c)
                    AND Z_TargetProvincia__c INCLUDES (:accGG[0].BillingState)))


            LIMIT 500];
            for (Campaign camp:lstOfCampaign){
                returnList.add(camp);
            }
        } catch (Exception e ) {
            throw new aurahandledException(e.getmessage());
        }
        return returnList;
    }

    @AuraEnabled
    public static List<Z_Progetto__c> fetchProgetto(String searchKeyWord) {
        String searchKey = searchKeyWord + '%';
        List<Z_Progetto__c> returnList = new List<Z_Progetto__c>();
        List<Z_Progetto__c> lstOfProg = [select id, Name from Z_Progetto__c where Name LIKE: searchKey LIMIT 500];
        for (Z_Progetto__c prog:lstOfProg){
            returnList.add(prog);
        }
        return returnList;
    }

    @AuraEnabled
    public static List<Product2> fetchProductFiltered(List<String> productFilters, String searchKeyWord ) {
        system.debug('fetchProductFiltered searchKeyWord ' + searchKeyWord + ' productFilters ' + productFilters);
        String searchKey = '%' + searchKeyWord + '%';
        List<Product2> returnList = new List<Product2>();
        String queryString = 'select  Id, Name, ProductCode, Z_Squadra__c, Z_Squadra__r.ProductCode, Z_Macrofamiglia__c, Z_Macrofamiglia__r.ProductCode, RecordType.Name,  (SELECT Id FROM PricebookEntries WHERE PriceBook2.Name = \'Standard Price Book\' ) from Product2 where isActive = true AND (Name LIKE: searchKey OR ProductCode LIKE: searchKey)';
        if(productFilters.size()>0){
            for(String filter : productFilters){
                if(filter.contains('\'')){
                    filter = filter.replace('\'','').replace('\\','');
                    String[] splitSearch = null ;
                    if(filter.contains('!=')){
                        splitSearch = filter.split('!=');
                        filter= splitSearch[0]+'!=\''+splitSearch[0]+'\'';
                    } else  if(filter.contains('=')){
                        splitSearch = filter.split('=');
                        filter= splitSearch[0]+'=\''+splitSearch[0]+'\'';
                    }


                }
                queryString+= ' AND ' +filter;
            }

        }
        queryString+= ' ORDER BY ProductCode ASC LIMIT 50';
        System.debug('myquery ' + queryString);
        //List<Product2> lstOfProd = [select  Id, Name, ProductCode, (SELECT Id FROM PricebookEntries WHERE PriceBook2.Name = 'Standard Price Book' ) from Product2 where isActive = true AND (Name LIKE: searchKey OR ProductCode LIKE: searchKey) LIMIT 500];
        List<Product2> lstOfProd = Database.query(queryString);

        for (Product2 prod:lstOfProd){
            if(prod.PricebookEntries.size()>0)
                returnList.add(prod);
        }
        return returnList;
    }

    @AuraEnabled
    public static List<Product2> fetchProduct(String searchKeyWord) {
        system.debug('fetchProduct only key searchKeyWord ' + searchKeyWord);
        String searchKey = '%' + searchKeyWord + '%';
        List<Product2> returnList = new List<Product2>();
        List<Product2> lstOfProd = [select  Id, Name, ProductCode, RecordType.Name, Z_Squadra__c, Z_Squadra__r.ProductCode, Z_Macrofamiglia__c, Z_Macrofamiglia__r.ProductCode, (SELECT Id FROM PricebookEntries WHERE PriceBook2.Name = 'Standard Price Book' ) from Product2 where isActive = true AND (Name LIKE: searchKey OR ProductCode LIKE: searchKey) ORDER BY ProductCode ASC LIMIT 500];
        for (Product2 prod:lstOfProd){
            if(prod.PricebookEntries.size()>0)
                returnList.add(prod);
        }
        return returnList;
    }

    @AuraEnabled
    public static List<Product2> fetchProductFromOfferta(String searchKeyWord, Z_Offerta__c offerta) {
        String searchKey = '%' + searchKeyWord + '%';
        List<Z_RigaOfferta__c> listRigaPrev = [SELECT Z_Prodotto__c FROM Z_RigaOfferta__c WHERE Z_Offerta__c =: offerta.Id];
        Set<Id> setProdId = new Set<Id>();
        for(Z_RigaOfferta__c myRiga : listRigaPrev){
            if(string.isNotBlank(myRiga.Z_Prodotto__c))
                setProdId.add(myRiga.Z_Prodotto__c);
        }
        List<Product2> returnList = new List<Product2>();
        List<Product2> lstOfProd = [SELECT  Id, Name, ProductCode, RecordType.Name, (select Id from PricebookEntries where PriceBook2.Name = 'Standard Price Book' ) FROM Product2 WHERE isActive = true AND (Name LIKE: searchKey OR ProductCode LIKE: searchKey) AND Id IN: setProdId ORDER BY ProductCode ASC LIMIT 500];
        for (Product2 prod:lstOfProd){
            if(prod.PricebookEntries.size()>0)
                returnList.add(prod);
        }
        return returnList;
    }

    @AuraEnabled
    public static List<User> fetchUser(String searchKeyWord, Boolean allRecords) {
        Id currUserId = UserInfo.getUserId();
        String searchKey = searchKeyWord + '%';
        String searchKeyCoo = '%';
        List<User> returnList = new List<User>();
        List<User> lstOfUser = new List<User>();
        if(allRecords){
            lstOfUser = [select id, Firstname, Lastname from User where (Firstname LIKE: searchKey OR Lastname LIKE: searchKey) AND Z_Dimissionario__c = false AND IsActive = true ORDER BY Lastname LIMIT 500];
        } else {
            lstOfUser = [select id, Firstname, Lastname from User where (Firstname LIKE: searchKey OR Lastname LIKE: searchKey) AND Z_Dimissionario__c = false AND (UserRole.Name LIKE 'COO%' OR UserRole.Name LIKE 'FTC%' OR UserRole.Name LIKE 'KAM%' OR UserRole.Name LIKE 'KAU%' OR Id = :currUserId)  LIMIT 50];
        }

        for (User acc:lstOfUser){
            returnList.add(acc);
        }
        return returnList;
    }

    @AuraEnabled
    public static List<String> getCCFaseRuolo(){
        List<String> options = new List<String>();
        Schema.DescribeFieldResult fieldResult = Z_Clienti_Coinvolti__c.Fase_Ruolo__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry f: ple) {
            options.add(f.getLabel());
        }

        return options;
    }

    @AuraEnabled
    public static List<String> getCCRuoloCliente(){
        List<String> options = new List<String>();
        Schema.DescribeFieldResult fieldResult = Z_Clienti_Coinvolti__c.Z_Ruolo_Cliente__c.getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry f: ple) {
            options.add(f.getLabel());
        }

        return options;
    }

    @AuraEnabled
    public static String saveCC(Z_Clienti_Coinvolti__c cc){

        String returnValue= '';
        try{
            insert cc;
        } catch (Exception e ) {
            throw new aurahandledException(e.getmessage());

        }
        returnValue = cc.id;
        //}
        return returnValue;
    }

}