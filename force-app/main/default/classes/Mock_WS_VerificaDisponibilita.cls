@isTest
global class Mock_WS_VerificaDisponibilita implements webserviceMock {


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

                   WS_VerificaDisponibilita.verificaDisponibilitaResponse vdrWrapper = new WS_VerificaDisponibilita.verificaDisponibilitaResponse();
                   System.debug('debug 4 test class - ' +
                     '\n request: ' + request +
                     '\n response: ' + response +
                     '\n endpoint: ' + endpoint +
                     '\n soapAction: ' + soapAction +
                     '\n requestName: ' + requestName +
                     '\n responseNS: ' + responseNS +
                     '\n responseName: ' + responseName +
                     '\n responseType: ' + responseType);
                   response.put('response_x',vdrWrapper);

       }


}