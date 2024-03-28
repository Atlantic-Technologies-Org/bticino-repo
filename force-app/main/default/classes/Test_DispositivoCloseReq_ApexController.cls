/**
 * Created by avarvaro on 13-Mar-20.
 * Covers: DispositivoCloseReq_ApexController
 */
@IsTest
private class Test_DispositivoCloseReq_ApexController {

    @IsTest
    static void isActionAllowed_NoCloseTaskErrorTest() {  //Accordo_Pannello
        Z_RichiestaAllestimento__c newAllestimReq = new Z_RichiestaAllestimento__c(
                RecordTypeId = Schema.SObjectType.Z_RichiestaAllestimento__c.getRecordTypeInfosByDeveloperName().get('Accordo_Cartello').getRecordTypeId(),
                Z_Stato__c = 'In lavorazione'
        );
        insert newAllestimReq;

        Task currTask = new Task(
                Subject = 'TestTask',
                WhatId = newAllestimReq.Id
        );
        insert currTask;

        try {
            DispositivoCloseReq_ApexController.isActionAllowed(newAllestimReq.Id);
        } catch (Exception e) {
            System.debug('##### Test_DispositivoCloseReq_ApexController - isActionAllowed_NoCloseTaskErrorTest - Exception:\n' + e.getMessage());
        }
    }

    @IsTest
    static void closeRequestApex_OkTest() {
        Z_RichiestaAllestimento__c newAllestimReq = new Z_RichiestaAllestimento__c(
                RecordTypeId = Schema.SObjectType.Z_RichiestaAllestimento__c.getRecordTypeInfosByDeveloperName().get('Accordo_Cartello').getRecordTypeId()
        );
        insert newAllestimReq;
        DispositivoCloseReq_ApexController.closeRequestApex(newAllestimReq.Id);
    }

    @IsTest
    static void increaseCoverage() {
        //Close Request with Errors
        try {
            DispositivoCloseReq_ApexController.closeRequestApex(null);
        } catch (Exception e) {
            System.debug('##### Test_DispositivoCloseReq_ApexController - increaseCoverage : Close Request with Errors - Exception:\n' + e.getMessage());
        }
    }



}