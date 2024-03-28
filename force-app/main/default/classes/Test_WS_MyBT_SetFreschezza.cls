@isTest
private class Test_WS_MyBT_SetFreschezza {

    /*
    * Classe test del Test_WS_MyBT_SetFreschezza
    */
    static testMethod void Test_WS_MyBT_SetFreschezza() {

        Z_CAP__c cap    = TestMethod_Data.createCAP();
        insert cap;
        
        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;
        
        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
        
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        insert acc;

        Test.startTest();
        
        //Chiamata Con CampaingMember Esistente e Imposto da Invitato a Iscrizione
        //datetime data_ora = datatime.now();
        
        WS_MyBT_SetFreschezza.Response resp = WS_MyBT_SetFreschezza.UpdFreschezza (acc.id);
        
        Test.stopTest();

    }
}