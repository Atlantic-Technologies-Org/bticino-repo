@isTest(SeeAllData=true)
private class Test_WS_MyBT_SetEventi{
  
   /*
    * Classe test del WS_MyBT_SetEventi
    */
    static testMethod void Test_WS_MyBT_SetEventi() {

        Z_CAP__c cap    = TestMethod_Data.createCAP();
        insert cap;
        
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        insert acc;
        
        Contact con;
        con = TestMethod_Data.createNom(acc);
        con.Z_MacroCat__c = acc.Z_MacroCat__c; //Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        insert con;
        
        Lead lea;
        lea = TestMethod_Data.creaLead();
        insert lea;
        
        // Creo un corso
        Campaign camp = new Campaign();
        camp.Name = 'Test WS MYBT CREA CAMPAGNA';
        camp.Status = Cost.STATO_CAMPAGNA_PIANIFICATO;
        camp.StartDate = date.Today() + 30;
        camp.Type = 'Registrazione Prodotto GD';
        //camp.Z_CF_Localita__c = 'MILANO';
        //camp.Z_CF_MaxPart__c = 100;
        //camp.Z_CF_Selezionato__c = true;
        try {
            insert camp;
        } catch(Exception e) {
            system.debug('err: '+e);
        }  
        
        CampaignMember cM = new CampaignMember();
        cm.CampaignId = camp.Id;
        cm.ContactId = con.id;
        cm.Status = 'Acquistato';
        insert cm;
        
        Test.startTest();
        
        Date dt = date.Today();
        
        //Chiamata Con CampaingMember Esistente e Imposto da Invitato a Iscrizione
        WS_MyBT_SetEventi.Response resp = WS_MyBT_SetEventi.updateMemberCampaign((String) camp.id, (String) con.id, 'Invitato', dt, 'Milano', true, '12','123456'); 
        
        //Chiamata LEAD con Stato Waiting List lo Imposto a Iscrizione 
        CampaignMember cm1 = new CampaignMember();
        cm1.CampaignId = camp.Id;
        cm1.LeadId = lea.id;
        cm1.Status = 'Acquistato';
        insert cm1;
        
        resp = WS_MyBT_SetEventi.updateMemberCampaign((String) camp.id, (String) lea.id, 'Invitato', dt, 'Milano', true, '12','123456');
        VariabiliStatiche.runDeleteCampaignMember = false;
        delete cm1;
        
        // Richiamo la CreaMembro
        resp = WS_MyBT_SetEventi.updateMemberCampaign((String) camp.id, (String) lea.id, 'Invitato', dt, 'Milano', true, '12','123456');
   
        // Chiamata con Id Corso non conosciuto
        delete camp;
        
        Test.stopTest();
        
       

    }
    

    
}