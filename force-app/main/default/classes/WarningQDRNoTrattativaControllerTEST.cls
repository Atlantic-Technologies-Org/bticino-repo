/**
 * Created by Mattia on 03/12/2021.
 */

@IsTest
private class WarningQDRNoTrattativaControllerTEST {
    @IsTest
    static void testBehavior() {
        Utility__c utCS = Utility__c.getInstance();
        utCS.AreeCompetenzaOwnerTrattativa__c = 'M1;M2;M3;M4';
        insert utCS;
        Id RecordTypeProduct2 = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Sottogruppo').getRecordTypeId();
        Id pricebookId = Test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = pricebookId);
        insert cs;
        Opportunity opp = TestMethod_Data.createOptyNew('Qualifica', 'Sell out', 'Famiglia');
        opp.Stato__c = 'Gara';
        insert opp;

        Account acc = [SELECT id, Z_MacroCat__c FROM Account WHERE Id=:opp.AccountId];//BICSWITCHON
        acc.Z_MacroCat__c = 'GG';//BICSWITCHON
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        acc.Z_Stato_Fatt__c = false;//BICSWITCHON
        update acc;//BICSWITCHON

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
        squadra.Z_MDN__c = '05';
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
        sottogruppo.Z_MDN__c = '05';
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
        articolo.Z_MDN__c = '05';
        insert articolo;

        Product2 prod2 = new Product2(
                Name = 'Product X',
                ProductCode = 'Pro-X',
                isActive = true,
                RecordTypeId = RecordTypeProduct2,
                Z_Squadra__c = squadra.Id
        );
        insert prod2;

        PricebookEntry pbEntry = new PricebookEntry(
                Pricebook2Id = pricebookId,
                Product2Id = articolo.Id,
                UnitPrice = 100.00,
                IsActive = true
        );
        insert pbEntry;


        Z_Offerta__c off 					= new Z_Offerta__c();
        List<Z_Gruppo_offerta__c> listGrp 	= new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOff	= new List<Z_RigaOfferta__c>();
        off.Z_Stato__c=Cost.OFFERTA_STAGE_InOfferta;
        off.Name = 'myName';
        //Lsenesi: settato tipo dal parametro anzichè rp sistema quadri
        //off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
        off.Z_Tipo__c='Quadri';
        //
        off.Z_Normativa__c='Test';
        off.Z_Preventivista__c  = UserInfo.getUserId();
        off.Opportunity__c = opp.Id;
        Z_Offerta__c off2 = off.clone();
        insert new List<Z_Offerta__c>{off, off2};

        listGrp.add(new Z_Gruppo_offerta__c(Name='Name 1', Z_Offerta__c=off.Id));
        listGrp.add(new Z_Gruppo_offerta__c(Name='Name 2', Z_Offerta__c=off2.Id));
        Test.startTest();
        insert listGrp;

        //Creazione righe
        for(Z_Gruppo_offerta__c grpOff: listGrp)
            listRigaOff.add(new Z_RigaOfferta__c(Z_GruppOfferta__c=grpOff.Id,Z_Offerta__c=grpOff.Z_Offerta__c,
                    Z_Prodotto__c=articolo.Id));
        insert listRigaOff;


        OpportunityLineItem oli = new OpportunityLineItem(
                OpportunityId = opp.Id,
                Quantity = 5,
                PricebookEntryId = pbEntry.Id,
                TotalPrice = 120,
                PrezzoNetto__c = true,
                NettoIQ__c=5,
                OliByPrev__c = off2.Id + '-'
        );
        insert oli;
        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c' LIMIT 1];
        Trattativa__c trat = new Trattativa__c();
        trat.Fase__c = '03';
        trat.Famiglia_Articolo__c='Famiglia';
        trat.Tipo_Trattativa__c = '05';
        trat.Modalita_Recupero__c='MR02';
        trat.Canale__c='Sell out';
        trat.Descrizione__c='Test';
        trat.Cliente__c= acc.Id;
        trat.GG_Punto_Vendita__c = acc.Id;
        trat.Sede_Invio_MO_NC__c = acc.Id;
        trat.Opportunita__c = opp.Id;
        trat.Motivo_Spesa__c='21';
        trat.Anno_Dal__c='2019';
        trat.Anno_Al__c='2020';
        trat.Mese_Al__c='11';
        trat.Mese_Dal__c='11';
        trat.RecordTypeId=listRt[0].Id;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        trat.Periodo_Dal__c = dtFrom;
        trat.Periodo_Al__c = dtTo;
        insert trat;

        Z_Righe_MDN__c Rmdn = new Z_Righe_MDN__c();
        Rmdn.Name = 'Test';
        Rmdn.Trattativa__c = trat.Id;
        Rmdn.PesoFatturatoTarget__c = oli.Id+'|1;';
        insert Rmdn;

        WarningQDRNoTrattativaController.checkExistTrattativa(off.Id);
        WarningQDRNoTrattativaController.checkExistTrattativa(off2.Id);
        Test.stopTest();
    }
}