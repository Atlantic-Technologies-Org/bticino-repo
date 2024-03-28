/**
 * Created by mricotta on 08/01/2021.
 */

@IsTest
private class TEST_Batch_BonificaOli {
    @IsTest
    static void testBehavior() {
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;
        List<String> listPBNames = new List<String>{
                Cost.Listino_RR
        };

        List<Z_Listino__c> listExt = new List<Z_Listino__c>();
        List<Pricebook2> listPb = new List<Pricebook2>();

        for (String pbName : listPBNames)
            listPb.add(TestMethod_Data.createPricebook(pbName));
        insert listPb;

        for (Pricebook2 pb : listPb)
            listExt.add(TestMethod_Data.createListinoEstensione(pb));
        insert listExt;
        List<Product2> articoli = TestMethod_Data.creaGerarchia();

        Pricebook2 pb = new Pricebook2(Id = standardPricebookId);
        PricebookEntry pbe = TestMethod_Data.createPricebookEntry(pb, articoli[4]);
        insert pbe;

        /*Dario Buitta 2023-09-06 Pulizia
        Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
        insert richPrev;

        Z_Offerta__c off = new Z_Offerta__c(Z_Richiesta_Preventivo__c = richPrev.Id, Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione);*/
        Z_Offerta__c off = new Z_Offerta__c(Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione);
        List<Z_Gruppo_offerta__c> listGrp = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOff = new List<Z_RigaOfferta__c>();
        TestMethod_Data.createOfferta(off, listGrp, listRigaOff, new List<Product2>{articoli[4]}, listExt[0]);
        List<OpportunityLineItem> oliList = new List<OpportunityLineItem>();
        Test.startTest();
        for(Z_RigaOfferta__c riga : listRigaOff){
            OpportunityLineItem oli = new OpportunityLineItem(
                    OpportunityId = off.Opportunity__c,
                    Quantity = 5,
                    PricebookEntryId = pbe.Id,
                    TotalPrice = 120,
                    PrezzoNetto__c = true,
                    CreatoDaWizard__c = true,
                    OliByRows__c = riga.Id+'-',
                    OliByRows2__c = riga.Id+'-'
            );
            oliList.add(oli);
        }
        insert oliList;



        Database.executeBatch(new Batch_BonificaOli(),200);
        Test.stopTest();

    }
}