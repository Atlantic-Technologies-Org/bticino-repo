/**
 * @Created  08/06/2017 vromanov@atlantic-technologies.com
 * @Description test class for ApprovalProcessRejector
 */
@IsTest
private class Test_ApprovalProcessRejector
{
	@IsTest static void testReachCoverage()
	{
		WFCAFGUtilities.stop = true;
		Account accountRecord = TestMethod_Data.createSimpleAccountInsertRequiredObjects();
		insert accountRecord;
		Z_Codice_Cliente_Bic_Esic__c codiceDestinazioneCliente = TestMethod_Data.createCodiceClienteBicEsic(accountRecord);
		insert codiceDestinazioneCliente;
		Z_RichiestaDilazione__c dilazioneRecord = TestMethod_Data.createRichiestaDilazione(accountRecord,codiceDestinazioneCliente);
		insert dilazioneRecord;
		ApprovalProcessRejector.isRecordSubmittedForApproval(dilazioneRecord.Id);
		ApprovalProcessRejector.rejectApproval(dilazioneRecord.Id);
		submitRecordForApproval(dilazioneRecord);
		ApprovalProcessRejector.rejectApproval(dilazioneRecord.Id);
	}
	
	private static void submitRecordForApproval(Sobject sobjRecord)
	{
		Approval.ProcessSubmitRequest req1 = new Approval.ProcessSubmitRequest();
		req1.setComments('Submitting request for approval automatically using Trigger');
		req1.setObjectId(sobjRecord.id);
		req1.setNextApproverIds(new Id[]{UserInfo.getUserId()});
		Approval.ProcessResult result = Approval.process(req1);
	}
	
}