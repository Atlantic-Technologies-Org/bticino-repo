global with sharing class SF1NearbyAccounts {

    public Account ac                                       {get; set;}
    public List<Schema.FieldSetMember> mktgFields           {get; set;}
    public List<SelectOption> macrocatSelectOption           {get; set;}
    public List<String> selectedMacrocat                     {get; set;}
    public List<SelectOption> mercatoSelectOption           {get; set;}
    public List<String> selectedMercato                     {get; set;}
    static Map<String,List<Schema.FieldSetMember>> fieldSetMap;

    //MVitamia i'm using cutom metadataType
    // public List<Google_Place_Category__c> googlePlaces      {get; set;}
    public List<Google_Place__mdt> googlePlaces      {get; set;}
    public static String eventFields = 'Id, AccountId, Description, Subject, StartDateTime, EndDateTime, Type, WhatId, WhoId';
    public class applicationException extends Exception {}

    public String apiKey {get;set;}

    public String idRecord {get;set;}

    global SF1NearbyAccounts(){

        System.debug('SF1NearbyAccounts - SF1NearbyAccounts - Start ');
        String soql =
            'SELECT Id, DeveloperName, Google_String_Code__c, Visible__c, Label ' +
            'FROM Google_Place__mdt ' +
            'ORDER BY DeveloperName';

        System.debug('SF1NearbyAccounts - SF1NearbyAccounts - googlePlaces ' + soql);
        googlePlaces = database.Query(soql);

        List<ApiKey__mdt> apikeyCMT = [SELECT ProdKey__c, SandboxKey__c FROM ApiKey__mdt WHERE DeveloperName = 'NearBy_GoogleMaps' LIMIT 1];
        if(Util.isSandbox())
          apiKey = apikeyCMT[0].SandboxKey__c;
        else
          apiKey = apikeyCMT[0].ProdKey__c;

         macrocatSelectOption = getMacrocategorie();
         mercatoSelectOption = getMercato();

        //idRecord = ApexPages.currentPage().getParameters().get('id');


     }


     public List<SelectOption> getMacrocategorie(){

         List<SelectOption> options = new List<SelectOption>();
          Schema.DescribeFieldResult fieldResult = Account.Z_MacroCat__c.getDescribe();
          List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
           options.add(new SelectOption('--', '--'));
          for( Schema.PicklistEntry f : ple) {
                  options.add(new SelectOption(f.getValue(),f.getLabel()));
          }
          return options;
      }

      public List<SelectOption> getMercato(){

          List<SelectOption> options = new List<SelectOption>();
           Schema.DescribeFieldResult fieldResult = Z_Progetto__c.Z_Mercato__c.getDescribe();
           List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
            options.add(new SelectOption('--', '--'));
           for( Schema.PicklistEntry f : ple) {
                   options.add(new SelectOption(f.getValue(),f.getLabel()));

           }
           return options;
       }

    @RemoteAction
    global static Map<String,Decimal> getInitProject(String recordId) {

        system.debug('recordId ' + recordId);
        //String idRecord = ApexPages.currentPage().getParameters().get('id');
        List<Decimal> projectCoord = new List<Decimal>();
        Map<String,Decimal> projectCoordMap = new Map<String,Decimal>();
        if(String.isNotBlank(recordId)){
            List<Z_Progetto__c> progettoInit = [SELECT Z_Latitudine__c, Z_Longitudine__c FROM Z_Progetto__c WHERE Id = :recordId];
            projectCoordMap.put('lat',progettoInit[0].Z_Latitudine__c);
            projectCoordMap.put('long',progettoInit[0].Z_Longitudine__c);
        }

        return projectCoordMap;
    }

    /**
    * Returns the Account having the specified Id
    * @param accountId the Salesforce Id of the account to get.
    * @returns the correspnding Account if found, null otherwise
    */
    @RemoteAction
    global static Account getAccount(String accountId) {
        System.debug('SF1NearbyAccounts - getAccount - accountId ' + accountId);
        String soql =
            'SELECT Id, Name, BillingLatitude, BillingLongitude, Phone, BillingCountry, ShippingCity, BillingState, BillingStreet, BillingPostalCode, ShippingCountry, ShippingLatitude, ShippingLongitude, ShippingPostalCode, ShippingState, ShippingStreet ' +
            'FROM Account ' +
            'WHERE Id = \'' + accountId + '\' ' +
            'LIMIT 100';

        List<Account> resultSet = database.Query(soql);

        if (resultSet.size() == 1) {
            return resultSet.get(0);
        } else {
            return null;
        }
    }


    /**
    * Returns the list of accounts located within the specified area.
    * @param lat latitude of the origin point of the research
    * @param lon longitude of the origin point of the research
    * @param radius max distance of the account from the specified origin point
    * @param lobs Lines of Business in which consider accounts
    */
    @RemoteAction
    global static List<GoogleMapObject> getNearbyEntities(String lat, String lon, String radius, List<String> stringObjects,   List<String> filterList) {
        System.debug('SF1NearbyAccounts - getNearbyAccounts' );
        //List<Double> coord = Utils.getLimitCoordinate(Double.valueOf(radius),Double.valueOf(lat),Double.valueOf(lon));

        String meetingToPlanQuery = '';
        List<Sobject> res = new List<Sobject>();

        Boolean isAccountObject = false;
        Boolean isOptyObject = false;
        Boolean isLavoroObject = false;

        if(stringObjects.size()>0){
          for(String strObject: stringObjects){
            if(strObject.equalsIgnoreCase('Account'))
              isAccountObject = true;
            if(strObject.equalsIgnoreCase('Opportunity'))
              isOptyObject = true;
            if(strObject.equalsIgnoreCase('Lavoro'))
              isLavoroObject = true;
          }
        }

        /*String soqlLead =
            'SELECT Id, Name, Latitude, Longitude, Email, Phone, City, Country, PostalCode, State, Street, Website ' +
            'FROM Lead ' +
            'WHERE DISTANCE(Address, GEOLOCATION(' + lat +', ' + lon +'), \'km\') < ' + radius + ' '+
            'LIMIT 5000';*/

        String soqlAccount =
            'SELECT Id, Name, BillingLatitude, BillingLongitude, Phone, BillingState, BillingCity, BillingCountry, BillingStreet, BillingPostalCode, ShippingCity, ShippingCountry, ShippingLatitude, ShippingLongitude, ShippingPostalCode, ShippingState, ShippingStreet, Website ' +
            'FROM Account ' +
            'WHERE DISTANCE(BillingAddress, GEOLOCATION(' + lat +', ' + lon +'), \'km\') < ' + radius + ' ';

        String soqlLavori =
            'SELECT Id, Name, Z_CoordGeo__c, Z_Latitudine__c, Z_Longitudine__c, Z_citta__c, Z_Indirizzo__c, Z_Nazione__c, Z_Provincia__c '+
            'FROM Z_Progetto__c ' +
            'WHERE DISTANCE(Z_CoordGeo__c, GEOLOCATION(' + lat +', ' + lon +'), \'km\') < ' + radius + ' ';

        String soqlOpportunity =
                'SELECT Id, Name, Z_Latitudine__c, Z_Longitudine__c, Cantiere_CAP__c, Cantiere_citta__c, Cantiere_Nazione__c, Cantiere_provincia__c, Cantiere_via__c '+
                'FROM Opportunity ' +
                'WHERE DISTANCE(Z_CoordGeo__c, GEOLOCATION(' + lat +', ' + lon +'), \'km\') < ' + radius + ' ';


        //filterListSearch [0] text search - [1] userRecords - [2] macrocat account

        if(filterList.size()>0){
          system.debug('debug filterList ' + filterList);
          if(String.isNotBlank(filterList[0])){
            soqlAccount+='AND Name LIKE \'%' + filterList[0] + '%\' ';
            soqlLavori+='AND (Z_Nome_Opportunit_Norm__c LIKE \'%' + filterList[0] + '%\' OR Z_Clienti_Coinvolti_1__c LIKE \'%' + filterList[0] + '%\' OR Z_Clienti_Coinvolti_2__c LIKE \'%' + filterList[0] + '%\')';
            soqlOpportunity+='AND Z_External_Id__c LIKE \'%' + filterList[0] + '%\' ';
          }
          if(filterList[1]=='true'){
            String idUser = UserInfo.getUserId();
            system.debug('debug idUser ' + idUser);
            String filterMyRecords = 'AND OwnerId=\''+idUser+'\' ';
            soqlAccount+=filterMyRecords;
            soqlLavori+=filterMyRecords;
            soqlOpportunity+=filterMyRecords;
          }


          system.debug('filtri ' + filterList[2]);
          if(filterList[2]!=null){
              List<String> filtriMacro = (filterList[2].replace('[','').replace(']','').replace(' ','')).split(',');
              Set<String> filtriSet = new Set<String>();
              for(String st : filtriMacro){
                  if(st!='--')
                    filtriSet.add(st);
              }

              if(filtriSet.size()>0){
                  String filterMacrocat = 'AND Z_MacroCat__c IN: filtriSet ';
                  soqlAccount+=filterMacrocat;
              }
          }

          system.debug('filtri ' + filterList[3]);
          if(filterList[3]!=null){
              List<String> filtriMercato = (filterList[3].replace('[','').replace(']','').replace(' ','')).split(',');
              Set<String> filtriMSet = new Set<String>();
              for(String st : filtriMercato){
                  if(st!='--')
                    filtriMSet.add(st);
              }

              if(filtriMSet.size()>0){
                  String filterMercato = 'AND Z_Mercato__c IN: filtriMSet ';
                  soqlLavori+=filterMercato;
              }
          }

          /*
          if(filterList[3]!='--'){
              String filterMercato = 'AND Z_Mercato__c=\''+filterList[3]+'\' ';
              soqlLavori+=filterMercato;
          }
          */
        }

        soqlAccount+='LIMIT 5000';
        soqlLavori+='LIMIT 5000';
        soqlOpportunity+='LIMIT 5000';

        System.debug('Finish creating soqlAccount ' + soqlAccount);
        System.debug('Finish creating soqlLavori '+ soqlLavori);
        System.debug('Finish creating soqlOpportunity '+ soqlOpportunity);


        List<GoogleMapObject> googleMapObjectList = new List<GoogleMapObject>();

        if(isAccountObject){
          for(Account a: database.Query(soqlAccount)) {
            GoogleMapObject gmo = new GoogleMapObject(a,null,null);
            gmo.TypeOfObject = 'Account';
            googleMapObjectList.add(gmo);
          }
        }

        if(isLavoroObject){
            if(!Test.isRunningTest()){
                for(Z_Progetto__c l: database.Query(soqlLavori)) {
                  GoogleMapObject gmo = new GoogleMapObject(null,l,null);
                  gmo.TypeOfObject = 'Lavoro';
                  googleMapObjectList.add(gmo);
                }
            }
        }

        if(isOptyObject){
            if(!Test.isRunningTest()){
              for(Opportunity o: database.Query(soqlOpportunity)) {
                GoogleMapObject gmo = new GoogleMapObject(null,null,o);
                gmo.TypeOfObject = 'Opportunity';
                googleMapObjectList.add(gmo);
              }
          }
        }




        return googleMapObjectList;
    }
    /*
    @RemoteAction
    global static Object getUsers (String lat, String lon, String radius) {
        datetime someTimeAgo = datetime.now().addHours(-4);
        SF1_Nearby_Accounts__c CS = SF1_Nearby_Accounts__c.getInstance();
        Boolean worldwideSearch = CS.Enable_Worldwide_Sales_Reps_Search__c;
        datetime someTimeAgo = datetime.now().addMinutes(-30);
        User currentUser = [Select Id,Name,Company__c from User where Id=:userinfo.getuserId()];
        User currentUser = [Select Id,Name from User where Id=:userinfo.getuserId()];
        List<Opportunity> oppList = [Select id, Name FROM Opportunity where CreatedDate >=: someTimeAgo];
        String soql =
            'SELECT Id, Name, Latitude__c, Longitude__c, PositionLastDate__c from User WHERE PositionLastDate__c >= :someTimeAgo' + ((!worldwideSearch) ? ' AND Company__c=\'' + currentUser.Company__c + '\'' : '');
            'SELECT Id, Name, Latitude__c, Longitude__c, PositionLastDate__c from User WHERE PositionLastDate__c >= :someTimeAgo' ;
        System.debug('SF1NearbyAccounts - getUsers - query: ' + soql);
        return(database.Query(soql));
    }*/

    /*******VERIFICARE SE USATA*********
    @RemoteAction
    global static List<Lead> getNearbyLeads(String lat, String lon, String distance, String mlob) {
        List<Double> coord = Utils.getLimitCoordinate(Double.valueOf(distance),Double.valueOf(lat),Double.valueOf(lon));

        String queryMLOB='';
        if(mlob!=null&&mlob.trim()!=''){
            queryMLOB = ' and MLOB__c=\''+mlob+'\' ';
        }

        String queryString =
            'SELECT Id, FirstName, LastName, Latitude, Longitude ' +
            'FROM Lead ' +
            'WHERE Latitude <= ' + coord.get(1) +' AND Latitude >=' + coord.get(0) + ' ' +
            'AND Longitude <= ' + coord.get(3) +' AND Longitude >=' + coord.get(2) + ' ' +
            queryMLOB +
            'LIMIT 100';
        List<Lead> leads = database.Query(queryString);
        return leads;
    }
    ************************/
    /*
    * Storing Visit and updating marketing accounts
    */
    /*
    @RemoteAction
    global static Object createAccountEvent(String accountId, String data, String recordType) {
        System.debug('SF1NearbyAccounts.apxc - createAccountEvent - data: ' + data);

        Event event;
        String checkQuery;

        if(recordType.equals('Account'))
            checkQuery =
                'SELECT ' + eventFields + ' ' +
                'FROM Event ' +
                'WHERE WhatId = \'' + accountId + '\' AND StartDateTime = TODAY AND OwnerId = \'' + userinfo.getUserId() + '\' LIMIT 1';
        else
            checkQuery =
                'SELECT ' + eventFields + ' ' +
                'FROM Event ' +
                'WHERE WhoId = \'' + accountId + '\' AND StartDateTime = TODAY AND OwnerId = \'' + userinfo.getUserId() + '\' LIMIT 1';
        List<Event> evs = database.Query(checkQuery);

        if (evs.size()==0) {
            //eventHeader = ' ';
            event = new Event();
        } else {
            event = evs.get(0);
        }

        if(recordType.equals('Account'))
            event.WhatId = accountId;
        else
            event.WhoId = accountId;

        JSONParser parser = JSON.createParser(data);
        String fieldName = '';
        while (parser.nextToken() != null) {
            System.debug('SF1NearbyAccounts.apxc - createAccountEvent - while - start');
            if (parser.getCurrentToken() == JSONToken.FIELD_NAME) {
                System.debug('SF1NearbyAccounts.apxc - createAccountEvent - while - if' + parser.getText());
                fieldName = parser.getText();
                parser.nextToken();
                if ( fieldName == 'Contact') {
                    event.WhoId = parser.getText();
                }
                else if ( fieldName == 'Subject') {
                    event.Subject = parser.getText();
                }
                else if ( fieldName == 'Description') {
                    event.Description = parser.getText();
                }
                else if ( fieldName == 'EndDateTime') {
                    event.EndDateTime = parser.getDateTimeValue();
                }
                else if ( fieldName == 'StartDateTime') {
                    event.StartDateTime = parser.getDateTimeValue();
                }
            }
            System.debug('SF1NearbyAccounts.apxc - createAccountEvent - while - end');
        }
        if(event.WhoId != null){
            upsert event;
            return event;
        } else {
            throw new applicationException('Contact field not selected');
        }
    }
    */

        /*
    * Storing Visit and updating marketing accounts
    */
    /*
    @RemoteAction
    global static Object createLead(String data) {
        Lead googleLead = (Lead) JSON.deserialize(data, Lead.class);
        insert googleLead;
        return googleLead.Id;
    }
    */

    /**
    * Returns the number of "marketing attributes" filled for a given account
    *
    * @return the max between the number of filled marketing attributes
    *//*@RemoteAction
    global static Object getNumMarkAttr(String accountId) {
        Account a;
        Integer max = 0;
        Integer numPopulated = 0;
        String queryString = 'SELECT MLOB__c ' +
            'FROM Account ' +
            'WHERE Id = \'' + accountId + '\'';
        Account tmpAcc = (Account) database.Query(queryString);
        List<Schema.FieldSetMember> mktgFields = new List<Schema.FieldSetMember>();
        String mlob = tmpAcc.MLOB__c;

        mktgFields = fieldSetMap.get(mlob);

        queryString = 'SELECT Id,MLOB__c,';
        for(Schema.FieldSetMember field :mktgFields) {
            //values.add(field.getFieldPath());
            queryString += ' ' + field.getFieldPath() + ',';
        }
        if (queryString.subString(queryString.Length()-1,queryString.Length()) == ','){
            queryString = queryString.subString(0,queryString.Length()-1);
        }

        queryString += ' ' +
            'FROM Account ' +
            'WHERE Id = \'' + accountId + '\'';

        a = database.Query(queryString);

        Map<String, Schema.FieldSet> FsMap = Schema.SObjectType.Account.fieldSets.getMap();
        for(Schema.FieldSet fSet :FsMap.values()){
            if(fSet.getName()==('MarketinAttribute'+a.MLOB__c)) {
                for(Schema.FieldSetMember field :fSet.getFields())
                {
                    if (String.valueof(field.getType()) != 'BOOLEAN')
                        max++;
                    if(a.get(field.getFieldPath()) != null && String.valueof(field.getType()) != 'BOOLEAN'){
                        numPopulated++;
                    }
                    system.debug('$$ field.getFieldPath()'+field.getFieldPath()+'$$ accountDetail.get(field.getFieldPath'+a.get(field.getFieldPath()));
                }
            }
        }
        if(max==numPopulated)
            return 2;
        else if(numPopulated==0)
            return 0;
        else
            return 1;

    }

    @RemoteAction
    global static Object getCountryAttributes(){
        System.debug('SF1NearbyAccounts.apxc - getCountryAttributes - START');
        Map<String,Map<String,String>> countryAttributes = new Map<String,Map<String,String>>();
        System.debug('SF1NearbyAccounts.apxc - getCountryAttributes - countryAttributes declared');
        countryAttributes.put('properties', new Map<String,String>());
        System.debug('SF1NearbyAccounts.apxc - getCountryAttributes - properties declared');
        countryAttributes.get('properties').put('default','I');
        System.debug('SF1NearbyAccounts.apxc - getCountryAttributes - properties filled');
        countryAttributes.put('values', new Map<String,String>());
        System.debug('SF1NearbyAccounts.apxc - getCountryAttributes - values declared');
        countryAttributes.get('values').putAll(getPicklistValues('Account', 'Country__c'));
        System.debug('SF1NearbyAccounts.apxc - getCountryAttributes - return');
        return countryAttributes;
    }

    @RemoteAction
    global static Object getMarketingAttributes(String accountId) {
        Account ac;
        List<Schema.FieldSetMember> mktgFields;
        Map<String,Map<String,Map<String,String>>>  marketingAttributes = new Map<String,Map<String,Map<String,String>>>();

        String queryString = 'SELECT MLOB__c ' +
            'FROM Account ' +
            'WHERE Id = \'' + accountId + '\'';
        System.debug('SF1NearbyAccounts.apxc - getMarketingAttributes - queryString: ' + queryString);

        Account tmpAcc = database.Query(queryString);
        String mlob = tmpAcc.MLOB__c;
        mktgFields = fieldSetMap.get(mlob);

        for (Schema.FieldSetMember field : mktgFields) {
            marketingAttributes.put(field.getFieldpath(), new Map<String, Map<String,String>>());
            marketingAttributes.get(field.getFieldpath()).put('properties', new Map<String,String>());
            marketingAttributes.get(field.getFieldpath()).put('values', new Map<String,String>());
            marketingAttributes.get(field.getFieldpath()).get('properties').put('label',field.getLabel());
            marketingAttributes.get(field.getFieldpath()).get('values').putAll(getPicklistValues('Account', field.getFieldpath()));
            marketingAttributes.get(field.getFieldpath()).get('properties').put('type', field.getType().name().toLowerCase());
        }

        //List<String> values = new List<String>();
        queryString = 'SELECT Id,';
        for(Schema.FieldSetMember field : mktgFields) {
            queryString += ' ' + field.getFieldPath() + ',';
        }
        // Strip off the last comma if it exists.
        if (queryString.subString(queryString.Length()-1,queryString.Length()) == ','){
            queryString = queryString.subString(0,queryString.Length()-1);
        }

        queryString += ' ' +
            'FROM Account ' +
            'WHERE Id = \'' + accountId + '\'';

        System.debug('SF1NearbyAccounts.apxc - getMarketingAttributes - queryString2: ' + queryString);

        ac = database.Query(queryString);

        for (Schema.FieldSetMember f : mktgFields) {
            String fieldName = f.getFieldpath();
            System.debug('SF1NearbyAccounts.apxc - getMarketingAttributes - fieldName: ' + fieldName);
            if (ac.get(fieldName)!=null && marketingAttributes.containsKey(fieldName)) {
                String vals = (String) string.valueOf(ac.get(fieldName));
                System.debug('SF1NearbyAccounts.apxc - getMarketingAttributes - fieldName: ' + vals);
                marketingAttributes.get(fieldName).get('properties').put('default', vals);
            }
        }
        System.debug('SF1NearbyAccounts.apxc - getMarketingAttributes - marketingAttributes: ' + JSON.serialize(marketingAttributes));
        //return queryString;
        return marketingAttributes;
    }*/
    /*
     * Modified in order to preload an existing event data

    @RemoteAction
    global static Object getVisitOptions (String accountId) {
        Map<String,Map<String,String>> visitOptions = new Map<String,Map<String,String>>();

        String contactsQuery =
            'SELECT Id, Name ' +
            'FROM Contact ' +
            'WHERE AccountId = \'' + accountId + '\'';
        List<Contact> acContacts = database.Query(contactsQuery);
        visitOptions.put('Contact',new Map<String,String>());
        for (Contact c : acContacts) {
            visitOptions.get('Contact').put(c.Id, c.Name);
        }

        visitOptions.put('Subject__c', getPicklistValues('Event','Subject__c'));
        visitOptions.put('Reason__c', getPicklistValues('Event','Reason__c'));
        visitOptions.put('Result__c', getPicklistValues('Event','Result__c'));

        return visitOptions;
    }*/
    /*
    @RemoteAction
    global static Object getContacts (String accountId, String recordType) {
        String userId = UserInfo.getUserId();
        String contactsQuery;
        String eventsQuery = 'SELECT AccountId, Account.Name, Account.ShippingStreet, Account.ShippingCity, Account.ShippingState, Subject, StartDateTime, EndDatetime, WhoId  ' +
            'FROM Event WHERE AccountId = :accountId AND OwnerId = :userId AND StartDateTime = TODAY ORDER BY StartDateTime LIMIT 1';
        List<Event> acEvents = database.Query(eventsQuery);
        Event event;

        if (acEvents.size()==0)
            event = null;
        else
            event = acEvents.get(0);

        Map<String,Map<String,Map<String,String>>> visitOptions = new Map<String,Map<String,Map<String,String>>>();
        visitOptions.put('Contact',new Map<String,Map<String,String>>());
        visitOptions.get('Contact').put('values',new Map<String,String>());
        visitOptions.get('Contact').put('properties',new Map<String,String>());

        if(recordType.equals('Account')){
            contactsQuery =
            'SELECT Id, Name ' +
            'FROM Contact ' +
            'WHERE AccountId = \'' + accountId + '\' ORDER BY Name';
            List<Contact> acContacts = database.Query(contactsQuery);
            for (Contact c : acContacts) {
                visitOptions.get('Contact').get('values').put(c.Id, c.Name);
                if(event != null && c.Id == event.WhoId)
                    visitOptions.get('Contact').get('properties').put('default', c.Id);
            }
        } else {
            contactsQuery =
            'SELECT Id, Name ' +
            'FROM Lead ' +
            'WHERE Id = \'' + accountId + '\' ORDER BY Name';
            List<Lead> acContacts = database.Query(contactsQuery);
            for (Lead c : acContacts) {
                visitOptions.get('Contact').get('values').put(c.Id, c.Name);
                visitOptions.get('Contact').get('properties').put('default', c.Id);
            }
        }


        return visitOptions;
    }
    */
    /*
    @RemoteAction
    global static Object getEventTimeAndDescription (String accountId, String recordType) {
        System.debug('SF1NearbyAccounts.apxc - getEventTimeAndDescription - START');
        String userId = UserInfo.getUserId();
        String eventsQuery;
        if(recordType.equals('Account'))
            eventsQuery = 'SELECT AccountId, Subject, StartDateTime, EndDatetime, Description FROM Event WHERE AccountId = :accountId AND OwnerId = :userId AND StartDateTime = TODAY ORDER BY StartDateTime LIMIT 1';
        else
            eventsQuery = 'SELECT AccountId, Subject, StartDateTime, EndDatetime, Description FROM Event WHERE WhoId = :accountId AND OwnerId = :userId AND StartDateTime = TODAY ORDER BY StartDateTime LIMIT 1';
        List<Event> acEvents = database.Query(eventsQuery);
        Event event;

        if (acEvents.size()==0){
            System.debug('SF1NearbyAccounts.apxc - getEventTimeAndDescription - event not found');
            event = null;
        } else {
            System.debug('SF1NearbyAccounts.apxc - getEventTimeAndDescription - evnt found');
            event = acEvents.get(0);
        }

        Map<String,String> timeOptions = new Map<String,String>();

        Datetime startDateTime = (event != null) ? (Datetime) event.get('StartDateTime') : Datetime.now().addHours(-2);
        Datetime endDateTime = (event != null) ? (Datetime) event.get('EndDateTime') : Datetime.now().addHours(-1);

        timeOptions.put('StartDateTime', startDateTime.format('yyyy-MM-dd\'T\'HH:mm:ss'));
        timeOptions.put('EndDateTime', endDateTime.format('yyyy-MM-dd\'T\'HH:mm:ss'));
        timeOptions.put('Description', (event != null) ? (String) event.get('Description') : null);
        timeOptions.put('Subject', (event != null) ? (String) event.get('Subject') : null);

        return timeOptions;
    }
    */

    /*
    @RemoteAction
    global static List<Event> getUserEvents(String userId) {

        String eventsQuery = 'SELECT AccountId, Account.Name, Account.ShippingStreet, Account.ShippingCity, Account.ShippingState, AccountName__c, AccountAddress__c, Subject, StartDateTime, EndDatetime ' +
            'FROM Event WHERE OwnerId = :userId AND StartDateTime = TODAY ORDER BY StartDateTime';
            //'FROM Event WHERE OwnerId = :userId AND StartDateTime >= 2015-05-19T00:00:00+00:00 AND StartDateTime <= 2015-05-20T00:00:00+00:00 ORDER BY StartDateTime Limit 10';

        return database.Query(eventsQuery);

    }

    private static Map<String,Map<String,String>> getPicklistPropertiesAndValues(String obj, String fld, String defaultEventField){
        Map<String, Map<String,String>> options = new Map<String,Map<String,String>>();
        // Get the object type of the SObject.
        Schema.sObjectType objType = Schema.getGlobalDescribe().get(obj);
        // Describe the SObject using its object type.
        Schema.DescribeSObjectResult objDescribe = objType.getDescribe();
        // Get a map of fields for the SObject
        map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap();
        // Get the list of picklist values for this field.
        list<Schema.PicklistEntry> values = fieldMap.get(fld).getDescribe().getPickListValues();
        // Add these values to the selectoption list.
        options.put('properties', new Map<String,String>());
        options.put('values', new Map<String,String>());
        for (Schema.PicklistEntry a : values){
            options.get('values').put(a.getValue(), a.getLabel());
        }
        options.get('properties').put('default', defaultEventField);
        return options;
    }

    private static Map<String,String> getPicklistValues(String obj, String fld){
        System.debug('SF1NearbyAccounts.apxc - getPicklistValues - START');
        Map<String,String> options = new Map<String,String>();
        // Get the object type of the SObject.
        System.debug('SF1NearbyAccounts.apxc - getPicklistValues - Schema.getGlobalDescribe().get(obj)');
        Schema.sObjectType objType = Schema.getGlobalDescribe().get(obj);
        // Describe the SObject using its object type.
        System.debug('SF1NearbyAccounts.apxc - getPicklistValues - Schema.getDescribe()');
        Schema.DescribeSObjectResult objDescribe = objType.getDescribe();
        // Get a map of fields for the SObject
        System.debug('SF1NearbyAccounts.apxc - getPicklistValues - objDescribe.fields.getMap();');
        map<String, Schema.SObjectField> fieldMap = objDescribe.fields.getMap();
        // Get the list of picklist values for this field.
        System.debug('SF1NearbyAccounts.apxc - getPicklistValues - fieldMap.get(fld).getDescribe().getPickListValues();');
        list<Schema.PicklistEntry> values = fieldMap.get(fld).getDescribe().getPickListValues();
        // Add these values to the selectoption list.
        System.debug('SF1NearbyAccounts.apxc - getPicklistValues - for');
        for (Schema.PicklistEntry a : values){
            options.put(a.getValue(), a.getLabel());
            System.debug('SF1NearbyAccounts.apxc - getPicklistValues - value: ' + a.getValue() + ', label: ' + a.getLabel());
        }
        System.debug('SF1NearbyAccounts.apxc - getPicklistValues - END');
        return options;
    }

    public static Datetime normalizeDate(Datetime dt) {
        integer h = dt.hour();
        integer m = dt.minute();
        Date d = dt.date();
        Time t = dt.time();

        //round minutes
        if (m>=45) {
            h++;
            t = Time.newInstance(h, m, 0, 0);
        } else {
            if (m>=15) {
                t = Time.newInstance(h, 30, 0, 0);
            } else {
                t = Time.newInstance(h, 0, 0, 0);
            }
        }
        dt = datetime.newInstance(d,t);
        return dt;
    }

    static {
        fieldSetMap = new Map<String,List<Schema.FieldSetMember>>();
        fieldSetMap.put('CLUB',SObjectType.Account.FieldSets.MarketinAttributeCLUB.getFields());
        fieldSetMap.put('HCP',SObjectType.Account.FieldSets.MarketinAttributeHCP.getFields());
        fieldSetMap.put('HOME',SObjectType.Account.FieldSets.MarketinAttributeHOME.getFields());
        fieldSetMap.put('HOSPITALITY',SObjectType.Account.FieldSets.MarketinAttributeHOSPITALITY.getFields());
        fieldSetMap.put('OTHER',SObjectType.Account.FieldSets.MarketinAttributeOTHER.getFields());
    }*/



    //ftrapani 20181017
    global class GoogleMapObject {
        global Id Id {get; set;}
        global String Name {get; set;}
        global String TypeOfObject {get; set;}
        global Double BillingLatitude {get; set;}
        global Double BillingLongitude {get; set;}
        global String BillingStreet {get; set;}
        global String BillingPostalCode {get; set;}
        global String BillingCity {get; set;}
        global String BillingState {get; set;}
        global String BillingCountry {get; set;}

        global GoogleMapObject(Account a, Z_Progetto__c l, Opportunity o) {
            if(a!=null){
              Id = a.id;
              Name = a.Name;
              BillingLatitude = a.BillingLatitude;
              BillingLongitude = a.BillingLongitude;
              BillingStreet = a.BillingStreet;
              BillingPostalCode = a.BillingPostalCode;
              BillingCity = a.BillingCity;
              BillingState = a.BillingState;
              BillingCountry = a.BillingCountry;
            }
            if(l!=null){
              Id = l.id;
              Name = l.Name;
              BillingLatitude = l.Z_Latitudine__c;
              BillingLongitude = l.Z_Longitudine__c;
              BillingStreet = l.Z_Indirizzo__c;
              BillingPostalCode = '';
              BillingCity = l.Z_citta__c;
              BillingState = l.Z_Provincia__c;
              BillingCountry = l.Z_Nazione__c;
            }
            if(o!=null){
              Id = o.id;
              Name = o.Name;

             BillingLatitude = o.Z_Latitudine__c;
              BillingLongitude = o.Z_Longitudine__c;
              BillingStreet = o.Cantiere_via__c;
              BillingPostalCode = o.Cantiere_CAP__c;
              BillingCity = o.Cantiere_citta__c;
              BillingState = o.Cantiere_provincia__c;
              BillingCountry = o.Cantiere_Nazione__c;
            }
        }
    }

    @RemoteAction
    global static NavigatorLog__c saveMapInfo(NavigatorLog__c deviceInfo, String openTime ) {
        String idUser = UserInfo.getUserId();
        String sessionId = UserInfo.getSessionId();
         system.debug('deviceInfo ' + deviceInfo + ' openTime ' + openTime + ' idUser ' + idUser);
         deviceInfo.User__c  = idUser;
        deviceInfo.sessionId__c = sessionId ;
        deviceInfo.openTime__c = openTime;
        insert deviceInfo;
        return deviceInfo;



 }
}