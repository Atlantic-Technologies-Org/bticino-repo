/**
 * Created by avarvaro on 05-Mar-20.
 * Test Class: Test_DispositivoApproval_ApexController
 */
public with sharing class DispositivoApproval_ApexController {

    //Richiesta Dispositivi Utils
    private static final String REQ_STATUS_NEW = 'Nuova';
    private static final String REQ_PANNELLO_RT_DEVNAME = 'Accordo_Pannello';
    private static final String REQ_CARTELLO_RT_DEVNAME = 'Accordo_Cartello';
    private static final String YES_PICKLIST_VALUE = 'Si';
    private static final String NO_PICKLIST_VALUE = 'No';
    private static final Integer PANNELLO_MANDATORY_FILE_NUM = 0;
    private static final Integer CARTELLO_MANDATORY_FILE_NUM = 1;


    /**
     * Action Allowed only if:
     *  - Request Status is "REQ_STATUS_NEW"
     *  - The Customer has been notified of fees in case of Cartello Request
     *
     *  From 11/03/2020 this point is no more active
     *  - The Request has the correct number of mandatory Files attached (If Logo value is "Si" the number of mandatory Files increases by one)
     *
     * @param reqId is the Id of the Current Richiesta Dispositivo
     */
    @AuraEnabled
    public static void isActionAllowed(String reqId) {
        //Retrieve Request Info
        List<Z_RichiestaAllestimento__c> reqList = [SELECT Id, Name, Z_Stato__c, RecordType.DeveloperName, Cliente_Informato_di_Tasse_a_Suo_Carico__c, Logo__c,
                                                        (SELECT Id, ContentDocument.Title FROM ContentDocumentLinks)
                                                    FROM Z_RichiestaAllestimento__c WHERE Id = :reqId];
        if (reqList.isEmpty()) {
            throw new AuraHandledException(Label.ErrorWhileRetrievingDispositivoReq);
        }
        Z_RichiestaAllestimento__c currReq = reqList[0];

        //Check if User has Edit Access on the record
        List<UserRecordAccess> permissionsList = [  SELECT RecordId, HasEditAccess FROM UserRecordAccess
        WHERE UserId = :UserInfo.getUserId() AND RecordId = :reqId ];
        if (permissionsList.isEmpty() || !permissionsList[0].HasEditAccess) {
            throw new AuraHandledException(Label.Error_NoPermissionForSendToApproval);
        }

        //Status Check
        if (currReq.Z_Stato__c != REQ_STATUS_NEW) {
            throw new AuraHandledException(Label.Error_WrongReqApprovalStatus);
        }

        //Customer Fees Check
        if (currReq.RecordType.DeveloperName == REQ_CARTELLO_RT_DEVNAME && currReq.Cliente_Informato_di_Tasse_a_Suo_Carico__c != YES_PICKLIST_VALUE) {
            throw new AuraHandledException(Label.Error_CustomerNotNotifiedAboutFees);
        }

        //Files Attached Check      11/03/2020 - Commented because no more Mandatory
        /*
        Integer mandatoryFilesNumber = getMandatoryFilesNumber(currReq.RecordType.DeveloperName, currReq.Logo__c);
        if (currReq.ContentDocumentLinks.size() < mandatoryFilesNumber) {
            throw new AuraHandledException(Label.Error_NotEnoughFilesAttachedToDeviceReq);
        }
        */
    }
/*  11/03/2020 - Commented because no more Mandatory
    private static Integer getMandatoryFilesNumber(String rtDevName, String logo) {
        Integer startingMandatoryNumb = (rtDevName == REQ_CARTELLO_RT_DEVNAME) ? CARTELLO_MANDATORY_FILE_NUM :
                (rtDevName == REQ_PANNELLO_RT_DEVNAME) ? PANNELLO_MANDATORY_FILE_NUM : 0;
        return (logo == NO_PICKLIST_VALUE) ? startingMandatoryNumb : startingMandatoryNumb + 1;
    }
*/

    /**
     * Method that calls the Approval Process on the current Richiesta Dispositivo
     *
     * @param reqId is the Id of the Current Richiesta Dispositivo
     * @return the Current Richiesta Dispositivo Id
     */
    @AuraEnabled
    public static String approvalFromApex(String reqId) {
        String recordId;
        Savepoint sPoint = Database.setSavepoint();
        try {
            Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
            req.setObjectId(reqId);
            Approval.process(req);
            recordId = reqId;
        } catch (Exception e) {
            System.debug('*****DispositivoApproval_ApexController - approvalFromApex - Exception Message:\n' + e.getMessage() + '\nStackTrace:\n' + e.getStackTraceString());
            Database.rollback(sPoint);
            String msg2Show = Label.Error_ErrorWhileDeviceReqSendToApproval + ': <br/>' + e.getMessage();
            throw new AuraHandledException(msg2Show);
        }
        return recordId;
    }

}