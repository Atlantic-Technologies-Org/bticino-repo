@isTest
private class Test_WS_BTA {

    static testMethod void Test_WS_BTA_CreaCorso() {
        
        //01/06/2017:ABorsani:aggiunta per CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
        VariabiliStatiche.runInserimentoStatiMembri = false;
        
        Test.startTest();
        
        //Creazione corso con richiesta null
        WS_BTA_CreaCorso.InputCorso req;
        WS_BTA_CreaCorso.upsertCorso(req);
        
        //Creazione corso con parametri null
        req = new  WS_BTA_CreaCorso.InputCorso();
        WS_BTA_CreaCorso.upsertCorso(req);
        
        WS_BTA_CreaCorso.Response res;
       
        //Insert corso 
        req = new  WS_BTA_CreaCorso.InputCorso();
        
        req.Titolo  = 'Test CorsoBTA';
        req.Dt_ApIs = date.today();
        req.Dt_ChIs = date.today() + 10 ;
        // req.Online = false;
        //req.TipoCorso = 'In Aula';
        req.Aperto = false;
        req.RilMobile = false;
        
        res = WS_BTA_CreaCorso.upsertCorso(req);
        
        //Copertura eccezione
        req = new  WS_BTA_CreaCorso.InputCorso();
        
        req.Id_Corso_Sf = res.datiCor.Id_Corso_Sf;
        req.Titolo  = 'Test CorsoBTA';
        WS_BTA_CreaCorso.upsertCorso(req);
        
        
        //Update corso 
        req = new  WS_BTA_CreaCorso.InputCorso();
        
        req.Id_Corso_Sf = res.datiCor.Id_Corso_Sf;
        req.Titolo  = 'Test CorsoBTA';
        req.Dt_ApIs = date.today();
        req.Dt_ChIs = date.today() + 10 ;
        req.RilMobile = false;
        //req.Online = false;
        req.Aperto = false;
        
        system.debug('********* REQUEST ' + req);
        
        res = WS_BTA_CreaCorso.upsertCorso(req);
        
        //Update corso con ID non esistente 
        req = new  WS_BTA_CreaCorso.InputCorso();
        
        req.Id_Corso_Sf = '09dddfjdjf';
        req.Titolo  = 'Test CorsoBTA';
        //req.Online = false;
        req.Aperto = false;
        req.RilMobile = false;
        
        res = WS_BTA_CreaCorso.upsertCorso(req);
        
         //Update dello Stato del Corso = CHIUSO
        req = new  WS_BTA_CreaCorso.InputCorso();
        
        req.Id_Corso_Sf = res.datiCor.Id_Corso_Sf;
        req.Titolo  = 'Test CorsoBTA';
        req.Stato = COST.STATO_CAMPAGNA_CHIUSO;
        //req.Online = false;
        req.Aperto = false;
        req.RilMobile = false;
        
        res = WS_BTA_CreaCorso.upsertCorso(req);
              
         //Update del Corso con stato CHIUSO
        req = new  WS_BTA_CreaCorso.InputCorso();
        
        req.Id_Corso_Sf = res.datiCor.Id_Corso_Sf;
        req.Titolo  = 'Test CorsoBTA';
        //req.Online = false;
        req.Aperto = false;
        req.RilMobile = false;
        
        res = WS_BTA_CreaCorso.upsertCorso(req);
        
        Test.stopTest();
    }
    
    static testMethod void Test_WS_BTA_SetStatoMem_Contact() {
        
        Account acc = [select id, Z_MacroCat__c
						from Account
						limit 1];

		Contact con = [select id
        				from Contact
        				limit 1];
		
		Campaign corso = [select id
        					from Campaign
        					limit 1];
        
        Test.startTest();
        
        //Chiamata Con CampaingMember Esistente e Iposto da Invitato a Iscrizione
        WS_BTA_SetStatoMembro.Response resp = WS_BTA_SetStatoMembro.updateMemberCampaign(corso.id, con.id, 'Iscrizione',0);
        
        
        //Chiamata con Stato Iscrizione lo imposto in Disiscrizione
        resp = WS_BTA_SetStatoMembro.updateMemberCampaign(corso.id, con.id, 'Disiscrizione',0);
        
        //Creo un nuovo Contatto
        Contact conNew;
        conNew = TestMethod_Data.creaContact(acc);
        conNew.LastName	=	'Last_Name_Test_1';
        insert conNew;
          
        //Chiamata con Stato Waiting List lo Imposto a Iscrizione 
        resp = WS_BTA_SetStatoMembro.updateMemberCampaign(corso.id, conNew.id, 'Iscrizione',0);
        
        // Cancello il Contatto e Provo a impostare un nuovo stato
        delete con;
        
        //Chiamata con Stato Waiting List lo Imposto a Iscrizione 
        resp = WS_BTA_SetStatoMembro.updateMemberCampaign(corso.id, con.id, 'Waiting List',0);
        
        Contact con1 = TestMethod_Data.creaContact(acc);
        con.lastName = 'Last_Name_Test_2';
        insert con1;
        
        //Chiamata con Stato Waiting List lo Imposto a Iscrizione 
        resp = WS_BTA_SetStatoMembro.updateMemberCampaign(corso.id, con1.id, 'Waiting List',0);
        
        // Cambio tipo di campagna per test 
        // set membro campagna 
        corso.Type = 'NoCorso';
        update corso;
        
        //Chiamata con Stato Waiting List lo Imposto a Iscrizione 
        resp = WS_BTA_SetStatoMembro.updateMemberCampaign(corso.id, con1.id, 'TestStato',0);
        
        // Chiamata con Id Corso non conosciuto
        delete corso;
        //delete con1;
        
        //Chiamata con Stato Waiting Listi  lo Imposto a Iscrizione 
        resp = WS_BTA_SetStatoMembro.updateMemberCampaign(corso.id, 'fakeIdCon', null,0 );
        
        Test.stopTest();
    }
    
    static testMethod void Test_WS_BTA_SetStatoMem_Lead(){
    	
    	Account acc = [select id, Z_MacroCat__c
						from Account
						limit 1];

		Contact con = [select id
        				from Contact
        				limit 1];
		
		Campaign corso = [select id
        					from Campaign
        					limit 1];
        
        Test.startTest();
        
        Lead lea = TestMethod_Data.creaLead();
        insert lea;
        
        //Simulazione punti null
        WS_BTA_SetStatoMembro.updateMemberCampaign(corso.Id, lea.Id, 'Iscrizione',null);
        
        //Simulazione corso inesistente
        WS_BTA_SetStatoMembro.updateMemberCampaign('MyFakeCorsoId', lea.Id, 'Iscrizione',0);
        
        //Simulazione Id lead falso
        WS_BTA_SetStatoMembro.updateMemberCampaign(corso.Id, '00Q5E0000015lIg', 'Iscrizione',0);
        
        //Simulazione ID SF diverso da contact e lead
        WS_BTA_SetStatoMembro.updateMemberCampaign(corso.Id, '0012000000OFcp0', 'Iscrizione',0);
        
        //Simulazione ID SF non valido
        WS_BTA_SetStatoMembro.updateMemberCampaign(corso.Id, 'FakeIDSF', 'Iscrizione',0);
        
    	Test.stopTest();
    }
    
    static testMethod void Test_WS_BTA_SetStatoMem_LeadStati(){
    	
    	Account acc = [select id, Z_MacroCat__c
						from Account
						limit 1];

		Contact con = [select id
        				from Contact
        				limit 1];
		
		Campaign corso = [select id
        					from Campaign
        					limit 1];
        
        Test.startTest();
        
        Lead lea = TestMethod_Data.creaLead();
        insert lea;
        
        //Simulazione stato iniziale
        WS_BTA_SetStatoMembro.updateMemberCampaign(corso.Id, lea.Id, 'Invitato',null);
        
        //Forzatura stato membro camapagna
        CampaignMember cm = [select id
			        		from CampaignMember
			        		where leadId = :lea.Id
			        		limit 1];
		cm.Status = 'Invitato';
		update cm;
        
        //Simulazione transizione stato iscrizione
        WS_BTA_SetStatoMembro.updateMemberCampaign(corso.Id, lea.Id, 'Iscrizione',0);
        
        //Simulazione transizione stato disiscrizione
        WS_BTA_SetStatoMembro.updateMemberCampaign(corso.Id, lea.Id, 'Disiscrizione',0);
        
        //Simulazione transizione stato iscrizione dopo disiscrizione
        WS_BTA_SetStatoMembro.updateMemberCampaign(corso.Id, lea.Id, 'Iscrizione',0);
        
        //Cancellazione membro campagna lead
        delete [select id
        		from CampaignMember
        		where leadId = :lea.Id
        		limit 1];
        
        //Simulazione creazione membro in waiting list
        WS_BTA_SetStatoMembro.updateMemberCampaign(corso.Id, lea.Id, 'Waiting List',0);
        
        //Forzatura stato membro camapagna
        cm = [select id, Status
	    		from CampaignMember
	    		where leadId = :lea.Id
	    		limit 1];
		cm.Status = 'Waiting List';
		update cm;
        
        system.debug('$$$ cmNew Status '+ [select id, Status
	    		from CampaignMember
	    		where leadId = :lea.Id
	    		limit 1]);
        
        //Simulazione transizione stato iscrizione da waiting list
        WS_BTA_SetStatoMembro.updateMemberCampaign(corso.Id, lea.Id, 'Iscrizione',0);
        
        //Simulazione Passaggio di stato NON compatibile
        WS_BTA_SetStatoMembro.updateMemberCampaign(corso.Id, lea.Id, 'MyFakeStatus',0); 
        
    	Test.stopTest();
    }
    
    static testMethod void Test_WS_BTA_CorsiUtenteCont() {
        
        Account acc = [select id, Z_MacroCat__c
						from Account
						limit 1];

		Contact con = [select id
        				from Contact
        				limit 1];
        
        Campaign corso = [select id
        					from Campaign
        					limit 1];
        
        Test.startTest();
        
        WS_BTA_CorsiUtente.BTACorsiRequest req = new  WS_BTA_CorsiUtente.BTACorsiRequest(1,con.id);
        
        // Chiamata con Mode = 1 ritorno dei corsi a cui è stato invitato il contatto.
        WS_BTA_CorsiUtente.CorsiUtente(req);
        
        // Chiamata con Mode = 2 ritorno dei corsi a cui ha partecipato il contatto    
        Profile prof_WS_ADMIN = TestMethod_Data.getProfile_Z_WS_ADMIN();
        
        User us = TestMethod_Data.createUser();
        us.ProfileId = prof_WS_ADMIN.Id;
        
        system.runAs(us){
        	CampaignMember cm = [select id
        						from CampaignMember
        						limit 1];
	        cm.status = 'Partecipazione';
    	    update cm;
        }
        
        req.mode = 2;
        req.IdContact = con.id;
        
        WS_BTA_CorsiUtente.CorsiUtente(req);
        
        // Chiamata con Contatto non esistente
        req.IdContact = 'MyFakeId';       
        
        WS_BTA_CorsiUtente.CorsiUtente(req);
        
        // Chiamata con Mode non ammesso e contatto inesistente
        req.mode = 5;
             
        WS_BTA_CorsiUtente.CorsiUtente(req);
        
        Test.stopTest();
    }
    
    static testMethod void Test_WS_BTA_CorsiUtenteLead() {
        
        Account acc = [select id, Z_MacroCat__c
						from Account
						limit 1];
        
        Campaign corso = [select id
        					from Campaign
        					limit 1];
        
        Test.startTest();
        
        Lead lea = TestMethod_Data.creaLead();
        insert lea;
        
        //Simulazione codice 1
        WS_BTA_CorsiUtente.BTACorsiRequest req = new  WS_BTA_CorsiUtente.BTACorsiRequest(1,lea.id);
        WS_BTA_CorsiUtente.CorsiUtente(req);
        
        //Aggiornamento stato campagna
        corso.Status = 'Chiuso';
        update corso;
        
        //Creazione membro campagna in stato Partecipazione, necessario per la modalità 2
        CampaignMember cm = new CampaignMember(Status = 'Partecipazione',
        										leadId = lea.Id,
        										campaignId= corso.Id);
        insert cm;

		system.debug('$$$ cm Upd '+[select id,Status
									from CampaignMember
									where id=:cm.Id]);
	
        //Simulazione codice 2
        req.mode = 2;
        WS_BTA_CorsiUtente.CorsiUtente(req);
        
        //Simulazione Lead inesistente
        req.IdContact = '00Q5E0000015lIg';
        WS_BTA_CorsiUtente.CorsiUtente(req);
        
        //Simulazione ID SF diverso da contact e lead
        req.IdContact = '0012000000OFcp0';
        WS_BTA_CorsiUtente.CorsiUtente(req);
        
        //Simulazione id vuoto
        req.IdContact = null;
        WS_BTA_CorsiUtente.CorsiUtente(req);
        
        //Simulazione codice inesistente
        req.mode = 100;
        req.IdContact = lea.Id;
        WS_BTA_CorsiUtente.CorsiUtente(req);
        
 		Test.stopTest();    
    }
    
    static testMethod void Test_WS_BTA_ElencoCorsi() {
        
        Account acc = [select id, Z_MacroCat__c
						from Account
						limit 1];

		Contact con = [select id
        				from Contact
        				limit 1];
        				
        Campaign corso = [select id
        					from Campaign
        					limit 1];

        Test.startTest();
        
        WS_MyBt_ElencoCorsi.MtBtCorsiRequest req = new  WS_MyBt_ElencoCorsi.MtBtCorsiRequest(0);
        
        // Chiamata con Mode = 0 ritorno di tutti i corsi.
        WS_MyBt_ElencoCorsi.ElencoCorsi(req);
        
        //Chiamata con Mode non valido per coprire l'assenza di risultati
        req.mode = 7;
        WS_MyBt_ElencoCorsi.ElencoCorsi(req);
        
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
        
        Date dtToday = date.today();
        
        //01/06/2017:ABorsani:aggiunta per CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
        VariabiliStatiche.runInserimentoStatiMembri = false;
        
        // Creo un corso
        Campaign corso = new Campaign(	Name 		= 'Test WS BTA CREA CORSO',
        								Status 		= Cost.STATO_CAMPAGNA_PIANIFICATO,
        								StartDate 	= dtToday + 30,
        								EndDate		= dtToday +50,
        								Type 		= Cost.TIPO_CAMPAGNE,
        								Z_CF_Localita__c = 'MILANO',
        								Z_CF_MaxPart__c 	= 100,
        								Z_CF_Selezionato__c = true); 
		insert corso;       
        
        // Inserisco gli STATI dei Membri definiti per i Corsi
        List<CampaignMemberStatus> lcmsNew = new List<CampaignMemberStatus>();        
        lcmsNew.add(New CampaignMemberStatus(SortOrder 			= 3,
        										Label 			= 'Invitato',
        										IsDefault 		= true,
        										HasResponded 	= false,
        										CampaignId 		= corso.Id));
        										
        lcmsNew.add(New CampaignMemberStatus(SortOrder 			= 4,
        										Label 			= 'Iscrizione',
        										IsDefault 		= false,
        										HasResponded 	= false,
        										CampaignId 		= corso.Id));
        										
        lcmsNew.add(New CampaignMemberStatus(SortOrder 			= 5,
        										Label 			= 'Partecipazione',
        										IsDefault 		= false,
        										HasResponded 	= true,
        										CampaignId 		= corso.Id));
        
        lcmsNew.add(New CampaignMemberStatus(SortOrder 			= 6,
        										Label 			= 'Disiscrizione',
        										IsDefault 		= false,
        										HasResponded 	= true,
        										CampaignId 		= corso.Id));										
     
		lcmsNew.add(New CampaignMemberStatus(SortOrder 			= 7,
        										Label 			= 'Declinato',
        										IsDefault 		= false,
        										HasResponded 	= true,
        										CampaignId 		= corso.Id));
        
        lcmsNew.add(New CampaignMemberStatus(SortOrder 			= 8,
        										Label 			= 'Waiting List',
        										IsDefault 		= false,
        										HasResponded 	= true,
        										CampaignId 		= corso.Id));
            
		insert lcmsNew;
        
        //Inserimento membro campagna
        CampaignMember cM = new CampaignMember(CampaignId 	= Corso.Id,
        										ContactId 	= con.id,
        										Status 		= 'Invitato');
        insert cm;
	}
}