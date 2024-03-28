@IsTest
public class TEST_OpportunityHandler {

    @TestSetup
    public static void setupData (){
        Utility__c util = new Utility__c();
        util.RTOptyClienteChiuso__c=Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Cliente_Chiuso').getRecordTypeId();
        util.RTOptyCliente__c=Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Cliente').getRecordTypeId();
        util.AreeCompetenzaOwnerTrattativa__c = 'M1;M2;M3;M4';
        insert util;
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
        acc.Z_Stato_Fatt__c = false;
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
        acc.Z_Macrocategoria__c = 'GG';
        acc.Z_MacroCat__c = 'GG';
        insert acc;


        Z_Progetto__c p1 = new Z_Progetto__c();
        p1.Z_Account__c= acc.Id;
        p1.Name= 'ZZ_Prg_Prova';
        p1.Z_Tipo_di_Opportunita__c='LAVORO';
        p1.Z_Stato_dell_Opportunit__c='IN PROGETTAZIONE';
        p1.Z_Apertura_Effettiva_del_Progetto__c=Date.today();
        p1.Z_Mercato__c='TERZIARIO';
        p1.Z_Settore_di_Mercato__c='STRUTTURE SPORTIVE';
        p1.Z_Categoria_Lavoro__c = 'STADIO';
        p1.Z_Potenziale_IE__c=17000;
        p1.Z_Indirizzo__c='via Brioschi';
        p1.Z_citta__c='Varese';
        p1.Z_CAP__c='21100';
        p1.Z_Provincia__c='VA';
        p1.Z_Nazione__c='IT';
        p1.Trimestre_primo_ordine__c = 'Q3 - 2025';
        p1.Z_Fonte_Opportunita__c = 'Nessuna Fonte';
        p1.Z_Tipo_Lavoro__c = 'Nuovo';
        p1.Z_RegionCompetenza__c = 'R02';
        p1.Z_Chiusura_Prevista_Progetto__c = Date.today();
        p1.Z_Potenziale_IE__c = 100;
        insert p1;

        Date dtFuture=Date.today();
        dtFuture=dtFuture.addDays(2);

        Test.startTest();
        Map<String, Schema.RecordTypeInfo>	mapRTInfo = Schema.SObjectType.Trattativa__c.getRecordTypeInfosByDeveloperName();
        Trattativa__c theTrattativa = new Trattativa__c();
        theTrattativa.Cliente__c = acc.Id;
        theTrattativa.RecordTypeId=mapRTInfo.get(Cost.recTypeTrattBozza).getRecordTypeId();
        theTrattativa.Famiglia_Articolo__c = Cost.FAMIGLIA;
        //theTrattativa.Tipo_Trattativa__c = Cost.NEGOZIAZIONE_01;
        theTrattativa.Modalita_Recupero__c = 'MR00';
        theTrattativa.Canale__c = Cost.CANALE_SELLOUT;
        theTrattativa.Descrizione__c='Test';
        theTrattativa.Anno_Dal__c=String.valueOf(dtFuture.year());
        theTrattativa.Anno_Al__c=String.valueOf(dtFuture.year());
        theTrattativa.Mese_Dal__c='01';
        theTrattativa.Mese_Al__c='12';
        theTrattativa.Fase__c='07';
        //theTrattativa.TrattativaOneShot__c= false; BICSWITCHON , il flag non verrà più utilizzato
        theTrattativa.Sede_Invio_MO_NC__c=acc.Id;
        theTrattativa.Fatturato_Completato__c = false;
        theTrattativa.Z_Approv_scost1__c = false;
        theTrattativa.UltimoPeriodoScostamento__c = 0;
        theTrattativa.Tipo_Trattativa__c = '11';
        theTrattativa.Template_Promo__c = true;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        theTrattativa.Periodo_Dal__c = dtFrom;
        theTrattativa.Periodo_Al__c = dtTo;
        theTrattativa.GG_Punto_Vendita__c = acc.Id;//BICSWITCHON
        theTrattativa.Motivo_Spesa__c = '23';//BICSWITCHON
        theTrattativa.Sede_Invio_MO_NC__c = acc.Id;//BICSWITCHON
        insert theTrattativa;

        Id standardPricebookId = Test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;
        Product2 product = new Product2();
        product.Name = 'product';
        product.ProductCode = 'CIV.';
        product.IsActive = true;
        product.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert product;
        Z_Righe_MDN__c Rmdn = new Z_Righe_MDN__c();
        Rmdn.Name = 'Test';
        Rmdn.Trattativa__c = theTrattativa.Id;
        Rmdn.Z_Prodotto__c =product.Id;
        insert Rmdn;

        Campaign camp = new Campaign();
        camp.Name = 'Test check campagna';
        camp.Status = 'Aperta';
        camp.StartDate = Date.today() - 30;
        camp.Type = 'Promozione';
        camp.Z_Tipo_Promozione__c = '07';
        camp.Z_TargetTipo__c = 'Tutti';
        camp.CondizioneFissa__c = 'Sconto Finale';
        camp.IsActive = true;
        camp.EndDate = dtToday.addDays(2);
        camp.Template_Promo_TO__c =theTrattativa.Id;
        insert camp;

        Trattativa__c trat2 = new Trattativa__c();
        trat2.Fase__c = '03';
        trat2.Famiglia_Articolo__c='Famiglia';
        trat2.Tipo_Trattativa__c = '11';
        trat2.Modalita_Recupero__c='MR00';
        trat2.Canale__c='Sell out';
        trat2.Descrizione__c='Test';
        trat2.Cliente__c= acc.Id;
        trat2.GG_Punto_Vendita__c = acc.Id;
        trat2.Sede_Invio_MO_NC__c = acc.Id;
        trat2.Motivo_Spesa__c='21';
        trat2.Anno_Dal__c='2019';
        trat2.Anno_Al__c='2020';
        trat2.Mese_Al__c='11';
        trat2.Mese_Dal__c='11';
        trat2.RecordTypeId=Schema.SObjectType.Trattativa__c.getRecordTypeInfosByDeveloperName().get('Bozza').getRecordTypeId();


        trat2.Periodo_Dal__c = Date.today();
        trat2.Periodo_Al__c = Date.today().addDays(1);

        insert trat2;
        Test.stopTest();
    }

    @IsTest
    public static void test01(){

        Campaign camp = [SELECT Id FROM Campaign LIMIT 1];
        Account acc = [SELECT Id FROM Account LIMIT 1];
        Z_Progetto__c p1 = [SELECT Id FROM Z_Progetto__c LIMIT 1];

        Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.AccountId=acc.Id;
        opp.DaAssegnare__c=true;
        opp.StageName='Negoziazione';
        opp.CloseDate= Date.today().addDays(20);
        opp.Periodo_di_competenza_al__c= Date.today().addDays(1);
        opp.Periodo_di_competenza_dal__c= Date.today();
        opp.RecordTypeId= Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Promo').getRecordTypeId();
        opp.Campagna_promozionale__c = camp.Id;
        insert opp;
        Test.startTest();
        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND SobjectType='Trattativa__c' LIMIT 1];

        Trattativa__c trat2 = new Trattativa__c();
        trat2.Fase__c = '03';
        trat2.Famiglia_Articolo__c='Famiglia';
        trat2.Tipo_Trattativa__c = '11';
        trat2.Modalita_Recupero__c='MR00';
        trat2.Canale__c='Sell out';
        trat2.Descrizione__c='Test';
        trat2.Cliente__c= acc.Id;
        trat2.GG_Punto_Vendita__c = acc.Id;
        trat2.Sede_Invio_MO_NC__c = acc.Id;
        trat2.Motivo_Spesa__c='21';
        trat2.Anno_Dal__c='2019';
        trat2.Anno_Al__c='2020';
        trat2.Mese_Al__c='11';
        trat2.Mese_Dal__c='11';
        trat2.RecordTypeId=listRt[0].Id;
        trat2.Opportunita__c = opp.Id;

        trat2.Periodo_Dal__c = Date.today();
        trat2.Periodo_Al__c = Date.today().addDays(1);
        insert trat2;

        opp = [SELECT Id, Z_IdProg__c FROM Opportunity LIMIT 1];
        opp.Z_IdProg__c = p1.Id;

        opp.Check_Aggiornamento_Manuale__c = true;

        update opp;
        Test.stopTest();

        /*delete trat2;
        delete opp;*/

        //VariabiliStatiche var = new VariabiliStatiche();
    }

    @IsTest
    public static void test02(){

        Account acc = [SELECT Id FROM Account LIMIT 1];
        Z_Progetto__c p1 = [SELECT Id FROM Z_Progetto__c LIMIT 1];
        Trattativa__c trat2 = [SELECT Id, Opportunita__c FROM Trattativa__c ORDER BY CreatedDate DESC LIMIT 1];
        VariabiliStatiche.runTriggerTrattative=false;
        Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.AccountId=acc.Id;
        opp.DaAssegnare__c=true;
        opp.StageName='Qualifica';
        opp.CloseDate= Date.today().addDays(1);
        opp.Periodo_di_competenza_al__c= Date.today().addDays(1);
        opp.Periodo_di_competenza_dal__c= Date.today();
        opp.RecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByDeveloperName().get('Cliente').getRecordTypeId();
        opp.Z_IdProg__c = p1.Id;
        Test.startTest();
        insert opp;

        trat2.Opportunita__c = opp.Id;
        trat2.Fase__c='03';
        update trat2;

        /*Opportunity opp1 = new Opportunity();
        opp1.Id = opp.Id;
        opp1.Z_IdProg__c = p1.Id;
        VariabiliStatiche.runTriggerTrattative=false;
        update opp1;
        VariabiliStatiche.runTriggerTrattative=true;*/

        delete trat2;
        delete opp;
        Test.stopTest();
    }
}