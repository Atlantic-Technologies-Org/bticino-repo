@isTest
global class Mock_WS_Sconti implements webserviceMock {

	global void doInvoke(
           Object stub,
           Object request,
           Map<String, Object> response,
           String endpoint,
           String soapAction,
           String requestName,
           String responseNS,
           String responseName,
           String responseType) {

        response.put('response_x', stub instanceOf ws_Sconti.ClientiPort?new WS_Sconti.getScontiGGBicResponse(): null);

   }
}