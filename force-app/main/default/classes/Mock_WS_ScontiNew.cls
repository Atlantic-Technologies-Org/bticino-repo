@isTest
global class Mock_WS_ScontiNew implements webserviceMock {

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

        //response.put('response_x', stub instanceOf WS_Sconti_New.ClientiPort?new WS_Sconti_New.getScontiGGBicResponse(): null);
		WS_Sconti_New.getScontiGGBicResponse scontiGGResp = new WS_Sconti_New.getScontiGGBicResponse();
		scontiGGResp.retValue = new List<WS_Sconti_New.outputScontiGGBic>();

		WS_Sconti_New.outputScontiGGBic out2 = new WS_Sconti_New.outputScontiGGBic();
		out2.codiceCliente = 4;
		out2.codiceSede = 8;
		out2.codiceStruttura = '';
		out2.sc1 = 15;
		out2.sc2 = 16;
		out2.sc3 = 23;
		out2.sconto = 42;
		scontiGGResp.retValue.add(out2);// The Game

		WS_Sconti_New.outputScontiGGBic out1 = new WS_Sconti_New.outputScontiGGBic();
		out1.codiceCliente = 0;
		out1.codiceSede = 0;
		out1.codiceStruttura = '';
		out1.sc1 = null;
		out1.sc2 = null;
		out1.sc3 = null;
		out1.sconto = -1;
		scontiGGResp.retValue.add(out1);//Sconto negativo

		//Integer codiceCliente, Integer codiceSede, String codiceStruttura, Decimal sc1, Decimal sc2, Decimal sc3, Decimal sconto;
		response.put('response_x', scontiGGResp);
   }
}