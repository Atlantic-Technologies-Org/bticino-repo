@isTest(SeeAllData=true)
public class Test_SelezionePromoLead {

    static testMethod void testPromo() {
    
         /* Test CLASSI:
          * SelezioneCorsi
          */
     
        //Creazione Lead
        Lead lead = TestMethod_Data.creaLead();
        lead.lastName = lead.lastName + string.valueOfGmt(DateTime.Now());
        lead.Status = 'Aperto';
        lead.Z_Macrocategoria__c = 'CFI';
        lead.Email = 'test@testNuovo.it';
        lead.Z_Email__c = 'test@testNuovo.it';
        insert lead;

		// Creo un cliente installatore
        Account acc = TestMethod_Data.createAccount();
        
        insert acc;
        
        Contact nom 		= TestMethod_Data.createNom(acc);
        nom.Email 			= 'x.y@z.it';
        //29/02/2016:ABorsani:gestione macrocategoria 2016
        nom.Z_Macrocat__c 	= acc.Z_Macrocat__c;
        insert nom;
        
        // Recupero la pagina 
        PageReference pageRef = Page.SelezionePromoLead;                    
        Test.setCurrentPage(pageRef); 
        ApexPages.currentPage().getParameters().put('idLead', Lead.Id);                    
        SelezionePromoLead that2 = new SelezionePromoLead(new ApexPages.StandardController(new Contact()));      
        that2.findPromo();
        /*that2.loca = 'MILANO';
        that2.findPromo();*/

        that2.saveInv();
        //that2.temporaryCode();
        
            Opportunity opp = TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_08, Cost.STAGE_NAME_BOZZA, Cost.CANALE_SELLOUT, Cost.Articolo, Cost.MR04);
		opp.AccountId = acc.Id;
		opp.Z_GGRiferimento__c = acc.Id;
         opp.Z_MotivoSpesa__c = '08';
		insert opp;
        opp.StageName = 'Chiusa';
         update opp;
        

        // Inserisco un corso
         Campaign corso = new Campaign();
        corso.Name = 'PROVA';
        corso.Status = 'Aperta';
        corso.IsActive = true;
        corso.StartDate = date.Today() - 30;
        corso.EndDate = date.Today() + 30;
        corso.Type = 'Promozione';
        corso.Z_Template_Promo_TO__c = opp.Id;
        corso.Z_TargetTipo__c = 'Tutti';
        corso.Z_CF_Selezionato__c = true;
        corso.Z_Tipo_Promozione__c = '08';
        
        try {
            VariabiliStatiche.runInserimentoStatiMembri = false;
                insert corso;
            VariabiliStatiche.runInserimentoStatiMembri = true;
        } catch(Exception e) {
            system.debug('ALB - err: '+e);
        }  
        
        List<CampaignMember> lcm = [Select Id, ContactId, CampaignId, Status, Z_Presenza_a_pranzo__c From CampaignMember 
                                    Where LeadId = :lead.Id and CampaignId = :corso.Id];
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
            VariabiliStatiche.runClonazioneProgetto = false;
            insert cm;
        }
        
        // Richiamo i metodi
        /*that2.findPromo();
        that2.loca = 'MILANO';
        that2.findPromo();
        that2.loca = '';*/
        that2.Corso = 'PROVA';
        that2.findPromo();
        /*that2.loca = 'MILANO';
        that2.findPromo();*/

         that2.saveInv();
        
        that2.lead.Email = 'dtecci@atlantic.it';
        that2.saveInv();
        //that2.saveIscr();
        //that2.savePranzo();
        that2.verificaChiusura(corso.Id);
        
        that2.annulla();
        
        that2.lead.Email = null;
        that2.customCorso.get(0).invitato = false;
        that2.customCorso.get(0).promo.Z_CF_Selezionato__c = true;
         that2.saveInv();

        that2.lead.Email = 'dtecci@atlantic.it';        
        that2.customCorso.get(0).invitato = false;
        that2.customCorso.get(0).promo.Z_CF_Selezionato__c = true;
         that2.saveInv();
        
        that2.customCorso.get(0).invitato = false;
        that2.customCorso.get(0).promo.Z_CF_Selezionato__c = true;
        that2.annulla();
        
        that2.customCorso.get(0).invitato = true;
        that2.customCorso.get(0).promo.Z_CF_Selezionato__c = true;
         that2.saveInv();
        
        that2.customCorso.get(0).invitato = true;
        that2.customCorso.get(0).promo.Z_CF_Selezionato__c = true;
        that2.annulla();
        that2.cancel();
        
        /*that2.saveIscr();
        that2.savePranzo();*/
        that2.verificaChiusura(corso.Id);
        that2.annulla();
        that2.cancel();
        
        that2.lCorsiSelezionati = null;
        that2.saveInv();
        
        // Inseriamo un altro corso e non lo selezioniamo
        // // Inserisco un corso
         Campaign corso2 = new Campaign();
        corso2.Name = 'PROVA';
        corso2.Status = 'Aperta';
        corso2.IsActive = true;
        corso2.StartDate = date.Today() - 30;
        corso2.EndDate = date.Today() + 30;
        corso2.Type = 'Promozione';
        corso2.Z_Template_Promo_TO__c = opp.Id;
        corso2.Z_TargetTipo__c = 'Tutti';
        corso2.Z_CF_Selezionato__c = false;
        corso2.Z_Tipo_Promozione__c = '08';
        
        try {
            insert corso2;
        } catch(Exception e) {
            system.debug('ALB - err: '+e);
        }
        
        // Recupero la pagina 
        PageReference pageRef2 = Page.SelezionePromoLead;                    
        Test.setCurrentPage(pageRef2); 
        ApexPages.currentPage().getParameters().put('idLead', lead.Id);                    
        SelezionePromoLead that3 = new SelezionePromoLead(new ApexPages.StandardController(new Contact()));  
        
        List<CampaignMember> lcm2 = [Select Id, ContactId, CampaignId, Status, Z_Presenza_a_pranzo__c From CampaignMember 
                                    Where LeadId = :lead.Id and CampaignId = :corso2.Id];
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
        
        Test.StartTest();
        
        /*that3.saveIscr();
        that3.savePranzo();*/
        that3.annulla();
        
        that3.findPromo();
        that3.saveInv();
        
        
        
        // Recupero la pagina con una utenza custom diversa da DSI
        User tmpUser = TestMethod_Data.createUser();
        tmpUser.ProfileId = UserInfo.getProfileId();
        insert tmpUser;
        system.runAs(tmpUser){
            PageReference pageRef4 = Page.SelezionePromoLead;                    
            Test.setCurrentPage(pageRef4); 
            ApexPages.currentPage().getParameters().put('idLead', lead.Id);                    
            SelezionePromoLead that4 = new SelezionePromoLead(new ApexPages.StandardController(new Contact()));    
        }
        
        // Recupero la pagina con una utenza FTC
        String profFTC = '%FTC%';
        Profile prof = [Select Id From Profile Where Name like :profFTC limit 1];
        User ftcUser = TestMethod_Data.createUser();
        ftcUser.ProfileId = prof.Id;
        //User ftcUser = [Select Id From User Where Z_region_Utente__c = 'R01' and ProfileId = :prof.Id and IsActive = true limit 1];
        system.runAs(ftcUser){
            PageReference pageRef5 = Page.SelezionePromoLead;                    
            Test.setCurrentPage(pageRef5); 
            ApexPages.currentPage().getParameters().put('idLead', lead.Id);
            try{                   
                SelezionePromoLead that5 = new SelezionePromoLead(new ApexPages.StandardController(new Contact()));
            }catch(Exception e){}    
        }
        
        test.StopTest();
    }
}