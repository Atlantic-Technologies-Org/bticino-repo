/**
 * Created by avarvaro on 13-Mar-20.
 * Test Class: Test_DispositivoCloseReq_ApexController
 */
public with sharing class DispositivoCloseReq_ApexController {

    //Richiesta Dispositivi Utils
    private static final String REQ_STATUS_IN_LAVORAZIONE = 'In lavorazione';
    private static final String REQ_STATUS_CHIUSA = 'Chiusa';
    private static final String TASK_STATUS_COMPLETATA = 'Completata';
    private static final String REQ_PANNELLO_RT_DEVNAME = 'Accordo_Pannello';
    private static final String REQ_CARTELLO_RT_DEVNAME = 'Accordo_Cartello';
    private static final String REQ_PANNELLO_RO_RT_DEVNAME = 'Accordo_Pannello_ReadOnly';
    private static final String REQ_CARTELLO_RO_RT_DEVNAME = 'Accordo_Cartello_ReadOnly';

    /**
     * Action Allowed only if:
     *  - The Current Status is "In Lavorazione"
     *  - Every Task opened as Request Child is Closed
     *
     * @param reqId is the Id of the Current Richiesta Dispositivo
     */
    @AuraEnabled
    public static void isActionAllowed(String reqId) {
        //Retrieve Request Info
        List<Z_RichiestaAllestimento__c> reqList = [SELECT Id, Name, Z_Stato__c, (SELECT Id, Status FROM Tasks) FROM Z_RichiestaAllestimento__c WHERE Id = :reqId];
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
        if (currReq.Z_Stato__c != REQ_STATUS_IN_LAVORAZIONE) {
            throw new AuraHandledException(Label.Error_WrongReqClosingStatus);
        }

        //Closed Tasks Check
        Boolean isClosed = true;
        for (Task currTask : currReq.Tasks) {
            if (currTask.Status != TASK_STATUS_COMPLETATA) {
                isClosed = false;
            }
        }
        if (!isClosed) {
            throw new AuraHandledException(Label.Error_NoClosedTaskError);
        }
    }

    /**
     * Method that change the Request Status to Closed, and set the ReadOnly RecordType on it
     *
     * @param reqId is the Id of the Current Richiesta Dispositivo
     * @return the Current Richiesta Dispositivo Id
     */
    @AuraEnabled
    public static String closeRequestApex(String reqId) {
        String recordId;
        Savepoint sPoint = Database.setSavepoint();
        try {
            //Retrieve Request Info
            List<Z_RichiestaAllestimento__c> reqList = [SELECT Id, Name, RecordType.DeveloperName FROM Z_RichiestaAllestimento__c WHERE Id = :reqId];
            if (reqList.isEmpty()) {
                throw new AuraHandledException(Label.ErrorWhileRetrievingDispositivoReq);
            }
            Z_RichiestaAllestimento__c currReq = reqList[0];

            //Retrieving the new ReadOnly RecordType
            String readOnlyRt = (currReq.RecordType.DeveloperName == REQ_PANNELLO_RT_DEVNAME) ? REQ_PANNELLO_RO_RT_DEVNAME :
                    (currReq.RecordType.DeveloperName == REQ_CARTELLO_RT_DEVNAME) ? REQ_CARTELLO_RO_RT_DEVNAME : null;

            Z_RichiestaAllestimento__c newReq = new Z_RichiestaAllestimento__c(
                    Id = currReq.Id,
                    Z_Stato__c = REQ_STATUS_CHIUSA,
                    RecordTypeId = Schema.SObjectType.Z_RichiestaAllestimento__c.getRecordTypeInfosByDeveloperName().get(readOnlyRt).getRecordTypeId()
            );
            update newReq;
            recordId = currReq.Id;
        } catch (Exception e) {
            System.debug('*****DispositivoCloseReq_ApexController - closeRequestApex - Exception Message:\n' + e.getMessage() + '\nStackTrace:\n' + e.getStackTraceString());
            Database.rollback(sPoint);
            String msg2Show = Label.Error_ErrorWhileDeviceReqClosing + ': <br/>' + e.getMessage();
            throw new AuraHandledException(msg2Show);
        }
        return recordId;
    }

}