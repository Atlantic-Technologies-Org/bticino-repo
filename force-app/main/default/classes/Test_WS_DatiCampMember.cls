@isTest(SeeAllData=true)
private class Test_WS_DatiCampMember{
  
   /*
    * Classe test del WS_DatiCampMember
    */
    static testMethod void Test_WS_DatiCampMember() {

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
        camp.Name = 'Test DatiCampMember';
        camp.Status = Cost.STATO_CAMPAGNA_PIANIFICATO;
        camp.StartDate = date.Today() + 30;
        camp.Type = 'Formazione';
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
        cm.Status = 'Invitato';
        insert cm;
        
       	Test.startTest();
        
        //Chiamata Con codice partecipante valido ma non presente
        WS_DatiCampMember.Response resp = WS_DatiCampMember.datiMemberCampaign('BT12345'); 
        
        
        CampaignMember cPart = [select Id, Z_Codice_Partecipante__c from CampaignMember where Id =:cm.Id ];
        resp = WS_DatiCampMember.datiMemberCampaign(cPart.Z_Codice_Partecipante__c); 
        
        
        //Chaimata con codice partecipante a null        
        resp = WS_DatiCampMember.datiMemberCampaign(''); 
        
        

        
        Test.stopTest();
        
       

    }
    

    
}