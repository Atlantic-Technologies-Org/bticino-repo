/**
 * Created by Antonio Presti on 23/03/2020.
 */
@IsTest
public with sharing class Test_RicalcolaDatiEconomiciController {

    @TestSetup
    public static void setup(){
        Test.startTest();
        Id pricebookId = Test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c();
        cs.StandardPricebookID__c=pricebookId;
        insert cs;
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;

        //SLantini added to fix test class
        Utility__c utCS = TestMethod_Data.createUtilityCS();
        insert utCS;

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
        acc1.Z_IDCliente__c = '01-123';
        insert acc1;

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c' LIMIT 1];

        Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.AccountId=acc1.Id;
        opp.DaAssegnare__c=true;
        opp.StageName='Qualifica';
        opp.CloseDate= date.today().addDays(1);
        opp.Stato__c = 'Vendita';
        opp.Tipologia_di_progetto__c = 'Nuovo';
        /*insert opp;*/

        //SLantini commented to fix test class
        /*Opportunity opp1 = new Opportunity();
        opp1.Name = 'Test';
        opp1.AccountId=acc1.Id;
        opp1.DaAssegnare__c=true;
        opp1.StageName='Qualifica';
        opp1.CloseDate= date.today().addDays(1);
        opp1.Stato__c = 'Vendita';
        opp1.Tipologia_di_progetto__c = 'Nuovo';
        insert new List<Opportunity>{opp1,opp};*/
        insert opp;

        Trattativa__c trat = new Trattativa__c();
        trat.Fase__c = '06';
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
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        trat.Periodo_Dal__c = dtFrom;
        trat.Periodo_Al__c = dtTo;
        trat.Opportunita__c = opp.Id;
        /*insert trat;*/

        Trattativa__c trat1 = new Trattativa__c();
        trat1.Fase__c = '05';
        trat1.Famiglia_Articolo__c='Famiglia';
        trat1.Tipo_Trattativa__c = '05';
        trat1.Modalita_Recupero__c='MR02';
        trat1.Canale__c='Sell out';
        trat1.Descrizione__c='Test';
        trat1.Cliente__c= acc1.Id;
        trat1.GG_Punto_Vendita__c = acc1.Id;
        trat1.Sede_Invio_MO_NC__c = acc1.Id;
        trat1.Motivo_Spesa__c='21';
        trat1.Anno_Dal__c='2019';
        trat1.Anno_Al__c='2020';
        trat1.Mese_Al__c='11';
        trat1.Mese_Dal__c='11';
        trat1.RecordTypeId=listRt[0].Id;
        trat1.Periodo_Dal__c =Date.today().addDays(-3);
        trat1.Periodo_Al__c =Date.today().addDays(+3);
        trat1.Opportunita__c = opp.Id;
        insert new List<Trattativa__c>{trat,trat1};
        Test.stopTest();
    }

    @IsTest
    public static void testValorizzaDatiEconomici(){
        List<Opportunity> oppIds = [SELECT Id FROM Opportunity LIMIT 1];
        List<Trattativa__c> tratIds = [SELECT Id FROM Trattativa__c LIMIT 2];


            Z_Progetto__c p1 = new Z_Progetto__c();
            p1.z_account__c= [SELECT Id FROM Account LIMIT 1].Id;
            p1.name= 'ZZ_Prg_Prova';
            p1.z_tipo_di_opportunita__c='LAVORO';
            p1.z_stato_dell_opportunit__c='IN PROGETTAZIONE';
            p1.z_apertura_effettiva_del_progetto__c=Date.today();
            p1.z_mercato__c='TERZIARIO';
            p1.z_settore_di_mercato__c='STRUTTURE SPORTIVE';
            p1.Z_Categoria_Lavoro__c = 'STADIO';
            p1.z_potenziale_ie__c=17000;
            p1.z_indirizzo__c='via Brioschi';
            p1.z_citta__c='Varese';
            p1.z_cap__c='21100';
            p1.z_provincia__c='VA';
            p1.z_nazione__c='IT';
            p1.Trimestre_primo_ordine__c = 'Q3 - 2025';
            p1.Z_Fonte_Opportunita__c = 'Nessuna Fonte';
            p1.Z_Tipo_Lavoro__c = 'Nuovo';
            p1.Z_RegionCompetenza__c = 'R02';
            p1.Z_Chiusura_Prevista_Progetto__c = Date.Today();
            p1.Z_Potenziale_IE__c = 100;
            p1.Z_NumCivico__c = '35';
            insert p1;


            Opportunity opp1 = new Opportunity(Id = oppIds.get(0).Id);
            opp1.Z_IdProg__c = p1.Id;
            update opp1;


            Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Gruppo').getRecordTypeId();

            Product2 prod = new Product2(
                    Name = 'Product X',
                    ProductCode = 'Pro-X',
                    isActive = true,
                    RecordTypeId = RecordTypeProduct,
                    FamigliaProgetto__c = 'Altro'
            );
            insert prod;

        Test.startTest();
            Z_Righe_MDN__c riga = new Z_Righe_MDN__c();
            riga.Name = 'righe';
            riga.Trattativa__c = tratIds.get(1).Id;
            riga.Z_Prodotto__c = prod.Id;
            riga.Z_Contributo__c = 200;
            riga.Z_NC_Oneshot__c = 'causale';
            riga.Z_Prezzo_RR__c=10;
            riga.Z_Sconto_Base__c = 10;
            riga.Z_Sconto_GG__c = 10;
            riga.Z_Scost_Listini__c = 25;

            insert riga;



        RicalcolaDatiEconomiciController.valorizzaDatiEconomici(opp1.Z_IdProg__c);
        RicalcolaDatiEconomiciController.valorizzaDatiEconomici(null);
        Test.stopTest();
    }

    @IsTest
    public static void testValorizzaDatiEconomiciEmptyQuery(){
        List<Opportunity> oppIds = [SELECT Id FROM Opportunity LIMIT 1];
        List<Trattativa__c> tratIds = [SELECT Id FROM Trattativa__c LIMIT 2];



        Z_Progetto__c p1 = new Z_Progetto__c();
        p1.z_account__c= [SELECT Id FROM Account LIMIT 1].Id;
        p1.name= 'ZZ_Prg_Prova';
        p1.z_tipo_di_opportunita__c='LAVORO';
        p1.z_stato_dell_opportunit__c='IN PROGETTAZIONE';
        p1.z_apertura_effettiva_del_progetto__c=Date.today();
        p1.z_mercato__c='TERZIARIO';
        p1.z_settore_di_mercato__c='STRUTTURE SPORTIVE';
        p1.Z_Categoria_Lavoro__c = 'STADIO';
        p1.z_potenziale_ie__c=17000;
        p1.z_indirizzo__c='via Brioschi';
        p1.z_citta__c='Varese';
        p1.z_cap__c='21100';
        p1.z_provincia__c='VA';
        p1.z_nazione__c='IT';
        p1.Trimestre_primo_ordine__c = 'Q3 - 2025';
        p1.Z_Fonte_Opportunita__c = 'Nessuna Fonte';
        p1.Z_Tipo_Lavoro__c = 'Nuovo';
        p1.Z_RegionCompetenza__c = 'R02';
        p1.Z_Chiusura_Prevista_Progetto__c = Date.Today();
        p1.Z_Potenziale_IE__c = 100;
        p1.Z_NumCivico__c = '35';
        insert p1;


        Opportunity opp1 = new Opportunity(Id = oppIds.get(0).Id);
        opp1.Z_IdProg__c = p1.Id;
        update opp1;

        Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Gruppo').getRecordTypeId();
        Test.startTest();
        Product2 prod = new Product2(
                Name = 'Product X',
                ProductCode = 'Pro-X',
                isActive = true,
                RecordTypeId = RecordTypeProduct,
                FamigliaProgetto__c = 'Altro'
        );
        insert prod;

        Z_Righe_MDN__c riga = new Z_Righe_MDN__c();
        riga.Name = 'righe';
        riga.Trattativa__c = tratIds.get(0).Id;
        riga.Z_Contributo__c = 200;
        riga.Z_Prodotto__c = prod.Id;
        riga.Z_NC_Oneshot__c = 'causale';
        riga.Z_Prezzo_RR__c=10;
        riga.Z_Sconto_Base__c = 10;
        riga.Z_Sconto_GG__c = 10;
        riga.Z_Scost_Listini__c = 25;

        insert riga;



        RicalcolaDatiEconomiciController.valorizzaDatiEconomici(opp1.Z_IdProg__c);
        Test.stopTest();
    }

}