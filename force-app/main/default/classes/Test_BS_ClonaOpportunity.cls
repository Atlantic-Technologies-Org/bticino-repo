@isTest
private class Test_BS_ClonaOpportunity {
    @testSetup
    static void csCreator(){
        Id pricebookId = Test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c();
        cs.StandardPricebookID__c=pricebookId;
        insert cs;
    }
    static testMethod void BS_ClonaOpportunityAllMethods(){
        Offerta__c offertaCS = new Offerta__c();
        offertaCS.MinNumRigheImporta__c=100;
        offertaCS.Z_MarkupTrasf__c=1;
        insert offertaCS;
        Opportunity newOpty = TestMethod_Data.createOptyNew('Qualifica', 'Sell out', 'Famiglia');
        newOpty.Stato__c = 'Vendita';
        Opportunity newOpty2 = newOpty.clone(false, false, false, false);
        //Opportunity newOpty2 = TestMethod_Data.createOptyNew('Negoziazione', 'Sell out', 'Famiglia');
        newOpty2.Name='opty 2';
        insert newOpty;
        insert newOpty2;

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
        squadra.Z_QMC__c = true;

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

        //Creazione di un sottogruppo
        Product2 sottogruppo = new Product2();
        sottogruppo.Name = 'My Sottogruppo';
        sottogruppo.IsActive = gruppop.IsActive;
        sottogruppo.ProductCode = 'CIV.-20-1-1';
        sottogruppo.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
        sottogruppo.Z_Macrofamiglia__c = macrofamiglia.id;
        sottogruppo.Z_Squadra__c = squadra.id;
        sottogruppo.Z_Gruppo__c = gruppop.id;

        insert sottogruppo;

        //Creazione di un articolo
        Product2 articolo = new Product2();
        articolo.Name = 'My Articolo';
        articolo.ProductCode = '12345';
        articolo.IsActive = sottogruppo.IsActive;
        articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolo.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo.Z_Gruppo__c = gruppop.id;
        articolo.Z_Squadra__c = squadra.id;

        articolo.Z_Sottogruppo__c = sottogruppo.id;

        insert articolo;

        Prodotto__c prodCS = new Prodotto__c(Z_ProductCodeSquadraQMC__c=squadra.productCode);
        insert prodCS;

        Z_Offerta__c preventivo = new Z_Offerta__c();
        preventivo.Name = 'Preventivo Test';
        preventivo.Z_Tipo__c = 'Quadri';
        preventivo.Z_Stato__c = 'In Lavorazione';
        preventivo.Opportunity__c = newOpty.Id;
        insert preventivo;


        List<Z_Offerta__c> offertaList = new List<Z_Offerta__c>();
        offertaList.add(preventivo);

        Z_Gruppo_offerta__c gruppo = new Z_Gruppo_offerta__c();
        gruppo.Name = 'Test';
        gruppo.Z_Offerta__c=preventivo.Id;
        gruppo.Z_QuadroMontatoCablato__c=true;
        gruppo.Z_Quantita__c=1;
        insert gruppo;
        Test.startTest();
        Z_RigaOfferta__c riga = new Z_RigaOfferta__c();
        riga.Z_GruppOfferta__c = gruppo.Id;
        riga.Z_Offerta__c=preventivo.Id;
        riga.Z_Prodotto__c=articolo.Id;
        riga.Z_NON_BT_LG__c='No';
        riga.Z_Quantity__c=2;
        riga.Z_PrezzoCommerciale__c=10;
        riga.Z_PrezzoVendita__c=10;
        riga.Z_MargineMedioGG__c=0.3;
        riga.Z_QtaMinAcq__c=1;
        riga.Z_ScontoCommerciale__c=0.3;
        riga.Z_NonFornibile__c=true;
        riga.Z_DimA__c=1;
        riga.Z_DimB__c=1;
        riga.Z_DimC__c=1;
        riga.Z_DimU__c=1;
        insert riga;


        ContentVersion contentVersion = new ContentVersion(
          Title = 'Butterfly',
          PathOnClient = 'Butterfly.jpg',
          VersionData = Blob.valueOf('Test Content Butterfly'),
          IsMajorVersion = true
        );
        insert contentVersion;
        ContentVersion contentVersionPrev = new ContentVersion(
          Title = 'Moths',
          PathOnClient = 'Moths.jpg',
          VersionData = Blob.valueOf('Test Content Moths'),
          IsMajorVersion = true
        );
        insert contentVersionPrev;

        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument];

        ContentDocumentLink cdl = New ContentDocumentLink();
        cdl.LinkedEntityId = newOpty2.id;
        cdl.Sharetype = 'I';
        cdl.ContentDocumentId = documents[0].Id;
        List<ContentDocumentLink> cdlList = new List<ContentDocumentLink>();
        cdlList.add(cdl);

        ContentDocumentLink cdlPrev = New ContentDocumentLink();
        cdlPrev.LinkedEntityId = preventivo.id;
        cdlPrev.ContentDocumentId = documents[1].Id;
        cdlPrev.Sharetype = 'I';
        List<ContentDocumentLink> cdlPrevList = new List<ContentDocumentLink>();
        cdlPrevList.add(cdlPrev);

        PricebookEntry pbe = new PricebookEntry();
        pbe.IsActive = true;
        pbe.Pricebook2Id = Test.getStandardPricebookId();
        pbe.Product2Id = articolo.Id;
        pbe.UnitPrice = 0;
        insert pbe;

        OpportunityLineItem oli = new OpportunityLineItem();
        oli.Quantity=1;
        oli.OpportunityId=newOpty.Id;
        oli.CreatoDaWizard__c=true;
        oli.TotalPrice=100;
        oli.PricebookEntryId=pbe.Id;
        oli.ScontoFinale__c=10;
        oli.NettoIQ__c = 12;

        OpportunityLineItem oli2 = new OpportunityLineItem();
        oli2.Quantity=1;
        oli2.OpportunityId=newOpty2.Id;
        oli2.CreatoDaWizard__c=true;
        oli2.TotalPrice=100;
        oli2.PricebookEntryId=pbe.Id;
        oli2.ScontoFinale__c=10;
        oli2.NettoIQ__c = 12;
        insert new List<OpportunityLineItem>{oli2,oli};


        BS_ClonaOpportunity.retrievePreventiviAndFiles(newOpty.Id);
        BS_ClonaOpportunity.getOptyFiles(newOpty.Id);

        BS_ClonaOpportunity.setIdtoclone(newOpty.Id,newOpty2.Id);
        BS_ClonaOpportunity.clonaTotalOpty(newOpty.Id, cdlList, offertaList, cdlPrevList, newOpty2.Id);
        BS_ClonaOpportunity.getMapRecordType();

    }

    static testMethod void BS_ClonaOpportunityAllMethodsFuture(){
        Offerta__c offertaCS = new Offerta__c();
        offertaCS.MinNumRigheImporta__c=0;
        offertaCS.Z_MarkupTrasf__c=1;
        insert offertaCS;
        Opportunity newOpty = TestMethod_Data.createOptyNew('Qualifica', 'Sell out', 'Famiglia');
        newOpty.Stato__c = 'Vendita';
        Opportunity newOpty2 = newOpty.clone(false, false, false, false);
        //Opportunity newOpty2 = TestMethod_Data.createOptyNew('Negoziazione', 'Sell out', 'Famiglia');
        newOpty2.Name='opty 2';
        insert newOpty;
        insert newOpty2;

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
        squadra.Z_QMC__c = true;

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

        //Creazione di un sottogruppo
        Product2 sottogruppo = new Product2();
        sottogruppo.Name = 'My Sottogruppo';
        sottogruppo.IsActive = gruppop.IsActive;
        sottogruppo.ProductCode = 'CIV.-20-1-1';
        sottogruppo.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
        sottogruppo.Z_Macrofamiglia__c = macrofamiglia.id;
        sottogruppo.Z_Squadra__c = squadra.id;
        sottogruppo.Z_Gruppo__c = gruppop.id;

        insert sottogruppo;

        //Creazione di un articolo
        Product2 articolo = new Product2();
        articolo.Name = 'My Articolo';
        articolo.ProductCode = '12345';
        articolo.IsActive = sottogruppo.IsActive;
        articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolo.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo.Z_Gruppo__c = gruppop.id;
        articolo.Z_Squadra__c = squadra.id;

        articolo.Z_Sottogruppo__c = sottogruppo.id;

        insert articolo;

        Prodotto__c prodCS = new Prodotto__c(Z_ProductCodeSquadraQMC__c=squadra.productCode,Z_ListFornitori__c='TEST');
        insert prodCS;

        Z_Offerta__c preventivo = new Z_Offerta__c();
        preventivo.Name = 'Preventivo Test';
        preventivo.Z_Tipo__c = 'Quadri';
        preventivo.Z_Stato__c = 'In Lavorazione';
        preventivo.Opportunity__c = newOpty.Id;
        insert preventivo;


        List<Z_Offerta__c> offertaList = new List<Z_Offerta__c>();
        offertaList.add(preventivo);

        Z_Gruppo_offerta__c gruppo = new Z_Gruppo_offerta__c();
        gruppo.Name = 'Test';
        gruppo.Z_Offerta__c=preventivo.Id;
        gruppo.Z_QuadroMontatoCablato__c=true;
        gruppo.Z_Quantita__c=1;
        insert gruppo;

        Test.startTest();
        Z_RigaOfferta__c riga = new Z_RigaOfferta__c();
        riga.Z_GruppOfferta__c = gruppo.Id;
        riga.Z_Offerta__c=preventivo.Id;
        riga.Z_Prodotto__c=articolo.Id;
        riga.Z_NON_BT_LG__c='No';
        riga.Z_Quantity__c=2;
        riga.Z_PrezzoCommerciale__c=10;
        riga.Z_PrezzoVendita__c=10;
        riga.Z_MargineMedioGG__c=0.3;
        riga.Z_QtaMinAcq__c=1;
        riga.Z_ScontoCommerciale__c=0.3;
        riga.Z_NonFornibile__c=true;
        riga.Z_DimA__c=1;
        riga.Z_DimB__c=1;
        riga.Z_DimC__c=1;
        riga.Z_DimU__c=1;
        insert riga;

        delete articolo;
        List<ContentDocumentLink> cdlList = new List<ContentDocumentLink>();
        List<ContentDocumentLink> cdlPrevList = new List<ContentDocumentLink>();
        //BICSWITCHON
        Pricebook2 newprice1 = new Pricebook2();
        newprice1.Name = 'TEST';
        newprice1.IsActive = true;
        insert newprice1;
        Z_Listino__c listino = new Z_Listino__c();
        listino.Name='RR-Test';
        listino.Z_Listino__c=newprice1.Id;//Test.getStandardPricebookId();
        insert listino;



        BS_ClonaOpportunity.retrievePreventiviAndFiles(newOpty.Id);
        BS_ClonaOpportunity.getOptyFiles(newOpty.Id);

        BS_ClonaOpportunity.setIdtoclone(newOpty.Id,newOpty2.Id);
        BS_ClonaOpportunity.clonaTotalOpty(newOpty.Id, cdlList, offertaList, cdlPrevList, newOpty2.Id);
        BS_ClonaOpportunity.getMapRecordType();


        try{
            delete offertaCS;
            BS_ClonaOpportunity.clonaTotalOpty(newOpty.Id, cdlList, offertaList, cdlPrevList, newOpty2.Id);
            BS_ClonaOpportunity.getOptyFiles(null);
        }catch (Exception ex ){

        }
    }

    static testMethod void BS_ClonaOpportunityAllMethods2(){
        Offerta__c offertaCS = new Offerta__c();
        offertaCS.MinNumRigheImporta__c=100;
        offertaCS.Z_MarkupTrasf__c=1;
        insert offertaCS;
        Opportunity newOpty = TestMethod_Data.createOptyNew('Qualifica', 'Sell out', 'Famiglia');
        newOpty.Stato__c = 'Vendita';
        Opportunity newOpty2 = newOpty.clone(false, false, false, false);
        //Opportunity newOpty2 = TestMethod_Data.createOptyNew('Negoziazione', 'Sell out', 'Famiglia');
        newOpty2.Name='opty 2';
        newOpty.RecordTypeId=Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Cliente').getRecordTypeId();
        newOpty.Periodo_di_competenza_al__c = Date.today().addDays(5);
        newOpty.Periodo_di_competenza_dal__c = Date.today().addDays(1);
        insert newOpty;
        insert newOpty2;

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
        squadra.Z_QMC__c = true;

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

        //Creazione di un sottogruppo
        Product2 sottogruppo = new Product2();
        sottogruppo.Name = 'My Sottogruppo';
        sottogruppo.IsActive = gruppop.IsActive;
        sottogruppo.ProductCode = 'CIV.-20-1-1';
        sottogruppo.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
        sottogruppo.Z_Macrofamiglia__c = macrofamiglia.id;
        sottogruppo.Z_Squadra__c = squadra.id;
        sottogruppo.Z_Gruppo__c = gruppop.id;

        insert sottogruppo;

        //Creazione di un articolo
        Product2 articolo = new Product2();
        articolo.Name = 'My Articolo';
        articolo.ProductCode = '12345';
        articolo.IsActive = sottogruppo.IsActive;
        articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolo.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo.Z_Gruppo__c = gruppop.id;
        articolo.Z_Squadra__c = squadra.id;

        articolo.Z_Sottogruppo__c = sottogruppo.id;

        insert articolo;

        Prodotto__c prodCS = new Prodotto__c(Z_ProductCodeSquadraQMC__c=squadra.productCode);
        insert prodCS;
        List<Z_Offerta__c> offertaList = new List<Z_Offerta__c>();
        Z_Offerta__c preventivo = new Z_Offerta__c();
        preventivo.Name = 'Preventivo Test';
        preventivo.Z_Tipo__c = 'Quadri';
        preventivo.Z_Stato__c = 'In Lavorazione';
        preventivo.Opportunity__c = newOpty.Id;
        preventivo.Sincronizzato__c = true;
        insert preventivo;


        System.debug('stampa prev ' + preventivo.Id);
        offertaList.add(preventivo);

        Z_Gruppo_offerta__c gruppo = new Z_Gruppo_offerta__c();
        gruppo.Name = 'Test';
        gruppo.Z_Offerta__c=preventivo.Id;
        gruppo.Z_QuadroMontatoCablato__c=true;
        gruppo.Z_Quantita__c=1;
        insert gruppo;
        Test.startTest();
        Z_RigaOfferta__c riga = new Z_RigaOfferta__c();
        riga.Z_GruppOfferta__c = gruppo.Id;
        riga.Z_Offerta__c=preventivo.Id;
        riga.Z_Prodotto__c=articolo.Id;
        riga.Z_NON_BT_LG__c='No';
        riga.Z_Quantity__c=2;
        riga.Z_PrezzoCommerciale__c=10;
        riga.Z_PrezzoVendita__c=10;
        riga.Z_MargineMedioGG__c=0.3;
        riga.Z_QtaMinAcq__c=1;
        riga.Z_ScontoCommerciale__c=0.3;
        riga.Z_NonFornibile__c=true;
        riga.Z_DimA__c=1;
        riga.Z_DimB__c=1;
        riga.Z_DimC__c=1;
        riga.Z_DimU__c=1;
        insert riga;


        ContentVersion contentVersion = new ContentVersion(
                Title = 'Butterfly',
                PathOnClient = 'Butterfly.jpg',
                VersionData = Blob.valueOf('Test Content Butterfly'),
                IsMajorVersion = true
        );
        insert contentVersion;
        ContentVersion contentVersionPrev = new ContentVersion(
                Title = 'Moths',
                PathOnClient = 'Moths.jpg',
                VersionData = Blob.valueOf('Test Content Moths'),
                IsMajorVersion = true
        );
        insert contentVersionPrev;

        List<ContentDocument> documents = [SELECT Id, Title, LatestPublishedVersionId FROM ContentDocument];

        ContentDocumentLink cdl = New ContentDocumentLink();
        cdl.LinkedEntityId = newOpty2.id;
        cdl.Sharetype = 'I';
        cdl.ContentDocumentId = documents[0].Id;
        List<ContentDocumentLink> cdlList = new List<ContentDocumentLink>();
        cdlList.add(cdl);

        ContentDocumentLink cdlPrev = New ContentDocumentLink();
        cdlPrev.LinkedEntityId = preventivo.id;
        cdlPrev.ContentDocumentId = documents[1].Id;
        cdlPrev.Sharetype = 'I';
        List<ContentDocumentLink> cdlPrevList = new List<ContentDocumentLink>();
        cdlPrevList.add(cdlPrev);

        PricebookEntry pbe = new PricebookEntry();
        pbe.IsActive = true;
        pbe.Pricebook2Id = Test.getStandardPricebookId();
        pbe.Product2Id = articolo.Id;
        pbe.UnitPrice = 0;
        insert pbe;

        OpportunityLineItem oli = new OpportunityLineItem();
        oli.Quantity=1;
        oli.OpportunityId=newOpty.Id;
        oli.CreatoDaWizard__c=true;
        oli.TotalPrice=100;
        oli.PricebookEntryId=pbe.Id;
        oli.ScontoFinale__c=10;
        oli.NettoIQ__c = 12;

        OpportunityLineItem oli2 = new OpportunityLineItem();
        oli2.Quantity=1;
        oli2.OpportunityId=newOpty2.Id;
        oli2.CreatoDaWizard__c=true;
        oli2.TotalPrice=100;
        oli2.PricebookEntryId=pbe.Id;
        oli2.ScontoFinale__c=10;
        oli2.NettoIQ__c = 12;
        insert new List<OpportunityLineItem>{oli2,oli};

        BS_ClonaOpportunity.retrievePreventiviAndFiles(newOpty.Id);
        BS_ClonaOpportunity.getOptyFiles(newOpty.Id);

        BS_ClonaOpportunity.setIdtoclone(newOpty.Id,newOpty2.Id);
        BS_ClonaOpportunity.clonaTotalOpty(newOpty.Id, cdlList, offertaList, cdlPrevList, newOpty2.Id);
        BS_ClonaOpportunity.getMapRecordType();
        Test.stopTest();
    }
}