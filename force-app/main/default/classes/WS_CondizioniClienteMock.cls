@isTest
global class WS_CondizioniClienteMock implements WebServiceMock{
	
    global void doInvoke(Object stub,Object request,Map<String, Object> response,String endpoint,String soapAction,
                            String requestName,String responseNS,String responseName,String responseType) {
        
        List<WS_CondizioniCliente.outputCondizioniCliente> listOcc = new List<WS_CondizioniCliente.outputCondizioniCliente>();
        
        WS_CondizioniCliente.outputCondizioniCliente occ = new WS_CondizioniCliente.outputCondizioniCliente();
        
        occ.altraDestCondizioni	= 1;
        occ.altraDestSconti		= 1;
        occ.articolo			= 'articolo';
        occ.canale				= 'canale';
        occ.codiceCliente		= 1234;
        occ.codiceSede			= 1;
        occ.condPagamento		= 2;
        occ.descrPagamento		= 'descr pagam';
        occ.famigliaSc			= 'famiglia sc';
        occ.sc1					= 1;
        occ.sc2					= 1;
        occ.sc3					= 1;
        occ.sc4					= 1;
        occ.sc5					= 1;
        occ.scAm251				= 1;
        occ.scAm252				= 1;
        occ.scAm253				= 1;
        occ.scAm254				= 1;
        occ.scCassa				= 1;
        occ.scConsorzio			= 1;
        occ.scPrzImposto		= 1;
        
        listOcc.add(occ);
        
        WS_CondizioniCliente.getCondAnagClienteResponse resp = new WS_CondizioniCliente.getCondAnagClienteResponse();
        resp.retValue = listOcc;
		response.put('response_x', resp);                       
    }
}