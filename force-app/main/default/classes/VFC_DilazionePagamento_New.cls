/**
 * @Created 06/06/2017 vromanov@atlantic-technologies.com
 * @Description Visualforce controller
 * @TestClass Test_VFC_DilazionePagamento_New
 */

public with sharing class VFC_DilazionePagamento_New
{
	private static final Utility__c UTILITY_SETTING = Utility__c.getInstance();
	private static final String ENDPOINT_ECOGE = (UTILITY_SETTING.Z_Ecoge_Url__c==null)? '' : UTILITY_SETTING.Z_Ecoge_Url__c ;
	private static final String USER_ID_ECOGE = (UTILITY_SETTING.Z_Ecoge_User_Id__c==null)? '' : UTILITY_SETTING.Z_Ecoge_User_Id__c;
	private static final String PASSWORD_ECOGE = (UTILITY_SETTING.Z_Ecoge_Password__c==null)? '' : UTILITY_SETTING.Z_Ecoge_Password__c;
	private static final String CLIENT_ID_TEST = '2144';
	
	private static String clientIdFromCodiceDestinazione;
	private static Boolean isLightningExperience = false;
	
	public PageReference onOpenActionHandler()
	{
		System.debug('VFC_DilazionePagamento_New::onOpenActionHandler: #start');
		isLightningExperience = isLightningExperienceEnabled();
		Map<String, String> pageParameters = ApexPages.currentPage().getParameters();
		Id accountId = Id.valueOf(pageParameters.get('accountId'));
		Id codiceDestinazioneId = Id.valueOf(pageParameters.get('codiceDestinazioneId'));
		System.debug('VFC_DilazionePagamento_New::onOpenActionHandler::accountId: ' + accountId);
		System.debug('VFC_DilazionePagamento_New::onOpenActionHandler::codiceDestinazioneId: ' + codiceDestinazioneId);
		Z_RichiestaDilazione__c dilazioneRecord = new Z_RichiestaDilazione__c();
		dilazioneRecord.Z_Account__c = accountId;
		dilazioneRecord.Z_Destinazione__c = codiceDestinazioneId;
		Z_Codice_Cliente_Bic_Esic__c codiceClienteRecord = retrieveCodiceClienteById(codiceDestinazioneId);
		WRP_GetDilazioniPagamentoResult creditDetailWrapper = getCreditDetailDataFromErp(codiceClienteRecord);
		if (creditDetailWrapper.isFailedToGetData()){
			ApexPages.addmessage(new ApexPages.message(
				ApexPages.severity.FATAL,
				'I dati del dettaglio creditizio non sono stati trovati per il cliente ' + clientIdFromCodiceDestinazione + '. La richiesta di dilazione non puo essere creata.'));
			return null;
		}
		setErpDataOnRecord(dilazioneRecord, creditDetailWrapper);
		insert dilazioneRecord;
		PageReference editPage = new PageReference('/' + dilazioneRecord.Id + '/e?retURL=' + dilazioneRecord.Id);
		PageReference detailPage = new PageReference('/' + dilazioneRecord.Id);
		if (isLightningExperience)
			return detailPage;
		
		return editPage;
	}
	//set to public
	public WRP_GetDilazioniPagamentoResult getCreditDetailDataFromErp(Z_Codice_Cliente_Bic_Esic__c codiceCliente)
	{
		System.debug('VFC_DilazionePagamento_New::getCreditDetailDataFromErp: #start');
		WRP_DettaglioCreditizioRequest requestWrapper = new WRP_DettaglioCreditizioRequest();
		requestWrapper.userId = USER_ID_ECOGE;
		requestWrapper.password = PASSWORD_ECOGE;
		
		try {
			requestWrapper.clientId = codiceCliente.Z_Codice_Cliente_Esic__c.substring(0, codiceCliente.Z_Codice_Cliente_Esic__c.indexOf('-'));
		}
		catch (Exception ex) {
			requestWrapper.clientId = codiceCliente.Z_Codice_Cliente_Esic__c;
		}
		clientIdFromCodiceDestinazione = requestWrapper.clientId;
		WRP_GetDilazioniPagamentoResult creditDetailWrapper = getDilazioniPagamento_Http(requestWrapper);
//		WRP_GetDilazioniPagamentoResult creditDetailWrapper = new WRP_GetDilazioniPagamentoResult();
		return creditDetailWrapper;
	}
	
	private void setErpDataOnRecord(Z_RichiestaDilazione__c dilazioneRecord, WRP_GetDilazioniPagamentoResult creditDetailWrapper)
	{
		dilazioneRecord.Z_CondizionePagamento__c = creditDetailWrapper.condizioneDiPagamento;
		dilazioneRecord.Z_Fido__c = creditDetailWrapper.fido;
		dilazioneRecord.Z_EsposizioneAttuale__c = creditDetailWrapper.esposizioneAttuale;
		dilazioneRecord.Z_EsposizioneMax__c = creditDetailWrapper.esposizioneMax;
		dilazioneRecord.Z_FatturatoCiclico__c = creditDetailWrapper.fatturatoCiclico;
		dilazioneRecord.Z_FatturatoUltimoMese__c = creditDetailWrapper.fatturatoUltimoMese;
//		dilazioneRecord.Z_Scaduto__c= creditDetailWrapper.scaduto; //formula
		dilazioneRecord.Z_Scaduto30_gg__c = creditDetailWrapper.scaduto30gg;
		dilazioneRecord.Z_Scaduto30_60_gg__c = creditDetailWrapper.scaduto30x60gg;
		dilazioneRecord.Z_Scaduto60_90_gg__c = creditDetailWrapper.scaduto60x90gg;
		dilazioneRecord.Z_Scaduto90_gg__c = creditDetailWrapper.scadutoOver90gg;
//		dilazioneRecord.Z_AScadere= creditDetailWrapper.aScadere; //formula
		dilazioneRecord.Z_AScadere30_gg__c = creditDetailWrapper.aScadere30gg;
		dilazioneRecord.Z_AScadere30_60_gg__c = creditDetailWrapper.aScadere30x60gg;
		dilazioneRecord.Z_AScadere60_90_gg__c = creditDetailWrapper.aScadere60x90gg;
		dilazioneRecord.Z_AScadere90_gg__c = creditDetailWrapper.aScadereOver90gg;
	}
	
	//ECOGE WEBSERVICE FUNCTIONALITY// set public
	public WRP_GetDilazioniPagamentoResult getDilazioniPagamento_Http(WRP_DettaglioCreditizioRequest requestWrapper)
	{
		String soapAction = 'http://wsecoge.bticino.it/getDilazioniPagamento';
		String methodName = 'getDilazioniPagamento';
		String host = 'vir-ecoge-prod.it.grpleg.com';
		String namespaceSoapEnvelope = 'http://schemas.xmlsoap.org/soap/envelope/';
		String prefix = '';
		
		DOM.Document requestXmlDocument = new DOM.Document();
		DOM.XmlNode requestBodyNode = createSoapEnvelope(requestXmlDocument);
		DOM.XmlNode methodNode = requestBodyNode.addChildElement(methodName, 'http://wsecoge.bticino.it/', '');
		requestWrapper.populateXmlNode(methodNode);
		
		HttpRequest request = new HttpRequest();
		request.setEndpoint(ENDPOINT_ECOGE);
		request.setMethod('POST');
		request.setTimeout(120000);
		request.setHeader('Host', host);
		request.setHeader('SOAPAction', soapAction);
		request.setHeader('Content-Type', 'text/xml;charset=UTF-8');
		request.setBody(requestXmlDocument.toXmlString());
		System.debug('VFC_DilazionePagamento_New::getDilazioniPagamento_Http::request.getBody(): ' + request.getBody());
		Http http = new Http();
		WRP_GetDilazioniPagamentoResult responseWrapper = new WRP_GetDilazioniPagamentoResult();

		HTTPResponse response = http.send(request);
		System.debug('VFC_DilazionePagamento_New::getDilazioniPagamento_Http::response.getBody(): ' + response.getBody());
		responseWrapper = getDilazioniResultFromResponseDocument(response.getBodyDocument());
		return responseWrapper;
	}
	
	//set to public
	public class WRP_DettaglioCreditizioRequest
	{
		public String userId;
		public String password;
		public String clientId;
		public WRP_DettaglioCreditizioRequest()
		{
		}
		public void populateXmlNode(Dom.XmlNode outerNode)
		{
			String namespace = '';
			String prefix = '';
			Dom.XmlNode xmlNode = outerNode.addChildElement('USERID', null, null);
			if (this.userId != null)
				xmlNode.addTextNode(this.userId);
			xmlNode = outerNode.addChildElement('PASSWD', null, null);
			if (this.password != null)
				xmlNode.addTextNode(this.password);
			xmlNode = outerNode.addChildElement('cliente', null, null);
			if (this.clientId != null)
				xmlNode.addTextNode(this.clientId);
//				xmlNode.addTextNode(CLIENT_ID_TEST);
		
		}
	}
	//set public
	public class WRP_GetDilazioniPagamentoResult
	{
		public String statoReq;
		public String cliente;
		public String condizioneDiPagamento;
		public Decimal fido;
		public Decimal esposizioneAttuale;
		public Decimal esposizioneMax;
		public Decimal fatturatoCiclico;
		public Decimal fatturatoUltimoMese;
		public Decimal scaduto30gg;
		public Decimal scaduto30x60gg;
		public Decimal scaduto60x90gg;
		public Decimal scadutoOver90gg;
//		public Decimal scaduto; //formula
		public Decimal aScadere30gg;
		public Decimal aScadere30x60gg;
		public Decimal aScadere60x90gg;
		public Decimal aScadereOver90gg;
		
		public WRP_GetDilazioniPagamentoResult() {
		}

		public WRP_GetDilazioniPagamentoResult(DOM.XmlNode responseNode)
		{
			String namespace = 'http://wsecoge.bticino.it/';
			DOM.XmlNode node;
			node = responseNode.getChildElement('StatoReq', namespace);
			this.statoReq = (node == null) ? null : node.getText();
			node = responseNode.getChildElement('cliente', namespace);
			this.cliente = (node == null) ? null : node.getText();
			node = responseNode.getChildElement('condizione_pagamento', namespace);
			this.condizioneDiPagamento = (node == null) ? null : node.getText();
			node = responseNode.getChildElement('fido', namespace);
			this.fido = (node == null) ? null : Decimal.valueOf(node.getText());
			node = responseNode.getChildElement('esposizione_attuale', namespace);
			this.esposizioneAttuale = (node == null) ? null : Decimal.valueOf(node.getText());
			node = responseNode.getChildElement('scaduto_30', namespace);
			this.scaduto30gg = (node == null) ? null : Decimal.valueOf(node.getText());
			node = responseNode.getChildElement('scaduto_60', namespace);
			this.scaduto30x60gg = (node == null) ? null : Decimal.valueOf(node.getText());
			node = responseNode.getChildElement('scaduto_90', namespace);
			this.scaduto60x90gg = (node == null) ? null : Decimal.valueOf(node.getText());
			node = responseNode.getChildElement('scaduto_oltre', namespace);
			this.scadutoOver90gg = (node == null) ? null : Decimal.valueOf(node.getText());
			node = responseNode.getChildElement('ascadere_30', namespace);
			this.aScadere30gg = (node == null) ? null : Decimal.valueOf(node.getText());
			node = responseNode.getChildElement('ascadere_60', namespace);
			this.aScadere30x60gg = (node == null) ? null : Decimal.valueOf(node.getText());
			node = responseNode.getChildElement('ascadere_90', namespace);
			this.aScadere60x90gg = (node == null) ? null : Decimal.valueOf(node.getText());
			node = responseNode.getChildElement('ascadere_oltre', namespace);
			this.aScadereOver90gg = (node == null) ? null : Decimal.valueOf(node.getText());
			node = responseNode.getChildElement('esposizione_massima', namespace);
			this.esposizioneMax = (node == null) ? null : Decimal.valueOf(node.getText());
			node = responseNode.getChildElement('fatturato_ciclico', namespace);
			this.fatturatoCiclico = (node == null) ? null : Decimal.valueOf(node.getText());
			node = responseNode.getChildElement('fatturato_mese', namespace);
			this.fatturatoUltimoMese = (node == null) ? null : Decimal.valueOf(node.getText());
			
			System.debug('WRP_GetDilazioniPagamentoResult: ' + this);
		}
		
		public Boolean isFailedToGetData()
		{
			if (this.statoReq == '0')
				return false;
			else
				return true;
		}
	}
	
	@TestVisible
	private static WRP_GetDilazioniPagamentoResult getDilazioniResultFromResponseDocument(Dom.Document responseDoc)
	{
		WRP_GetDilazioniPagamentoResult responseWrapper = new WRP_GetDilazioniPagamentoResult();
		try {
			Dom.XmlNode responseRootNode = responseDoc.getRootElement();
			Dom.XmlNode responseBodyNode = responseRootNode.getChildElement('Body', 'http://schemas.xmlsoap.org/soap/envelope/');
			Dom.XmlNode responseNode = responseBodyNode.getChildElement('getDilazioniPagamentoResponse', 'http://wsecoge.bticino.it/');
			Dom.XmlNode resultNode = responseNode.getChildElement('getDilazioniPagamentoResult', 'http://wsecoge.bticino.it/');
			responseWrapper = new WRP_GetDilazioniPagamentoResult(resultNode);
		}
		catch (Exception ex) {
		}
		return responseWrapper;
	}
	
	private DOM.XmlNode createSoapEnvelope(DOM.Document xmlDocument)
	{
		String namespaceEnvelope = 'http://schemas.xmlsoap.org/soap/envelope/';
		String xsi = 'http://www.w3.org/2001/XMLSchema-instance';
		String xsd = 'http://www.w3.org/2001/XMLSchema';
		
		String prefixSoap = 'soap';
		
		DOM.XmlNode envelope = xmlDocument.createRootElement('Envelope', namespaceEnvelope, prefixSoap);
		envelope.setNamespace('xsd', xsd);
		envelope.setNamespace('xsi', xsi);
//		DOM.XmlNode headerNode = envelope.addChildElement('Header', env, 'env');
//		addHeader(headerNode);
		DOM.XmlNode bodyNode = envelope.addChildElement('Body', namespaceEnvelope, prefixSoap);
		return bodyNode;
	}
	
	private static Boolean isLightningExperienceEnabled(){
		System.debug('### '+UserInfo.getUITheme());
		System.debug('### '+UserInfo.getUiThemeDisplayed());
		System.debug('### ApexPages.currentPage().getURL(): '+ApexPages.currentPage().getURL());
		System.debug('### ApexPages.currentPage().getHeaders().get(Host): '+ApexPages.currentPage().getHeaders().get('Host'));
		//02/10/2017: known issue getUiThemeDisplayed is always returning Theme3 https://success.salesforce.com/issues_view?id=a1p3A000000EAWGQA4
		if (UserInfo.getUiThemeDisplayed()!='Theme3')
			return true;
		Id userId = UserInfo.getUserId();
		User currentUser = [SELECT UserPreferencesLightningExperiencePreferred FROM User WHERE Id=:userId];
		if (currentUser.UserPreferencesLightningExperiencePreferred)
			return true;
		
		return false;
	}
	
	private Z_Codice_Cliente_Bic_Esic__c retrieveCodiceClienteById(Id recordId)
	{
		return
		[
			SELECT
				Id,
				Z_Codice_Cliente_Esic__c
			FROM Z_Codice_Cliente_Bic_Esic__c
			WHERE Id = :recordId
		];
	}
}