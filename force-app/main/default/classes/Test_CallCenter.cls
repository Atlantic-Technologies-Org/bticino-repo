/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an organization are executed whenever Apex code is deployed
 * to a production organization to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production organization. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the organization size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class Test_CallCenter {

    /*---------------------------------------------------------------------------------*/    
    // TEST METHOD del TRIGGER: Commenti_Caso_AI_Visualizza_Led
    // A.Franzini - 28.04.2011
    /*---------------------------------------------------------------------------------*/
    static testMethod void Commenti_Caso_AI_Visualizza_Led_Test()
    {
        // Inserisco un nuovo caso
        Case tkt = new Case();       
        Account acc = [select Id from Account where Name = 'BTICINO SPA' limit 1];       
        tkt.Z_Utente_Finale_RagSoc__c = 'UtenteFinale_XXX';
        tkt.AccountId = acc.Id;
        tkt.Z_Caso_Servizio__c = 'Problema Prodotto';
        tkt.Z_Caso_Oggetto__c = 'BO Prevendita';
        tkt.Status = 'In Carico';
        try {
            insert tkt;
        }catch(exception e) {} 
        
        // Inserisco un commento correlato
        CaseComment commento = new CaseComment();
        commento.CommentBody = 'Prova per Test';
        commento.ParentId = tkt.Id;
        insert commento;
   
    }
    
    /*---------------------------------------------------------------------------------*/    
    // TEST METHOD del TRIGGER: Caso_BI_BU_CostiTkt 
    // A.Franzini - 25.02.2011
    /*---------------------------------------------------------------------------------*/    
    static testMethod void Caso_BI_BU_CostiTkt_Test() 
    {
        // Inserisco un nuovo caso
        Case tkt = new Case();       
        Account acc = [select Id from Account where Name = 'BTICINO SPA' limit 1];       
        tkt.Z_Utente_Finale_RagSoc__c = 'UtenteFinale_XXX';
        tkt.AccountId = acc.Id;
        tkt.Z_Caso_Servizio__c = 'Problema Prodotto';
        tkt.Z_Caso_Oggetto__c = 'ZED BO Prevendita';
        tkt.Status = 'In Carico';
        try {
            insert tkt;
        }catch(exception e) {}  
        
        // Inserisco una Tariffa correlata
        Z_Caso_Costi__c Tariffa = new Z_Caso_Costi__c();
        Tariffa.Z_CostoTicket_Descrizione__c = 'Prova per Test';
        insert Tariffa;
        
        // Inserisco un Caso-Costo correlato
        Z_Caso_CostoOggetto__c CostoOgg = new Z_Caso_CostoOggetto__c();                              
        CostoOgg.Oggetto_Tkt__c = tkt.Id;
        CostoOgg.Costi_Ticket__c = Tariffa.Id;
        insert CostoOgg;
  
    }   
   
    /*---------------------------------------------------------------------------------*/    
    // TEST METHOD del TRIGGER: Caso_BI_BU_Controllo_Campi
    /*---------------------------------------------------------------------------------*/        
    static testMethod void Caso_BI_BU_Controllo_Campi() 
    {
        // Inserisco un caso 'In Carico'
        Case tkt = new Case();       
        Account acc = [select Id from Account where Name = 'BTICINO SPA' limit 1];       
        tkt.Z_Utente_Finale_RagSoc__c = 'UtenteFinale_XXX';
        tkt.AccountId = acc.Id;
        tkt.Z_Caso_Servizio__c = 'Problema Prodotto';
        tkt.Z_Caso_Oggetto__c = 'ZED BO Prevendita';
        tkt.Status = 'In Carico';
        Boolean verifyCheck = TriggerUtilities.isDisableForUser();
        Boolean verifyCheck1 = TriggerUtilities.isBypassTrigger;
        Boolean verifyCheck2 = TriggerUtilities.isDisableForUser();


        try {
            insert tkt;
        }catch(exception e) {} 
        
        // Inserisco un caso 'Da Assegnare'
        try {
            Case tkt2 = new Case();
            tkt2.Status = 'Da Assegnare';
            tkt2.Z_Utente_Finale_RagSoc__c = 'UtenteFinale_XXX';
            tkt2.AccountId = acc.Id;
            tkt2.Z_Caso_Servizio__c = 'Problema Prodotto';
            tkt2.Z_Caso_Oggetto__c = 'Problema Installativo';
            insert tkt2;
        }catch(exception e) {} 

        // Inserisco un caso con Cliente e Z_Utente_Finale_RagSoc__c nulli
        try {
            Case tkt3 = new Case();
            tkt3.Status = 'Da Assegnare';
            tkt3.Z_Utente_Finale_RagSoc__c = null;
            tkt3.AccountId = null;
            tkt3.Z_Caso_Servizio__c = 'Problema Prodotto';
            tkt3.Z_Caso_Oggetto__c = 'Problema Installativo';
            insert tkt3;
        }catch(exception e) {}
        
    }
    
    /*---------------------------------------------------------------------------------*/    
    // TEST METHOD del TRIGGER: Solleciti_AI
    /*---------------------------------------------------------------------------------*/        
    static testMethod void Solleciti_AI() 
    {     
        //10/07/2012:Aborsani: aggiornato metodo di test
        
        //Creo un cliente
        Account acc = TestMethod_Data.createAccount();
        acc.sede_invio_NC__c = true;
        acc.Z_Flag_SedeOmaggio__c = true;
        acc.sede_invio_extrasconto__c = true;
        insert acc;
        WFCAFGUtilities.stop = false;
        
        //Creo un tkt
        Case tkt = TestMethod_Data.createCase();
        tkt.AccountId = acc.Id;
        insert tkt;
        
        //Genero diversi solleciti
        List<Z_Sollecito__c> listSoll = new List<Z_Sollecito__c>();
        
        Z_Sollecito__c soll;
        for(integer i=0;i<2;i++){
            soll = new Z_Sollecito__c(Z_Id_Caso__c= tkt.Id,
                                    Testo_Sollecito__c = 'TESTO SOLLECITO');
        
            listSoll.add(soll);                     
        }           
         
        //08/10/2012:ABorsani: commentato per modifica logica trigger                            
        //try{
        //    //Inserisco i solleciti e gestisco l'eccezione
        //    // a causa dello stato del ticket
        //    insert listSoll;
        //    
        //}catch(Exception e ){}  
        
        WFCAFGUtilities.stop = false;
        
        //08/10/2012:ABorsani: commentato per modifica logica trigger
        //
        ////Aggiorno lo stato del ticket e inserisco nuovamente i solleciti
        //tkt.Status = Cost.Caso_Status_Assegn;
        //update tkt;
        //
        
        insert listSoll;
        
        /* 10/07/2012:ABorsani: commentata versione precedente    
        //Inserisco un caso
        Case tkt = new Case();
        Account acc = [select Id from Account where Name = 'BTICINO SPA' limit 1];       
        tkt.Z_Utente_Finale_RagSoc__c = 'UtenteFinale_XXX';
        tkt.AccountId = acc.Id;
        tkt.Z_Caso_Servizio__c = 'Problema Prodotto';
        tkt.Z_Caso_Oggetto__c = 'ZED BO Prevendita';
        tkt.Status = 'In Carico';
        tkt.Z_Caso_Sollecito__c = true;
        try {
            insert tkt;
        }catch(exception e) {}
         
        //Recupero l'ID del caso inserito e inserisco una riga nell'elenco correlato dei solleciti 
        Z_Sollecito__c  rigaSollecito = new Z_Sollecito__c();
        Case c = [select Id from Case where Z_Utente_Finale_RagSoc__c ='UtenteFinale_XXX' limit 1] ; 
        rigaSollecito.Z_Id_Caso__c = c.Id;
        rigaSollecito.Testo_Sollecito__c = 'TESTO SOLLECITO';
        try {
            insert rigaSollecito;
        }catch(exception e) {}
        */
        
        
     }

  
    
    /*---------------------------------------------------------------------------------*/    
    // TEST METHOD del TRIGGER: DocTecnica_MovimentiDoc
    // A.Franzini - 27.01.2011
    /*---------------------------------------------------------------------------------*/    
    static testMethod void DocTecnica_MovimentiDoc_Test() 
    {
        //Inserisco un caso
        Case tkt = new Case();
        Account acc = [select Id from Account where Name = 'BTICINO SPA' limit 1];       
        tkt.Z_Utente_Finale_RagSoc__c = 'UtenteFinale_XXX';
        tkt.AccountId = acc.Id;
        tkt.Z_Caso_Servizio__c = 'Problema Prodotto';
        tkt.Z_Caso_Oggetto__c = 'BO Prevendita';
        tkt.Status = 'In Carico';
        tkt.Z_Caso_Sollecito__c = true;
        //try {
            insert tkt;
        //}catch(exception e) {}
        
        // Inserisco un documento tecnico
        Z_DocTecnica__c docTecn = new Z_DocTecnica__c();
        docTecn.Name = 'Name';
        docTecn.Z_DocTecnica_Descrizione__c = 'Descr';
        //docTecn.Z_DocTecnica_CodMagazzino__c = 'ABC';
        insert docTecn;
        
        //docTecn.Z_DocTecnica_giacenza__c = 100;
        //docTecn.Z_DocTecnica_scarico__c = 10;
        //update docTecn;
        
        // Creo una documentazione Tecnica
        Z_Documentazione_Tecnica_Tkt__c docTecnTkt = new Z_Documentazione_Tecnica_Tkt__c();
        docTecnTkt.Z_DocTecnicaTkt_Quantita__c = 100;
        docTecnTkt.Z_Caso_DocTecTkt__c = tkt.Id;
        docTecnTkt.Z_DocTecnicaTkt_CodDoc__c = docTecn.Id;
        //try {
            insert docTecnTkt;
        //}catch(exception e) {}
        system.debug('ALB docTecnTkt: '+docTecnTkt);
        
        // Cancello la documentazione Tecnica
        delete docTecnTkt;
        undelete docTecnTkt;

    }
    
    /*---------------------------------------------------------------------------------*/    
    // TEST METHOD del TRIGGER: Account_AU_Sede_Principale - Account_AI_Deduplica
    // A.Franzini - 31.01.2011
    /*---------------------------------------------------------------------------------*/    
    static testMethod void Account_AU_Sede_Principale_Test() 
    {       
       /*
        // Inserisco un cliente
        Account cliente1 = new Account();
        cliente1.Name = 'BTicinoTest1';
        cliente1.BillingCity = 'VARESE';
        cliente1.BillingStreet = 'Via Luigi Borri';
        cliente1.BillingState = 'VA';
        cliente1.BillingPostalCode = '21100';
        cliente1.BillingCountry = 'IT';
        cliente1.Phone = '000';
        cliente1.Z_Posta_Elettronica__c = 'cli1@libero.it';
        cliente1.Z_Riferimento_Codifica__c = [select Id from Account where Name = 'BTICINO SPA' limit 1].Id;       
        cliente1.Z_Sede_Principale__c = true;
        cliente1.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
        // 12/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        cliente1.Z_MacroCat__c=Cost.MACROCAT_GG;
        
        cliente1.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';
        try {
            insert cliente1;
        }catch(exception e) {}
        
        // Inserisco un secondo cliente e poi lo modifico rendendolo uguale al primo
        Account cliente2 = new Account();
        cliente2.Name = 'BTicinoTest2';
        cliente2.BillingCity = 'VARESE';
        cliente2.BillingStreet = 'Viale Belforte';
        cliente2.BillingState = 'VA';
        cliente2.BillingPostalCode = '21100';
        cliente2.BillingCountry = 'IT';
        cliente2.Phone = '001';
        cliente2.Z_Posta_Elettronica__c = 'cli2@libero.it';
        cliente2.Z_Riferimento_Codifica__c = [select Id from Account where Name = 'BTICINO SPA' limit 1].Id;      
        cliente2.Z_Sede_Principale__c  = false;
        cliente2.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
        cliente2.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';
        try {
            insert cliente2;
        }catch(exception e) {}
        WFCAFGUtilities.stop = false; // Mi metto nel caso in cui le modifiche sui clienti non provengano dal WF
        Account acc = [select Id from Account where Name = 'BTicinoTest2' limit 1]; 
        acc.BillingStreet = 'Via Luigi Borri';
        acc.Phone = '000';
        acc.Z_Posta_Elettronica__c = 'cli1@libero.it';
        acc.Z_Sede_Principale__c  = true;
        acc.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
        // 12/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_GG;
        
        acc.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';
        update acc;
        
        // Cambio il Rif.Codifica
        acc.Z_Riferimento_Codifica__c = cliente1.id;
        update acc;

        // Cambio lo Stato Fatt
        acc.Z_Stato_Fatt__c = false;
        update acc;     
        
        // Lo forzo a sede principale
        acc.Z_Sede_Principale__c  = true;
        update acc;

        // Inserisco un altro cliente e poi gli modifico il Rif.Codifica e l'ID Cliente con Flag di Sede Principale alzato
        Account cliente3 = new Account();
        cliente3.Name = 'BTicinoTest3';
        cliente3.BillingCity = 'VARESE';
        cliente3.BillingStreet = 'Piazza Montegrappa';
        cliente3.BillingState = 'VA';
        cliente3.BillingPostalCode = '21100';
        cliente3.BillingCountry = 'IT';
        cliente3.Phone = '003';
        cliente3.Z_Posta_Elettronica__c = 'cli3@libero.it';     
        cliente3.Z_Sede_Principale__c = true;
        cliente3.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
        // 12/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        cliente3.Z_MacroCat__c=Cost.MACROCAT_GG;
        
        cliente3.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';
        try {
            insert cliente3;
        }catch(exception e) {}
        WFCAFGUtilities.stop = false; // Mi metto nel caso in cui le modifiche sui clienti non provengano dal WF
        Account acc2 = [select Id from Account where Name = 'BTicinoTest3' limit 1]; 
        acc2.Z_Riferimento_Codifica__c = [select Id from Account where Name = 'BTicinoTest2' limit 1].Id; 
        acc2.Z_Sede_Principale__c  = true;
        acc2.Z_IDCliente__c = '1234567-001';
        try {
            update acc2; 
        }catch(exception e) {}
        
        // Inserisco un altro cliente e poi gli modifico il Rif.Codifica e l'ID Cliente con Flag di Sede Principale abbassato
        Account cliente4 = new Account();
        cliente4.Name = 'BTicinoTest4';
        cliente4.BillingCity = 'VARESE';
        cliente4.BillingStreet = 'Viale Aguggiari';
        cliente4.BillingState = 'VA';
        cliente4.BillingPostalCode = '21100';
        cliente4.BillingCountry = 'IT';
        cliente4.Phone = '004';
        cliente4.Z_Posta_Elettronica__c = 'cli4@libero.it';      
        cliente4.Z_Sede_Principale__c = false;
        cliente4.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
        // 12/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        cliente4.Z_MacroCat__c=Cost.MACROCAT_GG;
        
        cliente4.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';
        try {
            insert cliente4;
        }catch(exception e) {}
        WFCAFGUtilities.stop = false; // Mi metto nel caso in cui le modifiche sui clienti non provengano dal WF
        Account acc3 = [select Id from Account where Name = 'BTicinoTest4' limit 1]; 
        acc3.Z_Riferimento_Codifica__c = [select Id from Account where Name = 'BTicinoTest2' limit 1].Id; 
        acc3.Z_Sede_Principale__c  = false;
        acc3.Z_IDCliente__c = '1234987-001';
        try {
            update acc3; 
        }catch(exception e) {}

        // Inserisco un altro cliente e gli modifico il BillingState con Flag di Sede Principale alzato
        Account cliente5 = new Account();
        cliente5.Name = 'BTicinoTest5';
        cliente5.BillingCity = 'VARESE';
        cliente5.BillingStreet = 'Via Non so';
        cliente5.BillingState = 'VA';
        cliente5.BillingPostalCode = '21100';
        cliente5.BillingCountry = 'IT';
        cliente5.Phone = '005';
        cliente5.Z_Posta_Elettronica__c = 'cli5@libero.it';      
        cliente5.Z_Sede_Principale__c = false;
        cliente5.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
        // 12/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        cliente5.Z_MacroCat__c=Cost.MACROCAT_GG;
        
        cliente5.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';
        try {
            insert cliente5;
        }catch(exception e) {}
        WFCAFGUtilities.stop = false; // Mi metto nel caso in cui le modifiche sui clienti non provengano dal WF
        Account acc4 = [select Id from Account where Name = 'BTicinoTest5' limit 1]; 
        acc4.Z_Riferimento_Codifica__c = [select Id from Account where Name = 'BTicinoTest2' limit 1].Id; 
        acc4.Z_Sede_Principale__c  = false;
        acc4.Z_IDCliente__c = '1234987-001';
        acc4.BillingState = 'MI';
        acc4.BillingCountry = 'IT';
        acc4.BillingStreet = 'Via Booo';
        acc4.BillingCity = 'RHO';
        acc4.BillingPostalCode = '20017';
        try {
            update acc4; 
        }catch(exception e) {}
        */
    }
    
    /*--------------------------------------------------------------------------------------------------*/
    // TEST METHOD del TRIGGER: MarchioAccount_AI_AU_AD_AUD_Aggiorna_Macrocategoria_Cliente
    // A.Franzini - 01.02.2011
    /*--------------------------------------------------------------------------------------------------*/
    static testMethod void MarchioAccount_AI_AU_AD_AUD_Aggiorna_Macrocategoria_Cliente_Test()
    {
        Z_Nazione__c nazione = new Z_Nazione__c();
        nazione.Z_Codice__c = 'IT'; 
        insert nazione;
        
        Account acc = new Account();
        acc.Z_Stato_Fatt__c = true;
        acc.Name = 'Acc test';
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
        acc.Z_Descrizione_Nazione__c = nazione.Id;
        acc.Z_Macrocategoria__c='ST';
        acc.Z_Da_Prospect__c = true;
        acc.Z_Codice_Servizi__c = 'Test';
        acc.Z_MacroArea__c ='M1';
        insert acc;
        
        /* 03/04/2013:ABorsani: commentato per mancanza dati riga 478
        // Cancello un Marchio legato ad un Account
        Z_Marchio_Account__c marchioAcc1 = [Select Id, Z_Id_Account__c, Z_Id_Lead__c from Z_Marchio_Account__c 
                                           where Z_Id_Account__c != null and Z_Id_Lead__c = null limit 1];        
        try {
            delete marchioAcc1;
        }catch(exception e) {} 
        
        // Cancello un Marchio legato ad un Account avente la Macrocategoria GG
        Z_Marchio_Account__c marchioAcc2 = [Select Id, Z_Id_Account__c, Z_Id_Lead__c from Z_Marchio_Account__c 
                                           where Z_Id_Account__c != null and Z_Id_Lead__c = null limit 1];
        marchioAcc2.Z_Macrocategoria__c = 'GG - GROSSISTI';
        update marchioAcc2;
        try {
            delete marchioAcc2;
        }catch(exception e) {}
        
        // Cancello un Marchio legato ad un Prospect  
        Z_Marchio_Account__c marchioAcc3 = [Select Id, Z_Id_Account__c, Z_Id_Lead__c from Z_Marchio_Account__c 
                                            where Z_Id_Account__c = null and Z_Id_Lead__c != null limit 1];
        try {
            delete marchioAcc3;
        }catch(exception e) {} 
        
        // Cancello un Marchio legato ad un Prospect avente la Macrocategoria GG
        Z_Marchio_Account__c marchioAcc4 = [Select Id, Z_Id_Account__c, Z_Id_Lead__c from Z_Marchio_Account__c 
                                            where Z_Id_Account__c = null and Z_Id_Lead__c != null limit 1];
        marchioAcc4.Z_Macrocategoria__c = 'GG - GROSSISTI';
        update marchioAcc4; 
        try {
            delete marchioAcc4;
        }catch(exception e) {} 
        
        */
    }

    /*--------------------------------------------------------------------------------------------------*/
    // TEST METHOD del TRIGGER: Caso_BD_NoDelete
    // A.Franzini - 19.04.2011
    /*--------------------------------------------------------------------------------------------------*/
    static testMethod void Caso_BD_NoDelete_Test()
    {
        // Inserisco un caso
        Case tkt = new Case();
        Account acc = [select Id from Account where Name = 'BTICINO SPA' limit 1];       
        tkt.Z_Utente_Finale_RagSoc__c = 'UtenteFinale_XXX';
        tkt.AccountId = acc.Id;
        tkt.Z_Caso_Servizio__c = 'Problema Prodotto';
        tkt.Z_Caso_Oggetto__c = 'ZED BO Prevendita';
        tkt.Status = 'In Carico';
        tkt.Z_Caso_Sollecito__c = true;
        try {
            insert tkt;
        }catch(exception e) {}

        // Provo a cancellare il caso entrando come un utente che abbia il profilo Z_STC_FO
        Profile p = [Select Id, Name from Profile Where Name = 'Z_STC_FO' limit 1];   
        User u1 = [Select Id from User Where ProfileId = :p.Id and IsActive = true limit 1];    
        System.RunAs(u1){
            try{
                Delete tkt;
            }catch(exception e) {}     
        }
    }
    
    /*---------------------------------------------------------------------------------*/    
    // TEST METHOD della classe: SelezioneDocTicket
    // A.Franzini - 03.02.2011
    /*---------------------------------------------------------------------------------*/    
    static testMethod void SelezioneDocTicket_Test() 
    {       
        // Seleziono un Ticket e recupero la pagina di quel ticket
        Case tkt = new Case();       
        Account acc = [select Id from Account where Name = 'BTICINO SPA' limit 1];       
        tkt.Z_Utente_Finale_RagSoc__c = 'Utente di Test';
        tkt.AccountId = acc.Id;
        tkt.Z_Caso_Servizio__c = 'Problema Prodotto';
        tkt.Z_Caso_Oggetto__c = 'ZED BO Prevendita';       
        tkt.Status = 'In carico';
        tkt.Z_Gestione_Doc__c = null;
        try {
            insert tkt;
        }catch(exception e) {}
 
        system.debug('$$$ ID: '+tkt.id);
        
        PageReference pageRef = Page.LockCase;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('idCase',tkt.Id);
        SelezioneDocTicket that = new SelezioneDocTicket();
        
        Z_DocTecnica__c docTecn = new Z_DocTecnica__c();
        docTecn.Name = 'Name';
        docTecn.Z_DocTecnica_Descrizione__c = 'Descr';
        //docTecn.Z_DocTecnica_CodMagazzino__c = 'ABC';
        insert docTecn;
        
        docTecn.Z_DocTecnica_Seleziona__c = true;
        update docTecn;        
        that.findDoc();
        that.save();
        that.cancel();
        //that.UpdateQtaDoc(docTecn.Id,2);
        that.saveOther();
    }
    
    /*---------------------------------------------------------------------------------*/    
    // TEST METHOD della classe: Case_Btprof_Btscuola_Btweb
    // A.Franzini - 03.02.2011
    /*---------------------------------------------------------------------------------*/    
    /*
    static testMethod void Case_Btprof_Btscuola_Btweb_Test() 
    {   
        // Imposto i parametri e invoco il metodo per inviare la mail
        Case_Btprof_Btscuola_Btweb cbbb = new Case_Btprof_Btscuola_Btweb();
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        email.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6>mail@libero.it<7>NOME<8>COGN<9>ESIGENZA<stop>';
        email.fromAddress = 'PIPPO@PLUTO.COM';              
        cbbb.handleInboundEmail(email, env);
    } 
    */
    /*---------------------------------------------------------------------------------*/    
    // TEST METHOD della classe: Cases_BtProf_Att_Del_Reg
    // A.Franzini - 04.02.2011
    /*---------------------------------------------------------------------------------*/
    /*Dario Buitta 2023-09-20 Pulizia
    static testMethod void Cases_BtProf_Att_Del_Reg_Test() 
    {   
        // Imposto i parametri con subject diversi e invoco il metodo per inviare la mail
        Cases_BtProf_Att_Del_Reg cbadr1 = new Cases_BtProf_Att_Del_Reg();   
        Messaging.InboundEmail email1 = new Messaging.InboundEmail();        
        Messaging.InboundEnvelope env1 = new Messaging.InboundEnvelope();   
        email1.plainTextBody = '123456 --- mail@libero.it --- 100';            
        email1.fromAddress = 'PIPPO@PLUTO.COM'; 
        email1.subject = 'btprof_att';                      
        cbadr1.handleInboundEmail(email1, env1);
        
        Cases_BtProf_Att_Del_Reg cbadr2 = new Cases_BtProf_Att_Del_Reg();
        Messaging.InboundEmail email2 = new Messaging.InboundEmail();        
        Messaging.InboundEnvelope env2 = new Messaging.InboundEnvelope();        
        email2.plainTextBody = '123456 --- mail@libero.it --- 100';         
        email2.fromAddress = 'PIPPO@PLUTO.COM';         
        email2.subject = 'btprof_del'; 
        cbadr2.handleInboundEmail(email2, env2);

        Cases_BtProf_Att_Del_Reg cbadr3 = new Cases_BtProf_Att_Del_Reg();
        Messaging.InboundEmail email3 = new Messaging.InboundEmail();        
        Messaging.InboundEnvelope env3 = new Messaging.InboundEnvelope();        
        email3.plainTextBody = '123456 --- mail@libero.it --- 100';         
        email3.fromAddress = 'PIPPO@PLUTO.COM';         
        email3.subject = 'btprof_reg';
        cbadr3.handleInboundEmail(email3, env3);
        
        Cases_BtProf_Att_Del_Reg cbadr4 = new Cases_BtProf_Att_Del_Reg();
        Messaging.InboundEmail email4 = new Messaging.InboundEmail();        
        Messaging.InboundEnvelope env4 = new Messaging.InboundEnvelope();        
        email4.plainTextBody = '123456 --- mail@libero.it --- 100';         
        email4.fromAddress = 'PIPPO@PLUTO.COM';
        email4.subject = 'btprof_stc';
        cbadr4.handleInboundEmail(email4, env4);
    }
    
    
    
    /*---------------------------------------------------------------------------------*/    
    // TEST METHOD della classe: LockTicket
    /*---------------------------------------------------------------------------------*/    
    static testMethod void LockTicket_Test() 
    {       
        // Creo un ticket e con lo stato 'Da Assegnare'       
        Case tkt = new Case();       
        Account acc = [select Id from Account where Name = 'BTICINO SPA' limit 1];       
        tkt.Z_Utente_Finale_RagSoc__c = 'UtenteFinale_XXX';
        tkt.AccountId = acc.Id;
        tkt.Z_Caso_Servizio__c = 'Problema Prodotto';
        tkt.Z_Caso_Oggetto__c = 'Gestione contratti';
        tkt.Status = 'Da Assegnare';
        tkt.Z_Valorizzazione__c = 1;
        tkt.Z_Caso_Famiglia__c = 'CIVILE';
        tkt.Z_Caso_Sistema__c = 'RTA';
        tkt.Z_Categorizzazione__c = '	Problema prd';
        tkt.Z_Tipologia__c = 'Problema sul prodotto (guasto)';
        tkt.CheckChiudiCaso__c = true;
        try {
            insert tkt;
        }catch(exception e) {}
        
        // Recupero la pagina di quel ticket
        PageReference pageRef = Page.LockCase;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('id',tkt.Id);        
        
        // Recupero il controller alla classe per quel ticket
        ApexPages.StandardController sc1 = new ApexPages.standardController(tkt);           
        LockTicket controller1 = new LockTicket(sc1);
        
        // Eseguo i metodi seguenti
        controller1.Lock();
        controller1.ChiudiCaso();
        controller1.FollowUpCaso();
        
        // Modifico lo stato al ticket e ne recupero il controller della classe
        tkt.Status = 'In Carico';
        tkt.Z_Caso_Oggetto__c = 'Gestione contratti';
        tkt.OwnerId = UserInfo.getUserId();
        try {
            update tkt;
        }catch(exception e) {}
        ApexPages.StandardController sc2 = new ApexPages.standardController(tkt);
        System.debug('Stato tkt ----> ' + tkt.Status);
        LockTicket controller2 = new LockTicket(sc2);

        // Eseguo il metodo seguente
        controller2.AssegnaCoda();
    }
    
   
    /*---------------------------------------------------------------------------------*/    
    // TEST METHOD della classe: ClonaCaso
    // A.Franzini - 04.02.2011
    /*---------------------------------------------------------------------------------*/    
    static testMethod void ClonaCaso_Test() 
    {   
        Case tkt = new Case();
        Account acc = [select Id from Account where Name = 'BTICINO SPA' limit 1];       
        tkt.Z_Utente_Finale_RagSoc__c = 'Rag_Soc';
        tkt.AccountId = acc.Id;
        tkt.Z_Caso_Servizio__c = 'Problema Prodotto';
        tkt.Z_Caso_Oggetto__c = 'ZED BO Prevendita';
        tkt.Status = 'Da Assegnare';
        tkt.Z_Caso_Famiglia__c = 'CIVILE';
        tkt.Z_Caso_Sistema__c = 'RTA';
        tkt.Documentazione__c = 'AD-ITCM17DFG;AD-ITAIR/17C';
        try {
            insert tkt;
        }catch(exception e) {}

        Case tktClone = tkt.clone();
        try{           
            ApexPages.currentPage().getParameters().put('id', tkt.Id);  
            ClonaCaso that = new ClonaCaso(new ApexPages.StandardController(tkt));                    
            that.clonazione();                    
            that.backCaso();
            ClonaCaso.aggiuntaDocumentazioneTecncicaTkt(tkt, tktClone);
            ClonaCaso.updateCase(tkt.Id, 'AD-ITAIR/17C');
            Case testCase = ClonaCaso.getRecord(tkt.Id);
        }catch(Exception e){
            
        }
    }   
       
    
    //15/07/2011:ABorsani: creato metodo di test
    static testMethod void OutboundCalls()
    {
        //Creazione account
        Account acc= TestMethod_Data.createAccount();
        acc.Phone ='12345';
        acc.sede_invio_NC__c = true;
        acc.Z_Flag_SedeOmaggio__c = true;
        acc.sede_invio_extrasconto__c = true;
        insert acc;
        
        //Creazione caso
        Case c = TestMethod_Data.createCase();
        c.AccountId = acc.Id;
        insert c;
        
        //Richiamo la pagina OutboundCalls
        OutboundCalls oc = new OutboundCalls(new ApexPages.StandardController(c));
        oc.DoOutboundCall();
    }
    
    //20/09/2011:ABorsani:spostato metodo di test
    static testMethod void Test_CtiTicketCreation(){
        
        /*Account acc = new Account();
        acc.Name='test';
        acc.BillingCity='Milano';
        acc.BillingStreet='Viale Sarca 223';
        acc.BillingCountry='IT';
        acc.BillingState='MI';
        acc.BillingPostalCode='20126';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
        // 12/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_GG;
        
        acc.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';*/
        
        //Ramona: modificata creazione - 01/08/2016
        Z_CAP__c cap    = TestMethod_Data.createCAP();
        insert cap;
        
        /*Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;
        
        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;*/
                
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        acc.sede_invio_NC__c = true;
        acc.Z_Flag_SedeOmaggio__c = true;
        acc.sede_invio_extrasconto__c = true;
        insert acc;
        
        acc.Z_Codice_Servizi__c = '$$$$$';
        update acc;
        
        PageReference pageRef = new PageReference('/apex/ctiTicketCreation');
        Test.setCurrentPage(pageRef); 
        CtiTicketCreation controller = new CtiTicketCreation(new ApexPages.StandardController(new Case()));
        controller.redirect();
        
        pageRef = new PageReference('/apex/ctiTicketCreation?codServizi='+acc.Z_Codice_Servizi__c);
        Test.setCurrentPage(pageRef); 
        controller = new CtiTicketCreation(new ApexPages.StandardController(new Case()));
        controller.redirect();
    }
    
    static testMethod void Case_BI_BU_Cappario(){
        
        //Creo il CAP 00000
        Z_Cap__c cap = new Z_Cap__c(Name='00000',Z_Provincia__c='MI',
                                    Z_Localit__c = 'myCity',Z_Nazione__c='IT');
        insert cap;
        
        //Cancello il cap
        delete cap;
        
        Case caso = TestMethod_Data.createCase();
        caso.Z_Caso_Oggetto__c =Cost.tktOgg_RichiestaInt;
        caso.AccountId = null;
        
        //Nessun campo obbligatorio indicato
        try{
            insert caso;
        }catch(Exception e){}
        
        //Specifico l'indirizzo
        try{
            caso.Z_Utente_Finale_Indirizzo__c = 'my address';
            insert caso;
        }catch(Exception e){}
        
        //Specifico la località
        try{
            caso.Z_Utente_Finale_Localita__c = cap.Z_Localit__c;
            insert caso;
        }catch(Exception e){}
        
        //Specifico il cap
        try{
            caso.Z_Utente_Finale_Cap__c = cap.Name;
            insert caso;
        }catch(Exception e){}
        
        //Specifico la provincia
        try{
            caso.Z_Utente_Finale_Provincia__c = cap.Z_Provincia__c;
            insert caso;
        }catch(Exception e){}
        
        undelete cap;
        
        //Imposto una provincia errata
        caso.Z_Utente_Finale_Provincia__c = 'AA';
        try{
            insert caso;
        }catch(Exception e){}

    }

    //22/09/2011:ABorsani: creato metodo
    /**
    *   Il metodo testa il trigger Caso_BU_CampagnaPromo e la classe ContactOnCampaign
    *   10/04/2012:ABorsani: sono testati anche i seguenti trigger:
    *   1) Event_AI_SendEmail
    *   2) Caso_AI_AU_CreaEventoCAT
    *   3) Casi_Handler, metodo SendMyHomeProEmail
    **/
    /* static testMethod void Caso_BU_CampagnaPromo_ContactOnCampaign(){
        
        //Creo una campagna di promozione
        Campaign camp = TestMethod_Data.createCampaign();
        camp.IsActive = true;
        camp.Type = Cost.CampType_PROMO;
        insert camp;
        
        //Creazione cliente e impostazione alcuni campi
        Account acc = TestMethod_Data.createAccount();
        acc.Z_Region__c='01';
        insert acc;
        WFCAFGUtilities.stop = false;
        
        //Creazione contatto
        Contact con = TestMethod_Data.creaContact();
        con.Z_MacroCat__c = acc.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        con.AccountId = acc.Id;
        insert con;
        WFCAFGUtilities.stop = false;
        
        //Aggiungo il contatto alla campagna
        CampaignMember cm = TestMethod_Data.createCampaignMember();
        cm.CampaignId = camp.Id;
        cm.ContactId = con.Id;
        insert cm;
        
        //Creo il CAP 00000
        Z_Cap__c cap = new Z_Cap__c(Name='00000',Z_Provincia__c='MI',
                                    Z_Localit__c = 'myCity',Z_Nazione__c='IT');
        insert cap;
        
        //Creazione altro cliente
        Account acc_new = TestMethod_Data.createAccount();
        acc_new.Name = 'acc Name 2';
        acc_new.Z_Region__c='01';
        acc_new.BillingStreet = 'street1';
        acc_new.BillingPostalCode = cap.name;
        acc_new.BillingCity = cap.Z_Localit__c;
        acc_new.BillingState = cap.Z_Provincia__c;
        acc_new.BillingCountry = cap.Z_Nazione__c;
        //definisco un CAT
        acc_new.Z_Categoria_BT__c='CAT - CENTRO ASSISTENZA TECNICA';
        acc_new.Z_Macrocategoria_BT__c='CAT - CENTRI ASSISTENZA TECNICA';
        // 12/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc_new.Z_MacroCat__c=Cost.MACROCAT_CAT;
        
        acc_new.Z_Macrocategoria__c = Cost.MACROCAT_CAT;
        insert acc_new;
        WFCAFGUtilities.stop = false;
        
        //Creo l'installatore con a cui associare il tkt
        Account accInst = TestMethod_Data.createAccount();
        accInst.Name = 'acc Name 3';
        accInst.Z_Region__c='01';
        accInst.BillingStreet = 'street2';
        accInst.BillingPostalCode = cap.name;
        accInst.BillingCity = cap.Z_Localit__c;
        accInst.BillingState = cap.Z_Provincia__c;
        accInst.BillingCountry = cap.Z_Nazione__c;
        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        accInst.Z_Macrocategoria_BT__c='IQ - INSTALLATORI/QUADRISTI';
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        accInst.Z_MacroCat__c=Cost.MACROCAT_IQ;
        
          
        accInst.Z_Macrocategoria__c = Cost.MACROCAT_IQ;
        insert accInst;
        WFCAFGUtilities.stop = false;
        
        //Creo l'utente CAT
        con = TestMethod_Data.creaContact();
        con.Z_MacroCat__c   =   acc_new.Z_MacroCat__c;  //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        con.AccountId = acc_new.Id;
        insert con;
        WFCAFGUtilities.stop = false;
        
        Id profId=Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;
        
        User testUser               = TestMethod_Data.createUser();
        testUser.ProfileId          = profId;
        testUser.Username           = 'test@newEvtCat.it';
        testUser.ContactId          = con.Id;
        testUser.Z_CAT_Titolare__c  = true;
        insert testUser;
        
        //Creazione del caso sul nuovo account
        Case caso = TestMethod_Data.createCase();
        caso.AccountId = acc_new.Id;
        insert caso;
        
        //Imposto il cap con i CAT
        cap.Z_CAT__c                = acc_new.Id;
        cap.Z_CATPhoneSupport__c    = acc_new.Id;
        update cap;
        
        //Test trigger Caso_AI_AU_CreaEventoCAT
        //Creo un tkt per l'evento CAT
        Case tktEvtCat = caso.clone(false);
        tktEvtCat.accountId = accInst.Id;
        tktEvtCat.Z_Caso_Oggetto__c = Cost.tktOgg_RichiestaInt;
        insert tktEvtCat;

        Test.startTest();
        
        //String macrocat = [select Z_Macrocategoria__c from Account where id= : acc_new.id].Z_Macrocategoria__c;
        //system.assert(macrocat==Cost.MACROCAT_CAT);
        
        //Test trigger Event_AI_SendEmail
        //Lo chiudo per generare un evento
        tktEvtCat.Status = Cost.Caso_Status_Chiuso;
        tktEvtCat.Z_Utente_Finale_Cap__c = cap.Name;
        update tktEvtCat;
        VariabiliStatiche.runTicketCreateEvtCAT = false;
        
        //10/04/2012:ABorsani:Inizio test classe Casi_Handler parte 2 di 3
        Casi_Handler.SendMyHomeProEmail(tktEvtCat.Id);
        //10/04/2012:ABorsani:Fine test classe Casi_Handler parte 2 di 3

        //Creo un tkt "Supporto su Intervento" già chiuso, clonando il tkt precedente
        tktEvtCat = tktEvtCat.clone(false);
        tktEvtCat.Z_Caso_Oggetto__c = Cost.tktOgg_SupportoApp;
        insert tktEvtCat;
        VariabiliStatiche.runTicketCreateEvtCAT = false;
        
        //Imposto sul caso un account in cui almeno un contatto è associato
        //ad una campagna promozione
        caso.AccountId = acc.Id;
        update caso;
        
        
        //29/07/2013:ABorsani:Inizio test classe Casi_Handler parte 3 di 3
        caso.Priority = null;
        caso.Z_Email_UteFin_2__c = 'test@email.com';
        update caso;
        Casi_Handler.ClienteNonReperibile(caso.Id);
        Casi_Handler.SendMyHomeProEmail(caso.Id);
        
        //Cancellazione ticket
        delete caso;
        Casi_Handler.SendMyHomeProEmail(caso.Id);
        //29/07/2013:ABorsani:Inizio test classe Casi_Handler parte 3 di 3
        
        Test.stopTest();
        
    }*/
    
    // AF-15.05.2013
    static testMethod void CASO_ContactOnCampaign(){

        //Creo il CAP 00000
        Z_Cap__c cap = new Z_Cap__c(Name='00000',Z_Provincia__c='MI',
                                    Z_Localit__c = 'myCity',Z_Nazione__c='IT');
        insert cap;

        //Creazione altro cliente
        Account acc_new = TestMethod_Data.createAccount();
        acc_new.Name = 'acc Name New';
        acc_new.Z_Region__c='01';
        acc_new.BillingStreet = 'street1';
        acc_new.BillingPostalCode = cap.name;
        acc_new.BillingCity = cap.Z_Localit__c;
        acc_new.BillingState = cap.Z_Provincia__c;
        acc_new.BillingCountry = cap.Z_Nazione__c;
        //definisco un CAT
        acc_new.Z_Categoria_BT__c='CAT - CENTRO ASSISTENZA TECNICA';
        acc_new.Z_Macrocategoria_BT__c='CAT - CENTRI ASSISTENZA TECNICA';
        acc_new.Z_Macrocategoria__c = Cost.MACROCAT_CAT;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc_new.Z_MacroCat__c=Cost.MACROCAT_CAT;
        
        insert acc_new;
        WFCAFGUtilities.stop = false;

        /*Dario Buitta 2023-09-22 Pulizia
        //Chiamo la pagina ContactOnCampaign per testarla
        PageReference pageRef = Page.Blocco_Modalita_Recupero;
        Test.setCurrentPage(pageRef);

        ContactOnCampaign coc= null;*/
        
        Case caso = TestMethod_Data.createCase();
        caso.AccountId = acc_new.Id;
        insert caso;

        /*Dario Buitta 2023-09-22 Pulizia
        //Testo la classe ContactOnCampaign
        coc= new ContactOnCampaign(new ApexPages.Standardcontroller(caso));
        coc= new ContactOnCampaign(new ApexPages.Standardcontroller(acc_new));
        coc= new ContactOnCampaign(new ApexPages.Standardcontroller(new Case()));
        
        try{
            coc= new ContactOnCampaign(null);   
        }catch(Exception e){}*/
        
        //Ripristino l'account precedente per aumentare la copertura del trigger
        caso.AccountId = acc_new.Id;
        update caso;
        
        //Rimuovo l'account dal caso
        caso.AccountId = null;
        caso.Z_Utente_Finale_RagSoc__c = 'cli finale';
        update caso;
                
    }
    
    //03/07/2012:ABorsani: creato metodo di test
    static testMethod void CASO_NotificaPrev(){
        
        //Creo l'account
        Account acc = TestMethod_Data.createAccount();
        acc.sede_invio_NC__c = true;
        acc.Z_Flag_SedeOmaggio__c = true;
        acc.sede_invio_extrasconto__c = true;
        insert acc;
        WFCAFGUtilities.stop = false;
        
        //Creo un ticket sull'account, specificando i campi
        //valutati dal trigger
        Case tkt = TestMethod_Data.createCase();
        tkt.AccountId           = acc.Id;
        tkt.Z_Valorizzazione__c = 800000;
        tkt.Z_Caso_Servizio__c  = Cost.ServPrevMH;
        tkt.Z_Caso_Oggetto__c  = 'my Subject';
        insert tkt;
        test.startTest();
        //Chiudo il tkt
        tkt.Status              = Cost.Caso_Status_Chiuso; 
        tkt.CheckChiudiCaso__c	= true;
        update tkt;
        VariabiliStatiche.runNotificaPrev = false;
        
        //Cambio il campo Servizio per aumentare la copertura
        tkt.Z_Caso_Servizio__c  = Cost.ServPrevQuadri;
        update tkt;
        VariabiliStatiche.runNotificaPrev = false;
        
        tkt.Z_Caso_Servizio__c  = Cost.ServPrevVideo;
        update tkt;
        VariabiliStatiche.runNotificaPrev = false;
        
        //Cambio la region dell'account su R09
        acc.Z_Region__c = '09';
        update acc;
        WFCAFGUtilities.stop = false;
        
        //Chiudo il tkt affinché sia simulato l'invio al RM
        tkt.Z_Caso_Servizio__c  = Cost.ServPrevVideo;
        tkt.Z_Caso_Oggetto__c   = Cost.OggPrevTVCC;
        update tkt;
        VariabiliStatiche.runNotificaPrev = false;
        test.stopTest();
    }
    
    /*
        10/04/2012:ABorsani commentata versione precedente
        static testMethod void Caso_BU_CampagnaPromo_ContactOnCampaign(){
        
        //Creo una campagna di promozione
        Campaign camp = TestMethod_Data.createCampaign();
        camp.IsActive = true;
        camp.Type = Cost.CampType_PROMO;
        insert camp;
        
        //Creazione cliente e impostazione alcuni campi
        Account acc = TestMethod_Data.createAccount();
        acc.Z_Region__c='01';
        insert acc;
        WFCAFGUtilities.stop = false;
        
        //Creazione contatto
        Contact con = TestMethod_Data.creaContact();
        con.AccountId = acc.Id;
        insert con;
        WFCAFGUtilities.stop = false;
        
        //Aggiungo il contatto alla campagna
        CampaignMember cm = TestMethod_Data.createCampaignMember();
        cm.CampaignId = camp.Id;
        cm.ContactId = con.Id;
        insert cm;
        
        //Creazione altro cliente
        Account acc_new = TestMethod_Data.createAccount();
        acc_new.Name = 'acc Name 2';
        acc_new.Z_Region__c='01';
        insert acc_new;
        WFCAFGUtilities.stop = false;
        
        //Creazione del caso sul nuovo account
        Case caso = TestMethod_Data.createCase();
        caso.AccountId = acc_new.Id;
        insert caso;
        
        
        
        Test.startTest();
        
        //Imposto sul caso un account in cui almeno un contatto è associato
        //ad una campagna promozione
        caso.AccountId = acc.Id;
        update caso;
        
        //Chiamo la pagina ContactOnCampaign per testarla
        PageReference pageRef = Page.Blocco_Modalita_Recupero;
        Test.setCurrentPage(pageRef);
        ContactOnCampaign coc= null;
        
        //Testo la classe ContactOnCampaign
        coc= new ContactOnCampaign(new ApexPages.Standardcontroller(caso));
        coc= new ContactOnCampaign(new ApexPages.Standardcontroller(acc));
        coc= new ContactOnCampaign(new ApexPages.Standardcontroller(new Case()));
        
        try{
            coc= new ContactOnCampaign(null);   
        }catch(Exception e){}
        
        //Ripristino l'account precedente per aumentare la copertura del trigger
        caso.AccountId = acc_new.Id;
        update caso;
        
        //Rimuovo l'account dal caso
        caso.AccountId = null;
        caso.Z_Utente_Finale_RagSoc__c = 'cli finale';
        update caso;
        
        Test.stopTest();
    }*/
}