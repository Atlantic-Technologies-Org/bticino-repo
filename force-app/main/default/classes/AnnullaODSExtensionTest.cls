/**
 * Created by Gabriele Vitanza on 30/10/2020.
 */

@IsTest
private class AnnullaODSExtensionTest {
    @IsTest
    static void testBehavior() {
        UserPermission__c up = TestMethod_Data.createUserPermissionCS();
        up.Z_AnnullaODS__c = true;
        insert up;

        //Creo il cap, la nazione e il codice oggetto per l'entità ACCOUNT
        Z_CAP__c zipcode = TestMethod_Data.createCAP();
        insert zipcode;

        Z_Nazione__c nation = TestMethod_Data.createNazione();
        insert nation;

        Z_Codice_Oggetto__c codOgg = TestMethod_Data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        TestMethod_Data.createCampaignCustomSetting();

        //creo Account per creare contact successivamente associato ad esso
        Account acc = TestMethod_Data.createAccountNew(zipcode.Z_Localit__c, zipcode.Name, zipcode.Z_Provincia__c);
        acc.Z_MacroCat__c = Cost.MACROCAT_IQ;
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c = '1234';
        acc.sede_invio_NC__c = true;
        acc.Z_Flag_SedeOmaggio__c = true;
        acc.sede_invio_extrasconto__c = true;
        insert acc;

        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;

        Product2 product2 = TestMethod_Data.createProdotto('test', '123', true);
        insert product2;

        Z_OrdineServizio__c ods = TestMethod_Data.createODS(acc,Cost.ODS_TIPOSERV_UM_RIPARAZ);
        ods.Z_Servizio__c = product2.Id;
        ods.Stato__c = Cost.ODS_PREVENTIVATO;
        insert ods;

        Z_OrdineServizio__c ods1 = TestMethod_Data.createODS(acc,Cost.ODS_TIPOSERV_UM_RIPARAZ);
        ods1.Z_Servizio__c = product2.Id;
        ods1.Stato__c = Cost.ODS_BOZZA;
        insert ods1;

        List<Z_OrdineServizio__c> odsList = new List<Z_OrdineServizio__c>();
        odsList.add(ods);

        ApexPages.StandardSetController controller = new ApexPages.StandardSetController(odsList);
        AnnullaODSExtension annullaODSExtension = new AnnullaODSExtension(controller);
        annullaODSExtension.odsId.add(ods.Id);
        annullaODSExtension.callAnnullaODSMethod();
        annullaODSExtension.odsId.clear();
        annullaODSExtension.callAnnullaODSMethod();
        annullaODSExtension.odsId.add(ods1.Id);
        annullaODSExtension.callAnnullaODSMethod();
    }
}