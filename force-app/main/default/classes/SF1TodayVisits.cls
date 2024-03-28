public with sharing class SF1TodayVisits {

    //public ApexPages.StandardController   stdController   {get; set;}

    public List<Schema.FieldSetMember>      mktgFields      {get; set;}
    //it will contain the list of fields to render in the 1st column and the 2nd column of the mktg attributes page
    public List<Schema.FieldSetMember>      col1Mktg        {get; set;}
    public List<Schema.FieldSetMember>      col2Mktg        {get; set;}
    public List<Schema.FieldSetMember>      multiPickFields {get; set;}

    public Map<String, List<String>>                checkBoxMap     {get; set;}

    public Account                          ac              {get; set;}
    public Event                            ev              {get; set;}

    public String accountId {get; set;}
    public String eventId {get; set;}

    public String apiKey {get; set;}

    public static String accountFields = 'Id, Name, BillingLatitude, BillingLongitude, WhatId ';
    public static String eventFields = 'Id, AccountId, Description, Subject, Z_EvtType__c, StartDateTime, EndDateTime,  Type, WhatId, WhoId, Z_Latitudine__c, Z_Longitudine__c  ';

    public Map<String,List<SelectOption>> multiPickMap {get; set;}
    static Map<String,List<Schema.FieldSetMember>> fieldSetMap;

    public SF1TodayVisits() {

        List<ApiKey__mdt> apikeyCMT = [SELECT ProdKey__c, SandboxKey__c FROM ApiKey__mdt WHERE DeveloperName = 'TodayVisit_GoogleMaps' LIMIT 1];
        if(Util.isSandbox())
          apiKey = apikeyCMT[0].SandboxKey__c;
        else
          apiKey = apikeyCMT[0].ProdKey__c;

    }

    public class CustomEvent {
        // Attributes
        public Event event {get;set;}
        public String strObjectName {get;set;}
        public String eventName {get;set;}

        public CustomEvent(Event event,String strObjectName, String eventName) {
            this.event = event;
            this.strObjectName = strObjectName;
            this.eventName = eventName;
        }
    }

    @RemoteAction
    //Search today visits
    //public static List<Event> getTodayEvents() {
    public static List<CustomEvent> getTodayEvents() {

        // SOQL query to get the Events for today
        String queryString =
            'SELECT ' + eventFields + ' ' +
            'FROM Event ' +
            'WHERE (StartDateTime = TODAY OR (StartDateTime < TODAY AND EndDateTime >= TODAY)) AND  OwnerId = \'' + userinfo.getUserId() + '\' ' +
            'ORDER BY StartDateTime ASC';



        List<Event> vEvents = database.Query(queryString);
        system.debug('$$$ - vEvents: ' + vEvents);


        List<CustomEvent> vCustomEvent = new List<CustomEvent>();

        for (Event e : vEvents) {
          if(e.WhatId!=null){

            String strObjectName = e.WhatId.getSObjectType().getDescribe().getName();

            String queryStringObject =
                'SELECT Name ' +
                'FROM ' + strObjectName + ' ' +
                'WHERE Id = \'' + e.WhatId + '\' LIMIT 1';

              List<sObject> dinamicObject = database.Query(queryStringObject);
              String eventName = '';

            if(strObjectName=='Account'){
              List<Account> dinamicObjectAcc =  (List<Account>)dinamicObject;
              eventName = dinamicObjectAcc[0].Name;
            }else if(strObjectName=='Opportunity'){
              List<Opportunity> dinamicObjectOp =  (List<Opportunity>)dinamicObject;
              eventName = dinamicObjectOp[0].Name;
            }else if(strObjectName=='Z_Progetto__c'){
              List<Z_Progetto__c> dinamicObjectLav =  (List<Z_Progetto__c>)dinamicObject;
              eventName = dinamicObjectLav[0].Name;
            }


            CustomEvent custEvent = new CustomEvent(e,strObjectName,eventName);
            vCustomEvent.add(custEvent);
          } else {
              CustomEvent custEvent = new CustomEvent(e,'StandAlone',e.Z_EvtType__c);
              vCustomEvent.add(custEvent);
          }

      }

        system.debug('$$$ - vCustomEvent: ' + vCustomEvent);


        // Run and return the query results
        //return(database.Query(queryString));

        return vCustomEvent;

    }


    static {
        fieldSetMap = new Map<String,List<Schema.FieldSetMember>>();

    }


}