/**
 * Created by ftrapani on 22/10/2021.
 */
@isTest
private class TEST_RichiestaPrev_PreviewStampaQDR {
    static testMethod void RichiestaPrev_StampaQDR(){

        //Recupero articoli
        List<Product2> listPrd = [select id
        from Product2
        where recordtypeId=:Cost.RECORD_TYPE_ARTICOLO
        limit 151];

        List<Product2> listArt = new List<Product2>{listPrd[0],listPrd[100],listPrd[120],listPrd[150]};

        //Recupero estensione listino
        List<Z_Listino__c> listExt = [select id
        from Z_Listino__c];
        //Recupero il listino
        List<Pricebook2> listPb = [select id
        from Pricebook2];

        //Recupero l'account
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c =  'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;
        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c= '34567';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '00182541123';
        acc.Z_Codice_Fiscale__c = '';
        acc.BillingStreet = 'VIA PROVA 237';
        acc.BillingCity = 'Milano';
        acc.BillingPostalCode = '20160';
        acc.BillingState = 'Mi';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '21019';
        acc.Z_Localita_sede_legale__c = 'milano';
        acc.Z_Provincia_sede_legale__c = 'MI';
        acc.BillingCountry = 'IT';
        acc.Z_Macrocategoria__c = 'ST';
        insert acc;

        List<Opportunity> optyList = new List<Opportunity>();
        Opportunity opp = TestMethod_Data.createOptyNew('Qualifica', 'Sell in', 'Famiglia');
        opp.Name = 'Test';
        opp.AccountId=acc.Id;
        opp.DaAssegnare__c=true;
        opp.CloseDate= date.today().addDays(1);
        opp.Stato__c = 'Vendita';

        optyList.add(opp);


        Opportunity opp2 = TestMethod_Data.createOptyNew('Qualifica', 'Sell in', 'Famiglia');
        opp2.Name = 'Test';
        opp2.AccountId=acc.Id;
        opp2.DaAssegnare__c=true;
        opp2.CloseDate= date.today().addDays(1);
        opp2.Stato__c = 'Vendita';
        optyList.add(opp2);

        insert optyList;

        //Creazione codici Bic eSic
        List<Z_Codice_Cliente_Bic_Esic__c> listCCBE = new List<Z_Codice_Cliente_Bic_Esic__c>();
        Z_Codice_Cliente_Bic_Esic__c tmpCCBE;

        for(integer i=0;i<10;i++){

            tmpCCBE = TestMethod_Data.createCodiceClienteBicEsic(acc);
            tmpCCBE.Z_Canale__c = Util_CodiceBicEsic.canaleQDR;
            tmpCCBE.Z_Sigla__c  = Util_CodiceBicEsic.siglaQDR;

            listCCBE.add(tmpCCBE);
        }
        Test.startTest();
        //Generazione codice cortesia sequenziale
        insert listCCBE;

        /*Dario Buitta 2023-12-01 Pulizia
        //Creazione Richieste Preventivo quadri
        List<Z_RichiestaPreventivo__c> listRichPrev = new List<Z_RichiestaPreventivo__c>();
        Z_RichiestaPreventivo__c tmpRichPrev;
        for(integer i=0;i<2;i++){

            tmpRichPrev = TestMethod_Data.createRichiestaPrev(Cost.RP_SISTEMA_Quadri);
            tmpRichPrev.Z_Stato__c = RichiestaPrev_PreviewStampaQDR.listStatusRP[0];

            listRichPrev.add(tmpRichPrev);
        }
        insert listRichPrev;

        tmpRichPrev = listRichPrev[1];*/


        //Genero l'offerta QDR sul preventivo omonimo
        Z_Offerta__c offQDR                     = new Z_Offerta__c( //Dario Buitta 2023-12-01 Pulizia Z_Richiesta_Preventivo__c= tmpRichPrev.Id,
                Z_Normativa__c = 'my value',
                Z_Stato__c = Cost.OFFERTA_STAGE_InOfferta,Z_tipo__c=Cost.RP_SISTEMA_QUADRI,Opportunity__c = opp.Id,Z_StatoRichiestaQuadri__c = Cost.OFFERTAQDR_APPROVATA);
        List<Z_Gruppo_offerta__c> listGrpQDR    = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOffQDR   = new List<Z_RigaOfferta__c>();





        offQDR.Name = System.currentTimeMillis()+'-001';

        offQDR.Z_Normativa__c='Test';
        offQDR.Z_Listino__c = (listExt[0]!=null? listExt[0].Id : null);
        offQDR.Z_Preventivista__c  = UserInfo.getUserId();


        insert offQDR;

        //Creazione gruppi
        for(integer i=0;i<4;i++)
            listGrpQDR.add(new Z_Gruppo_offerta__c(Name='Name '+i,Z_Offerta__c=offQDR.Id));
        insert listGrpQDR;

        //Product2 prod = new Product2(Name='myProd',productCode='prodCode',isActive=true);
        //insert prod;

        //Creazione righe
        for(Z_Gruppo_offerta__c grpOff: listGrpQDR)
            for(Product2 prod: listArt)
                listRigaOffQDR.add(new Z_RigaOfferta__c(Z_GruppOfferta__c=grpOff.Id,Z_Offerta__c=offQDR.Id,
                        Z_Prodotto__c=prod.Id));
        insert listRigaOffQDR;
        //Valorizzazione fornitore e flag QDR sul gruppo offerta
        for(Z_Gruppo_Offerta__c grp: listGrpQDR){
            grp.Z_Fornitore__c              = acc.Id;
            grp.Z_QDR__c                    = true;
            grp.Z_QuadroMontatoCablato__c   = true;
        }
        update listGrpQDR;



        //Accesso alla pagina con dati non validi
        RichiestaPrev_PreviewStampaQDR rppsQDR = new RichiestaPrev_PreviewStampaQDR(null);

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(opp);


        rppsQDR = new RichiestaPrev_PreviewStampaQDR(stdCtrl);

        rppsQDR.ricalcolaFornitori();
        //Simulazione selezione fornitori fittizio e valido
        rppsQDR.soSel = RichiestaPrev_PreviewStampaQDR.noSel;
        rppsQDR.invokePrint();

        rppsQDR.soSel = rppsQDR.listSO[0].getValue();
        rppsQDR.invokePrint();
        rppsQDR.invokePrintQDR();
        rppsQDR.hideScript();

        //Copertura classe RichiestaPrev_StampaQDR

        //Accesso alla pagina con dati non validi
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        RichiestaPrev_StampaQDR rpsQDR = new RichiestaPrev_StampaQDR(null);

        //Preventivo NON congruente all'offerta QDR
        rpsQDR = new RichiestaPrev_StampaQDR(new ApexPages.StandardController(opp));

        //Accesso alla pagina con dati validi
        mapParams.put(RichiestaPrev_PreviewStampaQDR.paramFornId, acc.Id);
        rpsQDR = new RichiestaPrev_StampaQDR(stdCtrl);


        Test.stopTest();
    }

    @testSetup
    static void generateData(){
        test.startTest();
        //Elude controllo embargo nazione
        //Dario Buitta 2023-12-01 Pulizia Test_RichiestaPrev.prepareNation();

        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;

        List<Z_Codice_Oggetto__c> listCodOgg = new List<Z_Codice_Oggetto__c>();

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        listCodOgg.add(codOgg);

        //Creazione codice oggetto per codice cliente bic eSic
        listCodOgg.add(TestMethod_data.createCodiceOggetto(CodiceClienteBicEsic.codOggName, 0));

        insert listCodOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        //TestMethod_Data.createIncidenze();

        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert acc;

        //Creazione preventivatori
        List<Z_Preventivista__c> listPrev= TestMethod_Data.createPreventivisti();
        insert listPrev;

        //Creazione Prodotti
        List<Product2> listProd1 = new List<Product2>();
        List<Product2> listProd2 = new List<Product2>();
        List<Product2> listProd3 = new List<Product2>();
        List<Product2> listProd4 = new List<Product2>();
        List<Product2> listProd5 = new List<Product2>();
        id standardPricebookId = test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c(StandardPricebookID__c = standardPricebookId);
        insert cs;
        TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);

        List<Product2> listArt = new List<Product2>{listProd5[0],listProd5[100],listProd5[120],listProd5[150]};

        //Lista che contiene tutti i prodotti
        List<Product2> listAllArt = new List<Product2>();
        listAllArt.addAll(listProd1);
        listAllArt.addAll(listProd2);
        listAllArt.addAll(listProd3);
        listAllArt.addAll(listProd4);
        listAllArt.addAll(listProd5);

        //************* Recupero listino Standard e creazione estensione ***********

        List<Z_Listino__c> listExtStd   = new List<Z_Listino__c>();
        List<Pricebook2> listPbStd      = new List<Pricebook2>();
        TestMethod_Data.createListinoStandardEstensione(listExtStd, listPbStd);

        //********** Inizio Creazione listino ed estensione RR, GG, Fornitori ***********
        List<Product2> listSquadra = [select id, ProductCode
        from Product2
        where recordtypeId=:Cost.RECORD_TYPE_Squadra
        limit 5];


        Prodotto__c prodCs = TestMethod_Data.createProdottoCustomSetting(new Product2(ProductCode=listSquadra[0].ProductCode));

        List<String> listPBNames = new List<String>{Cost.Listino_RR, Cost.Listino_GG, prodCs.Z_ListFornitori__c};

        List<Z_Listino__c> listExt = new List<Z_Listino__c>();
        List<Pricebook2> listPb = new List<Pricebook2>();

        for(String pbName: listPBNames)
            listPb.add(TestMethod_Data.createPricebook(pbName));
        insert listPb;

        for(Pricebook2 pb: listPb)
            listExt.add(TestMethod_Data.createListinoEstensione(pb));
        insert listExt;

        //********** Fine Creazione listino ed estensione RR, GG, Fornitori **********

        //********************* INIZIO CARICAMENTO PRODOTTI A LISTINO ***************

        //Lista che contiene l'elenco dei listini standard
        System.debug('test lista pricebook ' + listPbStd);
        List<Pricebook2> listAllPbs = new List<Pricebook2>(listPbStd);
        listAllPbs.addAll(listPb);

        //Lista che contiene l'elenco delle estensioni dei listini
        List<Z_Listino__c> listAllEstPbs = new List<Z_Listino__c>(listExtStd);
        listAllEstPbs.addAll(listExt);

        Map<Id,Map<Id,PricebookEntry>> mapPbes = new Map<Id,Map<Id,PricebookEntry>>();
        Map<Id,Map<Id,Z_Pricebookentry__c>> mapEstPbes = new Map<Id,Map<Id,Z_Pricebookentry__c>>();

        //Aggiungo i prodotti nel listino standard vero e proprio
        /*TestMethod_Data.addProdToListini(listAllArt, listAllPbs, listAllEstPbs, mapPbes, mapEstPbes);*/
        List<PricebookEntry> listPbes = new List<PricebookEntry>();
        List<Z_PriceBookEntry__c> listEstPbes = new List<Z_PriceBookEntry__c>();

        PricebookEntry tmpPbe;
        Z_PriceBookEntry__c tmpEstPbe;

        //Aggiunge i prodotti sui listini "standard"
        for(Product2 prod: listAllArt)
            for(Pricebook2 pb: listAllPbs){

                tmpPbe = new PricebookEntry(Product2Id=prod.Id,Pricebook2Id=pb.Id,UnitPrice=1,
                        useStandardprice=false,IsActive=true);
                listPbes.add(tmpPbe);

                if(!mapPbes.containsKey(prod.Id))
                    mapPbes.put(prod.Id, new Map<Id,PricebookEntry>{pb.id => tmpPbe});
                else
                        mapPbes.get(prod.Id).put(pb.Id,tmpPbe);

            } //for(Pricebook2 pb: listPbs)

        Database.insert(listPbes,false);

        //Aggiunge i prodotti sui listini di estensione
        for(Product2 prod: listAllArt)
            for(Z_Listino__c estList: listAllEstPbs){

                if(mapPbes.get(prod.Id).get(estList.Z_Listino__c)!=null && mapPbes.get(prod.Id).get(estList.Z_Listino__c).Id != null){
                    tmpEstPbe = new Z_PriceBookEntry__c(Z_Listino__c= estList.Id,
                            Prodotto__c=prod.Id,
                            Z_PrezzoVariabile__c=1,
                            Z_PricebookEntryId__c=mapPbes.get(prod.Id).get(estList.Z_Listino__c).Id);
                    listEstPbes.add(tmpEstPbe);

                    if(!mapEstPbes.containsKey(prod.Id))
                        mapEstPbes.put(prod.Id, new Map<Id,Z_PriceBookEntry__c>{estList.Id=>tmpEstPbe});
                    else
                            mapEstPbes.get(prod.Id).put(estList.Id,tmpEstPbe);
                }

            }

        insert listEstPbes;
        listAllPbs.clear();
        listAllEstPbs.clear();

        //********************* FINE CARICAMENTO PRODOTTI A LISTINO ***************

        //Creazione custom setting Richiesta Preventivo
        TestMethod_Data.createRichPrevCustomSetting();
        Test.stopTest();
    }
}