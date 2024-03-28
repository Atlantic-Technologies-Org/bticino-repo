@IsTest(SeeAllData=true)
private class Test_Documenti_WEA {
    
    /* ********************************************** *
* Test di CLASSI e TRIGGER di Z_WEA_Documenti__c *
* ********************************************** */
    
    //AlbertoF:03.02.2014
    @IsTest
    static void testClassiDocWEA01() {
        
        /* Test CLASSE:
        * Allega_Documenti_WEA
        *
        * CONDIZIONI:
        * creo un Account e gli inserisco una Destinazione Merce, forzo il cliente SEG ed eseguo i metodi
        */
        
        // Creo un cliente
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC for testClassiDOCWEA';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '1122334455';
        acc.Z_Codice_Fiscale__c = '1122334455';
        acc.BillingStreet = 'VIA test1';
        insert acc;
        
        // Recupero la pagina di inserimento Doc WEA
        PageReference pageRef = Page.Allega_Documenti_WEA;                    
        Test.setCurrentPage(pageRef);                    
        ApexPages.currentPage().getParameters().put('id', acc.Id);                                
        
        User u1 = [SELECT Id FROM User WHERE UserRole.Name LIKE 'SEG-%' AND IsActive = TRUE  LIMIT 1];
        System.debug('#####MIRKOSIMONE::u1:'+u1);
        System.runAs(u1){
            
            Allega_Documenti_WEA that = new Allega_Documenti_WEA(new ApexPages.StandardController(new Z_WEA_Documenti__c()));
            
            // Inserisco una Banca PROCESSATA per l'account
            Z_Banca_Cliente_Fatturabile__c ba = new Z_Banca_Cliente_Fatturabile__c();
            ba.Z_Account__c = acc.Id; 
            ba.Z_Operazione__c = '01-Nuova Banca';
            ba.Z_IBAN__c = 'IT12L1234512345123456789012';
            ba.Name = 'BBB';
            ba.Z_Stato_Banca__c = false;
            try {
                insert ba;
            } catch (Exception e) {
                System.debug('ALB ba - '+e);
            }    
            that.startIns();
            
            // Inserisco una Macrofamiglia PROCESSATA per l'account
            //UserRole uRf = [Select Id, Name From UserRole Where Name like 'FTC-MKT-%'];
            User uf = [SELECT Id FROM User WHERE UserRole.Name LIKE 'SEG-%' LIMIT 1];
            Z_Macrofamiglia_Fatturata__c mf = new Z_Macrofamiglia_Fatturata__c();
            mf.Z_Account__c = acc.Id; 
            mf.Z_Operazione__c = 'Nuova Macrofamiglia';
            mf.Z_Macrofamiglia__c = 'CIVILE (CIV.)';
            mf.Z_Stato_MacroFam__c = true;     
            mf.Z_FTC_Assegnato__c = uf.Id;
            mf.Z_Stato_MacroFam__c = false;
            try {
                insert mf;
            } catch (Exception e) {
                System.debug('ALB mf - '+e);
            }    
            that.startIns();
            
            // Inserisco una Destinazione merce NON PROCESSATA per l'account e riprovo
            Z_Destinazioni_Merce__c dm = new Z_Destinazioni_Merce__c();
            dm.Account__c = acc.Id; 
            dm.Z_Stato_DestMerce__c = false;
            dm.Z_DM_Indirizzo__c = 'xxx';
            dm.Z_DM_Ragione_Sociale__c = 'yyy';
            insert dm;
            that.startIns();
            
            // Forzo il cliente con ruolo SEG
            //UserRole uR = [Select Id, Name From UserRole Where ];
            //        User u = [Select Id From User Where UserRole.Name like 'SEG-%' and isActive = true  limit 1];
            //        System.RunAs(u){
            that.startIns();
            that.save();
            
            // Salvo dopo aver selezionato una carta diversa da 'Pdf Carta Intestata'
            that.docWea.Z_Tipo_Documenti__c = 'Pdf Carta NON Intestata';            
            that.save();
            //        }
            that.save();       
            that.cancel();
        }        
    }

    @IsTest
    static void testTriggerDOCWEA01() {
        
        // Test TRIGGER:
        // WEA_Documenti_BU_BD_Blocca_Modifiche_Cancellazioni
        // Attachment_WEA_Documenti_BI_BU_BD_Blocca_Ins_Mod_Canc
        // Note_WEA_Documenti_BI_BU_BD_Blocca_Ins_Mod_Canc
        //
        // CONDIZIONI
        //come utente SEG creo un Account, gli inserisco una Destinazione Merce ed un Documento WEA
        // inserisco anche una Nota ed un Allegato al Documento WEA
        // cancello Nota, Allegato ed infine il Documento WEA
        //
        // Opero come utente SEG
        //UserRole uR = [Select Id, Name From UserRole Where Name = 'SEG-R02' limit 1];

        User u = [SELECT Id, Name FROM User WHERE UserRole.Name LIKE 'SEG-%' AND IsActive = TRUE LIMIT 1];
        Attachment att = [SELECT Id, Body FROM Attachment LIMIT 1];

        System.runAs(u){
            
            // Creo un cliente
            Account acc = TestMethod_Data.createAccount();
            acc.Name='ACC1 for testClassiDOCWEA';
            acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
            acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
            acc.Z_Stato_Fatt__c = true;
            acc.Z_Partita_IVA__c = '1212121212';
            acc.Z_Codice_Fiscale__c = '1212121212';
            acc.BillingStreet = 'VIA test2';
            insert acc;
            
            // Inserisco una Destinazione merce per l'account
            Z_Destinazioni_Merce__c dm = new Z_Destinazioni_Merce__c();
            dm.Account__c = acc.Id; 
            dm.Z_Stato_DestMerce__c = false;
            dm.Z_DM_Indirizzo__c = 'xxx';
            dm.Z_DM_Ragione_Sociale__c = 'yyy';
            insert dm;
            
            // Inserisco un Documento WEA per quella Destinazione Merce
            Z_WEA_Documenti__c docWea = new Z_WEA_Documenti__c();
            docWea.Z_Tipo_Documenti__c = Cost.DOCWEA_CARTA_INTESTATA;
            docWea.Z_Utente_Inseritore__c = UserInfo.getName();
            docWea.Account__c = acc.Id;
            try{ 
                insert docWea; 
            } catch (Exception e) {
                System.debug('ALB docWea - '+e);
            }
        }

        //User currentUser = [select UserRoleId from User where Id = :UserInfo.getUserId()];
        //List<UserRole> uR = [Select Id, Name From UserRole Where Name LIKE 'SEG-%'];
        //currentUser.UserRoleId=uR[0].Id;
        //update currentUser;
        // Ripeto come AMMINISTRATORE
        // Creo un cliente
        Account acc = TestMethod_Data.createAccount();
        acc.Name='ACC1 for testClassiDOCWEA';
        acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
        acc.Z_Stato_Fatt__c = true;
        acc.Z_Partita_IVA__c = '1212121212';
        acc.Z_Codice_Fiscale__c = '1212121212';
        acc.BillingStreet = 'VIA test2';
        insert acc;

        // Inserisco una Destinazione merce per l'account
        Z_Destinazioni_Merce__c dm = new Z_Destinazioni_Merce__c();
        dm.Account__c = acc.Id;
        dm.Z_Stato_DestMerce__c = false;
        dm.Z_DM_Indirizzo__c = 'xxx';
        dm.Z_DM_Ragione_Sociale__c = 'yyy';
        insert dm;

        // Inserisco un Documento WEA per quella Destinazione Merce
        Z_WEA_Documenti__c docWea = new Z_WEA_Documenti__c();
        docWea.Z_Tipo_Documenti__c = /*Cost.DOCWEA_CARTA_INTESTATA*/ 'EVIDENZA CONTROLLO SOX';
        docWea.Z_Utente_Inseritore__c = UserInfo.getName();
        docWea.Account__c = acc.Id;
        try{
            insert docWea;
        } catch (Exception e) {
            System.debug('###MIRKOSIMONE::docWea - '+e);
        }
        //System.RunAs(u){
            Test.startTest();
            // Inserisco una Nota ed un Allegato al Documento WEA (devo farlo come DSI o GDPE essendo una anagrafica Base)
            Note n = new Note();
            n.Title = 'xxx';
            n.ParentId = docWea.Id;
            insert n;
            Attachment a = new Attachment();
            a.Body = att.Body;
            a.Name = 'yyy';
            a.ParentId = docWea.Id;
            insert a;
            
            // Cancello la Nota
            try {
                delete n;
            } catch (Exception e) {
                System.debug('ALB n - '+e);
            }
            
            // Cancello l'Allegato
            try {
                delete a;
            } catch (Exception e) {
                System.debug('ALB a - '+e);
            }
            
            // Cancello il documento
            try {
                delete docWea;
            } catch (Exception e) {
                System.debug('ALB docWEA - '+e);
            }
            Test.stopTest();
        //}//MMARINELLI
    }

    @IsTest
    static void testTriggerDOCWEA02() {
        
        //UserRole uR = [Select Id, Name From UserRole Where Name = 'SEG-R02' limit 1];
        User u = [SELECT Id, NAME from User where UserRole.NAME like 'SEG-%' AND IsActive = true limit 1];
        System.runAs(u){
            // Cerco un cliente in WEA e gli inserisco un DocWEA
            List<ProcessInstance> lpi = [SELECT CreatedDate, TargetObject.Name, CreatedById, CreatedBy.Name
                                         FROM ProcessInstance 
                                         WHERE TargetObject.Type='Account' AND Status='Pending' LIMIT 1];
            if(!lpi.isEmpty()) {
                
                Account acc1 = new Account();
                
                for(ProcessInstance pi : lpi) {
                    acc1.Id = pi.TargetObjectId;
                }
                
                Z_WEA_Documenti__c docWeaNew = new Z_WEA_Documenti__c();
                docWeaNew.Z_Tipo_Documenti__c = Cost.DOCWEA_CARTA_INTESTATA;
                docWeaNew.Z_Utente_Inseritore__c = UserInfo.getName();
                docWeaNew.Account__c = acc1.Id;
                try{ 
                    insert docWeaNew; 
                } catch (Exception e) {
                    System.debug('ALB docWeaNew - '+e);
                }
            }
        }
        
        Test.startTest();
        User uGDPE = [SELECT Id, NAME from User where Alias = :Cost.DOCWEA_ALIAS_UTEGDPE AND IsActive = true limit 1];
        System.runAs(uGDPE){
            // Cerco un cliente in WEA e gli inserisco un DocWEA
            List<ProcessInstance> lpi2 = [SELECT CreatedDate, TargetObject.NAME, CreatedById, CreatedBy.NAME
                                          from ProcessInstance
                                          where TargetObject.type='Account' AND Status='Pending' limit 1];
            if(!lpi2.isEmpty()) {
                
                Account acc2 = new Account();
                
                for(ProcessInstance pi : lpi2) {
                    acc2.Id = pi.TargetObjectId;
                }
                
                Z_WEA_Documenti__c docWeaNew2 = new Z_WEA_Documenti__c();
                docWeaNew2.Z_Tipo_Documenti__c = 'Evidenza Controllo SOX';
                docWeaNew2.Z_Utente_Inseritore__c = UserInfo.getName();
                docWeaNew2.Account__c = acc2.Id;
                try{ 
                    insert docWeaNew2; 
                } catch (Exception e) {
                    System.debug('ALB docWeaNew2 - '+e);
                }
                /*
Note n1 = new Note();
n1.Title = 'xxx';
n1.ParentId = docWeaNew2.Id;
insert n1;            
Attachment a1 = new Attachment();
a1.Body = att.Body;
a1.Name = 'yyy';
a1.ParentId = docWeaNew2.Id;
insert a1; 
*/               
            }
        } 
        Test.stopTest();
        
    }

    @IsTest
    static void testTriggerDOCWEA04() {
        
        //Test TRIGGER:
        // Attachment_WEA_Documenti_BI_BU_BD_Blocca_Ins_Mod_Canc
        //
        //CONDIZIONI
        //come utente SEG creo un Account, gli inserisco una Destinazione Merce ed un Documento WEA
        //inserisco anche una Nota ed un Allegato al Documento WEA
        //cancello Nota, Allegato ed infine il Documento WEA
        //
        // Opero come utente SEG
        //UserRole uR = [Select Id, Name From UserRole Where Name = 'SEG-R02' limit 1];
        User u = [SELECT Id, NAME from User where UserRole.NAME like 'SEG-%' AND IsActive = true limit 1];
        //Attachment att = [Select Id, Body From Attachment limit 1];    
        
        
        
        System.runAs(u){
            
            // Creo un cliente
            Account acc = TestMethod_Data.createAccount();
            acc.NAME='ACC1 for testClassiDOCWEA';
            acc.Z_Macrocategoria_BT__c=Cost.MACROCATEGORIA_IQ;
            acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
            acc.Z_Stato_Fatt__c = true;
            acc.Z_Partita_IVA__c = '1212121212';
            acc.Z_Codice_Fiscale__c = '1212121212';
            acc.BillingStreet = 'VIA test2';
            acc.Z_Tipo_Variazione_in_WEA__c='Variazione Anagrafiche Standard';
            acc.ADSF__Validation_Status__c='Validated';
            insert acc;
            
            // Inserisco una Destinazione merce per l'account
            Z_Destinazioni_Merce__c dm = new Z_Destinazioni_Merce__c();
            dm.Account__c = acc.Id; 
            dm.Z_Stato_DestMerce__c = false;
            dm.Z_DM_Indirizzo__c = 'xxx';
            dm.Z_DM_Ragione_Sociale__c = 'yyy';
            insert dm;
            
            Test.startTest();
            
            // Inserisco un Documento WEA per quella Destinazione Merce
            Z_WEA_Documenti__c docWea = new Z_WEA_Documenti__c();
            docWea.Z_Tipo_Documenti__c = Cost.DOCWEA_CARTA_INTESTATA;
            docWea.Z_Utente_Inseritore__c = UserInfo.getName();
            docWea.Account__c = acc.Id;
            
            try{ 
                insert docWea; 
            } catch (Exception e) {
                System.debug('ALB docWea - '+e);
            }
            
            delete[SELECT Id from UserPermission__c];
            insert new UserPermission__c (AbilitaDOCWEA_ESTERO__c = true);
            
            try{ 
                insert docWea; 
            } catch (Exception e) {
                System.debug('ALB docWea - '+e);
            }
            
            acc.RecordTypeId = [SELECT Id, NAME from RecordType where DeveloperName = 'Cliente_Non_Attivo'].Id;
            update acc;
            
            try{ 
                insert docWea; 
            } catch (Exception e) {
                System.debug('ALB docWea - '+e);
            }
            acc.RecordTypeId = [SELECT Id, NAME from RecordType where NAME = 'Anagrafica WEA'].Id;
            acc.KYC_FatturatoPotenziale__c=1;
            update acc;
            
            insert docWea;
            
            //Avvio il processo di approvazione
            //Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
            //req.setObjectId(acc.Id);
            //Approval.process(req);
            
            Z_WEA_Documenti__c docWea1 = docWea.clone(false,false);
            
            try{ 
                insert docWea1; 
            } catch (Exception e) {
                System.debug('ALB docWea - '+e);
            }
            
            Test.stopTest();
        }
    }
}