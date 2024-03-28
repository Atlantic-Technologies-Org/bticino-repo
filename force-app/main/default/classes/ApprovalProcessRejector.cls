/**
 * @Created 08/06/2017 vromanov@atlantic-technologies.com
 * @Description Provides dunctionality to Revoke approval process by rejecting it manually.
 *              Exposes a webservice to be called from javascript button.
 * @TestClass Test_ApprovalProcessRejector
 *
 */

global class ApprovalProcessRejector
{
	public static final String RESULTCODE_OK = 'OK';
	public static final String RESULTCODE_KO = 'KO';
	
	public class WRP_RejectApprovalResponse{
		public String resultCode;
		public String errorMessage;
	}
	
	webservice static String rejectApproval(Id recordId)
	{
		WRP_RejectApprovalResponse responseWrapper = new WRP_RejectApprovalResponse();
		if (!isRecordSubmittedForApproval(recordId)){
			responseWrapper.resultCode = RESULTCODE_KO;
			responseWrapper.errorMessage = 'Record non e\' sottomessa per l\'approvazione.';
			return JSON.serialize(responseWrapper);
		}
		Approval.ProcessWorkitemRequest approvalRequest = new Approval.ProcessWorkitemRequest();
		approvalRequest.setComments('Chiusura anticipata del processo d\'approvazione.');
		approvalRequest.setAction('Reject');
		Id workItemId = getWorkItemId(recordId);
		approvalRequest.setWorkitemId(workItemId);
		Approval.ProcessResult result =  Approval.process(approvalRequest);
		if (result.success){
			responseWrapper.resultCode = RESULTCODE_OK;
			return JSON.serialize(responseWrapper);
		}
		else{
			responseWrapper.resultCode = RESULTCODE_KO;
			responseWrapper.errorMessage = 'Failed to close the process.';
			return JSON.serialize(responseWrapper);
		}
		
	}
	
	@TestVisible
	private static Boolean isRecordSubmittedForApproval(Id recordId)
	{
		Id workIdtemId = getWorkItemId(recordId);
		if (workIdtemId==null)
			return false;
		else
			return true;
	}
	
	private static Id getWorkItemId(Id targetObjectId)
	{
		Id retVal = null;
		
		for(ProcessInstanceWorkitem workItem  : [Select wItem.Id from ProcessInstanceWorkitem wItem
		where wItem.ProcessInstance.TargetObjectId =: targetObjectId])
		{
			retVal  =  workItem.Id;
		}
		
		return retVal;
	}
}