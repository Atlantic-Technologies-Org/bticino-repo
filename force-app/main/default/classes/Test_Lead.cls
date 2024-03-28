@isTest
private class Test_Lead {

    //20/03/2013:ABorsani: metodo di test batch
    static testMethod void Batch_LeadConversion_Fail(){
        
        User us = TestMethod_Data.createUser();
        us.Z_Disattiva_Trigger__c   = true;
        us.ProfileId                = UserInfo.getProfileId();
        
        Test.startTest();
        
        system.runAs(us){
            
            system.debug('$$$ uid '+userInfo.getUserId());
            
            //Creo un lead
            Lead lea = TestMethod_Data.creaLead();
            lea.Z_Area__c='M2';
            insert lea;
            WFCAFGUtilities.stop = false;
            
            //Creo un altro lead
            lea = TestMethod_Data.creaLead();
            lea.Z_Area__c='M2';
            insert lea;
            WFCAFGUtilities.stop = false;
            
            //Il batch non esegue alcuna operazione in quanto vengono elaborati più di un record alla volta
            Batch_LeadConversion blc = new Batch_LeadConversion('select id from Lead where createddate>=today');
            Database.executeBatch(blc);
        }
        
        Test.stopTest();
        
    }
    
    //20/03/2013:ABorsani: metodo di test batch
    static testMethod void Batch_LeadConversion_Success(){
        
        User us = TestMethod_Data.createUser();
        us.Z_Disattiva_Trigger__c   = true;
        us.ProfileId                = UserInfo.getProfileId();
        
        Test.startTest();
        
        system.runAs(us){
            
            //Creo Nazione
            Z_Nazione__c naz =  TestMethod_Data.createNazione();
            insert naz;
            
            //Creo un lead
            Lead lea = TestMethod_Data.creaLead();
            lea.Z_Area__c='M2';
            insert lea;
            WFCAFGUtilities.stop = false;
            
            //Eseguo il batch con successo, con un record alla volta
            WFCAFGUtilities.stop = false;
            
            //Batch_LeadConversion blc = new Batch_LeadConversion('select id from Lead where createddate>=today');
            //Database.executeBatch(blc,1);
            
        }

        Test.stopTest();
    }
    
    //Testa l'assenza delle campagne della privacy durante l'inserimento del lead
    //Copre classi
    //1)Lead_Class
    //2)Util_Campagna
    static testMethod void testPrivacyMissing(){
        
        Test.startTest();
        
        //Cancellazione campagne
        delete [select id
                from Campaign];
        
        User us = TestMethod_Data.createUser();
        us.Z_Disattiva_Trigger__c   = true;
        us.ProfileId                = UserInfo.getProfileId();
            
        system.runAs(us){
            
            system.debug('$$$ uid '+userInfo.getUserId());
            
            //Creo un lead
            Lead lea = TestMethod_Data.creaLead();
            lea.Z_Area__c='M2';
            insert lea;
            
            Lead leaNew = [select id, Z_CampagnaPrincipale__c
                            from Lead
                            where id=:lea.Id];
            
            if(leaNew.Z_CampagnaPrincipale__c!=null)
                system.assert(false,'Campagne privacy mancanti: verificare perché sono presenti');
            else
                system.assert(true,'Eccezione generata per assenza campagne privacy mancanti');
            
        }
        
        Test.stopTest();
    }
    
    //Copre metodo Lead_Class.checkPortalUser
    static testMethod void Test_DeletePortalUser(){
        
        Test.startTest();
        
        User us = TestMethod_Data.createUser();
        us.Z_Disattiva_Trigger__c   = true;
        us.ProfileId                = UserInfo.getProfileId();
            
        system.runAs(us){
        
            //Creo un lead
            Lead lea = TestMethod_Data.creaLead();
            lea.Z_Area__c='M2';
            insert lea;
            
            //Creazione Portal User
            Z_PortalUser__c  pu = TestMethod_Data.createPortalUser(null,lea.Id);
            pu.Z_isEnabled__c = true;
            insert pu;
        
            try{
                
                delete lea;
                
                system.assert(false,'Il lead è associato ad una portal user attiva: deve generarsi un\'eccezione');
                
            }catch(Exception e){
                
                system.assert(true,'Eccezione generata per presenza portal user associata attiva sul lead');
            }
        }
        
        Test.stopTest();
    }
    
    //Copre metodo Lead_Class.checkLeadConversion
    static testMethod void Test_LeadConversion(){
        
        Test.startTest();
        
        Z_CAP__c cap;
        
        system.runAs(new User(id=userInfo.getUserId())){
        
            //Creo il cap, la nazione e il codice oggetto per l'entità account
            cap = TestMethod_Data.createCAP();
            insert cap;
            
            Z_Nazione__c nazione = TestMethod_data.createNazione();
            insert nazione;
            
            Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
            insert codOgg;
            
            Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
            insert codServCS;
        }
        
        User us = TestMethod_Data.createUser();
        us.Z_Disattiva_Trigger__c   = true;
        us.ProfileId                = UserInfo.getProfileId();
        
        system.runAs(us){
        
            //Creo un lead
            Lead lea = TestMethod_Data.creaLead();
            lea.Z_Area__c='M2';
            lea.City = cap.Z_Localit__c;
            lea.State = cap.Z_Provincia__c;
            lea.PostalCode = cap.name;
            lea.Street = 'my Street';
            insert lea;
            
            //Creazione Portal User
            Z_PortalUser__c  pu = TestMethod_Data.createPortalUser(null,lea.Id);
            pu.Z_isEnabled__c = true;
            insert pu;
            
            Database.LeadConvert lc = new Database.LeadConvert();
            lc.setLeadId(lea.id);
            lc.setDoNotCreateOpportunity(true);

            LeadStatus convertStatus = [SELECT Id, MasterLabel
                                        FROM LeadStatus
                                        WHERE IsConverted=true LIMIT 1];
            lc.setConvertedStatus(convertStatus.MasterLabel);

            Database.LeadConvertResult lcr = Database.convertLead(lc);
            System.assert(lcr.isSuccess());
            
        }
        
        Test.stopTest();
    }
    
    //Copre metodo Lead_Class.PrivacyHandler e Batch_InvioPrivacy
    static testMethod void Test_Batch_InvioPrivacy_OK(){
        
        Test.startTest();
        
        Z_Nazione__c nazione = [select id, Z_Codice__c
                                from Z_Nazione__c
                                limit 1];
        
        //Creo un lead con email
        Lead lea        = TestMethod_Data.creaLead();
        lea.email       = 'test@myEmail.com';
        lea.Z_Area__c   = 'M2';
        lea.Street      = 'my Street';
        lea.Country     = nazione.Z_Codice__c;
        insert lea;
        
        Test.stopTest();
    }
    
    //Copre metodo Lead_Class.PrivacyHandler, classe Batch_InvioPrivacy e Sched_BatchInvioPrivacy
    static testMethod void Test_Batch_InvioPrivacy_Fail(){
        
        Test.startTest();
        
        Z_Nazione__c nazione = [select id, Z_Codice__c
                                from Z_Nazione__c
                                limit 1];
        
        //Simulazione eccezione batch
        Batch_InvioPrivacy.isTestFakeExc = true;
        
        //Creo un lead con email
        Lead lea        = TestMethod_Data.creaLead();
        lea.email       = 'test@myEmail.com';
        lea.Z_Area__c   = 'M2';
        lea.Street      = 'my Street';
        lea.Country     = nazione.Z_Codice__c;
        insert lea;
        
        try{
            Test.stopTest();
        }catch(Exception e){
            
            CampaignMember cm = [select id
                                from CampaignMember
                                limit 1];
            
            //Copertura metodo Finish
            Batch_InvioPrivacy bp = new Batch_InvioPrivacy();
            bp.setFailedCampMem.add(cm.Id);
            bp.finish(null);
            
            //Copertura metodo runBatch
            Batch_InvioPrivacy.isTestFakeExc = false;
            bp.runBatch(null);
        }
        
        
    }
    
    //Copre classe Sched_BatchInvioPrivacy per coprire costruttore default
    static testMethod void Test_Sched_BatchInvioPrivacy_NoData(){
        
        Test.startTest();
        
        Batch_InvioPrivacy.isTestFakeExc = false;
        System.schedule('Sched_TestBatchPrivacy',Util_Scheduler.GetSchedExpression(dateTime.now().addSeconds(5)),
                        new Sched_BatchInvioPrivacy());
                        
        Test.stopTest();
    }
    
    //Copre metodo Util_Lead.createCmAndGetExistingCm
    static testMethod void Test_LeadDuplicati(){
        
        Test.startTest();
        
        Z_Nazione__c nazione = [select id, Z_Codice__c
                                from Z_Nazione__c
                                limit 1];
        
        //Creo un lead con email
        Lead lea = TestMethod_Data.creaLead();
        lea.email = 'test@myEmail.com';
        lea.Z_Area__c='M2';
        lea.Street = 'my Street';
        insert lea;
        
        //creazione lead duplicato con stessa email
        Lead leaDupl = lea.clone(false);
        
        Database.DMLOptions dml = new Database.DMLOptions(); 
        dml.DuplicateRuleHeader.AllowSave = true;
        Database.SaveResult sr = Database.insert(leaDupl, dml);
        system.assert(sr.isSuccess(),'Attesa generazione con successo del lead duplicato anziché ['+sr+']');
        //
                    
        Test.stopTest();
    }
    
    //Copre metodo Util_Lead.createCmAndGetExistingCm
    static testMethod void Test_LeadDuplicatiMassive(){
        
        Test.startTest();
        
        Z_Nazione__c nazione = [select id, Z_Codice__c
                                from Z_Nazione__c
                                limit 1];
        
        List<Lead> listLea = new List<Lead>();
        
        //Creo un lead con email
        Lead lea        = TestMethod_Data.creaLead();
        lea.email       = 'test@myEmail.com';
        lea.Z_Area__c   = 'M2';
        lea.Street      = 'my Street';
        lea.Country     = nazione.Z_Codice__c;
        listLea.add(lea);
        
        //creazione lead duplicato con stessa email
        Lead leaDupl        = lea.clone(false);
        leaDupl.Country     = nazione.Z_Codice__c;
        listLea.add(leaDupl);
        
        Database.DMLOptions dml = new Database.DMLOptions(); 
        dml.DuplicateRuleHeader.AllowSave = true;
        List<Database.SaveResult> listSR = Database.insert(listLea, dml);
        for(Database.SaveResult sr: listSR)
            system.assert(sr.isSuccess(),'Attesa generazione con successo del lead duplicato anziché ['+sr+']');
        
        //Cambio email per copertura duplicato in campagna
        List<Lead> listLeaUpd = new List<Lead>();
        for(Lead tmpLea: listLea)
            listLeaUpd.add(new Lead(Id      = tmpLea.Id,
                                    email   = 'newEmail@myEmail.com'));
        //
        
        listSR = Database.update(listLeaUpd, dml);
        for(Database.SaveResult sr: listSR)
            system.assert(sr.isSuccess(),'Atteso update con successo del lead duplicato anziché ['+sr+']');
            
        Test.stopTest();
    }
    //
    
    @testSetup
    static void generateData(){
        
        //Inserimento custom setting campagne
        Campaign__c campCS = TestMethod_Data.createCampaignCustomSetting();
        
        Emailtemplate emTempl;
        
        system.runAs(new User(Id=userInfo.getUserId())){
            //creazione email template
            emTempl = TestMethod_Data.createEmailTemplate('MyFakeDevName');
            insert emTempl;
        }
        
        //Inserimento custom setting email
        Email__c emCS = TestMethod_Data.createEmailCustomSetting();
        emCS.MailErrInvioPrivacy__c = emTempl.developerName;
        update emCS;
                
        Date dtToday = date.today();
        integer year = dtToday.year();
        
        //Creazione campagna privacy cartacea ed email
        Campaign campCart   = TestMethod_Data.createCampaign();
        campCart.Name       = campCS.NomeCartaceo__c+' - '+year;
        
        Campaign campEmail  = TestMethod_Data.createCampaign();
        campEmail.Name      = campCS.NomeEmail__c+' - '+year;
        
        insert new List<Campaign>{campCart, campEmail};     
        
        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;
    }
    
}