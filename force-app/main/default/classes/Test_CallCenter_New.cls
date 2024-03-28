@isTest(seealldata=true)
private class Test_CallCenter_New{

    /*---------------------------------------------------------------------------------*/    
    // TEST METHOD della classe: Cases_BestSeller 
    // A.Franzini - 14.01.2014
    /*---------------------------------------------------------------------------------*/    
    static testMethod void Case_BestSeller_Test() 
    {
        // [1] - Imposto i parametri e invoco il metodo per inviare la mail
        Case_BestSeller bs = new Case_BestSeller();
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        email.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6>mail@libero.it<7>NOME<8>COGN<9>ESIGENZA<10>1111<11>2<12>A<13><stop>';
        email.fromAddress = 'PIPPO@PLUTO.COM';
        email.subject = 'BestSeller_HelpDesk';

        // Allego un file di testo
        List<Messaging.InboundEmail.TextAttachment> objList = new List<Messaging.InboundEmail.TextAttachment>();        
        Messaging.InboundEmail.TextAttachment obj = new Messaging.InboundEmail.TextAttachment();
        obj.body = 'test';
        obj.fileName = 'test.txt';
        obj.mimeTypeSubType = 'text';
        obj.charset = 'utf-8';
        objList.add(obj);
        email.textAttachments = objList;
        
        // Invio la mail [1]
        bs.handleInboundEmail(email, env);  
               
        // [2] - Imposto i parametri e invoco il metodo per inviare la mail
        Case_BestSeller bs2 = new Case_BestSeller();
        Messaging.InboundEmail email2 = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env2 = new Messaging.InboundEnvelope();
        email2.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6>mail@libero.it<7>NOME<8>COGN<9>ESIGENZA<10>1111<11>2<12>A<13><stop>';
        email2.fromAddress = 'PIPPO@PLUTO.COM';
        email2.subject = 'BestSeller_doc'; 

        // Allego un file di testo
        List<Messaging.InboundEmail.TextAttachment> objList2 = new List<Messaging.InboundEmail.TextAttachment>();        
        Messaging.InboundEmail.TextAttachment obj2 = new Messaging.InboundEmail.TextAttachment();
        obj2.body = 'test';
        obj2.fileName = 'test.txt';
        obj2.mimeTypeSubType = 'text';
        obj2.charset = 'utf-8';
        objList2.add(obj2);
        email2.textAttachments = objList2;
        
        // Invio la mail [2]
        bs2.handleInboundEmail(email2, env2); 
        
        // [3] - Imposto i parametri e invoco il metodo per inviare la mail
        Case_BestSeller bs3 = new Case_BestSeller();
        Messaging.InboundEmail email3 = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env3 = new Messaging.InboundEnvelope();
        email3.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6>mail@libero.it<7>NOME<8>COGN<9>ESIGENZA<10>Quadri<11>2<12>A<13><stop>';
        email3.fromAddress = 'PIPPO@PLUTO.COM';
        email3.subject = 'BestSeller_Prev'; 

        // Allego un file di testo
        List<Messaging.InboundEmail.TextAttachment> objList3 = new List<Messaging.InboundEmail.TextAttachment>();        
        Messaging.InboundEmail.TextAttachment obj3 = new Messaging.InboundEmail.TextAttachment();
        obj3.body = 'test';
        obj3.fileName = 'test.txt';
        obj3.mimeTypeSubType = 'text';
        obj3.charset = 'utf-8';
        objList3.add(obj3);
        email3.textAttachments = objList3;
        
        // Invio la mail [3]
        bs3.handleInboundEmail(email3, env3);
          
    }

    /*Dario Buitta 2023-09-20 Pulizia
    /*---------------------------------------------------------------------------------*/    
    // TEST METHOD della classe: Cases_VideoCit 
    // A.Franzini - 24.04.2013
    /*---------------------------------------------------------------------------------*/
    /*Dario Buitta 2023-09-20 Pulizia
    static testMethod void Cases_VideoCit_Test() 
    {
        // Imposto i parametri e invoco il metodo per inviare la mail
        Cases_VideoCit cvc = new Cases_VideoCit();
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        email.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6>mail@libero.it<7>NOME<8>COGN<9>ESIGENZA<10>1111<11>2<12>A<13><stop>';
        email.fromAddress = 'PIPPO@PLUTO.COM';              
        cvc.handleInboundEmail(email, env);     
    }
    
        
    /*---------------------------------------------------------------------------------*/    
    // TEST METHOD della classe: Cases_TVCC 
    // A.Franzini - ottobre 2013
    /*---------------------------------------------------------------------------------*/
    /*Dario Buitta 2023-09-20 Pulizia
    static testMethod void Cases_TVCC_Test() 
    {
        // Imposto i parametri e invoco il metodo per inviare la mail
        Cases_TVCC cvc = new Cases_TVCC();
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        email.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6>mail@libero.it<7>NOME<8>COGN<9>ESIGENZA<10>1111<11>2<12>A<13><stop>';
        email.fromAddress = 'PIPPO@PAPERINO.COM';              
        cvc.handleInboundEmail(email, env);     
    }
    */
    
    /*---------------------------------------------------------------------------------*/    
    // TEST METHOD della classe: Case_MhPro 
    // A.Franzini - 13.07.2012
    /*---------------------------------------------------------------------------------*/    
/*
    static testMethod void Case_MhPro_Test() 
    {   
        // Imposto i parametri e invoco il metodo per inviare la mail
        Case_MhPro cmh = new Case_MhPro();
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        email.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6>mail@libero.it<7>NOME<8>COGN<9>ESIGENZA<10><11>94213550<12><13>123456<stop>';
        email.fromAddress = 'PIPPO@PLUTO.COM';              
        cmh.handleInboundEmail(email, env);
        
        
        email.subject = 'MHPro_MHProKit';
        email.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6>mail@libero.it<7>NOME<8>COGN<9>ESIGENZA<10>Orario Specifico<11>94213550<12><13>123456<stop>';
        email.fromAddress = 'PIPPO@PLUTO.COM';              
        cmh.handleInboundEmail(email, env);
        
        email.subject = 'MHPro_Supporto';
        email.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6>mail@libero.it<7>NOME<8>COGN<9>ESIGENZA<10>Orario Specifico<11>94213550<12><13>123456<stop>';
        email.fromAddress = 'PIPPO@PLUTO.COM';              
        cmh.handleInboundEmail(email, env);
        
    }
*/
    //AlbertoF:27.03.2012
    static testMethod void RecallCaso_Test() {
    
        /* Test CLASSE:
         * RecallCaso
         *
         * CONDIZIONI:
         * Inserisco un tkt e richiamo i metodi della classe
         */   
          
        Case tkt = new Case(); 
        Account acc = TestMethod_Data.createAccount();                     
        tkt.Z_Utente_Finale_RagSoc__c = 'Rag_Soc';        
        tkt.AccountId = acc.Id;        
        tkt.Z_Caso_Servizio__c = 'Problema Prodotto';        
        tkt.Z_Caso_Oggetto__c = 'ZED BO Prevendita';        
        tkt.Status = 'Da Assegnare';
        //tkt.Z_FTCRetail__c = true;            
        insert tkt;        
    
        ApexPages.currentPage().getParameters().put('id', tkt.Id);  
        RecallCaso that = new RecallCaso(new ApexPages.StandardController(tkt)); 
        that.RecallCaso();
        that.backCaso();  
    }

    //AlbertoF:27.03.2012
    static testMethod void Allegati_AI_Test() {
    
        /* Test TRIGGER:
         * Allegati_AI
         *
         * CONDIZIONI:
         * Inserisco un tkt e gli allego un file
         */
         
        Case tkt = new Case(); 
        Account acc = TestMethod_Data.createAccount();                     
        tkt.Z_Utente_Finale_RagSoc__c = 'Rag_Soc';        
        tkt.AccountId = acc.Id;        
        tkt.Z_Caso_Servizio__c = 'Problema Prodotto';        
        tkt.Z_Caso_Oggetto__c = 'ZED BO Prevendita';        
        tkt.Status = 'Da Assegnare'; 
        //tkt.Z_FTCRetail__c = true;           
        insert tkt; 
        
        Attachment a = new Attachment();
        a.Name = 'Prova allegato';
        a.ParentId = tkt.Id;
        a.Body = [select Body from Attachment limit 1].Body;
        insert a;
    }
    
    //AlbertoF:05.04.2012
    static testMethod void Caso_AI_AU_NotificaPrevFtcRetail_Test() {
    
        /* Test TRIGGER:
         * Caso_AI_AU_NotificaPrevFtcRetail
         *
         * CONDIZIONI:
         * Inserisco un Account con il Nominativo appartenente alla campagna TOP GG
         * Inserisco l'Account nel TeamMember con il ruolo opportuno
         * Inserisco un tkt per quell'Account 
         * Forzo i parametri e modifico l'Account con i valori richiesti
         */
        
        // Creo un account ed il suo Nominativo 
        Account acc = TestMethod_Data.createAccount();
        acc.Z_Macrocategoria__c = cost.Macrocat_GG;
        // 12/01/2016	-	Rotatori	-	Modificato old field: Z_Macrocategoria__c	con Z_MacroCat__c
        acc.Z_MacroCat__c = cost.Macrocat_GG; 
        insert acc;
        
        //22/05/2017:ABorsani:sotituito per CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
        /* 
        Contact cc = new Contact();
        cc.AccountId = acc.Id;
        cc.Z_MacroCat__c = acc.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        cc.Z_Nominativo_Principale__c = true;
        cc.FirstName = 'PROVA';
        cc.LastName = 'NOMINATIVO';
        insert cc;
        */
        Contact cc = TestMethod_Data.creaContact(acc);
        insert cc;
        
        // Inserisco il nominativo dell'account nella campagna TOP GG
        Campaign c = new Campaign (Name = 'TOP GG',EndDate=date.today()+1,StartDate=date.today(),Z_Tipo_Promozione__c='10');
        insert c;
        
        CampaignMember cm = new CampaignMember();                 
        cm.CampaignId = c.Id;
        cm.ContactId = cc.Id;
        cm.Z_Selected__c = true;
        insert cm;

        /* 25/10/2012:ABorsani: commentato per rilascio
        // Inserisco l'Account nel TeamMember con il ruolo opportuno
        String profile = [Select Id, Name from Profile Where Name = 'Z_FTC_MKT'].Id;
        AccountTeamMember accTM = new AccountTeamMember();
        accTM.AccountId = acc.Id;
        accTM.TeamMemberRole = cost.FTC_RETAIL_ROLE;
        accTM.UserId = [select Id from User where ProfileId = :profile and isActive = true limit 1].Id;
        insert accTM;
        */
        // Inserisco un tkt per quell' Account      
        Case tkt = new Case();                   
        tkt.Z_Utente_Finale_RagSoc__c = 'Rag_Soc';        
        tkt.AccountId = acc.Id;
        tkt.Z_Caso_Servizio__c = 'Problema Prodotto';        
        tkt.Z_Caso_Oggetto__c = 'ZED BO Prevendita';        
        tkt.Status = 'Da Assegnare';            
        insert tkt; 
        
        VariabiliStatiche.runFatturazioneCC = false;
        WFCAFGUtilities.stop = false;
        VariabiliStatiche.runNotificaPrev = false;

        // Modifico il tkt con i parametri richiesti        
        tkt.Origin = '800 Preventivazione';       
        tkt.Z_Caso_Servizio__c = 'Preventivi Video';        
        tkt.Z_Caso_Oggetto__c = 'TVCC';        
        tkt.Status = 'Chiuso';
        tkt.Z_Valorizzazione__c = 10;
        try {    
            update tkt;
        } catch (Exception e) {            
            system.debug('ALB TEST - '+e);        
        }
    }
    
    /**
    * Metodo di Test
    * Classe:           MultiUploadController 
    * Percentuale:      98%
    * Autore:           Carmine Barbuto
    * Ultima modifica:  21/02/2011 
    **/
    static testMethod void EmailContent()
    {
        // Creo gli oggetti
        Account cliente = new Account();
        cliente.Name = 'BTicinoTest';
        cliente.BillingCity = 'VARESE';
        cliente.BillingStreet = 'Via Luigi Borri';
        cliente.BillingState = 'VA';
        cliente.BillingPostalCode = '21100';
        cliente.Phone = '000';
        
        cliente.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
        // 12/01/2016	-	Rotatori	-	Aggiunto Z_MacroCat__c
        cliente.Z_MacroCat__c	=	Cost.MACROCAT_GG;
        
        cliente.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';
        insert cliente;
        
        //22/05/2017:ABorsani:sostituito per CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
        /*Contact referente = new Contact();
        referente.Z_MacroCat__c = cliente.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        referente.LastName = 'Test';
        referente.Email = 'test@mail.test';
        referente.AccountId = cliente.Id;
        insert referente;
        */
        Contact referente = TestMethod_Data.creaContact(cliente);
        referente.Email = 'test@mail.test';
        insert referente;
        
        Case ticket = new Case();
        ticket.AccountId = cliente.Id;
        ticket.ContactId = referente.Id;
        ticket.Z_Utente_Finale_Fax__c = '000';
        insert ticket;
        ticket = [SELECT Id, CaseNumber FROM Case WHERE Id=:ticket.Id];
        
        // Impostazioni pagina per il passaggio dei parametri
        PageReference pageMulti = Page.multiUpload;
        Test.setCurrentPage(pageMulti);
        ApexPages.currentPage().getParameters().put('caseId', ticket.Id);
        
        // Istanzio la classe
        MultiUploadController that = new MultiUploadController();
        
        // Test metodi
        that.content.PathOnClient = 'test.txt';
        that.content.VersionData = Blob.valueOf('test');
        that.addContent();
        that.content.PathOnClient = 'test.txt';
        that.addContent();
        that.toRemove = ticket.CaseNumber + ' - test.txt';
        that.removeContent();
        that.backToCase();
    }
}