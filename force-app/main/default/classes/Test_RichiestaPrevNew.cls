@isTest
private class Test_RichiestaPrevNew {

    //Copre classi per il controllo dell'embargo
    //1) RichiestaPrev_Ricerca
    //2) RichiestaPreventivo
    //3) Util_Nazione
    //Copre trigger RichiestaPreventivo
    //
    static testMethod void embargoNazione() {

        Test.startTest();
/*Dario Buitta 2023-09-05 Pulizia
        //Recupero la nazione e la sottopongo ad embargo
        RichiestaPrev_Ricerca rpRic = new RichiestaPrev_Ricerca(new ApexPages.StandardController(new Z_RichiestaPreventivo__c()));

        //Simulo cambio nazione, senza aver specificato la nazione, nel caso di creazione della sola richiesta preventivo
        rpRic.isOnlyRichPrev = true;
        rpRic.checkNazioneOnlyPrev();

        //Simulo cambio nazione, senza aver specificato la nazione, nel caso di creazione richiesta preventivo e lavoro
        rpRic.isOnlyRichPrev = false;
        rpRic.checkNazioneLavoro();*/

        //Simulo emabrgo parziale
        Z_Nazione__c nazEmb = [select id, Name, Z_EmbargoParziale__c, Z_EmbargoTotale__c
                                from Z_Nazione__c
                                limit 1];
        nazEmb.Z_EmbargoParziale__c = true;
        update nazEmb;
/*Dario Buitta 2023-09-05 Pulizia
        //Copertura embargo parziale, nel caso di creazione della sola richiesta preventivo
        rpRic.newRichPrev.Z_NazioneCantiere__c = nazEmb.Name;
        rpRic.isOnlyRichPrev = true;
        rpRic.checkNazioneOnlyPrev();

        //Copertura embargo parziale, nel caso di creazione richiesta preventivo e lavoro
        rpRic.newPrg.Z_Nazione__c = nazEmb.Name;
        rpRic.isOnlyRichPrev = false;
        rpRic.checkNazioneLavoro();*/

        //Simulo emabrgo totale
        nazEmb.Z_EmbargoParziale__c = false;
        nazEmb.Z_EmbargoTotale__c   = true;
        update nazEmb;
/*Dario Buitta 2023-09-05 Pulizia
        //Copertura embargo totale, nel caso di creazione della sola richiesta preventivo
        rpRic.isOnlyRichPrev = true;
        rpRic.checkNazioneOnlyPrev();

        //Copertura embargo totale, nel caso di creazione richiesta preventivo e lavoro
        rpRic.isOnlyRichPrev = false;
        rpRic.checkNazioneLavoro();


        //Copertura nazione embargo totale nel trigger
        Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
        try{
            //Creazione Richiesta Preventivo
            richPrev.Z_NazioneCantiere__c = nazEmb.Name;
            insert richPrev;

            system.assert(richPrev.Id!=null,'Embargo Totale fallito nell\'inserimento della richiesta preventivo');

        }catch(Exception e){
            system.assert(richPrev.Id==null,'Embargo Totale avvenuto con successo nell\'inserimento della richiesta preventivo');
        }*/

        //Rimozione embarghi
        nazEmb.Z_EmbargoTotale__c   = false;
        update nazEmb;

        /*Dario Buitta 2023-09-05 Pulizia
        try{
            //Creazione Richiesta Preventivo
            insert richPrev;

            system.assert(richPrev.Id!=null,'Inserimento avvenuto con successo vista l\'assenza di embarghi');

        }catch(Exception e){
            system.debug('eccezione ' + e.getStackTraceString() + ' ');
            //system.assert(richPrev.Id==null,'Inserimento fallito nonostante l\'assenza di embarghi');
        }*/

        //Copertura nazione sconosciuta nel trigger
        delete nazEmb;

        /*Dario Buitta 2023-09-05 Pulizia
        try{
            //Creazione Richiesta Preventivo
            List<Z_RichiestaPreventivo__c> listRP = new List<Z_RichiestaPreventivo__c>();
            for(integer i=0;i<3;i++){
                richPrev = TestMethod_Data.createRichiestaPrev();
                richPrev.Z_NazioneCantiere__c = nazEmb.Name;
                listRP.add(richPrev);
            }
            insert listRP;

            system.assert(richPrev.Id!=null,'Controllo fallito nazione sconosciuta nell\'inserimento della richiesta preventivo');

        }catch(Exception e){
            system.assert(richPrev.Id==null,'Controllo nazione sconosciuta avvenuto con successo');
        }*/

        Test.stopTest();
    }


    /*Dario Buitta 2023-09-05 Pulizia
        //17/03/2014:ABorsani: il metodo copre le classi
    //  1) RichiestaPrev_RegCodArt
    //  2) RichiestaPrev_SearchRegCodArt
    static testMethod void RichiestaPrev_RegCodArt(){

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
        Account acc = [select id
                        from Account
                        limit 1];

        //Creazione Richieste Preventivo
        List<Z_RichiestaPreventivo__c> listRichPrev = new List<Z_RichiestaPreventivo__c>();
        Z_RichiestaPreventivo__c tmpRichPrev;
        for(integer i=0;i<2;i++){

            if(Math.mod(i,2)==0)
                tmpRichPrev = TestMethod_Data.createRichiestaPrev();
            else
                tmpRichPrev = TestMethod_Data.createRichiestaPrev(Cost.RP_SISTEMA_CEB);

            listRichPrev.add(tmpRichPrev);
        }
        insert listRichPrev;

        //Accedo alla pagina con una richiesta preventivo inesistente
        RichiestaPrev_RegCodArt rpra = new RichiestaPrev_RegCodArt(new apexPages.Standardcontroller(new Z_RichiestaPreventivo__c()));
        //Provo a salvare per coprire il caso dell'eccezione
        rpra.saveCodArt();

        //Accedo alla pagina con una richiesta preventivo NON valida
        rpra = new RichiestaPrev_RegCodArt(new apexPages.Standardcontroller(listRichPrev[0]));

        //Genero l'offerta CEB sul preventivo omonimo
        Z_Offerta__c offCEB                     = new Z_Offerta__c(Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione, Z_Richiesta_Preventivo__c=listRichPrev[1].Id);
        List<Z_Gruppo_offerta__c> listGrpCEB    = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOffCEB   = new List<Z_RigaOfferta__c>();

        TestMethod_Data.createOfferta(Cost.RP_SISTEMA_CEB, offCEB, listGrpCEB, listRigaOffCEB, listArt, listExt[0]);
        Test.startTest();


        //Accedo alla pagina con una richiesta preventivo NON valida
        rpra = new RichiestaPrev_RegCodArt(new apexPages.Standardcontroller(listRichPrev[1]));

        //Seleziono il cliente
        rpra.grpAcc.Z_ClienteRegCodArt__c = acc.Id;
        rpra.reloadClienteRegCodArt();

        //Rimuovo il cliente
        rpra.grpAcc.Z_ClienteRegCodArt__c = null;
        rpra.reloadClienteRegCodArt();

        //Aggiorno lo stato del preventivo
        Z_RichiestaPreventivo__c rpCEB = listRichPrev[1];
        rpCeb.Z_Stato__c= Cost.RP_STAGE_ACCETTATA_TRATT;
        update rpCEB;

        //Aggiorno lo stato dell'offerta
        //offCEB.Z_Stato__c = Cost.OFFERTA_STAGE_InOfferta;
        //update offCEB;

        //Rientro nella pagina
        rpra = new RichiestaPrev_RegCodArt(new apexPages.Standardcontroller(listRichPrev[1]));

        //Riseleziono il cliente
        rpra.grpAcc.Z_ClienteRegCodArt__c = acc.Id;
        rpra.reloadClienteRegCodArt();

        //Seleziono il valore "Nessuno" e provo a salvare
        rpra.selCode = RichiestaPrev_RegCodArt.SelOpt.Nessuno.name();
        rpra.saveCodArt();

        //Inserisco un codice Bic-Esic per il cliente
        Z_Codice_Cliente_Bic_Esic__c ccbe = TestMethod_Data.createCodiceClienteBicEsic(acc);
        insert ccbe;

        //Ricarico la tendina dei codici clienti bic-esic
        rpra.reloadClienteRegCodArt();

        //Seleziono la voce e genero il codice
        rpra.selCode = ccbe.Z_Codice_Cliente_Esic__c;

        //Genero il progressivo
        rpra.saveCodArt();

        //Tento di rigenerare il codice ma, essendo generato, appare l'avviso all'utente
        rpra.saveCodArt();

        //************ Inizio test RichiestaPrev_SearchRegCodArt *************
        RichiestaPrev_SearchRegCodArt rp_srca = new RichiestaPrev_SearchRegCodArt();
        rp_srca.searchResults();

        system.debug(LoggingLevel.ERROR,'$$$ rpra.selCode '+rpra.selCode);

        Map<Id,Z_Gruppo_offerta__c>  mapGO = new Map<Id,Z_Gruppo_offerta__c>([  select id,Z_CodArtReg__c,
                                                                                        Z_Offerta__r.Z_Richiesta_Preventivo__c
                                                                                from Z_Gruppo_offerta__c]);

        //Seleziono un solo codice
        //List<Id> listId = new List<Id>();
        for(Id gpId: mapGO.keySet()){

            rpra.selCode = mapGO.get(gpId).Z_CodArtReg__c;
            break;
            //listId.add(gpId);
        }

        //Imposto il valore da ricercare senza trovare risultati, perché non sono stati aggiunti al test i risultati
        rp_srca.searchCode = rpra.selCode;
        rp_srca.searchResults();

        //La ricerca dà esito positivo
        //Test.setFixedSearchResults(listId);
        //rp_srca.searchResults();

        //Aggiorno e cancello la richiesta preventivo
        rpCEB.Z_Stato__c = Cost.RP_STAGE_APERTA;
        update rpCEB;
        delete rpCEB;

        //Ripeto la ricerca che trova i gruppi ma NON la richiesta preventivo
        rp_srca.searchResults();

        //************ Fine test RichiestaPrev_SearchRegCodArt *************

        Test.stopTest();
    }

    //17/03/2014:ABorsani: il metodo copre le classi
    //  1) RichiestaPrev_RegCodArt per la generazione dell'ordine
    static testMethod void RichiestaPrev_RegCodArt_Ord(){

        //Recupero articoli
        List<Product2> listPrd = [select id
                                from Product2
                                where recordtypeId=:Cost.RECORD_TYPE_ARTICOLO
                                limit 151];

        List<Product2> listArt = new List<Product2>{listPrd[0],listPrd[100],listPrd[120],listPrd[150]};

        //Recupero estensione listino
        List<Z_Listino__c> listExt = [select id
                                        from Z_Listino__c];*/
        /*//Recupero il listino
        List<Pricebook2> listPb = [select id
                                    from Pricebook2];*/
/*Dario Buitta 2023-09-05 Pulizia
        //Recupero l'account
        Account acc = [select id
                        from Account
                        limit 1];

        //Creazione Richieste Preventivo
        List<Z_RichiestaPreventivo__c> listRichPrev = new List<Z_RichiestaPreventivo__c>();
        Z_RichiestaPreventivo__c tmpRichPrev;
        for(integer i=0;i<2;i++){

            if(Math.mod(i,2)==0)
                tmpRichPrev = TestMethod_Data.createRichiestaPrev();
            else
                tmpRichPrev = TestMethod_Data.createRichiestaPrev(Cost.RP_SISTEMA_CEB);

            listRichPrev.add(tmpRichPrev);
        }
        insert listRichPrev;

        //Genero l'offerta CEB sul preventivo omonimo
        Z_Offerta__c offCEB                     = new Z_Offerta__c(Z_Stato__c                = Cost.OFFERTA_STAGE_InLavorazione,
                                                                    Z_Richiesta_Preventivo__c= listRichPrev[1].Id);
        List<Z_Gruppo_offerta__c> listGrpCEB    = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOffCEB   = new List<Z_RigaOfferta__c>();

        TestMethod_Data.createOfferta(Cost.RP_SISTEMA_CEB, offCEB, listGrpCEB, listRigaOffCEB, listArt, listExt[0]);
        Test.startTest();


        //Inserisco un codice Bic-Esic per il cliente
        Z_Codice_Cliente_Bic_Esic__c ccbe = TestMethod_Data.createCodiceClienteBicEsic(acc);
        insert ccbe;

        //Aggiorno lo stato del preventivo
        //Z_RichiestaPreventivo__c rpCEB = listRichPrev[1];
        //rpCeb.Z_Stato__c= Cost.RP_STAGE_ACCETTATA_TRATT;
        //update rpCEB;

        //Rientro nella pagina
        RichiestaPrev_RegCodArt rpra = new RichiestaPrev_RegCodArt(new apexPages.Standardcontroller(listRichPrev[1]));

        //Seleziono il cliente
        rpra.grpAcc.Z_ClienteRegCodArt__c = acc.Id;
        rpra.reloadClienteRegCodArt();

        //Seleziono la voce per gnerare il codice
        rpra.selCode = ccbe.Z_Codice_Cliente_Esic__c;

        //Tentativo di generazione ordine BIC
        //Non specificati numero e scadenza ordine
        rpra.generaOrdine();

        rpra.ord.Z_NumRif__c = 'numrif';
        rpra.ord.Z_DataScadenza__c =date.today();

        //Nuovo tentativo senza selezionare le righe
        rpra.generaOrdine();

        for(RichiestaPrev_RegCodArt.custGrpOff custGrp :rpra.custListGrp)
            custGrp.selected = true;

        //Nuovo tentativo ma qta art access è vuota
        rpra.generaOrdine();

        //Specifico qta
        for(RichiestaPrev_RegCodArt.custGrpOff custGrp :rpra.custListGrp)
            custGrp.grp.Z_QtaArtAcc__c = 5;
        //Nuovo tentativo ma qta art access è vuota
        rpra.generaOrdine();

        //Definisco i prodotti del gruppo come speciali
        for(Product2 prd: listArt)
            prd.Z_ArticoloSpeciale__c = true;
        update listArt;

        //Imposto i prezzi per la gestione a lotti
        for(Z_RigaOfferta__c ro: listRigaOffCEB){

            ro.Z_PrezzoLotto1__c = 10;
            ro.Z_PrezzoLotto2__c = 20;
            ro.Z_PrezzoLotto3__c = 30;
        }
        update listRigaOffCEB;

        //Aggiornamento gruppi impostandoli con gestione a lotti
        integer i=0;
        for(Z_Gruppo_offerta__c grp: listGrpCEB){
            grp.Z_GestioneLotti__c  = true;
            grp.Z_QtaArtAcc__c      = 2;
        }
        update listGrpCEB;

        //Rientro nella pagina
        rpra = new RichiestaPrev_RegCodArt(new apexPages.Standardcontroller(listRichPrev[1]));
        rpra.ord.Z_NumRif__c = 'numrif';
        rpra.ord.Z_DataScadenza__c =date.today();

        //Seleziono righe
        for(RichiestaPrev_RegCodArt.custGrpOff custGrp :rpra.custListGrp)
            custGrp.selected = true;

        //Nuovo tentativo ma non è stato selezionato il prezzo
        rpra.generaOrdine();

        i=0;
        boolean isSent;
        for(RichiestaPrev_RegCodArt.custGrpOff custGrp :rpra.custListGrp){

            custGrp.selected = true;
            custGrp.selLotto = String.valueOf(Math.mod(i,3)+1);

            //Copertura riga
            isSent = custGrp.isSent;

            i++;
        }
        rpra.generaOrdine();

        Test.stopTest();
    }

    //14/03/2017:ABorsani:creato per coprire il caso di un'offerta BMS
    static testMethod void RichiestaPrev_SelectOfferte_BMS(){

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
        Account acc = [select id
                        from Account
                        limit 1];

        //Creazione Richieste Preventivo
        List<Z_RichiestaPreventivo__c> listRichPrev = new List<Z_RichiestaPreventivo__c>();
        Z_RichiestaPreventivo__c tmpRichPrev;
        for(integer i=0;i<2;i++){

            tmpRichPrev = TestMethod_Data.createRichiestaPrev(Cost.RP_SISTEMA_BMS);
            //tmpRichPrev.Z_Stato__c = Cost.RP_STAGE_APERTA;

            listRichPrev.add(tmpRichPrev);
        }
        insert listRichPrev;

        tmpRichPrev = listRichPrev[1];

        //Genero l'offerta BMS sul preventivo omonimo
        Z_Offerta__c offBMS                     = new Z_Offerta__c(Z_Stato__c                = Cost.OFFERTA_STAGE_InLavorazione,
                                                                    Z_Richiesta_Preventivo__c= tmpRichPrev.Id);
        List<Z_Gruppo_offerta__c> listGrpBMS    = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOffBMS   = new List<Z_RigaOfferta__c>();
        Test.startTest();
        TestMethod_Data.createOfferta(Cost.RP_SISTEMA_BMS, offBMS, listGrpBMS, listRigaOffBMS, listArt, listExt[0]);

        //Imposto stato elaborata
        update new Z_Offerta__c(id=offBMS.Id,
                                Z_Stato__c = Cost.OFFERTA_STAGE_Elaborata,Z_Elaborato__c = true,Z_Variante_Quadri__c=false);



        PageReference currPage = new PageReference('/apex/RichiestaPrev_SelectOfferte');
        Test.setCurrentPage(currPage);

        //Accedo alla pagina con la richiesta preventivo valida ma NON in stato Aperta, necessario per la composizione al salvataggio
        ApexPages.currentPage().getParameters().put('idRichPrev', tmpRichPrev.Id);
        RichiestaPrev_SelectOfferte rpso = new RichiestaPrev_SelectOfferte();
        rpso.salva();

        //Forzatura stato in offerta, per consentire chiusura
        for(Z_RichiestaPreventivo__c rp: listRichPrev)
            rp.Z_Stato__c = Cost.RP_STAGE_APERTA;
        update listRichPrev;

        rpso = new RichiestaPrev_SelectOfferte();
        //Seleziono l'offerta e tento di portala in stato "In Offerta"
        rpso.vCustomOff[0].selected = true;
        rpso.salva();

        //Cancello il preventivo e tento di salvare nuovamente
        delete tmpRichPrev;
        rpso.salva();

        //Copertura variabili
        List<Z_Offerta__c> vOfferte = rpso.vOfferte;
        String inOff                = rpSo.inOfferta;

        Test.stopTest();

    }

    //10/10/2017:ABorsani:creato per coprire la stampa dei quadri QDR
    //Copertura classi
    //1) RichiestaPrev_PreviewStampaQDR
    //2) RichiestaPrev_StampaQDR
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

        optyList.add(opp);


        Opportunity opp2 = TestMethod_Data.createOptyNew('Qualifica', 'Sell in', 'Famiglia');
        opp2.Name = 'Test';
        opp2.AccountId=acc.Id;
        opp2.DaAssegnare__c=true;
        opp2.CloseDate= date.today().addDays(1);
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

        //Generazione codice cortesia sequenziale
        insert listCCBE;

        //Creazione Richieste Preventivo quadri
        List<Z_RichiestaPreventivo__c> listRichPrev = new List<Z_RichiestaPreventivo__c>();
        Z_RichiestaPreventivo__c tmpRichPrev;
        for(integer i=0;i<2;i++){

            tmpRichPrev = TestMethod_Data.createRichiestaPrev(Cost.RP_SISTEMA_Quadri);
            tmpRichPrev.Z_Stato__c = RichiestaPrev_PreviewStampaQDR.listStatusRP[0];

            listRichPrev.add(tmpRichPrev);
        }
        insert listRichPrev;

        tmpRichPrev = listRichPrev[1];

        //Genero l'offerta QDR sul preventivo omonimo
        Z_Offerta__c offQDR                     = new Z_Offerta__c( Z_Richiesta_Preventivo__c= tmpRichPrev.Id,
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
        Test.startTest();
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

    //05/02/2013:ABorsani: creato metodo di test che copre
    //  - Classe RichiestaPrev_SelectOfferte
    //  - Classe RichiestaPrev_CondizComm
    //  - Classe RichPrev_RichiestaRevisione
    //  - Classe Util_RichiestaPrevCondizComm
    //
    static testMethod void RichiestaPrev_CondizComm(){

        //Recupero articoli
        List<Product2> listPrd = [select id
                                from Product2
                                where recordtypeId=:Cost.RECORD_TYPE_ARTICOLO
                                limit 151];

       /* List<Product2> listSquadra = [select id, ProductCode
                                        from Product2
                                        where recordtypeId=:Cost.RECORD_TYPE_Squadra
                                        limit 5];
*//*Dario Buitta 2023-09-05 Pulizia
        List<Product2> listArt = new List<Product2>{listPrd[0],listPrd[100],listPrd[120],listPrd[150]};

        //Recupero estensione listino
        List<Z_Listino__c> listExt = [select id
                                        from Z_Listino__c];
     /*   //Recupero il listino
        List<Pricebook2> listPb = [select id
                                    from Pricebook2];

        //Recupero l'account
        Account acc = [select id
                        from Account
                        limit 1];*/
/*Dario Buitta 2023-09-05 Pulizia
        //Creazione Richiesta Preventivo
        Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
        richPrev.Z_Stato__c = Cost.RP_STAGE_APERTA;
        insert richPrev;

        //Creazione Offerta
        Z_Offerta__c off                    = new Z_Offerta__c(Z_Richiesta_Preventivo__c=richPrev.Id, Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione,Z_Elaborato__c = true,Z_Variante_Quadri__c=false);
        List<Z_Gruppo_offerta__c> listGrp   = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOff  = new List<Z_RigaOfferta__c>();

        TestMethod_Data.createOfferta(off, listGrp, listRigaOff, listArt, listExt[0]);
        Test.startTest();
        //Imposto Quantità, Prezzo e Costo valorizzati per consentire il richiamo del processo
        //di approvazione per alzare il flag "Elaborata", perché un WF abbassa tale flag
        for(Z_RigaOfferta__c rigaOff: listRigaOff){

            rigaOff.Z_Quantity__c       = 100;
            rigaOff.Z_PrezzoVendita__c  = 100;
            rigaOff.Z_Costo__c          = 8;
        }
        update listRigaOff;



        //Mando in approvazione la trattativa affinché sia spuntato il flag "Elaborata"
        //Offerta_Handler.CallApprovalProcess(off.Id);

        //----------------------------

        //Specifico un codice inesistente di prodotto per coprire il metodo Offerta_Utils.getSquadraQMC()



        //Prodotto__c prodCS = TestMethod_Data.createProdottoCustomSetting(new Product2(ProductCode=listSquadra[0].ProductCode));

        RichPrevCost__c rpCS = [ select id
                                 from RichPrevCost__c
                                 limit 1];
        rpCs.SogliaTotalePrezzo__c = 1000000000;
        update rpCS;

        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put('idRichPrev', richPrev.Id);
        RichiestaPrev_SelectOfferte rpso = new RichiestaPrev_SelectOfferte();

        //Metto l'offerta in offerta ma manca il nel custom setting il prodotto QMC
        rpso.vCustomOff[0].selected = true;
        rpso.showPick();

        //Il totale supera la soglia, pertanto aggiorno la soglia
        rpso.salva();

        //********** Inizio copertura classe RichiestaPrev_CondizComm ****************

        //Genera eccezione perché la richiesta preventivo non è valida
        RichiestaPrev_CondizComm rpcc = new RichiestaPrev_CondizComm(new ApexPages.Standardcontroller(
                                                            new Z_RichiestaPreventivo__c()));

        //Genera eccezione perché manca il custom setting Prodotto__c
        //RichiestaPrev_CondizComm
        rpcc = new RichiestaPrev_CondizComm(new ApexPages.Standardcontroller(
                                                            new Z_RichiestaPreventivo__c(Id=richPrev.Id)));

        //Aggiorno la squadra senza scrivere i valori sul db
        rpcc.updateSquadra();
        //rpcc.ResetValoriSQDR();

        //Simulo la ricomposizione del preventivo
        rpcc.componiPreventivo();

        //Salvo ed esco dalla pagina
        rpcc.ApplicaValoriSQDR();

        //Lavoro sui prodotti selezionando la prima e unica offerta
        rpcc.idOffSel = rpcc.allOff[1].getValue();
        rpcc.changeProdDetail();

        //Aggiorno i prodotti senza scrivere i valori sul db
        rpcc.updateProdotto();
        //rpcc.ResetValoriPRD();

        //Salvo i valori sul db
        rpcc.ApplicaValoriPRD();

        //********** Fine copertura classe RichiestaPrev_CondizComm ****************

        //********** Inizio copertura classe RichPrev_RichiestaRevisione *************

        //Accedo alla pagina senza la richiesta preventivo valida
        RichPrev_RichiestaRevisione rprr = new RichPrev_RichiestaRevisione(new ApexPages.StandardController(new Z_RichiestaPreventivo__c()));

        //Provo a salvare in questa situazione anomala per coprire la parte di "catch"
        rprr.salva();

        //Accedo alla pagina con una valida richiesta preventivo
        rprr = new RichPrev_RichiestaRevisione(new ApexPages.StandardController(new Z_RichiestaPreventivo__c(Id=richPrev.Id)));

        //Provo a salvare dopo aver selezionato un'offerta della richiesta preventivo ma senza specificare il motivo
        rprr.vCustomOff[0].selected = true;
        rprr.salva();

        //Salvo correttamente la richiesta di revisione
        rprr.vCustomOff[0].offerta.Z_Motivo__c = 'my reason';
        rprr.salva();

        //********** Fine copertura classe RichPrev_RichiestaRevisione *************

        Test.stopTest();

    }

    //12/04/2018:ABorsani: creato metodo di test che copre
    //  - Classe RichiestaPrev_CondizComm
    //  - Classe Batch_CondizComm
    //  - Classe Util_RichiestaPrevCondizComm
    //
    static testMethod void Test_BatchCondizComm_Success(){

        //Recupero articoli
        List<Product2> listPrd = [select id
                                from Product2
                                where recordtypeId=:Cost.RECORD_TYPE_ARTICOLO
                                limit 151];

        List<Product2> listSquadra = [select id, ProductCode
                                        from Product2
                                        where recordtypeId=:Cost.RECORD_TYPE_Squadra
                                        limit 5];

        List<Product2> listArt = new List<Product2>{listPrd[0],listPrd[100],listPrd[120],listPrd[150]};

        //Recupero estensione listino
        List<Z_Listino__c> listExt = [select id
                                        from Z_Listino__c];
        //Recupero il listino
        List<Pricebook2> listPb = [select id
                                    from Pricebook2];

        //Recupero l'account
        Account acc = [select id
                        from Account
                        limit 1];

        //Creazione Richiesta Preventivo
        Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
        richPrev.Z_Stato__c = Cost.RP_STAGE_APERTA;
        insert richPrev;

        //Creazione Offerta
        Z_Offerta__c off                    = new Z_Offerta__c(Z_Richiesta_Preventivo__c=richPrev.Id, Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione,Z_Elaborato__c = true,Z_Variante_Quadri__c=false);
        List<Z_Gruppo_offerta__c> listGrp   = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOff  = new List<Z_RigaOfferta__c>();
        Test.startTest();
        TestMethod_Data.createOfferta(off, listGrp, listRigaOff, listArt, listExt[0]);

        //Imposto Quantità, Prezzo e Costo valorizzati per consentire il richiamo del processo
        //di approvazione per alzare il flag "Elaborata", perché un WF abbassa tale flag
        for(Z_RigaOfferta__c rigaOff: listRigaOff){

            rigaOff.Z_Quantity__c       = 100;
            rigaOff.Z_PrezzoVendita__c  = 100;
            rigaOff.Z_Costo__c          = 8;
        }
        update listRigaOff;



        //Mando in approvazione la trattativa affinché sia spuntato il flag "Elaborata"
        //Offerta_Handler.CallApprovalProcess(off.Id);


        //----------------------------

        //Specifico un codice inesistente di prodotto per coprire il metodo Offerta_Utils.getSquadraQMC()
//        Prodotto__c prodCS = TestMethod_Data.createProdottoCustomSetting(new Product2(ProductCode=listSquadra[0].ProductCode));

        RichPrevCost__c rpCS = [ select id
                                 from RichPrevCost__c
                                 limit 1];
        rpCs.SogliaTotalePrezzo__c = 1000000000;
        update rpCS;

        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put('idRichPrev', richPrev.Id);
        RichiestaPrev_SelectOfferte rpso = new RichiestaPrev_SelectOfferte();

        //Metto l'offerta in offerta ma manca il nel custom setting il prodotto QMC
        rpso.vCustomOff[0].selected = true;
        rpso.showPick();

        //Il totale supera la soglia, pertanto aggiorno la soglia
        rpso.salva();

        //Imposto limite esecuzione batch a 0
        Offerta__c offCS = TestMethod_Data.createOffertaCustomSetting();
        offCS.Z_MinNumRigheBatch__c = 0;
        update offCS;

        //Specifico email template
        Emailtemplate emTemplSucc, emTemplFail;

        system.runAs(new User(Id=userInfo.getUserId())){

            //creazione email template
            emTemplSucc = TestMethod_Data.createEmailTemplate('MyFakeDevNameSucc');
            emTemplFail = TestMethod_Data.createEmailTemplate('MyFakeDevNameFail');

            insert new List<EmailTemplate>{emTemplSucc, emTemplFail};
        }

        //Inserimento custom setting email
        Email__c emCS = TestMethod_Data.createEmailCustomSetting();
        emCS.MailBatchCondizCommSucc__c = emTemplSucc.developerName;
        emCS.MailBatchCondizCommFail__c = emTemplFail.developerName;
        update emCS;

        //********** Inizio copertura classe RichiestaPrev_CondizComm ****************

        //Genera eccezione perché la richiesta preventivo non è valida
        RichiestaPrev_CondizComm rpcc = new RichiestaPrev_CondizComm(new ApexPages.Standardcontroller(
                                                                        new Z_RichiestaPreventivo__c(Id=richPrev.Id)));

        //Salvo ed esco dalla pagina
        rpcc.ApplicaValoriSQDR();

        //********** Fine copertura classe RichiestaPrev_CondizComm ****************

        Test.stopTest();

    }

    //12/04/2018:ABorsani: creato metodo di test che copre
    //  - Classe RichiestaPrev_CondizComm
    //  - Classe Batch_CondizComm
    //  - Classe Util_RichiestaPrevCondizComm
    //
    static testMethod void Test_BatchCondizComm_Fail(){

        //Recupero articoli
        List<Product2> listPrd = [select id
                                from Product2
                                where recordtypeId=:Cost.RECORD_TYPE_ARTICOLO
                                limit 151];

        List<Product2> listSquadra = [select id, ProductCode
                                        from Product2
                                        where recordtypeId=:Cost.RECORD_TYPE_Squadra
                                        limit 5];

        List<Product2> listArt = new List<Product2>{listPrd[0],listPrd[100],listPrd[120],listPrd[150]};

        //Recupero estensione listino
        List<Z_Listino__c> listExt = [select id
                                        from Z_Listino__c];
        //Recupero il listino
        List<Pricebook2> listPb = [select id
                                    from Pricebook2];

        //Recupero l'account
        Account acc = [select id
                        from Account
                        limit 1];

        //Creazione Richiesta Preventivo
        Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
        richPrev.Z_Stato__c = Cost.RP_STAGE_APERTA;
        insert richPrev;

        //Creazione Offerta
        Z_Offerta__c off                    = new Z_Offerta__c(Z_Richiesta_Preventivo__c=richPrev.Id, Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione,Z_Elaborato__c = true,Z_Variante_Quadri__c=false);
        List<Z_Gruppo_offerta__c> listGrp   = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOff  = new List<Z_RigaOfferta__c>();
        Test.startTest();
        TestMethod_Data.createOfferta(off, listGrp, listRigaOff, listArt, listExt[0]);

        //Imposto Quantità, Prezzo e Costo valorizzati per consentire il richiamo del processo
        //di approvazione per alzare il flag "Elaborata", perché un WF abbassa tale flag
        for(Z_RigaOfferta__c rigaOff: listRigaOff){

            rigaOff.Z_Quantity__c       = 100;
            rigaOff.Z_PrezzoVendita__c  = 100;
            rigaOff.Z_Costo__c          = 8;
        }
        update listRigaOff;



        //Mando in approvazione la trattativa affinché sia spuntato il flag "Elaborata"
        //Offerta_Handler.CallApprovalProcess(off.Id);

        //********** Inizio copertura classe RichiestaPrev_SelectOfferte ****************

        PageReference currPage = new PageReference('/apex/RichiestaPrev_SelectOfferte');
        Test.setCurrentPage(currPage);

        //Accedo alla pagina senza aver specificato la richiesta preventivo
        RichiestaPrev_SelectOfferte rpso = new RichiestaPrev_SelectOfferte();

        //Accedo alla pagina con la richiesta preventivo valida
        ApexPages.currentPage().getParameters().put('idRichPrev', richPrev.Id);
        rpso = new RichiestaPrev_SelectOfferte();

        try{
            //Salvo le righe senza mettere la spunta: non accade nulla
            rpso.salva();
        }catch(Exception e){}

        //Metto l'offerta in stato non presentata senza specificare il motivo: generazione messaggio
        rpso.vCustomOff[0].StatoSelected = Cost.OFFERTA_STAGE_NonPresentata;
        rpso.salva();

        //Metto l'offerta in offerta ma manca il nel custom setting il prodotto QMC
        rpso.vCustomOff[0].selected = true;
        rpso.vCustomOff[0].StatoSelected = null;
        rpso.salva();

        //Specifico un codice inesistente di prodotto per coprire il metodo Offerta_Utils.getSquadraQMC()
//        Prodotto__c prodCS = TestMethod_Data.createProdottoCustomSetting(new Product2(ProductCode=listSquadra[0].ProductCode));
        rpso.salva();

        //Specifico il codice corretto del prodotto QMC
       // prodCS.Z_ProductCodeSquadraQMC__c = listSquadra[0].ProductCode;//listProd2[0].ProductCode;
        //update prodCS;

        //Il totale supera la soglia, pertanto aggiorno la soglia
        rpso.salva();

        List<RichPrevCost__c> listRPC = [select id from RichPrevCost__c];
        RichPrevCost__c rpCS = listRPC[0];
        rpCs.SogliaTotalePrezzo__c = 1000000000;
        update rpCS;

        //L'offerta passa nello stato "In offerta" così come la richiesta preventivo
        rpso.salva();

        rpso.showPick();
        rpso.annulla();

        //Copro il metodo
        RichiestaPrev_SelectOfferte.checkOfferte(richPrev.Id);

        //Ricarico la pagina con l'offerta in offerta per coprire il costruttore
        rpso = new RichiestaPrev_SelectOfferte();
        //********** Fine copertura classe RichiestaPrev_SelectOfferte ****************

        //Imposto limite esecuzione batch a 0
        Offerta__c offCS = TestMethod_Data.createOffertaCustomSetting();
        offCS.Z_MinNumRigheBatch__c = 0;
        update offCS;

        //Specifico email template
        Emailtemplate emTemplSucc, emTemplFail;

        system.runAs(new User(Id=userInfo.getUserId())){

            //creazione email template
            emTemplSucc = TestMethod_Data.createEmailTemplate('MyFakeDevNameSucc');
            emTemplFail = TestMethod_Data.createEmailTemplate('MyFakeDevNameFail');

            insert new List<EmailTemplate>{emTemplSucc, emTemplFail};
        }

        //Inserimento custom setting email
        Email__c emCS = TestMethod_Data.createEmailCustomSetting();
        emCS.MailBatchCondizCommSucc__c = emTemplSucc.developerName;
        emCS.MailBatchCondizCommFail__c = emTemplFail.developerName;
        update emCS;

        //********** Inizio copertura classe RichiestaPrev_CondizComm ****************

        //Genera eccezione perché la richiesta preventivo non è valida
        RichiestaPrev_CondizComm rpcc = new RichiestaPrev_CondizComm(new ApexPages.Standardcontroller(
                                                                        new Z_RichiestaPreventivo__c(Id=richPrev.Id)));

        //Salvo ed esco dalla pagina
        rpcc.ApplicaValoriSQDR();

        //Attivo flag per eccezione
        //Batch_CondizComm.fakeException = true;

        //********** Fine copertura classe RichiestaPrev_CondizComm ****************

        Test.stopTest();

    }

    //16/04/2018:ABorsani: creato metodo di test che copre
    //  - Classe RichiestaPrev_SelectOfferte
    //
    static testMethod void RichiestaPrev_SelectOfferte(){

        //Recupero articoli
        List<Product2> listPrd = [select id
                                from Product2
                                where recordtypeId=:Cost.RECORD_TYPE_ARTICOLO
                                limit 151];

        List<Product2> listSquadra = [select id, ProductCode
                                        from Product2
                                        where recordtypeId=:Cost.RECORD_TYPE_Squadra
                                        limit 5];

        List<Product2> listArt = new List<Product2>{listPrd[0],listPrd[100],listPrd[120],listPrd[150]};

        //Recupero estensione listino
        List<Z_Listino__c> listExt = [select id
                                        from Z_Listino__c];
        //Recupero il listino
        List<Pricebook2> listPb = [select id
                                    from Pricebook2];

        //Recupero l'account
        Account acc = [select id
                        from Account
                        limit 1];

        //Creazione Richiesta Preventivo
        Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
        richPrev.Z_Stato__c = Cost.RP_STAGE_APERTA;
        insert richPrev;

        //Creazione Offerta
        Z_Offerta__c off                    = new Z_Offerta__c(Z_Richiesta_Preventivo__c=richPrev.Id, Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione,Z_Elaborato__c = true,Z_Variante_Quadri__c=false);
        List<Z_Gruppo_offerta__c> listGrp   = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOff  = new List<Z_RigaOfferta__c>();
        Test.startTest();
        TestMethod_Data.createOfferta(off, listGrp, listRigaOff, listArt, listExt[0]);

        //Imposto Quantità, Prezzo e Costo valorizzati per consentire il richiamo del processo
        //di approvazione per alzare il flag "Elaborata", perché un WF abbassa tale flag
        for(Z_RigaOfferta__c rigaOff: listRigaOff){

            rigaOff.Z_Quantity__c       = 100;
            rigaOff.Z_PrezzoVendita__c  = 100;
            rigaOff.Z_Costo__c          = 8;
        }
        update listRigaOff;



        //Mando in approvazione la trattativa affinché sia spuntato il flag "Elaborata"
        //Offerta_Handler.CallApprovalProcess(off.Id);

        //********** Inizio copertura classe RichiestaPrev_SelectOfferte ****************

        //Accedo alla pagina senza aver specificato la richiesta preventivo
        RichiestaPrev_SelectOfferte rpso = new RichiestaPrev_SelectOfferte();

        //Accedo alla pagina con la richiesta preventivo valida
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put('idRichPrev', richPrev.Id);
        rpso = new RichiestaPrev_SelectOfferte();

        try{
            //Salvo le righe senza mettere la spunta: non accade nulla
            rpso.salva();
        }catch(Exception e){}

        //Metto l'offerta in stato non presentata senza specificare il motivo: generazione messaggio
        rpso.vCustomOff[0].StatoSelected = Cost.OFFERTA_STAGE_NonPresentata;
        rpso.salva();

        //Metto l'offerta in offerta ma manca il nel custom setting il prodotto QMC
        rpso.vCustomOff[0].selected = true;
        rpso.vCustomOff[0].StatoSelected = null;
        rpso.salva();

        //Specifico un codice inesistente di prodotto per coprire il metodo Offerta_Utils.getSquadraQMC()
//        Prodotto__c prodCS = TestMethod_Data.createProdottoCustomSetting(new Product2(ProductCode=listSquadra[0].ProductCode));
        rpso.salva();

        //Specifico il codice corretto del prodotto QMC
       // prodCS.Z_ProductCodeSquadraQMC__c = listSquadra[0].ProductCode;//listProd2[0].ProductCode;
       // update prodCS;

        //Il totale supera la soglia, pertanto aggiorno la soglia
        rpso.salva();

        List<RichPrevCost__c> listRPC = [select id from RichPrevCost__c];
        RichPrevCost__c rpCS = listRPC[0];
        rpCs.SogliaTotalePrezzo__c = 1000000000;
        update rpCS;

        //L'offerta passa nello stato "In offerta" così come la richiesta preventivo
        rpso.salva();

        rpso.showPick();
        rpso.annulla();

        //Copro il metodo
        RichiestaPrev_SelectOfferte.checkOfferte(richPrev.Id);

        //Ricarico la pagina con l'offerta in offerta per coprire il costruttore
        rpso = new RichiestaPrev_SelectOfferte();
        //********** Fine copertura classe RichiestaPrev_SelectOfferte ****************

        Test.stopTest();
    }

    //16/04/2018:ABorsani: creato metodo di test che copre
    //  - Classe RichiestaPrev_SelectOfferte
    //
    static testMethod void RichiestaPrev_SelectOfferte_Batch(){

        String BasicNormalize= Normalization.BasicNormalize('test name');
        String NormalizeAddress= Normalization.NormalizeAddress('test name');
        String NormalizeName= Normalization.NormalizeName('test name');

        //Recupero articoli
        List<Product2> listPrd = [select id
                                from Product2
                                where recordtypeId=:Cost.RECORD_TYPE_ARTICOLO
                                limit 151];

        List<Product2> listSquadra = [select id, ProductCode
                                        from Product2
                                        where recordtypeId=:Cost.RECORD_TYPE_Squadra
                                        limit 5];

        List<Product2> listArt = new List<Product2>{listPrd[0],listPrd[100],listPrd[120],listPrd[150]};

        //Recupero estensione listino
        List<Z_Listino__c> listExt = [select id
                                        from Z_Listino__c];
        //Recupero il listino
        List<Pricebook2> listPb = [select id
                                    from Pricebook2];

        //Recupero l'account
        Account acc = [select id
                        from Account
                        limit 1];

        //Creazione Richiesta Preventivo
        Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
        richPrev.Z_Stato__c = Cost.RP_STAGE_APERTA;
        insert richPrev;

        //Creazione Offerta
        Z_Offerta__c off                    = new Z_Offerta__c(Z_Richiesta_Preventivo__c=richPrev.Id, Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione,Z_Elaborato__c = true,Z_Variante_Quadri__c=false);
        List<Z_Gruppo_offerta__c> listGrp   = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOff  = new List<Z_RigaOfferta__c>();
        Test.startTest();
        TestMethod_Data.createOfferta(off, listGrp, listRigaOff, listArt, listExt[0]);

        //Imposto Quantità, Prezzo e Costo valorizzati per consentire il richiamo del processo
        //di approvazione per alzare il flag "Elaborata", perché un WF abbassa tale flag
        for(Z_RigaOfferta__c rigaOff: listRigaOff){

            rigaOff.Z_Quantity__c       = 100;
            rigaOff.Z_PrezzoVendita__c  = 100;
            rigaOff.Z_Costo__c          = 8;
        }
        update listRigaOff;



        //Mando in approvazione la trattativa affinché sia spuntato il flag "Elaborata"
        //Offerta_Handler.CallApprovalProcess(off.Id);

        //----------------------------

        //Imposto limite esecuzione batch a 0
        Offerta__c offCS = TestMethod_Data.createOffertaCustomSetting();
        offCS.Z_MinNumRigheBatch__c = 0;
        update offCS;

        //Specifico email template
        Emailtemplate emTemplSucc, emTemplFail;

        system.runAs(new User(Id=userInfo.getUserId())){

            //creazione email template
            emTemplSucc = TestMethod_Data.createEmailTemplate('MyFakeDevNameSucc');
            emTemplFail = TestMethod_Data.createEmailTemplate('MyFakeDevNameFail');

            insert new List<EmailTemplate>{emTemplSucc, emTemplFail};
        }

        //Inserimento custom setting email
        Email__c emCS = TestMethod_Data.createEmailCustomSetting();
        emCS.MailBatchComponiPrevSucc__c = emTemplSucc.developerName;
        emCS.MailBatchComponiPrevFail__c = emTemplFail.developerName;
        update emCS;

        //Specifico un codice inesistente di prodotto per coprire il metodo Offerta_Utils.getSquadraQMC()
       // Prodotto__c prodCS = TestMethod_Data.createProdottoCustomSetting(new Product2(ProductCode=listSquadra[0].ProductCode));

        RichPrevCost__c rpCS = [ select id
                                 from RichPrevCost__c
                                 limit 1];
        rpCs.SogliaTotalePrezzo__c = 1000000000;
        update rpCS;

        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put('idRichPrev', richPrev.Id);
        RichiestaPrev_SelectOfferte rpso = new RichiestaPrev_SelectOfferte();

        //Metto l'offerta in offerta ma manca il nel custom setting il prodotto QMC
        rpso.vCustomOff[0].selected = true;
        rpso.showPick();

        rpso.salva();
        //********** Fine copertura classe RichiestaPrev_SelectOfferte ****************

        Test.stopTest();
    }

    //16/04/2018:ABorsani: creato metodo di test che copre
    //  - Classe RichiestaPrev_SelectOfferte
    //
    static testMethod void RichiestaPrev_SelectOfferte_BatchQMC(){

        //Recupero articoli
        List<Product2> listPrd = [select id
                                from Product2
                                where recordtypeId=:Cost.RECORD_TYPE_ARTICOLO
                                limit 151];

        List<Product2> listSquadra = [select id, ProductCode
                                        from Product2
                                        where recordtypeId=:Cost.RECORD_TYPE_Squadra
                                        limit 5];

        List<Product2> listArt = new List<Product2>{listPrd[0],listPrd[100],listPrd[120],listPrd[150]};

        //Recupero estensione listino
        List<Z_Listino__c> listExt = [select id
                                        from Z_Listino__c];
        //Recupero il listino
        List<Pricebook2> listPb = [select id
                                    from Pricebook2];

        //Recupero l'account
        Account acc = [select id
                        from Account
                        limit 1];

        //Creazione Richiesta Preventivo
        Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
        richPrev.Z_Stato__c = Cost.RP_STAGE_APERTA;
        insert richPrev;

        //Creazione Offerta
        Z_Offerta__c off                    = new Z_Offerta__c(Z_Richiesta_Preventivo__c=richPrev.Id, Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione,Z_Elaborato__c = true,Z_Variante_Quadri__c=false);
        List<Z_Gruppo_offerta__c> listGrp   = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOff  = new List<Z_RigaOfferta__c>();
        Test.startTest();
        TestMethod_Data.createOfferta(off, listGrp, listRigaOff, listArt, listExt[0]);

        for(Z_Gruppo_offerta__c grp: listGrp)
            grp.Z_QuadroMontatoCablato__c = true;
        update listGrp;

        //Imposto Quantità, Prezzo e Costo valorizzati per consentire il richiamo del processo
        //di approvazione per alzare il flag "Elaborata", perché un WF abbassa tale flag
        for(Z_RigaOfferta__c rigaOff: listRigaOff){

            rigaOff.Z_Quantity__c       = 100;
            rigaOff.Z_PrezzoVendita__c  = 100;
            rigaOff.Z_Costo__c          = 8;
        }
        update listRigaOff;



        //Mando in approvazione la trattativa affinché sia spuntato il flag "Elaborata"
        //Offerta_Handler.CallApprovalProcess(off.Id);

        //----------------------------

        //Imposto limite esecuzione batch a 0
        Offerta__c offCS = TestMethod_Data.createOffertaCustomSetting();
        offCS.Z_MinNumRigheBatch__c = 0;
        update offCS;

        //Specifico email template
        Emailtemplate emTemplSucc, emTemplFail;

        system.runAs(new User(Id=userInfo.getUserId())){

            //creazione email template
            emTemplSucc = TestMethod_Data.createEmailTemplate('MyFakeDevNameSucc');
            emTemplFail = TestMethod_Data.createEmailTemplate('MyFakeDevNameFail');

            insert new List<EmailTemplate>{emTemplSucc, emTemplFail};
        }

        //Inserimento custom setting email
        Email__c emCS = TestMethod_Data.createEmailCustomSetting();
        emCS.MailBatchComponiPrevSucc__c = emTemplSucc.developerName;
        emCS.MailBatchComponiPrevFail__c = emTemplFail.developerName;
        update emCS;

        //Specifico un codice inesistente di prodotto per coprire il metodo Offerta_Utils.getSquadraQMC()
        //Prodotto__c prodCS = TestMethod_Data.createProdottoCustomSetting(new Product2(ProductCode=listSquadra[0].ProductCode));

        RichPrevCost__c rpCS = [ select id
                                 from RichPrevCost__c
                                 limit 1];
        rpCs.SogliaTotalePrezzo__c = 1000000000;
        update rpCS;

        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put('idRichPrev', richPrev.Id);
        RichiestaPrev_SelectOfferte rpso = new RichiestaPrev_SelectOfferte();

        //Metto l'offerta in offerta ma manca il nel custom setting il prodotto QMC
        rpso.vCustomOff[0].selected = true;
        rpso.showPick();

        rpso.salva();
        //********** Fine copertura classe RichiestaPrev_SelectOfferte ****************

        Test.stopTest();
    }*/

    @testSetup
    static void generateData(){
        test.startTest();
        //Elude controllo embargo nazione
        //Test_RichiestaPrev.prepareNation();   /*Dario Buitta 2023-09-05 Pulizia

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

    static testMethod void RichiestaPrev_StampaRichQuadri2(){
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
        insert opp;

        Z_Offerta__c preventivo = new Z_Offerta__c();
        preventivo.Name = 'Preventivo Test';
        preventivo.Z_Tipo__c = 'Quadri';
        preventivo.Z_Stato__c = 'In Offerta';
        preventivo.Opportunity__c = opp.Id;
        insert preventivo;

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

        Test.startTest();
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
        insert riga;

        /*PricebookEntry pbe = new PricebookEntry();
        pbe.IsActive = prod1.IsActive;
        pbe.Pricebook2Id = Test.getStandardPricebookId();
        pbe.Product2Id = prod1.Id;
        pbe.UnitPrice = 0;
        insert pbe;*/


/*Dario Buitta 2023-09-05 Pulizia
        RichiestaPrev_StampaRichQuadri srq = new RichiestaPrev_StampaRichQuadri();
        srq.richPrevId  = opp.Id;
        srq.prevId = preventivo.Id;
        srq.getOfferta();

        RichiestaPrev_StampaRichQuadri.custGrpOff gruppoClass = new RichiestaPrev_StampaRichQuadri.custGrpOff (gruppo);*/

        /*
        Bs_Stampa.custRigaOff newCustRigaOffWrap = new Bs_Stampa.custRigaOff(riga1,1,ofCS);
               String myNewCustRigaOffString = '';
               myNewCustRigaOffString = newCustRigaOffWrap.sPrezzoListino;
               myNewCustRigaOffString = newCustRigaOffWrap.sQta;
               myNewCustRigaOffString = newCustRigaOffWrap.sQtaMinAcq;
               myNewCustRigaOffString = newCustRigaOffWrap.sSconto;
               myNewCustRigaOffString = newCustRigaOffWrap.sScontoGG;
               myNewCustRigaOffString = newCustRigaOffWrap.sTotPrezComm;
               myNewCustRigaOffString = newCustRigaOffWrap.sTotPrezCommLotti;
               myNewCustRigaOffString = newCustRigaOffWrap.sPrezComm;
               myNewCustRigaOffString = newCustRigaOffWrap.sPrezCommLotti;
               myNewCustRigaOffString = newCustRigaOffWrap.sTotPrezList;
               myNewCustRigaOffString = newCustRigaOffWrap.sTotPrezGGFinale;
               myNewCustRigaOffString = newCustRigaOffWrap.sPrezGGFinale;
               myNewCustRigaOffString = newCustRigaOffWrap.sPrezGGFinaleLotti;
               myNewCustRigaOffString = newCustRigaOffWrap.sPrezzoListinoGG;
               myNewCustRigaOffString = newCustRigaOffWrap.sTotPrezCommGG;
               myNewCustRigaOffString = newCustRigaOffWrap.sTotPrezListGG;
               Boolean myBool = newCustRigaOffWrap.nonForn;
        */


        Test.stopTest();

    }
}