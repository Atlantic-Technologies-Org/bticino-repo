@isTest
public class CustomLog_Test {
  static testmethod Void traceLog() {
      CustomLog.logDBresult(true, 'fakeWS', 'getOrder', 'this is error message', 'request', 'response', 'externalId');
      CustomLog.logDBresult(false, 'fakeWS', 'getOrder', 'this is error message', 'request', 'response', 'externalId');
      CustomLog.logDBGenerate(true, 'fakeWS', 'getOrder', 'this is error message', 'request', 'response', 'externalId');
      CustomLog.logDBGenerate(false, 'fakeWS', 'getOrder', 'this is error message', 'request', 'response', 'externalId');
      CustomLog.traceGeneratedLogs(null);
  }
 }