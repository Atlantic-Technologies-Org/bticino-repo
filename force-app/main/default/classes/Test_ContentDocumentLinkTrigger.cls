@isTest
public class Test_ContentDocumentLinkTrigger
{

    @isTest
    public static void testCreateMailwithAttachment()
    {
        // Create Account
        //Account acc = TestMethod_Data.createAccount();
        //insert acc;
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;

        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;

        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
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
        
        Date dtFuture=Date.today();
        dtFuture=dtFuture.addDays(2);
        
        List<Opportunity> listOppty= new List <Opportunity>();
        List<Z_Righe_MDN__c> listRighe= new List <Z_Righe_MDN__c>();
        
        //11/02/2016:ABorsani:unificazione modalità creazione trattativa
        Opportunity oppty01 = TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_01, Cost.STAGE_NAME_BOZZA, Cost.CANALE_SELLIN, Cost.FAMIGLIA, Cost.MR01);
        oppty01.AccountId = acc.Id;
        oppty01.Z_Val_Year_Dal__c=String.valueOf(dtFuture.year());
        oppty01.Z_Val_Year_Al__c=String.valueOf(dtFuture.year());
        oppty01.Z_Val_Month_Dal__c='01';
        oppty01.Z_Val_Month_Al__c='12';
        oppty01.CloseDate=dtFuture;
        oppty01.Z_Fatturato_Target__c = 1000;
        oppty01.z_Flag_OneShot__c= false;
        oppty01.Z_Sede_Invio_Materiale_Omaggio__c=acc.Id;
        oppty01.Z_InsFattCompl__c = false;
        oppty01.Z_scostamento1_sup__c = true;
        oppty01.Z_Approv_scost1__c = false;
        oppty01.Z_Last_Per_Scost__c = 0;
        oppty01.Z_Tipo_MDN__c = 'mio tipo MDN';
        oppty01.StageName = 'Qualifica';
        oppty01.Stato__c = 'Vendita';
        insert oppty01;

        // Create EmailMessage
        EmailMessage email = new EmailMessage();
        email.toAddress = 'test@mailer.org';
        email.RelatedToId = oppty01.Id;
        email.TextBody = 'Plain Text Body';
        email.subject = 'Subject';
        email.MessageDate = system.now();
        insert email;

        // Create the Document
        Test.startTest();
        ContentVersion conVer = new ContentVersion();
        conVer.ContentLocation = 'S';
        conVer.PathOnClient = 'Test_Document.txt';
        conVer.Title = 'Test_Document.txt';
        conVer.VersionData = Blob.valueOf('test');
        insert conVer;           
        Id conDoc = [SELECT ContentDocumentId FROM ContentVersion WHERE Id =:conVer.Id].ContentDocumentId;
        ContentDocumentLink cDe = new ContentDocumentLink();
        cDe.ContentDocumentId = conDoc;
        cDe.LinkedEntityId = email.Id;
        //cDe.LinkedEntityId = oppty01.Id;
        cDe.ShareType = 'V';
        cDe.Visibility = 'AllUsers';
        insert cDe;
    }


    @IsTest
    public static void uploadNewFile(){

        ContentVersion contentVersion = new ContentVersion(
                Title = 'Image4545',
                PathOnClient = 'Image4545.jpg',
                VersionData = Blob.valueOf('Test Content'),
                IsMajorVersion = true
        );
        insert contentVersion;

        List<ContentDocument> documents = [SELECT Id, Title,LatestPublishedVersionId FROM ContentDocument];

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

        ContentDocumentLink cdl = New ContentDocumentLink();
        cdl.LinkedEntityId = [SELECT Id FROM Z_Banca_Cliente_Fatturabile__c].Id;
        cdl.ContentDocumentId =(Id) documents[0].Id;
        cdl.shareType = 'V';
        insert cdl;
    }
}