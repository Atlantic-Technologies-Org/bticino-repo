@isTest
private class Test_WS_MyBT_SetPromozioni {
	
    /*******************************************
    * Classe test del WS_MyBT_SetPromozioni
    *
    ********************************************/
    
    static testMethod void Test_WS_MyBT_SetPromozioni() {

        /*Z_CAP__c cap    = TestMethod_Data.createCAP();
        insert cap;
        
        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;
        
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        insert acc;
        
        Contact con;
        con = TestMethod_Data.createNom(acc);
        con.Z_MacroCat__c = acc.Z_MacroCat__c; //Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        insert con;
        
        Lead lea;
        lea = TestMethod_Data.creaLead();
        insert lea;
        */
        
        Account acc = [select id, Z_MacroCat__c
						from Account
						limit 1];

		Contact con = [select id
        				from Contact
        				limit 1];
        				
        Lead lea = [select id
        			from Lead
        			limit 1];
        
        //Crea Trattaive
        //Definzione trattativa 03
		Opportunity opp03 = TestMethod_Data.createOpptyGeneric(Cost.NEGOZIAZIONE_03, 'Qualifica',
																Cost.CANALE_SELLin, Cost.FAMIGLIA, Cost.MR04);
		opp03.AccountId = acc.Id;
		//opp03.Z_GGRiferimento__c = acc.Id;
        opp03.CloseDate= date.today().addDays(1);
        opp03.Stato__c = 'Vendita';
		insert opp03;
		
		opp03.stagename = Cost.STAGE_NAME_NEGOZIAZIONE;
		update opp03;

		opp03.stagename = Cost.STAGE_NAME_VINTA;
		opp03.DataUltimoOrdine__c = date.today().addDays(1);
		update opp03;

        // Creo una promozione
        Campaign camp = new Campaign();
        camp.Name = 'Test WS MYBT CREA PROMOZIONE';
        camp.Status = Cost.STATO_CAMPAGNA_PIANIFICATO;
        camp.StartDate = date.Today() + 30;
        camp.Type = 'Promozione';
        camp.IsActive = true;
		camp.Z_TargetTipo__c = 'Tutti';   
		camp.Z_Template_Promo_TO__c = opp03.id;
		camp.Z_Tipo_Promozione__c = '07';
		insert camp;

        CampaignMember cM = new CampaignMember();
        cm.CampaignId = camp.Id;
        cm.ContactId = con.id;
        cm.Status = 'Interessato';
        insert cm;
        
        Test.startTest();
        
        //Chiamata Con CampaingMember Esistente e Imposto da Invitato a Iscrizione
        WS_MyBT_SetPromozioni.Response resp = WS_MyBT_SetPromozioni.updateMemberCampaign(camp.id, con.id, 'Aderito');
        
        
        //Creo un nuovo Contatto
        Contact conNew;
        conNew = TestMethod_Data.creaContact(acc);
        conNew.LastName	=	'Last_Name_Test_1';
        insert conNew;
        
        Profile prof_WS_ADMIN = TestMethod_Data.getProfile_Z_WS_ADMIN();
        
        //01/06/2017:ABorsani:commentato per CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
        //User us = TestMethod_Data.createUser();
        //us.ProfileId = prof_WS_ADMIN.Id;
        //
        //system.runAs(us){
	    //    // Aggiungo Un campaign Member Nuovo
	    //    CampaignMember cMnew = new CampaignMember();
	    //    cMnew.CampaignId = camp.Id;
	    //    cMnew.ContactId = conNew.id;
	    //    cMnew.Z_SW_Versione__c = '2';
        //    cMnew.Z_SW_DataDownload__c = date.today();
        //    cMnew.Z_SW_TienimiAgg__c = true;
	    //    cMnew.Status = 'Aderito';
	    //    insert cMnew;
        //}
            
        //Chiamata CONTATTO con versione popolata e flag aggiornamento a false 
        resp = WS_MyBT_SetPromozioni.updateMemberCampaign(camp.id, conNew.id, 'Aderito');
        
        // Cancello il Contatto e Provo a impostare un nuovo stato
        delete con;
        
        //Chiamata LEAD con Stato Waiting List lo Imposto a Iscrizione 
        CampaignMember cm1 = new CampaignMember();
        cm1.CampaignId = camp.Id;
        cm1.LeadId = lea.id;
        cm1.Status = 'Aderito';
        insert cm1;
        
        resp = WS_MyBT_SetPromozioni.updateMemberCampaign(camp.id, lea.id, 'Aderito');
        VariabiliStatiche.runDeleteCampaignMember = false;
        delete cm1;
        
        // Richiamo la CreaMembro
        resp = WS_MyBT_SetPromozioni.updateMemberCampaign(camp.id, lea.id, 'Aderito');

        // Chiamata con Id Corso non conosciuto
        delete camp;
        
        Test.stopTest();

    }
    
    @testSetup
	static void generateData(){
		
		//Creo il cap, la nazione e il codice oggetto per l'entità account
        Z_CAP__c cap = TestMethod_Data.createCAP();
        insert cap;
        
        Z_Nazione__c nazione = TestMethod_data.createNazione();
        insert nazione;
        
        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
		
		//Creazione custom setting per escludere campagna privacy contatto
		TestMethod_Data.createCampaignCustomSetting();
        
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        insert acc;
        
        Contact con = TestMethod_Data.creaContact(acc);
        insert con;
        
        Lead lea;
        lea = TestMethod_Data.creaLead();
        insert lea;

	}
    
}