/**
 * Created by dgagliardi on 08/01/2021.
 */
@IsTest
public with sharing class Test_ClonaContratto {

    @TestSetup
    static void generateData(){
        Date dtToday = Date.today();

        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;

        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c = 'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;


        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c = '12345';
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
        insert acc;

        String prodCode = String.valueOf((Math.random()*10000000));
        Product2 prd = TestMethod_Data.createProdotto('prod name', prodCode, true);
        insert prd;

        Z_Modello_UPS__c modUPS = new Z_Modello_UPS__c(Z_Codice_Modello_UPS__c='0C');
        insert modUPS;

        Contract con2 = new Contract();
        con2.Name  = 'Contratto di Test';//+a.Name;
        con2.AccountId           = acc.Id;
        con2.Z_Tipologia__c      = 'UM - Archimod';
        con2.StartDate           = dtToday;
        //con2.Z_Impianto__c       = a.Id;
        con2.Z_Data_Scadenza__c  = dtToday.addDays(90);
        con2.Z_Intervallo_di_Allert__c = '15 giorni';

        con2.AccountId = acc.Id;
        con2.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con2.Z_Prodotto__c = prd.Id;
        con2.Z_Serial_Number_UM__c = 'N120C452998';
        con2.Z_Modello_UPS__c = modUPS.Id;//[Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        con2.Name = 'Contratto per Clonazione';
        con2.StartDate = Date.today();
        con2.Z_Data_Scadenza__c = Date.today() + 90;
        con2.Z_Intervallo_di_Allert__c = '15 giorni';
        insert con2;
        con2.Status = 'Attivato';
        update con2;

        Note n = new Note();
        n.Title = 'xxx';
        n.ParentId = con2.Id;
        insert n;

        ContentVersion cv = new ContentVersion();
        cv.VersionData = Blob.valueOf('test');
        cv.Title = 'yyy';
        cv.FirstPublishLocationId = con2.Id;
        cv.PathOnClient = 'yyy';
        insert cv;

    }

    @IsTest
    static void testClonaContrattoClonazione() {

        Contract con2 = [SELECT Id FROM Contract LIMIT 1];

        Test.startTest();
        PageReference pageRef2 = Page.Clona_Contratto;
        Test.setCurrentPage(pageRef2);
        ApexPages.currentPage().getParameters().put('id', con2.Id);
        ApexPages.currentPage().getParameters().put('op', 'cl');
        ClonaContratto thatCl = new ClonaContratto(new ApexPages.StandardController(new Contract()));
        thatCl.clonazione();
        thatCl.backContratto();
        Test.stopTest();

    }
    @IsTest
    static void testClonaContrattoRinnovo() {

        Contract con2 = [SELECT Id FROM Contract LIMIT 1];

        Test.startTest();
        PageReference pageRef2 = Page.Clona_Contratto;
        Test.setCurrentPage(pageRef2);
        ApexPages.currentPage().getParameters().put('id', con2.Id);
        ApexPages.currentPage().getParameters().put('op', 'ri');
        ClonaContratto thatCl = new ClonaContratto(new ApexPages.StandardController(new Contract()));
        thatCl.clonazione();
        thatCl.backContratto();
        Test.stopTest();


    }

/*
    @IsTest
    static void testClonaContrattoRinnovo1() {

        Account acc = [SELECT Id, Z_MacroCat__c
        FROM Account
        WHERE Name=:accInstName];

        Account accFin = [SELECT Id, Z_MacroCat__c
        FROM Account
        WHERE Name=:accFinName];

        Asset imp   = [SELECT Id, Name, AccountId
        FROM Asset
        WHERE Name = 'IMP prova senza contratto'];

        // Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
        FROM Product2
        WHERE IsActive = TRUE
        LIMIT 1];

        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = true;
        update imp;

        //Creazione modello UPS
        Z_Modello_UPS__c modUPS = creaModelloUPS();
        insert modUPS;

        Test.startTest();

        // *** ClonaContratto ***
        // CLONAZIONE
        // Inserisco un Contratto UM
        Contract con2 = TestMethod_Data.createContrattoInst(imp, 'UM - Archimod');
        con2.AccountId = acc.Id;
        con2.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con2.Z_Prodotto__c = prd.Id;
        con2.Z_Serial_Number_UM__c = 'N120C452998';
        con2.Z_Modello_UPS__c = modUPS.Id;//[Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        con2.Name = 'Contratto per Clonazione';
        con2.StartDate = Date.today();
        con2.Z_Data_Scadenza__c = null;
        con2.Z_Intervallo_di_Allert__c = '15 giorni';
        insert con2;
        con2.Status = 'Attivato';
        con2.Description = 'Test';
        try {
            update con2;
        }catch(Exception e){}

        // Inserisco Note e Allegati
        Note n = new Note();
        n.Title = 'xxx';
        n.ParentId = con2.Id;
        insert n;

        //Attachment att = [Select Id, Body From Attachment limit 1];
        ContentVersion cv = new ContentVersion();
        cv.VersionData = Blob.valueOf('test');
        cv.Title = 'yyy';
        cv.FirstPublishLocationId = con2.Id;
        cv.PathOnClient = 'yyy';
        insert cv;

        // Recupero la pagina
        PageReference pageRef3 = Page.Clona_Contratto;
        Test.setCurrentPage(pageRef3);
        ApexPages.currentPage().getParameters().put('id', con2.Id);
        ApexPages.currentPage().getParameters().put('op', 'ri');
        ClonaContratto thatRi = new ClonaContratto(new ApexPages.StandardController(new Contract()));
        thatRi.clonazione();
        thatRi.backContratto();

        Test.stopTest();

    }

    @IsTest
    static void testClonaContrattoRinnovo2() {

        Account acc = [SELECT Id, Z_MacroCat__c
        FROM Account
        WHERE Name=:accInstName];

        Account accFin = [SELECT Id, Z_MacroCat__c
        FROM Account
        WHERE Name=:accFinName];

        Asset imp   = [SELECT Id, Name, AccountId
        FROM Asset
        WHERE Name = 'IMP prova senza contratto'];

        // Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
        FROM Product2
        WHERE IsActive = TRUE
        LIMIT 1];

        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = true;
        update imp;

        //Creazione modello UPS
        Z_Modello_UPS__c modUPS = creaModelloUPS();
        insert modUPS;

        Test.startTest();

        // *** ClonaContratto ***
        // CLONAZIONE
        // Inserisco un Contratto UM
        Contract con2 = TestMethod_Data.createContrattoInst(imp, 'UM - Archimod');
        con2.AccountId = acc.Id;
        con2.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con2.Z_Prodotto__c = prd.Id;
        con2.Z_Serial_Number_UM__c = 'N120C452998';
        con2.Z_Modello_UPS__c = modUPS.Id;//[Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        con2.Name = null;
        con2.StartDate = Date.today();
        con2.Z_Data_Scadenza__c = Date.today() + 90;
        con2.Z_Intervallo_di_Allert__c = '15 giorni';
        insert con2;
        con2.Status = 'Attivato';
        con2.Description = 'Test';
        try {
            update con2;
        }catch(Exception e){}

        // Inserisco Note e Allegati
        Note n = new Note();
        n.Title = 'xxx';
        n.ParentId = con2.Id;
        insert n;

        //Attachment att = [Select Id, Body From Attachment limit 1];
        ContentVersion cv = new ContentVersion();
        cv.VersionData = Blob.valueOf('test');
        cv.Title = 'yyy';
        cv.FirstPublishLocationId = con2.Id;
        cv.PathOnClient = 'yyy';
        insert cv;

        // Recupero la pagina
        PageReference pageRef3 = Page.Clona_Contratto;
        Test.setCurrentPage(pageRef3);
        ApexPages.currentPage().getParameters().put('id', con2.Id);
        ApexPages.currentPage().getParameters().put('op', 'ri');
        ClonaContratto thatRi = new ClonaContratto(new ApexPages.StandardController(new Contract()));
        thatRi.clonazione();
        thatRi.backContratto();

        Test.stopTest();

    }

    @IsTest
    static void testClonaContrattoRinnovo3() {

        Account acc = [SELECT Id, Z_MacroCat__c
        FROM Account
        WHERE Name=:accInstName];

        Account accFin = [SELECT Id, Z_MacroCat__c
        FROM Account
        WHERE Name=:accFinName];

        Asset imp   = [SELECT Id, Name, AccountId
        FROM Asset
        WHERE Name = 'IMP prova senza contratto'];

        // Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
        FROM Product2
        WHERE IsActive = TRUE
        LIMIT 1];

        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = true;
        update imp;

        //Creazione modello UPS
        Z_Modello_UPS__c modUPS = creaModelloUPS();
        insert modUPS;

        Test.startTest();

        // *** ClonaContratto ***
        // CLONAZIONE
        // Inserisco un Contratto UM
        Contract con2 = TestMethod_Data.createContrattoInst(imp, 'UM - Archimod');
        con2.AccountId = acc.Id;
        con2.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con2.Z_Prodotto__c = prd.Id;
        con2.Z_Serial_Number_UM__c = 'N120C452998';
        con2.Z_Modello_UPS__c = modUPS.Id;//[Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        con2.Name = 'Contratto per Clonazione';
        con2.StartDate = Date.today();
        insert con2;
        con2.Z_Data_Scadenza__c = Date.today() + 90;
        con2.Z_Intervallo_di_Allert__c = null;
        con2.Status = 'Attivato';
        con2.Description = 'Test';
        try {
            update con2;
        }catch(Exception e){}

        // Inserisco Note e Allegati
        Note n = new Note();
        n.Title = 'xxx';
        n.ParentId = con2.Id;
        insert n;

        //Attachment att = [Select Id, Body From Attachment limit 1];
        ContentVersion cv = new ContentVersion();
        cv.VersionData = Blob.valueOf('test');
        cv.Title = 'yyy';
        cv.FirstPublishLocationId = con2.Id;
        cv.PathOnClient = 'yyy';
        insert cv;

        // Recupero la pagina
        PageReference pageRef3 = Page.Clona_Contratto;
        Test.setCurrentPage(pageRef3);
        ApexPages.currentPage().getParameters().put('id', con2.Id);
        ApexPages.currentPage().getParameters().put('op', 'ri');
        ClonaContratto thatRi = new ClonaContratto(new ApexPages.StandardController(new Contract()));
        thatRi.clonazione();
        thatRi.backContratto();

        Test.stopTest();

    }


    @IsTest
    static void testClonaContrattoRinnovo4() {

        Account acc = [SELECT Id, Z_MacroCat__c
        FROM Account
        WHERE Name=:accInstName];

        Account accFin = [SELECT Id, Z_MacroCat__c
        FROM Account
        WHERE Name=:accFinName];

        Asset imp   = [SELECT Id, Name, AccountId
        FROM Asset
        WHERE Name = 'IMP prova senza contratto'];

        // Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
        FROM Product2
        WHERE IsActive = TRUE
        LIMIT 1];

        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = true;
        update imp;

        //Creazione modello UPS
        Z_Modello_UPS__c modUPS = creaModelloUPS();
        insert modUPS;

        Test.startTest();

        // *** ClonaContratto ***
        // CLONAZIONE
        // Inserisco un Contratto UM
        Contract con2 = TestMethod_Data.createContrattoInst(imp, 'UM - Archimod');
        con2.AccountId = acc.Id;
        con2.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con2.Z_Serial_Number_UM__c = 'N120C452998';
        con2.Z_Modello_UPS__c = modUPS.Id;//[Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        con2.Name = 'Contratto per Clonazione';
        con2.StartDate = Date.today();
        con2.Z_Data_Scadenza__c = Date.today() + 90;
        con2.Z_Intervallo_di_Allert__c = '15 giorni';
        insert con2;
        con2.Status = 'Attivato';
        con2.Description = 'Test';
        try {
            update con2;
        }catch(Exception e){}

        // Inserisco Note e Allegati
        Note n = new Note();
        n.Title = 'xxx';
        n.ParentId = con2.Id;
        insert n;

        //Attachment att = [Select Id, Body From Attachment limit 1];
        ContentVersion cv = new ContentVersion();
        cv.VersionData = Blob.valueOf('test');
        cv.Title = 'yyy';
        cv.FirstPublishLocationId = con2.Id;
        cv.PathOnClient = 'yyy';
        insert cv;

        // Recupero la pagina
        PageReference pageRef3 = Page.Clona_Contratto;
        Test.setCurrentPage(pageRef3);
        ApexPages.currentPage().getParameters().put('id', con2.Id);
        ApexPages.currentPage().getParameters().put('op', 'ri');
        ClonaContratto thatRi = new ClonaContratto(new ApexPages.StandardController(new Contract()));
        thatRi.clonazione();
        thatRi.backContratto();

        Test.stopTest();

    }

    @IsTest
    static void testClonaContrattoRinnovo5() {

        Account acc = [SELECT Id, Z_MacroCat__c
        FROM Account
        WHERE Name=:accInstName];

        Account accFin = [SELECT Id, Z_MacroCat__c
        FROM Account
        WHERE Name=:accFinName];

        Asset imp   = [SELECT Id, Name, AccountId
        FROM Asset
        WHERE Name = 'IMP prova senza contratto'];

        // Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
        FROM Product2
        WHERE IsActive = TRUE
        LIMIT 1];

        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = true;
        update imp;

        //Creazione modello UPS
        Z_Modello_UPS__c modUPS = creaModelloUPS();
        insert modUPS;

        Test.startTest();

        // *** ClonaContratto ***
        // CLONAZIONE
        // Inserisco un Contratto UM
        Contract con2 = TestMethod_Data.createContrattoInst(imp, 'UM - Archimod');
        con2.AccountId = acc.Id;
        con2.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con2.Z_Serial_Number_UM__c = 'N120C452998';
        con2.Z_Modello_UPS__c = modUPS.Id;//[Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        con2.Name = 'Contratto per Clonazione';
        con2.StartDate = null;
        con2.Z_Data_Scadenza__c = Date.today() + 90;
        con2.Z_Intervallo_di_Allert__c = '15 giorni';
        insert con2;
        con2.Status = 'Attivato';
        con2.Description = 'Test';
        try {
            update con2;
        }catch(Exception e){}

        // Inserisco Note e Allegati
        Note n = new Note();
        n.Title = 'xxx';
        n.ParentId = con2.Id;
        insert n;

        //Attachment att = [Select Id, Body From Attachment limit 1];
        ContentVersion cv = new ContentVersion();
        cv.VersionData = Blob.valueOf('test');
        cv.Title = 'yyy';
        cv.FirstPublishLocationId = con2.Id;
        cv.PathOnClient = 'yyy';
        insert cv;

        // Recupero la pagina
        PageReference pageRef3 = Page.Clona_Contratto;
        Test.setCurrentPage(pageRef3);
        ApexPages.currentPage().getParameters().put('id', con2.Id);
        ApexPages.currentPage().getParameters().put('op', 'ri');
        ClonaContratto thatRi = new ClonaContratto(new ApexPages.StandardController(new Contract()));
        thatRi.clonazione();
        thatRi.backContratto();

        Test.stopTest();

    }

    @IsTest
    static void testClonaContrattoRinnovo6() {

        Account acc = [SELECT Id, Z_MacroCat__c
        FROM Account
        WHERE Name=:accInstName];

        Account accFin = [SELECT Id, Z_MacroCat__c
        FROM Account
        WHERE Name=:accFinName];

        Asset imp   = [SELECT Id, Name, AccountId
        FROM Asset
        WHERE Name = 'IMP prova senza contratto'];

        // Recupero un articolo
        Product2 prd = [SELECT Id, ProductCode
        FROM Product2
        WHERE IsActive = TRUE
        LIMIT 1];

        imp.Z_Cliente_Finale__c = accFin.Id;
        imp.Z_Flag_Installatore_Titolare__c = true;
        update imp;

        //Creazione modello UPS
        Z_Modello_UPS__c modUPS = creaModelloUPS();
        insert modUPS;

        Test.startTest();

        // *** ClonaContratto ***
        // CLONAZIONE
        // Inserisco un Contratto UM
        Contract con2 = TestMethod_Data.createContrattoInst(imp, 'UM - Archimod');
        con2.AccountId = acc.Id;
        con2.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con2.Z_Serial_Number_UM__c = 'N120C452998';
        con2.Z_Modello_UPS__c = modUPS.Id;//[Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        con2.Name = 'Contratto per Clonazione';
        con2.StartDate = null;
        con2.Z_Data_Scadenza__c = Date.today() + 90;
        con2.Z_Intervallo_di_Allert__c = '15 giorni';
        insert con2;
        con2.Status = 'Attivato';
        con2.Description = 'Test';
        try {
            update con2;
        }catch(Exception e){}

        Contract con3 = TestMethod_Data.createContrattoInst(imp, 'UM - Archimod');
        con3.AccountId = acc.Id;
        con3.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;
        con3.Z_Serial_Number_UM__c = 'N120C452998';
        con3.Z_Modello_UPS__c = modUPS.Id;//[Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        con3.Name = 'Contratto per Clonazione';
        con3.StartDate = null;
        con3.Z_Data_Scadenza__c = Date.today() + 90;
        con3.Z_Intervallo_di_Allert__c = '15 giorni';
        insert con3;
        con3.Status = 'Attivato';
        con3.Description = 'Test';
        try {
            update con3;
        }catch(Exception e){}

        // Inserisco Note e Allegati
        Note n = new Note();
        n.Title = 'xxx';
        n.ParentId = con2.Id;
        insert n;

        //Attachment att = [Select Id, Body From Attachment limit 1];
        ContentVersion cv = new ContentVersion();
        cv.VersionData = Blob.valueOf('test');
        cv.Title = 'yyy';
        cv.FirstPublishLocationId = con2.Id;
        cv.PathOnClient = 'yyy';
        insert cv;

        // Recupero la pagina
        PageReference pageRef3 = Page.Clona_Contratto;
        Test.setCurrentPage(pageRef3);
        ApexPages.currentPage().getParameters().put('id', con2.Id);
        ApexPages.currentPage().getParameters().put('op', 'ri');
        ClonaContratto thatRi = new ClonaContratto(new ApexPages.StandardController(new Contract()));
        thatRi.clonazione();
        thatRi.backContratto();

        Test.stopTest();

    }
*/
}