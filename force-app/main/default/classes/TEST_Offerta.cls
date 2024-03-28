@isTest
public class TEST_Offerta {

    @isTest
    public static void Test00(){
        VariabiliStatiche.runSalvaRichQuadriCorso = true;
        VariabiliStatiche.stopSalvaRichQuadriCorso = false;
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;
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
        acc.Z_Stato_Fatt__c = true;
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
        acc.Z_Macrocategoria__c = 'ST';
        insert acc;
        Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.AccountId=acc.Id;
        opp.DaAssegnare__c=true;
        opp.StageName='Qualifica';
        opp.CloseDate= date.today().addDays(1);
        opp.Stato__c = 'Vendita';
        insert opp;

        Pricebook2 newprice = new Pricebook2();
        newprice.Name = Cost.LISTINO_RR+'%';
        newprice.IsActive = true;
        insert newprice;

        Pricebook2 newprice2 = new Pricebook2();
        newprice2.Name = Cost.LISTINO_RR+'%%';
        newprice2.IsActive = true;
        insert newprice2;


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
        squadra.Z_MDN__c = '02';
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
        sottogruppo.Z_MDN__c = '02';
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
        articolo.Z_MDN__c = '02';
        insert articolo;


        PricebookEntry pbeStandard = new PricebookEntry();
        pbeStandard.IsActive = articolo.IsActive;
        pbeStandard.Pricebook2Id = Test.getStandardPricebookId();
        pbeStandard.Product2Id = articolo.Id;
        pbeStandard.UnitPrice = 0;
        insert pbeStandard;

        PricebookEntry pbentry = new PricebookEntry();
        pbentry.IsActive = articolo.IsActive;
        pbentry.Pricebook2Id = newprice.Id;
        pbentry.Product2Id = articolo.Id;
        pbentry.UnitPrice = 0;
        insert pbentry;


        String pbEstName = 'RR-Test';

        Z_Listino__c listino = new Z_Listino__c();
        listino.Name=pbEstName+'%';
        listino.Z_Listino__c=newprice2.Id;//Test.getStandardPricebookId();
        insert listino;

        Z_Listino__c listino2 = new Z_Listino__c();
        listino2.Name=pbEstName;
        listino2.Z_Listino__c=newprice.Id;//Test.getStandardPricebookId();
        insert listino2;

        Offerta__c offCS = new Offerta__c();
        offCS.Z_EnteVarQuadri__c = 'test';
        offCS.Z_CodaPreventivista__c = 'test2';
        insert offCS;

        Z_Offerta__c off = new Z_Offerta__c();

        off.Name = System.currentTimeMillis()+'-001';
        off.Z_Tipo__c='Da revisionare';
        off.Z_Normativa__c='Test old';
        off.Z_Listino__c = listino.Id;
        off.Z_Preventivista__c  = UserInfo.getUserId();
        off.Z_StatoRichiestaQuadri__c='In Approvazione';
        off.Opportunity__c = opp.Id;
        off.Z_GasMedicali__c=Cost.OFFERTA_GASMED_TESTALETTO;
        off.NegoziazioneAutomatica__c = false;
        off.Z_Stato__c = 'Da revisionare';
        insert off;
        off.Z_Stato__c = 'In Lavorazione';
        off.Z_Listino__c = listino2.Id;
        update off;

        Set<String> setListStdGG = new Set<String>();
        setListStdGG.add('listino');

        Set<Id> preventiviToProcessIdSet = new Set<Id>();
        preventiviToProcessIdSet.add(off.Id);

        Set<Id> idOptySet = new Set<Id>();
        idOptySet.add(opp.Id);

        Utility__c utCS = new Utility__c();
        utCs.Z_IntegrationUser__c = true;
        insert utCS;

        boolean isIntegrUser = utCs.Z_IntegrationUser__c;

        Z_Gruppo_offerta__c gruppoOff = new Z_Gruppo_offerta__c();
        gruppoOff.Name = 'Test';
        gruppoOff.Z_Offerta__c=off.Id;
        gruppoOff.Z_QuadroMontatoCablato__c=true;
        gruppoOff.Z_Quantita__c=1;
        insert gruppoOff;

        Z_RigaOfferta__c riga = new Z_RigaOfferta__c();
        riga.Z_GruppOfferta__c = gruppoOff.Id;
        riga.Z_Offerta__c=off.Id;
        riga.Z_Prodotto__c=articolo.Id;
        riga.Z_NON_BT_LG__c='No';
        riga.Z_Quantity__c = 12;
        riga.Z_PrezzoCommerciale__c=10;
        riga.Z_PrezzoVendita__c=null;
        riga.Z_MargineMedioGG__c=0.3;
        riga.Z_QtaMinAcq__c=1;
        riga.Z_ScontoCommerciale__c=0.3;
        riga.Z_NonFornibile__c=true;
        riga.Z_DimA__c=1;
        riga.Z_DimB__c=1;
        riga.Z_DimC__c=1;
        riga.Z_DimU__c=1;
        riga.GeneratedOliType__c='QMC';
        Test.startTest();
        insert riga;

        Map<Id,Map<String,String>> mapOffProdErr = new  Map<Id,Map<String,String>>();
        Map<String,String> mapProdErr = new Map<String,String>();
        Map<Id,List<String>>  mapListErr = new Map<Id,List<String>>();

        List<Z_Offerta__c> listOff = new List<Z_Offerta__c>([SELECT Id, Z_StatoRichiestaQuadri__c, Z_Variante_Quadri__c, Z_RichiestaPrevOrig__c, Opportunity__c, NegoziazioneAutomatica__c, Z_Stato__c, Z_Preventivista__c FROM Z_Offerta__c]);
        listOff.add(off);



        Offerta.CheckProdotti(listOff,mapOffProdErr, mapProdErr,  mapListErr);
        Test.stopTest();
    }
    @isTest
    public static void Test(){
        VariabiliStatiche.runSalvaRichQuadriCorso = true;
        VariabiliStatiche.stopSalvaRichQuadriCorso = false;
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;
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
        acc.Z_Stato_Fatt__c = true;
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
        acc.Z_Macrocategoria__c = 'ST';
        insert acc;
        Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.AccountId=acc.Id;
        opp.DaAssegnare__c=true;
        opp.StageName='Qualifica';
        opp.CloseDate= date.today().addDays(1);
        opp.Stato__c = 'Vendita';
        insert opp;


        Pricebook2 newprice = new Pricebook2();
        newprice.Name = Cost.LISTINO_RR+'%';
        newprice.IsActive = true;
        insert newprice;

        Pricebook2 newprice2 = new Pricebook2();
        newprice2.Name = Cost.LISTINO_RR+'%%';
        newprice2.IsActive = true;
        insert newprice2;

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
        squadra.Z_MDN__c = '02';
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
        sottogruppo.Z_MDN__c = '02';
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
        articolo.Z_MDN__c = '02';
        insert articolo;


        PricebookEntry pbeStandard = new PricebookEntry();
        pbeStandard.IsActive = articolo.IsActive;
        pbeStandard.Pricebook2Id = Test.getStandardPricebookId();
        pbeStandard.Product2Id = articolo.Id;
        pbeStandard.UnitPrice = 0;
        insert pbeStandard;

        PricebookEntry pbentry = new PricebookEntry();
        pbentry.IsActive = articolo.IsActive;
        pbentry.Pricebook2Id = newprice.Id;
        pbentry.Product2Id = articolo.Id;
        pbentry.UnitPrice = 0;
        insert pbentry;

        String pbEstName = 'RR-Test';

        Z_Listino__c listino = new Z_Listino__c();
        listino.Name=pbEstName+'%';
        listino.Z_Listino__c=newprice2.Id;//Test.getStandardPricebookId();
        insert listino;

        Z_Listino__c listino2 = new Z_Listino__c();
        listino2.Name=pbEstName;
        listino2.Z_Listino__c=newprice.Id;//Test.getStandardPricebookId();
        insert listino2;

        Offerta__c offCS = new Offerta__c();
        offCS.Z_EnteVarQuadri__c = 'true';
        offCS.Z_CodaPreventivista__c = 'test2';
        insert offCS;

        Z_Offerta__c offOld = new Z_Offerta__c();
        offOld.Z_Stato__c='Elaborata';
        offOld.Name = System.currentTimeMillis()+'-001'+'%';
        offOld.Z_Tipo__c=Cost.RP_SISTEMA_TERZ_OSP;
        offOld.Z_Normativa__c='Test old';
        offOld.Z_Listino__c = listino.Id;
        offOld.Z_Preventivista__c  = UserInfo.getUserId();
        offOld.Z_StatoRichiestaQuadri__c='In Approvazione';
        offOld.Opportunity__c = opp.Id;
        offOld.Z_GasMedicali__c=Cost.OFFERTA_GASMED_TESTALETTO;
        offOld.NegoziazioneAutomatica__c = false;
        insert offOld;

        Z_Preventivista__c prev = new Z_Preventivista__c(Name='Richiedente', OwnerId = UserInfo.getUserId(), Z_Funzione__c =  offCS.Z_CodaPreventivista__c);

        Z_Offerta__c off = new Z_Offerta__c();
        off.Z_Code_Preventivazione__c = prev.Id;
        off.Name = System.currentTimeMillis()+'-001';
        off.Z_Tipo__c=Cost.RP_SISTEMA_QUADRI;
        off.Z_Normativa__c='Test';
        off.Z_Listino__c = listino2.Id;
        off.Z_NumCommessa__c=null;
        off.Z_Preventivista__c  = prev.Id;
        off.Opportunity__c = opp.Id;
        off.Z_StatoRichiestaQuadri__c='In Approvazione';
        off.Z_Variante_Quadri__c = false; //BICSWITCHON vecchio valore true
        off.Z_RichiestaPrevOrig__c = offOld.Id;
        off.NegoziazioneAutomatica__c = true;
        off.Z_NumCommessa__c = '12';
        off.Z_FTCQuadri__c = UserInfo.getUserId();
        off.Z_Stato__c = 'In Lavorazione';
        Test.startTest();
        insert off;
        //off.Z_StatoRichiestaQuadri__c='Approvata';
        //update off;

        Set<String> setListStdGG = new Set<String>();
        setListStdGG.add('listino');

        Set<Id> preventiviToProcessIdSet = new Set<Id>();
        preventiviToProcessIdSet.add(off.Id);
        //BICSWITCHON
        Pricebook2 newprice3 = new Pricebook2();
        newprice3.Name = 'test';
        newprice3.IsActive = true;
        insert newprice3;
        PricebookEntry pbe = new PricebookEntry(
                Pricebook2Id = newprice3.id,
                Product2Id = articolo.Id,
                UnitPrice = 100.00,
                IsActive = true
        );
        insert pbe;
        opp.Pricebook2Id=newprice3.id;

        update opp;
        OpportunityLineItem oli = new OpportunityLineItem(
                OpportunityId = opp.Id,
                Quantity = 5,
                PricebookEntryId = pbe.Id,
                TotalPrice = 120,
                PrezzoNetto__c = true,
                CreatoDaWizard__c=true
        );
        insert oli;


        Set<Id> idOptySet = new Set<Id>();
        idOptySet.add(opp.Id);

        Utility__c utCS = new Utility__c();
        utCs.Z_IntegrationUser__c = true;
        insert utCS;

        boolean isIntegrUser = utCs.Z_IntegrationUser__c;

        Z_Gruppo_offerta__c gruppoOff = new Z_Gruppo_offerta__c();
        gruppoOff.Name = 'Test';
        gruppoOff.Z_Offerta__c=off.Id;
        gruppoOff.Z_QuadroMontatoCablato__c=true;
        gruppoOff.Z_Quantita__c=1;
        insert gruppoOff;

        Z_RigaOfferta__c riga = new Z_RigaOfferta__c();
        riga.Z_GruppOfferta__c = gruppoOff.Id;
        riga.Z_Offerta__c=off.Id;
        riga.Z_Prodotto__c=articolo.Id;
        riga.Z_NON_BT_LG__c='No';
        riga.Z_Quantity__c = null;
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
        riga.GeneratedOliType__c='QMC';
        insert riga;


        Map<Id,Map<String,String>> mapOffProdErr = new  Map<Id,Map<String,String>>();
        Map<String,String> mapProdErr = new Map<String,String>();
        Map<Id,List<String>>  mapListErr = new Map<Id,List<String>>();

        Map<Id, Z_Offerta__c> mapOld = new Map<Id, Z_Offerta__c>([SELECT Id, Sistema_Origine__c, Z_StatoRichiestaQuadri__c, Z_Variante_Quadri__c, Z_RichiestaPrevOrig__c, Opportunity__c, NegoziazioneAutomatica__c, Z_Stato__c, Z_Preventivista__c FROM Z_Offerta__c]);
        mapOld.put(offOld.Id, offOld);
        List<Z_Offerta__c> listOff = new List<Z_Offerta__c>([SELECT Id, Sistema_Origine__c, Z_StatoRichiestaQuadri__c, Z_Variante_Quadri__c, Z_RichiestaPrevOrig__c, Opportunity__c, NegoziazioneAutomatica__c, Z_Stato__c, Z_Preventivista__c FROM Z_Offerta__c]);
        listOff.add(offOld);
        listOff[0].Z_Variante_Quadri__c= true;//bicswitchon


        Offerta.stopPrezzoCommRighe();
        Offerta.checkApprovazioneRichiestaQuadri(listOff, mapOld);
        Offerta.gestisciNegoziazioneAutomatica(listOff);
        Offerta.gestioneVarianti(listOff);
        Offerta.recuperaEstListinoGGEstero(pbEstName);
        Offerta.recuperaEstListinoGG(setListStdGG);
        Offerta.goToRicalcolaFuture(preventiviToProcessIdSet, idOptySet, preventiviToProcessIdSet);
        Offerta.updateRowsFuture(preventiviToProcessIdSet);
        Offerta.bloccaDelete(listOff);
        Offerta.CheckProdotti(listOff,mapOffProdErr, mapProdErr,  mapListErr);
        Offerta.ricalcolaNegoziazione(listOff,mapOld);

        offOld.Z_Stato__c = 'Annullata';
        update offOld;
        Offerta.fake();
        Test.stopTest();
    }
    @isTest
    public static void Test2(){
        Test.startTest();
        Offerta.stopPrezzoCommRighe();
        Test.stopTest();
    }
    @isTest
    public static void Test03(){
        Utility__c utCS = new Utility__c();
        utCs.AreeCompetenzaOwnerTrattativa__c = 'M1;M2;M3;M4';
        insert utCS;
        VariabiliStatiche.runSalvaRichQuadriCorso = true;
        VariabiliStatiche.stopSalvaRichQuadriCorso = false;
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;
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
        acc.Z_Partita_IVA__c = '09315660960';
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
        /*Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.AccountId=acc.Id;
        opp.DaAssegnare__c=true;
        opp.StageName='Qualifica';
        opp.CloseDate= date.today().addDays(1);
        opp.Pricebook2Id = newprice.Id;
        insert opp;*/

        Pricebook2 newprice = new Pricebook2();
        newprice.Name = Cost.LISTINO_RR+'%';
        newprice.IsActive = true;
        insert newprice;

        Pricebook2 newprice2 = new Pricebook2();
        newprice2.Name = Cost.LISTINO_RR+'%%';
        newprice2.IsActive = true;
        insert newprice2;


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
        squadra.Z_MDN__c = '02';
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
        sottogruppo.Z_MDN__c = '02';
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
        articolo.Z_MDN__c = '02';
        insert articolo;


        PricebookEntry pbeStandard = new PricebookEntry();
        pbeStandard.IsActive = articolo.IsActive;
        pbeStandard.Pricebook2Id = Test.getStandardPricebookId();
        pbeStandard.Product2Id = articolo.Id;
        pbeStandard.UnitPrice = 0;
        insert pbeStandard;

        PricebookEntry pbentry = new PricebookEntry();
        pbentry.IsActive = articolo.IsActive;
        pbentry.Pricebook2Id = newprice.Id;
        pbentry.Product2Id = articolo.Id;
        pbentry.UnitPrice = 0;
        insert pbentry;

        Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.AccountId=acc.Id;
        opp.DaAssegnare__c=true;
        opp.StageName='Qualifica';
        opp.CloseDate= date.today().addDays(1);
        opp.Pricebook2Id = Test.getStandardPricebookId();
        opp.Stato__c = 'Vendita';
        insert opp;
        String pbEstName = 'RR-Test';

        Z_Listino__c listino = new Z_Listino__c();
        listino.Name=pbEstName+'%';
        listino.Z_Listino__c=newprice2.Id;//Test.getStandardPricebookId();
        insert listino;

        Z_Listino__c listino2 = new Z_Listino__c();
        listino2.Name=pbEstName;
        listino2.Z_Listino__c=newprice.Id;//Test.getStandardPricebookId();
        insert listino2;

        Offerta__c offCS = new Offerta__c();
        offCS.Z_EnteVarQuadri__c = 'test';
        offCS.Z_CodaPreventivista__c = 'test2';
        insert offCS;

        Z_Offerta__c off = new Z_Offerta__c();

        off.Name = System.currentTimeMillis()+'-001';
        off.Z_Tipo__c='Generico';
        off.Z_Normativa__c='Test old';
        off.Z_Listino__c = listino.Id;
        off.Z_Preventivista__c  = UserInfo.getUserId();
        off.Z_StatoRichiestaQuadri__c='Da Inviare';
        off.Opportunity__c = opp.Id;
        off.Z_GasMedicali__c=Cost.OFFERTA_GASMED_TESTALETTO;
        off.NegoziazioneAutomatica__c = false;
        off.Z_Stato__c = 'Elaborata';
        insert off;
        Z_Gruppo_offerta__c gruppoOff = new Z_Gruppo_offerta__c();
        gruppoOff.Name = 'Test2';
        gruppoOff.Z_Offerta__c=off.Id;
        gruppoOff.Z_Quantita__c=1;
        insert gruppoOff;
        Z_RigaOfferta__c riga = new Z_RigaOfferta__c();
        riga.Z_GruppOfferta__c = gruppoOff.Id;
        riga.Z_Offerta__c=off.Id;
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
        riga.GeneratedOliType__c='QMC';
        Test.startTest();
        insert riga;
        Map<Id, Z_Offerta__c> mapOld = new Map<Id, Z_Offerta__c>();

        Z_Offerta__c offOld = [SELECT Id, Z_Stato__c FROM Z_Offerta__c where Id = :off.Id];
        offOld.Z_Stato__c= 'Elaborata';
        mapOld.put(offOld.Id,offOld);
        off.Z_Stato__c = 'Annullata';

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

        OpportunityLineItem opply = new OpportunityLineItem();
        opply.OliType__c = 'NoPrezzoNetto';
        opply.OpportunityId = opp.Id;
        opply.Product2Id = articolo.id;
        opply.CreatoDaWizard__c = true;
        opply.Quantity = 1;
        opply.ScontoFinale__c = 10;
        opply.UnitPrice = 0;
        opply.ListinoGG__c = 0;
        opply.PrezzoMinimo__c = false;
        opply.PricebookEntryId = pbeStandard.Id;
        opply.PrezzoPreventivista__c = 0;
        opply.ScontoPromo__c = 0;
        opply.FasciaGG__c = 10;
        opply.ScontoMedioGG__c = 10;
        opply.OliByPrev__c = off.Id+'-test';
        opply.OliByRows__c = riga.Id+'-';
        //insert opply;

        OpportunityLineItem opply1 = new OpportunityLineItem();
        opply1.OliType__c = 'NoPrezzoNetto';
        opply1.OpportunityId = opp.Id;
        opply1.Product2Id = articolo.id;
        opply1.CreatoDaWizard__c = true;
        opply1.Quantity = 1;
        opply1.ScontoFinale__c = 10;
        opply1.UnitPrice = 0;
        opply1.ListinoGG__c = 0;
        opply1.PrezzoMinimo__c = false;
        opply1.PricebookEntryId = pbeStandard.Id;
        opply1.PrezzoPreventivista__c = 0;
        opply1.ScontoPromo__c = 0;
        opply1.FasciaGG__c = 10;
        opply1.ScontoMedioGG__c = 10;
        opply1.OliByPrev__c = off.Id+'-test';
        opply1.OliByRows__c = riga.Id+'-';
        opply1.ValoreVenduto__c = 10;
        insert new List<OpportunityLineItem>{opply, opply1};
        Z_Righe_MDN__c Rmdn = new Z_Righe_MDN__c();
        Rmdn.Name = 'Test';
        Rmdn.Trattativa__c = trat.Id;
        Rmdn.PesoFatturatoTarget__c = opply.Id+'|1;';
        insert Rmdn;
        Offerta.ricalcolaNegoziazione(new List<Z_Offerta__c>{off},mapOld);
        Test.stopTest();
    }
    @isTest
    public static void Test04(){
        Utility__c utCS = new Utility__c();
        utCs.AreeCompetenzaOwnerTrattativa__c = 'M1;M2;M3;M4';
        insert utCS;
        VariabiliStatiche.runSalvaRichQuadriCorso = true;
        VariabiliStatiche.stopSalvaRichQuadriCorso = false;
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;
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
        acc.Z_Partita_IVA__c = '09315660960';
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
        /*Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.AccountId=acc.Id;
        opp.DaAssegnare__c=true;
        opp.StageName='Qualifica';
        opp.CloseDate= date.today().addDays(1);
        opp.Pricebook2Id = newprice.Id;
        insert opp;*/

        Pricebook2 newprice = new Pricebook2();
        newprice.Name = Cost.LISTINO_RR+'%';
        newprice.IsActive = true;
        insert newprice;

        Pricebook2 newprice2 = new Pricebook2();
        newprice2.Name = Cost.LISTINO_RR+'%%';
        newprice2.IsActive = true;
        insert newprice2;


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
        squadra.Z_MDN__c = '02';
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
        sottogruppo.Z_MDN__c = '02';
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
        articolo.Z_MDN__c = '02';
        insert articolo;


        PricebookEntry pbeStandard = new PricebookEntry();
        pbeStandard.IsActive = articolo.IsActive;
        pbeStandard.Pricebook2Id = Test.getStandardPricebookId();
        pbeStandard.Product2Id = articolo.Id;
        pbeStandard.UnitPrice = 0;
        insert pbeStandard;

        PricebookEntry pbentry = new PricebookEntry();
        pbentry.IsActive = articolo.IsActive;
        pbentry.Pricebook2Id = newprice.Id;
        pbentry.Product2Id = articolo.Id;
        pbentry.UnitPrice = 0;
        insert pbentry;

        Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.AccountId=acc.Id;
        opp.DaAssegnare__c=true;
        opp.StageName='Qualifica';
        opp.CloseDate= date.today().addDays(1);
        opp.Pricebook2Id = Test.getStandardPricebookId();
        opp.Stato__c = 'Vendita';
        insert opp;
        String pbEstName = 'RR-Test';

        Z_Listino__c listino = new Z_Listino__c();
        listino.Name=pbEstName+'%';
        listino.Z_Listino__c=newprice2.Id;//Test.getStandardPricebookId();
        insert listino;

        Z_Listino__c listino2 = new Z_Listino__c();
        listino2.Name=pbEstName;
        listino2.Z_Listino__c=newprice.Id;//Test.getStandardPricebookId();
        insert listino2;

        Offerta__c offCS = new Offerta__c();
        offCS.Z_EnteVarQuadri__c = 'test';
        offCS.Z_CodaPreventivista__c = 'test2';
        insert offCS;

        Z_Offerta__c off = new Z_Offerta__c();

        off.Name = System.currentTimeMillis()+'-001';
        off.Z_Tipo__c='Generico';
        off.Z_Normativa__c='Test old';
        off.Z_Listino__c = listino.Id;
        off.Z_Preventivista__c  = UserInfo.getUserId();
        off.Z_StatoRichiestaQuadri__c='Da Inviare';
        off.Opportunity__c = opp.Id;
        off.Z_GasMedicali__c=Cost.OFFERTA_GASMED_TESTALETTO;
        off.NegoziazioneAutomatica__c = false;
        off.Z_Stato__c = 'Elaborata';
        insert off;
        Z_Gruppo_offerta__c gruppoOff = new Z_Gruppo_offerta__c();
        gruppoOff.Name = 'Test2';
        gruppoOff.Z_Offerta__c=off.Id;
        gruppoOff.Z_Quantita__c=1;
        insert gruppoOff;
        Z_RigaOfferta__c riga = new Z_RigaOfferta__c();
        riga.Z_GruppOfferta__c = gruppoOff.Id;
        riga.Z_Offerta__c=off.Id;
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
        riga.GeneratedOliType__c='QMC';
        Test.startTest();
        insert riga;

        Map<Id, Z_Offerta__c> mapOld = new Map<Id, Z_Offerta__c>();
        Z_Offerta__c offOld = [SELECT Id, Z_Stato__c FROM Z_Offerta__c where Id = :off.Id];
        offOld.Z_Stato__c= 'Elaborata';
        mapOld.put(offOld.Id,offOld);
        off.Z_Stato__c = 'Annullata';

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

        OpportunityLineItem opply = new OpportunityLineItem();
        opply.OliType__c = 'NoPrezzoNetto';
        opply.OpportunityId = opp.Id;
        opply.Product2Id = articolo.id;
        opply.CreatoDaWizard__c = true;
        opply.Quantity = 1;
        opply.ScontoFinale__c = 10;
        opply.UnitPrice = 0;
        opply.ListinoGG__c = 0;
        opply.ValoreVenduto__c = 10;
        opply.PrezzoMinimo__c = false;
        opply.PricebookEntryId = pbeStandard.Id;
        opply.PrezzoPreventivista__c = 0;
        opply.ScontoPromo__c = 0;
        opply.FasciaGG__c = 10;
        opply.ScontoMedioGG__c = 10;
        opply.OliByPrev__c = off.Id+'-';
        opply.OliByRows__c = riga.Id+'-';
        opply.OliByRows2__c = riga.Id+'-';
        insert opply;
        opply.ValoreVenduto__c = 15;
        update opply;
        Z_Righe_MDN__c Rmdn = new Z_Righe_MDN__c();
        Rmdn.Name = 'Test';
        Rmdn.Trattativa__c = trat.Id;
        Rmdn.PesoFatturatoTarget__c = opply.Id+'|1;';
        insert Rmdn;
        Offerta.ricalcolaNegoziazione(new List<Z_Offerta__c>{off},mapOld);
        Test.stopTest();
    }
    @IsTest
    public static void Test05(){
        VariabiliStatiche.runSalvaRichQuadriCorso = true;
        VariabiliStatiche.stopSalvaRichQuadriCorso = false;
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;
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
        acc.Z_Stato_Fatt__c = true;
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
        acc.Z_Macrocategoria__c = 'ST';
        insert acc;
        Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.AccountId=acc.Id;
        opp.DaAssegnare__c=true;
        opp.StageName='Qualifica';
        opp.CloseDate= date.today().addDays(1);
        opp.Stato__c = 'Vendita';
        insert opp;

        Pricebook2 newprice = new Pricebook2();
        newprice.Name = Cost.LISTINO_RR+'%';
        newprice.IsActive = true;
        insert newprice;

        Pricebook2 newprice2 = new Pricebook2();
        newprice2.Name = Cost.LISTINO_RR+'%%';
        newprice2.IsActive = true;
        insert newprice2;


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
        squadra.Z_MDN__c = '02';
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
        sottogruppo.Z_MDN__c = '02';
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
        articolo.Z_MDN__c = '02';
        insert articolo;


        PricebookEntry pbeStandard = new PricebookEntry();
        pbeStandard.IsActive = articolo.IsActive;
        pbeStandard.Pricebook2Id = Test.getStandardPricebookId();
        pbeStandard.Product2Id = articolo.Id;
        pbeStandard.UnitPrice = 0;
        insert pbeStandard;

        PricebookEntry pbentry = new PricebookEntry();
        pbentry.IsActive = articolo.IsActive;
        pbentry.Pricebook2Id = newprice.Id;
        pbentry.Product2Id = articolo.Id;
        pbentry.UnitPrice = 0;
        insert pbentry;


        String pbEstName = 'RR-Test';

        Z_Listino__c listino = new Z_Listino__c();
        listino.Name=pbEstName+'%';
        listino.Z_Listino__c=newprice2.Id;//Test.getStandardPricebookId();
        insert listino;

        Z_Listino__c listino2 = new Z_Listino__c();
        listino2.Name=pbEstName;
        listino2.Z_Listino__c=newprice.Id;//Test.getStandardPricebookId();
        insert listino2;

        Offerta__c offCS = new Offerta__c();
        offCS.Z_EnteVarQuadri__c = 'test';
        offCS.Z_CodaPreventivista__c = 'test2';
        insert offCS;

        Z_Offerta__c off = new Z_Offerta__c();

        off.Name = System.currentTimeMillis()+'-001';
        off.Z_Tipo__c='Generico';
        off.Z_Normativa__c='Test old';
        off.Z_Listino__c = listino.Id;
        off.Z_Preventivista__c  = UserInfo.getUserId();
        off.Z_StatoRichiestaQuadri__c='Da Inviare';
        off.Opportunity__c = opp.Id;
        off.Z_GasMedicali__c=Cost.OFFERTA_GASMED_TESTALETTO;
        off.NegoziazioneAutomatica__c = false;
        off.Z_Stato__c = 'Elaborata';
        insert off;

        Map<Id, Z_Offerta__c> mapOld = new Map<Id, Z_Offerta__c>();
        Z_Offerta__c offOld = [SELECT Id, Z_Stato__c FROM Z_Offerta__c where Id = :off.Id];
        offOld.Z_Stato__c= 'Elaborata';
        mapOld.put(offOld.Id,offOld);
        off.Z_Stato__c = 'Annullata';
        Offerta.ricalcolaNegoziazione(new List<Z_Offerta__c>{off},mapOld);
    }

    /*@isTest
    public static void Test3(){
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
        acc.Z_Stato_Fatt__c = true;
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
        acc.Z_Macrocategoria__c = 'ST';
        insert acc;
        Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.AccountId=acc.Id;
        opp.DaAssegnare__c=true;
        opp.StageName='Negoziazione';
        opp.CloseDate= date.today();
        insert opp;

        Z_Offerta__c preventivo = new Z_Offerta__c();
        preventivo.Name = 'Preventivo Test';
        preventivo.Z_Tipo__c = 'Quadri';
        preventivo.Z_Stato__c = 'In Lavorazione';
        preventivo.Opportunity__c = opp.Id;
        Z_Offerta__c preventivo2 = new Z_Offerta__c();
        preventivo2.Name = 'Preventivo Test';
        preventivo2.Z_Tipo__c = 'Quadri';
        preventivo2.Z_Stato__c = 'Elaborata';
        preventivo2.Opportunity__c = opp.Id;

        List<Z_Offerta__c> offList = new List<Z_Offerta__c>();
        offList.add(preventivo);
        offList.add(preventivo2);
        insert offList;

        List<Z_Offerta__c> offList2 = new List<Z_Offerta__c>();
        offList2.add(preventivo);

        Z_Gruppo_offerta__c gruppo = new Z_Gruppo_offerta__c();
        gruppo.Name = 'Test2';
        gruppo.Z_Offerta__c=preventivo.Id;
        gruppo.Z_Quantita__c=1;
        insert gruppo;

        Product2 prod1 = new Product2();
        prod1.Name='prod1';
        prod1.ProductCode = 'xxy';
        prod1.Description = 'desc';
        prod1.IsActive=true;
        insert prod1;


        Z_RigaOfferta__c riga = new Z_RigaOfferta__c();
		riga.Z_GruppOfferta__c = gruppo.Id;
        riga.Z_Offerta__c=preventivo.Id;
        riga.Z_Prodotto__c=prod1.Id;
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
        riga.GeneratedOliType__c='QMC';
        //insert riga;

        Z_RigaOfferta__c riga2 = new Z_RigaOfferta__c();
		riga2.Z_GruppOfferta__c = gruppo.Id;
        riga2.Z_Offerta__c=preventivo2.Id;
        riga2.Z_Prodotto__c=prod1.Id;
        riga2.Z_NON_BT_LG__c='No';
        riga2.Z_Quantity__c=2;
        riga2.Z_PrezzoCommerciale__c=10;
        riga2.Z_PrezzoVendita__c=10;
        riga2.Z_MargineMedioGG__c=0.3;
        riga2.Z_QtaMinAcq__c=1;
        riga2.Z_ScontoCommerciale__c=0.3;
        riga2.Z_NonFornibile__c=true;
        riga2.Z_DimA__c=1;
        riga2.Z_DimB__c=1;
        riga2.Z_DimC__c=1;
        riga2.Z_DimU__c=1;
        riga2.GeneratedOliType__c='QMC';
        //insert riga2;

        List<Z_RigaOfferta__c> righe = new List<Z_RigaOfferta__c>();
        righe.add(riga);
        righe.add(riga2);
        insert righe;

        PricebookEntry pbe = new PricebookEntry();
        pbe.IsActive = prod1.IsActive;
        pbe.Pricebook2Id = Test.getStandardPricebookId();
        pbe.Product2Id = prod1.Id;
        pbe.UnitPrice = 0;
        insert pbe;

        OpportunityLineItem oli = new OpportunityLineItem();
        oli.Quantity=1;
        oli.OpportunityId=opp.Id;
        oli.CreatoDaWizard__c=true;
        oli.TotalPrice=100;
        oli.PricebookEntryId=pbe.Id;
        oli.ScontoFinale__c=10;
        oli.OliType__c = 'QMC';
        insert oli;


        Test.startTest();
        preventivo.Z_Normativa__c = 'CEI - EN 60898';
        preventivo.Z_Stato__c = 'Elaborata';
        update preventivo;
        preventivo.Z_Stato__c = 'In Lavorazione';
        //preventivo.Z_Stato__c = 'In Offerta';
        update preventivo;
        Map<Id, Z_Offerta__c> mapOld = new Map<Id, Z_Offerta__c>([SELECT Id, Z_StatoRichiestaQuadri__c, Z_Variante_Quadri__c, Z_RichiestaPrevOrig__c, Opportunity__c, NegoziazioneAutomatica__c, Z_Stato__c, Z_Preventivista__c FROM Z_Offerta__c]);
        //mapOld.put(offOld.Id, offOld);
        Utility__c utilityCS = new Utility__c();
        utilityCS.LimiteCount__c = 1;
        insert utilityCS;
        //Offerta.ricalcolaNegoziazione(offList2,mapOld);
        Offerta.fake();
        Test.stopTest();
    }*/

    @isTest
    public static void Test06() {
        VariabiliStatiche.runSalvaRichQuadriCorso = true;
        VariabiliStatiche.stopSalvaRichQuadriCorso = false;
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c = 'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;
        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c = '12345';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = true;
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
        acc.Z_Macrocategoria__c = 'ST';
        insert acc;

        Opportunity opp = new Opportunity();
        opp.Name = 'Test';
        opp.AccountId = acc.Id;
        opp.DaAssegnare__c = true;
        opp.StageName = 'Qualifica';
        opp.CloseDate = date.today().addDays(1);
        opp.Stato__c = 'Vendita';
        insert opp;


        Pricebook2 newprice = new Pricebook2();
        newprice.Name = Cost.LISTINO_RR + '%';
        newprice.IsActive = true;
        insert newprice;

        Pricebook2 newprice2 = new Pricebook2();
        newprice2.Name = Cost.LISTINO_RR + '%%';
        newprice2.IsActive = true;
        insert newprice2;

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
        squadra.Z_MDN__c = '02';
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
        sottogruppo.Z_MDN__c = '02';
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
        articolo.Z_MDN__c = '02';
        insert articolo;


        PricebookEntry pbeStandard = new PricebookEntry();
        pbeStandard.IsActive = articolo.IsActive;
        pbeStandard.Pricebook2Id = Test.getStandardPricebookId();
        pbeStandard.Product2Id = articolo.Id;
        pbeStandard.UnitPrice = 0;
        insert pbeStandard;

        PricebookEntry pbentry = new PricebookEntry();
        pbentry.IsActive = articolo.IsActive;
        pbentry.Pricebook2Id = newprice.Id;
        pbentry.Product2Id = articolo.Id;
        pbentry.UnitPrice = 0;
        insert pbentry;

        String pbEstName = 'RR-Test';

        Z_Listino__c listino = new Z_Listino__c();
        listino.Name = pbEstName + '%';
        listino.Z_Listino__c = newprice2.Id;//Test.getStandardPricebookId();
        insert listino;

        Z_Listino__c listino2 = new Z_Listino__c();
        listino2.Name = pbEstName;
        listino2.Z_Listino__c = newprice.Id;//Test.getStandardPricebookId();
        insert listino2;

        Offerta__c offCS = new Offerta__c();
        offCS.Z_EnteVarQuadri__c = 'true';
        offCS.Z_CodaPreventivista__c = 'test2';
        insert offCS;

        Z_Offerta__c offOld = new Z_Offerta__c();
        offOld.Z_Stato__c = 'Elaborata';
        offOld.Name = System.currentTimeMillis() + '-001' + '%';
        offOld.Z_Tipo__c = Cost.RP_SISTEMA_TERZ_OSP;
        offOld.Z_Normativa__c = 'Test old';
        offOld.Z_Listino__c = listino.Id;
        offOld.Z_Preventivista__c = UserInfo.getUserId();
        offOld.Z_StatoRichiestaQuadri__c = 'In Approvazione';
        offOld.Opportunity__c = opp.Id;
        offOld.Z_GasMedicali__c = Cost.OFFERTA_GASMED_TESTALETTO;
        offOld.NegoziazioneAutomatica__c = false;
        insert offOld;

        Z_Preventivista__c prev = new Z_Preventivista__c(Name = 'Richiedente', OwnerId = UserInfo.getUserId(), Z_Funzione__c = offCS.Z_CodaPreventivista__c);

        Z_Offerta__c off = new Z_Offerta__c();
        off.Z_Code_Preventivazione__c = prev.Id;
        off.Name = System.currentTimeMillis() + '-001';
        off.Z_Tipo__c = Cost.RP_SISTEMA_QUADRI;
        off.Z_Normativa__c = 'Test';
        off.Z_Listino__c = listino2.Id;
        off.Z_NumCommessa__c = null;
        off.Z_Preventivista__c = prev.Id;
        off.Opportunity__c = opp.Id;
        off.Z_StatoRichiestaQuadri__c = 'In Approvazione';
        off.Z_Variante_Quadri__c = false; //BICSWITCHON vecchio valore true
        off.Z_RichiestaPrevOrig__c = offOld.Id;
        off.NegoziazioneAutomatica__c = true;
        off.Z_NumCommessa__c = '12';
        off.Z_FTCQuadri__c = UserInfo.getUserId();
        off.Z_Stato__c = 'In Lavorazione';
        off.Z_Variante_Quadri__c = true;
        Test.startTest();
        insert off;

       /* Set<String> setListStdGG = new Set<String>();
        setListStdGG.add('listino');

        Set<Id> preventiviToProcessIdSet = new Set<Id>();
        preventiviToProcessIdSet.add(off.Id);
        //BICSWITCHON
        Pricebook2 newprice3 = new Pricebook2();
        newprice3.Name = 'test';
        newprice3.IsActive = true;
        insert newprice3;
        PricebookEntry pbe = new PricebookEntry(
                Pricebook2Id = newprice3.id,
                Product2Id = articolo.Id,
                UnitPrice = 100.00,
                IsActive = true
        );
        insert pbe;
        opp.Pricebook2Id = newprice3.id;

        update opp;*/


        Set<Id> idOptySet = new Set<Id>();
        idOptySet.add(opp.Id);

        Utility__c utCS = new Utility__c();
        utCs.Z_IntegrationUser__c = true;
        insert utCS;

        boolean isIntegrUser = utCs.Z_IntegrationUser__c;

        Account accFornitore = TestMethod_Data.createAccount();
        accFornitore.Name = 'Fornitore';
        accFornitore.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        accFornitore.sede_invio_NC__c = true;//BICSWITCHON
        accFornitore.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert accFornitore;

        Z_Codice_Oggetto__c co2 = new Z_Codice_Oggetto__c();
        co2.Z_Oggetto__c =  sObjectType.Z_Codice_Cliente_Bic_Esic__c.getName();
        co2.Z_Ultimo_Utilizzato__c = 23;
        insert co2;

        Z_Codice_Cliente_Bic_Esic__c codBicEsic = new Z_Codice_Cliente_Bic_Esic__c();
        codBicEsic.Id_Account__c = accFornitore.Id;
        codBicEsic.Z_Flag_Obsoleto_Esic__c = false;
        codBicEsic.Z_Codice_Cliente_Esic__c = '4815162342';
        codBicEsic.Z_Sigla__c = 'QDR';
        codBicEsic.Z_Canale__c = 'NC';
        insert codBicEsic;

        Z_Gruppo_offerta__c gruppoOff = new Z_Gruppo_offerta__c();
        gruppoOff.Name = 'Test';
        gruppoOff.Z_Offerta__c = off.Id;
        gruppoOff.Z_QuadroMontatoCablato__c = true;
        gruppoOff.Z_Quantita__c = 1;
        gruppoOff.Z_QDR__c = true;
        gruppoOff.Z_Fornitore__c = accFornitore.Id;
        insert gruppoOff;

        Z_RigaOfferta__c riga = new Z_RigaOfferta__c();
        riga.Z_GruppOfferta__c = gruppoOff.Id;
        riga.Z_Offerta__c = off.Id;
        riga.Z_Prodotto__c = articolo.Id;
        riga.Z_NON_BT_LG__c = 'No';
        riga.Z_Quantity__c = null;
        riga.Z_PrezzoCommerciale__c = 10;
        riga.Z_PrezzoVendita__c = 10;
        riga.Z_MargineMedioGG__c = 0.3;
        riga.Z_QtaMinAcq__c = 1;
        riga.Z_ScontoCommerciale__c = 0.3;
        riga.Z_NonFornibile__c = true;
        riga.Z_DimA__c = 1;
        riga.Z_DimB__c = 1;
        riga.Z_DimC__c = 1;
        riga.Z_DimU__c = 1;
        riga.GeneratedOliType__c = 'QMC';
        insert riga;

        off.Z_StatoRichiestaQuadri__c='Approvata';
        update off;

        gruppoOff.Z_ODL__c = 'test';
        update gruppoOff;
        Test.stopTest();
    }
}