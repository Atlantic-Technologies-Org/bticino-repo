/**
 * Created by MRicotta on 21/10/2021.
 */

@IsTest
private class Offerta_ManagePriceFast_Test {
    @TestSetup
    static void setupTest() {
        Test.startTest();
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
        Test.stopTest();
        insert off;
        Set<Id> idOptySet = new Set<Id>();
        idOptySet.add(opp.Id);

        Utility__c utCS = new Utility__c();
        utCs.Z_IntegrationUser__c = true;
        insert utCS;

        boolean isIntegrUser = utCs.Z_IntegrationUser__c;

        Z_Gruppo_offerta__c gruppoOff = new Z_Gruppo_offerta__c();
        gruppoOff.Name = 'Test';
        gruppoOff.Z_Offerta__c = off.Id;
        gruppoOff.Z_QuadroMontatoCablato__c = true;
        gruppoOff.Z_Quantita__c = 1;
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
    }

    @IsTest
    public static void test01(){
        Z_Offerta__c off = [SELECT Id FROM Z_Offerta__c WHERE Z_RichiestaPrevOrig__c != null LIMIT 1];
        List<Z_Gruppo_offerta__c> newGroupsList = [SELECT Id,Z_TotaleVendita__c,Z_Sconto__c,Z_Margine__c, Z_TotaleListino__c, Z_QuadroMontatoCablato__c, Z_Fornitore__c, (SELECT Id,Z_MargineMedioGG__c,Z_CostoManodoperaSTC__c FROM Righe_Offerta__r) FROM Z_Gruppo_offerta__c ];
        PageReference pageRef = Page.Offerta_ManagePriceFast;
        Test.setCurrentPage(pageRef);
        Offerta_ManagePriceFast ompf = new Offerta_ManagePriceFast(new ApexPages.StandardController(off));
        ompf.salva();
        ompf.need2runBatch=true;
        ompf.salva();
        ompf.propagaValorePrezzo();
        ompf.propagaValore();
        ompf.selectedVal = sObjectType.Z_Gruppo_offerta__c.Fields.Z_TotaleVendita__c.getName();
        ompf.calcolaFromBlur();
        ompf.selectedVal = sObjectType.Z_Gruppo_offerta__c.Fields.Z_Margine__c.getName();
        ompf.calcolaFromBlur();
        ompf.selectedVal = sObjectType.Z_Gruppo_offerta__c.Fields.Z_Sconto__c.getName();
        ompf.calcolaFromBlur();
        Test.startTest();
        ompf.applicaMargGG();
        ompf.applicaManodopera();
        ompf.enableColumn();

        ompf.getTotalPages();
        ompf.Previous();
        ompf.Next();
        ompf.First();

        ompf.Last();
        ompf.doNext();
        ompf.doPrevious();
        ompf.goToPage();
        ompf.esci();
        ompf.reLoadPage(newGroupsList);
        Test.stopTest();
        /*ompf.AggiornaRigheOffPrezzo(100);
        ompf.AggiornaRigheOffSconto(50);
        ompf.AggiornaRigheOffMargine(43);*/


    }
}