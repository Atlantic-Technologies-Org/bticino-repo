/**
 * @Created  06/06/2017 vromanov@atlantic-technologies.com
 * @Description test class for VFC_DilazionePagamento_New
 */

@IsTest
private class Test_VFC_DilazionePagamento_New
{
	@IsTest static void testReachCoverage(){
		Test.setMock(HttpCalloutMock.class, new VFC_DilazionePagamentoWSMock());
		WFCAFGUtilities.stop = true;
		Account accountRecord = getAccount();
		Z_Codice_Cliente_Bic_Esic__c codiceDestinazioneCliente = TestMethod_Data.createCodiceClienteBicEsic(accountRecord);
		insert codiceDestinazioneCliente;
		Test.startTest();
		VFC_DilazionePagamento_New controllerClass = new VFC_DilazionePagamento_New();
		PageReference pageRef = new PageReference('/apex/VFC_DilazionePagamento_New');
		Test.setCurrentPage(pageRef);
		pageRef.getParameters().put('accountId',accountRecord.Id);
		pageRef.getParameters().put('codiceDestinazioneId',codiceDestinazioneCliente.Id);
		controllerClass.onOpenActionHandler();
		Test.stopTest();
	}
	
	@IsTest static void testGetDilazioniResultFromResponseDocument(){
		String xmlString = getSampleResponseXmlString();
		Dom.Document responseDoc = new Dom.Document();
		responseDoc.load(xmlString);
		VFC_DilazionePagamento_New.getDilazioniResultFromResponseDocument(responseDoc);
	}
	
	private static Account getAccount(){
		//the code is taken from Test_CodiceClienteBicEsic.generateData()
		
		//Creo il cap, la nazione e il codice oggetto per l'entità account
		Z_CAP__c cap = TestMethod_Data.createCAP();
		insert cap;
		
		Z_Nazione__c nazione = TestMethod_data.createNazione();
		insert nazione;
		
		List<Z_Codice_Oggetto__c> listCodOgg = new List<Z_Codice_Oggetto__c>();
		
		Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
		listCodOgg.add(codOgg);
		
		//Creazione codice oggetto per codice cliente bic eSic
		listCodOgg.add(TestMethod_data.createCodiceOggetto(CodiceClienteBicEsic.codOggName, 0));
		
		insert listCodOgg;
		
		Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
		insert codServCS;
		
		//Creazione cliente
		Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
		insert acc;
		return acc;
	}
	
	
	
	private static String getSampleResponseXmlString(){
		String xmlString = '<?xml version="1.0" encoding="UTF-8"?><soap:Envelope xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">   <soap:Body>      <getDilazioniPagamentoResponse xmlns="http://wsecoge.bticino.it/">         <getDilazioniPagamentoResult>            <StatoReq>0</StatoReq>            <cliente>2144</cliente>            <condizione_pagamento>509</condizione_pagamento>            <fido>11000490.00</fido>            <esposizione_attuale>6007315.40</esposizione_attuale>            <scaduto_30>0</scaduto_30>            <scaduto_60>0</scaduto_60>            <scaduto_90>0</scaduto_90>            <scaduto_oltre>0</scaduto_oltre>            <ascadere_30>0</ascadere_30>            <ascadere_60>0</ascadere_60>            <ascadere_90>0</ascadere_90>            <ascadere_oltre>6007315.40</ascadere_oltre>            <esposizione_massima>11000490.00</esposizione_massima>            <fatturato_ciclico>43965787.79</fatturato_ciclico>            <fatturato_mese>6007315.40</fatturato_mese>         </getDilazioniPagamentoResult>      </getDilazioniPagamentoResponse>   </soap:Body></soap:Envelope>';
		return xmlString;
	}
	
}