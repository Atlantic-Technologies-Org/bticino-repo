@isTest
public class Test_WS_New_MyBT {
	/*
    * Classe test del WS_MyBT_SetDownloadSw
    */
    static testMethod void Test_WS_MyBT_SetDownloadSw() 
    {
        Z_CAP__c cap    = TestMethod_Data.createCAP();
        insert cap;
        Z_Nazione__c 	naz	=	TestMethod_Data.createNazione();
        insert naz;
        Z_Codice_Oggetto__c	co	=	TestMethod_Data.createCodiceOggetto(Cost.OGGETTO_CLIENTE,1);
        insert co;
        Codice_Servizi__c	cs	=	TestMethod_Data.createCodiceServiziCustomSetting();
        insert cs;
        Z_Qualifica_Contatto__c	qc	=	TestMethod_Data.createQualificaContatto('WS_Test_MyBT_New');
        insert qc;
        Campaign__c				cc	=	TestMethod_Data.createCampaignCustomSetting();
        
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        acc.Z_IDCliente__c = CodificaCliente.getCodiceCliente() + '-001';
        insert acc;
        
        /*Contact con = new Contact();
        con.AccountId = acc.Id;
        con.FirstName = 'yyy';
        con.LastName = 'xxx';
        con.Z_Qualifica_Contatto__c	=	qc.Id;
        con.Z_MacroCat__c = acc.Z_MacroCat__c; //Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        insert con;
        */
        //22/05/2017:ABorsani:sotituito per CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
        //Contact contact               = new Contact();
        Contact con					= TestMethod_Data.creaContact(acc);
        con.Z_Qualifica_Contatto__c	= qc.Id;
        insert con;
        
        //22/05/2017:ABorsani:sotituito per CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
        //Contact contact               = new Contact();
        /*con1.AccountId = acc.Id;
        con1.FirstName = 'yyy1';
        con1.LastName = 'xxx1';
        con1.Z_Qualifica_Contatto__c	=	qc.Id;
        con1.Z_MacroCat__c = acc.Z_MacroCat__c; //Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        insert con1;*/
        Contact con1					= TestMethod_Data.creaContact(acc);
        con1.lastName					+= '1';
        con1.Z_Qualifica_Contatto__c	= qc.Id;
        insert con1;
        
        Lead lea = new Lead();
        lea = TestMethod_Data.creaLead();
        insert lea;
        
        // Creo un corso
        Campaign camp = new Campaign();
        camp.Name = 'Test WS MYBT CREA CAMPAGNA';
        camp.Status = Cost.STATO_CAMPAGNA_PIANIFICATO;
        camp.StartDate = date.Today() + 30;
        camp.Type = 'Software';
        
        try {
            insert camp;
        } catch(Exception e) {
            system.debug('err: '+e);
        }  
        
        //01/06/2017:ABorsani:commentato per CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
        //
        //CampaignMember cM = new CampaignMember();
        //cm.CampaignId = camp.Id;
        //cm.ContactId = con.id;
        //cm.Status = 'Scaricato';
        //cm.LeadId = lea.id;
        //insert cm;        
        //
        
        Test.startTest();
        WS_MyBT_SetDownloadSw.Error pippo = new WS_MyBT_SetDownloadSw.Error();
        pippo.setMsg('00','error');
        
        WS_MyBT_SetDownloadSw.creaMembro((String)camp.Id, (String)con1.Id, 'CNT');
        WS_MyBT_SetDownloadSw.recuperaLead((String)con1.Id,pippo);
        //Chiamata Con CampaingMember Esistente e Imposto da Invitato a Iscrizione
        WS_MyBT_SetDownloadSw.Response resp = WS_MyBT_SetDownloadSw.updateMemberCampaign(camp.id, con.id, '2', true);  
    }
    
    /*
    * Classe test del WS_MyBT_Campagne
    */
    static testMethod void Test_WS_MyBT_Campagne() 
	{
        Z_CAP__c cap    = TestMethod_Data.createCAP();
        insert cap;
        Z_Nazione__c 	naz	=	TestMethod_Data.createNazione();
        insert naz;
        Z_Codice_Oggetto__c	co	=	TestMethod_Data.createCodiceOggetto(Cost.OGGETTO_CLIENTE,1);
        insert co;
        Codice_Servizi__c	cs	=	TestMethod_Data.createCodiceServiziCustomSetting();
        insert cs;
        Z_Qualifica_Contatto__c	qc	=	TestMethod_Data.createQualificaContatto('WS_Test_MyBT_New');
        insert qc;
        Campaign__c				cc	=	TestMethod_Data.createCampaignCustomSetting();        
        
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_Provincia__c);
        acc.Z_IDCliente__c = CodificaCliente.getCodiceCliente() + '-001';
        insert acc;
        
        //22/05/2017:ABorsani:sotituito per CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
        /*Contact con = new Contact();
        con.AccountId = acc.Id;
        con.FirstName = 'yyy';
        con.LastName = 'xxx';
        con.Z_Qualifica_Contatto__c	=	qc.Id;
        con.Z_MacroCat__c = acc.Z_MacroCat__c; //Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        insert con;*/
		Contact con					= TestMethod_Data.creaContact(acc);
        con.Z_Qualifica_Contatto__c	= qc.Id;
        insert con;
        
        Lead lea = new Lead();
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