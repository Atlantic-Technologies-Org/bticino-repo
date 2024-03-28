/**
 *  @created 10/10/2017 vromanov@atlantic-technologies.com
 *  @description 
 *  @testClass VFC_DilazionePagamentoRevokeAppr_TEST
 */

public class VFC_DilazionePagamentoRevokeApproval
{
	public static Boolean runTestException = false;
	
	private class CustomException extends Exception{}
	
	private Z_RichiestaDilazione__c richiestaDilazione;
	
	
	public VFC_DilazionePagamentoRevokeApproval(ApexPages.StandardController controller)
	{
		richiestaDilazione = (Z_RichiestaDilazione__c) controller.getRecord();
		System.debug('VFC_DilazionePagamentoRevokeApproval()::richiestaDilazione.Id: ' + richiestaDilazione.Id);
	}
	
	public PageReference onOpenActionHandler()
	{
		System.debug('VFC_DilazionePagamentoRevokeApproval::onOpenActionHandler: #start');
		System.debug('VFC_DilazionePagamentoRevokeApproval::onOpenActionHandler::richiestaDilazione.Id: ' + richiestaDilazione.Id);
		String responseJson;
		try {
			responseJson = ApprovalProcessRejector.rejectApproval(richiestaDilazione.Id);
			if (runTestException)
				throw new CustomException('testException');
		}
		catch (Exception ex) {
			ApexPages.addMessage(new ApexPages.message(
				ApexPages.severity.FATAL,
				'Errore: ' + ex.getMessage() + '\n' + ex.getStackTraceString()));
			return null;
		}
		ApprovalProcessRejector.WRP_RejectApprovalResponse rejectApprovalResponse
			= (ApprovalProcessRejector.WRP_RejectApprovalResponse) JSON.deserialize(responseJson, ApprovalProcessRejector.WRP_RejectApprovalResponse.class);
		if (rejectApprovalResponse.resultCode != ApprovalProcessRejector.RESULTCODE_OK){
			ApexPages.addMessage(new ApexPages.message(
				ApexPages.severity.FATAL,
				'Errore: ' + rejectApprovalResponse.errorMessage));
			return null;
		}
		PageReference detailPage = new PageReference('/' + richiestaDilazione.Id);
		return detailPage;
	}

}