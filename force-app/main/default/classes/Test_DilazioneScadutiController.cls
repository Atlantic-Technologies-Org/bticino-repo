/**
 * Created by lsenesi on 2/26/2019.
 */

@IsTest
private class Test_DilazioneScadutiController {
    @IsTest
    static void testBehavior() {
        Test.setMock(HttpCalloutMock.class, new VFC_DilazionePagamentoWSMock());
        Account accountRecord = getAccount();
        Z_Codice_Cliente_Bic_Esic__c codiceDestinazioneCliente = TestMethod_Data.createCodiceClienteBicEsic(accountRecord);
        insert codiceDestinazioneCliente;
        Test.startTest();
        DilazioneScadutiController.isMacrocategoriaAvailable(accountRecord.Id);
        List<DilazioneScadutiController.WrapperCodice> lista = DilazioneScadutiController.listCodici(accountRecord.Id);
        System.debug('###LISTA ' + lista);
        System.assert(!lista.isEmpty());
        System.assertEquals(codiceDestinazioneCliente.Z_Codice_Cliente_Esic__c, lista.get(0).codice);
        Test.stopTest();
    }

    private static Account getAccount(){
        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;

        List<Z_Codice_Oggetto__c> listCodOgg = new List<Z_Codice_Oggetto__c>();

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        listCodOgg.add(codOgg);

        //Creazione codice oggetto per codice cliente bic eSic
        listCodOgg.add(TestMethod_data.createCodiceOggetto(CodiceClienteBicEsic.codOggName, 0));

        insert listCodOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert acc;
        return acc;
    }
}