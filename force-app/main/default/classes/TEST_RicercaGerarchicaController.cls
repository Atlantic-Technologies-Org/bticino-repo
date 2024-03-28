/**
 * Created by Mattia on 23/02/2021.
 */

@IsTest
private class TEST_RicercaGerarchicaController {
    @IsTest
    static void testBehavior() {
        Utility__c utCS = Utility__c.getInstance();
        utCS.NegoziazioneReportLink__c = 'testName';
        insert utCS;
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;
        Product2 macrofamiglia = new Product2();
        macrofamiglia.Name = 'My Macrofamiglia';
        macrofamiglia.ProductCode = 'CIV.';
        macrofamiglia.IsActive = true;
        macrofamiglia.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert macrofamiglia;

        //Creazione di un prodotto di tipo Squadra
        Product2 squadra = new Product2();
        squadra.Name = 'My Squadra';
        squadra.IsActive = macrofamiglia.IsActive;
        squadra.ProductCode = 'CIV.-10';
        squadra.RecordTypeId = Cost.RECORD_TYPE_SQUADRA;
        squadra.Z_Macrofamiglia__c = macrofamiglia.id;
        squadra.Z_MDN__c = '06';
        insert squadra;

        //Creazione di un gruppo
        Product2 gruppop = new Product2();
        gruppop.Name = 'My Gruppo';
        gruppop.IsActive = squadra.IsActive;
        gruppop.ProductCode = 'CIV.-20-1';
        gruppop.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
        gruppop.Z_Macrofamiglia__c = macrofamiglia.id;
        gruppop.Z_Squadra__c = squadra.id;
        insert gruppop;

        Pricebook2 newprice1 = new Pricebook2();
        newprice1.Name = 'Standard Price Book';
        newprice1.IsActive = true;
        insert newprice1;
        PricebookEntry pbe1 = new PricebookEntry();
        pbe1.IsActive = true;
        pbe1.Pricebook2Id = newprice1.Id;
        pbe1.Product2Id = macrofamiglia.Id;
        pbe1.UnitPrice = 0;
        insert pbe1;
        Pricebook2 newprice2 = new Pricebook2();
        newprice2.Name = 'Standard Price Book';
        newprice2.IsActive = true;
        insert newprice2;
        PricebookEntry pbe2 = new PricebookEntry();
        pbe2.IsActive = true;
        pbe2.Pricebook2Id = newprice2.Id;
        pbe2.Product2Id = squadra.Id;
        pbe2.UnitPrice = 0;
        insert pbe2;
        Pricebook2 newprice3 = new Pricebook2();
        newprice3.Name = 'Standard Price Book';
        newprice3.IsActive = true;
        insert newprice3;
        PricebookEntry pbe3 = new PricebookEntry();
        pbe3.IsActive = true;
        pbe3.Pricebook2Id = newprice3.Id;
        pbe3.Product2Id = gruppop.Id;
        pbe3.UnitPrice = 0;
        insert pbe3;

        RicercaGerarchicaController.getProductGerarchia();
    }
}