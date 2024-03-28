/**
 * Created by MRicotta on 11/05/2021.
 */

@IsTest
private class TEST_TrattativeInChiusuraController {
    @IsTest
    static void testBehavior() {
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
        Date dtTo		= dtToday.addDays(1);

        Opportunity opty = TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_01, 'Qualifica', Cost.CANALE_SELLIN, Cost.FAMIGLIA, Cost.MR02);
        opty.RecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Lavoro').getRecordTypeId();
        opty.Name				= 'Test OPPTY seelout articolo';
        opty.CloseDate		= System.today().addDays(1);
        opty.Z_Valido_dal__c	= Date.today();
        opty.Z_Val_al__c		= dtTo;
        opty.Z_Tipo_MDN__c	= 'TIPO MDN';
        opty.AccountId		= acc1.id;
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
        insert trat;

        Opportunity opp = [SELECT Id, CloseDate FROM Opportunity WHERE Id = :opty.id];
        Date futureDate = opp.CloseDate.addDays(-7);
        System.debug(futureDate);
        List<Trattativa__c> listTrattative = [SELECT Id, Name, Fase__c FROM Trattativa__c WHERE Opportunita__c = :opty.id AND CreatedDate >= :futureDate AND Fase__c IN ('02', '03', '04')];
        listTrattative = [SELECT Id, Name, Fase__c FROM Trattativa__c WHERE Opportunita__c = :opty.id AND CreatedDate >= :futureDate ];
        listTrattative = [SELECT Id, Name, Fase__c FROM Trattativa__c WHERE Opportunita__c = :opty.id AND Fase__c IN ('02', '03', '04')];
        TrattativeInChiusuraController.getTrattative(opty.Id);
        Test.stopTest();
    }
}