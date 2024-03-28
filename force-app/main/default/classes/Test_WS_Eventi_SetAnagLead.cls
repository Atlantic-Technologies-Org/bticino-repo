@isTest
private class Test_WS_Eventi_SetAnagLead {

 static testMethod void Test_WS_Eventi_SetAnagLead() {
        
            	Z_CAP__c cap    = TestMethod_Data.createCAP();
        insert cap;
        
        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;
        
        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
        
        TestMethod_Data.createCampaignCustomSetting();
         
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        insert acc;
        
        Contact con;
        con = TestMethod_Data.creaContact();
        con.AccountId = acc.Id;
        con.FirstName = 'Nome';
    	con.LastName = 'Cognome';
    	con.Z_Email__c = 'email@email.it';
        con.Z_MacroCat__c = acc.Z_MacroCat__c; //Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        insert con;
        
        Lead lea;
        lea = TestMethod_Data.creaLead();
        lea.Z_Email__c = 'maillead@mail.it';
        insert lea;
        
        //Creo un portal user per i lead
    	Z_PortalUser__c portalUser = TestMethod_Data.createPortalUser();
    	portalUser.Z_Contatto__c = con.Id;
    	portalUser.Z_Login__c = 'mail@mail.it';
    	insert portalUser;
    	
    	Test.startTest();
    	
        
        WS_Eventi_SetAnagLead.Response res;
        

        WS_Eventi_SetAnagLead.Request req = new  WS_Eventi_SetAnagLead.Request(lea.Id,'MacroCat','Titolare','RagSoc', '0123456789', 'Viale Borri','12','Varese' ,'21100','VA');
        res = WS_Eventi_SetAnagLead.UpdAnag(req);
        
        req = new  WS_Eventi_SetAnagLead.Request(lea.Id,'','','RagSoc', '0123456789', 'Viale Borri','12','Varese' ,'21100','VA');
        res = WS_Eventi_SetAnagLead.UpdAnag(req);
         
    }
}