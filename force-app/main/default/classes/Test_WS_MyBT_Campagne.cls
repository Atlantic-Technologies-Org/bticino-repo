@isTest(SeeAllData=true)
private class Test_WS_MyBT_Campagne {

    /*******************************************
    * Classe test del WS_MyBT_Campagne
    *
    ********************************************/ 
    static testMethod void Test_WS_MyBT_Campagne() {
        
        Z_CAP__c cap    = TestMethod_Data.createCAP();
        insert cap;
        
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        insert acc;
        
        Contact con;
        con = TestMethod_Data.createNom(acc);
        con.Z_MacroCat__c = acc.Z_MacroCat__c;
        insert con;
        
        Lead lea;
        lea = TestMethod_Data.creaLead();
        insert lea;
        
        /*
        * TEST PROMOZIONI Mode=1
        */
        
        //Crea Trattaive
        //Definzione trattativa 03
        Opportunity opp03 = TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_03, Cost.STAGE_NAME_BOZZA, 
                                                                Cost.CANALE_SELLin, Cost.FAMIGLIA, Cost.MR04);
        opp03.AccountId = acc.Id;
        //opp03.Z_GGRiferimento__c = acc.Id;
        
        insert opp03;
        
        opp03.stagename = Cost.STAGE_NAME_NEGOZIAZIONE;
        update opp03;

        opp03.stagename = Cost.STAGE_NAME_VINTA;
        update opp03;
        
        // Creo una campagna di tipo promozione
        Campaign camp = new Campaign();
        camp.Name = 'Test WS MyBT CREA';
        camp.Status = Cost.STATO_CAMPAGNA_PIANIFICATO;
        camp.Type = 'Promozione';
        camp.Status = 'Aperta';
        camp.IsActive = true;
        camp.Z_TargetTipo__c = 'Tutti';   
        camp.Z_Template_Promo_TO__c = opp03.id;
        camp.Z_Tipo_Promozione__c = '07';
                
        insert camp;
        
        
        CampaignMember cm = new CampaignMember();
        cm.CampaignId = camp.Id;
        cm.ContactId = con.id;
        insert cm;
        
        CampaignMember ld = new CampaignMember();
        ld.CampaignId = camp.Id;
        ld.LeadId = lea.id;
        insert ld;
        
        
        Test.startTest();
        
        //Chiamata Contatto
        WS_MyBT_Campagne.CampagneRequest req11 = new  WS_MyBT_Campagne.CampagneRequest(1,con.id);
        WS_MyBT_Campagne.Campagne(req11);   
        
        //Chiamata Lead
        WS_MyBT_Campagne.CampagneRequest reqL1 = new  WS_MyBT_Campagne.CampagneRequest(1,lea.id);
        WS_MyBT_Campagne.Campagne(reqL1);
        
        
        camp.Z_TargetTipo__c = 'Elenco Fisso';
        update camp;
        
         //Chiamata Contatto
        WS_MyBT_Campagne.CampagneRequest reqEF = new  WS_MyBT_Campagne.CampagneRequest(1,con.id);
        WS_MyBT_Campagne.Campagne(reqEF);   
        
        //Chiamata Lead
        WS_MyBT_Campagne.CampagneRequest reqLEF = new  WS_MyBT_Campagne.CampagneRequest(1,lea.id);
        WS_MyBT_Campagne.Campagne(reqLEF);
        
        
        camp.Z_TargetTipo__c = 'Criteri';  
        camp.Z_TargetProvincia__c = 'VA';
        //camp.Z_TargetRegion__c = '02';
        camp.Z_TargetArea__c = 'M1';
        update camp;
        
         //Chiamata Contatto
        WS_MyBT_Campagne.CampagneRequest reqCrit = new  WS_MyBT_Campagne.CampagneRequest(1,con.id);
        WS_MyBT_Campagne.Campagne(reqCrit); 
        
        //Chiamata Lead
        WS_MyBT_Campagne.CampagneRequest reqLCrit = new  WS_MyBT_Campagne.CampagneRequest(1,lea.id);
        WS_MyBT_Campagne.Campagne(reqLCrit);
        
        
    
        
        /*
        * TEST CORSI DI FORMAZIONE Mode=2
        */
        // Creo una campagna di tipo corso di formazione
        camp.Name = 'Test WS MyBT CREA';
        camp.Status = Cost.STATO_CAMPAGNA_PIANIFICATO;
        camp.Type = 'Corso di Formazione';
        
        update camp; 

        //Chiamata Contatto
        WS_MyBT_Campagne.CampagneRequest req = new  WS_MyBT_Campagne.CampagneRequest(2,con.id);
        WS_MyBT_Campagne.Campagne(req);
        
        //Chiamata Lead
        WS_MyBT_Campagne.CampagneRequest reqL2 = new  WS_MyBT_Campagne.CampagneRequest(2,lea.id);
        WS_MyBT_Campagne.Campagne(reqL2);
        
        /*
        * TEST DOWNLOAD SOFTWARE Mode=3
        */
        
        // Creo una campagna di tipo download SW
        camp.Name = 'Test WS MyBT CREA';
        camp.Status = Cost.STATO_CAMPAGNA_PIANIFICATO;
        camp.Type = 'Download Software';
        
        update camp; 
        
        //Chiamata Contatto
        WS_MyBT_Campagne.CampagneRequest req1 = new  WS_MyBT_Campagne.CampagneRequest(3,con.id);
        WS_MyBT_Campagne.Campagne(req1);
        
        //Chiamata Lead
        WS_MyBT_Campagne.CampagneRequest reqL3 = new  WS_MyBT_Campagne.CampagneRequest(3,lea.id);
        WS_MyBT_Campagne.Campagne(reqL3);
        
        // Chiamata con Contatto non esistente
        delete con;
        delete lea;

        
        //Chiamata id Contatto non valido
        WS_MyBT_Campagne.CampagneRequest reqErr1 = new  WS_MyBT_Campagne.CampagneRequest(1,null);
        WS_MyBT_Campagne.CampagneRequest reqErr2 = new  WS_MyBT_Campagne.CampagneRequest(2,null);
        WS_MyBT_Campagne.CampagneRequest reqErr3 = new  WS_MyBT_Campagne.CampagneRequest(3,null);
        WS_MyBT_Campagne.Campagne(reqErr1);
        WS_MyBT_Campagne.Campagne(reqErr2);
        WS_MyBT_Campagne.Campagne(reqErr3);
        
        // Chiamata con Mode non ammesso e contatto inesistente
        req.mode = 5;
        req.IdContact = con.id;   
        
        WS_MyBT_Campagne.Campagne(req);
        
        Test.stopTest();
    }
}