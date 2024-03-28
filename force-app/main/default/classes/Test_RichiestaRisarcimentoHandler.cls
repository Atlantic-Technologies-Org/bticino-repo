/**
 * Created by ftrapani on 30/01/2020.
 */
@IsTest
private class Test_RichiestaRisarcimentoHandler {

    @testSetup
    static void dataCreator(){
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c = 'MM_ORDER';
        co.Z_Ultimo_Utilizzato__c = 1;
        insert co;
        Utility__c ut = Utility__c.getInstance();
        ut.Z_MDC_MM_OrOb__c = 'MM_ORDER';
        insert ut;
        Z_Segnalazioni_Mercato__c sm = new Z_Segnalazioni_Mercato__c();
        sm.Z_SM_Stato__c = Cost.SM_STATO_ASSEGN_STC;
        sm.RecordTypeId = [select Id from RecordType where developerName = :Util_Segnalazioni.RECORD_TYPE_MM_STC limit 1].Id;
        sm.Z_MM_RagSoc_UteFin__c = 'XXX';
        sm.Z_MM_Prop__c= 'name test';
        sm.Z_MM_Indirizzo_Prop__c = 'via milano';
        sm.Z_MM_Tel_Prop__c = '02123456';
        sm.Z_MM_Email_Prop__c = 'email@email.it';
        sm.Z_MM_Cap_Prop__c = '00100';
        sm.Z_MM_Localita_Prop__c= 'milano';
        sm.Z_MM_ProvProp__c = 'mi';

        insert sm;

        Id recordTypeImpianto = Schema.SObjectType.Z_ImpCritico__c.getRecordTypeInfosByDeveloperName().get('Z_ImpCri').getRecordTypeId();
        Z_ImpCritico__c impianto = new Z_ImpCritico__c();
        impianto.RecordTypeId = recordTypeImpianto;
        impianto.Z_NSegn__c = sm.Id;
        insert impianto;
    }
    @IsTest
    static void testBehavior() {

        List<Z_Segnalazioni_Mercato__c> smList = [SELECT Id FROM Z_Segnalazioni_Mercato__c WHERE Z_MM_RagSoc_UteFin__c = 'XXX'];

        Z_RichiestaRisarcimento__c rr = new Z_RichiestaRisarcimento__c();
        rr.Z_Segn__c = smList[0].Id;
        rr.Z_DescrAccaduto__c = 'run test!';
        rr.Z_DataAttImp_Inst__c = 'runrunrun!';
        rr.Z_TotArtInst__c = 5;
        insert rr;
        rr.Z_Stato__c = 'Gestita';
        update rr;
        delete rr;
    }
}