/**
 *  @created 11/10/2017 vromanov@atlantic-technologies.com
 *  @description test classs
 */
@IsTest
private class VFC_DilazionePagamentoRevokeAppr_TEST
{
	@IsTest static void testReachCoverage()
	{
		PageReference pageRef = Page.VFP_DilazionePagamentoRevokeApproval;
		Test.setCurrentPage(pageRef);
		
		Account accountRecord = TestMethod_Data.createSimpleAccountInsertRequiredObjects();
		insert accountRecord;
		Z_Codice_Cliente_Bic_Esic__c codiceDestinazioneCliente = TestMethod_Data.createCodiceClienteBicEsic(accountRecord);
		insert codiceDestinazioneCliente;
		Z_RichiestaDilazione__c dilazioneRecord = TestMethod_Data.createRichiestaDilazione(accountRecord, codiceDestinazioneCliente);
		insert dilazioneRecord;
		
		ApexPages.standardController controller = new ApexPages.standardController(dilazioneRecord);
		
		VFC_DilazionePagamentoRevokeApproval controllerExtension = new VFC_DilazionePagamentoRevokeApproval(controller);
		controllerExtension.onOpenActionHandler();
		VFC_DilazionePagamentoRevokeApproval.runTestException = true;
		controllerExtension.onOpenActionHandler();
	
	}
}