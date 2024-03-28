@isTest
public class TEST_PreventiviToArticoliMO {

    public static testMethod void test01(){
            Test.startTest();
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;

        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '10991860155';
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
        acc.Z_Macrocategoria__c = 'ST';
        acc.Z_MacroCat__c = 'GG';
        acc.Z_Stato_Fatt__c=false;
        acc.Z_IdCliente__c='9999-000';
        insert acc;

        Opportunity opty = new Opportunity();
        opty.Name='Test';
        opty.AccountId=acc.id;
        opty.stageName='Qualifica';
        opty.CloseDate=date.today().addDays(10);
        opty.Z_Tipo_Negoziazione__c=Cost.NEGOZIAZIONE_07;
        opty.Z_Canale__c=Cost.CANALE_SELLOUT;
        opty.Cantiere_provincia__c= 'RM';
        opty.Cantiere_citta__c= 'Roma';
        opty.Cantiere_Nazione__c= 'IT';
        //opty.Mercato__c = 'INDUSTRIALE';
        opty.Z_Settmerc__c='AUTOMAZIONE';
        //opty.Categoria_Progetto__c = 'QUADRI/AUTOMAZIONE';
        insert opty;



        Pricebook2 newprice = new Pricebook2();
        newprice.Name = Cost.LISTINO_RR+'%';
        newprice.IsActive = true;
        insert newprice;

        Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Squadra').getRecordTypeId();

        //Creazione di un prodotto di tipo Macrofamiglia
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
        Product2 gruppo = new Product2();
        gruppo.Name = 'My Gruppo';
        gruppo.IsActive = squadra.IsActive;
        gruppo.ProductCode = 'CIV.-20-1';
        gruppo.RecordTypeId = Cost.RECORD_TYPE_GRUPPO;
        gruppo.Z_Macrofamiglia__c = macrofamiglia.id;
        gruppo.Z_Squadra__c = squadra.id;
        insert gruppo;

        //Creazione di un sottogruppo
        Product2 sottogruppo = new Product2();
        sottogruppo.Name = 'My Sottogruppo';
        sottogruppo.IsActive = gruppo.IsActive;
        sottogruppo.ProductCode = 'CIV.-20-1-1';
        sottogruppo.RecordTypeId = Cost.RECORD_TYPE_SOTTOGRUPPO;
        sottogruppo.Z_Macrofamiglia__c = macrofamiglia.id;
        sottogruppo.Z_Squadra__c = squadra.id;
        sottogruppo.Z_Gruppo__c = gruppo.id;
        sottogruppo.Z_MDN__c = '05';
        insert sottogruppo;

        //Creazione di un articolo
        Product2 articolo = new Product2();
        articolo.Name = 'My Articolo';
        articolo.ProductCode = '12345';
        articolo.IsActive = sottogruppo.IsActive;
        articolo.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolo.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo.Z_Gruppo__c = gruppo.id;
        articolo.Z_Squadra__c = squadra.id;
        articolo.Z_Sottogruppo__c = sottogruppo.id;
        articolo.Z_MDN__c = '05';
        insert articolo;


        Product2 articolo2 = new Product2();
        articolo2.Name = 'My articolo2';
        articolo2.ProductCode = '34526';
        articolo2.IsActive = sottogruppo.IsActive;
        articolo2.RecordTypeId = Cost.RECORD_TYPE_ARTICOLO;
        articolo2.Z_Macrofamiglia__c = macrofamiglia.id;
        articolo2.Z_Gruppo__c = gruppo.id;
        articolo2.Z_Squadra__c = squadra.id;
        articolo2.Z_Sottogruppo__c = sottogruppo.id;
        articolo2.Z_MDN__c = '05';
        insert articolo2;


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
        tratt.GG_Punto_Vendita__c = acc.Id;
        tratt.Sede_Invio_MO_NC__c = acc.Id;
        insert tratt;

        List<PricebookEntry> listPb = new List<PricebookEntry>();

        PricebookEntry pbeStandard = new PricebookEntry();
        pbeStandard.IsActive = articolo.IsActive;
        pbeStandard.Pricebook2Id = Test.getStandardPricebookId();
        pbeStandard.Product2Id = articolo.Id;
        pbeStandard.UnitPrice = 0;
        listPb.add(pbeStandard);

        PricebookEntry pbentry = new PricebookEntry();
        pbentry.IsActive = articolo.IsActive;
        pbentry.Pricebook2Id = newprice.Id;
        pbentry.Product2Id = articolo.Id;
        pbentry.UnitPrice = 0;

        listPb.add(pbentry);


        PricebookEntry pbeStandard1 = new PricebookEntry();
        pbeStandard1.IsActive = articolo2.IsActive;
        pbeStandard1.Pricebook2Id = Test.getStandardPricebookId();
        pbeStandard1.Product2Id = articolo2.Id;
        pbeStandard1.UnitPrice = 0;

        listPb.add(pbeStandard1);

        PricebookEntry pbentry1 = new PricebookEntry();
        pbentry1.IsActive = articolo2.IsActive;
        pbentry1.Pricebook2Id = newprice.Id;
        pbentry1.Product2Id = articolo2.Id;
        pbentry1.UnitPrice = 0;
        listPb.add(pbentry1);

        insert listPb;

        Z_Listino__c listino = new Z_Listino__c();
        listino.Name='RR-Test';
        listino.Z_Listino__c=newprice.Id;//Test.getStandardPricebookId();
        insert listino;


        //Creo le righe
        Z_Righe_MDN__c riga = RigheMDN_Manager.createRigaMDN(articolo, tratt);
        riga.Z_Fatt_target_famiglia__c = 100;
        riga.Z_Sconto_Base__c = 10;
        riga.Trattativa__c = tratt.Id;
        riga.Z_Sconto__c = 15;
        riga.Z_GG_Rif__c = acc.Id;
        insert riga;


        Z_Preventivo_Testata__c prevTest = new Z_Preventivo_Testata__c();
        prevTest.Z_Account__c = acc.Id;
        prevTest.Name = 'test';
        prevTest.Z_Cod_Cliente__c = 'ggg';
        prevTest.Z_Rag_Soc_Tipre__c = 'Test';
        prevTest.OwnerId = UserInfo.getUserId();
        prevTest.Z_Descr_Prev__c = 'test';
        prevTest.Z_Data_Prev__c = system.today();
        insert prevTest;


        String codPrev_codCliente = prevTest.Name+'_'+prevTest.Z_Cod_Cliente__c;

        Z_Preventivo_Posizione__c prevPos = new Z_Preventivo_Posizione__c();
        prevPos.Z_Prodotto__c = articolo.Id;
        prevPos.Z_Preventivo_Testata__c = prevTest.Id;
        prevPos.Z_Quantit__c = 12;
        prevPos.Z_Sconto_1__c = 10;
        prevPos.Z_Sconto_2__c = 10;
        prevPos.Z_Sconto_3__c = 10;
        prevPos.Z_Aumento__c = 2;
        insert prevPos;

        //Creo un articolo MO
        Z_Articoli_MO__c artPrev = new Z_Articoli_MO__c();
        artPrev.Z_Cod_ArtMO__c = '10';
        artPrev.Z_Righe_MDN__c = riga.Id;
        artPrev.Trattativa__c = tratt.Id;
        artPrev.Name = 'riga.Z_Prodotto__r.Name';
        artPrev.Z_Prezzo_listino_RR__c = 10;
        artPrev.Z_ScontoMO__c = 10;
        artPrev.Z_Articolo_solo_omaggio__c = true;
        artPrev.Z_MO_impegnato__c = 100;
        artPrev.Z_MO_per_CF__c = 120;
        artPrev.Z_Prodotto__c = articolo2.Id;
        artPrev.Z_ScnPrev1__c = prevPos.Z_Sconto_1__c;
        artPrev.Z_ScnPrev2__c = prevPos.Z_Sconto_2__c;
        artPrev.Z_ScnPrev3__c = prevPos.Z_Sconto_3__c;
        artPrev.Z_Quantita__c = prevPos.Z_Quantit__c;
        insert artPrev;




        PageReference pageRef = Page.selezionePreventivo2;

        Test.setCurrentPage(pageRef);

        Apexpages.StandardController sc = new Apexpages.StandardController(tratt);
        ApexPages.currentPage().getParameters().put('idTrattativa',tratt.Id);
        ApexPages.currentPage().getParameters().put('idPreventivo',prevTest.Id);
        PreventiviToArticoliMO articoliMO = new PreventiviToArticoliMO(sc);

        articoliMO.aggiungiPreventivo();
        articoliMO.findPreventivi();
        articoliMO.codPrev_codCliente=prevTest.Id;
        articoliMO.findPreventivi();
        articoliMO.findAll();
        articoliMO.cancel();






        Test.stopTest();
    }
}