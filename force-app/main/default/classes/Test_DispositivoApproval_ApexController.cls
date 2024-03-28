/**
 * Created by avarvaro on 05-Mar-20.
 * Covers: DispositivoApproval_ApexController
 */
@IsTest
private class Test_DispositivoApproval_ApexController {

    @IsTest
    static void isActionAllowed_OkTest() {
        Z_RichiestaAllestimento__c newAllestimReq = new Z_RichiestaAllestimento__c(
                RecordTypeId = Schema.SObjectType.Z_RichiestaAllestimento__c.getRecordTypeInfosByDeveloperName().get('Accordo_Cartello').getRecordTypeId(),
                Z_Stato__c = 'Nuova',
                Cliente_Informato_di_Tasse_a_Suo_Carico__c = 'Si'
        );
        String newReqId = NewAccordoPannelloCartello_ApexCtrl.saveNewAccordo(JSON.serialize(newAllestimReq));
        DispositivoApproval_ApexController.isActionAllowed(newReqId);
    }

    @IsTest
    static void approvalFromApex_OkTest() {
        Z_RichiestaAllestimento__c newAllestimReq = new Z_RichiestaAllestimento__c(
                RecordTypeId = Schema.SObjectType.Z_RichiestaAllestimento__c.getRecordTypeInfosByDeveloperName().get('Accordo_Cartello').getRecordTypeId(),
                Z_Stato__c = 'Nuova',
                Cliente_Informato_di_Tasse_a_Suo_Carico__c = 'Si'
        );
        String newReqId = NewAccordoPannelloCartello_ApexCtrl.saveNewAccordo(JSON.serialize(newAllestimReq));
        DispositivoApproval_ApexController.approvalFromApex(newReqId);
    }

    @IsTest
    static void increaseCoverage() {
        //Approval Test with Error
        try {
            DispositivoApproval_ApexController.approvalFromApex(null);
        } catch (Exception e) {
            System.debug('##### Test_DispositivoApproval_ApexController - increaseCoverage : Approval Test with Error - Exception:\n' + e.getMessage());
        }

        //IsAllowed Status Error
        Z_RichiestaAllestimento__c newAllestimReq = new Z_RichiestaAllestimento__c(
                RecordTypeId = Schema.SObjectType.Z_RichiestaAllestimento__c.getRecordTypeInfosByDeveloperName().get('Accordo_Cartello').getRecordTypeId(),
                Cliente_Informato_di_Tasse_a_Suo_Carico__c = 'No'
        );
        String newReqId = NewAccordoPannelloCartello_ApexCtrl.saveNewAccordo(JSON.serialize(newAllestimReq));
        try {
            DispositivoApproval_ApexController.isActionAllowed(newReqId);
        } catch (Exception e) {
            System.debug('##### Test_DispositivoApproval_ApexController - increaseCoverage : IsAllowed Status Error - Exception:\n' + e.getMessage());
        }

        //IsAllowed Customer Informed Error
        Z_RichiestaAllestimento__c currReq = new Z_RichiestaAllestimento__c(
                Id = newReqId,
                Z_Stato__c = 'Nuova'
        );
        update currReq;
        try {
            DispositivoApproval_ApexController.isActionAllowed(currReq.Id);
        } catch (Exception e) {
            System.debug('##### Test_DispositivoApproval_ApexController - increaseCoverage : IsAllowed Customer Informed Error - Exception:\n' + e.getMessage());
        }
    }

}