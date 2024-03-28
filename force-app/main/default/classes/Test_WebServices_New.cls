@isTest
public class Test_WebServices_New {

    //25/03/2013:ABorsani: creato metodo per copertura
    // classe
    //          WS_AnagPortali_BlogProf
    //
/*    
    static testMethod void Test_WS_AnagPortali(){

        //Creazione nuovo utente
        User us = TestMethod_Data.createUser();
        us.profileId = UserInfo.getProfileId();

        system.runAs(us){
        }

        Account acc, accInstall;
        for(Account tmpAcc : [select id, Name
                                from Account
                             ]){

            if(tmpAcc.Name == accInstallname)
                accInstall = tmpAcc;
            else
                acc = tmpAcc;
        }

        //Recupero il codice servizi dell'account
        acc = [select id,Z_MacroCat__c, Z_Codice_Servizi__c from Account where id=:acc.Id];

        //Creazione richiesta con codice servizi inesistente
        WS_AnagPortali_BlogProf.AnagRequest req = new WS_AnagPortali_BlogProf.AnagRequest('12345678',4,'nome',
                                                    'cognome','test@mail.it');
        WS_AnagPortali_BlogProf.AnagraficaByCodServizio(req);

        //Creazione di due contatti con la stessa email
        List<Contact> listCon = new List<Contact>();
        for(integer i=0;i<2;i++)
            listCon.add(new Contact(AccountId=acc.Id, Z_MacroCat__c= acc.Z_MacroCat__c,Z_Nominativo_Principale__c=false,
                                    Email='same@email.it', firstName='firstName'+i,
                                    lastName='lastName'+i,
                                    Z_Codice_Servizi_Contatto__c=acc.Z_Codice_Servizi__c));

        insert listCon;
        WFCAFGUtilities.stop = false;

        //richiamo il ws nel caso ci siano più contatti con la stessa mail
        //(ad es. nominativi senza mail, ovvero no@email.it)
        req.mail = 'same@email.it';
        req.nome = 'firstName';
        req.cognome = 'lastName';
        req.CodServizio = acc.Z_Codice_Servizi__c;
        WS_AnagPortali_BlogProf.AnagraficaByCodServizio(req); //Aggiornamento primo contatto trovato, a seguito di più contatti
                                                                // con la stessa mail

        req.nome = 'nome';
        req.cognome = 'cognome';
        WS_AnagPortali_BlogProf.AnagraficaByCodServizio(req); //Contatto NON trovato


        //req.mail = 'new@email.it';
        //WS_BlogProfessionisti.ImpostaRichiestaNewsletter(req); //Aggiornamento del contatto identificato dalla mail

        //Creazione di un nuovo contatto poiché nè la mail né nome e cognome riescono a identificare un contatto
        req.mail='same@email.it';
        req.nome='test nome';
        req.cognome='test cognome';
        WS_AnagPortali_BlogProf.AnagraficaByCodServizio(req);

        //Aggiornamento contatto identificato tramite mail
        WS_AnagPortali_BlogProf.AnagraficaByCodServizio(req);

        //Ripetezione richiesta con nuova mail per identificare il contatto
        // tramite nome e cognome
        req.mail = 'other@mail.it';
        WS_AnagPortali_BlogProf.AnagraficaByCodServizio(req);

        //Disattivo il cliente
        WFCAFGUtilities.stop = false;
        acc = new Account(Id=acc.Id, Z_Stato_Cliente__c= Cost.anagClienteNonAttivo);
        update acc;
        WFCAFGUtilities.stop = false;

        //Ricerco il nominativo
        WS_AnagPortali_BlogProf.AnagraficaByCodServizio(req);

        //Richiesta con codice portale NON valido
        req.CodPortale = -1;
        WS_AnagPortali_BlogProf.AnagraficaByCodServizio(req);

        Test.startTest();

        //Creo un lead e lo cerco
        Lead lea = TestMethod_Data.creaLead();
        lea.Z_Codice_Servizi__c='codServ';
        insert lea;

        //Trovo il lead
        req.CodPortale = 4;
        req.CodServizio = lea.Z_Codice_Servizi__c;
        WS_AnagPortali_BlogProf.AnagraficaByCodServizio(req);

        Test.stopTest();
    }

    //19/03/2014:ABorsani: creato metodo
    static testMethod void WS_IAM(){

        WS_Iam.AnagRequest req;

        //Invoco il ws senza passare parametri
        WS_Iam.Check_IAM(req);

        //Valorizzo la richiesta con dei dati che non esistono a sistema
        String codPortale = '1';
        String login = 'login';
        String pwd  = 'pwd';

        req = new WS_Iam.AnagRequest(codPortale,login,pwd);
        WS_Iam.Check_IAM(req);

        //Creo il portale web
        Z_Portale__c portaleWeb = TestMethod_Data.createPortale();
        insert portaleWeb;

        //Ripeto l'operazione
        codPortale = portaleWeb.Z_Codice__c;
        req = new WS_Iam.AnagRequest(codPortale,login,pwd);
        WS_Iam.Check_IAM(req);

        //Creo un portal user
        Z_PortalUser__c portalUser = TestMethod_Data.createPortalUser();
        insert portalUser;

        //Ripeto l'operazione ma senza avere contatti legati all'utente del portale
        login = portalUser.Z_Login__c;
        pwd = portalUser.Z_Password__c;
        req = new WS_Iam.AnagRequest(codPortale,login,pwd);
        WS_Iam.Check_IAM(req);

        Account acc, accInstall;
        for(Account tmpAcc : [select id, Name, Z_Macrocat__c
                                from Account
                             ]){

            if(tmpAcc.Name == accInstallname)
                accInstall = tmpAcc;
            else
                acc = tmpAcc;
        }

        Contact con = [select id
                        from Contact
                        order by createddate desc
                        limit 1];

        //Aggiorno il portal user
        portalUser.Z_Contatto__c = con.Id;
        update portalUser;

        //Ripeto l'operazione avendo un contatto: utente non avente la macrocategoria del portale
        // nè abilitato al portale
        req = new WS_Iam.AnagRequest(codPortale,login,pwd);
        WS_Iam.Check_IAM(req);

        Test.startTest();

        //Aggiorno la macrocategoria dell'account affinché il campo omologo
        //sia valorizzato sul portal user
        acc.Z_Macrocategoria_BT__c = portaleWeb.Z_Macrocategoria__c+' - ';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=portaleWeb.Z_Macrocategoria__c;

        //Imposto la classe myHome
        acc.Z_Classe_MyHome__c='A';
        update acc;

        //Abilito l'utente al portale
        portalUser.Z_isEnabled__c = true;
        update portalUser;

        //Ripeto l'operazione avendo abilitato il portale all'utente ma con la password NON valida
        req = new WS_Iam.AnagRequest(codPortale,login,pwd+'1');
        WS_Iam.Check_IAM(req);

        //Trova l'anagrafica
        req = new WS_Iam.AnagRequest(codPortale,login,pwd);
        WS_Iam.Check_IAM(req);

        Test.stopTest();
    }
*/
    //26/03/2014:ABorsani:creato metodo di test
    static testMethod void WS_IAM_Anag(){

        Z_Nazione__c nazione = [select id
                                from Z_Nazione__c
                                limit 1];

        Account acc, accInstall;
        for(Account tmpAcc : [select id, Name, Z_Macrocat__c
                                from Account
                             ]){

            if(tmpAcc.Name == accInstallname)
                accInstall = tmpAcc;
            else
                acc = tmpAcc;
        }

        Contact con = [select id
                        from Contact
                        order by createddate desc
                        limit 1];

        Lead lea =[select id
                    from Lead
                    limit 1];

        Test.startTest();

        List<String> listRecId;

        //Chiamata senza parametri
        WS_IAM_Anag.SearchAnag(listRecId);

        //Chiamata con tutte le tipologie di dato
        listRecId = new List<String>{'a',acc.Id, con.Id, lea.Id, nazione.Id};
        WS_IAM_Anag.SearchAnag(listRecId);

        //Aggiorno il campo "Z_RichiestaCanc__c" contatto per coprire il codice
        con.Z_RichiestaCanc__c = true;
        update con;
        WFCAFGUtilities.stop = false;

        //Invoco il ws per coprire il codice
        WS_IAM_Anag.SearchAnag(listRecId);

        //Disattivo l'account e, di conseguenza, anche il contatto
        acc.Z_Stato_Cliente__c = Cost.cliNonAttivo;
        acc.Z_Stato_Fatt__c = true;
        update acc;
        WFCAFGUtilities.stop = false;

        //Invoco il ws per coprire il codice
        WS_IAM_Anag.SearchAnag(listRecId);

        //rimuovo tutti i record
        try{
            delete acc;
            system.assert(false, 'la cancellazione non può avvenire perché account ha un impianto associato');
        }catch(exception e){
            system.assert(true, e.getMessage());
        }
        delete lea;

        //Invoco il ws per coprire il codice
        WS_IAM_Anag.SearchAnag(listRecId);

        Test.stopTest();
    }

    //22/04/2014:ABorsani:creato metodo di test
    static testMethod void WS_IAM_AnagNom_1(){

        Account acc, accInstall;
        for(Account tmpAcc : [select id, Name, Z_Macrocat__c
                                from Account
                             ]){

            if(tmpAcc.Name == accInstallname)
                accInstall = tmpAcc;
            else
                acc = tmpAcc;
        }

        Contact con = [select id
                        from Contact
                        order by createddate desc
                        limit 1];

        Lead lea =[select id
                    from Lead
                    limit 1];

        //Creo un portal user
        Z_PortalUser__c portalUser = TestMethod_Data.createPortalUser();
        insert portalUser;

        Test.startTest();

        String idNominativo;
        String tipo;
        WS_IAM_AnagNom.AnagRequest ar = new WS_IAM_AnagNom.AnagRequest(idNominativo, tipo);
        WS_IAM_AnagNom.SearchAnag(ar); //Input non valido

        //Tipo non valido
        ar.idNominativo = 'idNominativo';
        ar.tipo = 'a';
        WS_IAM_AnagNom.SearchAnag(ar);

        //Id nominativo non valido
        ar.tipo = '1';
        WS_IAM_AnagNom.SearchAnag(ar);

        //Id nominativo non valido in quanto non è nè un lead nè un contatto
        ar.idNominativo = acc.Id;
        WS_IAM_AnagNom.SearchAnag(ar);

        //Trovato contatto
        ar.idNominativo = con.Id;
        WS_IAM_AnagNom.SearchAnag(ar);

        //Trovato lead
        ar.idNominativo = lea.Id;
        WS_IAM_AnagNom.SearchAnag(ar);

        //Ricerco utente portale con mail non valida
        ar.tipo = '2';
        WS_IAM_AnagNom.SearchAnag(ar);

        //Utente portale non esistente
        ar.idNominativo = 'test@mail.com';
        WS_IAM_AnagNom.SearchAnag(ar);

        //Trovo l'utente portale con la mail corretta ma non è attivo
        portalUser.Z_Login__c       = ar.idNominativo;
        portalUser.Z_Contatto__c    = con.Id;
        portalUser.Z_Lead__c        = lea.Id;
        update portalUser;
        WS_IAM_AnagNom.SearchAnag(ar);

        //Trovo l'utente portale attivo ma che risulta associato sia ad
        //un contatto che ad un lead (caso che NON deve verificarsi al momento della stesura
        //del metodo di test)
        portalUser.Z_isEnabled__c = true;
        update portalUser;
        WS_IAM_AnagNom.SearchAnag(ar);

        Test.stopTest();
    }

    //22/04/2014:ABorsani:creato metodo di test
    static testMethod void WS_IAM_AnagNom_2(){

        //TestMethod_Data.createCampaignCustomSetting();

        Account acc, accInstall;
        for(Account tmpAcc : [select id, Name, Z_Macrocat__c
                                from Account
                             ]){

            if(tmpAcc.Name == accInstallname)
                accInstall = tmpAcc;
            else
                acc = tmpAcc;
        }

        Contact con = [select id
                        from Contact
                        order by createddate desc
                        limit 1];

        Lead lea =[select id
                    from Lead
                    limit 1];

        //Creo un portal user
        Z_PortalUser__c portalUser = TestMethod_Data.createPortalUser();
        insert portalUser;

        Test.startTest();

        String idNominativo;
        String tipo;
        WS_IAM_AnagNom.AnagRequest ar = new WS_IAM_AnagNom.AnagRequest(idNominativo, tipo);

        //Trovo il contatto dell'utente portale
        portalUser.Z_isEnabled__c = true;
        portalUser.Z_Contatto__c    = con.Id;
        portalUser.Z_Lead__c = null;
        update portalUser;
        WS_IAM_AnagNom.SearchAnag(ar);

        //Trovo il lead dell'utente portale
        portalUser.Z_Lead__c = lea.Id;
        portalUser.Z_Contatto__c = null;
        update portalUser;
        WS_IAM_AnagNom.SearchAnag(ar);

        //Aggiorno il contatto indicandolo come cancellato
        con.Z_RichiestaCanc__c = true;
        update con;

        ar.tipo = '1';
        ar.idNominativo = con.Id;
        WS_IAM_AnagNom.SearchAnag(ar);

        //Disattivo il cliente
        acc.Z_Stato_Cliente__c = Cost.cliNonAttivo;
        acc.Z_Stato_Fatt__c = true;
        update acc;
        WS_IAM_AnagNom.SearchAnag(ar);

        Test.stopTest();

        //Cancello il contatto
        acc.Z_Stato_Cliente__c = Cost.cliAttivo;
        update acc;

        con.Z_Nominativo_Principale__c = false;
        update con;

        delete con;
        WS_IAM_AnagNom.SearchAnag(ar);

        //Cancello il lead
        portalUser.Z_Lead__c = null;
        update portalUser;

        delete lea;
        ar.idNominativo = lea.Id;
        WS_IAM_AnagNom.SearchAnag(ar);

    }

    //27/06/2014:ABorsani: copre le classi
    //1) WS_Impianti_Upsert
    //2) WS_Impianti_Search (senza considerare contratti e ordine di servizio)
    //3) WS_Impianti_Search_Att (senza considerare contratti e ordine di servizio)
    //
    public static testMethod void Test_WS_Impianti_Upsert(){

        Account acc, accInstall;
        for(Account tmpAcc : [select id, Name, Z_Macrocat__c
                                from Account
                             ]){

            if(tmpAcc.Name == accInstallname)
                accInstall = tmpAcc;
            else
                acc = tmpAcc;
        }

        //Generazione dispositivi
        List<Z_Elenco_Dispositivi_Impianti__c> listEDI = new List<Z_Elenco_Dispositivi_Impianti__c>();
        for(integer i=0;i<5;i++)
            listEDI.add(TestMethod_Data.createElencoDispositivoImpianto());
        insert listEDI;

        List<WS_Impianti_Upsert.Dispositivo> listDisp = new List<WS_Impianti_Upsert.Dispositivo>();
        WS_Impianti_Upsert.Dispositivo tmpDisp;

        for(Z_Elenco_Dispositivi_Impianti__c edi: listEDI){

            tmpDisp = new WS_Impianti_Upsert.Dispositivo();
            tmpDisp.codice = ''+edi.Z_Codice__c;
            listDisp.add(tmpDisp);
        }

        //Generazione funzioni MH
        List<Z_MH_Funzionalit__c> listFunzMH = new List<Z_MH_Funzionalit__c>();
        for(integer i=0;i<5;i++)
            listFunzMH.add(TestMethod_Data.createFunzioniMH());
        insert listFunzMH;

        String listFunz;
        boolean isFirst = true;
        for(Z_MH_Funzionalit__c funz: listFunzMH)
            if(!isFirst)
                listFunz +=','+funz.Z_Codice__c;
            else{

                isFirst = true;
                listFunz =funz.Z_Codice__c;
            }

        Test.startTest();

        //Invocazione WS_Impianti_Upsert senza parametri
        WS_Impianti_Upsert.InputImpianto inputImp;
        WS_Impianti_Upsert.upsertImpianto(inputImp);

        //Invocazione WS_Impianti_Upsert dopo aver solo istanziato un oggetto vuoto
        inputImp = new WS_Impianti_Upsert.InputImpianto(null,null,null,null,null,false  ,null,null,null,null,null,null,null,null);
        inputImp.Dispositivi    = listDisp;
        inputImp.Funzioni       = listFunz;

        //Errore per stato obbligatorio
        WS_Impianti_Upsert.upsertImpianto(inputImp);
        //Valorizzo la descrizione come campo obbligatorio
        inputImp.Descr      = 'descr';

        //Stato non valido e cliente impianto non esistente
        inputImp.Stato = '-1';
        WS_Impianti_Upsert.upsertImpianto(inputImp);

        //Stato non valido e generazione eccezione per intestatario ("Cliente non a CRM") inesistente
        inputImp.Id_Cliente_Sf = acc.Id;
        WS_Impianti_Upsert.upsertImpianto(inputImp);

        //Definisco il "Cliente non a CRM"
        accInstall.Z_IDCliente__c = Cost.CLINONACRM;
        update accInstall;
        WFCAFGUtilities.stop = false;

        //List<Account> listAcc =[select id,Z_IDCliente__c,Z_Macrocategoria__c from Account where id=:accInstall.Id];
        //system.debug('$$$ listAcc '+listAcc);

        //Stato non valido
        inputImp.Id_Cliente_Sf = acc.Id;
        WS_Impianti_Upsert.upsertImpianto(inputImp);

        //Stato valido e genero eccezione per coprire rollback
        inputImp.Stato = '1';
        WS_Impianti_Upsert.upsertImpianto(inputImp);

        inputImp.Tipologia  = '10';
        WS_Impianti_Upsert.Response resp        = WS_Impianti_Upsert.upsertImpianto(inputImp);
        system.debug('$$$ resp '+resp);
        WS_Impianti_Upsert.DatiImpianto datiImp = resp.datiImp;
        Test.stopTest();

        if(datiImp!=null){

            //Procedo con l'aggiornamento
            inputImp.Id_Impianto_Sf = datiImp.ID_Impianto_SF;
            WS_Impianti_Upsert.upsertImpianto(inputImp);

            //Creazione funzioni impianto MH
            List<Z_MH_Funzioni_Impianti__c> listFunzImpMH = new List<Z_MH_Funzioni_Impianti__c>();
            for(Z_MH_Funzionalit__c funz: listFunzMH)
                listFunzImpMH.add(TestMethod_Data.createFunzioniImpiantoMH(new Asset(Id=inputImp.Id_Impianto_Sf), funz));
            insert listFunzImpMH;

            //Ricerco l'impianto
            String idAccountSF;
            WS_Impianti_Search.searchImpianti(idAccountSF);
            WS_Impianti_Search_Att.searchImpianti(idAccountSF);

            //Cliente SF non valido
            idAccountSF = '1';
            WS_Impianti_Search.searchImpianti(idAccountSF);
            WS_Impianti_Search_Att.searchImpianti(idAccountSF);
            //Cliente SF valido
            idAccountSF = inputImp.Id_Cliente_Sf;
            WS_Impianti_Search.searchImpianti(idAccountSF);
            WS_Impianti_Search_Att.searchImpianti(idAccountSF);
        }

        Util_eCommerce.checkContrOdsForAssetWS('test');

    }

    //27/06/2014:ABorsani: copre le classi
    //1) WS_Contratti_Insert
    //2) WS_Impianti_Search, la restituzione del contratto
    //3) WS_Contratti_Attivazione
    //
    public static testMethod void Test_WS_Contratti_Insert(){

        Account acc, accInstall;
        for(Account tmpAcc : [select id, Name, Z_Macrocat__c
                                from Account
                             ]){

            if(tmpAcc.Name == accInstallname)
                accInstall = tmpAcc;
            else
                acc = tmpAcc;
        }

        //Creazione impianto UPS
        Asset imp = TestMethod_Data.createImpiantoNOContratto(accInstall,acc);
        imp.Z_Origine__c = Cost.ASSET_ORIGINE_eCOMM;
        insert imp;

        //Creazione Prodotti
        List<Product2> listProd1 = new List<Product2>();
        List<Product2> listProd2 = new List<Product2>();
        List<Product2> listProd3 = new List<Product2>();
        List<Product2> listProd4 = new List<Product2>();
        List<Product2> listProd5 = new List<Product2>();

        TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);
        Z_CodiciContratto__c codContratto;
        List<Z_CodiciContratto__c> codContrattoList = [select id, name from Z_CodiciContratto__c limit 1];
        if(!codContrattoList.isEmpty())
            codContratto = codContrattoList[0];

        system.debug('§§§§ codContratto: '+codContratto);
        //Dati obbligatori
        WS_Contratti_Insert.InputContratto inputContr;
        WS_Contratti_Insert.insertContratto(inputContr);

        //Specifico il cliente, l'impianto e il tipo contratto
        inputContr = new WS_Contratti_Insert.InputContratto();
        inputContr.idAccountSF          = '1'; //dato non valido
        inputContr.idImpiantoSF         = '1'; //dato non valido
        inputContr.serialNumber         = 'serialNum';
        inputContr.codiceAttivazione    = 'codAttiv';
        inputContr.dataInizio           = date.today();
        inputcontr.codiceContrattoId 	= codContratto.Id;
        inputcontr.dataAcqUPS			= date.today().addDays(-10);
        WS_Contratti_Insert.insertContratto(inputContr);

        inputContr.idAccountSF          = acc.Id;
        //Impianto non trovato
        WS_Contratti_Insert.insertContratto(inputContr);

        inputContr.idImpiantoSF         = imp.Id;
        //inputContr.tipologiaContratto     = 2010;
        //Impianto non attivo
        WS_Contratti_Insert.insertContratto(inputContr);

        //Aggiorno lo stato dell'impianto
        imp.Status ='1';
        update imp;

        Test.startTest();

        //Prodotto acquistato e UPS non validi
        inputContr.codiceProdottoAcq = '1';
        inputContr.codiceProdottoUPS = '2';
        WS_Contratti_Insert.insertContratto(inputContr);

        inputContr.codiceProdottoAcq = listProd5[0].productCode;
        WS_Contratti_Insert.insertContratto(inputContr);

        inputContr.codiceProdottoUPS = listProd5[1].productCode;
        //Serial Number non valido
        WS_Contratti_Insert.Response resp = WS_Contratti_Insert.insertContratto(inputContr);

        //13/02/2018:ABorsani:aggiunta generazione richiesta codici contratto
        Z_RichiestaCodiceContratto__c rcc = [select id
                                            from Z_RichiestaCodiceContratto__c
                                            limit 1];

        Z_CodiciContratto__c codContr = TestMethod_Data.createCodiciContratto(rcc);
        codContr.Z_Codice__c = inputContr.codiceAttivazione;
        insert codContr;
        //

        system.debug('$$$ listCodiciContr='+[select id, Z_Codice__c
                                            from Z_CodiciContratto__c]);

        //Imposto SN valido
        inputContr.serialNumber         = 'A000000';
        resp = WS_Contratti_Insert.insertContratto(inputContr);
        system.debug('§§§resp: '+resp);
        //if(resp.contratto!=null && resp.contratto.idContrattoSF != null){

            //Aggiunta allegato sul contratto per la ricerca
            system.debug('§§§resp.contratto.idContrattoSF: '+resp.contratto.idContrattoSF);
            insert new Attachment(ParentId= resp.contratto.idContrattoSF, Body=Blob.valueOf('abc'),Name='My name');

            //Ricerco l'impianto legato al contratto
            //WS_Impianti_Search.searchImpianti(acc.Id);
            //WS_IMpianti_Search_Att.searchImpianti(acc.Id);

            //Attivazione contratto
            WS_Contratti_Attivazione.InputContratto inputContrAtt;
            WS_Contratti_Attivazione.insertContratto(inputContrAtt);

            inputContrAtt = new WS_Contratti_Attivazione.InputContratto();
            inputContrAtt.idContrattoSF = '1'; //Dato non valido
            //inputContrAtt.statoContratto = '0';
            //inputContrAtt.contenutoFile = EncodingUtil.base64Encode(Blob.valueOf('123'));
            WS_Contratti_Attivazione.insertContratto(inputContrAtt);

            //Stato non valido
            inputContrAtt.idContrattoSF = resp.contratto.idContrattoSF;
            WS_Contratti_Attivazione.insertContratto(inputContrAtt);

            //inputContrAtt.statoContratto = '1';
            //Copertura eccezione
            WS_Contratti_Attivazione.insertContratto(inputContrAtt);

            //inputContrAtt.nomeFile = 'nome file';
            WS_Contratti_Attivazione.insertContratto(inputContrAtt);

            //Provo a riattivare più volte il contratto
            WS_Contratti_Attivazione.insertContratto(inputContrAtt);

            //Ricerco l'impianto legato al contratto
            WS_Impianti_Search.searchImpianti(acc.Id);
            WS_IMpianti_Search_Att.searchImpianti(acc.Id);

        //}

        Test.stopTest();
    }

    //27/06/2014:ABorsani: copre le classi
    //1) Test_WS_OrdineServizo_Insert
    //2) WS_Impianti_Search, la restituzione dell'ordine di servizio
    //3) WS_Impianti_Search_Att, la restituzione dell'ordine di servizio
    //
    public static testMethod void Test_WS_OrdineServizo_Insert(){

        Account acc, accInstall;
        for(Account tmpAcc : [select id, Name, Z_Macrocat__c
                                from Account
                             ]){

            if(tmpAcc.Name == accInstallname)
                accInstall = tmpAcc;
            else
                acc = tmpAcc;
        }

        //Creazione impianto UPS
        Asset imp = TestMethod_Data.createImpiantoNOContratto(accInstall,acc);
        imp.Z_Origine__c = Cost.ASSET_ORIGINE_eCOMM;
        insert imp;

        //Creazione Prodotti
        List<Product2> listProd1 = new List<Product2>();
        List<Product2> listProd2 = new List<Product2>();
        List<Product2> listProd3 = new List<Product2>();
        List<Product2> listProd4 = new List<Product2>();
        List<Product2> listProd5 = new List<Product2>();

        TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);

        Test.startTest();

        //Dati obbligatori
        WS_OrdineServizio_Insert.InputOrdineServizio inputOds;
        WS_OrdineServizio_Insert.insertOrdineServizio(inputOds);

        //Impianto non esistente
        inputOds = new WS_OrdineServizio_Insert.InputOrdineServizio();
        inputOds.idImpiantoSF = '1';
        inputOds.codiceArticolo = '1';  //Dato non valido
        inputOds.descrizione    = '1';  //Dato non valido
        inputOds.serialNumber   = 'A12345';
        WS_OrdineServizio_Insert.insertOrdineServizio(inputOds);

        //Impianto non attivo
        inputOds.idImpiantoSF = imp.Id;
        WS_OrdineServizio_Insert.insertOrdineServizio(inputOds);

        //Attivazione impianto
        imp.Status ='1';
        update imp;

        WS_OrdineServizio_Insert.insertOrdineServizio(inputOds);

        inputOds.codiceArticolo = listProd5[0].productCode;
        WS_OrdineServizio_Insert.insertOrdineServizio(inputOds);

        //Copertura eccezione per conversione non valida tipo servizio
        inputOds.descrizione = listProd5[1].productCode;
        WS_OrdineServizio_Insert.insertOrdineServizio(inputOds);

        inputOds.codiceTipoServizio = '2010';
        WS_OrdineServizio_Insert.Response resp = WS_OrdineServizio_Insert.insertOrdineServizio(inputOds);
        if(resp.ordineServizio!=null){

            WS_Impianti_Search.searchImpianti(acc.Id);
            WS_Impianti_Search_Att.searchImpianti(acc.Id);
        }

        Test.stopTest();
    }

    static testMethod void Test_WS_ServizioProdotto_Check(){

        //Generazione prodotti
        List<Product2> listProd = TestMethod_Data.creaGerarchia();

        //Generazione servizio prodotto
        Z_ServizioProdotto__c servProd = TestMethod_Data.createServizioProdotto(listProd[0], listProd[1]);
        insert servProd;

        //Invocazione web service: caso parametri null
        WS_ServizioProdotto_Check.checkMatchServizioProdotto(null, null);

        //Invocazione web service: caso codici non validi
        WS_ServizioProdotto_Check.checkMatchServizioProdotto('fake code', 'fake code');

        //Invocazione web service: caso codici validi
        WS_ServizioProdotto_Check.checkMatchServizioProdotto(listProd[0].ProductCode, listProd[1].ProductCode);
    }

    static testMethod void Test_WS_Contratto_OdS_Insert1() {

        Account acc, accInstall;
        for(Account tmpAcc : [select id, Name, Z_Macrocat__c
        from Account
        ]){

            if(tmpAcc.Name == accInstallname)
                accInstall = tmpAcc;
            else
                    acc = tmpAcc;
        }

        //Creazione impianto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(accInstall,acc);
        imp.Z_Origine__c = Cost.ASSET_ORIGINE_eCOMM;
        insert imp;

        //Creazione Prodotti
        List<Product2> listProd1 = new List<Product2>();
        List<Product2> listProd2 = new List<Product2>();
        List<Product2> listProd3 = new List<Product2>();
        List<Product2> listProd4 = new List<Product2>();
        List<Product2> listProd5 = new List<Product2>();

        TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);

        //16/02/2016:ABorsani:aggiunto custom setting per data validità contratto
        TestMethod_Data.createProdottoCustomSetting(new Product2());

        //Dati obbligatori
        WS_Contratto_OdS_Insert.InputContrattoConOdS inputContrConOdS = new WS_Contratto_OdS_Insert.InputContrattoConOdS();

        //Copro la parte ai dati obbligatori
        WS_Contratto_OdS_Insert.insertContrattoConOdS(inputContrConOdS);

        //Specifico il cliente, l'impianto e il tipo contratto
        inputContrConOdS.contr_idAccountSF          = acc.Id;
        inputContrConOdS.contr_dataInizio           = date.today();
        inputContrConOdS.idImpiantoSF               = imp.Id;
        List<String> listTypeCode = new List<String>(WS_Contratto_OdS_Insert.mapCodiceTipoContr.keySet());
        inputContrConOdS.ods_codiceTipoServizio     = listTypeCode[1];

        WS_Contratto_OdS_Insert.insertContrattoConOdS(inputContrConOdS);

        Test.startTest();

        //Attivazione impianto
        update new Asset(id=imp.Id, Status = '1');

        //Prodotto acquistato e UPS non validi
        inputContrConOdS.contr_codiceProdottoAcq = '1';
        inputContrConOdS.contr_codiceProdottoUPS = '2';
        WS_Contratto_OdS_Insert.insertContrattoConOdS(inputContrConOdS);

        inputContrConOdS.contr_codiceProdottoAcq = listProd5[0].productCode;
        WS_Contratto_OdS_Insert.insertContrattoConOdS(inputContrConOdS);

        Test.stopTest();

    }

    static testMethod void Test_WS_Contratto_OdS_Insert2() {

        Account acc, accInstall;
        for(Account tmpAcc : [select id, Name, Z_Macrocat__c
        from Account
        ]){

            if(tmpAcc.Name == accInstallname)
                accInstall = tmpAcc;
            else
                    acc = tmpAcc;
        }

        //Creazione impianto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(accInstall,acc);
        imp.Z_Origine__c = Cost.ASSET_ORIGINE_eCOMM;
        insert imp;

        //Creazione Prodotti
        List<Product2> listProd1 = new List<Product2>();
        List<Product2> listProd2 = new List<Product2>();
        List<Product2> listProd3 = new List<Product2>();
        List<Product2> listProd4 = new List<Product2>();
        List<Product2> listProd5 = new List<Product2>();

        TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);

        //16/02/2016:ABorsani:aggiunto custom setting per data validità contratto
        TestMethod_Data.createProdottoCustomSetting(new Product2());

        //Dati obbligatori
        WS_Contratto_OdS_Insert.InputContrattoConOdS inputContrConOdS = new WS_Contratto_OdS_Insert.InputContrattoConOdS();

        //Copro la parte ai dati obbligatori
        WS_Contratto_OdS_Insert.insertContrattoConOdS(inputContrConOdS);

        //Specifico il cliente, l'impianto e il tipo contratto
        inputContrConOdS.contr_idAccountSF          = acc.Id;
        inputContrConOdS.contr_dataInizio           = date.today();
        inputContrConOdS.idImpiantoSF               = imp.Id;
        List<String> listTypeCode = new List<String>(WS_Contratto_OdS_Insert.mapCodiceTipoContr.keySet());
        inputContrConOdS.ods_codiceTipoServizio     = listTypeCode[1];

        WS_Contratto_OdS_Insert.insertContrattoConOdS(inputContrConOdS);

        Test.startTest();

        //Genero eccezione su inserimento ods per obbligo serial number
        inputContrConOdS.contr_codiceProdottoUPS = listProd5[1].productCode;
        WS_Contratto_OdS_Insert.insertContrattoConOdS(inputContrConOdS);

        //Aggiorno flag per copertura
        update new Asset(id=imp.Id, Z_Flag_Stesso_Indirizzo_Proprietario__c = false);
        inputContrConOdS.serialNumber = 'fake';
        WS_Contratto_OdS_Insert.insertContrattoConOdS(inputContrConOdS);

        Test.stopTest();

    }

    static testMethod void Test_WS_Contratto_OdS_Insert3() {

        Account acc, accInstall;
        for(Account tmpAcc : [select id, Name, Z_Macrocat__c
        from Account
        ]){

            if(tmpAcc.Name == accInstallname)
                accInstall = tmpAcc;
            else
                    acc = tmpAcc;
        }

        //Creazione impianto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(accInstall,acc);
        imp.Z_Origine__c = Cost.ASSET_ORIGINE_eCOMM;
        insert imp;

        //Creazione Prodotti
        List<Product2> listProd1 = new List<Product2>();
        List<Product2> listProd2 = new List<Product2>();
        List<Product2> listProd3 = new List<Product2>();
        List<Product2> listProd4 = new List<Product2>();
        List<Product2> listProd5 = new List<Product2>();

        TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);

        //16/02/2016:ABorsani:aggiunto custom setting per data validità contratto
        TestMethod_Data.createProdottoCustomSetting(new Product2());

        //Dati obbligatori
        WS_Contratto_OdS_Insert.InputContrattoConOdS inputContrConOdS = new WS_Contratto_OdS_Insert.InputContrattoConOdS();

        //Copro la parte ai dati obbligatori
        WS_Contratto_OdS_Insert.insertContrattoConOdS(inputContrConOdS);

        //Specifico il cliente, l'impianto e il tipo contratto
        inputContrConOdS.contr_idAccountSF          = acc.Id;
        inputContrConOdS.contr_dataInizio           = date.today();
        inputContrConOdS.idImpiantoSF               = imp.Id;
        List<String> listTypeCode = new List<String>(WS_Contratto_OdS_Insert.mapCodiceTipoContr.keySet());
        inputContrConOdS.ods_codiceTipoServizio     = listTypeCode[1];

        WS_Contratto_OdS_Insert.insertContrattoConOdS(inputContrConOdS);

        //Specifico codici fittizi per righe ods
        List<WS_Contratto_OdS_Insert.Articolo> listWSArt = new List<WS_Contratto_OdS_Insert.Articolo>();
        WS_Contratto_OdS_Insert.Articolo wsArt;
        for(integer i=0;i<2;i++){

            wsArt = new WS_Contratto_OdS_Insert.Articolo();
            wsArt.codiceArticoloBT = ''+i;
            listWSArt.add(wsArt);
        }
        inputContrConOdS.ods_articoli = listWSArt;
        WS_Contratto_OdS_Insert.insertContrattoConOdS(inputContrConOdS);

        //Specifico codici validi per righe ods
        listWSArt.clear();
        for(integer i=0;i<2;i++){

            wsArt = new WS_Contratto_OdS_Insert.Articolo();
            wsArt.codiceArticoloBT = listProd5[0].ProductCode;
            listWSArt.add(wsArt);
        }
        WS_Contratto_OdS_Insert.insertContrattoConOdS(inputContrConOdS);

    }

    static testMethod void WS_ServiziUPS(){

        //Accesso al ws senza dati
        WS_ServiziUPS.checkProdottoUPS(null);

        //Accesso con dati non validi
        WS_ServiziUPS.Request req = new WS_ServiziUPS.Request();
        WS_ServiziUPS.checkProdottoUPS(req);

        //Creazione prodotto e generazione servizio-prodotto
        List<Product2> listProd = new List<Product2>();
        Product2 tmpPrd;
        for(integer i=0;i<2;i++)
            listProd.add(TestMethod_Data.createProdotto('name '+i, 'prodCode'+i, true));
        insert listProd;

        Date dt = Date.today();
        req.serialNumberUPS     = 'N234A00487'; //Old Value: '012345';//03/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        //Codice prodotto inesistente
        req.codiceProdottoUPS   = 'fake code';
        req.dataAcquistoUPS     = dt;

        Z_ServizioProdotto__c servProd =  TestMethod_Data.createServizioProdotto(listProd[0], listProd[1]);
        //Usato perconsentire l'indirividuazione di prodotti validi per il ws
        servProd.Z_eCommerce__c = true;
        insert servProd;
        WS_ServiziUPS.checkProdottoUPS(req);

        req.codiceProdottoUPS   = listProd[0].ProductCode;
        //Imposto data con intervallo fuori da quello consentito
        req.dataAcquistoUPS     = dt.addYears(-10);
        WS_ServiziUPS.checkProdottoUPS(req);

        //Creazione utente con disattiva trigger=true
        User us = TestMethod_Data.createUser();
        us.ProfileId = userInfo.getProfileId();
        us.Z_Disattiva_Trigger__c = true;

        Account acc = [select id, Z_Macrocat__c
                        from Account
                        limit 1];

        //Creazione impianto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, new Account());
        insert imp;

        Test.startTest();

        //Creazione contratti in stato bozza
        List<Contract> listContr = new List<Contract>();
        for(integer i=0;i<3;i++){

            Contract contr = TestMethod_Data.createContrattoInst(imp,'fake type');
            contr.Status = Cost.CONTRACT_STATUS_BOZZA;
            contr.Z_Serial_Number_UM__c = req.serialNumberUPS;
            contr.Z_Tipologia__c = imp.Z_Tipo_Impianto_Descr__c;

            listContr.add(contr);
        }
        system.runAs(us){


            insert listContr;

            integer i=0;
            //Aggiornamento in stato scaduto
            for(Contract currContr: listContr){

                currContr.status = Cost.CONTRACT_STATUS_SCADUTO;
                i++;
            }
            update listContr;
        }

        WS_ServiziUPS.checkProdottoUPS(req);

        //Specifico data nell'intervallo valido
        req.dataAcquistoUPS     = dt.addYears(-2);
        WS_ServiziUPS.checkProdottoUPS(req);

        Test.stopTest();

        //Util.fakeTest();
    }

    //Copre le classi
    //1) WS_CodiceContratto_Check
    //2) WS_Contratti_Insert sulla parte classe relativa all'attivazione del codice contratto
    static testMethod void WS_CodiceContratto_Check(){

        //Generazione richiesta e codice contratto
        Z_RichiestaCodiceContratto__c rcc = TestMethod_Data.createRichiestaCodiceContratto();
        insert rcc;

        Z_CodiciContratto__c cc = TestMethod_Data.createCodiciContratto(rcc);
        cc.Z_Codice__c = 'myCod';
        insert cc;

        //Codice contratto NON obbligatorio
        WS_CodiceContratto_Check.check(null);

        //Codice contratto NON valido
        WS_CodiceContratto_Check.check('123');

        //Codice contratto valido
        WS_CodiceContratto_Check.check(cc.Z_Codice__c);

        //Rendo assenato il codice ed effettuo una nuova chiamata
        cc.Z_Assegnato__c = true;
        update cc;

        //Codice contratto valido
        WS_CodiceContratto_Check.check(cc.Z_Codice__c);

        Test.startTest();

        Account acc, accInstall;
        for(Account tmpAcc : [select id, Name, Z_Macrocat__c
                                from Account
                             ]){

            if(tmpAcc.Name == accInstallname)
                accInstall = tmpAcc;
            else
                acc = tmpAcc;
        }

        //Creazione impianto UPS
        Asset imp = TestMethod_Data.createImpiantoNOContratto(accInstall,acc);
        imp.Z_Origine__c    = Cost.ASSET_ORIGINE_eCOMM;
        //Attivazione impianto
        imp.Status          ='1';
        insert imp;

        //Creazione Prodotti
        List<Product2> listProd1 = new List<Product2>();
        List<Product2> listProd2 = new List<Product2>();
        List<Product2> listProd3 = new List<Product2>();
        List<Product2> listProd4 = new List<Product2>();
        List<Product2> listProd5 = new List<Product2>();

        TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);

        //Dati obbligatori
        WS_Contratti_Insert.InputContratto inputContr;

        //Inserisco il contratto specificando il codice utilizzato
        inputContr = new WS_Contratti_Insert.InputContratto();
        inputContr.idAccountSF          = acc.Id;
        inputContr.idImpiantoSF         = imp.Id;
        inputContr.serialNumber         = 'serialNum';
        inputContr.codiceAttivazione    = cc.Z_Codice__c;
        inputContr.dataInizio           = date.today();
        inputContr.codiceProdottoAcq    = listProd5[0].productCode;
        inputContr.codiceProdottoUPS    = listProd5[1].productCode;
        WS_Contratti_Insert.insertContratto(inputContr);


        //Rendo disponibile il contratto
        cc.Z_Assegnato__c = false;
        update cc;
        WS_Contratti_Insert.insertContratto(inputContr);

        //inputContr.idImpiantoSF           = imp.Id;
        //inputContr.tipologiaContratto     = 2010;

        Test.stopTest();
    }

    public static String accInstallname = 'acc Install';

    @testSetup
    public static void generateData(){

        //Creazione Account
        //Creazione nazione
        Z_Nazione__c nazione = TestMethod_Data.createNazione();
        insert nazione;

        Z_CAP__c cap    = TestMethod_Data.createCAP();
        insert cap;

        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;

        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;

        TestMethod_Data.createCampaignCustomSetting();
        GestioneParcoClienti__c gpc = new GestioneParcoClienti__c();
  		gpc.flag_disattiva_trigger_e_reg_conv__c = true;
 		insert gpc;

        //Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        //insert acc;
        List<Account> listAcc = new List<Account>();
        Account acc = TestMethod_Data.createAccount();
        listAcc.add(acc);

        //Account installatore generico
        Account accInstall= acc.clone(false,false);
        accInstall.Name                     = accInstallname;
        accInstall.Z_IDCliente__c           = Cost.CLINONACRM;
        accInstall.Z_Macrocategoria_BT__c   = Cost.MACROCAT_CFI+ ' - ';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accInstall.Z_MacroCat__c            =   Cost.MACROCAT_CFI;
        accInstall.Z_Categoria_BT__c        = Cost.MACROCAT_CFI;
        listAcc.add(accInstall);
        insert listAcc;
        WFCAFGUtilities.stop = false;

        //Creazione contatto
        Contact con = TestMethod_Data.creaContact();
        con.Z_MacroCat__c = acc.Z_MacroCat__c; //03/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        con.AccountId = acc.Id;
        insert con;
        WFCAFGUtilities.stop = false;

        //Creazione lead
        Lead lea = TestMethod_Data.creaLead();
        insert lea;
        WFCAFGUtilities.stop = false;

        //Creazione custom setting
        TestMethod_Data.createUtilityCustomSetting();

        Z_RichiestaCodiceContratto__c richCodContr = testMethod_Data.createRichiestaCodiceContratto();
        insert richCodContr;
        if(richCodContr.Id != null){
            Z_CodiciContratto__c codContr = testMethod_Data.createCodiciContratto(richCodContr);
            insert codContr;
        }
        Asset impianto = testMethod_Data.createImpiantoNOContratto(acc, acc);
        insert impianto;

        //if(impianto.Id != null){
        //    Contract contr =  testMethod_Data.createContrattoInst(impianto, cost.tipoContratto31);
        //    contr.status = cost.CONTRACT_STATUS_ATTIVATO;
        //    contr.Name = 'serialNum';
        //    insert contr;
        //}
        //
        Id pricebookId = Test.getStandardPricebookId();
        PRG_RecordTypeID__c cs = new PRG_RecordTypeID__c();
        cs.StandardPricebookID__c=pricebookId;
        insert cs;

    }
}