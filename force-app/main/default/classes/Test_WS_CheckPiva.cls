@isTest
private class Test_WS_CheckPiva  {
	
	/* global HTTPResponse respond(HTTPRequest req) {
	    String text = '<soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/"><soap:Body><checkVatApproxResponse xmlns="urn:ec.europa.eu:taxud:vies:services:checkVat:types"><countryCode>IT</countryCode><vatNumber>1221561015</vatNumber><requestDate>2014-02-10+01:00</requestDate><valid>false</valid><traderName>---</traderName><traderCompanyType>---</traderCompanyType><traderAddress>---</traderAddress><requestIdentifier></requestIdentifier></checkVatApproxResponse></soap:Body></soap:Envelope>';        
        System.assertEquals('GET', req.getMethod());      
        //fake response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'text/xml');
        res.setBody(text);
        res.setStatusCode(200);
        return res;
    }*/

    private class WebServicePivaImpl implements WebServiceMock 
	{
		public void doInvoke(
			Object stub, Object request, Map<String, Object> response,
			String endpoint, String soapAction, String requestName,
			String responseNS, String responseName, String responseType) 
		{
			if(request instanceof WS_CheckPiva.checkVatApprox_element)
				response.put('response_x', new WS_CheckPiva.checkVatApproxResponse_element());
			else if(request instanceof WS_CheckPiva.checkVat_element)
				response.put('response_x', new WS_CheckPiva.checkVatResponse_element());			
			return;
		}
	}
	
	@IsTest
	private static void coverGeneratedCodeSimpleVat()
	{	
        Test.setMock(WebServiceMock.class, new WebServicePivaImpl());
        WS_CheckPiva wsinit = new WS_CheckPiva();
        WS_CheckPiva.checkVatPort ivaPort =  new WS_CheckPiva.checkVatPort();
        ivaPort.checkVat('IT', '12345667777');
        ivaPort.checkVatApprox('IT', '12345667777', 'Test', 'Atlantic', 'viale Sarca', '20126', 'Milano', 'IT', '12345667777');
	}
}