@isTest(SeeAllData=true)
public with sharing class Test_WS_Eventi_ListaCampMember {
    
   /*******************************************
    * Classe test del WS_Eventi_ListaCampMember
    *
    ********************************************/ 
    static testMethod void Test_WS_Eventi_ListaCampMember() {
        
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
        
        List<String> listRecId;
        
        //Chiamata senza parametri
        WS_Eventi_ListaCampMember.SearchCM(listRecId,'1');

        //Chiamata ID Campana e tipo=1
        listRecId = new List<String>{camp.id};
        WS_Eventi_ListaCampMember.SearchCM(listRecId,'1'); 
        
        //Chiamata ID Membro Campagna e tipo=2
        listRecId = new List<String>{ld.id};
        WS_Eventi_ListaCampMember.SearchCM(listRecId,'2');
        
        //Chiamata ID Membro Campagna e tipo=1 - creo l'errore
        listRecId = new List<String>{ld.id};
        WS_Eventi_ListaCampMember.SearchCM(listRecId,'1');
        
        //Chiamata ID Campana e tipo=2 - creo l'errore
        listRecId = new List<String>{camp.id};
        WS_Eventi_ListaCampMember.SearchCM(listRecId,'2');
        
        //Chiamata con un ID che non è un ID
        listRecId = new List<String>{'12345'};
        WS_Eventi_ListaCampMember.SearchCM(listRecId,'1');
          
        
        /*
        //Chiamata Lead
        WS_Eventi_ListaCampMember.SearchCM reqL1 = new  WS_Eventi_ListaCampMember.SearchCM(1,lea.id);
        WS_Eventi_ListaCampMember.Campagne(reqL1);
        */
        
        //camp.Z_TargetTipo__c = 'Elenco Fisso';
        //update camp;
        
        // Chiamata con Mode non ammesso e contatto inesistente
        //req.mode = 5;
        //req.IdContact = con.id;   
        
        //WS_Eventi_ListaCampMember.Campagne(req);
        
        Test.stopTest();
    }
}