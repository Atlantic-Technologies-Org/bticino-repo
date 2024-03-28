@isTest
private class Test_Ordini_di_Servizio_Trigger {

    /* ***************************************** *
     * Test dei TRIGGER degli Ordini di Servizio *
     * ***************************************** */
     
    //AlbertoF:31.07.2014
    static testMethod void testTriggerODS_01() {
        Test.startTest();
        Account acc = [select id
                        from Account
                        where name=:accInstName];
        
        // Recupero un articolo
        Product2 prd = [select Id
                        From Product2
                        Where IsActive = true limit 1];
        

        
        Z_OrdineServizio__c os = TestMethod_Data.createODS(acc, Cost.ODS_TIPOSERV_UM_EXC);
        os.Z_Servizio__c        = prd.Id;
        insert os;
        
        // Modifico per far scattare il 3° trigger in UPD
        os.Stato__c = Cost.ODS_PREVENTIVATO;
        os.Z_Scheda_Ricevuta__c = true;
        update os;
        
        // Modifico un ods annullato come altro utente per coprire il 2° trigger
        os.Stato__c = Cost.ODS_ANNULLATO; 
        update os;
        
        User u1 = [select id from User where alias='ECATELLA'];
        System.RunAs(u1){
            os.Z_Scheda_Ricevuta__c = false;            
            try {

                update os;       
            } catch (Exception e) {           
                system.debug('ALB os - '+e);        
            }

        }
        Test.stopTest();
    }
    
    //AlbertoF:28.04.2014
    static testMethod void testTriggerODS_CASE_02() {
    
        /* Test TRIGGER:
         * Case_BI_BU_AI_AU_Recupera_Dati_Da_Serial_Number
         */
        /*
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACCa1 for OrdServController';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;
        
        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '1122334455';
        acc.Z_Codice_Fiscale__c = '1122334455';
        acc.BillingStreet = 'VIA test1';
        insert acc;
        
        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC1 FIN for OrdServController';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;
        
        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        accFin.Z_Partita_IVA__c = '';
        accFin.Z_Codice_Fiscale__c = '0011223344';
        accFin.BillingStreet = 'VIA test1 Fin';
        insert accFin;
         
        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(acc, accFin);
        try {            
            insert imp;         
        } catch (Exception e) {           
            system.debug('ALB imp - '+e);        
        }

        //Creazione Prodotto
        String prodCode = String.valueof((Math.random()*10000000));
        Product2 prd = TestMethod_Data.createProdotto('prod name', prodCode, true);
        insert prd;
        */
        
        Account acc = [select id
                        from Account
                        where name=:accInstName];
        
        Asset imp   = [select id, Name, AccountId
                        from Asset
                        limit 1];
        
        //Recupero un articolo
        Product2 prd = [select Id,Name, ProductCode
                        From Product2
                        Where IsActive = true limit 1];
        
        //Inserisco un Contratto UM e lo attivo
        Contract con = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;       
        con.Z_Serial_Number_UM__c = 'N120C45266';
        con.Z_Prodotto__c = prd.Id;
        insert con;
        
        Test.startTest();
        
        con.Status = 'Attivato';
        update con;

        // Creo un TKT
        VariabiliStatiche.runSerialNumberCC = false;
        Case tkt = TestMethod_Data.createCase();
        insert tkt;
        
        VariabiliStatiche.runSerialNumberCC = false;
        tkt.Z_Codice_Contratto__c = con.Name;
        tkt.Z_Serial_Number_UM__c = null;
        update tkt;
        
        VariabiliStatiche.runSerialNumberCC = false;
        tkt.Z_Serial_Number_UM__c = con.Z_Serial_Number_UM__c;
        update tkt;
        
        Test.stopTest();
        
        /*
        // Inserisco un Contratto UM
        Contract con = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;       
        con.Z_Serial_Number_UM__c = 'N120C45266';
        //con.Z_Modello_UPS__c = [Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        try {            
            insert con;         
        } catch (Exception e) {           
            system.debug('ALB con - '+e);        
        }

        // Creo un TKT
        Case tkt = TestMethod_Data.createCase();
        try {            
            insert tkt;         
        } catch (Exception e) {           
            system.debug('ALB tkt - '+e);        
        }
        
        tkt.Z_Codice_Contratto__c = con.Id;
        tkt.Z_Serial_Number_UM__c = null;
        update tkt;
        
        // Creo ed Attivo un contratto con il serial number che poi forzo sul tkt
        Contract con1 = TestMethod_Data.createContrattoInst(imp, 'UM - Monofase');
        con1.Z_Codice_Prodotto__c = prd.Id;//[Select Id From Product2 Where RecordTypeId=:Cost.RECORD_TYPE_ARTICOLO and IsActive=true limit 1].Id;       
        con1.Z_Serial_Number_UM__c = 'A031990009';
        //con1.Z_Modello_UPS__c = [Select Id From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = '0C' limit 1].Id;
        //con1.Z_Prodotto__c = [Select Id From Product2 limit 1].Id;
        con1.Name = 'Contratto New';
        try {            
            insert con1;         
        } catch (Exception e) {           
            system.debug('ALB con1 - '+e);        
        }
        con1.StartDate = Date.Today();
        con1.Z_Data_Scadenza__c = Date.Today() + 90;
        con1.Z_Intervallo_di_Allert__c = '15 giorni';
        con1.Status = 'Attivato';
        //update con1;
        tkt.Z_Serial_Number_UM__c = 'A031990009';
        update tkt;
        */
    }   
    
    //AlbertoF:31.07.2014
    static testMethod void testTriggerODS_CASE_03() {
    
        /* Test TRIGGER:
         * RigaOrdineServizio_BI_BU_BD_Controlli
         */
         
        /*// Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC for RigaOrdineServizio_BI_BU_BD_Controlli';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;
        
        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = 'IT11111555552';
        acc.Z_Codice_Fiscale__c = '11111555552';
        acc.BillingStreet = 'VIA test1234';
        insert acc;
        
        // Creo un cliente finale
        Account accFin = TestMethod_Data.createAccount();
        accFin.Name='ACC1 FIN for RigaOrdineServizio_BI_BU_BD_Controlli';
        accFin.Z_Macrocategoria_BT__c='CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c=Cost.MACROCAT_CFI;
        
        accFin.Z_Categoria_BT__c='CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c = false;
        acc.Z_Partita_IVA__c = '';
        acc.Z_Codice_Fiscale__c = '12234569788';
        acc.BillingStreet = 'VIA test1234 Fin';
        insert accFin;
         
        //Creazione Prodotto
        String prodCode = String.valueof((Math.random()*10000000));
        Product2 prd = TestMethod_Data.createProdotto('prod name', prodCode, true);
        insert prd;
        */
        Test.startTest();
        Account acc = [select id
                        from Account
                        where name=:accInstName];
        
        Asset imp   = [select id, Name, AccountId
                        from Asset
                        limit 1];
        
        //Recupero un articolo
        List<Product2> listPrd = [select Id,Name, ProductCode
                                    From Product2
                                    Where IsActive = true];
        Product2 prd = listPrd[0];
        
        // Creo un ODS
        Z_OrdineServizio__c os = new Z_OrdineServizio__c();
        //os.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_MESINFUNZ;
        os.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_SOSTFG;
        os.Z_Cliente__c = acc.Id;
        os.Z_Serial_Number__c = 'A031990009';
        os.Z_Servizio__c = prd.Id;//[select Id from Product2 Where IsActive = true limit 1].Id;
        os.Z_Scheda_Ricevuta__c = false;
        os.Stato__c = Cost.ODS_BOZZA;
        insert os;
        
        Z_RigaOrdineServizio__c rosDef = [Select Id
                                            From Z_RigaOrdineServizio__c
                                            Where Z_Ordine_di_servizio__c = :os.Id];
        rosDef.Z_Prodotto__c = listPrd[1].Id;
        update rosDef;
        
        // Creo una nuova Riga Ods
        Z_RigaOrdineServizio__c ros = new Z_RigaOrdineServizio__c();
        ros.Z_Ordine_di_servizio__c = os.Id;
        ros.Z_Prezzo_di_Listino__c = 100;
        ros.Z_Importo__c = 100;
        ros.Z_Prodotto__c = os.Z_Servizio__c;
        ros.Z_RichiestaFatturazione__c = false;
        insert ros;       

        // Cambio lo stato dell'ods in REGISTRATO
        os.Stato__c = Cost.ODS_REGISTRATO;
        update os;
        
        // Entro come utente BO e modifico/cancello la riga ods
        User u = [select id, userRoleId from User where alias='gcroc'];
        System.RunAs(u){  
            try {
                delete ros;       
            } catch (Exception e) {           
                system.debug('ALB ros del - '+e);        
            } 
            try {
                ros.Z_Importo__c = 200;
                update ros;       
            } catch (Exception e) {           
                system.debug('ALB ros upd - '+e);        
            }     
        }
        Test.stopTest();
        /*
        // Creo un ODS
        Z_OrdineServizio__c os = new Z_OrdineServizio__c();
        //os.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_MESINFUNZ;
        os.Z_TipoServizio__c = Cost.ODS_TIPOSERV_UM_SOSTFG;
        os.Z_Cliente__c = acc.Id;
        os.Z_Serial_Number__c = 'A031990009';
        os.Z_Servizio__c = prd.Id;//[select Id from Product2 Where IsActive = true limit 1].Id;
        os.Z_Scheda_Ricevuta__c = false;
        os.Stato__c = Cost.ODS_BOZZA;
        try {
            insert os;       
        } catch (Exception e) {           
            system.debug('ALB os - '+e);        
        }       
        
        //Creazione Prodotto 2
        prodCode = String.valueof((Math.random()*10000000));
        Product2 prd2 = TestMethod_Data.createProdotto('prod name', prodCode, true);
        insert prd2;
        
        // Modifico la riga di default sostituendo l'articolo
        Integer cont = 0;
        Product2 prdSel;
        
        //List<Product2> lPrd = [select Id from Product2 Where IsActive = true limit 10];
        //for(Product2 p : lPrd) {
        //    cont++;
        //    if(cont==5) {
        //        prdSel = p;
        //    }
        //}
        
        prdSel = prd2;
        
        Z_RigaOrdineServizio__c rosDef = [Select Id From Z_RigaOrdineServizio__c Where Z_Ordine_di_servizio__c = :os.Id];
        rosDef.Z_Prodotto__c = prdSel.Id;
        update rosDef;
        
        // Creo una nuova Riga Ods
        Z_RigaOrdineServizio__c ros = new Z_RigaOrdineServizio__c();
        ros.Z_Ordine_di_servizio__c = os.Id;
        ros.Z_Prezzo_di_Listino__c = 100;
        ros.Z_Importo__c = 100;
        ros.Z_Prodotto__c = os.Z_Servizio__c;
        ros.Z_RichiestaFatturazione__c = false;
        try {
            insert ros;       
        } catch (Exception e) {           
            system.debug('ALB ros - '+e);        
        } 
        
        // Cambio lo stato dell'ods in REGISTRATO
        os.Stato__c = Cost.ODS_REGISTRATO;
        update os;
        
        // Entro come utente BO e modifico/cancello la riga ods
        User u = [select id, userRoleId from User where alias='gcroc'];                
        System.RunAs(u){  
            try {
                delete ros;       
            } catch (Exception e) {           
                system.debug('ALB ros del - '+e);        
            } 
            try {
                ros.Z_Importo__c = 200;
                update ros;       
            } catch (Exception e) {           
                system.debug('ALB ros upd - '+e);        
            }     
        }
        */
    }
    
    //Callout ws articolo by seriale senza risultati
    //Classe Callout_SerialNumber
    static testMethod void testTriggerODS_CASE_04() {
        
        Account acc = [select id
                        from Account
                        where name=:accInstName];
        
        Asset imp   = [select id, Name, AccountId
                        from Asset
                        limit 1];
        
        //Recupero un articolo
        Product2 prd = [select Id,Name, ProductCode
                        From Product2
                        Where IsActive = true limit 1];

        Test.startTest();
        Test.setMock(WebServiceMock.class, new Mock_WebService());
        
        //Simula la mancata retituzione dei risultati
        Mock_WebService.wsArtSerNoRes = true;
        // Creo un TKT
        VariabiliStatiche.runSerialNumberCC = false;
        Case tkt = TestMethod_Data.createCase();
        tkt.Z_Serial_Number_UM__c = 'sn';
        insert tkt;
        
        Test.stopTest();
    }
    
    //Callout ws articolo by seriale con più risultati
    //Classe Callout_SerialNumber
    static testMethod void testTriggerODS_CASE_05() {
        
        Account acc = [select id
                        from Account
                        where name=:accInstName];
        
        Asset imp   = [select id, Name, AccountId
                        from Asset
                        limit 1];
        
        //Recupero un articolo
        Product2 prd = [select Id,Name, ProductCode
                        From Product2
                        Where IsActive = true limit 1];

        Test.startTest();
        Test.setMock(WebServiceMock.class, new Mock_WebService());
        
        //Simulo la restituzione di due prodotti anziché uno solo
        Mock_WebService.wsArtSerMoreProdRes = true;
        
        //Valorizo il prodotto che il WS mi restituirà
        Mock_WebService.listProdWsSer.add(prd);
        
        // Creo un TKT
        VariabiliStatiche.runSerialNumberCC = false;
        Case tkt = TestMethod_Data.createCase();
        tkt.Z_Serial_Number_UM__c = 'sn';
        insert tkt;
        
        Test.stopTest();
    }
    
    //Callout ws articolo by seriale con un solo risultato
    //Classe Callout_SerialNumber
    static testMethod void testTriggerODS_CASE_06() {
        
        Account acc = [select id
                        from Account
                        where name=:accInstName];
        
        Asset imp   = [select id, Name, AccountId
                        from Asset
                        limit 1];
        
        //Recupero un articolo
        Product2 prd = [select Id,Name, ProductCode
                        From Product2
                        Where IsActive = true limit 1];

        Test.startTest();
        Test.setMock(WebServiceMock.class, new Mock_WebService());

        Mock_WebService.wsArtSerOneProdRes = true;
        
        //Valorizo il prodotto che il WS mi restituirà
        Mock_WebService.listProdWsSer.add(prd);
        
        // Creo un TKT
        VariabiliStatiche.runSerialNumberCC = false;
        Case tkt = TestMethod_Data.createCase();
        tkt.Z_Serial_Number_UM__c = 'sn';
        insert tkt;
        
        Test.stopTest();
    }
    
    //Callout ws articolo by seriale con risultati senza codice prodotto
    //Classe Callout_SerialNumber
    static testMethod void testTriggerODS_CASE_07() {
        
        Account acc = [select id
                        from Account
                        where name=:accInstName];
        
        Asset imp   = [select id, Name, AccountId
                        from Asset
                        limit 1];
        
        //Recupero un articolo
        Product2 prd = [select Id,Name, ProductCode
                        From Product2
                        Where IsActive = true limit 1];

        Test.startTest();
        Test.setMock(WebServiceMock.class, new Mock_WebService());

        Mock_WebService.wsArtMissProdCode = true;
        
        //Valorizo il prodotto che il WS mi restituirà
        Mock_WebService.listProdWsSer.add(prd);
        
        // Creo un TKT
        VariabiliStatiche.runSerialNumberCC = false;
        Case tkt = TestMethod_Data.createCase();
        tkt.Z_Serial_Number_UM__c = 'sn';
        insert tkt;
        
        Test.stopTest();
    }
    
    public static String accInstName    = 'cliente installatore';
    public static String accFinName     = 'cliente finale';
    
    @testSetup
    static void generateData(){
        
        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;
        
        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;
        
        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
        
        TestMethod_Data.createCampaignCustomSetting();
        
        //TestMethod_Data.createIncidenze(); 
        
        //Creazione cliente installatore
        Account accInst = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        accInst.Name                    = accInstName;
        accInst.Z_Macrocategoria_BT__c  = Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accInst.Z_MacroCat__c           = Cost.MACROCAT_IQ;
        accInst.Z_Categoria_BT__c       = '100 - INSTALLATORI GENERICI';
        accInst.Z_Stato_Fatt__c         = true;
        accInst.Z_Partita_IVA__c        = 'IT01440980124';
        accInst.Z_Codice_Fiscale__c     = 'GUOTTG55C13I312H';
        insert accInst;
        
        //Creazione cliente finale
        Account accFin = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        accFin.Name                     = accFinName;
        accFin.Z_Macrocategoria_BT__c   = 'CFI - CLIENTE FINALE';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accFin.Z_MacroCat__c            = Cost.MACROCAT_CFI;
        accFin.Z_Categoria_BT__c        = 'CFI - CLIENTE FINALE';
        accFin.Z_Stato_Fatt__c          = false;
        accFin.Z_Partita_IVA__c         = '';
        accFin.Z_Codice_Fiscale__c      = 'GUOTTG55C13I312H';
        insert accFin;  

        // Inserisco un Impianto senza Contratto
        Asset imp = TestMethod_Data.createImpiantoNOContratto(accInst, accFin);         
        insert imp;
        
        //Creazione account NON a CRM
        Account accNoCRM                = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        accNoCRM.Z_Macrocategoria__c    = Cost.MACROCAT_CFI;
        accNoCRM.Name                   = 'acc Non a CRM';
        
        //Creazione account Bticino
        Account accBT   = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        accBT.Name      = 'acc BT';
        insert new List<Account>{accNoCRM, accBT};
        WFCAFGUtilities.stop = false;
        
        //Imposto l'id cliente dell'installatore generico e del cliente BT
        accNoCRM.Z_IDCliente__c     = Cost.CLINONACRM;
        accBT.Z_IdCliente__c        = Cost.IDClienteBT;
        update new List<Account>{accNoCRM, accBT};
        
        PRG_RecordTypeID__c prgRT = TestMethod_Data.createPRGRecTypeId();
        insert prgRT;
        
        //Creazione Prodotto
        List<Product2> listPrd = new List<Product2>();
        String prodCode;
        Product2 prd;
        for(integer i=0;i<3;i++){
            prodCode = String.valueof((Math.random()*10000000));
            prd = TestMethod_Data.createProdotto('prod name', prodCode, true);
            listPrd.add(prd);
        }
        insert listPrd;
        
        //Aggiunta prodotto a listino STD ed RR
        Id stdPBId = Test.getStandardPricebookId();
        List<PricebookEntry> listPBE = new List<PricebookEntry>();
        //for(Product2 pr: listPrd)
        //    listPBE.add(TestMethod_Data.createPricebookEntry(new Pricebook2(Id=stdPbId), pr));
        //insert listPBE;
        
        //Creazione listino RR
        Pricebook2 pbRR = TestMethod_Data.createPricebook(Cost.LISTINO_RR);
        insert pbRR;
        
        listPBE.clear();
        for(Product2 pr: listPrd)
            listPBE.add(TestMethod_Data.createPricebookEntry(pbRR, pr));
        insert listPBE;
        
        //Creazione estensione listino
        List<String> listPBNames = new List<String>{Cost.Listino_RR};
        
        List<Z_Listino__c> listExt = new List<Z_Listino__c>();
        List<Pricebook2> listPb = new List<Pricebook2>{pbRR};

        for(Pricebook2 pb: listPb)
            listExt.add(TestMethod_Data.createListinoEstensione(pb));
        insert listExt;
        //

        //Creazione custom setting
        Casi__c casiCS = TestMethod_Data.createCasiCustomSetting();
        
        //Valorizzazione oggetto per chiusura tkt
        String subjTkt = 'subj';
        casiCS.TktOggUMAssOnSiteFG__c   = subjTkt;
        casiCS.TktOggUMContratti__c     = subjTkt;
        casiCS.TktOggUMAssTec__c        = subjTkt;
        casiCS.TktOggUMExchange__c      = subjTkt;
        casiCS.TktOggUMIntVerTec__c     = subjTkt;
        casiCS.TktOggUMMesInFun__c      = subjTkt;
        casiCS.TktOggUMRipar__c         = subjTkt;
        casiCS.TktOggUMSostFG__c        = subjTkt;
        casiCS.TktOggUMVisManPrev__c    = subjTkt;
        casiCS.TktOggMHIntervCAT__c     = subjTkt;
        casiCS.TktOggUMAssistSiteGar__c = subjTkt;
        casiCS.TktOggSTTerz__c          = subjTkt;
        casiCS.TktOggMHEstGar__c        = subjTkt;
        
        insert casiCS;
    }
}