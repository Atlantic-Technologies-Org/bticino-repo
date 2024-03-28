/**
 * Created by avarvaro on 26-Feb-20.
 * Covers: NewAccordoPannelloCartello_ApexCtrl
 */
@IsTest
private class Test_NewAccordoPannelloCartello {

    @IsTest
    static void isActionAllowed_OkTest() {
        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Nazione__c nazione = TestMethod_Data.createNazione();
        insert nazione;

        Z_Codice_Oggetto__c codOgg = TestMethod_Data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        insert acc;

        //Creazione Project
        Z_Progetto__c projObj = TestMethod_Data.createBando(acc);
        insert projObj;

        Z_AccordoMHR__c mhrAccordo = TestMethod_Data.createAccordoImmobiliare(projObj.Id);
        mhrAccordo.Z_Stato__c='Acquisito';
        insert mhrAccordo;

        NewAccordoPannelloCartello_ApexCtrl.isActionAllowed(projObj.Id);
    }

    @IsTest
    static void increaseCoverage() {
        NewAccordoPannelloCartello_ApexCtrl.getFieldLabels();
        NewAccordoPannelloCartello_ApexCtrl.getAvailablesRecordTypes();
    }

    @IsTest
    static void saveNewAccordo_OkTest() {
        Z_RichiestaAllestimento__c newAllestimReq = new Z_RichiestaAllestimento__c();
        NewAccordoPannelloCartello_ApexCtrl.saveNewAccordo(JSON.serialize(newAllestimReq));
    }

}