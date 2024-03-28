@isTest
public class Test_OffertaNew {

    //Copre le classi
    //1) Offerta_Clona
    static testMethod void OffertaClassiVarie() {

        //Recupero estensione listino RR
        List<Z_Listino__c> listExt = [
                select id,Z_Listino__c, Z_Listino_GG_Correlato__c
                from Z_Listino__c
                where name like :(Cost.Listino_RR + '%')
                limit 1
        ];

        List<Product2> listArt = [
                select id
                from Product2
                where RecordTypeId = :Cost.RECORD_TYPE_ARTICOLO
                limit 5
        ];

        /*Dario Buitta 2023-08-03 Pulizia
        //Creazione Richiesta Preventivo
        Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
        insert richPrev;*/

        Z_Offerta__c off = new Z_Offerta__c(Z_Stato__c = Cost.OFFERTA_STAGE_DaAssegnare);//, Z_Richiesta_Preventivo__c = richPrev.Id); /*Dario Buitta 2023-08-03 Pulizia
        List<Z_Gruppo_offerta__c> listGrpCEB = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOffCEB = new List<Z_RigaOfferta__c>();
        TestMethod_Data.createOfferta(Cost.RP_SISTEMA_CEB, off, listGrpCEB, listRigaOffCEB, listArt, listExt[0]);

        //Accedo alla pagina senza un'offerta valida
        Offerta_Clona oc = new Offerta_Clona(new ApexPages.Standardcontroller(new Z_Offerta__c()));
        oc.clona();

        //Riaccedo alla pagina ma con l'offerta valida
        oc = new Offerta_Clona(new ApexPages.Standardcontroller(off));
        //Provo a duplicare solo la testata
        oc.selChoice = Offerta_Clona.Choice.DUPLICA_HEADOFF.Name();
        oc.showPanelListini();  //Metodo richiamato automaticamente dalla pagina
        oc.clona(); //Genera eccezione perche' manca custom setting

        Test.startTest();

        //Creo il record del custom setting affinché la clonazione abbia successo
        Offerta__c offCS = TestMethod_Data.createOffertaCustomSetting();
        oc = new Offerta_Clona(new ApexPages.Standardcontroller(off));
        oc.selChoice = Offerta_Clona.Choice.DUPLICA_HEADOFF.Name();
        oc.showPanelListini();
        oc.clona();

        //Provo a clonare l'offerta senza prodotti
        oc.selChoice = Offerta_Clona.Choice.REV_NOPROD.Name();
        oc.showPanelListini();
        oc.clona(); //Clonazione bloccata per lo stato non valido dell'offerta

        //Aggiorno lo stato dell'offerta
        off.Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione;
        update off;

        //Provo a clonare l'offerta senza prodotti
        oc.selChoice = Offerta_Clona.Choice.REV_NOPROD.Name();
        oc.showPanelListini();
        oc.clona();

        //Aggiorno l'offerta per coprire la parte sulla richiesta quadri
        off.Z_StatoRichiestaQuadri__c = Cost.OFFERTA_RICHIESTAQUADRI_INAPPROVAZ;
        update off;
        oc.clona();

        //Aggiorno nuovamente lo stato dell'offerta perche' l'operazione
        //precedente e' andata a buon fine
        off.Z_StatoRichiestaQuadri__c = null;
        off.Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione;
        //Aggiorno l'offerta per coprire la parte sulle varianti quadro
        off.Z_Variante_Quadri__c = true;
        update off;
        oc.clona();

        //Aggiorno l'offerta per consentire le prossime operazioni
        off.Z_Variante_Quadri__c = false;
        update off;

        Offerta_Utils.CustGrpRighe myCust = new Offerta_Utils.CustGrpRighe(listGrpCEB[0]);
        List<Offerta_Utils.CustGrpRighe> listCustGrp = new List<Offerta_Utils.CustGrpRighe>();
        listCustGrp.add(myCust);
        Map<Id, Product2> mapProd = new Map<Id, Product2>();

        Z_Gruppo_offerta__c gruppoOff = new Z_Gruppo_offerta__c();
        gruppoOff.Name = 'Test';
        gruppoOff.Z_QuadroMontatoCablato__c = true;
        gruppoOff.Z_Quantita__c = 1;
        List<Z_Gruppo_offerta__c> newListgo = new List<Z_Gruppo_offerta__c>();
        newListgo.add(gruppoOff);
        Offerta_Utils.InserisciGruppiRigheOfferta(off, listCustGrp, newListgo, mapProd);

        Pricebook2 newprice = new Pricebook2();
        newprice.Name = Cost.LISTINO_RR + '%';
        newprice.IsActive = true;
        insert newprice;

        Z_Listino__c listino = new Z_Listino__c();
        listino.Name = 'RR-Test';
        listino.Z_Listino__c = newprice.Id;//Test.getStandardPricebookId();
        insert listino;


        Id estListId = off.Z_Listino__c;
        Map<Id, Id> mapEstListPb = new Map<Id, Id>{
                off.Z_Listino__c => off.Z_Listino_ID__c
        };

        Offerta_Utils.RecuperaGrpRigOff(off, listCustGrp, newListgo, mapProd,
                estListId, mapEstListPb);


        Id RecordTypeProduct = Schema.SObjectType.product2.getRecordTypeInfosByName().get('Squadra').getRecordTypeId();


        Offerta_Utils.checkNotValidOffFTC(off.Z_Tipo__c);
        Offerta_Utils.checkListinoGGAttivo();
        Offerta_Utils.getCodaRichiedenteId('miacoda');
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
        squadra.Z_QMC__c = true;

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

        insert articolo;

        Prodotto__c prodCS = new Prodotto__c(Z_ProductCodeSquadraQMC__c = squadra.productCode);
        insert prodCS;
        Offerta_Utils.getSquadraQMC();
        List<sObject> listSObjs = new List<sObject>();
        Offerta_Utils.RecuperaListinoGG(listSObjs);

        //BICSWITCHON
        offCS.Z_CodaRichiedente__c = 'Quadri1';
        offCS.Z_CodaPreventivista__c = '1';
        update offCS;
        Offerta_Utils.impostaInCaricoRichiedente(off,offCS);
        List<String> sistemi = new List<String>();
        sistemi.add('My Home');
        Offerta_Utils.impostaInCaricoPreventivista(off,offCS,sistemi,null);
        Offerta_Utils.getPreventivatori(sistemi,'MR1');
        Z_RigaOfferta__c riga = TestMethod_Data.createRigaOfferta(off,gruppoOff,macrofamiglia);
        insert riga;
        Offerta_Utils.applicaPrezziListino(macrofamiglia,riga,off,null,null);
        Map<String, Schema.PickListEntry> picklist = Offerta_Utils.describeTipoOff();
        Set<String> strings = new Set<String>();
        strings.add(estListId);
        Map<Id, Z_Listino__c> mapListino = Offerta_Utils.RecuperaEstListino(strings);

        Set<id> ids = new Set<Id>();
        ids.add(off.id);
        Map<Id,Z_Offerta__c> mapOfferte = Offerta_Utils.recuperaOfferte(ids);

        Offerta_Utils.getOffertaQuadri(null,false,false);
        Test.stopTest();
        /*
            oc = new Offerta_Clona(new ApexPages.Standardcontroller(off));
            oc.selChoice = Offerta_Clona.Choice.REV_NOPROD.Name();
            oc.showPanelListini();

            //Copro metodo per valorizzazione voce default "Da selezionare"
             oc.checkListinoRef();

             //Copertura selezione estensione listino
             //Recupero estensione listino GG
        List<Z_Listino__c> listExtGG =[select id,Z_Listino__c
                       from Z_Listino__c
                       where name like :(Cost.Listino_GG+'%')
                       limit 1];

        //Specifico listino GG non valido
             ListExt[0].Z_Listino_GG_Correlato__c = '000000000000000';
             update ListExt;
             oc.clona();

             //Specifico listino GG valido
             ListExt[0].Z_Listino_GG_Correlato__c = listExtGG[0].Z_Listino__c;
             update ListExt;
             oc.clona();

             //Selezione listino GG per copertura logica
             oc.selPb = listExtGG[0].Id;
             oc.checkListinoRef();

             //Cancellazione listino GG per copertura logica
             delete listExtGG;
             oc.checkListinoRef();
        */
    }


    static testMethod void OffertaClassiVarie1() {

        //Recupero estensione listino RR
        List<Z_Listino__c> listExt = [
                select id,Z_Listino__c, Z_Listino_GG_Correlato__c
                from Z_Listino__c
                where name like :(Cost.Listino_RR + '%')
                limit 1
        ];

        List<Product2> listArt = [
                select id
                from Product2
                where RecordTypeId = :Cost.RECORD_TYPE_ARTICOLO
                limit 5
        ];

        /*Dario Buitta 2023-08-03 Pulizia
        //Creazione Richiesta Preventivo
        Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
        insert richPrev;*/

        Z_Offerta__c off = new Z_Offerta__c(Z_Stato__c = Cost.OFFERTA_STAGE_DaAssegnare);//, Z_Richiesta_Preventivo__c = richPrev.Id); /*Dario Buitta 2023-08-03 Pulizia
        List<Z_Gruppo_offerta__c> listGrpCEB = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOffCEB = new List<Z_RigaOfferta__c>();
        TestMethod_Data.createOfferta(Cost.RP_SISTEMA_CEB, off, listGrpCEB, listRigaOffCEB, listArt, listExt[0]);

        //Accedo alla pagina senza un'offerta valida
        Offerta_Clona oc = new Offerta_Clona(new ApexPages.Standardcontroller(new Z_Offerta__c()));
        oc.clona();

        //Riaccedo alla pagina ma con l'offerta valida
        oc = new Offerta_Clona(new ApexPages.Standardcontroller(off));
        //Provo a duplicare solo la testata
        oc.selChoice = Offerta_Clona.Choice.DUPLICA_HEADOFF.Name();
        oc.showPanelListini();  //Metodo richiamato automaticamente dalla pagina
        oc.clona(); //Genera eccezione perche' manca custom setting


        //Creo il record del custom setting affinché la clonazione abbia successo
        Offerta__c offCS = TestMethod_Data.createOffertaCustomSetting();
        Test.startTest();
        oc = new Offerta_Clona(new ApexPages.Standardcontroller(off));
        oc.selChoice = Offerta_Clona.Choice.REV_NOPROD.Name();
        oc.showPanelListini();

        //Copro metodo per valorizzazione voce default "Da selezionare"
        oc.checkListinoRef();

        //Copertura selezione estensione listino
        //Recupero estensione listino GG
        List<Z_Listino__c> listExtGG = [
                select id,Z_Listino__c
                from Z_Listino__c
                where name like :(Cost.Listino_GG + '%')
                limit 1
        ];

        //Specifico listino GG non valido
        ListExt[0].Z_Listino_GG_Correlato__c = '000000000000000';
        update ListExt;
        oc.clona();

        //Specifico listino GG valido
        ListExt[0].Z_Listino_GG_Correlato__c = listExtGG[0].Z_Listino__c;
        update ListExt;
        oc.clona();

        //Selezione listino GG per copertura logica
        oc.selPb = listExtGG[0].Id;
        oc.checkListinoRef();

        //Cancellazione listino GG per copertura logica
        delete listExtGG;
        oc.checkListinoRef();
        Test.stopTest();
    }

    static testMethod void Batch_ClonaOfferta() {

        //Recupero estensione listino RR
        List<Z_Listino__c> listExt = [
                select id,Z_Listino__c
                from Z_Listino__c
                where name like :(Cost.Listino_RR + '%')
                limit 1
        ];

        List<Product2> listArt = [
                select id
                from Product2
                where RecordTypeId = :Cost.RECORD_TYPE_ARTICOLO
                limit 5
        ];

        /*
        //Creazione Richiesta Preventivo
        Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
        insert richPrev;*/

        Z_Offerta__c off = new Z_Offerta__c(Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione);//, Z_Richiesta_Preventivo__c = richPrev.Id); /*Dario Buitta 2023-08-03 Pulizia
        List<Z_Gruppo_offerta__c> listGrpCEB = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOffCEB = new List<Z_RigaOfferta__c>();
        TestMethod_Data.createOfferta(Cost.RP_SISTEMA_CEB, off, listGrpCEB, listRigaOffCEB, listArt, listExt[0]);

        Email__c emailCS = TestMethod_Data.createEmailCustomSetting();

        List<EmailTemplate> listEM = new List<EmailTemplate>();
        listEM.add(TestMethod_Data.createEmailTemplate(emailCS.MailRevOffProdKO__c));
        listEM.add(TestMethod_Data.createEmailTemplate(emailCS.MailRevOffProdOK__c));

        //Creazione utente per evitare conflitto con emailtemplate
        User us = TestMethod_Data.createUser();
        us.profileId = UserInfo.getProfileId();
        system.runAs(us) {
            insert listEM;
        }

        Test.startTest();

        //Recupero estensione listino fornitori
        Prodotto__c prodCs = Prodotto__c.getInstance();
        List<Z_Listino__c> listExtForn = [
                select id,Z_Listino__c
                from Z_Listino__c
                where name = :prodCs.Z_ListFornitori__c
                limit 1
        ];

        //Rimozione dal listino di almeno 2 prodotti
        Id prdNoFornId = ListArt[3].Id;
        Set<Id> setProdDel = new Set<Id>{
                listArt[0].Id, ListArt[1].Id, ListArt[2].Id, prdNoFornId
        };
        List<PricebookEntry> listPbe = new List<PricebookEntry>();

        id stdPbRR = listExt[0].Z_Listino__c;
        Id stdPbId = Test.getStandardPricebookId();
        Id stdPbForn = listExtForn[0].Z_listino__c;
        set<Id> setPrdIdForn = new Set<Id>{
                ListArt[2].Id, ListArt[3].Id
        };


        for (PricebookEntry pbe : [
                select id, Product2id, Pricebook2Id
                from PricebookEntry
                where product2Id in :listArt
        ])
            if (setProdDel.contains(pbe.Product2Id) && pbe.Pricebook2Id != stdPbId)//Rimozione riga listino RR e GG
                if (!setPrdIdForn.contains(pbe.Product2Id) || //Per il listino fornitori rimuovo un solo prodotto dal listino
                        (setPrdIdForn.contains(pbe.Product2Id) && pbe.Pricebook2Id == stdPbForn && pbe.Product2Id == prdNoFornId))
                    listPbe.add(pbe);
        delete listPbe;

        //Il terzo prodotto sarà aggiunto al listino fornitori
        ListArt[2].Z_NON_BT_LG__c = true;
        ListArt[3].Z_NON_BT_LG__c = true;
        update new List<Product2>{
                ListArt[2], listArt[3]
        };

        Offerta__c offCS = TestMethod_Data.createOffertaCustomSetting();

        //Eseguo il batch Batch_ClonaOfferta
        Offerta_Clona oc = new Offerta_Clona(new ApexPages.Standardcontroller(off));
        oc.selChoice = Offerta_Clona.Choice.REV_PROD.Name();
        oc.Clona();

        Test.stopTest();
    }

    static testMethod void RichPrev_Handler() {

        //Recupero estensione listino RR
        List<Z_Listino__c> listExt = [
                select id,Z_Listino__c
                from Z_Listino__c
                where name like :(Cost.Listino_RR + '%')
                limit 1
        ];

        List<Product2> listArt = [
                select id
                from Product2
                where RecordTypeId = :Cost.RECORD_TYPE_ARTICOLO
                limit 5
        ];

        /*Dario Buitta 2023-08-03 Pulizia
        //Creazione Richiesta Preventivo
        Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
        insert richPrev;

        Opportunity opp = retrieveOpty();*/
        //Opportunity__c = opp.Id;


        //Creo offerta in stato "In Offerta"
        Z_Offerta__c off = new Z_Offerta__c(Z_Stato__c = Cost.OFFERTA_STAGE_InOfferta); //, Z_Richiesta_Preventivo__c = richPrev.Id);/*Dario Buitta 2023-08-03 Pulizia
        List<Z_Gruppo_offerta__c> listGrp = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOff = new List<Z_RigaOfferta__c>();
        TestMethod_Data.createOfferta(Cost.RP_SISTEMA_QUADRI, off, listGrp, listRigaOff, listArt, listExt[0]);

        /*Dario Buitta 2023-09-01 Pulizia
        Z_Offerta__c offClone = new Z_Offerta__c(Z_Stato__c = Cost.OFFERTA_STAGE_InOfferta,
                Z_Richiesta_Preventivo__c = richPrev.Id, Opportunity__c = opp.Id);
        insert offClone;
        Test.startTest();
        RichPrev_Handler.SendToApproval(richPrev.Id);

        //Nessun preventivo si trova nello stato approvata
        RichPrev_Handler.StatoAccetta(new List<Id>{
                richPrev.Id
        });

        //Aggiornamento stato richiesta preventivo
        richPrev.Z_Stato__c = Cost.RP_STAGE_APPROVATA;
        update richPrev;

        RichPrev_Handler.StatoAccetta(new List<Id>{
                richPrev.Id
        });

        //Simulo il pulsante persa con la RP in stato non valido
        RichPrev_Handler.StatoPersa(new List<Id>{
                richPrev.Id
        });

        //Aggiorno offerta e richiesta preventivo
        off.Z_Variante_Quadri__c = true;
        update off;

        richPrev.Z_Stato__c = Cost.RP_STAGE_APPROVATA;
        update richPrev;

        RichPrev_Handler.StatoPersa(new List<Id>{
                richPrev.Id
        });

        //Simulo il pulsante "Acquisita" con la RP in stato non valido
        RichPrev_Handler.statoOrdineAcq(new List<Id>{
                richPrev.Id
        });

        richPrev.Z_Stato__c = Cost.RP_STAGE_APPROVATA;
        update richPrev;

        List<Z_Offerta__c> listOffTmp = new List<Z_Offerta__c>{
                off, offClone
        };
        offClone.Z_Stato__c = Cost.OFFERTA_STAGE_InOfferta;
        offClone.Z_Tipo__c = Cost.RP_SISTEMA_QUADRI;

        off.Z_Stato__c = Cost.OFFERTA_STAGE_ELABORATA;
        off.Z_RichiestaPrevOrig__c = offClone.Id;
        update listOffTmp;

        RichPrev_Handler.statoOrdineAcq(new List<Id>{
                richPrev.Id
        });
        Test.stopTest();*/
    }

    //14/02/2013:ABorsani: creato metodo di test che copre
    //  - Classe Offerta_ManagePrice
    //
    static testMethod void Offerta_ManagePrice() {
        //Recupero estensione listino RR
        List<Z_Listino__c> listExt = [
                select id,Z_Listino__c
                from Z_Listino__c
                where name like :(Cost.Listino_RR + '%')
                limit 1
        ];

        List<Product2> listArt = [
                select id
                from Product2
                where RecordTypeId = :Cost.RECORD_TYPE_ARTICOLO
                limit 5
        ];

        /*Dario Buitta 2023-09-01 Pulizia
        //Creazione Richiesta Preventivo
        Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
        insert richPrev;*/

        //Creazione Offerta
        //Z_Offerta__c off = new Z_Offerta__c(Z_Richiesta_Preventivo__c = richPrev.Id, Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione); /*Dario Buitta 2023-09-01 Pulizia
        Z_Offerta__c off = new Z_Offerta__c(Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione);
        List<Z_Gruppo_offerta__c> listGrp = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOff = new List<Z_RigaOfferta__c>();
        TestMethod_Data.createOfferta(off, listGrp, listRigaOff, listArt, listExt[0]);

        //Inserimento record per Z_VisibilitaCampiPrevSistema__c
        TestMethod_Data.createVisibCampiPrevSist();
        //********** Inizio copertura classe Offerta_ManagePrice  ****************
        Test.startTest();
        Offerta_ManagePrice omp = new Offerta_ManagePrice();
        omp.esci();
        //Accedo alla pagina con una valida offerta
        ApexPages.currentPage().getParameters().put('idOfferta', off.Id);
        omp = new Offerta_ManagePrice();

        //Seleziono la modalità per gruppo
        omp.selectedVal = Offerta_ManagePrice.Choice.Gruppo.Name();
        omp.EnableSection();
        //Opero su un gruppo per coprire il caso in cui il custom setting "userPermission"
        // non esiste per l'utente attuale
        omp.selGrpId = omp.gruppi[0].grpOff.Id;
        omp.aggiornaPrezziDaGruppo();
        omp.offerta.selProp = Offerta_ManagePrice.Propagazione.Sconto.Name();
        omp.aggiornaPrezziDaTestata();
        //Salvo i valori delle righe affinché sia eseguita la seconda parte del metodo
        // in quanto l'offerta MyHome non prevede la visibilità dello sconto
        omp.salva();
        Test.stopTest();
        /*
        //Imposto i permessi sul custom setting
        UserPermission__c upCS = TestMethod_Data.createUserPermissionCustomSetting();

        omp = new Offerta_ManagePrice();

        //Opero su un gruppo/offerta e salvando per sconto
        omp.selGrpId = omp.gruppi[0].grpOff.Id;
        omp.gruppi[0].selProp = Offerta_ManagePrice.Propagazione.Sconto.Name();
        omp.aggiornaPrezziDaGruppo();


        omp.offerta.selProp = Offerta_ManagePrice.Propagazione.Sconto.Name();
        omp.aggiornaPrezziDaTestata();

        //Opero sul gruppo/offerta ma salvando per margine
        omp.selGrpId = omp.gruppi[0].grpOff.Id;
        omp.gruppi[0].selProp = Offerta_ManagePrice.Propagazione.Margine.Name();
        omp.aggiornaPrezziDaGruppo();

        omp.offerta.selProp = Offerta_ManagePrice.Propagazione.Margine.Name();
        omp.aggiornaPrezziDaTestata();

        //Rimuovo il permesso di modificare il margine e ripeto le operazioni su gruppo e testata
        upCS.ModificaMargineGrp__c     = false;
        upCS.ModificaMarginePrevSist__c = false;
        update upCS;

        omp = new Offerta_ManagePrice();

        omp.selGrpId = omp.gruppi[0].grpOff.Id;
        omp.aggiornaPrezziDaGruppo();
        omp.aggiornaPrezziDaTestata();

        //Rimuovo il permesso di modificare lo sconto e ripeto le operazioni su gruppo e testata
        upCS.ModificaMargineGrp__c     = true;
        upCS.ModificaMarginePrevSist__c = true;
        upCS.ModificaScontoGrp__c     = false;
        upCS.ModificaScontoPrevSist__c   = false;
        update upCS;

        omp = new Offerta_ManagePrice();

        omp.selGrpId = omp.gruppi[0].grpOff.Id;
        omp.aggiornaPrezziDaGruppo();
        omp.aggiornaPrezziDaTestata();

        //Rimuovo il permesso di modificare il margine e ripeto le operazioni su gruppo e testata
        upCS.ModificaMargineGrp__c     = false;
        upCS.ModificaMarginePrevSist__c = false;
        update upCS;



        omp = new Offerta_ManagePrice();

        omp.selGrpId = omp.gruppi[0].grpOff.Id;
        omp.aggiornaPrezziDaGruppo();
        omp.aggiornaPrezziDaTestata();

        //Aggiornamento manodopera sul gruppo
        omp.selGrpId = omp.gruppi[0].grpOff.Id;
        omp.applicaManodopera();
        Test.stopTest();
        */


        //********** Fine copertura classe Offerta_ManagePrice   ****************
    }

    static testMethod void Offerta_ManagePrice1() {
        //Recupero estensione listino RR
        List<Z_Listino__c> listExt = [
                select id,Z_Listino__c
                from Z_Listino__c
                where name like :(Cost.Listino_RR + '%')
                limit 1
        ];

        List<Product2> listArt = [
                select id
                from Product2
                where RecordTypeId = :Cost.RECORD_TYPE_ARTICOLO
                limit 5
        ];

        /*Dario Buitta 2023-09-01 Pulizia
        //Creazione Richiesta Preventivo
        Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
        insert richPrev;*/

        //Creazione Offerta
        //Z_Offerta__c off = new Z_Offerta__c(Z_Richiesta_Preventivo__c = richPrev.Id, Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione); /*Dario Buitta 2023-09-01 Pulizia
        Z_Offerta__c off = new Z_Offerta__c(Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione);
        List<Z_Gruppo_offerta__c> listGrp = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOff = new List<Z_RigaOfferta__c>();
        TestMethod_Data.createOfferta(off, listGrp, listRigaOff, listArt, listExt[0]);

        //Inserimento record per Z_VisibilitaCampiPrevSistema__c
        TestMethod_Data.createVisibCampiPrevSist();
        //********** Inizio copertura classe Offerta_ManagePrice  ****************
        Test.startTest();

        //Accedo alla pagina con una valida offerta
        Offerta_ManagePrice omp = new Offerta_ManagePrice();

        //Accedo alla pagina con una valida offerta
        ApexPages.currentPage().getParameters().put('idOfferta', off.Id);

        /*
        omp = new Offerta_ManagePrice();

        //Seleziono la modalità per gruppo
        omp.selectedVal = Offerta_ManagePrice.Choice.Gruppo.Name();
        omp.EnableSection();
        //Opero su un gruppo per coprire il caso in cui il custom setting "userPermission"
        // non esiste per l'utente attuale
        omp.selGrpId = omp.gruppi[0].grpOff.Id;
        omp.aggiornaPrezziDaGruppo();
        omp.offerta.selProp = Offerta_ManagePrice.Propagazione.Sconto.Name();
        omp.aggiornaPrezziDaTestata();
        //Salvo i valori delle righe affinché sia eseguita la seconda parte del metodo
        // in quanto l'offerta MyHome non prevede la visibilità dello sconto
        omp.salva();*/


        //Imposto i permessi sul custom setting
        UserPermission__c upCS = TestMethod_Data.createUserPermissionCustomSetting();

        omp = new Offerta_ManagePrice();

        //Opero su un gruppo/offerta e salvando per sconto
        omp.selGrpId = omp.gruppi[0].grpOff.Id;
        omp.gruppi[0].selProp = Offerta_ManagePrice.Propagazione.Sconto.Name();
        omp.aggiornaPrezziDaGruppo();


        omp.offerta.selProp = Offerta_ManagePrice.Propagazione.Sconto.Name();
        omp.aggiornaPrezziDaTestata();

        //Opero sul gruppo/offerta ma salvando per margine
        omp.selGrpId = omp.gruppi[0].grpOff.Id;
        omp.gruppi[0].selProp = Offerta_ManagePrice.Propagazione.Margine.Name();
        //omp.aggiornaPrezziDaGruppo();

        omp.offerta.selProp = Offerta_ManagePrice.Propagazione.Margine.Name();
        //omp.aggiornaPrezziDaTestata();

        //Rimuovo il permesso di modificare il margine e ripeto le operazioni su gruppo e testata
        upCS.ModificaMargineGrp__c = false;
        upCS.ModificaMarginePrevSist__c = false;
        update upCS;

        omp = new Offerta_ManagePrice();

        omp.selGrpId = omp.gruppi[0].grpOff.Id;
        //omp.aggiornaPrezziDaGruppo();
        omp.aggiornaPrezziDaTestata();

        //Rimuovo il permesso di modificare lo sconto e ripeto le operazioni su gruppo e testata
        upCS.ModificaMargineGrp__c = true;
        upCS.ModificaMarginePrevSist__c = true;
        upCS.ModificaScontoGrp__c = false;
        upCS.ModificaScontoPrevSist__c = false;
        update upCS;

        upCS.ModificaMargineGrp__c = false;
        upCS.ModificaScontoGrp__c = true;
        update upCS;
        Test.stopTest();
        /*
        omp = new Offerta_ManagePrice();

        omp.selGrpId = omp.gruppi[0].grpOff.Id;
        omp.aggiornaPrezziDaGruppo();
        omp.aggiornaPrezziDaTestata();

        //Rimuovo il permesso di modificare il margine e ripeto le operazioni su gruppo e testata
        upCS.ModificaMargineGrp__c     = false;
        upCS.ModificaMarginePrevSist__c = false;
        update upCS;



        omp = new Offerta_ManagePrice();

        omp.selGrpId = omp.gruppi[0].grpOff.Id;
        omp.aggiornaPrezziDaGruppo();
        omp.aggiornaPrezziDaTestata();

        //Aggiornamento manodopera sul gruppo
        omp.selGrpId = omp.gruppi[0].grpOff.Id;
        omp.applicaManodopera();
        Test.stopTest();

        */


        //********** Fine copertura classe Offerta_ManagePrice   ****************
        Util_OffertaManageCalcoli.fake();
    }


    static testMethod void Offerta_ManagePrice2() {
        //Recupero estensione listino RR
        List<Z_Listino__c> listExt = [
                select id,Z_Listino__c
                from Z_Listino__c
                where name like :(Cost.Listino_RR + '%')
                limit 1
        ];

        List<Product2> listArt = [
                select id
                from Product2
                where RecordTypeId = :Cost.RECORD_TYPE_ARTICOLO
                limit 5
        ];

        /*Dario Buitta 2023-09-01 Pulizia
        //Creazione Richiesta Preventivo
        Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
        insert richPrev;*/

        //Creazione Offerta
        //Z_Offerta__c off = new Z_Offerta__c(Z_Richiesta_Preventivo__c = richPrev.Id, Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione); /*Dario Buitta 2023-09-01 Pulizia
        Z_Offerta__c off = new Z_Offerta__c(Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione);
        List<Z_Gruppo_offerta__c> listGrp = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOff = new List<Z_RigaOfferta__c>();
        TestMethod_Data.createOfferta(off, listGrp, listRigaOff, listArt, listExt[0]);

        //Inserimento record per Z_VisibilitaCampiPrevSistema__c
        TestMethod_Data.createVisibCampiPrevSist();
        //********** Inizio copertura classe Offerta_ManagePrice  ****************


        //Accedo alla pagina con una valida offerta
        Offerta_ManagePrice omp = new Offerta_ManagePrice();

        //Accedo alla pagina con una valida offerta
        ApexPages.currentPage().getParameters().put('idOfferta', off.Id);
        Test.startTest();
        //Imposto i permessi sul custom setting
        UserPermission__c upCS = TestMethod_Data.createUserPermissionCustomSetting();

        omp = new Offerta_ManagePrice();

        omp.selGrpId = omp.gruppi[0].grpOff.Id;
        //omp.aggiornaPrezziDaGruppo();
        //omp.aggiornaPrezziDaTestata();

        //Rimuovo il permesso di modificare il margine e ripeto le operazioni su gruppo e testata
        upCS.ModificaMargineGrp__c = false;
        upCS.ModificaMarginePrevSist__c = false;
        update upCS;


        omp = new Offerta_ManagePrice();

        omp.selGrpId = omp.gruppi[0].grpOff.Id;
        //omp.aggiornaPrezziDaGruppo();
        omp.aggiornaPrezziDaTestata();

        //Aggiornamento manodopera sul gruppo
        omp.selGrpId = omp.gruppi[0].grpOff.Id;
        omp.applicaManodopera();
        Test.stopTest();


        //********** Fine copertura classe Offerta_ManagePrice   ****************
    }

    //20/05/2016:ABorsani: creato metodo di test che copre
    //  - Classe Offerta_ManagePrice, copre metodo salva in mancanza dello sconto
    //
    static testMethod void Offerta_ManagePrice_3() {

        //Recupero estensione listino RR
        List<Z_Listino__c> listExt = [
                select id,Z_Listino__c
                from Z_Listino__c
                where name like :(Cost.Listino_RR + '%')
                limit 1
        ];

        List<Product2> listArt = [
                select id
                from Product2
                where RecordTypeId = :Cost.RECORD_TYPE_ARTICOLO
                limit 5
        ];

        /*Dario Buitta 2023-08-03 Pulizia
        //Creazione Richiesta Preventivo
        Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
        insert richPrev;*/

        //Creo prodotto commissioning
        //TestMethod_Data.createProdCommissioning(Cost.RP_SISTEMA_MYHOME, listArt[0], listArt[1]); //Dario Buitta 2023-09-01 Pulizia

        //Creazione Offerta
        ///*Dario Buitta 2023-09-01 Pulizia
        //Z_Offerta__c off = new Z_Offerta__c(Z_Richiesta_Preventivo__c = richPrev.Id, Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione, Z_Commissioning__c = true);
        Z_Offerta__c off = new Z_Offerta__c(Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione, Z_Commissioning__c = true);
        List<Z_Gruppo_offerta__c> listGrp = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOff = new List<Z_RigaOfferta__c>();
        TestMethod_Data.createOfferta(off, listGrp, listRigaOff, listArt, listExt[0]);

        //Inserimento record per Z_VisibilitaCampiPrevSistema__c
        Z_VisibilitaCampiPrevSistema__c vcps = new Z_VisibilitaCampiPrevSistema__c();
        vcps.Z_Sistema__c = off.Z_Tipo__c;
        Sobject sObj = vcps;
        //Valorizzo tutti i campi a true
        DescribeSObjectResult dsor = Z_VisibilitaCampiPrevSistema__c.sObjectType.getDescribe();
        DescribeFieldResult dfr;
        for (Schema.SObjectField sof : dsor.fields.getMap().values()) {
            dfr = sof.getDescribe();
            if (dfr.type == DisplayType.boolean && dfr.isCustom())
                sObj.put(dfr.getName(), true);
        }
        //Rimozione visibilità sconto
        vcps.Z_Sconto__c = false;
        insert vcps;
        system.debug('$$$ vcps ' + vcps);
        Test.startTest();

        //********** Inizio copertura classe Offerta_ManagePrice  ****************

        ApexPages.currentPage().getParameters().put('idOfferta', off.Id);
        Offerta_ManagePrice omp = new Offerta_ManagePrice();
        omp.isActiveLevelProd = true;
        //Effettuo salvataggio per copertura campi vuoti in mancanza di sconto
        omp.salva();

        Test.stopTest();

    }

    //20/05/2016:ABorsani: creato metodo di test che copre
    //  - Classe Offerta_ManagePrice, copre metodi applicaScontoGG e applicaMargGG
    //
    static testMethod void Offerta_ManagePrice_2() {

        //Recupero estensione listino RR
        List<Z_Listino__c> listExt = [
                select id,Z_Listino__c
                from Z_Listino__c
                where name like :(Cost.Listino_RR + '%')
                limit 1
        ];

        List<Product2> listArt = [
                select id
                from Product2
                where RecordTypeId = :Cost.RECORD_TYPE_ARTICOLO
                limit 5
        ];

        /*Dario Buitta 2023-09-01 Pulizia
        //Creazione Richiesta Preventivo
        Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
        insert richPrev;*/

        //Creo prodotto commissioning
        //TestMethod_Data.createProdCommissioning(Cost.RP_SISTEMA_MYHOME, listArt[0], listArt[1]); //Dario Buitta 2023-09-01 Pulizia

        //Creazione Offerta
        //Dario Buitta 2023-09-01 Pulizia
        //Z_Offerta__c off = new Z_Offerta__c(Z_Richiesta_Preventivo__c = richPrev.Id, Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione, Z_Commissioning__c = true);
        Z_Offerta__c off = new Z_Offerta__c(Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione, Z_Commissioning__c = true);
        List<Z_Gruppo_offerta__c> listGrp = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOff = new List<Z_RigaOfferta__c>();
        TestMethod_Data.createOfferta(off, listGrp, listRigaOff, listArt, listExt[0]);

        //Inserimento record per Z_VisibilitaCampiPrevSistema__c
        Z_VisibilitaCampiPrevSistema__c vcps = new Z_VisibilitaCampiPrevSistema__c();
        vcps.Z_Sistema__c = off.Z_Tipo__c;
        Sobject sObj = vcps;
        //Valorizzo tutti i campi a true
        DescribeSObjectResult dsor = Z_VisibilitaCampiPrevSistema__c.sObjectType.getDescribe();
        DescribeFieldResult dfr;
        for (Schema.SObjectField sof : dsor.fields.getMap().values()) {
            dfr = sof.getDescribe();
            if (dfr.type == DisplayType.boolean && dfr.isCustom())
                sObj.put(dfr.getName(), true);
        }
        insert vcps;
        system.debug('$$$ vcps ' + vcps);
        Test.startTest();

        //********** Inizio copertura classe Offerta_ManagePrice  ****************

        ApexPages.currentPage().getParameters().put('idOfferta', off.Id);
        Offerta_ManagePrice omp = new Offerta_ManagePrice();

        //Opero su un gruppo/offerta e applicando sconto GG
        omp.selGrpId = omp.gruppi[0].grpOff.Id;
        omp.applicaScontoGG();

        //Opero su un gruppo/offerta e applicando marginalità GG
        omp.applicaMargGG();

        //Effettuo salvataggio per copertura campi vuoti
        omp.isActiveLevelProd = true;
        omp.salva();

        //Rimozione visibilità sconto
        vcps.Z_Sconto__c = false;
        update vcps;
        omp = new Offerta_ManagePrice();
        omp.isActiveLevelProd = true;
        //Effettuo salvataggio per copertura campi vuoti in mancanza di sconto
        omp.salva();

        Test.stopTest();

    }


    public static Opportunity retrieveOpty() {
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT';
        insert nazione;
        Z_Codice_Oggetto__c co = new Z_Codice_Oggetto__c();
        co.Z_Oggetto__c = 'Cliente';
        co.Z_Ultimo_Utilizzato__c = 23;
        insert co;
        Account acc = new Account();
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c = '62536';
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'b';
        acc.Z_Partita_IVA__c = '00182541335';
        acc.Z_Codice_Fiscale__c = '';
        acc.BillingStreet = 'VIA prova milano 29';
        acc.BillingCity = 'VARESE';
        acc.BillingPostalCode = '20160';
        acc.BillingState = 'MI';
        acc.BillingCountry = 'IT';
        acc.Z_CAP_Sede_Legale__c = '20160';
        acc.Z_Localita_sede_legale__c = 'MILANO';
        acc.Z_Provincia_sede_legale__c = 'MI';
        acc.BillingCountry = 'IT';
        acc.Z_Macrocategoria__c = 'ST';
        insert acc;
        Opportunity opp = TestMethod_Data.createOptyNew('Qualifica', 'Sell in', 'Famiglia');
        opp.Name = 'Test';
        opp.AccountId = acc.Id;
        opp.DaAssegnare__c = true;
        opp.CloseDate = date.today().addDays(1);
        opp.Stato__c = 'Vendita';
        insert opp;
        return opp;
    }


    //10/06/2015:SAnastasi: creato metodo di test che copre
    //  - Classe Offerta_Handler, StatoPersa
    //
    static testMethod void Offerta_StatoPersa() {

        Z_Listino__c pbExtRR = [
                select id
                from Z_Listino__c
                where name like :(Cost.Listino_RR + '%')
                limit 1
        ];

        /*Dario Buitta 2023-09-01 Pulizia
        //Creazione richieste preventivo
        List<Z_RichiestaPreventivo__c> listRichPrev = new List<Z_RichiestaPreventivo__c>();
        Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
        listRichPrev.add(richPrev);
        insert listRichPrev;*/

        Test.startTest();

        //Creazione offerte sullle richieste preventivo
        List<Z_Offerta__c> listOff = new List<Z_Offerta__c>();

        Opportunity opp = retrieveOpty();


        //for (Z_RichiestaPreventivo__c rp : listRichPrev) /*Dario Buitta 2023-09-01 Pulizia
            for (integer i = 0; i < 2; i++) {
                //Creo offerta variante quadri
                Z_Offerta__c off = new Z_Offerta__c(
                    //Z_Richiesta_Preventivo__c = rp.Id, /*Dario Buitta 2023-09-01 Pulizia
                        Z_Stato__c = Cost.OFFERTA_STAGE_ELABORATA,
                        Z_Normativa__c = 'normativa',
                        Z_Listino__c = pbExtRR.Id,
                        Z_Variante_Quadri__c = false,//bicswitchon valore passato da true a false
                        Z_Tipo__c = Cost.RP_SISTEMA_QUADRI,
                        Z_Preventivista__c = Math.mod(i, 2) == 0 ? UserInfo.getUserId() : null,
                        Opportunity__c = opp.Id
                );
                //off.Name = rp.id + off.Z_Tipo__c + i;  /*Dario Buitta 2023-09-01 Pulizia
                off.Name = off.Z_Tipo__c + i;
                listOff.add(off);
            }
        insert listOff;

        Offerta_Handler.StatoPersa(new List<Id>{
                listOff[0].Id
        });

        //Uso un'offerta con preventivista diverso dalla utenza in essere affinchè la query non restituisca valori
        Offerta_Handler.StatoPersa(new List<Id>{
                listOff[1].Id
        });

        Test.stopTest();

    }


    //10/06/2015:SAnastasi: creato metodo di test che copre
    //  - Classe Offerta_Handler, statoOrdAcq
    static testMethod void Offerta_StatoOrdAcq() {

        Z_Listino__c pbExtRR = [
                select id
                from Z_Listino__c
                where name like :(Cost.Listino_RR + '%')
                limit 1
        ];

        /*Dario Buitta 2023-09-01 Pulizia
        //Creazione richieste preventivo
        List<Z_RichiestaPreventivo__c> listRichPrev = new List<Z_RichiestaPreventivo__c>();
        Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
        listRichPrev.add(richPrev);
        insert listRichPrev;*/

        Test.startTest();

        //Creazione offerte sullle richieste preventivo
        List<Z_Offerta__c> listOff = new List<Z_Offerta__c>();

        Opportunity opp = retrieveOpty();
        //Opportunity__c = opp.Id;

        //for (Z_RichiestaPreventivo__c rp : listRichPrev) {    /*Dario Buitta 2023-09-01 Pulizia
            for (integer i = 0; i < 2; i++) {
                //Creo offerta variante quadri
                Z_Offerta__c off = new Z_Offerta__c(//Z_Richiesta_Preventivo__c = rp.Id,    /*Dario Buitta 2023-09-01 Pulizia
                        Z_Stato__c = Cost.OFFERTA_STAGE_ELABORATA,//
                        Z_Normativa__c = 'normativa',
                        Z_Listino__c = pbExtRR.Id,//
                        Z_Variante_Quadri__c = false,//bicswitchon valore passato da true a false
                        Z_Tipo__c = Cost.RP_SISTEMA_QUADRI,//
                        Z_Preventivista__c = Math.mod(i, 2) == 0 ? UserInfo.getUserId() : null,//
                        Opportunity__c = opp.Id//
                );
                //off.Name = rp.id + off.Z_Tipo__c + i;///*Dario Buitta 2023-09-01 Pulizia
                off.Name = off.Z_Tipo__c + i;
                listOff.add(off);
            }
        //} off.Name = rp.id + off.Z_Tipo__c + i;
        User u = [Select id, name, Profile.Name FROM User WHERE (Profile.Name LIKE '%System Administrator%' OR Profile.Name LIKE '%Amministratore del sistema%') AND IsActive = true limit 1];
        System.runAs(u){
            insert listOff;
        }


        List<Id> listIdOff = new List<Id>();
        Offerta_Handler.statoOrdineAcq(new List<Id>{
                listOff[0].Id
        });

        //Uso un'offerta con preventivista diverso dalla utenza in essere affinchè la query non restituisca valori
        Offerta_Handler.statoOrdineAcq(new List<Id>{
                listOff[1].Id
        });

        Test.stopTest();
    }


    //01/06/2016:ABorsani: copertura metodo Offerta_Handler.inTrattativa
    //
    static testMethod void Offerta_InTrattativa() {
        /*Dario Buitta 2023-09-04 Pulizia
        //Creazione richieste preventivo
        List<Z_RichiestaPreventivo__c> listRichPrev = new List<Z_RichiestaPreventivo__c>();
        Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
        listRichPrev.add(richPrev);
        insert listRichPrev;*/

        Test.startTest();

        Id currUserId = UserInfo.getUserId();

        Opportunity opp = retrieveOpty();
        //Opportunity__c = opp.Id;
        //Creazione offerte sullle richieste preventivo
        List<Z_Offerta__c> listOff = new List<Z_Offerta__c>();

        //for (Z_RichiestaPreventivo__c rp : listRichPrev)  /*Dario Buitta 2023-09-01 Pulizia
            for (integer i = 0; i < 3; i++) {
                //Z_Offerta__c off = TestMethod_Data.createOffertaTestata(rp, null);    /*Dario Buitta 2023-09-01 Pulizia
                Z_Offerta__c off = new Z_Offerta__c(Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione);

                off.Z_Preventivista__c  = UserInfo.getUserId();

                off.Z_Normativa__c = 'normativa';
                off.Z_Tipo__c = Math.mod(i, 2) == 0 ? Cost.RP_SISTEMA_QUADRI : Cost.RP_SISTEMA_CABLOFIL;
                //off.Name = rp.id + off.Z_Tipo__c + '' + i;        /*Dario Buitta 2023-09-01 Pulizia
                off.Z_Preventivista__c = currUserId;
                off.Opportunity__c = opp.Id;
                listOff.add(off);
            }
        insert listOff;

        List<Id> listIdOff = new List<Id>();
        for (Z_Offerta__c off : listOff)
            listIdOff.add(off.Id);

        Offerta_Handler.InTrattativa(listIdOff);

        //Copertura eccezione passando lista nulla
        Offerta_Handler.InTrattativa(null);

        Test.stopTest();
    }

    //01/06/2016:ABorsani:revisione per copertura metodo OffertaHandler.CallApprovalProcess
    static testMethod void Offerta_CallApprovalProcess_1() {

        //Recupero estensione listino RR
        List<Z_Listino__c> listExt = [
                select id,Z_Listino__c
                from Z_Listino__c
                where name like :(Cost.Listino_RR + '%')
                limit 1
        ];

        List<Product2> listArt = [
                select id
                from Product2
                where RecordTypeId = :Cost.RECORD_TYPE_ARTICOLO
                limit 5
        ];

        /*Dario Buitta 2023-09-01 Pulizia
        //Creazione Richiesta Preventivo
        Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
        insert richPrev;*/

        Z_Offerta__c off = new Z_Offerta__c(Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione); //, Z_Richiesta_Preventivo__c = richPrev.Id); /*Dario Buitta 2023-09-01 Pulizia
        List<Z_Gruppo_offerta__c> listGrpCEB = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOffCEB = new List<Z_RigaOfferta__c>();
        TestMethod_Data.createOfferta(Cost.RP_SISTEMA_CEB, off, listGrpCEB, listRigaOffCEB, listArt, listExt[0]);

        Test.startTest();

        //Copro eccezione
        Offerta_Handler.CallApprovalProcess(null);

        //Approvazione corretta
        Offerta_Handler.CallApprovalProcess(off.Id);

        //Copro eccezione processo di approvazione in quanto già approvata
        Offerta_Handler.CallApprovalProcess(off.Id);

        Test.stopTest();
    }

    //01/06/2016:ABorsani:revisione per copertura
    //1) metodo OffertaHandler.CallApprovalProcess
    //2) metodo Offerta.CheckProdotti
    static testMethod void Offerta_CallApprovalProcess_2() {

        //Recupero estensione listino RR
        List<Z_Listino__c> listExt = [
                select id,Z_Listino__c
                from Z_Listino__c
                where name like :(Cost.Listino_RR + '%')
                limit 1
        ];

        List<Product2> listArt = [
                select id
                from Product2
                where RecordTypeId = :Cost.RECORD_TYPE_ARTICOLO
                limit 5
        ];

        /*Dario Buitta 2023-09-01 Pulizia
        //Creazione Richiesta Preventivo
        Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
        insert richPrev;*/

        Z_Offerta__c off = new Z_Offerta__c(Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione); //, Z_Richiesta_Preventivo__c = richPrev.Id); /*Dario Buitta 2023-09-01 Pulizia
        List<Z_Gruppo_offerta__c> listGrpCEB = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOffCEB = new List<Z_RigaOfferta__c>();
        TestMethod_Data.createOfferta(Cost.RP_SISTEMA_CEB, off, listGrpCEB, listRigaOffCEB, listArt, listExt[0]);

        Test.startTest();


        //Rimozione prezzo di vendita e quantità per copertura segnalazioni errore
        List<Z_RigaOfferta__c> listRigaOff = [
                select id, Z_PrezzoVendita__c, Z_Quantity__c
                from Z_RigaOfferta__c
                where Z_Offerta__c = :off.Id
        ];
        for (Z_RigaOfferta__c ro : listRigaOff) {

            ro.Z_PrezzoVendita__c = null;
            ro.Z_Quantity__c = null;
        }
        update listRigaOff;

        Offerta_Handler.CallApprovalProcess(off.Id);

        //Rimozione riga offerta
        delete [
                select id
                from Z_RigaOfferta__c
        ];
        Offerta_Handler.CallApprovalProcess(off.Id);

        //Genero utente
        User us = TestMethod_Data.createUser();
        us.ProfileId = UserInfo.getProfileId();
        insert us;

        //Aggiorno il preventivista
        off.Z_Preventivista__c = us.Id;
        update off;

        //Copertura chiusura preventivo CEB
        Offerta_Handler.CallApprovalProcess(off.Id);

        Test.stopTest();
    }


    //10/06/2015:SAnastasi: creato metodo di test che copre
    //  - Classe Offerta, ChiusuraPrevDiSistema
    //
    static testMethod void Offerta_ChiusuraPdS() {

        /*
        //********** Inizio Creazione listino ed estensione RR ***********
      List<Z_Listino__c> listExt = new List<Z_Listino__c>();
        List<Pricebook2> listPb = new List<Pricebook2>();
      TestMethod_Data.createListinoEstensione(Cost.Listino_RR,listExt, listPb);
          //********** Fine Creazione listino ed estensione RR ***********

          //Creazione custom setting Richiesta Preventivo
      TestMethod_Data.createRichPrevCustomSetting();
      //*//*Dario Buitta 2023-09-01 Pulizia
        //Creazione richieste preventivo
        List<Z_RichiestaPreventivo__c> listRichPrev = new List<Z_RichiestaPreventivo__c>();
        Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
        listRichPrev.add(richPrev);
        insert listRichPrev;*/

        Test.startTest();

        //Creazione offerte sullle richieste preventivo
        List<Z_Offerta__c> listOff = new List<Z_Offerta__c>();
        Opportunity opp = retrieveOpty();
        //Opportunity__c = opp.Id;
        // for (Z_RichiestaPreventivo__c rp : listRichPrev) { //*Dario Buitta 2023-09-01 Pulizia
            for (integer i = 0; i < 3; i++) {
                /*Dario Buitta 2023-09-01 Pulizia
                Z_Offerta__c off = new Z_Offerta__c(Z_Richiesta_Preventivo__c = rp.Id, Z_Stato__c = Cost.OFFERTA_STAGE_ORDACQ, Z_Normativa__c = 'normativa', Opportunity__c = opp.Id);
                */

                Z_Offerta__c off = new Z_Offerta__c(Z_Stato__c = Cost.OFFERTA_STAGE_ORDACQ, Z_Normativa__c = 'normativa', Opportunity__c = opp.Id);

                off.Z_Tipo__c = Math.mod(i, 2) == 0 ? Cost.RP_SISTEMA_QUADRI : Cost.RP_SISTEMA_CABLOFIL;
                //off.Name = rp.id + off.Z_Tipo__c + '' + i; //*Dario Buitta 2023-09-01 Pulizia
                off.Name = off.Z_Tipo__c + '' + i;
                off.Z_Preventivista__c = UserInfo.getUserId();

                Z_Offerta__c off2  = new Z_Offerta__c(Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione);
                off2.Z_Preventivista__c  = UserInfo.getUserId();

                //TestMethod_Data.createOffertaTestata(rp, null);   //*Dario Buitta 2023-09-01 Pulizia
                listOff.add(off);
            }
        //} //*Dario Buitta 2023-09-01 Pulizia

        insert listOff;

        Z_Offerta__c o = listOff.get(0);
        o.Z_Stato__c = Cost.OFFERTA_STAGE_PERSA;
        update o;

        /*Dario Buitta 2023-09-01 Pulizia
        //Opportunity__c = opp.Id;
        Z_RichiestaPreventivo__c rp2 = TestMethod_Data.createRichiestaPrev();
        //listRichPrev.add(richPrev);
        insert rp2;*/

        listOff.clear();
        for (integer i = 0; i < 3; i++) {
            /*Dario Buitta 2023-09-01 Pulizia
            Z_Offerta__c off2 = new Z_Offerta__c(Z_Richiesta_Preventivo__c = rp2.Id, Z_Stato__c = Cost.OFFERTA_STAGE_ANNULATA, Z_Normativa__c = 'normativa', Opportunity__c = opp.Id);
            */
            Z_Offerta__c off2 = new Z_Offerta__c(Z_Stato__c = Cost.OFFERTA_STAGE_ANNULATA, Z_Normativa__c = 'normativa', Opportunity__c = opp.Id);
            off2.Z_Tipo__c = Math.mod(i, 2) == 0 ? Cost.RP_SISTEMA_QUADRI : Cost.RP_SISTEMA_CABLOFIL;
            //off2.Name = rp2.id + off2.Z_Tipo__c + '' + i;  /*Dario Buitta 2023-09-01 Pulizia
            off2.Name = off2.Z_Tipo__c + '' + i;

            off2.Z_Preventivista__c = UserInfo.getUserId();

            //TestMethod_Data.createOffertaTestata(rp2, null);  /*Dario Buitta 2023-09-01 Pulizia
            Z_Offerta__c off3        = new Z_Offerta__c(Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione);
            off3.Z_Preventivista__c  = UserInfo.getUserId();

            listOff.add(off3);
        }

        insert listOff;
        Z_Offerta__c o2 = listOff.get(0);
        o2.Z_Stato__c = Cost.OFFERTA_STAGE_PERSA;
        update o2;

        Test.stopTest();
    }

    static testMethod void Offerta_ImportOfferta() {


        //Recupero articoli
        List<Product2> listPrd = [
                select id
                from Product2
                where recordtypeId = :Cost.RECORD_TYPE_ARTICOLO
        ];
        //limit 151];

        List<Product2> listArt = new List<Product2>{
                listPrd[0], listPrd[10], listPrd[20], listPrd[30]
        };

        //Recupero estensione listino
        List<Z_Listino__c> listExt = [
                select id
                from Z_Listino__c
        ];
        //Recupero il listino
        List<Pricebook2> listPb = [
                select id
                from Pricebook2
        ];

        Z_Offerta__c off = new Z_Offerta__c(Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione);
        List<Z_Gruppo_offerta__c> listGrp = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOff = new List<Z_RigaOfferta__c>();
        TestMethod_Data.createOfferta(off, listGrp, listRigaOff, listArt, listExt[0]);

        Z_Offerta__c offClone = new Z_Offerta__c();
        List<Z_Gruppo_offerta__c> listGrpClone = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOffClone = new List<Z_RigaOfferta__c>();
        Test.startTest();
        TestMethod_Data.createOfferta(offClone, listGrpClone, listRigaOffClone, listArt, listExt[0]);

        PageReference pageRef = new PageReference('/apex/Offerta_ImportOfferta');

        Test.setCurrentPage(pageRef);

        //Accedo alla pagina senza un'offerta valida
        Offerta_ImportOfferta oio = new Offerta_ImportOfferta(
                new ApexPages.StandardController(new Z_Offerta__c()));
        oio.Import();
        /*
        //Accedo alla pagina con un'offerta valida
        oio = new Offerta_ImportOfferta(new ApexPages.StandardController(off));
        //Copio la prima offerta
        oio.listOff[0].selected = true;
        oio.Import(); //Non è stato specificato il listino da cui recuperare i prezzi
        */
        Test.stopTest();
    }

    static testMethod void Offerta_ImportOffertaBatch() {


        //Recupero articoli
        List<Product2> listPrd = [
                select id
                from Product2
                where recordtypeId = :Cost.RECORD_TYPE_ARTICOLO
        ];

        List<Product2> listArt = new List<Product2>{
                listPrd[0], listPrd[10], listPrd[20], listPrd[30]
        };

        //Recupero estensione listino
        List<Z_Listino__c> listExt = [
                select id
                from Z_Listino__c
        ];
        //Recupero il listino
        List<Pricebook2> listPb = [
                select id
                from Pricebook2
        ];

        Z_Offerta__c off = new Z_Offerta__c(Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione);
        List<Z_Gruppo_offerta__c> listGrp = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOff = new List<Z_RigaOfferta__c>();
        TestMethod_Data.createOfferta(off, listGrp, listRigaOff, listArt, listExt[0]);

        Z_Offerta__c offClone = new Z_Offerta__c(Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione);
        List<Z_Gruppo_offerta__c> listGrpClone = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOffClone = new List<Z_RigaOfferta__c>();
        TestMethod_Data.createOfferta(offClone, listGrpClone, listRigaOffClone, listArt, listExt[0]);

        //Impostazione limite esecuzione batch su custom setting
        Offerta__c offCS = TestMethod_Data.createOffertaCustomSetting();
        offCS.Z_MinNumRigheBatch__c = 1;
        update offCS;
        //

        //Generazione email template
        Email__c emailCS = TestMethod_Data.createEmailCustomSetting();

        emailCS.MailBatchImportOffFail__c = 'ImportOffFail';
        emailCS.MailBatchImportOffSucc__c = 'ImportOffSucc';
        update emailCS;

        List<EmailTemplate> listEM = new List<EmailTemplate>();
        listEM.add(TestMethod_Data.createEmailTemplate(emailCS.MailBatchImportOffFail__c));
        listEM.add(TestMethod_Data.createEmailTemplate(emailCS.MailBatchImportOffSucc__c));
        system.runAs(new User(Id = userInfo.getUserId())) {
            //insert listEM;
        }
        //
        Test.startTest();
        //Accedo alla pagina senza un'offerta valida
        Offerta_ImportOfferta oio = new Offerta_ImportOfferta(new ApexPages.StandardController(off));
        //Copio la prima offerta
        oio.listOff[0].selected = true;
        oio.Import(); //Non è stato specificato il listino da cui recuperare i prezzi

        //Copertura messaggio "elaborazione in corso"

        Test.stopTest();

    }

    static testMethod void Offerta_ImportOffertaBatchEccezione() {

        Test.startTest();

        //Recupero articoli
        List<Product2> listPrd = [
                select id
                from Product2
                where recordtypeId = :Cost.RECORD_TYPE_ARTICOLO
        ];

        List<Product2> listArt = new List<Product2>{
                listPrd[0], listPrd[10], listPrd[20], listPrd[30]
        };

        //Recupero estensione listino
        List<Z_Listino__c> listExt = [
                select id
                from Z_Listino__c
        ];
        //Recupero il listino
        List<Pricebook2> listPb = [
                select id
                from Pricebook2
        ];

        Z_Offerta__c off = new Z_Offerta__c(Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione);
        List<Z_Gruppo_offerta__c> listGrp = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOff = new List<Z_RigaOfferta__c>();
        TestMethod_Data.createOfferta(off, listGrp, listRigaOff, listArt, listExt[0]);

        Z_Offerta__c offClone = new Z_Offerta__c();
        List<Z_Gruppo_offerta__c> listGrpClone = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOffClone = new List<Z_RigaOfferta__c>();
        TestMethod_Data.createOfferta(offClone, listGrpClone, listRigaOffClone, listArt, listExt[0]);

        //Impostazione limite esecuzione batch su custom setting
        Offerta__c offCS = TestMethod_Data.createOffertaCustomSetting();
        offCS.Z_MinNumRigheBatch__c = 1;
        update offCS;
        //

        //Generazione email template
        Email__c emailCS = TestMethod_Data.createEmailCustomSetting();

        emailCS.MailBatchImportOffFail__c = 'ImportOffFail';
        emailCS.MailBatchImportOffSucc__c = 'ImportOffSucc';
        update emailCS;

        List<EmailTemplate> listEM = new List<EmailTemplate>();
        listEM.add(TestMethod_Data.createEmailTemplate(emailCS.MailBatchImportOffFail__c));
        listEM.add(TestMethod_Data.createEmailTemplate(emailCS.MailBatchImportOffSucc__c));
        system.runAs(new User(Id = userInfo.getUserId())) {
            insert listEM;
        }
        //

        //Accedo alla pagina senza un'offerta valida
        Offerta_ImportOfferta oio = new Offerta_ImportOfferta(
                new ApexPages.StandardController(new Z_Offerta__c()));
        oio.Import();

        //Accedo alla pagina con un'offerta valida
        oio = new Offerta_ImportOfferta(new ApexPages.StandardController(off));
        //Copio la prima offerta
        oio.listOff[0].selected = true;
        oio.Import(); //Non è stato specificato il listino da cui recuperare i prezzi

        //Generazione eccezione batch
        Batch_ImportOfferta.isTestExc = true;
        //

        try {
            Test.stopTest();
            system.assert(false, 'Attesa eccezione batch per copertura metodo di test invece del suo completamento');
        } catch (Exception e) {

            system.assert(e.getMessage().contains(Batch_ImportOfferta.testExcMsg),
                    'Attesa eccezione per copertura metodo di test invece di [' + e.getMessage() + ']');

        }
    }

    static testMethod void Offerta_ImportOffertaBlocco() {

        Test.startTest();

        //Recupero articoli
        List<Product2> listPrd = [
                select id
                from Product2
                where recordtypeId = :Cost.RECORD_TYPE_ARTICOLO
        ];

        List<Product2> listArt = new List<Product2>{
                listPrd[0], listPrd[10], listPrd[20], listPrd[30]
        };

        //Recupero estensione listino
        List<Z_Listino__c> listExt = [
                select id
                from Z_Listino__c
        ];
        //Recupero il listino
        List<Pricebook2> listPb = [
                select id
                from Pricebook2
        ];

        Z_Offerta__c off = new Z_Offerta__c(Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione);
        List<Z_Gruppo_offerta__c> listGrp = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOff = new List<Z_RigaOfferta__c>();
        TestMethod_Data.createOfferta(off, listGrp, listRigaOff, listArt, listExt[0]);

        Z_Offerta__c offClone = new Z_Offerta__c();
        List<Z_Gruppo_offerta__c> listGrpClone = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOffClone = new List<Z_RigaOfferta__c>();
        TestMethod_Data.createOfferta(offClone, listGrpClone, listRigaOffClone, listArt, listExt[0]);

        //Impostazione limite esecuzione batch su custom setting
        Offerta__c offCS = TestMethod_Data.createOffertaCustomSetting();
        offCS.Z_MinNumRigheBatch__c = 1;
        update offCS;
        //

        Offerta_ImportOfferta oio;

        //Cambio stato offerta diverso da "In lavorazione"
        update new Z_Offerta__c(Id = off.Id,
                Z_Stato__c = Cost.OFFERTA_STAGE_DaAssegnare);

        oio = new Offerta_ImportOfferta(new ApexPages.StandardController(off));

        boolean found = false;
        for (ApexPages.Message msg : ApexPages.getMessages())
            if (msg.getDetail().startsWith(Offerta_ImportOfferta.invalidStateMsg))
                found = true;
        system.assert(found, 'Atteso errore per stato offerta non valido');
        system.assert(!oio.isBatchRunning, 'Non atteso avvio esecuzione batch');

        Test.stopTest();
    }


    //12/02/2018:ABorsani:rivisitazione metodo di test per copertura
    // classe Offerta_ManagePriceFast
    // classe Util_offertaManageCalcoli
    static testMethod void OffMngPriceFast_Basic() {



        preparaOffertaPaginaManagePrice(Cost.RP_SISTEMA_MYHOME);

        List<Z_Offerta__c> listOff = [
                select id
                from Z_Offerta__c
        ];

        //Accedo alla pagina senza un'offerta valida
        Offerta_ManagePriceFast ompf = new Offerta_ManagePriceFast(new ApexPages.StandardController(new Z_Offerta__c()));
        ompf.esci();

        //Accedo alla pagina con un'offerta valida ma senza identificare il fieldset, per generare eccezione
        ompf = new Offerta_ManagePriceFast(new ApexPages.StandardController(listOff[0]));
        Test.startTest();
        //Creazione custom setting per identificare field set
        TestMethod_Data.createOffertaCustomSetting();

        //Accedo alla pagina con un'offerta valida, trovando i fieldset
        ompf = new Offerta_ManagePriceFast(new ApexPages.StandardController(listOff[0]));

        //Simulazione navigazione
        ompf.Previous();
        ompf.Next();
        ompf.Last();
        ompf.First();
        ompf.gethasPrevious();
        ompf.gethasNext();
        ompf.getCurrPageIndex();
        ompf.goToPage();

        Test.stopTest();
    }

    //12/02/2018:ABorsani:rivisitazione metodo di test per copertura
    // classe Offerta_ManagePriceFast
    // classe Util_offertaManageCalcoli
    /*
      static testMethod void OffMngPriceFast_Calcoli(){

        Test.startTest();

        preparaOffertaPaginaManagePrice(Cost.RP_SISTEMA_MYHOME);

      Z_Offerta__c off = [select id
                from Z_Offerta__c
                limit 1];

      //Creazione custom setting per identificare field set
        TestMethod_Data.createOffertaCustomSetting();

        //Aggiorno il gruppo affinché sia un QMC
        List<Z_Gruppo_Offerta__c> listGrp = [select id
                          from Z_Gruppo_Offerta__c
                          where Z_Offerta__c= :off.Id];
        for(Z_Gruppo_Offerta__c grp: listGrp)
          grp.Z_QuadroMontatoCablato__c = true;

        update listGrp;

        //Accedo alla pagina con un'offerta valida, trovando i fieldset
      Offerta_ManagePriceFast ompf = new Offerta_ManagePriceFast(new ApexPages.StandardController(off));

      //Applicazione manodopera
      Z_FakeObject__c fakeObjManodop     = ompf.fakeObjCostoManQMC;
      fakeObjManodop.Z_Num14Int4Dec__c   = 42;
      ompf.applicaManodopera();

      //Applicazione margine GG
      Z_FakeObject__c fakeObjMargGG    = ompf.fakeObjCostoManQMC;
      fakeObjMargGG.Z_Num3Int2Dec__c    = 55;
      ompf.applicaMargGG();

      //Salvataggio in modalità margine solo per i gruppi della pagina
      Z_FakeObject__c fakeObjMargine    = ompf.fakeObjMargine;
      fakeObjMargine.Z_Num3Int2Dec__c    = 30;
      ompf.salva();

      Test.stopTest();
      }

    */

    //12/02/2018:ABorsani:rivisitazione metodo di test per copertura
    // classe Offerta_ManagePriceFast
    // classe Util_offertaManageCalcoli
    static testMethod void OffMngPriceFast_PropagaMargineSconto() {



        preparaOffertaPaginaManagePrice(Cost.RP_SISTEMA_MYHOME);

        Z_Offerta__c off = [
                select id
                from Z_Offerta__c
                limit 1
        ];

        //Creazione custom setting per identificare field set
        TestMethod_Data.createOffertaCustomSetting();

        //Aggiorno il gruppo affinché sia un QMC
        List<Z_Gruppo_Offerta__c> listGrp = [
                select id
                from Z_Gruppo_Offerta__c
                where Z_Offerta__c = :off.Id
        ];
        for (Z_Gruppo_Offerta__c grp : listGrp)
            grp.Z_QuadroMontatoCablato__c = true;

        update listGrp;
        Test.startTest();
        //Accedo alla pagina con un'offerta valida, trovando i fieldset
        Offerta_ManagePriceFast ompf = new Offerta_ManagePriceFast(new ApexPages.StandardController(off));

        //Salvataggio in modalità margine per tutti i gruppi dell'offerta
        Z_FakeObject__c fakeObjMargine = ompf.fakeObjMargine;
        fakeObjMargine.Z_Num3Int2Dec__c = 30.55555555;
        ompf.propagaValore();

        //Salvataggio in modalità sconto per tutti i gruppi dell'offerta
        ompf.selectedVal = Offerta_ManagePriceFast.fieldSconto;
        ompf.enableColumn();

        //Sconto generale per tutti i gruppi
        Z_FakeObject__c fakeObjSconto = ompf.fakeObjSconto;
        fakeObjSconto.Z_Num3Int2Dec__c = 30.55555555;

        //Sconto valido solo per singolo gruppo
        Offerta_ManagePriceFast.CustGrpOff custGrp = ompf.gruppi[0];
        custGrp.fakeObjSconto.Z_Perc3Int2Dec__c = 20.11111111;

        ompf.propagaValore();
        //

        Test.stopTest();
    }

    //12/02/2018:ABorsani:rivisitazione metodo di test per copertura
    // classe Offerta_ManagePriceFast
    // classe Util_offertaManageCalcoli
    static testMethod void OffMngPriceFast_PropagaPrezzo() {


        preparaOffertaPaginaManagePrice(Cost.RP_SISTEMA_MYHOME);

        Z_Offerta__c off = [
                select id
                from Z_Offerta__c
                limit 1
        ];

        //Creazione custom setting per identificare field set
        TestMethod_Data.createOffertaCustomSetting();

        //Aggiorno il gruppo affinché sia un QMC
        List<Z_Gruppo_Offerta__c> listGrp = [
                select id
                from Z_Gruppo_Offerta__c
                where Z_Offerta__c = :off.Id
        ];
        for (Z_Gruppo_Offerta__c grp : listGrp)
            grp.Z_QuadroMontatoCablato__c = true;

        update listGrp;
        Test.startTest();

        //Accedo alla pagina con un'offerta valida, trovando i fieldset
        Offerta_ManagePriceFast ompf = new Offerta_ManagePriceFast(new ApexPages.StandardController(off));

        //Salvataggio in modalità prezzo per tutti i gruppi dell'offerta, tenendo fisso il margine
        ompf.selectedVal = Offerta_ManagePriceFast.fieldPrezzo;
        ompf.enableColumn();

        Z_FakeObject__c fakeObjTotVend = ompf.fakeObjTotVend;
        fakeObjTotVend.Z_Num3Int2Dec__c = 300.55555555;
        ompf.propagaValore();
        //

        //Salvataggio in modalità prezzo per tutti i gruppi dell'offerta, tenendo fisso lo sconto
        ompf.selectedVal = Offerta_ManagePriceFast.fieldPrezzo;
        ompf.enableColumn();

        //Tengo fisso lo sconto quando cambia il prezzo
        ompf.selectedPropVal = Offerta_ManagePriceFast.PriceProp.Sconto.Name();

        //Valorizzo il prezzo totale sul singolo gruppo
        Offerta_ManagePriceFast.CustGrpOff custGrp = ompf.gruppi[0];
        custGrp.fakeObjTotVend.Z_Num14Int4Dec__c = 200.5555555555;

        fakeObjTotVend = ompf.fakeObjTotVend;
        fakeObjTotVend.Z_Num3Int2Dec__c = 400;
        ompf.propagaValore();
        //

        Test.stopTest();
    }

    //12/02/2018:ABorsani:rivisitazione metodo di test per copertura
    // classe Offerta_ManagePriceFast
    // classe Util_offertaManageCalcoli
    // classe Batch_DefinizionePrezzi
    static testMethod void OffMngPriceFast_CalcoliManodop_Batch() {



        preparaOffertaPaginaManagePrice(Cost.RP_SISTEMA_MYHOME);

        Z_Offerta__c off = [
                select id
                from Z_Offerta__c
                limit 1
        ];

        //Creazione custom setting per identificare field set e scateno batch in presenza di almeno 1 riga
        Offerta__c offCS = TestMethod_Data.createOffertaCustomSetting();
        offCS.Z_MinNumRigheBatch__c = 1;
        update offCS;

        //Aggiorno il gruppo affinché sia un QMC
        List<Z_Gruppo_Offerta__c> listGrp = [
                select id
                from Z_Gruppo_Offerta__c
                where Z_Offerta__c = :off.Id
        ];
        for (Z_Gruppo_Offerta__c grp : listGrp)
            grp.Z_QuadroMontatoCablato__c = true;

        update listGrp;
        Test.startTest();
        //Accedo alla pagina con un'offerta valida, trovando i fieldset
        Offerta_ManagePriceFast ompf = new Offerta_ManagePriceFast(new ApexPages.StandardController(off));

        //Applicazione manodopera
        Z_FakeObject__c fakeObjManodop = ompf.fakeObjCostoManQMC;
        fakeObjManodop.Z_Num14Int4Dec__c = 42;
        ompf.applicaManodopera();

        Test.stopTest();
    }

    //12/02/2018:ABorsani:rivisitazione metodo di test per copertura
    // classe Offerta_ManagePriceFast
    // classe Util_offertaManageCalcoli
    // classe Batch_DefinizionePrezzi
    static testMethod void OffMngPriceFast_CalcoliMargGG_Batch() {



        preparaOffertaPaginaManagePrice(Cost.RP_SISTEMA_MYHOME);

        Z_Offerta__c off = [
                select id
                from Z_Offerta__c
                limit 1
        ];

        //Creazione custom setting per identificare field set e scateno batch in presenza di almeno 1 riga
        Offerta__c offCS = TestMethod_Data.createOffertaCustomSetting();
        offCS.Z_MinNumRigheBatch__c = 1;
        update offCS;

        //Aggiorno il gruppo affinché sia un QMC
        List<Z_Gruppo_Offerta__c> listGrp = [
                select id
                from Z_Gruppo_Offerta__c
                where Z_Offerta__c = :off.Id
        ];
        for (Z_Gruppo_Offerta__c grp : listGrp)
            grp.Z_QuadroMontatoCablato__c = true;

        update listGrp;
        Test.startTest();
        //Accedo alla pagina con un'offerta valida, trovando i fieldset
        Offerta_ManagePriceFast ompf = new Offerta_ManagePriceFast(new ApexPages.StandardController(off));

        //Applicazione margine GG
        Z_FakeObject__c fakeObjMargGG = ompf.fakeObjCostoManQMC;
        fakeObjMargGG.Z_Num3Int2Dec__c = 55;
        ompf.applicaMargGG();

        Test.stopTest();
    }

    //12/02/2018:ABorsani:rvisitazione metodo di test per copertura
    // classe Offerta_ManagePriceFast
    // classe Util_offertaManageCalcoli
    // classe Batch_DefinizionePrezzi
    static testMethod void OffMngPriceFast_CalcoliMargGGSingoli_Batch() {



        preparaOffertaPaginaManagePrice(Cost.RP_SISTEMA_MYHOME);

        Z_Offerta__c off = [
                select id
                from Z_Offerta__c
                limit 1
        ];

        //Creazione custom setting per identificare field set e scateno batch in presenza di almeno 1 riga
        Offerta__c offCS = TestMethod_Data.createOffertaCustomSetting();
        offCS.Z_MinNumRigheBatch__c = 1;
        update offCS;

        //Aggiorno il gruppo affinché sia un QMC
        List<Z_Gruppo_Offerta__c> listGrp = [
                select id
                from Z_Gruppo_Offerta__c
                where Z_Offerta__c = :off.Id
        ];
        for (Z_Gruppo_Offerta__c grp : listGrp)
            grp.Z_QuadroMontatoCablato__c = true;

        update listGrp;
        Test.startTest();
        //Accedo alla pagina con un'offerta valida, trovando i fieldset
        Offerta_ManagePriceFast ompf = new Offerta_ManagePriceFast(new ApexPages.StandardController(off));

        //Salvataggio in modalità margine solo per i gruppi della pagina
        Z_FakeObject__c fakeObjMargine = ompf.fakeObjMargine;
        fakeObjMargine.Z_Num3Int2Dec__c = 30;
        ompf.salva();

        Test.stopTest();
    }

    //Copertura
    // classe Offerta_ManagePriceFast
    // classe Util_offertaManageCalcoli
    // classe Batch_DefinizionePrezzi
    static testMethod void OffMngPriceFast_CalcoliMargGGSingoliQDR_Batch() {



        //Creazione dati per creazione cliente
        /*Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
        */
        //Creazione fornitore
        Account acc = TestMethod_Data.createAccount();
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc;

        Z_Codice_Cliente_Bic_Esic__c ccbe = TestMethod_Data.createCodiceClienteBicEsic(acc);
        ccbe.Z_Sigla__c = Util_CodiceBicEsic.siglaQDR;
        ccbe.Z_Canale__c = Util_CodiceBicEsic.canaleQDR;
        insert ccbe;

        preparaOffertaPaginaManagePrice(Cost.RP_SISTEMA_MYHOME);
        Test.startTest();
        Z_Offerta__c off = [
                select id
                from Z_Offerta__c
                limit 1
        ];

        //Creazione custom setting per identificare field set e scateno batch in presenza di almeno 1 riga
        Offerta__c offCS = TestMethod_Data.createOffertaCustomSetting();
        offCS.Z_MinNumRigheBatch__c = 1;
        update offCS;

        //Aggiorno il gruppo affinché sia un QMC
        List<Z_Gruppo_Offerta__c> listGrp = [
                select id
                from Z_Gruppo_Offerta__c
                where Z_Offerta__c = :off.Id
        ];
        for (Z_Gruppo_Offerta__c grp : listGrp)
            grp.Z_QuadroMontatoCablato__c = true;

        update listGrp;

        //Accedo alla pagina con un'offerta valida, trovando i fieldset
        Offerta_ManagePriceFast ompf = new Offerta_ManagePriceFast(new ApexPages.StandardController(off));

        //Salvataggio in modalità margine solo per i gruppi della pagina
        Z_FakeObject__c fakeObjMargine = ompf.fakeObjMargine;
        fakeObjMargine.Z_Num3Int2Dec__c = 30;
        ompf.salva();

        //Copertura metodo
        Offerta_ManagePriceFast.titleImg(acc);

        //Copertura remote action
        Offerta_ManagePriceFast.ResultForn rf = new Offerta_ManagePriceFast.ResultForn();

        Offerta_ManagePriceFast.ResultForn rfRes = Offerta_ManagePriceFast.retrieveInfoForn(rf);
        system.assert(String.isBlank(rfRes.htmlIdRow));
        system.assert(String.isBlank(rfRes.msgInfo));
        system.assert(String.isBlank(rfRes.idFornSel));

        rf.idFornSel = acc.Id;
        rf.htmlIdSelOpt = '1:2:3';
        rfRes = Offerta_ManagePriceFast.retrieveInfoForn(rf);

        system.assert(String.isNotBlank(rfRes.htmlIdRow));
        system.assert(String.isNotBlank(rfRes.msgInfo));
        system.assert(String.isNotBlank(rfRes.idFornSel));
        //

        Test.stopTest();
    }

    //12/02/2018:ABorsani:rivisitazione metodo di test per copertura
    // classe Offerta_ManagePriceFast
    // classe Util_offertaManageCalcoli
    static testMethod void OffMngPriceFast_PropagaPrezzoBatch() {



        //Creazione fornitore
        Account acc = TestMethod_Data.createAccount();
        acc.Name = 'Fornitore';
        acc.Z_Flag_SedeOmaggio__c = true;//BICSWITCHON
        acc.sede_invio_NC__c = true;//BICSWITCHON
        acc.sede_invio_extrasconto__c = true;//BICSWITCHON
        insert acc;

        Z_Codice_Cliente_Bic_Esic__c ccbe = TestMethod_Data.createCodiceClienteBicEsic(acc);
        ccbe.Z_Sigla__c = Util_CodiceBicEsic.siglaQDR;
        ccbe.Z_Canale__c = Util_CodiceBicEsic.canaleQDR;
        insert ccbe;

        preparaOffertaPaginaManagePrice(Cost.RP_SISTEMA_QUADRI);
        Test.startTest();
        Z_Offerta__c off = [
                select id
                from Z_Offerta__c
                limit 1
        ];

        //Creazione custom setting per identificare field set e scateno batch in presenza di almeno 1 riga
        Offerta__c offCS = TestMethod_Data.createOffertaCustomSetting();

        //Aggiorno il gruppo affinché sia un QMC
        List<Z_Gruppo_Offerta__c> listGrp = [
                select id
                from Z_Gruppo_Offerta__c
                where Z_Offerta__c = :off.Id
        ];
        for (Z_Gruppo_Offerta__c grp : listGrp) {
            grp.Z_QuadroMontatoCablato__c = true;
            grp.Z_QDR__c = true;
            grp.Z_Fornitore__c = acc.Id;
        }

        update listGrp;

        //Accedo alla pagina con un'offerta valida, trovando i fieldset
        Offerta_ManagePriceFast ompf = new Offerta_ManagePriceFast(new ApexPages.StandardController(off));

        //Salvataggio in modalità prezzo per tutti i gruppi dell'offerta, tenendo fisso il margine
        ompf.selectedVal = Offerta_ManagePriceFast.fieldPrezzo;
        ompf.enableColumn();

        Z_FakeObject__c fakeObjTotVend = ompf.fakeObjTotVend;
        fakeObjTotVend.Z_Num3Int2Dec__c = 300.55555555;
        ompf.propagaValore();
        //

        //Salvataggio in modalità prezzo per tutti i gruppi dell'offerta, tenendo fisso lo sconto
        ompf.selectedVal = Offerta_ManagePriceFast.fieldPrezzo;
        ompf.enableColumn();

        //Tengo fisso lo sconto quando cambia il prezzo
        ompf.selectedPropVal = Offerta_ManagePriceFast.PriceProp.Sconto.Name();

        //Valorizzo il prezzo totale sul singolo gruppo
        Offerta_ManagePriceFast.CustGrpOff custGrp = ompf.gruppi[0];
        custGrp.fakeObjTotVend.Z_Num14Int4Dec__c = 200.5555555555;

        //Aggiprnamento per far scattare batch
        offCS.Z_MinNumRigheBatch__c = 1;
        update offCS;

        fakeObjTotVend = ompf.fakeObjTotVend;
        fakeObjTotVend.Z_Num3Int2Dec__c = 400;
        ompf.propagaValore();
        //

        Test.stopTest();
    }

    @testSetup
    static void generateData() {
        Test.startTest();
        //29/11/2016:ABorsani:bypassa controllo embargo nazione
        //Test_RichiestaPrev.prepareNation();

        //Creazione dati per creazione cliente
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;

        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        Z_Codice_Oggetto__c codOggBE = TestMethod_Data.createCodiceOggetto(CodiceClienteBicEsic.codOggName, 0);
        insert codOggBE;

        //Creazione preventivatori
        List<Z_Preventivista__c> listPrev = TestMethod_Data.createPreventivisti();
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
        TestMethod_Data.createGerarchiaProdottiSemplice(listProd1, listProd2, listProd3, listProd4, listProd5);

        //List<Product2> listArt = new List<Product2>{listProd5[0],listProd5[100],listProd5[120],listProd5[150]};

        //Lista che contiene tutti i prodotti
        List<Product2> listAllArt = new List<Product2>();
        listAllArt.addAll(listProd1);
        listAllArt.addAll(listProd2);
        listAllArt.addAll(listProd3);
        listAllArt.addAll(listProd4);
        listAllArt.addAll(listProd5);

        //************* Recupero listino Standard e creazione estensione ***********

        List<Z_Listino__c> listExtStd = new List<Z_Listino__c>();
        List<Pricebook2> listPbStd = new List<Pricebook2>();
        TestMethod_Data.createListinoStandardEstensione(listExtStd, listPbStd);

        //********** Inizio Creazione listino ed estensione RR, GG, Fornitori ***********

        Prodotto__c prodCs = TestMethod_Data.createProdottoCustomSetting(new Product2());

        List<String> listPBNames = new List<String>{
                Cost.Listino_RR, Cost.Listino_GG, prodCs.Z_ListFornitori__c
        };

        List<Z_Listino__c> listExt = new List<Z_Listino__c>();
        List<Pricebook2> listPb = new List<Pricebook2>();

        for (String pbName : listPBNames)
            listPb.add(TestMethod_Data.createPricebook(pbName));
        insert listPb;

        for (Pricebook2 pb : listPb)
            listExt.add(TestMethod_Data.createListinoEstensione(pb));
        insert listExt;

        //********** Fine Creazione listino ed estensione RR, GG, Fornitori **********

        //********************* INIZIO CARICAMENTO PRODOTTI A LISTINO ***************

        //Lista che contiene l'elenco dei listini standard
        List<Pricebook2> listAllPbs = new List<Pricebook2>(listPbStd);
        listAllPbs.addAll(listPb);

        //Lista che contiene l'elenco delle estensioni dei listini
        List<Z_Listino__c> listAllEstPbs = new List<Z_Listino__c>(listExtStd);
        listAllEstPbs.addAll(listExt);

        Map<Id, Map<Id, PricebookEntry>> mapPbes = new Map<Id, Map<Id, PricebookEntry>>();
        Map<Id, Map<Id, Z_Pricebookentry__c>> mapEstPbes = new Map<Id, Map<Id, Z_Pricebookentry__c>>();


        //Aggiungo i prodotti nel listino standard vero e proprio
        //TestMethod_Data.addProdToListini(listAllArt, listAllPbs, listAllEstPbs, mapPbes, mapEstPbes); //BICSWITCHON
        listAllPbs.clear();
        listAllEstPbs.clear();

        //********************* FINE CARICAMENTO PRODOTTI A LISTINO ***************

        //Creazione custom setting Richiesta Preventivo
        TestMethod_Data.createRichPrevCustomSetting();
        Test.stopTest();
    }

    public static void preparaOffertaPaginaManagePrice(String tipoOfferta) {

        //Recupero articoli
        List<Product2> listPrd = [
                select id
                from Product2
                where recordtypeId = :Cost.RECORD_TYPE_ARTICOLO
        ];

        List<Product2> listArt = new List<Product2>{
                listPrd[0], listPrd[8], listPrd[16], listPrd[24]
        };

        //Recupero estensione listino
        List<Z_Listino__c> listExt = [
                select id
                from Z_Listino__c
        ];
        //Recupero il listino
        List<Pricebook2> listPb = [
                select id
                from Pricebook2
        ];

        /*Dario Buitta 2023-08-03 Pulizia
        //Creazione Richiesta Preventivo
        Z_RichiestaPreventivo__c richPrev = TestMethod_Data.createRichiestaPrev();
        insert richPrev;*/

        //Creo prodotto commissioning
        //TestMethod_Data.createProdCommissioning(tipoOfferta, listArt[0], listArt[1]); //Dario Buitta 2023-09-01 Pulizia

        //Creazione Offerta
        //Z_Offerta__c off           = new Z_Offerta__c(Z_Richiesta_Preventivo__c=richPrev.Id, Z_Stato__c=Cost.OFFERTA_STAGE_InLavorazione);
        //List<Z_Gruppo_offerta__c> listGrp   = new List<Z_Gruppo_offerta__c>();
        //List<Z_RigaOfferta__c> listRigaOff  = new List<Z_RigaOfferta__c>();
        //TestMethod_Data.createOfferta(off, listGrp, listRigaOff, listArt, listExt[0]);
/*Dario Buitta 2023-09-01 Pulizia
        Z_Offerta__c offMyHome = new Z_Offerta__c(Z_Richiesta_Preventivo__c = richPrev.Id, Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione, Z_Commissioning__c = true);
        */
        Z_Offerta__c offMyHome = new Z_Offerta__c(Z_Stato__c = Cost.OFFERTA_STAGE_InLavorazione, Z_Commissioning__c = true);

        List<Z_Gruppo_offerta__c> listGrpMyHome = new List<Z_Gruppo_offerta__c>();
        List<Z_RigaOfferta__c> listRigaOffMyHome = new List<Z_RigaOfferta__c>();
        TestMethod_Data.createOfferta(tipoOfferta, offMyHome, listGrpMyHome,
                listRigaOffMyHome, listArt, listExt[0]);

        //Imposto il costo sugli articoli
        for (Z_RigaOfferta__c rigaOff : listRigaOffMyHome) {
            rigaOff.Z_Costo__c = 1;
            rigaOff.Z_CostoUdM__c = 1;
            rigaOff.Z_PrezzoVendita__c = 5;
            rigaOff.Z_PrezzoListinoFisso__c = 5;
            rigaOff.Z_PrezzoUnitarioVariabile__c = 3;
            rigaOff.Z_DimA__c = 0.1;

        }
        update listRigaOffMyHome;

        integer i = 0;
        for (Z_Gruppo_offerta__c go : listGrpMyHome) {
            go.Z_QuadroMontatoCablato__c = (Math.mod(i, 2) == 0);
            i++;
        }

        //Inserimento record per Z_VisibilitaCampiPrevSistema__c
        TestMethod_Data.createVisibCampiPrevSist();

        //Inserimento record userPermission
        TestMethod_Data.createUserPermissionCustomSetting();
    }

}