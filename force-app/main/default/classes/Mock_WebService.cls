@isTest
global class Mock_WebService implements WebServiceMock{

	//Simulating invalid result
	global boolean FastAddr_isInvalidResult = false;
	
	//Simulating ws error returning wrong object type
	global boolean FastAddr_isWSException = false;

	global static boolean loginSuccess 		= false;
	global static boolean paymentSucc		= false;
	global static boolean invoiceSucc		= false;

	//Used by WS_ArticoloBySeriale
	global static List<Product2> listProdWsSer 		= new List<Product2>();
	global static boolean		wsArtSerMoreProdRes	= false;
	global static boolean 		wsArtSerNoRes		= false;
	global static boolean		wsArtSerOneProdRes	= false;
	global static boolean 		wsArtMissProdCode	= false;
	//
	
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

		Object objResponse;
		
		if(stub instanceOf WS_AddressFastCompletion.FastCompletionSoap){

			WS_AddressFastCompletion.ValidateResponse_element validateResponse = new WS_AddressFastCompletion.ValidateResponse_element();

			WS_AddressFastCompletion.addFastCompletionResponse afcr = new WS_AddressFastCompletion.addFastCompletionResponse();
			
			if(FastAddr_isInvalidResult)
				afcr.ErrorMessage = 'myErrorMessage';
			
			WS_AddressFastCompletion.ArrayOfResult AoR = new WS_AddressFastCompletion.ArrayOfResult();
			afcr.Results = AoR;
			
			List<WS_AddressFastCompletion.Result> listResult = new List<WS_AddressFastCompletion.Result>();
			AoR.Result = listResult;
			
			WS_AddressFastCompletion.Result tmpResult;
			WS_AddressFastCompletion.Address tmpAddr;
			
			for(integer i=0;i<3;i++){
				
				tmpResult = new WS_AddressFastCompletion.Result();
				tmpResult.ResultPercentage 	= 90;
				tmpResult.ElementMatchStatus 	= 'status';
				tmpResult.ElementResultStatus 	= 'status';
				
				tmpAddr = new WS_AddressFastCompletion.Address();
				tmpAddr.RecordID 		= 'myId';
				tmpAddr.Organization 	= 'myOrg';
        		tmpaddr.Department		= 'myDep';
        		tmpAddr.Contact			= 'myContact';
       			tmpAddr.Building		= 'myBuilding';
        		tmpaddr.Street			= 'myStreet';
        		tmpaddr.HouseNumber		= 'myHouseNumber';
        		tmpAddr.POBox			= 'myPOBox';
        		tmpAddr.Locality		= 'myLocality';
        		tmpAddr.PostalCode		= 'myPostalCode';
		        tmpAddr.Province		= 'myProvince';
		        tmpAddr.Country			= 'myCountry';
		        tmpAddr.Residue			= 'myResidue';
		        tmpAddr.CountrySpecificLocalityLine = 'myCountrySpecificLocalityLine';
		        tmpAddr.DeliveryAddressLines = 'DeliveryAddressLines';
		        tmpAddr.FormattedAddress = 'myFormattedAddress';
				
				tmpResult.Address = tmpAddr;
				
				listResult.add(tmpResult);
			}
			
			validateResponse.ValidateResult = afcr;
			
			if(FastAddr_isWSException)
				objResponse = afcr;
			else
				objResponse = validateResponse;
			/*Dario Buitta 2023-09-20 Pulizia
		}else
			//Mock ws eCommerce login
			if(request instanceOf WS_eCommerce.login_element){

				WS_eCommerce.loginResponse_element logResp = new WS_eCommerce.loginResponse_element();
				objResponse = logResp;

				if(loginSuccess)
					logResp.loginReturn = 'sessionId';

		}else
			//Mock ws eCommerce notifica richiesta fatturazione
			if(request instanceof WS_eCommerce.customsoapSalesforcePaymentsuccessRequest_element){
				WS_eCommerce.customsoapSalesforcePaymentsuccessResponse_element resp =
									new WS_eCommerce.customsoapSalesforcePaymentsuccessResponse_element();

				resp.code = (paymentSucc? Util_eCommerce.validRespCode : null);
				objResponse = resp;
			}
		else
			//Mock ws eCommerce notifica attivazione contratto
			if(request instanceof WS_eCommerce.customsoapSalesforceActiveinvoiceRequest_element){
				WS_eCommerce.customsoapSalesforceActiveinvoiceResponse_element resp =
									new WS_eCommerce.customsoapSalesforceActiveinvoiceResponse_element();

				resp.code = (invoiceSucc? Util_eCommerce.validRespCode : null);

				objResponse = resp;*/
			}
		else
			//WS che restituisce gli articoli tramite il seriale
			if(request instanceof WS_ArticoloBySeriale.getArticoloBySeriale){

				WS_ArticoloBySeriale.getArticoloBySerialeResponse resp = new WS_ArticoloBySeriale.getArticoloBySerialeResponse();

				WS_ArticoloBySeriale.outputArticoloBySeriale[] retValue = new List<WS_ArticoloBySeriale.outputArticoloBySeriale>();

				Date dtToday = Date.today();
				WS_ArticoloBySeriale.outputArticoloBySeriale oas;

				if(!wsArtSerNoRes)
					for(Product2 prd: listProdWsSer){
						for(integer i=0;i<2;i++){
							oas = new WS_ArticoloBySeriale.outputArticoloBySeriale();

							if(!wsArtMissProdCode)
								oas.articolo 	= prd.ProductCode;

							if(wsArtSerMoreProdRes && i==1)
								oas.articolo 	= 'fake code';

							oas.dataBolla 	= dtToday.addDays(-i);
							retValue.add(oas);

							//Restituisce un solo risultato
							if(wsArtSerOneProdRes)
								break;
						}

						//Restituisce un solo risultato
						if(wsArtSerOneProdRes)
								break;
					}

				system.debug('$$$ retValue '+retValue);
				resp.retValue = retValue;

				objResponse = resp;
			}

        response.put('response_x', objResponse);
   }
}