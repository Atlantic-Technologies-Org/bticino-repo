/**
 * Created by lsenesi on 4/17/2019.
 */

@IsTest
private class Test_SelezionaImpiantoCritico {

    static testMethod void testBehavior() {
        Z_Intervento__c modulo = [SELECT Id FROM Z_Intervento__c LIMIT 1];
        Z_ImpCritico__c impianto = [SELECT Id FROM Z_ImpCritico__c LIMIT 1];
        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(modulo);
        SelezionaImpiantoCriticoCtrl ctrl = new SelezionaImpiantoCriticoCtrl(stdCtrl);
        ctrl.search();
        ctrl.selectedValue = impianto.Id;
        ctrl.substituteImpCrit();
    }

    @TestSetup
    static void generateData(){
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Nazione__c nazione = TestMethod_Data.createNazione();
        insert nazione;

        Z_Codice_Oggetto__c codOgg = TestMethod_Data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        Server__c servCS = TestMethod_Data.createServerCS();
        insert servCS;

        TestMethod_Data.createCampaignCustomSetting();

        Utility__c utCS = TestMethod_Data.createUtilityCS();
        insert utCS;

        DefaultCAT__c dc = TestMethod_Data.createDefCatCS();
        insert dc;

        Account accCAT = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        accCAT.Z_Macrocategoria__c = Cost.MACROCAT_IQ;
        accCAT.Z_Descrizione_Nazione__c = nazione.Id;
        insert accCAT;

        Contact conCAT  = TestMethod_Data.creaContact();
        conCAT.Z_MacroCat__c = accCAT.Z_MacroCat__c;
        conCAT.AccountId = accCAT.Id;
        insert conCAT;

        Profile profCAT = Test_CreazioneIntervento.getProfileResponsabile_CAT();

        User us = TestMethod_Data.createUser();
        us.Z_CAT_Titolare__c = true;
        us.ProfileId = profCAT.Id;
        us.ContactId = conCAT.Id;

        System.runAs(us) {
            Id recordTypeModulo = Schema.SObjectType.Z_Intervento__c.getRecordTypeInfosByDeveloperName().get('UPS_Primetech').getRecordTypeId();
            Z_Intervento__c moduloIntervento = Test_CreazioneIntervento.creaIntervento();
            moduloIntervento.Z_Installatore__c = accCAT.Id;
            moduloIntervento.Z_Stato__c = Cost.ModInt_STAGE_BOZZA;
            moduloIntervento.Z_InstCapace__c = 'Si';
            moduloIntervento.RecordTypeId = recordTypeModulo;
            insert moduloIntervento;

            Id recordTypeImpianto = Schema.SObjectType.Z_ImpCritico__c.getRecordTypeInfosByDeveloperName().get('Z_ImpCri').getRecordTypeId();
            Z_ImpCritico__c impCritico = createImpiantoCritico(recordTypeImpianto);
            insert impCritico;
        }
    }

    private static Z_ImpCritico__c createImpiantoCritico(Id recordTypeId){
        Z_ImpCritico__c impianto = new Z_ImpCritico__c();
        impianto.RecordTypeId = recordTypeId;
        return impianto;
    }
}