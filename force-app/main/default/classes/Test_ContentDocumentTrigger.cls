/**
 * Created by Antonio Presti  on 20/03/2020.
 */
@IsTest
public with sharing class Test_ContentDocumentTrigger {

    @TestSetup
    static void setup(){
        ContentVersion contentVersion = new ContentVersion(
                Title = 'Image4545',
                PathOnClient = 'Image4545.jpg',
                VersionData = Blob.valueOf('Test Content'),
                IsMajorVersion = true
        );
        insert contentVersion;

        Z_Nazione__c nazione1 = new Z_Nazione__c();
        nazione1.Z_Codice__c = 'IT';
        insert nazione1;

        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione1.Id;
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '00182541005';
        acc.Z_Codice_Fiscale__c = '';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_Macrocategoria__c = 'ST';
        acc.Z_Tipo_Variazione_in_WEA__c = 'Banca Rimborso';
        insert acc;

        Z_Banca_Cliente_Fatturabile__c bcf = new Z_Banca_Cliente_Fatturabile__c();
        bcf.Z_Operazione__c = 'Nuova Banca';
        bcf.Z_IBAN__c = 'IT12L1234512345123456789012';
        bcf.Z_Account__c = acc.Id;
        bcf.Tipo_Banca__c='Rimborso';
        bcf.Note_CallBack__c ='Test';
        insert bcf;
    }

    @IsTest
    public static void deleteFile(){

        List<ContentDocument> documents = [SELECT Id, Title,LatestPublishedVersionId FROM ContentDocument];

        ContentDocumentLink cdl = New ContentDocumentLink();
        cdl.LinkedEntityId = [SELECT Id FROM Z_Banca_Cliente_Fatturabile__c].Id;
        cdl.ContentDocumentId =(Id) documents[0].Id;
        cdl.shareType = 'V';
        insert cdl;

        delete documents;
    }

}