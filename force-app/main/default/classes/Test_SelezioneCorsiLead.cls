@isTest
public class Test_SelezioneCorsiLead {

    /* ***************************************** *
     * Test delle CLASSI e dei TRIGGER dei Corsi
     * ***************************************** */

    // D. Tecci: 25.11.2016
    //18/12/2017:ABorsani:revisione metodi di test
    static testMethod void testCorsiLead_01(){
    
         /* Test CLASSI:
          * SelezioneCorsi
          */
        
        Test.startTest();
        
        Lead lead = [select id, Z_Macrocategoria__c
                    from Lead
                    limit 1];
        
        // Inserisco un corso
        Campaign corso = Test_Corsi.creaCorso();
        corso.Z_TargetTipo__c = 'Criteri';
        corso.Type = 'Corso di Formazione';
        corso.Z_TargetMacrocategoria__c= lead.Z_Macrocategoria__c;
        insert corso;
        
        // Recupero la pagina
        ApexPages.currentPage().getParameters().put('idLead', lead.Id);
        SelezioneCorsiLead that2 = new SelezioneCorsiLead(new ApexPages.StandardController(new lead()));
        
        CampaignMember cm = Test_Corsi.creaInvitato(corso, lead);
        cm.Z_Presenza_a_pranzo__c = true;
        insert cm;
        
        System.debug('Test_SelezioneCorsiLead - CustomCorsi: ' + JSON.serialize(that2.customCorso));
        
        // Richiamo i metodi
        that2.findCorso();
        System.debug('Test_SelezioneCorsiLead - CustomCorsi: ' + JSON.serialize(that2.customCorso));
        /*that2.loca = 'MILANO';
        that2.findCorso();
        System.debug('Test_SelezioneCorsiLead - CustomCorsi: ' + JSON.serialize(that2.customCorso));
        that2.loca = '';
        that2.Corso = 'PROVA';
        that2.findCorso();
        that2.loca = 'MILANO';
        that2.findCorso();*/

        that2.saveInv();
        //that2.saveIscr();
        
        that2.customCorso.get(0).invitato = true;
        that2.customCorso.get(0).corso.Z_CF_Selezionato__c = true;
        that2.saveInv();
        //that2.saveIscr();
        
        that2.customCorso.get(0).invitato = false;
        that2.customCorso.get(0).selezionato = true;
        that2.customCorso.get(0).corso.Z_CF_Selezionato__c = true;
        that2.saveInv();
        //that2.saveIscr();
        that2.lead.Email = null;
        
        that2.customCorso.get(0).invitato = false;
        that2.customCorso.get(0).selezionato = false;
        that2.customCorso.get(0).corso.Z_CF_Selezionato__c = true;
        System.debug('Test_SelezioneCorsiLead - CustomCorsi: ' + JSON.serialize(that2.customCorso));
        that2.saveInv();
        
        that2.lead.Email = 'dtecci@atlantic.it';
        that2.saveInv();
        //that2.saveIscr();
        //that2.savePranzo();
        that2.verificaChiusura(corso.Id);
        
        that2.annulla();
        
        that2.customCorso.get(0).invitato = false;
        that2.customCorso.get(0).selezionato = false;
        that2.customCorso.get(0).corso.Z_CF_Selezionato__c = true;
        that2.annulla();
        
        that2.customCorso.get(0).invitato = true;
        that2.customCorso.get(0).selezionato = true;
        that2.customCorso.get(0).corso.Z_CF_Selezionato__c = true;
        that2.annulla();
        that2.cancel();
        
        Test.StopTest();
    }
    
    //18/12/2017:ABorsani:revisione metodi di test
    static testMethod void testCorsiLead_02(){
    
         /* Test CLASSI:
          * SelezioneCorsi
          */
        
        Test.startTest();
        
        Lead lead = [select id, Z_Macrocategoria__c
                    from Lead
                    limit 1];
        
        //Inseriamo un altro corso e senza selezionarlo
        Campaign corso2 = Test_Corsi.creaCorso();
        corso2.Status = Cost.STATO_ISCRIZIONE;
        corso2.Z_CF_Selezionato__c = false;
        insert corso2;
        
        // Recupero la pagina
        ApexPages.currentPage().getParameters().put('idLead', lead.Id);                    
        SelezioneCorsiLead that3 = new SelezioneCorsiLead(new ApexPages.StandardController(new lead()));
        
        CampaignMember cm = Test_Corsi.creaInvitato(corso2, lead);
        cm.Z_Presenza_a_pranzo__c = true;
        insert cm;
        
        //that3.saveIscr();
        //that3.savePranzo();
        that3.annulla();
        
        that3.findCorso();
        that3.saveInv();
        
        Test.stopTest();            
    }
    
     //18/12/2017:ABorsani:revisione metodi di test
    static testMethod void testCorsiLead_03(){
        
        Test.startTest();
        
        Lead lead = [select id, Z_Macrocategoria__c
                    from Lead
                    limit 1];
        
        // Recupero la pagina con una utenza custom diversa da DSI
        User tmpUser = TestMethod_Data.createUser();
        tmpUser.ProfileId = UserInfo.getProfileId();
        insert tmpUser;
        
        system.runAs(tmpUser){
            ApexPages.currentPage().getParameters().put('idLead', lead.Id);                    
            SelezioneCorsiLead that4 = new SelezioneCorsiLead(new ApexPages.StandardController(new lead()));    
        }
        
        // Recupero la pagina con una utenza FTC
        String profFTC = '%FTC%';
        Profile prof = [Select Id
                        From Profile
                        Where Name like :profFTC
                        limit 1];
                        
        User ftcUser = TestMethod_Data.createUser();
        ftcUser.ProfileId = prof.Id;
        
        system.runAs(ftcUser){
            
            ApexPages.currentPage().getParameters().put('idLead', lead.Id);
            try{                   
                SelezioneCorsiLead that5 = new SelezioneCorsiLead(new ApexPages.StandardController(new lead()));
            }catch(Exception e){}    
        }
        
        Test.stopTest();
    }
    
    @testSetup
    static void generateData(){
        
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
        
        //Creazione custom setting per escludere campagna privacy lead
        TestMethod_Data.createCampaignCustomSetting();
        
        //Creazione Lead
        Lead lead = TestMethod_Data.creaLead();
        lead.Status = 'Aperto';
        lead.Z_Macrocategoria__c = 'CFI';
        lead.Email = 'test@test.it';
        lead.Z_Email__c = 'test@test.it';
        insert lead;
    }
    
    /*
    // D. Tecci: 25.11.2016
    static testMethod void testClassiCORSI_01() {
    
        // Test CLASSI:
        //selTipoCampagna
        //
         
        // Recupero la pagina 
        PageReference pageRef = Page.selTipoCampagna;                    
        Test.setCurrentPage(pageRef);
        selTipoCampagna that = new selTipoCampagna(new ApexPages.StandardController(new Campaign()));                               
        
        // chiamo i metodi
        that.creaCorsoFormazione();
        that.creaCampagna();
        that.Save();
        that.newCam.Name = 'PROVA';
        that.Save();   
        that.cancel();
    }

    // A.Franzini: 10.04.2014
    static testMethod void testClassiCORSI_02() {
    
         //Test CLASSI:
          // SelezioneCorsi
          //
        
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC for CORSI';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;
        
        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '1122334455';
        acc.Z_Codice_Fiscale__c = '1122334455';
        acc.BillingStreet = 'VIA test1';
        acc.Z_Region__c = 'R02';
        insert acc;
        
        Contact nom         = TestMethod_Data.createNom(acc);
        nom.Email           = 'x.y@z.it';
        //29/02/2016:ABorsani:gestione macrocategoria 2016
        nom.Z_Macrocat__c   = acc.Z_Macrocat__c;
        insert nom;
        
        //Creazione Lead
        Lead lead = TestMethod_Data.creaLead();
        lead.Status = 'Aperto';
        lead.Z_Macrocategoria__c = 'CFI';
        lead.Email = 'test@test.it';
        lead.Z_Email__c = 'test@test.it';
        insert lead;

        // Inserisco un corso
        Campaign corso = new Campaign();
        corso.Name = 'PROVA';
        corso.Status = Cost.STATO_INVITATO;
        corso.StartDate = date.Today() + 30;
        corso.Type = Cost.TIPO_CAMPAGNE;
        corso.Z_CF_Localita__c = 'MILANO';
        corso.Z_CF_MaxPart__c = 100;
        corso.Z_CF_Selezionato__c = true;
        try {
            insert corso;
        } catch(Exception e) {
            system.debug('ALB - err: '+e);
        }  
        
        // Recupero la pagina
        PageReference pageRef = Page.SelezioneCorsiLead;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('idLead', lead.Id);
        SelezioneCorsiLead that2 = new SelezioneCorsiLead(new ApexPages.StandardController(new lead()));
        
        List<CampaignMember> lcm = [Select Id, ContactId, CampaignId, Status, Z_Presenza_a_pranzo__c From CampaignMember 
                                    Where ContactId = :lead.Id and CampaignId = :corso.Id];
        if(!lcm.isEmpty()) {
            for(CampaignMember cm : lcm) {
                cm.Status = Cost.STATO_INVITATO;
                update cm;
            }
        } else {
            CampaignMember cm = new CampaignMember();
            cm.CampaignId = corso.Id;
            cm.LeadId = lead.Id;
            cm.Status = Cost.STATO_INVITATO;
            cm.Z_Presenza_a_pranzo__c = true;
            insert cm;
        }
        
        // Richiamo i metodi
        that2.findCorso();
        that2.loca = 'MILANO';
        that2.findCorso();
        that2.loca = '';
        that2.Corso = 'PROVA';
        that2.findCorso();
        that2.loca = 'MILANO';
        that2.findCorso();

        that2.saveInv();
        
        that2.saveIscr();
        for(SelezioneCorsiLead.CustomCorso cc : that2.customCorso) {
            cc.invitato = false;
            cc.selezionato = true;
        }
        that2.saveIscr();
        that2.savePranzo();
        that2.verificaChiusura(corso.Id);
        that2.annulla();
        that2.cancel();
        
        // Inseriamo un altro corso e non lo selezioniamo
        Campaign corso2 = new Campaign();
        corso2.Name = 'PROVA';
        corso2.Status = Cost.STATO_ISCRIZIONE;
        corso2.StartDate = date.Today() + 30;
        corso2.Type = Cost.TIPO_CAMPAGNE;
        corso2.Z_CF_Localita__c = 'MILANO';
        corso2.Z_CF_MaxPart__c = 100;
        corso2.Z_CF_Selezionato__c = false;
        try {
            insert corso2;
        } catch(Exception e) {
            system.debug('ALB - err: '+e);
        }
        
        // Recupero la pagina 
        PageReference pageRef2 = Page.SelezioneCorsiLead;                    
        Test.setCurrentPage(pageRef2); 
        ApexPages.currentPage().getParameters().put('idLead', lead.Id);                    
        SelezioneCorsiLead that3 = new SelezioneCorsiLead(new ApexPages.StandardController(new lead()));  
        
        List<CampaignMember> lcm2 = [Select Id, ContactId, CampaignId, Status, Z_Presenza_a_pranzo__c From CampaignMember 
                                    Where ContactId = :lead.Id and CampaignId = :corso2.Id];
        if(!lcm2.isEmpty()) {
            for(CampaignMember cm : lcm2) {
                cm.Status = Cost.STATO_INVITATO;
                update cm;
            }
        } else {
            CampaignMember cm = new CampaignMember();
            cm.CampaignId = corso2.Id;
            cm.LeadId = lead.Id;
            cm.Status = Cost.STATO_INVITATO;
            cm.Z_Presenza_a_pranzo__c = true;
            insert cm;
        }
        
        that3.saveIscr();
        that3.savePranzo();
        that3.annulla();
        
        that3.findCorso();
        that3.saveInv();
        
        test.StartTest();
        
        // Recupero la pagina con una utenza custom diversa da DSI
        User tmpUser = TestMethod_Data.createUser();
        tmpUser.ProfileId = UserInfo.getProfileId();
        insert tmpUser;
        system.runAs(tmpUser){
            PageReference pageRef4 = Page.SelezioneCorsiLead;                    
            Test.setCurrentPage(pageRef4); 
            ApexPages.currentPage().getParameters().put('idLead', lead.Id);                    
            SelezioneCorsiLead that4 = new SelezioneCorsiLead(new ApexPages.StandardController(new lead()));    
        }
        
        // Recupero la pagina con una utenza FTC
        String profFTC = '%FTC%';
        Profile prof = [Select Id From Profile Where Name like :profFTC limit 1];
        User ftcUser = TestMethod_Data.createUser();
        ftcUser.ProfileId = prof.Id;
        //User ftcUser = [Select Id From User Where Z_region_Utente__c = 'R01' and ProfileId = :prof.Id and IsActive = true limit 1];
        system.runAs(ftcUser){
            PageReference pageRef5 = Page.SelezioneCorsiLead;                    
            Test.setCurrentPage(pageRef5); 
            ApexPages.currentPage().getParameters().put('idLead', lead.Id);
            try{                   
                SelezioneCorsiLead that5 = new SelezioneCorsiLead(new ApexPages.StandardController(new lead()));
            }catch(Exception e){}    
        }
        
        test.StopTest();
    }
    
    // A.Franzini: 11.04.2014
    static testMethod void testClassiCORSI_03() {
    
        // Test CLASSI:
        // CampaignMember_IscrizioneCorso
        //
        //Ramona - 11/11/14 - commentato perchè non più utilizzata la funzionalità
        // Creo un cliente installatore
        //   Account acc = TestMethod_Data.createAccount();
        //acc.Name='ACC2 for CORSI';
        //acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        //acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        //acc.Z_Stato_Fatt__c = true;
        //acc.Z_Partita_IVA__c = '1122334466';
        //acc.Z_Codice_Fiscale__c = '1122334466';
        acc.BillingStreet = 'VIA test2';
        //acc.Z_Region__c = 'R02';
        //insert acc;
        
        //Contact nom = TestMethod_Data.createNom(acc);
        //nom.Email = 'a.y@z.it';
        //insert nom;
        
        //// Inserisco un corso
        //Campaign corso = new Campaign();
        //corso.Name = 'PROVA2';
        //corso.Status = Cost.STATO_INVITATO;
        //corso.StartDate = date.Today() + 30;
        //corso.Type = Cost.TIPO_CAMPAGNE;
        //corso.Z_CF_Localita__c = 'MILANO';
        //corso.Z_CF_MaxPart__c = 100;
        //corso.Z_CF_Selezionato__c = true;
        //try {
        //    insert corso;
        //} catch(Exception e) {
        //    system.debug('ALB - err: '+e);
        //}   
        //     
        //CampaignMember_IscrizioneCorso cmic = new CampaignMember_IscrizioneCorso();
        //Messaging.inboundEmail em = new Messaging.inboundEmail();
        //em.plainTextBody = '<0>'+corso.Id+'<stop>';
        //em.fromAddress = nom.Email;
        //Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        //cmic.handleInboundEmail(em, env);
        //
    }
    
    // A.Franzini: 18.04.2014
    static testMethod void testClassiCORSI_04() {
    
        // Test CLASSI:
        // SelDettagliStampaMembriCampagna
        //
        
        // Recupero la pagina 
        PageReference pageRef = Page.SelDettagliStampaMembriCampagna;                    
        Test.setCurrentPage(pageRef);                    
        //ApexPages.currentPage().getParameters().put('idImpianto', imp.Id);                                
        SelDettagliStampaMembriCampagna that = new SelDettagliStampaMembriCampagna(new ApexPages.StandardController(new Campaign()));
        
        // Richiamo i metodi
        that.print();
        that.cancel();
        
    }
    
    // A.Franzini: 18.04.2014
    static testMethod void testClassiCORSI_05() {
    
        // Test CLASSI:
        // PrintMembriCorsi
        //
        
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC3 for CORSI';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;
        
        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '1122334477';
        acc.Z_Codice_Fiscale__c = '1122334477';
        acc.BillingStreet = 'VIA test3';
        acc.Z_Region__c = 'R02';
        insert acc;
        
        Contact nom         = TestMethod_Data.createNom(acc);
        nom.Email           = 'b.y@z.it';
        //29/02/2016:ABorsani:gestione macrocategoria 2016
        nom.Z_Macrocat__c   = acc.Z_Macrocat__c;
        insert nom;
        
        //Creazione Lead
        Lead lead = TestMethod_Data.creaLead();
        lead.Status = 'Aperto';
        lead.Z_Macrocategoria__c = 'CFI';
        lead.Email = 'test@test.it';
        lead.Z_Email__c = 'test@test.it';
        insert lead;
        
        // Inserisco un corso
        Campaign corso = new Campaign();
        corso.Name = 'PROVA3';
        corso.Status = Cost.STATO_INVITATO;
        corso.StartDate = date.Today() + 30;
        corso.Type = Cost.TIPO_CAMPAGNE;
        corso.Z_CF_Localita__c = 'VARESE';
        corso.Z_CF_MaxPart__c = 100;
        corso.Z_CF_Selezionato__c = true;
        try {
            insert corso;
        } catch(Exception e) {
            system.debug('ALB - err: '+e);
        }
        
        // Inserisco un membro Campagna
        CampaignMember cm = new CampaignMember();
        cm.CampaignId = corso.Id;
        cm.LeadId = lead.Id;
        cm.Status = Cost.STATO_INVITATO;
        cm.Z_Presenza_a_pranzo__c = false;
        insert cm;
        
        // Recupero la pagina selezionando INVITATO
        PageReference pageRef1 = Page.PrintMembriCorsi;                    
        Test.setCurrentPage(pageRef1);                    
        ApexPages.currentPage().getParameters().put('idCORSO', corso.Id);
        ApexPages.currentPage().getParameters().put('Invitato', 'true');                                
        PrintMembriCorsi that1 = new PrintMembriCorsi(new ApexPages.StandardController(new Campaign()));
        
        //Ramona - 11/11/14 - commentato perchè non più utilizzata la funzionalità
        // Recupero la pagina selezionando ISCRIZIONE
        //cm.Status = Cost.STATO_ISCRIZIONE;
        //update cm;
        //PageReference pageRef2 = Page.PrintMembriCorsi;                    
        //Test.setCurrentPage(pageRef2);                    
        //ApexPages.currentPage().getParameters().put('idCORSO', corso.Id);
        //ApexPages.currentPage().getParameters().put('Iscrizione', 'true');                                
        //PrintMembriCorsi that2 = new PrintMembriCorsi(new ApexPages.StandardController(new Campaign()));
        
        // Recupero la pagina selezionando PRANZO
        cm.Z_Presenza_a_pranzo__c = true;
        update cm;
        PageReference pageRef3 = Page.PrintMembriCorsi;                    
        Test.setCurrentPage(pageRef3);                    
        ApexPages.currentPage().getParameters().put('idCORSO', corso.Id);
        ApexPages.currentPage().getParameters().put('Pranzo', 'true');                                
        PrintMembriCorsi that3 = new PrintMembriCorsi(new ApexPages.StandardController(new Campaign()));
        
        //Ramona - 11/11/14 - commentato perchè non più utilizzata la funzionalità
        // Recupero la pagina selezionando PARTECIPAZIONE
        //cm.Status = Cost.STATO_PARTECIPAZIONE;
        //update cm;
        //PageReference pageRef4 = Page.PrintMembriCorsi;                    
        //Test.setCurrentPage(pageRef4);                    
        //ApexPages.currentPage().getParameters().put('idCORSO', corso.Id);
        //ApexPages.currentPage().getParameters().put('Partecipazione', 'true');                                
        //PrintMembriCorsi that4 = new PrintMembriCorsi(new ApexPages.StandardController(new Campaign()));
        //
    }
    
    // A.Franzini: 18.04.2014
    static testMethod void testTriggerCORSI_01() {
    
        // Test TRIGGER:
        // CampaignMember_BI_BU_Aggiorna_Consuntivi_Corsi_Formazione
        // Campaign_AI_Inserimento_Stati_Membri
        // Campaign_BU_Blocca_Modifiche
        // CampaignMember_BD_Blocca_Cancellazione_Corsi_Formazione 
        // CampaignMember_BI_BU_Blocca_Iscrizioni_Corsi_Formazione        
        //
        
        // Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC for Trigger CORSI';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;
        
        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '1122334499';
        acc.Z_Codice_Fiscale__c = '1122334499';
        acc.BillingStreet = 'VIA test trigger';
        acc.Z_Region__c = 'R02';
        insert acc;
        
        Contact nom = TestMethod_Data.createNom(acc);
        nom.Email = 'c.y@z.it';
        //29/02/2016:ABorsani:gestione macrocategoria 2016
        nom.Z_Macrocat__c   = acc.Z_Macrocat__c;
        insert nom;
        
        //Creazione Lead
        Lead lead = TestMethod_Data.creaLead();
        lead.Status = 'Aperto';
        lead.Z_Macrocategoria__c = 'CFI';
        lead.Email = 'test@test.it';
        lead.Z_Email__c = 'test@test.it';
        insert lead;
    
        // Opero come utente non Amministratore né DCI
        UserRole uR = [select Id from UserRole where Name like 'RM-R%' limit 1];
        User u = [select Id from User where IsActive = true and UserRoleId = :uR.Id and Z_Utente_Tutor__c = false limit 1];
        System.RunAs(u){
    
            // Inserisco un corso
            Campaign corso = new Campaign();
            corso.Name = 'PROVA trigger';
            corso.Status = Cost.STATO_INVITATO;
            corso.StartDate = date.Today() + 30;
            corso.Type = Cost.TIPO_CAMPAGNE;
            corso.Z_CF_Localita__c = 'VARESE';
            corso.Z_CF_MaxPart__c = 100;
            corso.Z_CF_Selezionato__c = true;
            try {
                insert corso;
            } catch(Exception e) {
                system.debug('ALB - err: '+e);
            }
            
            corso.Z_CF_Localita__c = 'MILANO';
            try {
                update corso;
            } catch(Exception e) {
                system.debug('ALB - update err: '+e);
            }
             
         }
         
         // Ritorno utente DSI
         // Inserisco un altro corso
         Campaign corso2 = new Campaign();
         corso2.Name = 'PROVA trigger 2';
         corso2.Status = Cost.STATO_INVITATO;
         corso2.StartDate = date.Today() + 30;
         corso2.Type = Cost.TIPO_CAMPAGNE;
         corso2.Z_CF_Localita__c = 'VARESE';
         corso2.Z_CF_MaxPart__c = 100;
         corso2.Z_CF_Selezionato__c = true;
         try {
             insert corso2;
         } catch(Exception e) {
             system.debug('ALB - err2: '+e);
         }
         
         // Invito un partecipante e poi lo cancello
         CampaignMember cm = new CampaignMember();
         cm.CampaignId = corso2.Id;
         cm.LeadId = lead.Id;
         cm.Status = Cost.STATO_INVITATO;
         cm.Z_Presenza_a_pranzo__c = true;
         insert cm;
         try {
             delete cm;
         } catch(Exception e) {
             system.debug('ALB - delete cm err: '+e);
         }
         
         // Inserisco un altro corso con Chiusura Forzata
         Campaign corso3 = new Campaign();
         corso3.Name = 'PROVA trigger 3';
         corso3.Status = Cost.STATO_INVITATO;
         corso3.StartDate = date.Today() + 30;
         corso3.Type = Cost.TIPO_CAMPAGNE;
         corso3.Z_CF_Localita__c = 'VARESE';
         corso3.Z_CF_MaxPart__c = 100;
         corso3.Z_CF_Selezionato__c = true;
         corso3.Z_CF_Chiusura_Forzata__c = true;
         try {
             insert corso3;
         } catch(Exception e) {
             system.debug('ALB - err3: '+e);
         }

         // Provo ad invitare un partecipante
         CampaignMember cm2 = new CampaignMember();
         cm2.CampaignId = corso3.Id;
         cm2.ContactId = lead.Id;
         cm2.Status = Cost.STATO_INVITATO;
         cm2.Z_Presenza_a_pranzo__c = false;
         try {
             insert cm2;
         } catch(Exception e) {
             system.debug('ALB - insert cm2 err: '+e);
         }
         
         // Tolgo la Chiusura Forzata
         corso3.Z_CF_Chiusura_Forzata__c = false;
         try {
             update corso3;
         } catch(Exception e) {
             system.debug('ALB - err3: '+e);
         }
         
         // Invito un partecipante
         CampaignMember cm3 = new CampaignMember();
         cm3.CampaignId = corso3.Id;
         cm3.LeadId = lead.Id;
         cm3.Status = Cost.STATO_INVITATO;
         cm3.Z_Presenza_a_pranzo__c = false;
         try {
             insert cm3;
         } catch(Exception e) {
             system.debug('ALB - insert cm3 err: '+e);
         }
         
         // Azzero i Posti Disponibili
         corso3.Z_CF_MaxPart__c = 10;
         corso3.Z_CF_Num_Iscritti__c = 9;
         corso3.Z_CF_Num_Partecipanti__c = 1;
         corso3.Z_CF_Chiusura_Forzata__c = false;
         try {
             update corso3;
         } catch(Exception e) {
             system.debug('ALB - err3: '+e);
         }
         
         // Provo ad invitare un partecipante
         CampaignMember cm4 = new CampaignMember();
         cm4.CampaignId = corso3.Id;
         cm4.LeadId = lead.Id;
         cm4.Status = Cost.STATO_INVITATO;
         cm4.Z_Presenza_a_pranzo__c = false;
         try {
             insert cm4;
         } catch(Exception e) {
             system.debug('ALB - insert cm4 err: '+e);
         }
         
         // Metto il partecipante da Invitato a Iscritto e poi a Partecipato
         cm3.Z_Presenza_a_pranzo__c = false;
         cm3.Status = Cost.STATO_ISCRIZIONE;
         try {
             update cm3;
         } catch(Exception e) {
             system.debug('ALB - errcm3: '+e);
         }         
         cm3.Status = Cost.STATO_PARTECIPAZIONE;
         try {
             update cm3;
         } catch(Exception e) {
             system.debug('ALB - errcm3: '+e);
         }
         
    }
    */
}