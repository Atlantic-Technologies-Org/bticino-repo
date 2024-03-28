/**
 * Created by Mattia on 18/01/2021.
 */

@IsTest
private class TEST_CondizioniCommerciali {
    @IsTest
    static void testBehaviorWithOli() {
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;

        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;

        Account acc1 = new Account();
        acc1.Z_Da_Prospect__c = true;
        acc1.Z_Codice_Servizi__c= '12345';
        acc1.Z_Descrizione_Nazione__c = nazione.Id;
        acc1.Z_Stato_Fatt__c = true;
        acc1.Name = 'b';
        acc1.Z_Partita_IVA__c = '09315660960';
        acc1.Z_Codice_Fiscale__c = 'GGLLRT84E13M089P';
        acc1.BillingStreet = 'VIA PROVA 27';
        acc1.BillingCity = 'VARESE';
        acc1.BillingPostalCode = '21100';
        acc1.BillingState = 'VA';
        acc1.BillingCountry = 'IT';
        acc1.Z_CAP_Sede_Legale__c = '21019';
        acc1.Z_Localita_sede_legale__c = 'VARESE';
        acc1.Z_Provincia_sede_legale__c = 'VA';
        acc1.BillingCountry = 'IT';
        acc1.Z_Macrocategoria__c = 'ST';
        acc1.Z_Stato_Fatt__c = false;
        acc1.Z_MacroCat__c='GG';
        acc1.Z_Sede_Principale__c=true;
        acc1.Z_IDCliente__c = '001-01';
        acc1.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc1.sede_invio_NC__c = true;//BICSWITCHON
        acc1.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc1;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);

        Opportunity opty = TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_01, 'Qualifica', Cost.CANALE_SELLIN, Cost.FAMIGLIA, Cost.MR02);
        opty.RecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Cliente').getRecordTypeId();
        opty.Name				= 'Test OPPTY seelout articolo';
        opty.CloseDate		= dtTo;
        opty.Z_Valido_dal__c	= Date.today();
        opty.Z_Val_al__c		= dtTo;
        opty.Z_Tipo_MDN__c	= 'TIPO MDN';
        opty.AccountId		= acc1.id;
        opty.Periodo_di_competenza_dal__c = dtFrom;
        opty.Periodo_di_competenza_al__c = dtTo;
        opty.Stato__c = 'Vendita';
        insert opty;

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


        PricebookEntry pbEntry = new PricebookEntry(
                Pricebook2Id = Test.getStandardPricebookId(),
                Product2Id = articolo.Id,
                UnitPrice = 100.00,
                IsActive = true
        );
        insert pbEntry;

        List<OpportunityLineItem> oliList = new List<OpportunityLineItem>();
        OpportunityLineItem oli = new OpportunityLineItem(
                OpportunityId = opty.Id,
                Quantity = 5,
                PricebookEntryId = pbEntry.Id,
                TotalPrice = 120,
                PrezzoNetto__c = true,
                ScontoFinale__c=5,
                ScontoBase__c=2
        );
        OpportunityLineItem oli2 = new OpportunityLineItem(
                OpportunityId = opty.Id,
                Quantity = 5,
                PricebookEntryId = pbEntry.Id,
                TotalPrice = 120,
                PrezzoNetto__c = true,
                ScontoFinale__c=5,
                ScontoBase__c=2
        );
        oliList.add(oli);
        oliList.add(oli2);

        insert oliList;

        Test.startTest();
        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c' LIMIT 1];

        Trattativa__c trat = new Trattativa__c();
        trat.Fase__c = '03';
        trat.Famiglia_Articolo__c='Famiglia';
        trat.Tipo_Trattativa__c = '05';
        trat.Modalita_Recupero__c='MR02';
        trat.Canale__c='Sell out';
        trat.Descrizione__c='Test';
        trat.Cliente__c= acc1.Id;
        trat.GG_Punto_Vendita__c = acc1.Id;
        trat.Sede_Invio_MO_NC__c = acc1.Id;
        trat.Motivo_Spesa__c='21';
        trat.Anno_Dal__c='2019';
        trat.Anno_Al__c='2020';
        trat.Mese_Al__c='11';
        trat.Mese_Dal__c='11';
        trat.RecordTypeId=listRt[0].Id;

        trat.Periodo_Dal__c = dtFrom;
        trat.Periodo_Al__c = dtTo;
        trat.Opportunita__c= opty.Id;

        Trattativa__c trat3 = trat.clone();
        trat3.Famiglia_Articolo__c='Articolo';
        trat3.Tipo_Trattativa__c = '03';
        trat3.Modalita_Recupero__c='MR04';
        trat3.Canale__c='Sell In';
        trat3.Motivo_Spesa__c='27';
        insert new List<Trattativa__c>{trat3,trat};


        Opportunity optyLav = TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_01, 'Qualifica', Cost.CANALE_SELLIN, Cost.FAMIGLIA, Cost.MR02);
        optyLav.RecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Lavoro').getRecordTypeId();
        optyLav.Name				= 'Test OPPTY seelout articolo';
        optyLav.CloseDate		= dtTo;
        optyLav.Z_Valido_dal__c	= Date.today();
        optyLav.Z_Val_al__c		= dtTo;
        optyLav.Z_Tipo_MDN__c	= 'TIPO MDN';
        optyLav.AccountId		= acc1.id;
        optyLav.Periodo_di_competenza_dal__c = dtFrom;
        optyLav.Periodo_di_competenza_al__c = dtTo.addDays(2);
        optyLav.Stato__c = 'Vendita';
        insert optyLav;

        CondizioniCommerciali.verifyOpportunity(optyLav.Id);
        CondizioniCommerciali.getInfoOpty(optyLav.Id);
        Test.stopTest();
    }

    @IsTest
    static void testBehaviorWithoutOli() {


        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;

        Account acc1 = new Account();
        acc1.Z_Da_Prospect__c = true;
        acc1.Z_Codice_Servizi__c= '12345';
        acc1.Z_Descrizione_Nazione__c = nazione.Id;
        acc1.Z_Stato_Fatt__c = true;
        acc1.Name = 'b';
        acc1.Z_Partita_IVA__c = '09315660960';
        acc1.Z_Codice_Fiscale__c = 'GGLLRT84E13M089P';
        acc1.BillingStreet = 'VIA PROVA 27';
        acc1.BillingCity = 'VARESE';
        acc1.BillingPostalCode = '21100';
        acc1.BillingState = 'VA';
        acc1.BillingCountry = 'IT';
        acc1.Z_CAP_Sede_Legale__c = '21019';
        acc1.Z_Localita_sede_legale__c = 'VARESE';
        acc1.Z_Provincia_sede_legale__c = 'VA';
        acc1.BillingCountry = 'IT';
        acc1.Z_Macrocategoria__c = 'ST';
        acc1.Z_Stato_Fatt__c = false;
        acc1.Z_MacroCat__c='GG';
        acc1.Z_Sede_Principale__c=true;
        acc1.Z_IDCliente__c = '001-01';
        acc1.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc1.sede_invio_NC__c = true;//BICSWITCHON
        acc1.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc1;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);

        Opportunity opty = TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_01, 'Qualifica', Cost.CANALE_SELLIN, Cost.FAMIGLIA, Cost.MR02);
        opty.RecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Cliente').getRecordTypeId();
        opty.Name				= 'Test OPPTY seelout articolo';
        opty.CloseDate		= dtTo;
        opty.Z_Valido_dal__c	= Date.today();
        opty.Z_Val_al__c		= dtTo;
        opty.Z_Tipo_MDN__c	= 'TIPO MDN';
        opty.AccountId		= acc1.id;
        opty.Periodo_di_competenza_dal__c = dtFrom;
        opty.Periodo_di_competenza_al__c = dtTo;
        opty.Stato__c = 'Vendita';
        insert opty;

        Test.startTest();
        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c' LIMIT 1];

        Trattativa__c trat = new Trattativa__c();
        trat.Fase__c = '03';
        trat.Famiglia_Articolo__c='Famiglia';
        trat.Tipo_Trattativa__c = '05';
        trat.Modalita_Recupero__c='MR02';
        trat.Canale__c='Sell out';
        trat.Descrizione__c='Test';
        trat.Cliente__c= acc1.Id;
        trat.GG_Punto_Vendita__c = acc1.Id;
        trat.Sede_Invio_MO_NC__c = acc1.Id;
        trat.Motivo_Spesa__c='21';
        trat.Anno_Dal__c='2019';
        trat.Anno_Al__c='2020';
        trat.Mese_Al__c='11';
        trat.Mese_Dal__c='11';
        trat.RecordTypeId=listRt[0].Id;

        trat.Periodo_Dal__c = dtFrom;
        trat.Periodo_Al__c = dtTo;
        trat.Opportunita__c= opty.Id;

        Trattativa__c trat3 = trat.clone();
        trat3.Famiglia_Articolo__c='Articolo';
        trat3.Tipo_Trattativa__c = '03';
        trat3.Modalita_Recupero__c='MR04';
        trat3.Canale__c='Sell In';
        trat3.Motivo_Spesa__c='27';
        insert new List<Trattativa__c>{trat3,trat};

        Opportunity optyLav = TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_01, 'Qualifica', Cost.CANALE_SELLIN, Cost.FAMIGLIA, Cost.MR02);
        optyLav.RecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Lavoro').getRecordTypeId();
        optyLav.Name				= 'Test OPPTY seelout articolo';
        optyLav.CloseDate		= dtTo;
        optyLav.Z_Valido_dal__c	= Date.today();
        optyLav.Z_Val_al__c		= dtTo;
        optyLav.Z_Tipo_MDN__c	= 'TIPO MDN';
        optyLav.AccountId		= acc1.id;
        optyLav.Periodo_di_competenza_dal__c = dtFrom;
        optyLav.Periodo_di_competenza_al__c = dtTo.addDays(2);
        optyLav.Stato__c = 'Vendita';
        insert optyLav;

        CondizioniCommerciali.verifyOpportunity(optyLav.Id);
        CondizioniCommerciali.getInfoOpty(optyLav.Id);
        Test.stopTest();
    }
}