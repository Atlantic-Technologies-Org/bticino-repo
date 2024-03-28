@isTest
public class TEST_TrattativaHandler {
    @isTest
    public static void TestvalorizzaVendutoOli(){
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;

        Account accgg = new Account();
        accgg.Z_Da_Prospect__c = true;
        accgg.Z_Codice_Servizi__c= '15645';
        accgg.Z_Descrizione_Nazione__c = nazione.Id;
        accgg.Z_Stato_Fatt__c = true;
        accgg.Name = 'accgg';
        accgg.Z_Partita_IVA__c = '05042160969';
        accgg.Z_Codice_Fiscale__c = '';
        accgg.BillingStreet = 'VIA PROVA 27';
        accgg.BillingCity = 'MILANO';
        accgg.BillingPostalCode = '21100';
        accgg.BillingState = 'MI';
        accgg.BillingCountry = 'IT';
        accgg.Z_CAP_Sede_Legale__c = '21019';
        accgg.Z_Localita_sede_legale__c = 'MIlano';
        accgg.Z_Provincia_sede_legale__c = 'MI';
        accgg.BillingCountry = 'IT';
        accgg.Z_Macrocategoria__c = 'ST';
        accgg.Z_Stato_Fatt__c = false;
        accgg.Z_MacroCat__c='GG';
        accgg.Z_Sede_Principale__c=true;
        accgg.Z_IDCliente__c = '001-23';
        accgg.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        accgg.sede_invio_NC__c = true;//BICSWITCHON
        accgg.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert accgg;

        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = false;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '05042160969';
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
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc;


        Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.AccountId=acc.Id;
        opp.DaAssegnare__c=true;
        opp.StageName='Qualifica';
        opp.CloseDate= date.today().addDays(1);
        opp.Stato__c = 'Gara';
        insert opp;

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '03';
        tratt.Opportunita__c = opp.Id;
        tratt.Famiglia_Articolo__c='Famiglia';
        tratt.Tipo_Trattativa__c = '05';
        tratt.Modalita_Recupero__c='MR02';
        tratt.Canale__c='Sell out';
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Motivo_Spesa__c='21';
        tratt.Anno_Dal__c='2019';
        tratt.Anno_Al__c='2020';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11';
        tratt.GG_Punto_Vendita__c=accgg.Id;
        tratt.Sede_Invio_MO_NC__c=accgg.Id;
        tratt.RecordTypeId=listRt[0].Id;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;
        insert tratt;
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;
        Product2 product = new Product2();
        product.Name = 'product';
        product.ProductCode = 'CIV.';
        product.IsActive = true;
        product.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert product;

        PricebookEntry pbEntry = [SELECT id FROM PricebookEntry WHERE Product2Id = :product.Id];
        OpportunityLineItem oli = new OpportunityLineItem(
                OpportunityId = opp.Id,
                Quantity = 5,
                PricebookEntryId = pbEntry.Id,
                TotalPrice = 120,
                PrezzoNetto__c = true,
                NettoIQ__c=5
        );
        insert oli;
        Test.startTest();
        Z_Righe_MDN__c Rmdn = new Z_Righe_MDN__c();
        Rmdn.Name = 'Test';
        Rmdn.Trattativa__c = tratt.Id;
        Rmdn.Trattativa__c = tratt.Id;
        Rmdn.Z_Prodotto__c = product.Id;
        Rmdn.PesoFatturatoTarget__c = oli.Id+'|1';
        Rmdn.Z_Fatt_Target_Famiglia__c =100;
        insert Rmdn;
        VariabiliStatiche.runTriggerTrattative = true;
        Z_Erogazione_NC__c erogazione = new Z_Erogazione_NC__c();
        erogazione.Trattativa__c=tratt.Id;
        erogazione.Z_Importo__c=1000;
        erogazione.Z_Grossista__c=acc.Id;
        erogazione.Z_Data_erogazione__c = date.today();
        insert erogazione;

        tratt.Revoca__c=true;
        tratt.Fatturato_Completato__c = true;
        update tratt;
        tratt.Revoca__c=false;
        tratt.Fatturato_Completato__c = false;
        tratt.Modalita_Recupero__c='MR01';

        update tratt;
        tratt.Revoca__c=true;
        tratt.Fatturato_Completato__c = true;
        update tratt;

        Test.stopTest();
    }
    @isTest
    public static void TestCheckRevocaFlag(){
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;

        Account accgg = new Account();
        accgg.Z_Da_Prospect__c = true;
        accgg.Z_Codice_Servizi__c= '15645';
        accgg.Z_Descrizione_Nazione__c = nazione.Id;
        accgg.Z_Stato_Fatt__c = true;
        accgg.Name = 'accgg';
        accgg.Z_Partita_IVA__c = '05042160969';
        accgg.Z_Codice_Fiscale__c = '';
        accgg.BillingStreet = 'VIA PROVA 27';
        accgg.BillingCity = 'MILANO';
        accgg.BillingPostalCode = '21100';
        accgg.BillingState = 'MI';
        accgg.BillingCountry = 'IT';
        accgg.Z_CAP_Sede_Legale__c = '21019';
        accgg.Z_Localita_sede_legale__c = 'MIlano';
        accgg.Z_Provincia_sede_legale__c = 'MI';
        accgg.BillingCountry = 'IT';
        accgg.Z_Macrocategoria__c = 'ST';
        accgg.Z_Stato_Fatt__c = false;
        accgg.Z_MacroCat__c='GG';
        accgg.Z_Sede_Principale__c=true;
        accgg.Z_IDCliente__c = '001-23';
        accgg.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        accgg.sede_invio_NC__c = true;//BICSWITCHON
        accgg.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert accgg;

        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = false;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '05042160969';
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
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc;


        Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.AccountId=acc.Id;
        opp.DaAssegnare__c=true;
        opp.StageName='Qualifica';
        opp.CloseDate= date.today().addDays(1);
        opp.Stato__c = 'Gara';
        insert opp;

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '03';
        tratt.Opportunita__c = opp.Id;
        tratt.Famiglia_Articolo__c='Famiglia';
        tratt.Tipo_Trattativa__c = '05';
        tratt.Modalita_Recupero__c='MR02';
        tratt.Canale__c='Sell out';
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Motivo_Spesa__c='21';
        tratt.Anno_Dal__c='2019';
        tratt.Anno_Al__c='2020';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11';
        tratt.GG_Punto_Vendita__c=accgg.Id;
        tratt.Sede_Invio_MO_NC__c=accgg.Id;
        tratt.RecordTypeId=listRt[0].Id;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;
        insert tratt;
        VariabiliStatiche.runTriggerTrattative = true;
        Z_Erogazione_NC__c erogazione = new Z_Erogazione_NC__c();
        erogazione.Trattativa__c=tratt.Id;
        erogazione.Z_Importo__c=1000;
        erogazione.Z_Grossista__c=acc.Id;
        erogazione.Z_Data_erogazione__c = date.today();
        insert erogazione;

        tratt.Revoca__c=true;
        tratt.Fatturato_Completato__c = true;
        update tratt;
        tratt.Revoca__c=false;
        tratt.Fatturato_Completato__c = false;
        tratt.Modalita_Recupero__c='MR01';
        Test.startTest();
        update tratt;
        tratt.Revoca__c=true;
        tratt.Fatturato_Completato__c = true;
        update tratt;
        Test.stopTest();
    }
    @isTest
    public static void TestaccountChange(){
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
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '05042160969';
        acc.Z_Codice_Fiscale__c = 'ertert54e45e456e';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_MacroCat__c = 'GG';
        acc.Z_Stato_Fatt__c=false;
        acc.Z_IdCliente__c='9999-000';
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc;

        Account accgg = new Account();
        accgg.Z_Da_Prospect__c = true;
        accgg.Z_Codice_Servizi__c= '15645';
        accgg.Z_Descrizione_Nazione__c = nazione.Id;

        accgg.Name = 'accgg';
        accgg.Z_Partita_IVA__c = '05042160969';
        accgg.Z_Codice_Fiscale__c = '';
        accgg.BillingStreet = 'VIA PROVA 27';
        accgg.BillingCity = 'MILANO';
        accgg.BillingPostalCode = '21100';
        accgg.BillingState = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_CAP_Sede_Legale__c = '21019';
        accgg.Z_Localita_sede_legale__c = 'VARESE';
        accgg.Z_Provincia_sede_legale__c = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_Macrocategoria__c = 'ST';
        accgg.Z_Stato_Fatt__c = false;
        accgg.Z_MacroCat__c='GG';
        accgg.Z_Sede_Principale__c=true;
        accgg.Z_IDCliente__c = '001-23';
        accgg.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        accgg.sede_invio_NC__c = true;//BICSWITCHON
        accgg.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert accgg;

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '03';
        tratt.Famiglia_Articolo__c='Famiglia';
        tratt.Tipo_Trattativa__c = '05';
        tratt.Modalita_Recupero__c='MR02';
        tratt.Canale__c='Sell out';
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Motivo_Spesa__c='21';
        tratt.Anno_Dal__c='2019';
        tratt.Anno_Al__c='2020';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11';
        tratt.Ricalcola__c=false;
        tratt.RecordTypeId=listRt[0].Id;
        tratt.GG_Punto_Vendita__c = accgg.Id;
        tratt.Sede_Invio_MO_NC__c = accgg.Id;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;
        insert tratt;
        VariabiliStatiche.runTriggerTrattative = true;
        //BICSWITCHON
        id standardPricebookId = test.getStandardPricebookId();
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
        Rmdn.Trattativa__c = tratt.Id;
        Rmdn.Z_Prodotto__c =product.Id;
        insert Rmdn;
        Test.startTest();
        tratt.Ricalcola__c = true;
        update tratt;
        Test.stopTest();
    }


    @isTest
    public static void chiusuratrattativa(){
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

        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '05042160969';
        acc.Z_Codice_Fiscale__c = '05042160969';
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
        acc.Z_Stato_Fatt__c = false;
        acc.Z_MacroCat__c='GG';

        acc.Z_Sede_Principale__c=true;
        acc.Z_IDCliente__c = '001-01';
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc;

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '03';
        tratt.Famiglia_Articolo__c='Famiglia';
        tratt.Tipo_Trattativa__c = '01';
        tratt.Modalita_Recupero__c='MR02';
        tratt.Canale__c='Sell In';
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Motivo_Spesa__c='21';
        tratt.Anno_Dal__c='2019';
        tratt.Anno_Al__c='2020';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11';
        tratt.GG_Punto_Vendita__c = acc.Id;
        tratt.Sede_Invio_MO_NC__c=acc.Id;
        tratt.RecordTypeId=listRt[0].Id;
        tratt.Fatturato_Completato__c = true;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;
        insert tratt;
        VariabiliStatiche.runTriggerTrattative = true;
        tratt.Erogazione_Terminata__c = false;
        tratt.Tipo_Trattativa__c = '01';
        tratt.Modalita_Recupero__c='MR01';
        tratt.Canale__c='Sell In';
        update tratt;

        Test.startTest();
        tratt.Erogazione_Terminata__c = false;
        tratt.Tipo_Trattativa__c = '08';
        tratt.Modalita_Recupero__c='MR03';
        tratt.Canale__c='Sell In';
        update tratt;
        Test.stopTest();
    }


    @isTest
    public static void TestCheckModalitaRecupero(){
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;
        List<Profile> prof = [SELECT Id, Name FROM Profile WHERE Name = 'Z_FTC_MKT'];
        List<User> u3 = [SELECT Id FROM User WHERE UserName IN ('fabio.vivoli@bticino.it.quality','fabio.vivoli@bticino.com','fabio.vivoli@bticino.it.bicswitch')];
        Z_Abilitazioni_MDN__c abil = new Z_Abilitazioni_MDN__c();
        abil.Z_Attiva__c=true;
        abil.Z_Region__c='M3';
        abil.Z_MDN__c ='05';
        abil.Z_ModalitaRecupero__c='MR02';
        abil.Z_BloccoCreazioneDa__c=date.today().addDays(-1);
        abil.Z_BloccoCreazioneA__c=date.today().addDays(1);
        //abil.Z_PermettiAnnoSuccessivo__c=true;
        insert abil;
        Z_Abilitazione_Profili_MDN__c abilProf = new Z_Abilitazione_Profili_MDN__c();
        abilProf.Z_Nome_profilo__c=prof[0].Name;//'Z_FTC_MKT';
        abilProf.Z_Operazione__c='Creazione';
        abilProf.Abilitazioni_MDN__c=abil.Id;
        abilProf.Z_Id_profilo__c=prof[0].Id;
        insert abilProf;
        Z_Soglia_Approvazione__c soglia = new Z_Soglia_Approvazione__c();
        soglia.Z_Valore_dal__c=2;
        soglia.Z_MDN__c='05';
        soglia.Z_Id_Ruolo_Rich__c=null;
        soglia.Z_Solo_Responsabili__c=false;
        insert soglia;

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
        acc.Z_Partita_IVA__c = '05042160969';
        acc.Z_Codice_Fiscale__c = 'ertert54e45e456e';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        //acc.Z_Macrocategoria__c = 'ST';
        acc.Z_MacroCat__c = 'GG';
        acc.Z_Stato_Fatt__c=false;
        acc.Z_IdCliente__c='9999-000';
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc;
        System.runAs(u3[0]) {
            List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
            List<RecordType> listRt1 = [SELECT Id FROM RecordType WHERE Name='Sellout Continuativa Aperta' AND sObjectType='Trattativa__c'];
            Trattativa__c tratt = new Trattativa__c();
            tratt.Fase__c = '03';
            tratt.Famiglia_Articolo__c='Famiglia';
            tratt.Tipo_Trattativa__c = '05';
            tratt.Modalita_Recupero__c='MR02';
            tratt.Canale__c='Sell out';
            tratt.Descrizione__c='Test';
            tratt.Cliente__c=acc.Id;
            tratt.Motivo_Spesa__c='21';
            tratt.Anno_Dal__c='2019';
            tratt.Anno_Al__c='2020';
            tratt.Mese_Al__c='11';
            tratt.Mese_Dal__c='11';
            tratt.RecordTypeId=listRt[0].Id;
            tratt.Sede_Invio_MO_NC__c = acc.Id;
            Date dtToday 	= Date.today();
            Date dtFrom		= dtToday.addDays(-3);
            Date dtTo		= dtToday.addDays(10);
            tratt.Periodo_Dal__c = dtFrom;
            tratt.Periodo_Al__c = dtTo;
            tratt.GG_Punto_Vendita__c = acc.Id;
            try{//BICSWITCHON
                insert tratt;
                VariabiliStatiche.runTriggerTrattative = true;
            }catch(Exception e){

            }
        }
        abil.Z_PermettiAnnoSuccessivo__c=true;
        update abil;
        System.runAs(u3[0]) {
            List<RecordType> listRt2 = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
            List<RecordType> listRt12 = [SELECT Id FROM RecordType WHERE Name='Sellout Continuativa Aperta' AND sObjectType='Trattativa__c'];
            Trattativa__c tratt1 = new Trattativa__c();
            tratt1.Fase__c = '03';
            tratt1.Famiglia_Articolo__c='Famiglia';
            tratt1.Tipo_Trattativa__c = '05';
            tratt1.Modalita_Recupero__c='MR02';
            tratt1.Canale__c='Sell out';
            tratt1.Descrizione__c='Test';
            tratt1.Cliente__c=acc.Id;
            tratt1.Motivo_Spesa__c='21';
            tratt1.Anno_Dal__c='2019';
            tratt1.Anno_Al__c='2020';
            tratt1.Mese_Al__c='11';
            tratt1.Mese_Dal__c='11';
            tratt1.Periodo_Al__c=date.today().addDays(1);
            tratt1.Periodo_Dal__c=date.today();
            tratt1.RecordTypeId=listRt2[0].Id;
            tratt1.Sede_Invio_MO_NC__c = acc.Id;
            tratt1.GG_Punto_Vendita__c = acc.Id;
            Date dtToday 	= Date.today();
            Date dtFrom		= dtToday.addDays(-3);
            Date dtTo		= dtToday.addDays(10);
            tratt1.Periodo_Dal__c = dtFrom;
            tratt1.Periodo_Al__c = dtTo;
            //insert tratt1;
            //update tratt1;
        }
    }

    @isTest
    public static void bloccoErogazione(){
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;

        Account accgg = new Account();
        accgg.Z_Da_Prospect__c = true;
        accgg.Z_Codice_Servizi__c= '15645';
        accgg.Z_Descrizione_Nazione__c = nazione.Id;

        accgg.Name = 'accgg';
        accgg.Z_Partita_IVA__c = '05042160969';
        accgg.Z_Codice_Fiscale__c = '';
        accgg.BillingStreet = 'VIA PROVA 27';
        accgg.BillingCity = 'MILANO';
        accgg.BillingPostalCode = '21100';
        accgg.BillingState = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_CAP_Sede_Legale__c = '21019';
        accgg.Z_Localita_sede_legale__c = 'VARESE';
        accgg.Z_Provincia_sede_legale__c = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_Macrocategoria__c = 'ST';
        accgg.Z_Stato_Fatt__c = false;
        accgg.Z_MacroCat__c='GG';
        accgg.Z_Sede_Principale__c=true;
        accgg.Z_IDCliente__c = '001-23';
        accgg.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        accgg.sede_invio_NC__c = true;//BICSWITCHON
        accgg.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert accgg;
        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = false;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '05042160969';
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
        acc.Z_IDCliente__c = '9999-000';
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc;

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '05';//'03';
        tratt.Famiglia_Articolo__c='Famiglia';
        tratt.Tipo_Trattativa__c = '01';
        tratt.Modalita_Recupero__c='MR02';
        tratt.Canale__c='Sell out';
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Motivo_Spesa__c='21';
        tratt.Anno_Dal__c='2019';
        tratt.Anno_Al__c='2020';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11';
        tratt.Periodo_Al__c = date.newInstance(2019, 12, 12);
        //tratt.TrattativaOneShot__c=true; BICSWITCHON , il flag non verrà più utilizzato
        tratt.GG_Punto_Vendita__c = accgg.Id;
        tratt.RecordTypeId=listRt[0].Id;
        tratt.Sede_Invio_MO_NC__c = accgg.Id;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;
        insert tratt;
        VariabiliStatiche.runTriggerTrattative = true;
    }
    @isTest
    public static void setDettaglioRighe(){
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Account accgg = new Account();
        accgg.Z_Da_Prospect__c = true;
        accgg.Z_Codice_Servizi__c= '15645';
        accgg.Z_Descrizione_Nazione__c = nazione.Id;

        accgg.Name = 'accgg';
        accgg.Z_Partita_IVA__c = '05042160969';
        accgg.Z_Codice_Fiscale__c = '00182541005';
        accgg.BillingStreet = 'VIA PROVA 27';
        accgg.BillingCity = 'MILANO';
        accgg.BillingPostalCode = '21100';
        accgg.BillingState = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_CAP_Sede_Legale__c = '21019';
        accgg.Z_Localita_sede_legale__c = 'VARESE';
        accgg.Z_Provincia_sede_legale__c = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_Macrocategoria__c = 'ST';
        accgg.Z_Stato_Fatt__c = false;
        accgg.Z_MacroCat__c='GG';
        accgg.Z_Sede_Principale__c=true;
        accgg.Z_IDCliente__c = '001-23';
        accgg.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        accgg.sede_invio_NC__c = true;//BICSWITCHON
        accgg.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert accgg;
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
        acc.Z_Partita_IVA__c = '05042160969';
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
        acc.Z_IDCliente__c = '9999-000';
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc;

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '03';
        tratt.Famiglia_Articolo__c='Famiglia';
        tratt.Tipo_Trattativa__c = '05';
        tratt.Modalita_Recupero__c='MR02';
        tratt.Canale__c='Sell out';
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Motivo_Spesa__c='21';
        tratt.Anno_Dal__c='2019';
        tratt.Anno_Al__c='2020';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11';
        tratt.RecordTypeId=listRt[0].Id;
        tratt.GG_Punto_Vendita__c = accgg.Id;
        tratt.Sede_Invio_MO_NC__c=accgg.Id;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;
        insert tratt;
        VariabiliStatiche.runTriggerTrattative = true;
        //BICSWITCHON
        id standardPricebookId = test.getStandardPricebookId();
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
        Rmdn.Trattativa__c = tratt.Id;
        Rmdn.Z_Prodotto__c = product.Id;
        insert Rmdn;



        tratt.Fase__c = '02';
        Test.startTest();
        update tratt;
        tratt.Fase__c = '03';
        tratt.Tipo_Trattativa__c = cost.NEGOZIAZIONE_08;
        update tratt;

        tratt.Fase__c = '02';
        update tratt;

        Z_Righe_MDN__c Rmdn2 = new Z_Righe_MDN__c();
        Rmdn2.Name = 'Test2';
        Rmdn2.Trattativa__c = tratt.Id;
        Rmdn2.Z_Prodotto__c = product.Id;
        insert Rmdn2;
        tratt.Fase__c = '03';
        update tratt;

        tratt.Fase__c = '02';
        update tratt;

        /*tratt.Fase__c = '03';
        update tratt;
        delete Rmdn2;
        tratt.Fase__c = '02';
        update tratt;*/



        /* BICSWITCHON
        tratt.Tipo_Trattativa__c = '03';
         tratt.Modalita_recupero__c='MR04';
         tratt.Motivo_Spesa__c = '29';
         tratt.Canale__c='Sell in';
         tratt.Fase__c = '03';
         update tratt;
         system.debug('pretest');

         tratt.Fase__c = '02';
         update tratt;*/

        /* Z_Righe_MDN__c Rmdn3 = new Z_Righe_MDN__c();
         Rmdn3.Name = 'Test3';
         Rmdn3.Trattativa__c = tratt.Id;
         insert Rmdn3;

         tratt.Fase__c = '03';
         update tratt;

         tratt.Fase__c = '02';
         update tratt;

         tratt.Canale__c='Sell out';
         tratt.Famiglia_Articolo__c = 'Famiglia';
         tratt.Tipo_Trattativa__c = '08';
         tratt.Modalita_recupero__c='MR01';
         tratt.Fase__c = '03';
         tratt.Motivo_Spesa__c = '20';
         update tratt;

         tratt.Fase__c = '02';
         update tratt;
 */
        Test.stopTest();

    }

    @isTest
    public static void testValidCampaign(){
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Account accgg = new Account();
        accgg.Z_Da_Prospect__c = true;
        accgg.Z_Codice_Servizi__c= '15645';
        accgg.Z_Descrizione_Nazione__c = nazione.Id;

        accgg.Name = 'accgg';
        accgg.Z_Partita_IVA__c = '05042160969';
        accgg.Z_Codice_Fiscale__c = '00182541005';
        accgg.BillingStreet = 'VIA PROVA 27';
        accgg.BillingCity = 'MILANO';
        accgg.BillingPostalCode = '21100';
        accgg.BillingState = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_CAP_Sede_Legale__c = '21019';
        accgg.Z_Localita_sede_legale__c = 'VARESE';
        accgg.Z_Provincia_sede_legale__c = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_Macrocategoria__c = 'ST';
        accgg.Z_Stato_Fatt__c = false;
        accgg.Z_MacroCat__c='GG';
        accgg.Z_Sede_Principale__c=true;
        accgg.Z_IDCliente__c = '001-23';
        accgg.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        accgg.sede_invio_NC__c = true;//BICSWITCHON
        accgg.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert accgg;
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
        acc.Z_Partita_IVA__c = '05042160969';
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
        acc.Z_IDCliente__c = '9999-000';
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc;

        Campaign camp = new Campaign();
        camp.Name = 'Test check campagna';
        camp.Status = 'Aperta';
        camp.StartDate = date.Today() - 30;
        camp.Type = 'Promozione';
        camp.Z_Tipo_Promozione__c = '07';
        camp.Z_TargetTipo__c = 'Tutti';
        camp.IsActive = true;
        Date dtToday = date.today();
        camp.EndDate = dtToday.addDays(2);
        camp.CondizioneFissa__c = 'Sconto Finale';
        insert camp;

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '02';
        tratt.Famiglia_Articolo__c='Famiglia';
        tratt.Tipo_Trattativa__c = '05';
        tratt.Modalita_Recupero__c='MR02';
        tratt.Canale__c='Sell out';
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Motivo_Spesa__c='21';
        tratt.Anno_Dal__c='2019';
        tratt.Anno_Al__c='2020';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11';
        tratt.RecordTypeId=listRt[0].Id;
        tratt.GG_Punto_Vendita__c = accgg.Id;
        tratt.Sede_Invio_MO_NC__c=accgg.Id;
        //Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;
        //tratt.CampaignId__c = campCS.Id;
        insert tratt;
        VariabiliStatiche.runTriggerTrattative = true;

        //BICSWITCHON
        id standardPricebookId = test.getStandardPricebookId();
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
        Rmdn.Trattativa__c = tratt.Id;
        rmdn.Promozione__c = camp.Id;
        rmdn.Z_Prodotto__c = product.Id;
        insert Rmdn;
        Test.startTest();
        /*Z_Righe_MDN__c Rmdn2 = new Z_Righe_MDN__c();
        Rmdn2.Name = 'Test 2';
        Rmdn2.Trattativa__c = tratt.Id;
        rmdn2.Promozione__c = camp.Id;
        rmdn2.Z_Prodotto__c = product.Id;
        insert Rmdn2;*/

        Try{

            tratt.Fase__c = '05';
            tratt.Approvazione_scostamento__c = 'Approvata';
            update tratt;
            System.debug('tttt ' + tratt.Periodo_Al__c);
            tratt.Periodo_Al__c = tratt.Periodo_Al__c.addMonths(4);
            System.debug('tttt ' + tratt.Periodo_Al__c);
            update tratt;
        }catch(Exception e){
            System.debug('eccezione voluta per coprire la classe');
        }
        Map<Id,Trattativa__c> mapTrat = new Map<Id,Trattativa__c>([SELECT Id,Fase__c, (SELECT Id FROM Righe_MDN__r) FROM Trattativa__c]);
        List<Trattativa__c> listTrat = (List<Trattativa__c>) JSON.deserialize(JSON.serialize(mapTrat.values()), List<Trattativa__c>.class);
        for(Id tratId : mapTrat.keySet()){
            mapTrat.get(tratId).Fase__c = '02';
        }
        System.debug('mapTrat ' + mapTrat);
        List<User> u3 = [SELECT Id FROM User WHERE UserName IN ('fabio.vivoli@bticino.it.quality','fabio.vivoli@bticino.com','fabio.vivoli@bticino.it.bicswitch')];
        System.runAs(u3[0]){
            TrattativaHandler.checkValidCampaign(listTrat,mapTrat);
        }

        Test.stopTest();


    }

    @isTest
    public static void testValidCampaign2(){
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Account accgg = new Account();
        accgg.Z_Da_Prospect__c = true;
        accgg.Z_Codice_Servizi__c= '15645';
        accgg.Z_Descrizione_Nazione__c = nazione.Id;

        accgg.Name = 'accgg';
        accgg.Z_Partita_IVA__c = '05042160969';
        accgg.Z_Codice_Fiscale__c = '00182541005';
        accgg.BillingStreet = 'VIA PROVA 27';
        accgg.BillingCity = 'MILANO';
        accgg.BillingPostalCode = '21100';
        accgg.BillingState = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_CAP_Sede_Legale__c = '21019';
        accgg.Z_Localita_sede_legale__c = 'VARESE';
        accgg.Z_Provincia_sede_legale__c = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_Macrocategoria__c = 'ST';
        accgg.Z_Stato_Fatt__c = false;
        accgg.Z_MacroCat__c='GG';
        accgg.Z_Sede_Principale__c=true;
        accgg.Z_IDCliente__c = '001-23';
        accgg.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        accgg.sede_invio_NC__c = true;//BICSWITCHON
        accgg.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert accgg;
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
        acc.Z_Partita_IVA__c = '05042160969';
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
        acc.Z_IDCliente__c = '9999-000';
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc;

        Campaign camp = new Campaign();
        camp.Name = 'Test check campagna';
        camp.Status = Cost.STATO_CAMPAGNA_PIANIFICATO;
        camp.StartDate = date.Today() - 30;
        camp.Type = 'Promozione';
        camp.Z_Tipo_Promozione__c = '07';
        camp.Z_TargetTipo__c = 'Tutti';
        camp.IsActive = true;
        Date dtToday = date.today();
        camp.EndDate = dtToday.addDays(-2);
        camp.CondizioneFissa__c = 'Sconto Finale';
        insert camp;

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '02';
        tratt.Famiglia_Articolo__c='Famiglia';
        tratt.Tipo_Trattativa__c = '05';
        tratt.Modalita_Recupero__c='MR02';
        tratt.Canale__c='Sell out';
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Motivo_Spesa__c='21';
        tratt.Anno_Dal__c='2019';
        tratt.Anno_Al__c='2020';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11';
        tratt.RecordTypeId=listRt[0].Id;
        tratt.GG_Punto_Vendita__c = accgg.Id;
        tratt.Sede_Invio_MO_NC__c=accgg.Id;
        //Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;
        tratt.CampaignId__c = camp.Id;
        insert tratt;
        VariabiliStatiche.runTriggerTrattative = true;
        //BICSWITCHON
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;
        Product2 product = new Product2();
        product.Name = 'product';
        product.ProductCode = 'CIV.';
        product.IsActive = true;
        product.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert product;

        Test.startTest();
        Z_Righe_MDN__c Rmdn = new Z_Righe_MDN__c();
        Rmdn.Name = 'Test';
        Rmdn.Trattativa__c = tratt.Id;
        //rmdn.Promozione__c = camp.Id;
        rmdn.Z_Prodotto__c = product.Id;
        insert Rmdn;

        Try{

            tratt.Fase__c = '05';
            update tratt;
        }catch(Exception e){
            System.debug('eccezione voluta per coprire la classe');
        }

        Test.stopTest();


    }
/*
    @isTest
    public static void updateFlagScontoMerce1(){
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
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '05042160969';
        acc.Z_Codice_Fiscale__c = 'ertert54e45e456e';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_MacroCat__c = 'GG';
        acc.Z_Stato_Fatt__c=false;
        acc.Z_IdCliente__c='9999-000';
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc;

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '02';
        tratt.Famiglia_Articolo__c='Famiglia';
        tratt.Tipo_Trattativa__c = '05';
        tratt.Modalita_Recupero__c='MR02';
        tratt.Canale__c='Sell out';
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Motivo_Spesa__c='21';
        tratt.Anno_Dal__c='2019';
        tratt.Anno_Al__c='2020';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11';
        tratt.GG_Punto_Vendita__c = acc.Id;
        tratt.RecordTypeId=listRt[0].Id;
        tratt.Sede_Invio_MO_NC__c = acc.Id;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;
        tratt.MDN_CG_Propagata__c = false;//BICSWITCHON
        tratt.Z_Approv_scost1__c = false;//BICSWITCHON

        insert tratt;
        VariabiliStatiche.runTriggerTrattative = true;
        //BICSWITCHON
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;
        Product2 product = new Product2();
        product.Name = 'product';
        product.ProductCode = 'CIV.';
        product.IsActive = true;
        product.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert product;
        //BICSWITCHON
        Z_Righe_MDN__c Rmdn = new Z_Righe_MDN__c();
        Rmdn.Name = 'Test';
        Rmdn.Trattativa__c = tratt.Id;
        Rmdn.Z_Fatt_Pot__c = 20;
        Rmdn.Recupero_effettivo__c = 12;
        Rmdn.Recupero_Stimato__c = 10;
        Rmdn.Z_Prodotto__c = product.Id;
        insert Rmdn;
        Z_Fatturato_Periodo__c fatt = new Z_Fatturato_Periodo__c();
        fatt.Z_Righe_MDN__c = Rmdn.id;
        fatt.Z_Fatt_Pot__c= 0.2;
        //fatt.Z_Dal__c = Date.newInstance(dtFuture.year(),01,01);
        fatt.Z_Dal__c = Date.newInstance(dtToday.year(), dtToday.month(), dtToday.day() - 5);
        fatt.Z_Al__c = Date.newInstance(dtToday.year(), dtToday.month(), dtToday.day() - 3);
        insert fatt;
        MDN__c mdn = new MDN__c();//BICSWITCHON
        mdn.Sogliascostamento1__c=0.1;//BICSWITCHON
        mdn.Sogliascostamento2__c=0.3;//BICSWITCHON
        insert mdn;//BICSWITCHON

        List<Trattativa__c> tartList = new List<Trattativa__c>();
        tratt = [SELECT id,MDN_CG_Propagata__c,Fase__c,Scostamento__c,Z_Approv_scost1__c,FatturatoPotenziale__c from Trattativa__c where id =:tratt.Id];

        tartList.add(tratt);
        Map<Id,Trattativa__c> tratMap = new Map<Id,Trattativa__c>();
        Trattativa__c tratt2 = tratt.clone();
        tratt2.Fase__c = '05';
        tratMap.put(tratt.Id, tratt2);

        TrattativaHandler.soglia1Scost(tartList,tratMap);
        tratt.ApprovalProcessAccess__c = true;
        try{
            update tratt;
        }catch(Exception e){}
    }
    */
    @isTest
    public static void notificaChiusuraDaFlusso(){
        Test.startTest();
        Email__c emCS = new Email__c();
        emCS.Name='Test';
        emCS.MailChiusFattFlusso__c='VF_ChiusFattFlusso';
        emCS.MailChiusErogFlusso__c='VF_ChiusErogFlusso';
        insert emCS;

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
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '05042160969';
        acc.Z_Codice_Fiscale__c = 'ertert54e45e456e';
        acc.BillingStreet = 'VIA PROVA 27';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '21100';
        acc.BillingState = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'VARESE';
        acc.Z_Provincia_sede_legale__c = 'VA';
        acc.BillingCountry = 'IT';
        acc.Z_MacroCat__c = 'GG';
        acc.Z_Stato_Fatt__c=false;
        acc.Z_IdCliente__c='9999-000';
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc;

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '03';
        tratt.Famiglia_Articolo__c='Famiglia';
        tratt.Tipo_Trattativa__c = '06';
        tratt.Modalita_Recupero__c='MR01';
        tratt.Canale__c='Sell out';
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Motivo_Spesa__c='21';
        tratt.Anno_Dal__c='2019';
        tratt.Anno_Al__c='2020';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11';
        tratt.GG_Punto_Vendita__c = acc.Id;
        tratt.RecordTypeId=listRt[0].Id;
        tratt.IntegrationFlow__c =false;
        tratt.Erogazione_Terminata__c = false;
        tratt.Sede_Invio_MO_NC__c=acc.Id;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;
        insert tratt;
        VariabiliStatiche.runTriggerTrattative = true;
        VariabiliStatiche.runChiusuraDaFlusso = false;
        tratt.IntegrationFlow__c =true;
        tratt.Erogazione_Terminata__c = true;
        update tratt;
        Test.stopTest();
    }
    @isTest
    public static void testDeleteTratt(){
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;

        Account accgg = new Account();
        accgg.Z_Da_Prospect__c = true;
        accgg.Z_Codice_Servizi__c= '15645';
        accgg.Z_Descrizione_Nazione__c = nazione.Id;

        accgg.Name = 'accgg';
        accgg.Z_Partita_IVA__c = '05042160969';
        accgg.Z_Codice_Fiscale__c = '';
        accgg.BillingStreet = 'VIA PROVA 27';
        accgg.BillingCity = 'MILANO';
        accgg.BillingPostalCode = '21100';
        accgg.BillingState = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_CAP_Sede_Legale__c = '21019';
        accgg.Z_Localita_sede_legale__c = 'VARESE';
        accgg.Z_Provincia_sede_legale__c = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_Macrocategoria__c = 'ST';
        accgg.Z_Stato_Fatt__c = false;
        accgg.Z_MacroCat__c='GG';
        accgg.Z_Sede_Principale__c=true;
        accgg.Z_IDCliente__c = '001-23';
        accgg.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        accgg.sede_invio_NC__c = true;//BICSWITCHON
        accgg.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert accgg;

        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = false;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '05042160969';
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
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc;

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '05';//'03';
        tratt.Famiglia_Articolo__c='Famiglia';
        tratt.Tipo_Trattativa__c = '01';
        tratt.Modalita_Recupero__c='MR02';
        tratt.Canale__c='Sell out';
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Motivo_Spesa__c='21';
        tratt.Anno_Dal__c='2019';
        tratt.Anno_Al__c='2020';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11';
        tratt.Periodo_Al__c = date.newInstance(2019, 12, 12);
        //tratt.TrattativaOneShot__c=true; BICSWITCHON , il flag non verrà più utilizzato
        tratt.GG_Punto_Vendita__c = accgg.Id;
        tratt.RecordTypeId=listRt[0].Id;
        tratt.Sede_Invio_MO_NC__c = accgg.id;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;
        insert tratt;
        VariabiliStatiche.runTriggerTrattative = true;
        Map<Id,Trattativa__c> trattToNegoz = new Map<Id,Trattativa__c>();
        trattToNegoz.put(tratt.Id, tratt);

        //BICSWITCHON
        id standardPricebookId = test.getStandardPricebookId();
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
        Rmdn.Trattativa__c = tratt.Id;
        Rmdn.Z_Prodotto__c = product.Id;
        insert Rmdn;

        List<Trattativa__c> listTratt = new List<Trattativa__c>();

        //delete tratt;
        //throw new MyException('ATTENZIONE: puoi cancellare la Trattativa solo se è in Fase di Negoziazione!');
        //Boolean expectedExceptionThrown =  e.getMessage().contains('ATTENZIONE: puoi cancellare la Trattativa solo se è in Fase di Negoziazione!') ? true : false;
        //System.AssertEquals(expectedExceptionThrown, true);

        Test.startTest();

        TrattativaHandler.deleteTratt(listTratt);

        Test.stopTest();
    }

    //BICSWITCHON
    @isTest
    public static void testCreaFatturato(){
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;

        Account accgg = new Account();
        accgg.Z_Da_Prospect__c = true;
        accgg.Z_Codice_Servizi__c= '15645';
        accgg.Z_Descrizione_Nazione__c = nazione.Id;
        accgg.Name = 'accgg';
        accgg.Z_Partita_IVA__c = '05042160969';
        accgg.Z_Codice_Fiscale__c = '';
        accgg.BillingStreet = 'VIA PROVA 27';
        accgg.BillingCity = 'MILANO';
        accgg.BillingPostalCode = '21100';
        accgg.BillingState = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_CAP_Sede_Legale__c = '21019';
        accgg.Z_Localita_sede_legale__c = 'VARESE';
        accgg.Z_Provincia_sede_legale__c = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_Macrocategoria__c = 'ST';
        accgg.Z_Stato_Fatt__c = false;
        accgg.Z_MacroCat__c='GG';
        accgg.Z_Sede_Principale__c=true;
        accgg.Z_IDCliente__c = '001-23';
        accgg.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        accgg.sede_invio_NC__c = true;//BICSWITCHON
        accgg.sede_invio_extrasconto__c = true;//BICSWITCHON
        /*insert accgg;*/

        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = false;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '05042160969';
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
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        /*insert acc;*/
        insert new List<Account>{accgg,acc};

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '03';
        tratt.Famiglia_Articolo__c='Famiglia';
        tratt.Tipo_Trattativa__c = '01';
        tratt.Modalita_Recupero__c='MR02';
        tratt.Canale__c='Sell out';
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Motivo_Spesa__c='21';
        tratt.Anno_Dal__c='2023';
        tratt.Anno_Al__c='2023';
        tratt.Mese_Al__c='05';
        tratt.Mese_Dal__c='11';
        tratt.Da_cumulare__c=false;
        tratt.GG_Punto_Vendita__c = accgg.Id;
        tratt.RecordTypeId=listRt[0].Id;
        tratt.Sede_Invio_MO_NC__c = accgg.id;
        Date dtFrom		= date.newInstance(2023, 05, 12);
        Date dtTo		= date.newInstance(2023, 11, 12);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;
        insert tratt;
        VariabiliStatiche.runTriggerTrattative = true;
        //BICSWITCHON
        id standardPricebookId = test.getStandardPricebookId();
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
        Rmdn.Trattativa__c = tratt.Id;
        Rmdn.Z_Prodotto__c = product.Id;
        Rmdn.PesoFatturatoTarget__c=tratt.Id+'|1;';

        insert Rmdn;

        Test.startTest();
        Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
        req.setObjectId(tratt.Id);
        Approval.process(req);

        Test.stopTest();
    }
//BICSWITCHON
    @isTest
    public static void testCreaFatturato2(){
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;

        Account accgg = new Account();
        accgg.Z_Da_Prospect__c = true;
        accgg.Z_Codice_Servizi__c= '15645';
        accgg.Z_Descrizione_Nazione__c = nazione.Id;

        accgg.Name = 'accgg';
        accgg.Z_Partita_IVA__c = '05042160969';
        accgg.Z_Codice_Fiscale__c = '';
        accgg.BillingStreet = 'VIA PROVA 27';
        accgg.BillingCity = 'MILANO';
        accgg.BillingPostalCode = '21100';
        accgg.BillingState = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_CAP_Sede_Legale__c = '21019';
        accgg.Z_Localita_sede_legale__c = 'VARESE';
        accgg.Z_Provincia_sede_legale__c = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_Macrocategoria__c = 'ST';
        accgg.Z_Stato_Fatt__c = false;
        accgg.Z_MacroCat__c='GG';
        accgg.Z_Sede_Principale__c=true;
        accgg.Z_IDCliente__c = '001-23';
        accgg.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        accgg.sede_invio_NC__c = true;//BICSWITCHON
        accgg.sede_invio_extrasconto__c = true;//BICSWITCHON
        /*insert accgg;*/

        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = false;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '05042160969';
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
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        /*insert acc;*/
        insert new List<Account>{accgg,acc};

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '03';
        tratt.Famiglia_Articolo__c='Famiglia';
        tratt.Tipo_Trattativa__c = '01';
        tratt.Modalita_Recupero__c='MR02';
        tratt.Canale__c='Sell out';
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Motivo_Spesa__c='21';
        tratt.Anno_Dal__c='2023';
        tratt.Anno_Al__c='2023';
        tratt.Mese_Al__c='05';
        tratt.Mese_Dal__c='11';
        tratt.Da_cumulare__c=false;
        tratt.GG_Punto_Vendita__c = accgg.Id;
        tratt.RecordTypeId=listRt[0].Id;
        tratt.Sede_Invio_MO_NC__c = accgg.id;
        Date dtFrom		= date.newInstance(2023, 05, 12);
        Date dtTo		= date.newInstance(2023, 11, 12);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;
        insert tratt;
        VariabiliStatiche.runTriggerTrattative = true;
        //BICSWITCHON
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;
        Product2 product = new Product2();
        product.Name = 'product';
        product.ProductCode = 'CIV.';
        product.IsActive = true;
        product.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
        insert product;

        delete cs;

        Opportunity opp = TestMethod_Data.createOptyNew('Qualifica', 'Sell out', 'Famiglia');
        opp.Stato__c = 'Gara';
        insert opp;

        PricebookEntry pbEntry = [SELECT id FROM PricebookEntry WHERE Product2Id = :product.Id];

        OpportunityLineItem oli = new OpportunityLineItem(
                OpportunityId = opp.Id,
                Quantity = 5,
                PricebookEntryId = pbEntry.Id,
                TotalPrice = 120,
                PrezzoNetto__c = true,
                NettoIQ__c=5
        );
        insert oli;

        Z_Righe_MDN__c Rmdn = new Z_Righe_MDN__c();
        Rmdn.Name = 'Test';
        Rmdn.Trattativa__c = tratt.Id;
        Rmdn.Trattativa__c = tratt.Id;
        Rmdn.Z_Prodotto__c = product.Id;
        Rmdn.PesoFatturatoTarget__c = oli.Id+'|1';
        Test.startTest();
        insert Rmdn;

        Test.stopTest();
    }
    //BICSWITCHON
    @isTest
    public static void testArticolo(){
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;

        Account accgg = new Account();
        accgg.Z_Da_Prospect__c = true;
        accgg.Z_Codice_Servizi__c= '15645';
        accgg.Z_Descrizione_Nazione__c = nazione.Id;

        accgg.Name = 'accgg';
        accgg.Z_Partita_IVA__c = '05042160969';
        accgg.Z_Codice_Fiscale__c = '';
        accgg.BillingStreet = 'VIA PROVA 27';
        accgg.BillingCity = 'MILANO';
        accgg.BillingPostalCode = '21100';
        accgg.BillingState = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_CAP_Sede_Legale__c = '21019';
        accgg.Z_Localita_sede_legale__c = 'VARESE';
        accgg.Z_Provincia_sede_legale__c = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_Macrocategoria__c = 'ST';
        accgg.Z_Stato_Fatt__c = false;
        accgg.Z_MacroCat__c='GG';
        accgg.Z_Sede_Principale__c=true;
        accgg.Z_IDCliente__c = '001-23';
        accgg.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        accgg.sede_invio_NC__c = true;//BICSWITCHON
        accgg.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert accgg;

        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = false;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '05042160969';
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
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc;

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '03';
        tratt.Famiglia_Articolo__c='Articolo';
        tratt.Tipo_Trattativa__c = '03';
        tratt.Modalita_Recupero__c='MR04';
        tratt.Canale__c='Sell in';
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Motivo_Spesa__c='25';
        tratt.Anno_Dal__c='2020';
        tratt.Anno_Al__c='2020';
        tratt.Mese_Al__c='05';
        tratt.Mese_Dal__c='11';
        tratt.Da_cumulare__c=false;
        tratt.GG_Punto_Vendita__c = accgg.Id;
        tratt.RecordTypeId=listRt[0].Id;
        tratt.Sede_Invio_MO_NC__c = accgg.id;
        Date dtFrom		= date.newInstance(2020, 05, 12);
        Date dtTo		= date.newInstance(2020, 11, 12);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;
        insert tratt;
        VariabiliStatiche.runTriggerTrattative = true;
        //BICSWITCHON
        id standardPricebookId = test.getStandardPricebookId();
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
        Rmdn.Trattativa__c = tratt.Id;
        Rmdn.Z_Prodotto__c = product.Id;
        insert Rmdn;


    }
    @isTest
    public static void setDettaglioRighe2(){
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Account accgg = new Account();
        accgg.Z_Da_Prospect__c = true;
        accgg.Z_Codice_Servizi__c= '15645';
        accgg.Z_Descrizione_Nazione__c = nazione.Id;

        accgg.Name = 'accgg';
        accgg.Z_Partita_IVA__c = '05042160969';
        accgg.Z_Codice_Fiscale__c = '00182541005';
        accgg.BillingStreet = 'VIA PROVA 27';
        accgg.BillingCity = 'MILANO';
        accgg.BillingPostalCode = '21100';
        accgg.BillingState = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_CAP_Sede_Legale__c = '21019';
        accgg.Z_Localita_sede_legale__c = 'VARESE';
        accgg.Z_Provincia_sede_legale__c = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_Macrocategoria__c = 'ST';
        accgg.Z_Stato_Fatt__c = false;
        accgg.Z_MacroCat__c='GG';
        accgg.Z_Sede_Principale__c=true;
        accgg.Z_IDCliente__c = '001-23';
        accgg.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        accgg.sede_invio_NC__c = true;//BICSWITCHON
        accgg.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert accgg;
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
        acc.Z_Partita_IVA__c = '05042160969';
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
        acc.Z_IDCliente__c = '9999-000';
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc;

        List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
        Trattativa__c tratt = new Trattativa__c();
        tratt.Fase__c = '03';
        tratt.Famiglia_Articolo__c='Articolo';
        tratt.Tipo_Trattativa__c = '05';
        tratt.Modalita_Recupero__c='MR02';
        tratt.Canale__c='Sell out';
        tratt.Descrizione__c='Test';
        tratt.Cliente__c=acc.Id;
        tratt.Motivo_Spesa__c='21';
        tratt.Anno_Dal__c='2019';
        tratt.Anno_Al__c='2020';
        tratt.Mese_Al__c='11';
        tratt.Mese_Dal__c='11';
        tratt.RecordTypeId=listRt[0].Id;
        tratt.GG_Punto_Vendita__c = accgg.Id;
        tratt.Sede_Invio_MO_NC__c=accgg.Id;
        Date dtToday 	= Date.today();
        Date dtFrom		= dtToday.addDays(-3);
        Date dtTo		= dtToday.addDays(10);
        tratt.Periodo_Dal__c = dtFrom;
        tratt.Periodo_Al__c = dtTo;
        insert tratt;
        VariabiliStatiche.runTriggerTrattative = true;
        //BICSWITCHON
        id standardPricebookId = test.getStandardPricebookId();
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
        Rmdn.Trattativa__c = tratt.Id;
        Rmdn.Z_Prodotto__c = product.Id;
        insert Rmdn;


        Test.startTest();
        tratt.Fase__c = '02';
        update tratt;

        tratt.Fase__c = '03';
        tratt.Tipo_Trattativa__c = cost.NEGOZIAZIONE_08;
        update tratt;

        tratt.Fase__c = '02';
        update tratt;

        Z_Righe_MDN__c Rmdn2 = new Z_Righe_MDN__c();
        Rmdn2.Name = 'Test2';
        Rmdn2.Trattativa__c = tratt.Id;
        Rmdn2.Z_Prodotto__c = product.Id;
        insert Rmdn2;
        tratt.Fase__c = '03';
        update tratt;

        tratt.Fase__c = '02';
        update tratt;

        /*tratt.Fase__c = '03';
        update tratt;
        delete Rmdn2;
        tratt.Fase__c = '02';
        update tratt;*/



        /* BICSWITCHON
        tratt.Tipo_Trattativa__c = '03';
         tratt.Modalita_recupero__c='MR04';
         tratt.Motivo_Spesa__c = '29';
         tratt.Canale__c='Sell in';
         tratt.Fase__c = '03';
         update tratt;
         system.debug('pretest');

         tratt.Fase__c = '02';
         update tratt;*/

        /* Z_Righe_MDN__c Rmdn3 = new Z_Righe_MDN__c();
         Rmdn3.Name = 'Test3';
         Rmdn3.Trattativa__c = tratt.Id;
         insert Rmdn3;

         tratt.Fase__c = '03';
         update tratt;

         tratt.Fase__c = '02';
         update tratt;

         tratt.Canale__c='Sell out';
         tratt.Famiglia_Articolo__c = 'Famiglia';
         tratt.Tipo_Trattativa__c = '08';
         tratt.Modalita_recupero__c='MR01';
         tratt.Fase__c = '03';
         tratt.Motivo_Spesa__c = '20';
         update tratt;

         tratt.Fase__c = '02';
         update tratt;
 */
        Test.stopTest();

    }

    @isTest
    public static void testCheck(){

        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;
        List<Profile> prof = [SELECT Id, Name FROM Profile WHERE Name = 'Z_FTC_MKT'];

        List<User> u3 = [SELECT Id FROM User WHERE UserName IN ('fabio.vivoli@bticino.it.quality','fabio.vivoli@bticino.com','fabio.vivoli@bticino.it.bicswitch')];
        Z_Abilitazioni_MDN__c abil = new Z_Abilitazioni_MDN__c();
        abil.Z_Attiva__c=true;
        abil.Z_Region__c='M3';
        abil.Z_MDN__c ='05';
        abil.Z_ModalitaRecupero__c='MR02';
        abil.Z_BloccoCreazioneDa__c=date.today().addDays(-1);
        abil.Z_BloccoCreazioneA__c=date.today().addDays(1);
        abil.Z_PermettiAnnoSuccessivo__c= true;
        //abil.Z_PermettiAnnoSuccessivo__c=true;
        insert abil;
        Z_Abilitazione_Profili_MDN__c abilProf = new Z_Abilitazione_Profili_MDN__c();
        abilProf.Z_Nome_profilo__c=prof[0].Name;//'Z_FTC_MKT';
        abilProf.Z_Operazione__c='Creazione';
        abilProf.Abilitazioni_MDN__c=abil.Id;
        abilProf.Z_Id_profilo__c=prof[0].Id;
        insert abilProf;
        Z_Soglia_Approvazione__c soglia = new Z_Soglia_Approvazione__c();
        soglia.Z_Valore_dal__c=2;
        soglia.Z_MDN__c='05';
        soglia.Z_Id_Ruolo_Rich__c=null;
        soglia.Z_Solo_Responsabili__c=false;
        insert soglia;

        Account accgg = new Account();
        accgg.Z_Da_Prospect__c = true;
        accgg.Z_Codice_Servizi__c= '15645';
        accgg.Z_Descrizione_Nazione__c = nazione.Id;

        accgg.Name = 'accgg';
        accgg.Z_Partita_IVA__c = '05042160969';
        accgg.Z_Codice_Fiscale__c = '';
        accgg.BillingStreet = 'VIA PROVA 27';
        accgg.BillingCity = 'MILANO';
        accgg.BillingPostalCode = '21100';
        accgg.BillingState = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_CAP_Sede_Legale__c = '21019';
        accgg.Z_Localita_sede_legale__c = 'VARESE';
        accgg.Z_Provincia_sede_legale__c = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_Macrocategoria__c = 'ST';
        accgg.Z_Stato_Fatt__c = false;
        accgg.Z_MacroCat__c='GG';
        accgg.Z_Sede_Principale__c=true;
        accgg.Z_IDCliente__c = '001-23';
        accgg.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        accgg.sede_invio_NC__c = true;//BICSWITCHON
        accgg.sede_invio_extrasconto__c = true;//BICSWITCHON
        /*insert accgg;*/

        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = false;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '05042160969';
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
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        /*insert acc;*/
        insert new List<Account>{accgg,acc};
        System.runAs(u3[0]){
            Opportunity opp = TestMethod_Data.createOptyNew('Qualifica', 'Sell out', 'Famiglia');
            opp.Stato__c = 'Gara';
            insert opp;
            List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
            Trattativa__c tratt = new Trattativa__c();
            tratt.Fase__c = '03';
            tratt.Famiglia_Articolo__c='Famiglia';
            tratt.Tipo_Trattativa__c = '05';
            tratt.Modalita_Recupero__c='MR02';
            tratt.Canale__c='Sell out';
            tratt.Descrizione__c='Test';
            tratt.Cliente__c=acc.Id;
            tratt.Motivo_Spesa__c='21';
            tratt.Anno_Dal__c='2024';
            tratt.Anno_Al__c='2024';
            tratt.Mese_Al__c='05';
            tratt.Mese_Dal__c='11';
            tratt.Da_cumulare__c=false;
            tratt.GG_Punto_Vendita__c = accgg.Id;
            tratt.RecordTypeId=listRt[0].Id;
            tratt.Sede_Invio_MO_NC__c = accgg.id;
            tratt.Opportunita__c = opp.Id;
            Date dtFrom		= date.newInstance(2024, 05, 12);
            Date dtTo		= date.newInstance(2024, 11, 12);
            tratt.Periodo_Dal__c = dtFrom;
            tratt.Periodo_Al__c = dtTo;
            insert tratt;
            VariabiliStatiche.runTriggerTrattative = true;
            //BICSWITCHON
            id standardPricebookId = test.getStandardPricebookId();
            PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
            insert cs;
            Product2 product = new Product2();
            product.Name = 'product';
            product.ProductCode = 'CIV.';
            product.IsActive = true;
            product.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
            insert product;

            delete cs;



            PricebookEntry pbEntry = [SELECT id FROM PricebookEntry WHERE Product2Id = :product.Id];

            OpportunityLineItem oli = new OpportunityLineItem(
                    OpportunityId = opp.Id,
                    Quantity = 5,
                    PricebookEntryId = pbEntry.Id,
                    TotalPrice = 120,
                    PrezzoNetto__c = true,
                    NettoIQ__c=5
            );
            insert oli;

            Z_Righe_MDN__c Rmdn = new Z_Righe_MDN__c();
            Rmdn.Name = 'Test';
            Rmdn.Trattativa__c = tratt.Id;
            Rmdn.Z_Prodotto__c = product.Id;
            Rmdn.PesoFatturatoTarget__c = oli.Id+'|1';
            Test.startTest();
            insert Rmdn;

            tratt.Fase__c = '08';
            update tratt;
            Test.stopTest();
        }
    }

    @isTest
    public static void testCheck2(){

        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;
        List<Profile> prof = [SELECT Id, Name FROM Profile WHERE Name = 'Z_FTC_MKT'];

        List<User> u3 = [SELECT Id FROM User WHERE UserName IN ('fabio.vivoli@bticino.it.quality','fabio.vivoli@bticino.com','fabio.vivoli@bticino.it.bicswitch')];
        Z_Abilitazioni_MDN__c abil = new Z_Abilitazioni_MDN__c();
        abil.Z_Attiva__c=true;
        abil.Z_Region__c='M3';
        abil.Z_MDN__c ='05';
        abil.Z_ModalitaRecupero__c='MR02';
        abil.Z_BloccoCreazioneDa__c=date.today().addDays(-1);
        abil.Z_BloccoCreazioneA__c=date.today().addDays(1);
        abil.Z_PermettiAnnoSuccessivo__c= true;
        //abil.Z_PermettiAnnoSuccessivo__c=true;
        insert abil;
        Z_Abilitazione_Profili_MDN__c abilProf = new Z_Abilitazione_Profili_MDN__c();
        abilProf.Z_Nome_profilo__c=prof[0].Name;//'Z_FTC_MKT';
        abilProf.Z_Operazione__c='Creazione';
        abilProf.Abilitazioni_MDN__c=abil.Id;
        abilProf.Z_Id_profilo__c=prof[0].Id;
        insert abilProf;
        Z_Soglia_Approvazione__c soglia = new Z_Soglia_Approvazione__c();
        soglia.Z_Valore_dal__c=2;
        soglia.Z_MDN__c='05';
        soglia.Z_Id_Ruolo_Rich__c=null;
        soglia.Z_Solo_Responsabili__c=false;
        insert soglia;

        Account accgg = new Account();
        accgg.Z_Da_Prospect__c = true;
        accgg.Z_Codice_Servizi__c= '15645';
        accgg.Z_Descrizione_Nazione__c = nazione.Id;

        accgg.Name = 'accgg';
        accgg.Z_Partita_IVA__c = '05042160969';
        accgg.Z_Codice_Fiscale__c = '';
        accgg.BillingStreet = 'VIA PROVA 27';
        accgg.BillingCity = 'MILANO';
        accgg.BillingPostalCode = '21100';
        accgg.BillingState = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_CAP_Sede_Legale__c = '21019';
        accgg.Z_Localita_sede_legale__c = 'VARESE';
        accgg.Z_Provincia_sede_legale__c = 'VA';
        accgg.BillingCountry = 'IT';
        accgg.Z_Macrocategoria__c = 'ST';
        accgg.Z_Stato_Fatt__c = false;
        accgg.Z_MacroCat__c='GG';
        accgg.Z_Sede_Principale__c=true;
        accgg.Z_IDCliente__c = '001-23';
        accgg.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        accgg.sede_invio_NC__c = true;//BICSWITCHON
        accgg.sede_invio_extrasconto__c = true;//BICSWITCHON
        /*insert accgg;*/

        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = false;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '05042160969';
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
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        /*insert acc;*/
        insert new List<Account>{accgg,acc};
        System.runAs(u3[0]){
            Opportunity opp = TestMethod_Data.createOptyNew('Qualifica', 'Sell out', 'Famiglia');
            opp.Stato__c = 'Gara';
            insert opp;
            List<RecordType> listRt = [SELECT Id FROM RecordType WHERE Name='Bozza' AND sObjectType='Trattativa__c'];
            Trattativa__c tratt = new Trattativa__c();
            tratt.Fase__c = '03';
            tratt.Famiglia_Articolo__c='Famiglia';
            tratt.Tipo_Trattativa__c = '05';
            tratt.Modalita_Recupero__c='MR02';
            tratt.Canale__c='Sell out';
            tratt.Descrizione__c='Test';
            tratt.Cliente__c=acc.Id;
            tratt.Motivo_Spesa__c='21';
            tratt.Anno_Dal__c='2021';
            tratt.Anno_Al__c='2021';
            tratt.Mese_Al__c='05';
            tratt.Mese_Dal__c='11';
            tratt.Da_cumulare__c=false;
            tratt.GG_Punto_Vendita__c = accgg.Id;
            tratt.RecordTypeId=listRt[0].Id;
            tratt.Sede_Invio_MO_NC__c = accgg.id;
            tratt.Opportunita__c = opp.Id;
            Date dtFrom		= date.newInstance(2022, 05, 12);
            Date dtTo		= date.newInstance(2022, 11, 12);
            tratt.Periodo_Dal__c = dtFrom;
            tratt.Periodo_Al__c = dtTo;
            Trattativa__c tratt2 = tratt.clone();
            insert new List<Trattativa__c>{tratt,tratt2};
            VariabiliStatiche.runTriggerTrattative = true;
            //BICSWITCHON
            id standardPricebookId = test.getStandardPricebookId();
            PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
            insert cs;
            Product2 product = new Product2();
            product.Name = 'product';
            product.ProductCode = 'CIV.';
            product.IsActive = true;
            product.RecordTypeId = Cost.RECORD_TYPE_MACROFAMIGLIA;
            insert product;

            delete cs;



            PricebookEntry pbEntry = [SELECT id FROM PricebookEntry WHERE Product2Id = :product.Id];

            OpportunityLineItem oli = new OpportunityLineItem(
                    OpportunityId = opp.Id,
                    Quantity = 5,
                    PricebookEntryId = pbEntry.Id,
                    TotalPrice = 120,
                    PrezzoNetto__c = true,
                    NettoIQ__c=5
            );
            insert oli;

            Z_Righe_MDN__c Rmdn = new Z_Righe_MDN__c();
            Rmdn.Name = 'Test';
            Rmdn.Trattativa__c = tratt.Id;
            Rmdn.Z_Prodotto__c = product.Id;
            Rmdn.PesoFatturatoTarget__c = oli.Id+'|1';
            Z_Righe_MDN__c rmdn2 = Rmdn.clone();
            rmdn2.Trattativa__c = tratt2.Id;
            Test.startTest();
            insert new List<Z_Righe_MDN__c>{Rmdn,rmdn2};

            tratt.Fase__c = '08';
            update tratt;
            Test.stopTest();
        }
    }

     @TestSetup
     public static void setupData(){
         Utility__c util = new Utility__c();
         util.AreeCompetenzaOwnerTrattativa__c = 'M1;M2;M3;M4';
         insert util;
     }
}