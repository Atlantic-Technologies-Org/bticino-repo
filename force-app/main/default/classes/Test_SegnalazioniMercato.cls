@isTest
private class Test_SegnalazioniMercato {

    /* ********************************** *
     * Test delle CLASSI e dei TRIGGER 
     * delle Segnalazioni di Mercato
     * ********************************** */

    // A.Franzini: 08.04.2014
    static testMethod void testTriggerSEGNALAZ_01() {
    
        /* Test TRIGGER:
         * SegnalazioniMercato
         * SegnalazioneMercato_BI_Alza_Flag_MM
         * SegnalazioneMercato_BI_BU_Controllo_Installatore
         * SegnalazioneMercato_AU_AD_AUD_Calcola_Totale_MM
         */
    
        Test.startTest();
        
        // Inserisco una Micro Segnalazione 
        Z_Segnalazioni_Mercato__c sm = new Z_Segnalazioni_Mercato__c();
        sm.Z_SM_Stato__c = Cost.SM_STATO_ASSEGN_STC;
        sm.RecordTypeId = [select Id from RecordType where developerName = :Util_Segnalazioni.RECORD_TYPE_MM limit 1].Id;
        sm.Z_MM_RagSoc_UteFin__c = 'XXX';
        insert sm;
        
        // Cancello la SM
        delete sm;
        
        // Ripristino la SM
        undelete sm;
        
        
        // Ramona: 24/05/2016 - Inserisco una Segnalazione Preventivo (SP)
        WFCAFGUtilities.stop = false;
        //Creo il tkt
        Case tkt = TestMethod_Data.createCase();
        //Creazione custom setting
        Casi__c casiCS = TestMethod_Data.createCasiCustomSetting();
        insert casiCS;
        insert tkt;
        
        Z_Segnalazioni_Mercato__c sp = new Z_Segnalazioni_Mercato__c();
        sp.Z_SM_Stato__c = Cost.SM_STATO_ASSEGN_STC;
        sp.RecordTypeId = [select Id from RecordType where developerName = :Util_Segnalazioni.RECORD_TYPE_SP limit 1].Id;
        sp.Z_SP_NTicket__c = tkt.id;
        insert sp;
        
        // Cancello la SP
        delete sp;
        
        // Ripristino la SP
        undelete sp;
        
        Test.stopTest();
        //end Ramona
    } 

    static testMethod void testTriggerSEGNALAZ_02() {
    
        /* Test TRIGGER:
         * Soluzione_AI_AD_AUD_alza_flag_su_MM
         */

        Test.startTest();
        
        // Inserisco una Micro Segnalazione
        Z_Segnalazioni_Mercato__c sm = new Z_Segnalazioni_Mercato__c();
        sm.Z_SM_Stato__c = Cost.SM_STATO_ASSEGN_STC;
        sm.RecordTypeId = [select Id from RecordType where developerName = :Util_Segnalazioni.RECORD_TYPE_MM].Id;
        sm.Z_MM_RagSoc_UteFin__c = 'XXX';
        sm.Z_MM_InCarico__c ='YYY';
        insert sm;
        
        
        // Inserisco la Soluzione della Microsegnalazione
        Z_Soluzione_MM__c smm = new Z_Soluzione_MM__c();
        
        smm.Z_Microsegnalazione__c = sm.id;
        smm.Z_Soluzione_MM__c = 'Soluzione';
        
        try {
            insert smm;
        } catch (Exception e) {
            system.debug('BOB SMM - '+e);  
        }
        
        // Cancello la Soluzione della Microsegnalazione        
        delete smm; 
        
        Test.stopTest();
    } 

    // A.Franzini: 14.04.2014
    static testMethod void testClassiSEGNALAZ_01() {
    
        /* Test CLASSI:
         * creaMicroSegn
         */
    
        Test.startTest();
        
        // Inserisco una Segnalazione di Mercato senza prodotto
        Z_Segnalazioni_Mercato__c sm = new Z_Segnalazioni_Mercato__c();
        sm.Z_SM_Stato__c = Cost.SM_STATO_GESTIONE;
        sm.RecordTypeId = [select Id from RecordType where developerName = :Util_Segnalazioni.RECORD_TYPE_MM].Id;
        sm.Z_MM_RagSoc_UteFin__c = 'QWQW';
        sm.Z_MM_AssSM__c = true;
        insert sm; 
 
        PageReference pageRef = Page.creaMicroSegn;                    
        Test.setCurrentPage(pageRef);                    
        ApexPages.currentPage().getParameters().put('idSM', sm.Id);     
        creaMicroSegn that = new creaMicroSegn();
        
        that.saveMS();
        
        that.sm.Z_SM_TipoSegn__c = 'WWW';
        that.saveMS();
        
        that.sm.Z_SM_DescrProb__c = 'YYY';
        that.saveMS();
        
        that.sm.Z_MM_LottoProd__c = 'lotto';
        that.saveMS();
        
        that.sm.Z_MM_QtaPezzi__c  = 10;
        that.saveMS();
        
        that.sm.Z_MM_RagSoc_UteFin__c = 'UteFin';
        that.saveMS();
        
        that.sm.Z_MM_RagSoc__c= [select Id from Account where Z_Stato_Cliente__c = 'Attivo' limit 1 ].Id;
        that.saveMS();
        
        that.cancel();

        Test.stopTest();
    }

    // A.Franzini: 09.04.2014
    static testMethod void testClassiSEGNALAZ_02() {
    
        /* Test CLASSI:
         * SelezioneMacroSegn
         * SelezioneMicroSegn
         */
        
        // Inserisco una Segnalazione di Mercato senza prodotto
        Z_Segnalazioni_Mercato__c sm = new Z_Segnalazioni_Mercato__c();
        sm.Z_SM_Stato__c = Cost.SM_STATO_GESTIONE;
        sm.RecordTypeId = [select Id from RecordType where developerName = :Util_Segnalazioni.RECORD_TYPE_MM limit 1].Id;
        sm.Z_MM_RagSoc_UteFin__c = 'XXX';
        sm.Z_MM_InCarico__c ='YYY';
        sm.Z_MM_AssSM__c = true;
        insert sm;
        
        // Recupero la pagina 
        PageReference pageRef = Page.SelezioneMacroSegn;                    
        Test.setCurrentPage(pageRef);                    
        ApexPages.currentPage().getParameters().put('idMM', sm.Id);                                
        SelezioneMacroSegn that = new SelezioneMacroSegn();
        
        that.findSegn();
        that.saveSegn();
        that.Cancel();
        
        // Inserisco una Segnalazione di Mercato con prodotto
        Z_Segnalazioni_Mercato__c sm2 = new Z_Segnalazioni_Mercato__c();
        sm2.Z_SM_Stato__c = Cost.SM_STATO_GESTIONE;
        sm2.RecordTypeId = [select Id from RecordType where developerName = :Util_Segnalazioni.RECORD_TYPE_MM limit 1].Id;
        sm2.Z_MM_RagSoc_UteFin__c = 'XXX';
        sm2.Z_MM_InCarico__c ='YYY';
        sm2.Z_SM_Desc_Prodotto__c = [Select Id From Product2 limit 1].Id;
        sm2.Z_SM_AssMM__c = true;
        insert sm2;
        
        Test.startTest();
        // Recupero la pagina 
        PageReference pageRef2 = Page.SelezioneMacroSegn;                    
        Test.setCurrentPage(pageRef2);                    
        ApexPages.currentPage().getParameters().put('idMM', sm2.Id);                                
        SelezioneMacroSegn that2 = new SelezioneMacroSegn();
        
        // Cerco in base al prodotto
        that2.mm.Z_SM_Desc_Prodotto__c = sm2.Z_SM_Desc_Prodotto__c;
        that2.findSegn();        
        that2.saveSegn();

        // BOB --- Inserisco una Segnalazione di Mercato con prodotto
        Z_Segnalazioni_Mercato__c sm99 = new Z_Segnalazioni_Mercato__c();
        sm99.Z_SM_Stato__c = Cost.SM_STATO_PUBBLICATO;
        //sm99.RecordTypeId = [select Id from RecordType where developerName = 'Segnalazione_di_Mercato' limit 1].Id;
        sm99.RecordTypeId = [select Id from RecordType where developerName = :Util_Segnalazioni.RECORD_TYPE_MM limit 1].Id;
        sm99.Z_MM_RagSoc_UteFin__c = 'XXX';
        sm99.Z_MM_InCarico__c ='YYY';
        sm99.Z_SM_Desc_Prodotto__c = [Select Id From Product2 limit 1].Id;
        sm99.Z_SM_AssMM__c = true;
        insert sm99 ;
        
        // Recupero la pagina 
        PageReference pageRef99 = Page.SelezioneMacroSegn;                    
        Test.setCurrentPage(pageRef99);                    
        ApexPages.currentPage().getParameters().put('idMM', sm99.Id);                                
        SelezioneMacroSegn that99 = new SelezioneMacroSegn();
        
        // Cerco in base al prodotto
        that99.mm.Z_SM_Desc_Prodotto__c = sm99.Z_SM_Desc_Prodotto__c;        
        that99.findSegn();     
        that99.saveSegn();
        
        // Inserisco una Micro-Segnalazione di Mercato senza prodotto
        Z_Segnalazioni_Mercato__c msm = new Z_Segnalazioni_Mercato__c();
        msm.Z_SM_Stato__c = Cost.SM_STATO_GESTIONE_STC;
        msm.RecordTypeId = [select Id from RecordType where developerName = :Util_Segnalazioni.RECORD_TYPE_MM limit 1].Id;
        msm.Z_MM_RagSoc_UteFin__c = 'YYY';
        msm.Z_MM_AssSM__c = false;
        msm.Z_MM_Soluz_Diretta__c = false;
        msm.Z_MM_InCarico__c ='YYY';
        insert msm;
        
        // Recupero la pagina 
        PageReference pageRef3 = Page.SelezioneMacroSegn;                    
        Test.setCurrentPage(pageRef3);                    
        ApexPages.currentPage().getParameters().put('idSM', msm.Id);                                
        SelezioneMicroSegn that3 = new SelezioneMicroSegn();
        
        that3.findMicro();
        that3.saveMS();
        that3.Cancel();

        // Inserisco una Micro-Segnalazione di Mercato con prodotto
        Z_Segnalazioni_Mercato__c msm2 = new Z_Segnalazioni_Mercato__c();
        msm2.Z_SM_Stato__c = Cost.SM_STATO_GESTIONE_STC;
        msm2.RecordTypeId = [select Id from RecordType where developerName = :Util_Segnalazioni.RECORD_TYPE_MM limit 1].Id;
        msm2.Z_MM_RagSoc_UteFin__c = 'YYY';
        msm2.Z_MM_InCarico__c ='YYY';
        msm2.Z_MM_Soluz_Diretta__c = false;
        msm2.Z_SM_Desc_Prodotto__c = [Select Id From Product2 limit 1].Id;
        insert msm2;
        
        // Recupero la pagina 
        PageReference pageRef4 = Page.SelezioneMicroSegn;                    
        Test.setCurrentPage(pageRef4);                    
        ApexPages.currentPage().getParameters().put('idSM', msm2.Id);                                
        SelezioneMicroSegn that4 = new SelezioneMicroSegn();
        
        // Cerco in base al prodotto
        that4.sm.Z_SM_Desc_Prodotto__c = msm2.Z_SM_Desc_Prodotto__c;        
        that4.findMicro();
        
        // Seleziono la Micro-Segnalazione e salvo
        that4.sm.Z_MM_AssSM__c = true;
        that4.saveMS();
        
        Test.stopTest();
    }

    // A.Franzini: 07.07.2014
    static testMethod void testClassiSEGNALAZ_03() {
    
        /* Test CLASSI:
         * MDCSetOrder
         */
        Test.startTest();
        
        MDCSetOrder.getMMSMOrder(true);
        MDCSetOrder.getMMSMOrder(false);
        
        Test.stopTest();
    }
    
    //Copre classe SegnMercatoEmail
    static testMethod void Test_SegnMercatoEmail(){
        
        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Z_Segnalazioni_Mercato__c());
        
        //Accesso alla pagina senza record valido
        SegnMercatoEmail sme = new SegnMercatoEmail(stdCtrl);
        
        stdCtrl = new ApexPages.StandardController([select id
                                                    from Z_Segnalazioni_Mercato__c
                                                    limit 1]);
        
        //Accesso alla pagina con record valido
        sme = new SegnMercatoEmail(stdCtrl);
        
        //Simulo l'aggiunta di allegati
        List<Attachment> newAttachments = sme.newAttachments;
        for(integer i=0;i<2;i++)
            newAttachments.add(new Attachment(Body=Blob.valueOf('test'),name='my File.txt'));
        sme.addAttachment();
        
        //Tento di inviare la mail senza specificare i campi obbligatori
        sme.sendEmail();
        
        EmailMessage emsg = sme.email;
        emsg.ToAddress  = 'test@email.org';
        emsg.Subject    = 'subj';
        emsg.TextBody   = 'body';
        
        //Eccezione invio email per mancanza custom setting campagne
        sme.sendEmail();
        
        //Creazione custom setting campagne
        TestMethod_Data.createCampaignCustomSetting();
        
        //Ripetizione invio mail
        sme.sendEmail();
        
        Test.startTest();
        
        //Nuovo accesso alla pagina con record valido
        sme = new SegnMercatoEmail(stdCtrl);
        
        //Rimuovo gli allegati selezionati
        List<SegnMercatoEmail.custAttach> listCustAtt = sme.listCustAtt;
        for(SegnMercatoEmail.custAttach custAtt: listCustAtt)
            custAtt.sel = true;
        sme.removeAttachment();
        
        //Simulo l'aggiunta di nuovi allegati per coprire le eccezioni in caso di cancellazione della SM
        newAttachments = sme.newAttachments;
        for(integer i=0;i<2;i++)
            newAttachments.add(new Attachment(Body=Blob.valueOf('test'),name='my File.txt'));
        sme.addAttachment();
        
        //Cancellazione segnalazione mercato
        delete new Z_Segnalazioni_Mercato__c(Id=stdCtrl.getId());
        
        //Seleziono allegati da rimuovere e copro eccezione per cancellazione SM
        listCustAtt = sme.listCustAtt;
        for(SegnMercatoEmail.custAttach custAtt: listCustAtt)
            custAtt.sel = true;
        
        sme.removeAttachment();
        
        //Eccezione inserimento allegato
        newAttachments.add(new Attachment(Body=Blob.valueOf('test'),name='my File.txt'));
        sme.addAttachment();

        Test.stopTest();
    }
    
    //Copre classe SegnMercatoEmail per la precompilazione della mail
    static testMethod void Test_SegnMercatoEmail_2(){
        
        //Segnalazione Mercato
        Z_Segnalazioni_Mercato__c sm = [select id
                                        from Z_Segnalazioni_Mercato__c
                                        where Z_MM_Microsegnalazione__c = false
                                        limit 1];
        //Microsegnalazione
        Z_Segnalazioni_Mercato__c mm = [select id
                                        from Z_Segnalazioni_Mercato__c
                                        where Z_MM_Microsegnalazione__c = true
                                        limit 1];
        
        //Generazione template email
        Email__c emCS = Email__c.getInstance();
        emCS.EmailTemplMMInvio__c = 'fake name MM';
        emCS.EmailTemplSMInvio__c = 'fake name SM';
        upsert emCS;
        
        Test.startTest();
        
        //Accesso alla pagina con segnalazione mercato ma template inesistenti
        ApexPages.StandardController stdCtrlSM = new ApexPages.StandardController(sm);
        SegnMercatoEmail smeSM = new SegnMercatoEmail(stdCtrlSM);
        smeSM.postController();

        //Accesso alla pagina con microsegnalazione ma template inesistenti
        ApexPages.StandardController stdCtrlMM = new ApexPages.StandardController(mm);
        SegnMercatoEmail smeMM = new SegnMercatoEmail(stdCtrlMM);
        smeMM.postController();

        //Creazione template email
        EmailTemplate etSM, etMM;
        System.runAs(new User(Id=UserInfo.getUserId())){
        
            etSM    = TestMethod_Data.createTextEmailTemplate('sm');
            etMM    = TestMethod_Data.createTextEmailTemplate('mm');
            insert new List<EmailTemplate>{etSM, etMM};
        }

        emCS.EmailTemplMMInvio__c = etMM.DeveloperName;
        emCS.EmailTemplSMInvio__c = etSM.DeveloperName;
        upsert emCS;

        //Copertura eccezione preceompilazione
        smeSM = new SegnMercatoEmail(stdCtrlSM);
        smeSM.postController();

        //Creazione custom setting campagne per evitare eccezione
        TestMethod_Data.createCampaignCustomSetting();
        
        //Effettuo la precompilazione per entrambi i casi
        smeSM = new SegnMercatoEmail(stdCtrlSM);
        smeSM.postController();
        
        smeMM = new SegnMercatoEmail(stdCtrlMM);
        smeMM.postController();
        
        Test.stopTest();
    }

    //Copre classe SegnMercatoEmail per selezione allegati e note da spedire
    static testMethod void Test_SegnMercatoEmail_3(){
        
        //Recupero segnalazione
        Z_Segnalazioni_Mercato__c sm = [select id
                                        from Z_Segnalazioni_Mercato__c
                                        limit 1];
        
        //Simulo l'aggiunta delle note
        List<Note> newNotes = new List<Note>();
        for(integer i=0;i<2;i++)
            newNotes.add(new Note(Body          = 'test',
                                    title       = 'my title.txt',
                                    ParentId    = sm.Id));
        insert newNotes;
            
        //Accesso alla pagina con record valido                         
        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(sm);
        SegnMercatoEmail sme = new SegnMercatoEmail(stdCtrl);

        //Simulo l'aggiunta di allegati
        List<Attachment> newAttachments = sme.newAttachments;
        for(integer i=0;i<2;i++)
            newAttachments.add(new Attachment(Body  = Blob.valueOf('test'),
                                                name= 'my File.txt'));
        sme.addAttachment();

        //Creazione custom setting campagne
        TestMethod_Data.createCampaignCustomSetting();

        Test.startTest();
        
        //Seleziono tutti gli allegati e le note
        
        //Simulo l'aggiunta di allegati
        List<SegnMercatoEmail.custAttach> listCustAtt = sme.listCustAtt;
        for(SegnMercatoEmail.custAttach custAtt: listCustAtt)
            custAtt.sel = true;

        List<SegnMercatoEmail.custNote> listCustNote = sme.listCustNote;
        for(SegnMercatoEmail.custNote cNote: listCustNote)
            cNote.sel = true;

        //Specifico campi obbligatori per l'invio
        EmailMessage emsg = sme.email;
        emsg.ToAddress  = 'test@email.org';
        emsg.Subject    = 'subj';
        emsg.TextBody   = 'body';

        sme.sendEmail();

        Test.stopTest();
    }
    
    //Copre la clonazione della microsegnalazione
    
    static testMethod void ClonaMM() 
    {   
                   
        //Recupero segnalazione
        Z_Segnalazioni_Mercato__c sm = [select id, Z_MM_Microsegnalazione__c, Z_SM_Stato__c
                                        from Z_Segnalazioni_Mercato__c
                                        limit 1];
                                        
        sm.Z_MM_Microsegnalazione__c= true;
        //sm.Z_SM_Stato__c          = cost.SM_STATO_BOZZA;
        sm.RecordTypeId             = Util_Segnalazioni.recTypeMM.Id;
        sm.Z_SM_DescrProb__c        = '';
        sm.Z_MM_DescrProbOrig__c    = 'Descr';
        sm.Z_SM_Stato__c = 'Chiuso';    
        
        update sm;                      
        
        Test.StartTest();                       
        ApexPages.currentPage().getParameters().put('id', sm.Id);  
        ClonaMM that = new ClonaMM(new ApexPages.StandardController(sm));                     
        that.clonazione();                    
        that.backSegn();   
        
        //Segnalazione aperta
        sm.Z_SM_Stato__c = 'Bozza'; 
        update sm;  
        
        Z_Segnalazioni_Mercato__c sm2 = [Select Id, Z_SM_Stato__c  From Z_Segnalazioni_Mercato__c where Id =:sm.Id ];   
        System.debug('****RAMONA sm2  ' + sm2);
                                        
        ApexPages.currentPage().getParameters().put('id', sm.Id);  
        that = new ClonaMM(new ApexPages.StandardController(sm));                     
        that.clonazione();                    
        that.backSegn();
        
        Test.StopTest();   
        
    }
    
    
    
    

    @testSetup
    static void generateData(){
        
        List<User> listUS = new List<User>();
        for(integer i=0;i<2;i++){
            User us = TestMethod_Data.createUser();
            us.ProfileId = UserInfo.getProfileId();
            listUS.add(us);
        }
        insert listUs;
        
        Utility__c utCS = TestMethod_Data.createUtilityCS();    
        utCS.Z_MDC_MM_OrOb__c = 'MM';
        utCS.Z_MDC_SM_OrOb__c = 'SM';

        system.runAs(listUs[0]){
            
            //Creazione custom setting
            insert utCS;
            
            //Creazione custom setting email
            Email__c emCS = TestMethod_Data.createEmailCustomSetting();
        }
        
        system.runAs(listUs[1]){
            
            //Creazione codici oggetto per SM e MM
            List<Z_Codice_Oggetto__c> listCodOgg = new List<Z_Codice_Oggetto__c>();
            listCodOgg.add(TestMethod_data.createCodiceOggetto(utCS.Z_MDC_MM_OrOb__c, 0));
            listCodOgg.add(TestMethod_data.createCodiceOggetto(utCS.Z_MDC_SM_OrOb__c, 0));
            insert listCodOgg;
        }

        RecordType rtSM = Util.retrieveRecordType(Util_Segnalazioni.RECORD_TYPE_SM,
                                                    Z_Segnalazioni_Mercato__c.getSObjectType().getDescribe().getName());

        RecordType rtMM = Util.retrieveRecordType(Util_Segnalazioni.RECORD_TYPE_MM,
                                                    Z_Segnalazioni_Mercato__c.getSObjectType().getDescribe().getName());

        //Creazione segnalazione mercato e microsegnalazione
        List<Z_Segnalazioni_Mercato__c> listSM = new List<Z_Segnalazioni_Mercato__c>();
        Z_Segnalazioni_Mercato__c sm;
        for(integer i=0;i<2;i++){
            
            sm = new Z_Segnalazioni_Mercato__c(Z_MM_RagSoc_UteFin__c='utente finale');
            sm.recordTypeId = (Math.mod(i,2)==0? rtSM.Id: rtMM.Id); 
            listSM.add(sm);
        }
        insert listSM;
        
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
        
        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        insert acc;
        
        //Creazione Prodotto
        String prodCode = String.valueof((Math.random()*10000000));
        Product2 prd = TestMethod_Data.createProdotto('prod name', prodCode, true);
        insert prd;

    }
    
}