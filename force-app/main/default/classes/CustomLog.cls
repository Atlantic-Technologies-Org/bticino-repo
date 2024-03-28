public without sharing class CustomLog{
    /*
        To invoke method find following code:

            CustomLog.LogRequest objreq  = new CustomLog.LogRequest();
            objreq.className = 'ClassName';
            objreq.classMethod = 'classMethod';
            objreq.source = 'source';
            objreq.result = 'result';
            objreq.description = 'description';
            objreq.request = 'request';
            objreq.response = 'response';
            objreq.key = 'key';

            String result = CustomLog.traceLog(objreq);
    */

    public class LogRequest {
        public String className {get;set;}
        public String classMethod {get;set;}
        public String source {get;set;}
        public String result {get;set;}
        public String description {get;set;}
        public String request  {get;set;}
        public String response {get;set;}
        public String key {get;set;}
    }
    /*
    public static String tracelogs(List<LogRequest> reqs){
        String errorMsg = '';
        List<Custom_Log__c> logs = new List<Custom_Log__c>();
        try{
            for(LogRequest req:reqs){
                logs.add(shortenLog(req));
            }
            insert logs;
        }catch(Exception e){
            errorMsg = e.getMessage() + ';Line: ' + e.getLineNumber();
        }
        return errorMsg;
    }
    */
    public static String traceLog(LogRequest req){
        String errorMsg = '';
        Custom_Log__c log = new Custom_Log__c();

        try{
            log=shortenLog(req);
            insert log;
        }catch(Exception e){
            errorMsg = e.getMessage() + ';Line: ' + e.getLineNumber();
        }

        return errorMsg;
    }

    public static Custom_Log__c shortenLog(LogRequest req){
        Custom_Log__c log = new Custom_Log__c();

        if(String.isNotBlank(req.className))
            log.ClassName__c = (req.className.length() > 255)? req.className.substring(0, 255):req.className;

        if(String.isNotBlank(req.classMethod))
            log.ClassMethod__c = (req.classMethod.length() > 255)? req.classMethod.substring(0, 255):req.classMethod;

        if(String.isNotBlank(req.source))
            log.Source__c = (req.source.length() > 255)? req.source.substring(0, 255):req.source;

        if(String.isNotBlank(req.result))
            log.Result__c = (req.result.length() > 255)? req.result.substring(0, 255):req.result;

        if(String.isNotBlank(req.description))
            log.Description__c = (req.description.length() > 100000)? req.description.substring(0, 100000):req.description;

        if(String.isNotBlank(req.request))
            log.Request__c = (req.request.length() > 100000)? req.request.substring(0, 100000):req.request;

        if(String.isNotBlank(req.response))
            log.Response__c = (req.response.length() > 100000)? req.response.substring(0, 100000):req.response;

        if(String.isNotBlank(req.key))
            log.Key__c = (req.key.length() > 255)? req.key.substring(0, 255):req.key;

        /*Dario Buitta 2023-08-02 Pulizia
        Log_Tracker_Email_Address__c ltcs = Log_Tracker_Email_Address__c.getInstance(UserInfo.getOrganizationId());
        if(String.isNotBlank(ltcs.Email_Address__c))
          log.Email__c = ltcs.Email_Address__c;
        else*/
          log.Email__c = 'nomail@nomail.com';

      /*  VRDbg.VRDebugLogger vrdl = new VRDbg.VRDebugLogger();
        vrdl.logIt('This is log ' + log);
        vrdl.send();
        */
        return log;
    }

    public static void logDBresult(Boolean success, String className, String classMethod, String description, String  request, String response, String externalId) {
      String errLog = '';
      String logResult = '';
      String logId =  String.valueOf(System.now().format('yyyy-MM-dd\'T\'hh:mm:ss\'Z\''));

      if(success)
          logResult = 'Success';
      else
          logResult = 'Error';

       CustomLog.LogRequest objreq = new CustomLog.LogRequest();

        objreq.className    =   className;
        objreq.classMethod  =   classMethod;
        objreq.source       =   logId;
        objreq.result       =   logResult;
        objreq.request  =   request;
        objreq.response =   response;
        objreq.description =  description;
        objreq.key = externalId;


        errLog = CustomLog.traceLog(objreq);
        System.debug('errLog ' + errLog);
    }

    public static Custom_Log__c logDBGenerate(Boolean success, String className, String classMethod, String description, String  request, String response, String externalId) {
        String errLog = '';
        String logResult = '';
        String logId =  String.valueOf(System.now().format('yyyy-MM-dd\'T\'hh:mm:ss\'Z\''));

        if(success)
            logResult = 'Success';
        else
                logResult = 'Error';

        CustomLog.LogRequest objreq = new CustomLog.LogRequest();

        objreq.className    =   className;
        objreq.classMethod  =   classMethod;
        objreq.source       =   logId;
        objreq.result       =   logResult;
        objreq.request  =   request;
        objreq.response =   response;
        objreq.description =  description;
        objreq.key = externalId;


        Custom_Log__c log = new Custom_Log__c();
        log=shortenLog(objreq);
        System.debug('errLog ' + log);
        return log;


    }


    public static String traceGeneratedLogs(List<Custom_Log__c > reqList){
        String errorMsg = '';
        try{
            insert reqList;
        }catch(Exception e){
            errorMsg = e.getMessage() + ';Line: ' + e.getLineNumber();
        }

        return errorMsg;
    }




}