@isTest
public class Test_Corsi {

    /* ***************************************** *
     * Test delle CLASSI e dei TRIGGER dei Corsi
     * ***************************************** */

    // A.Franzini: 09.04.2014
    static testMethod void testClassiCORSI_01() {
    
        /* Test CLASSI:
         * selTipoCampagna
         */
        
        Test.startTest();
        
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
        
        Test.stopTest();
    }

    // A.Franzini: 10.04.2014
    static testMethod void testClassiCORSI_02() {
    
         /* Test CLASSI:
          * SelezioneCorsi
          */
        
        Test.StartTest();
        
        Account acc = [select id
                        from Account
                        limit 1];
        
        Contact nom = [select id
                        from Contact
                        limit 1];
        
        List<Campaign> listCorsi = [select id
                                    from Campaign];
        
        // Recupero la pagina 
        ApexPages.currentPage().getParameters().put('idNom', nom.Id); 
        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Contact(Id=nom.Id));
        SelezioneCorsi selCor = new SelezioneCorsi(stdCtrl);
        
        Campaign corso = listCorsi[0];
                
        CampaignMember campMemb = new CampaignMember(CampaignId = corso.Id,
                                                    ContactId = nom.Id,
                                                    Status = Cost.STATO_INVITATO,
                                                    Z_Presenza_a_pranzo__c = true);
        insert campMemb;
        
        selCor.findCorso();
        selCor.saveInv();
        for(SelezioneCorsi.CustomCorso cc : selCor.customCorso) {
            cc.invitato = false;
            cc.selezionato = true;
        }
        
        selCor.verificaChiusura(corso.Id);
        selCor.annulla();
        selCor.cancel();
        
        selCor = new SelezioneCorsi(stdCtrl);
        
        //Recupero corso e non selezionato
        Campaign campIscr = listCorsi[1];
        campMemb = new CampaignMember(CampaignId = campIscr.Id,
                                        ContactId = nom.Id,
                                        Status = Cost.STATO_INVITATO,
                                        Z_Presenza_a_pranzo__c = true);
        insert campMemb;

        selCor.annulla();
        selCor.findCorso();
        selCor.saveInv();
        
        /*
        // Recupero la pagina con una utenza custom diversa da DSI
        User tmpUser = TestMethod_Data.createUser();
        tmpUser.ProfileId = UserInfo.getProfileId();
        insert tmpUser;
        system.runAs(tmpUser){
            PageReference pageRef4 = Page.SelezioneCorsi;                    
            Test.setCurrentPage(pageRef4); 
            ApexPages.currentPage().getParameters().put('idNom', nom.Id);                   
            SelezioneCorsi that4 = new SelezioneCorsi(stdCtrl);    
        }
        
        // Recupero la pagina con una utenza FTC
        String profFTC = '%FTC%';
        Profile prof = [Select Id From Profile Where Name like :profFTC limit 1];
        User ftcUser = TestMethod_Data.createUser();
        ftcUser.ProfileId = prof.Id;
        //User ftcUser = [Select Id From User Where Z_region_Utente__c = 'R01' and ProfileId = :prof.Id and IsActive = true limit 1];
        system.runAs(ftcUser){
            PageReference pageRef5 = Page.SelezioneCorsi;                    
            Test.setCurrentPage(pageRef5); 
            ApexPages.currentPage().getParameters().put('idNom', nom.Id);
            try{                   
                SelezioneCorsi that5 = new SelezioneCorsi(stdCtrl);
            }catch(Exception e){}    
        }
        */
        
        Test.StopTest();
    }
    
    // A.Franzini: 11.04.2014
    static testMethod void testClassiCORSI_03() {
    
        /* Test CLASSI:
         * CampaignMember_IscrizioneCorso
         */
         
        //Ramona - 11/11/14 - non più utilizzata la funzionalità
        Test.startTest();
        
        Account acc = [select id
                        from Account
                        limit 1];
        
        Contact nom = [select id,Email
                        from Contact
                        limit 1];
        
        List<Campaign> listCorsi = [select id
                                    from Campaign];
        
        CampaignMember_IscrizioneCorso cmic = new CampaignMember_IscrizioneCorso();
        
        Messaging.inboundEmail em = new Messaging.inboundEmail();
        em.plainTextBody = '<0>'+listCorsi[0].Id+'<stop>';
        em.fromAddress = nom.Email;
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        
        cmic.handleInboundEmail(em, env);
        
        //Si richiama il metodo una seconda volta per simulare l'aggioramento del membro campagna
        cmic.handleInboundEmail(em, env);
        
        Test.stopTest();
    }
    
    // A.Franzini: 18.04.2014
    static testMethod void testClassiCORSI_04() {
    
        /* Test CLASSI:
         * SelDettagliStampaMembriCampagna
         */
         
        Test.startTest();
        
        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Campaign());
        SelDettagliStampaMembriCampagna sdsmc = new SelDettagliStampaMembriCampagna(stdCtrl);
        
        // Richiamo i metodi
        sdsmc.print();
        sdsmc.cancel();

        //Copertura stato membro a true
        for(SelDettagliStampaMembriCampagna.statiMembri sm : sdsmc.statiM)
            sm.flag = true;
        sdsmc.print();
        
        //Simulazione eccezione
        sdsmc = new SelDettagliStampaMembriCampagna(null);
        sdsmc.print();
        
        Test.stopTest();
    }
    
    // A.Franzini: 18.04.2014
    static testMethod void testClassiCORSI_05() {
    
        /* Test CLASSI:
         * PrintMembriCorsi
         */
        
        Test.startTest();
        
        Account acc = [select id
                        from Account
                        limit 1];
        
        Contact nom = [select id,Email
                        from Contact
                        limit 1];
        
        List<Campaign> listCorsi = [select id
                                    from Campaign];
        
        Campaign corso = listCorsi[0];
        
        // Inserisco un membro Campagna
        CampaignMember campMemb = new CampaignMember(CampaignId = corso.Id,
                                                    ContactId = nom.Id,
                                                    Status = Cost.STATO_INVITATO,
                                                    Z_Presenza_a_pranzo__c = false);
        insert campMemb;
        
        // Recupero la pagina selezionando INVITATO 
        Map<String,String> mapParams = ApexPages.currentPage().getParameters();
        mapParams.put('idCORSO', corso.Id);
        mapParams.put('Invitato', 'true');
        
        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(new Campaign());
        
        PrintMembriCorsi pmc = new PrintMembriCorsi(stdCtrl);
        
        //Recupero la pagina selezionando ISCRIZIONE
        campMemb.Status = Cost.STATO_ISCRIZIONE;
        update campMemb;
        mapParams.clear();                 
        mapParams.put('idCORSO', corso.Id);
        mapParams.put('Iscrizione', 'true');                                
        pmc = new PrintMembriCorsi(stdCtrl);
        
        // Recupero la pagina selezionando PRANZO
        campMemb.Z_Presenza_a_pranzo__c = true;
        update campMemb;
        mapParams.clear();             
        mapParams.put('idCORSO', corso.Id);
        mapParams.put('Pranzo', 'true');                                
        pmc = new PrintMembriCorsi(stdCtrl);
        
        //Recupero la pagina selezionando PARTECIPAZIONE
        campMemb.Status = Cost.STATO_PARTECIPAZIONE;
        update campMemb;
        mapParams.clear();                 
        mapParams.put('idCORSO', corso.Id);
        mapParams.put('Partecipazione', 'true');                                
        pmc = new PrintMembriCorsi(stdCtrl);
        
        Test.stopTest();
    }
    
    // A.Franzini: 18.04.2014
    static testMethod void testTriggerCORSI_01() {
    
        /* Test TRIGGER:
         * CampaignMember_BI_BU_Aggiorna_Consuntivi_Corsi_Formazione
         * Campaign_AI_Inserimento_Stati_Membri
         * Campaign_BU_Blocca_Modifiche
         * CampaignMember_BD_Blocca_Cancellazione_Corsi_Formazione 
         * CampaignMember_BI_BU_Blocca_Iscrizioni_Corsi_Formazione        
         */
        
        Test.startTest();
        
        Account acc = [select id
                        from Account
                        limit 1];
        
        Contact nom = [select id,Email
                        from Contact
                        limit 1];
        
        // Opero come utente non Amministratore né DCI
        UserRole uR = [select Id
                        from UserRole
                        where Name like: Cost.RVM_LIKE_QUERY limit 1];
                        
        User u = [select Id
                    from User
                    where IsActive = true and UserRoleId = :uR.Id and
                            Z_Utente_Tutor__c = false
                    limit 1];
                    
        System.RunAs(u){
    
            // Inserisco un corso
            Campaign corso = creaCorso();
            insert corso;
            
            corso.Z_CF_Localita__c = 'MILANO';
            try {
                update corso;
            } catch(Exception e) {
                system.debug('ALB - update err: '+e);
            }
            
            // Inserisco un altro corso
            Campaign corso2 = creaCorso();
            insert corso2;
            
            // Invito un partecipante e poi lo cancello
            CampaignMember cm = creaInvitato(corso2, nom);
            cm.Z_Presenza_a_pranzo__c = true;
            try{
                //Simulazione eccezione per utente non autorizzato
                insert cm;
                system.assert(false, 'L\'inserimento deve essere inibito perché utente non autorizzato');
            }catch(Exception e){}
            
        }
        
        // Ritorno utente DSI
        
        // Inserisco un altro corso
        Campaign corsoDel = creaCorso();
        corsoDel.OwnerId = u.Id;
        insert corsoDel;
        
        // Invito un partecipante e poi tento di cancellarlo con un utente NON autorizzato
        CampaignMember cm = creaInvitato(corsoDel, nom);
        cm.Z_Presenza_a_pranzo__c = true;
        insert cm;
        
        System.RunAs(u){
            try{
                delete cm;
                system.assert(false, 'L\'inserimento deve essere inibito perché utente non autorizzato');
            }catch(Exception e){
            
                if(e instanceOf DMLException){
                    System.StatusCode stausCodeVal = e.getDmlType(0);
                    if(stausCodeVal == StatusCode.FIELD_CUSTOM_VALIDATION_EXCEPTION)
                        system.assert(true, 'Ecceione trigger CampaignMember_BD_Blocca_Cancellazione_Corsi_Formazione');
                    else
                        system.assert(false, 'L\'inserimento deve essere inibito perché utente non autorizzato');
                }else
                    system.assert(false, 'L\'inserimento deve essere inibito perché utente non autorizzato');
            }
        }
        
        // Inserisco un altro corso con Chiusura Forzata
        Campaign corso3 = creaCorso();
        corso3.Z_CF_Chiusura_Forzata__c = true;
        insert corso3;
        
        // Provo ad invitare un partecipante
        cm = creaInvitato(corso3, nom);
        insert cm;
         
        // Tolgo la Chiusura Forzata
        corso3.Z_CF_Chiusura_Forzata__c = false;
        update corso3;
        
        delete cm;
        // Invito un partecipante
        cm = creaInvitato(corso3, nom);
        insert cm;
        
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
         
        // Metto il partecipante da Invitato a Iscritto e poi a Partecipato
        cm.Z_Presenza_a_pranzo__c = false;
        cm.Status = Cost.STATO_ISCRIZIONE;
        try {
            update cm;
        }catch(Exception e) {
            system.debug('ALB - errcm3: '+e);
        }         
        
        cm.Status = Cost.STATO_PARTECIPAZIONE;
        try {
            update cm;
        }catch(Exception e) {
            system.debug('ALB - errcm3: '+e);
        }
        
         
        Test.stopTest();
    }
    
    public static CampaignMember creaInvitato(Campaign camp, Contact nom){
        
        return new CampaignMember(CampaignId    = camp.Id,
                                    ContactId   = nom.Id,
                                    Status      = Cost.STATO_INVITATO);
        
    }
    
    public static CampaignMember creaInvitato(Campaign camp, Lead lea){
        
        return new CampaignMember(CampaignId    = camp.Id,
                                    LeadId      = lea.Id,
                                    Status      = Cost.STATO_INVITATO);
        
    }
    
    public static Campaign creaCorso(){
        
        return new Campaign(Name = 'PROVA trigger',
                            Status = Cost.STATO_INVITATO,
                            StartDate = date.Today() + 30,
                            Type = Cost.TIPO_CAMPAGNE,
                            Z_CF_Localita__c = 'VARESE',
                            Z_CF_MaxPart__c = 100,
                            Z_CF_Selezionato__c = true);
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
        
        //Creazione custom setting per escludere campagna privacy contatto
        TestMethod_Data.createCampaignCustomSetting();
        
        //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        // 13/01/2016   -   Rotatori    - Aggiunto campo Z_MacroCat__c
        acc.Z_MacroCat__c=Cost.MACROCAT_IQ;
        insert acc;
        
        //Creazione Contatto
        Contact nom         = TestMethod_Data.creaContact(acc);
        nom.Email           = 'x.y@z.it';
        insert nom;
        
        //Creazione Campagne
        List<Campaign> listCamp = new List<Campaign>();
        
        //Corso con stato invitato
        Campaign corso = TestMethod_Data.createCampaign();
        corso.Status = Cost.STATO_INVITATO;
        corso.StartDate = date.Today() + 30;
        corso.Type = Cost.TIPO_CAMPAGNE;
        corso.Z_CF_Localita__c = 'MILANO';
        corso.Z_CF_MaxPart__c = 100;
        corso.Z_CF_Selezionato__c = true;
        listCamp.add(corso);
        
        //Corso con stato iscrizione
        Campaign corsoIscr = TestMethod_Data.createCampaign();
        corsoIscr.Status = Cost.STATO_ISCRIZIONE;
        corsoIscr.StartDate = date.Today() + 30;
        corsoIscr.Type = Cost.TIPO_CAMPAGNE;
        corsoIscr.Z_CF_Localita__c = 'MILANO';
        corsoIscr.Z_CF_MaxPart__c = 100;
        corsoIscr.Z_CF_Selezionato__c = false;
        listCamp.add(corsoIscr);
        
        VariabiliStatiche.runInserimentoStatiMembri = false;
        insert listCamp;
        
        List<Schema.PickListEntry> listPE = getAllCampignMemberStatus();
        
        //Creazione stati membri campagna
        List<CampaignMemberStatus> listCMSAll = new List<CampaignMemberStatus>();
        for(Campaign campTmp: listCamp)
            createSampleCampaignMemberStatus(campTmp, listPE, listCMSAll);
        
        insert listCMSAll;
        
    }
    
    public static List<Schema.PickListEntry> getAllCampignMemberStatus(){
        
        List<Schema.PickListEntry> listPE = new List<Schema.PickListEntry>();
        
        //Estrazione elecno stati membri campagna
        for(Schema.PickListEntry pe: CampaignMember.status.getDescribe().getPicklistValues())
            if(pe.isActive())
                listPE.add(pe);
                
        return listPE;
    }
    
    public static void createSampleCampaignMemberStatus(Campaign camp, List<Schema.PickListEntry> listPE, List<CampaignMemberStatus> listCMStatus){
        
        integer size = listPe.size();
        //Aggiungo +10 per eludere valori standard
        size = size+10;
        
        integer sortOrder = size;
        
        for(Schema.PickListEntry pe: listPE){
            
            listCMStatus.add(new CampaignMemberStatus(
                                        CampaignId      = camp.id,
                                        Label           = Cost.STATO_INVITATO,
                                        IsDefault       = false,
                                        HasResponded    = true,
                                        SortOrder       = sortOrder));
            sortOrder--;
            
        } //for(Schema.PickListEntry pe
    }
}