@isTest
private class Test_WS_AddressFastCompletion {
	
	private class WebServiceADFastImpl implements WebServiceMock 
	{
		public void doInvoke(
			Object stub, Object request, Map<String, Object> response,
			String endpoint, String soapAction, String requestName,
			String responseNS, String responseName, String responseType) 
		{
			//if(request instanceof WS_AddressFastCompletion.ValidateResponse_element)
				response.put('response_x', new WS_AddressFastCompletion.ValidateResponse_element() );
			/*else if(request instanceof WS_AddressFastCompletion.checkVat_element)  CONTROLLARE  instance of
				response.put('response_x', new WS_AddressFastCompletion.checkVatResponse_element());*/			
			return;
		}
	}
	
	@IsTest
	private static void coverGeneratedCodeADFast()
	{	
    	// Null Web Service mock implementation
        Test.setMock(WebServiceMock.class, new WebServiceADFastImpl());
        // Only required to workaround a current code coverage bug in the platform
        Test.startTest();
        WS_AddressFastCompletion wsinit = new WS_AddressFastCompletion();
        
        WS_AddressFastCompletion.InputAddress input = new WS_AddressFastCompletion.InputAddress();
        input.Street = 'Viale Sarca';
        input.Locality = 'Milano';
        input.Province = 'MI';
        input.PostalCode = '20126';
        input.Country = 'IT';
        input.Building = '236';
        WS_AddressFastCompletion.addFastCompletionRequest req = new WS_AddressFastCompletion.addFastCompletionRequest();
        req.Address = input;
        WS_AddressFastCompletion.Authentication auth = new WS_AddressFastCompletion.Authentication();
		auth.CustomerID = Long.valueOf('1233435');
		auth.DepartmentID = 0;
		auth.Password = 'atlanticv1';
		WS_AddressFastCompletion.Parameters parameters = new WS_AddressFastCompletion.Parameters();
		parameters.Capitalization = 'UPPER_CASE';
        parameters.CountryOfOrigin = 'COO_ALWAYS_USE_DESTINATION_COUNTRY';
        parameters.CountryType ='ISO_2';
        parameters.LineSeparator = 'LST_LF';
        parameters.PreferredLanguage = 'PFL_LATIN_SCRIPT';
        parameters.FormattedAddressWithOrganization = false;
        parameters.RemoveDiacritics = false;
        parameters.StreetWithHNo = false;
        req.Authentication = auth;
        req.Parameters = parameters;
        req.JobToken = '122222';
        req.CampaignID = 'IAMLOGIN';
        WS_AddressFastCompletion.ValidateResponse_element validateResponse = new  WS_AddressFastCompletion.ValidateResponse_element();
        WS_AddressFastCompletion.FastCompletionSoap soap = new WS_AddressFastCompletion.FastCompletionSoap();
        validateResponse.ValidateResult = soap.Validate(req);
        WS_AddressFastCompletion.ArrayOfResult results = new WS_AddressFastCompletion.ArrayOfResult();
        List<WS_AddressFastCompletion.Result> lresults = new List<WS_AddressFastCompletion.Result>();
        WS_AddressFastCompletion.FieldDimensionsRequest Dimension=new WS_AddressFastCompletion.FieldDimensionsRequest();
        WS_AddressFastCompletion.addFastCompletionResponse  IntereactiveResponse=new WS_AddressFastCompletion.addFastCompletionResponse ();
        WS_AddressFastCompletion.FieldDimensionMultiLineType   FieldDimensionMultiLineType =new WS_AddressFastCompletion.FieldDimensionMultiLineType  ();
        WS_AddressFastCompletion.FieldDimensionSingleLineType   FieldDimensionSingleLineType =new WS_AddressFastCompletion.FieldDimensionSingleLineType ();
        WS_AddressFastCompletion.Address add = new  WS_AddressFastCompletion.Address();
        WS_AddressFastCompletion.Result re = new WS_AddressFastCompletion.Result();
        //results = validateResponse.ValidateResult.Results;
        Test.stopTest();
	}
}