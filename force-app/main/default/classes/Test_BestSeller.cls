@istest
private class Test_BestSeller {

/*
*  Il portale a cui fanno riferimento è il BTicino Rewarding
*/

  /*---------------------------------------------------------------------------------*/    
  // TEST METHOD della classe: Cases_BestSeller 
  // Ramona - 10.03.2015
  /*---------------------------------------------------------------------------------*/    
 static testMethod void Case_BestSeller_Test() 
    {
        
        
         //Creo un utente appartenente a tale region
        User myUser = TestMethod_Data.createUser();
      
        myUser.ProfileId = UserInfo.getProfileId();
        
        system.runAs(myUser){
            // Creazione Custom Setting per invio email
            TestMethod_Data.createEmailCustomSetting(); 
            
            UserPermission__c upcs = new UserPermission__c(Z_BypassDisattivaTrigger__c = true,
        												setupOwnerId = userinfo.getOrganizationId());
        	insert upcs;     
        }
        
        
        
        //Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;
        
        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;
        
        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
        
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        acc.OwnerId = UserInfo.getUserId();
        insert acc;
        
        //Creazione custom setting campagne per la privacy dei contatti
        TestMethod_Data.createCampaignCustomSetting();
        
        //Creazione Contatto
        Contact con;
        con = TestMethod_Data.createContact();
        con.AccountId = acc.Id;
        con.Z_Stato_Nominativo__c = 'Attivo';
        insert con;
          
        
        // [1] - Imposto i parametri e invoco il metodo per inviare la mail
        Case_BestSeller bs = new Case_BestSeller();
        Messaging.InboundEmail email = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();  
        email.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6>mail@libero.it<7>NOME<8>COGN<9>ESIGENZA<10>1111<11>' + acc.Id + '<12><13><14><stop>';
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
         try{bs.handleInboundEmail(email, env);}
        	catch (Exception e){}
               
        // [2] - Imposto i parametri e invoco il metodo per inviare la mail
        Case_BestSeller bs2 = new Case_BestSeller();
        Messaging.InboundEmail email2 = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env2 = new Messaging.InboundEnvelope();
        email2.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6>mail@libero.it<7>NOME<8>COGN<9>ESIGENZA<10>1111<11>' + con.Id + '<12><13><14><stop>';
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
        
        // [3] - Imposto i parametri e invoco il metodo per inviare la mail (quadri)
        Case_BestSeller bs3 = new Case_BestSeller();
        Messaging.InboundEmail email3 = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env3 = new Messaging.InboundEnvelope();
        email3.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6>mail@libero.it<7>NOME<8>COGN<9>ESIGENZA<10>Quadri<11><12><13><14><stop>';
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
        
        // [4] - Imposto i parametri e invoco il metodo per inviare la mail (mh)
        Case_BestSeller bs4 = new Case_BestSeller();
        Messaging.InboundEmail email4 = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env4 = new Messaging.InboundEnvelope();
        email4.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6>mail@libero.it<7>NOME<8>COGN<9>ESIGENZA<10>MH<11><12><13><14><stop>';
        email4.fromAddress = 'PIPPO@PLUTO.COM';
        email4.subject = 'BestSeller_Prev'; 

        // Allego un file di testo
        List<Messaging.InboundEmail.TextAttachment> objList4 = new List<Messaging.InboundEmail.TextAttachment>();        
        Messaging.InboundEmail.TextAttachment obj4 = new Messaging.InboundEmail.TextAttachment();
        obj4.body = 'test';
        obj4.fileName = 'test.txt';
        obj4.mimeTypeSubType = 'text';
        obj4.charset = 'utf-8';
        objList4.add(obj4);
        email4.textAttachments = objList4;
        
        // Invio la mail [4]
        bs4.handleInboundEmail(email4, env4);
        
        // [5] - Imposto i parametri e invoco il metodo per inviare la mail (Videocit_Tvcc)
        Case_BestSeller bs5 = new Case_BestSeller();
        Messaging.InboundEmail email5 = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env5 = new Messaging.InboundEnvelope();
        email5.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6>mail@libero.it<7>NOME<8>COGN<9>ESIGENZA<10>Videocit_Tvcc<11><12><13><14><stop>';
        email5.fromAddress = 'PIPPO@PLUTO.COM';
        email5.subject = 'BestSeller_Prev'; 

        // Allego un file di testo
        List<Messaging.InboundEmail.TextAttachment> objList5 = new List<Messaging.InboundEmail.TextAttachment>();        
        Messaging.InboundEmail.TextAttachment obj5 = new Messaging.InboundEmail.TextAttachment();
        obj5.body = 'test';
        obj5.fileName = 'test.txt';
        obj5.mimeTypeSubType = 'text';
        obj5.charset = 'utf-8';
        objList5.add(obj5);
        email5.textAttachments = objList5;
        
        // Invio la mail [5]
        bs5.handleInboundEmail(email5, env5);
   
    
    // [6] - Imposto i parametri e invoco il metodo per inviare la mail (Nuvo)
        Case_BestSeller bs6 = new Case_BestSeller();
        Messaging.InboundEmail email6 = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env6 = new Messaging.InboundEnvelope();
        email6.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6>mail@libero.it<7>NOME<8>COGN<9>ESIGENZA<10>Nuvo<11>' + con.Id + '<12><13><14>1<stop>';
        email6.fromAddress = 'PIPPO@PLUTO.COM';
        email6.subject = 'MyBticino_prev_Nuvo';      

        // Allego un file di testo
        List<Messaging.InboundEmail.TextAttachment> objList6 = new List<Messaging.InboundEmail.TextAttachment>();
        Messaging.InboundEmail.TextAttachment obj6 = new Messaging.InboundEmail.TextAttachment();
        obj6.body = 'test';
        obj6.fileName = 'test.txt';
        obj6.mimeTypeSubType = 'text';
        obj6.charset = 'utf-8';
        objList6.add(obj6);
        email6.textAttachments = objList6;

        
        
        //Creo il caso [7]
        Case tkt = new Case();                 
        tkt.Z_Utente_Finale_RagSoc__c = 'Rag_Soc';        
        tkt.AccountId = acc.Id;        
        tkt.Z_Caso_Servizio__c = 'Problema Prodotto';        
        tkt.Z_Caso_Oggetto__c = 'ZED BO Prevendita';        
        tkt.Status = 'Da Assegnare';
        tkt.Origin = 'Servizi WEB';
        tkt.Z_Caso_Servizio__c = 'Preventivi My Home';
        tkt.Z_Caso_Oggetto__c = 'ZED BO Preventivazione Domotica/Sistemi Integrati'; 
        tkt.Priority = 'Standard';
        tkt.Z_Caso_BoDomotica__c = true;
                   

        // Invio la mail [6]
        bs5.handleInboundEmail(email6, env6);
        
         // [7] - Imposto i parametri e invoco il metodo per inviare la mail (MyBticino_prev_KNX)
        Case_BestSeller bs7 = new Case_BestSeller();
        Messaging.InboundEmail email7 = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env7 = new Messaging.InboundEnvelope();
        email7.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6>mail@libero.it<7>NOME<8>COGN<9>ESIGENZA<10>KNX<11>' + con.Id + '<12><13><14>1<stop>';
        email7.fromAddress = 'PIPPO@PLUTO.COM';
        email7.subject = 'MyBticino_prev_KNX';

        // Allego un file di testo
        List<Messaging.InboundEmail.TextAttachment> objList7 = new List<Messaging.InboundEmail.TextAttachment>();
        Messaging.InboundEmail.TextAttachment obj7 = new Messaging.InboundEmail.TextAttachment();
        obj7.body = 'test';
        obj7.fileName = 'test.txt';
        obj7.mimeTypeSubType = 'text';
        obj7.charset = 'utf-8';
        objList7.add(obj7);
        email7.textAttachments = objList7;

        // Invio la mail [7]
        bs5.handleInboundEmail(email7, env7);
        
        // [8] - Imposto i parametri e invoco il metodo per inviare la mail (MyBticino_prev_Ospedaliero)
        Case_BestSeller bs8 = new Case_BestSeller();
        Messaging.InboundEmail email8 = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env8 = new Messaging.InboundEnvelope();
        email8.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6>mail@libero.it<7>NOME<8>COGN<9>ESIGENZA<10>Chiamata_Ospedaliera<11>' + con.Id + '<12><13><14>1<stop>';
        email8.fromAddress = 'PIPPO@PLUTO.COM';
        email8.subject = 'MyBticino_prev_Ospedaliero';

        // Allego un file di testo
        List<Messaging.InboundEmail.TextAttachment> objList8 = new List<Messaging.InboundEmail.TextAttachment>();
        Messaging.InboundEmail.TextAttachment obj8 = new Messaging.InboundEmail.TextAttachment();
        obj8.body = 'test';
        obj8.fileName = 'test.txt';
        obj8.mimeTypeSubType = 'text';
        obj8.charset = 'utf-8';
        objList8.add(obj8);
        email8.textAttachments = objList8;

        // Invio la mail [8]
        bs8.handleInboundEmail(email8, env8);    
        
        
        // [9] - Imposto i parametri e invoco il metodo per inviare la mail (MyBticino_prev_HRM)
        Case_BestSeller bs9 = new Case_BestSeller();
        Messaging.InboundEmail email9 = new Messaging.InboundEmail();
        Messaging.InboundEnvelope env9 = new Messaging.InboundEnvelope();
        email9.plainTextBody = '<0>RAGSOC<1>INDI<2>CAP<3>LOCA<4>PRV<5>TEL<6>mail@libero.it<7>NOME<8>COGN<9>ESIGENZA<10>MRH<11>' + con.Id + '<12><13><14>1<stop>';
        email9.fromAddress = 'PIPPO@PLUTO.COM';
        email9.subject = 'MyBticino_prev_HRM';

        // Allego un file di testo
        List<Messaging.InboundEmail.TextAttachment> objList9 = new List<Messaging.InboundEmail.TextAttachment>();
        Messaging.InboundEmail.TextAttachment obj9 = new Messaging.InboundEmail.TextAttachment();
        obj9.body = 'test';
        obj9.fileName = 'test.txt';
        obj9.mimeTypeSubType = 'text';
        obj9.charset = 'utf-8';
        objList9.add(obj9);
        email9.textAttachments = objList9;

        // Invio la mail [8]
        bs9.handleInboundEmail(email9, env9);   
        
        }
    
    /*---------------------------------------------------------------------------------*/    
    // TEST METHOD della classe: WS_BS_ElencoGG 
    // Ramona - 11.03.2015
    /*---------------------------------------------------------------------------------*/ 
/*    
    static testMethod void WS_BS_ElencoGG(){
      
      //Creazione account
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
      
      Account acc = TestMethod_Data.createAccount();
      insert acc;
      WFCAFGUtilities.stop = false;
      
      //Creazione contatto
      Contact con = TestMethod_Data.creaContact();
      con.AccountId = acc.Id;
      insert con;
      WFCAFGUtilities.stop = false;
      
      //Creazione portale
      Z_Portale__c port = TestMethod_Data.createPortale();
      insert port;
      WFCAFGUtilities.stop = false;
      
      //creazione portal user
      Z_PortalUser__c pu = Testmethod_Data.createPortalUser();
      pu.Z_Contatto__c = con.id;
      insert pu;
      
      List<String> listConId;
      String IdPortal;
      
      
      //Chiamata senza parametri
      WS_BS_ElencoGG.SearchAnagGG(null);

      //Passo l'ID del contatto come valore di input
      listConId = new List<String>{con.Id};
      WS_BS_ElencoGG.SearchAnagGG(listConId);
      
      //Passo un ID contatto che non è di tipo ID
      listConId = new List<String>{'123'};
      WS_BS_ElencoGG.SearchAnagGG(listConId); 
      
      //Passo un ID che non è un ID contatto
      listConId = new List<String>{acc.Id};
      WS_BS_ElencoGG.SearchAnagGG(listConId);
      

    }
*/    
   /*---------------------------------------------------------------------------------*/    
    // TEST METHOD della classe: WS_BS_ElencoContact 
    // Ramona - 17.03.2015
    /*---------------------------------------------------------------------------------*/ 
/*    
    static testMethod void WS_BS_ElencoContact(){
      
      //Creazione account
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
      
      Account acc = TestMethod_Data.createAccount();
      insert acc;
      WFCAFGUtilities.stop = false;
      
      //Creazione contatto
      Contact con = TestMethod_Data.creaContact();
      con.AccountId = acc.Id;
      insert con;
      WFCAFGUtilities.stop = false;
      
      //Creazione portale
      Z_Portale__c port = TestMethod_Data.createPortale();
      insert port;
      WFCAFGUtilities.stop = false;
      
      //creazione portal user
      Z_PortalUser__c pu = Testmethod_Data.createPortalUser();
      pu.Z_Contatto__c = con.id;
      insert pu;
      
      List<String> listConId;
      String IdPortal;
      
      
      //Chiamata senza parametri
      WS_BS_ElencoContact.SearchAnagNom(null);

      //Passo l'ID del contatto come valore di input
      listConId = new List<String>{con.Id};
      WS_BS_ElencoContact.SearchAnagNom(listConId);
      
      //Passo un ID contatto che non è di tipo ID
      listConId = new List<String>{'123'};
      WS_BS_ElencoContact.SearchAnagNom(listConId); 
      
      //Passo un ID che non è un ID contatto
      listConId = new List<String>{acc.Id};
      WS_BS_ElencoContact.SearchAnagNom(listConId);
      

    } 
*/    
}