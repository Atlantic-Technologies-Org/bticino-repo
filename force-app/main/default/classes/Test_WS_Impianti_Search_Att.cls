@IsTest
public class Test_WS_Impianti_Search_Att {

    static testMethod void WS_Impianti_Search_Att_Content(){

        Account acc, accInstall;
        for(Account tmpAcc : [select id, Name, Z_Macrocat__c
                                from Account
        ]){

            if(tmpAcc.Name == Test_WebServices_New.accInstallname)
                accInstall = tmpAcc;
            else
                acc = tmpAcc;
        }

        //Creazione impianto UPS
        Asset imp = TestMethod_Data.createImpiantoNOContratto(accInstall,acc);
        imp.Z_Origine__c = Cost.ASSET_ORIGINE_eCOMM;
        insert imp;

        //Creazione Prodotti
        List<Product2> listProd1 = new List<Product2>();
        List<Product2> listProd2 = new List<Product2>();
        List<Product2> listProd3 = new List<Product2>();
        List<Product2> listProd4 = new List<Product2>();
        List<Product2> listProd5 = new List<Product2>();

        TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);

        Product2 prd = [SELECT  Id, ProductCode
                        FROM    Product2
                        WHERE   IsActive = true
                        LIMIT 1];

        Test.startTest();

        //Attivazione impianto
        imp.Status ='1';
        update imp;

        Contract con5 = TestMethod_Data.createContrattoInst(imp, 'MH - Garanzie Estese Immobiliare');
        con5.Z_Codice_Prodotto__c = prd.Id;
        con5.Z_Serial_Number_UM__c = 'N160C4529915';
        con5.status = 'Bozza';
        con5.Z_Data_Scadenza__c = Date.Today() + 90;
        con5.Z_Intervallo_di_Allert__c = '15 giorni';
        con5.Z_Prodotto__c = prd.Id;
        con5.Z_Vendita_su_GG__c = false;
        con5.AccountId = accInstall.Id;
        insert con5;

        PageReference pageRef44 = Page.attivaContratto;
        Test.setCurrentPage(pageRef44);
        ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);
        ApexPages.currentPage().getParameters().put('id', con5.Id);
        Attiva_Contratto acCtrl = new Attiva_Contratto(new ApexPages.StandardController(new Contract()));
        acCtrl.attivazione();

        ContentVersion cv           = new ContentVersion();
        cv.VersionData              = Blob.valueOf('test');
        cv.Title                    = con5.Name;
        cv.FirstPublishLocationId   = con5.Id;
        cv.PathOnClient             = 'yyy';
        insert cv;

        WS_Impianti_Search_Att.searchImpianti(acc.Id);

        Test.stopTest();
    }

    @TestSetup
    static void generateData(){
        Test_WebServices_New.generateData();
    }
}