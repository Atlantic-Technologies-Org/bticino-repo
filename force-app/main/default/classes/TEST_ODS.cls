@isTest
private class TEST_ODS {

    //Copre
    //- metodo OrdineServizio.richiediFatturazioneODS
    //- metodo OrdineServizio.checkMAV
    //- trigger OrdineServizio
    static testMethod void Test_RichiediFatturazione() {
        
        Date dtToday = date.today();
        List<Account> listAcc = [select id
                                from Account];
        
        Product2 prd = [Select Id
                        From Product2
                        Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and 
                                IsActive=true
                        limit 1];
        
        //Creazione ODS
        Z_OrdineServizio__c ods = TestMethod_Data.createODS(listAcc[0], 'my type');
        insert ods;
        
        //Creazione impianto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(listAcc[0], listAcc[1]);         
        insert imp;  
        
        //Creazione contratto
        integer days = 180;
        Contract con = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con.Z_Data_Scadenza__c          = dtToday.addDays(days);
        con.Z_Intervallo_di_Allert__c   = ''+days;
        con.Z_Codice_Prodotto__c        = prd.Id;
        con.Z_Prodotto__c               = con.Z_Codice_Prodotto__c;
        //con.Z_Serial_Number_UM__c     = 'N120C45266';
        con.Z_Serial_Number_UM__c       = 'fake value';       
        insert con;
        
        try{
            //Associo contratto a ODS
            ods.Z_Contratto__c      = con.Id;
            
            //Genero fatturazione
            ods.Z_Richiesta_Fatturazione__c = true;
            update ods;
        }catch(Exception e){}
    }

    /*Dario Buitta 2023-09-20 Pulizia
    //Copre classi
    //1) Batch_eCommerce_AttivazioneFattura
    //2) Sched_AttivazioneFattura_eCommerce
    static testMethod void TEST_BatchAttivFatt(){

        //Aggiornamento ods per soddisfare condizioni batch
        Z_OrdineServizio__c ods = [select id, Z_PagamInviatoEComm__c
                                    from Z_OrdineServizio__c
                                    limit 1];
        ods.Z_PagamInviatoEComm__c      = true;
        ods.Z_Pagamento_effettuato__c   = true;
        update ods;

        Test.startTest();
        Test.setMock(WebServiceMock.class, new Mock_WebService());
        
        System.schedule('Sched_ActiveInvoice',Util_Scheduler.GetSchedExpression(dateTime.now().addSeconds(5)),
                        new Sched_AttivazioneFattura_eCommerce());
        
        /*
        //Poiché nel metodo start() è presente una callout, per prevenire l'eccezione
        //"System.CalloutException: You have uncommitted work pending. Please commit or rollback before calling out"
        //i metodi start(), execeute(), finish() saranno invocati esplicitamente
        Database.BatchableContext bc;*/
        
        /*Database.Querylocator queryLoc = beaf.start(bc);
        Database.QueryLocatorIterator iter = queryLoc.iterator();
        List<Z_OrdineServizio__c> listOdS  = new List<Z_OrdineServizio__c>();
        
        while (iter.hasNext())
            listOdS.add((Z_OrdineServizio__c)iter.next());
        */
        /*beaf.execute(bc, listOdS);
        beaf.finish(bc);*//*Dario Buitta 2023-09-20 Pulizia
        
        Test.stopTest();
        
    }
    
    //Copre classi
    //1) Batch_eCommerce_AttivazioneFattura
    //2) Sched_AttivazioneFattura_eCommerce
    static testMethod void TEST_BatchAttivFatt_LoginValid(){

        //Aggiornamento ods per soddisfare condizioni batch
        Z_OrdineServizio__c ods = [select id, Z_PagamInviatoEComm__c
                                    from Z_OrdineServizio__c
                                    limit 1];
        ods.Z_PagamInviatoEComm__c      = true;
        ods.Z_Pagamento_effettuato__c   = true;
        update ods;

        Test.startTest();
        Test.setMock(WebServiceMock.class, new Mock_WebService());
        
        Mock_WebService.loginSuccess = true;
        System.schedule('Sched_ActiveInvoice',Util_Scheduler.GetSchedExpression(dateTime.now().addSeconds(5)),
                        new Sched_AttivazioneFattura_eCommerce());
        
        Test.stopTest();
        
    }
    
    //Copre classi
    //1) Batch_eCommerce_AttivazioneFattura
    //2) Sched_AttivazioneFattura_eCommerce
    static testMethod void TEST_BatchAttivFatt_WSValid(){

        //Aggiornamento ods per soddisfare condizioni batch
        Z_OrdineServizio__c ods = [select id, Z_PagamInviatoEComm__c
                                    from Z_OrdineServizio__c
                                    limit 1];
        ods.Z_PagamInviatoEComm__c      = true;
        ods.Z_Pagamento_effettuato__c   = true;
        update ods;

        Test.startTest();
        Test.setMock(WebServiceMock.class, new Mock_WebService());
        
        Mock_WebService.loginSuccess    = true;
        Mock_WebService.invoiceSucc     = true;
        System.schedule('Sched_ActiveInvoice',Util_Scheduler.GetSchedExpression(dateTime.now().addSeconds(5)),
                        new Sched_AttivazioneFattura_eCommerce());
        
        Test.stopTest();
    }
    
    //Copre classi
    //1) Batch_eCommerce_AvvenutoPagamento
    //2) Sched_AvvenutoPagamento_eCommerce
    static testMethod void TEST_BatchAvvenPagam(){
        
        Test.startTest();
        Test.setMock(WebServiceMock.class, new Mock_WebService());
        
        System.schedule('Sched_AvvPagam',Util_Scheduler.GetSchedExpression(dateTime.now().addSeconds(5)),
                        new Sched_AvvenutoPagamento_eCommerce());

        Test.stopTest();
    }
    
    //Copre classi
    //1) Batch_eCommerce_AvvenutoPagamento
    //2) Sched_AvvenutoPagamento_eCommerce
    static testMethod void TEST_BatchAvvenPagam_LoginValid(){
        
        Test.startTest();
        Test.setMock(WebServiceMock.class, new Mock_WebService());
        
        Mock_WebService.loginSuccess = true;
        System.schedule('Sched_AvvPagam',Util_Scheduler.GetSchedExpression(dateTime.now().addSeconds(5)),
                        new Sched_AvvenutoPagamento_eCommerce());

        Test.stopTest();
    }
    
    //Copre classi
    //1) Batch_eCommerce_AvvenutoPagamento
    //2) Sched_AvvenutoPagamento_eCommerce
    static testMethod void TEST_BatchAvvenPagam_WSValid(){
        
        Test.startTest();
        Test.setMock(WebServiceMock.class, new Mock_WebService());
        
        Mock_WebService.loginSuccess = true;
        Mock_WebService.paymentSucc = true;
        System.schedule('Sched_AvvPagam',Util_Scheduler.GetSchedExpression(dateTime.now().addSeconds(5)),
                        new Sched_AvvenutoPagamento_eCommerce());

        Test.stopTest();
    }*/
    
    static testMethod void Test_WS_RichiestaPDF(){
        
        Test.startTest();
        
        //Recupero ods
        Z_OrdineServizio__c ods = [select id,
                                        (select id
                                         from Righe_Ordine_di_Servizio__r)
                                    from Z_OrdineServizio__c
                                    limit 1];
        
        //Richiamo ws senza parametri
        WS_Richiesta_PDF.fattureODS(null);
        
        //Richiamo ws con ods valido ma senza fatture
        WS_Richiesta_PDF.Request req = new WS_Richiesta_PDF.Request(); 
        req.idOdS = ods.Id;
        WS_Richiesta_PDF.fattureODS(req);
        
        //Generazione fatture ods
        Z_FatturaODS__c fattODS = new Z_FatturaODS__c(Z_RigaOrdineServizio__c   = ods.Righe_Ordine_di_Servizio__r[0].Id,
                                                        Z_OrdineServizio__c     = ods.Id,
                                                        Z_ImportoFattura__c     = 1,
                                                        Z_DataRichiestaFattura__c = DateTime.now()); 
        insert fattODS;
        
        //Creazione allegato fattura ods
        Attachment att = TestMethod_Data.createAttachment(fattODS.Id);
        insert att;
        
        //Richiamo ws per copertura definitiva
        WS_Richiesta_PDF.fattureODS(req);
        
        Test.stopTest();
    }
    
    
    @testSetup
    static void generateData(){
        
        //Creazione preventivatori
        List<Z_Preventivista__c> listPrev= TestMethod_Data.createPreventivisti();
        insert listPrev;

        //Creazione Prodotti
        List<Product2> listProd1 = new List<Product2>();
        List<Product2> listProd2 = new List<Product2>();
        List<Product2> listProd3 = new List<Product2>();
        List<Product2> listProd4 = new List<Product2>();
        List<Product2> listProd5 = new List<Product2>();
        
        TestMethod_Data.createGerarchiaProdotti(listProd1,listProd2,listProd3,listProd4,listProd5);

        List<Product2> listArt = new List<Product2>{listProd5[0],listProd5[100],listProd5[120],listProd5[150]};
        
        //Creazione custom setting Richiesta Preventivo
        TestMethod_Data.createRichPrevCustomSetting();
        
        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;
        
        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;
        
        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;        
        
        //TestMethod_Data.createIncidenze(); 
        
        //Usato per la generazione dei contatti
        TestMethod_Data.createCampaignCustomSetting();
        
        //Creazione cliente installatore
        Account accInst = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert accInst;
        
        //Creazione cliente finale
        Account accFin = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert accFin;
        
        //Creazione contatto
        Contact con     = TestMethod_Data.creaContact();
        con.AccountId   = accInst.Id;
        insert con;
        
        //Creazione ODS da eCommerce
        Z_OrdineServizio__c ods = TestMethod_Data.createODS(accInst, 'my type');
        ods.Z_Richiesta_Fatturazione__c = true;
        insert ods;
        
        ods.Z_Provenienza__c = Cost.ODS_PROVENIENZA_eCOMM;
        update ods;
        
    }
}