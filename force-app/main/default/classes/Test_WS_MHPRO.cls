@isTest
private class Test_WS_MHPRO {
 
 //21/10/2014:Ramona:creato metodo di test
    static testMethod void WS_Anag_AppMHPro(){
      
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
      con.Z_MacroCat__c = acc.Z_MacroCat__c; //03/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
      con.AccountId = acc.Id;
      insert con;
      WFCAFGUtilities.stop = false;
      
      //Creazione portale
      Z_Portale__c port = TestMethod_Data.createPortale();
      insert port;
      WFCAFGUtilities.stop = false;
      
      //creazione portal user
      Z_PortalUser__c pu = Testmethod_Data.createPortalUser();
      // Modifica Roberto
      pu.Z_Contatto__c = con.id;
      insert pu;
      
      //Creazione Storico Accessi Portale
      Z_Storico_Accessi_Portale__c sap = new Z_Storico_Accessi_Portale__c();
      sap.Z_UtentePortale__c = pu.Id;
      sap.Z_Portale_Web__c = port.Id;
      sap.Z_Regolamento__c ='Y';
      insert sap;
      

      
      
      Test.startTest();
      
      List<String> listConId;
      String IdPortal;
      
      
      //Chiamata senza parametri
      WS_Anag_AppMHPro.SearchAnag(null, null);

      //Passo l'ID del contatto come valore di input
      listConId = new List<String>{con.Id};
      WS_Anag_AppMHPro.SearchAnag(listConId,port.Id);
      
      // Roberto : Contatto con Richiesta di cancellazione
      con.Z_RichiestaCanc__c = true;
      update con;
      WS_Anag_AppMHPro.SearchAnag(listConId,port.Id);
      
      //Passo un ID contatto che non è di tipo ID
      listConId = new List<String>{'123'};
      WS_Anag_AppMHPro.SearchAnag(listConId,port.Id); 
      
      //Passo un ID che non è un ID contatto
      listConId = new List<String>{acc.Id};
      WS_Anag_AppMHPro.SearchAnag(listConId,port.Id);
   
      Test.stopTest();
    }
    
    //30/10/2017 - Ramona:creato metodo di test
    static testMethod void WS_MHPro_SetLibReg(){
      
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
      con.Z_MacroCat__c = acc.Z_MacroCat__c; //Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
      con.AccountId = acc.Id;
      insert con;
      WFCAFGUtilities.stop = false;
      
      //Creazione portale
      Z_Portale__c port = TestMethod_Data.createPortale();
      insert port;
      WFCAFGUtilities.stop = false;
      
      //creazione portal user
      Z_PortalUser__c pu = Testmethod_Data.createPortalUser();
      // Modifica Roberto
      pu.Z_Contatto__c = con.id;
      insert pu;
      
      //Creazione Storico Accessi Portale
      Z_Storico_Accessi_Portale__c sap = new Z_Storico_Accessi_Portale__c();
      sap.Z_UtentePortale__c = pu.Id;
      sap.Z_Portale_Web__c = port.Id;
      sap.Z_Regolamento__c ='Y';
      sap.Z_Liberatoria__c = true;
      insert sap;
      
      WS_MHPro_SetLibReg.idPortaleTest = port.Id;
      
      Test.startTest();
      
      //List<String> listConId;
      //String IdPortal;
      
      //Chiamata con tutti i parametri valorizzati
      WS_MHPro_SetLibReg.Request Req = new WS_MHPro_SetLibReg.Request(sap.Z_Liberatoria__c, sap.Z_Regolamento__c, (String)con.Id, '1');
      WS_MHPro_SetLibReg.updateLiberRegolam(Req);
      
      Req = new WS_MHPro_SetLibReg.Request(sap.Z_Liberatoria__c, sap.Z_Regolamento__c, (String)con.Id, '2');      
      WS_MHPro_SetLibReg.updateLiberRegolam(Req);   
      
      Test.stopTest();
    }
}