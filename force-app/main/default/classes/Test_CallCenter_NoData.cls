@isTest
public class Test_CallCenter_NoData {

	/*Dario Buitta 2023-09-07 Pulizia
	//20/03/2014:ABorsani: creato metodo di test
	static testMethod void createRichPrev(){
		
		User us = TestMethod_Data.createUser();
		us.ProfileId = UserInfo.getProfileId();
		
		Z_CAP__c cap;
		Z_Nazione__c nazione;
		
		Group grpQueue;
		
		system.runAs(us){
			
			/*
			//Creo il cap, la nazione e il codice oggetto per l'entità account
	        cap = TestMethod_Data.createCAP();
	        insert cap;
	        
	        nazione = TestMethod_data.createNazione();
	        insert nazione;
	        
	        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
	        insert codOgg;
	        
	        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
	        insert codServCS;
			
			//********** Inizio Creazione listino ed estensione RR ***********
        
	        List<Z_Listino__c> listExt = new List<Z_Listino__c>();
	        List<Pricebook2> listPb = new List<Pricebook2>();
	        TestMethod_Data.createListinoEstensione(Cost.Listino_RR,listExt, listPb);
	        
	        //********** Fine Creazione listino ed estensione RR ***********
			*/
	/*Dario Buitta 2023-09-07 Pulizia
			
			//Creo la coda
			grpQueue = new Group(Name='myQueue', DeveloperName='myQueue', type='Queue');
	        insert grpQueue;
	        
	        List<QueuesObject> listCode = new List<QueuesObject>();
	        listCode.add(new QueueSObject(QueueID = grpQueue.id, SobjectType = sObjectType.Z_RichiestaPreventivo__c.getName()));
	        listCode.add(new QueueSObject(QueueID = grpQueue.id, SobjectType = sObjectType.Z_Offerta__c.getName()));
	        listCode.add(new QueueSObject(QueueID = grpQueue.id, SobjectType = sObjectType.Z_Preventivista__c.getName()));
	        insert listCode;
			
		}

        //Creazione cliente
        //Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        //insert acc;
		Account acc = [select id
					  from Account
					  limit 1];
					  
		//Case tkt = TestMethod_Data.createCase();
        //tkt.AccountId = acc.Id;
		//insert tkt;
		
		Case tkt = [select id
					from Case 
					limit 1];	
		
		//Inserimento allegato sul tkt per copertura
		Attachment att = new Attachment(Name='att',Body=Blob.valueOf('a'),ParentId=tkt.Id);
		insert att;
		
		Test.startTest();
		
		Casi_Handler.createRichPrev(tkt.Id);
		
		//Imposto il servizio "Preventivi Quadri"
		tkt.Z_Caso_Servizio__c = Cost.tktServ_PrevQuadri;
		update tkt;
		
		Casi_Handler.createRichPrev(tkt.Id);
		
		//Imposto sul custom setting la coda titolare della rich. prev.
		Offerta__c offCS = TestMethod_Data.createOffertaCustomSetting();
		offCS.Z_CodaEntePrevQuadri__c = grpQueue.DeveloperName;
		update offCS;
		
		Casi_Handler.createRichPrev(tkt.Id);
		
		//Poiché non si trova l'utente, aggiorno il custom setting per impostare l'utente
		RichPrevCost__c rpCS = TestMethod_Data.createRichPrevCustomSetting();
		rpCS.Z_AlternFTCTkt__c = us.Username;
		update rpCS;
		
		//Ripeto l'operazione ma mancano le code di preventivazione (quella del richiedente)
		//In questo caso copro la parte di catch nell'eccezione
		Casi_Handler.createRichPrev(tkt.Id);
		
		List<Z_Preventivista__c> listPrev = TestMethod_Data.createCodeEntiPrev(
													new List<String>{Cost.RP_SISTEMA_QUADRI,Cost.RP_SISTEMA_MYHOME});
		for(Z_Preventivista__c prev: listPrev)
			prev.Z_Funzione__c		= offCS.Z_CodaPreventivista__c;
		insert listPrev;
		
		//Generazione richiesta preventivo e offerta
		Casi_Handler.createRichPrev(tkt.Id);
		
		//Cancellazione tkt
		Casi__c cCost = new Casi__c(setupOwnerId=UserInfo.getOrganizationId());
		insert cCost;		
		delete tkt;
		
		Casi_Handler.createRichPrev(tkt.Id);
		
		//Generazione tkt My Home		
		tkt = TestMethod_Data.createCase();
        tkt.AccountId 			= acc.Id;
        tkt.Z_Caso_Servizio__c	= Cost.ServPrevMH;
		insert tkt;
		
		Casi_Handler.createRichPrev(tkt.Id);
		
		Test.stopTest();
	}*/
	 
	static testMethod void ClienteNonReperibile_UteFin(){
		
		Test.startTest();
		
		Case tkt = [select id, Priority, Z_Utente_Finale_Telefono__c, Z_NumTentativi__c
					from Case
					limit 1];
		
		tkt.Z_Utente_Finale_Telefono__c = '012345';
		tkt.Z_NumTentativi__c = null;
		update tkt;

		//Simulazione cliente non reperibile
        Casi__c casiCost = Casi__c.getInstance();
        
        decimal total = casiCost.MaxNumTentativi__c;
        for(decimal i=0;i<=total; i++){
            
            if(i==1){
                //Imposto la priorità alta per coprire la classe
                tkt.Priority = casiCost.PriorityHigh__c;
                update tkt;
            }
            
            Casi_Handler.ClienteNonReperibile(tkt.Id);
        } //for(decimal i=0;i<=total; i++)
        
        delete tkt;
        Casi_Handler.ClienteNonReperibile(tkt.Id);
        
        Test.stopTest();
	}
	
	static testMethod void ClienteNonReperibile_CellCC(){
		
		Test.startTest();
		
		//Estrazione nominativo per campo cellulare CC
		Contact con = [select id, Z_Cellulare__c
						from Contact
						limit 1];
		con.Z_Cellulare__c = '012345';
		update con;
		
		//Valorizzazione campo Z_CellulareNominativo_CC__c dopo aggiornamento ticket
		Case tkt = [select id, Priority, ContactId, Z_NumTentativi__c
					from Case
					limit 1];
		tkt.ContactId = con.id;
		tkt.Z_NumTentativi__c = null;
		update tkt;

		tkt = [select id, Priority, Z_CellulareNominativo_CC__c
				from Case
				limit 1];

		system.assert(tkt.Z_CellulareNominativo_CC__c==con.Z_Cellulare__c,
							'Z_CellulareNominativo_CC__c è vuoto sul ticket, quando dovrebbe essere valorizzato');

		//Simulazione cliente non reperibile
        Casi__c casiCost = Casi__c.getInstance();
        
        decimal total = casiCost.MaxNumTentativi__c;
        for(decimal i=0;i<=total; i++){
            
            if(i==1){
                //Imposto la priorità alta per coprire la classe
                tkt.Priority = casiCost.PriorityHigh__c;
                update tkt;
            }
            
            Casi_Handler.ClienteNonReperibile(tkt.Id);
        } //for(decimal i=0;i<=total; i++)
        
        delete tkt;
        Casi_Handler.ClienteNonReperibile(tkt.Id);
        
        Test.stopTest();
	}
	
	static testMethod void ClienteNonReperibile_CellNom(){
		
		Test.startTest();
		
		//Estrazione nominativo per campo cellulare nominativo
		Contact con = [select id, MobilePhone
						from Contact
						limit 1];
		con.MobilePhone = '012345';
		update con;
		
		//Valorizzazione campo Z_CellulareNominativo__c dopo aggiornamento ticket
		Case tkt = [select id, Priority, ContactId, Z_NumTentativi__c
					from Case
					limit 1];
		tkt.ContactId 		= con.id;
		tkt.Z_NumTentativi__c = null;
		update tkt;

		tkt = [select id, Priority, Z_Cell_Nominativo__c
				from Case
				limit 1];

		system.assert(tkt.Z_Cell_Nominativo__c==con.MobilePhone,
							'Z_Cell_Nominativo__c è vuoto sul ticket, quando dovrebbe essere valorizzato');

		//Simulazione cliente non reperibile
        Casi__c casiCost = Casi__c.getInstance();
        
        decimal total = casiCost.MaxNumTentativi__c;
        for(decimal i=0;i<=total; i++){
            
            if(i==1){
                //Imposto la priorità bassa per coprire la classe
                tkt.Priority = casiCost.PriorityHigh__c;
                update tkt;
            }
            
            Casi_Handler.ClienteNonReperibile(tkt.Id);
        } //for(decimal i=0;i<=total; i++)
        
        delete tkt;
        Casi_Handler.ClienteNonReperibile(tkt.Id);
        
        Test.stopTest();
	}
	
	static testMethod void ClienteNonReperibile_PriorityLow(){
		
		Test.startTest();

		//Simulazione cliente non reperibile
        Casi__c casiCost = Casi__c.getInstance();

		//Cambio la priorità in Bassa
		Case tkt = [select id, Priority
					from Case
					limit 1];
		tkt.Priority 		= casiCost.PriorityLow__c;
		update tkt;

        //decimal total = casiCost.MaxNumTentativi__c;
        //for(decimal i=0;i<=total; i++)
            Casi_Handler.ClienteNonReperibile(tkt.Id);


		//Imposto una priorità diversa da Alta e Bassa
		tkt = [select id, Priority, Z_NumTentativi__c
					from Case
					limit 1];
		tkt.Priority 		= 'My Priority';
		tkt.Z_NumTentativi__c = null;
		update tkt;
		Casi_Handler.ClienteNonReperibile(tkt.Id);
		
		//Chiusura Ticket ripristinando priority
		tkt = [select id, Status, Priority
				from Case
				limit 1];
		tkt.Status 		= Cost.Caso_Status_Chiuso;
		tkt.Priority 		= casiCost.PriorityLow__c;
        tkt.CheckChiudiCaso__c = true;
		update tkt;
        Casi_Handler.ClienteNonReperibile(tkt.Id);
        
        Test.stopTest();
	}
	
	/**
    * Metodo di Test
    * Classe:           EmailContentController 
    * Autore:           Carmine Barbuto
    * Data creazione:   18/11/2010
    * Ultima modifica:  22/09/2011- ABorsani: spostato metodo e aumentata copertura 
    *                   07/12/2011- ABorsani: gestione multi allegato
    *					31/03/2017:ABorsani spostato da classe Test_CallCenter
    **/
    static testMethod void EmailContentCtrl(){

        Case ticket = [select Id
        				from Case
        				limit 1];

    	Email__c emailCS = [select id, IDProfiloBO__c
    					 	from Email__c
    					 	limit 1];
    	emailCS.IDProfiloBO__c = UserInfo.getProfileId();
    	update emailCS;
        
        Test.startTest();
        // Impostazioni pagina per il passaggio dei parametri
        PageReference pageEmail = Page.emailContent;
        Test.setCurrentPage(pageEmail);
        
        // Istanzio la classe
        EmailContentController that = new EmailContentController();
        that.postController();
        
        ApexPages.currentPage().getParameters().put('caseId', ticket.Id);
        that = new EmailContentController();
        that.postController();
        
        //Creo gli allegati
        Attachment att;
        for(integer i=0;i<3;i++){
            att = new Attachment();
            att.Name = 'FileTest'+i+'.txt';
            att.Body = Blob.valueof('TestBlob');
            //Aggiungo il file alla lista degli allegati
            that.newAttachments.add(att);
        }
        that.addAttachment();
        
        if(that.listCustAtt != null && !that.listCustAtt.isEmpty()){
            that.listCustAtt.get(0).selected = false;
            that.listCustAtt.get(1).selected = true;
        }
        that.removeAttachment();
        
		// Test Metodi
        if(!that.allegati.isEmpty()){
            that.cancel();
        }
        
        att = att.clone(false);
        that.addAttachment();
        that.templateSms();
        
        att = att.clone(false);
        that.addAttachment();
        that.templateFax();
        
        att = att.clone(false);
        that.addAttachment();
        that.templateEmail();
                
        that.email.CcAddress    = 'test@test.test';
        that.email.BccAddress   = 'test@test.test';
        that.email.Subject      = 'TestSubject';
        that.email.TextBody     = 'BodyTest';
        that.email.ToAddress    = 'testTo@test.test';
        
        att = new Attachment();
        att.Name = 'FileTest.txt';
        att.Body = Blob.valueof('TestBlob');
        that.newAttachments.add(att);
        that.addAttachment();
          
        WFCAFGUtilities.stop = false;  
        that.sendEmail();
        that.backToCase();
        
        //22/09/2011:ABorsani: aggiunta copertura metodi mancanti        
        that.addEmail();
        that.removeEmail();
        
        Test.stopTest();
    }
    
    //08/09/2017:ABorsani:aggiunto per CRM-824:Gestione pre-iam per tkt preventivazione
    static testMethod void EmailContentCtrlIAM(){
    	
    	Case tkt = [select Id, Z_Caso_Oggetto__c, ContactId, Contact.Email
        				from Case
        				limit 1];
        
        Contact con = [select id
        				from Contact
        				limit 1];
        
        //Associazione contatto al ticket
        tkt.ContactId = con.Id;
        update tkt;
        
        //Creazione email template
        EmailTemplate et= createEmailTemplate();
        et.DeveloperName += '_1';
        
        EmailTemplate etIAM= createEmailTemplate();
        etIAM.DeveloperName += 'IAM';
        etIAM.Body			+=	'IAM';
        
        system.runAs(new User(Id=UserInfo.getUserId())){
        	
        	insert new List<EmailTemplate>{et, etIAM};
        }
        
        //Creazione Param Email CC
        ParamEmailCC__c pecc = createParamEmailCC(tkt.Z_Caso_Oggetto__c, EmailContentController.typeEmail, et.DeveloperName, etIAM.DeveloperName);
        insert pecc;
        
        Test.startTest();
        
        // Istanzio la classe
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        
        mapParams.put(EmailContentController.paramCaseId, tkt.Id);
        
        EmailContentController that = new EmailContentController();
        that.postController();
        system.assert(that.email.TextBody==et.Body,'Deve essere utilizzato il template NON IAM');
        
        //Creazione portal user
        Z_PortalUser__c pu 	= TestMethod_Data.createPortalUser(tkt.ContactId, null);
        pu.Z_Login__c 		= tkt.Contact.Email;
        pu.Z_isEnabled__c 	= true;
        pu.Z_Inattivo_x_decorrenza__c = false;
        insert pu;
        
        //Riaccedo alla pagina
        that = new EmailContentController();
        that.postController();
        
        //Si simula l'aggiunta del contatto alla mail
        that.nomAdd = true;
        that.addEmail();
        system.assert(that.email.TextBody==etIAM.Body,'Deve essere utilizzato il template IAM per presenza portal user');
        
        //Si simula la rimozione del contatto alla mail
        that.nomAdd = false;
        that.removeEmail();
        //system.assert(that.email.TextBody==et.Body,'Deve essere utilizzato il template normale perché rimosso contatto dal messaggio');
        
        test.stopTest();
    }
    
    /*---------------------------------------------------------------------------------*/    
    // TEST METHOD della classe: TemplateConfigController 
    // Autore:           Carmine Barbuto - 05/01/2011 
    /*---------------------------------------------------------------------------------*/    
    static testMethod void TemplateConfig(){
        
        Test.startTest();
        
        //Creazione email template
        EmailTemplate et= createEmailTemplate();
        
        EmailTemplate etIAM= createEmailTemplate();
        etIAM.DeveloperName += 'IAM';
        etIAM.Body			+=	'IAM';
        
        system.runAs(new User(Id=UserInfo.getUserId())){
        	
        	insert new List<EmailTemplate>{/*et,*/ etIAM};
        }
        
        //Creazione Param Email CC
        ParamEmailCC__c pecc = createParamEmailCC('my template name', EmailContentController.typeEmail, et.DeveloperName, etIAM.DeveloperName);
        insert pecc;
        
        // Istanzio la classe
        TemplateConfigController that = new TemplateConfigController();
        
        // Test Metodi
        that.getObjectList();
        that.getTemplateList();
        that.toUpdate = pecc.Id;
        that.updateCond();
        that.addCond();
        that.removeCond();
        that.addCond();
        that.cloneId = 1;
        that.cloneCond();
        that.saveCond();
        that.addCond();
        that.toDelete = pecc.Id;
        that.deleteCond();
        
        Test.stopTest();
    }    
    
    
    static testMethod void SendMyHomeProEmail(){

    	Test.startTest();
    	
    	Account acc = [select id, Z_Posta_Elettronica__c
    					from Account
    					limit 1];
    	acc.Z_Posta_Elettronica__c = null;
    	update acc;
    	
    	Case tkt = [select Id, Z_Email_UteFin_2__c
        				from Case
        				limit 1];
    	
    	//Rimozione email per coprire il caso
    	tkt.Z_Email_UteFin_2__c = null;
    	tkt.Z_Account_Email__c 	= null;
    	update tkt;
    	
        Casi_Handler.SendMyHomeProEmail(tkt.Id);

		//Specifico l'email affinché scatti la regola di flusso
        tkt.Z_Email_UteFin_2__c = 'test@email.com';
        update tkt;
        
        Casi_Handler.SendMyHomeProEmail(tkt.Id);
        
        //Cancellazione ticket
        delete tkt;
        Casi_Handler.SendMyHomeProEmail(tkt.Id);
        
        Test.stopTest();
	}
	
	/*---------------------------------------------------------------------------------*/    
    // TEST METHOD della classe:Cases_STC_FTC_CAT
    // A.Franzini - 01.07.2011
    /*---------------------------------------------------------------------------------*/    
    static testMethod void Cases_STC_FTC_CAT_Test() 
    {   
        //Creo un cliente CAT affinché il codice servizi di account e contatto
        // siano diversi
        /*Account acc = TestMethod_Data.createAccount();
        acc.Z_Macrocategoria__c = Cost.MACROCAT_CAT;
        insert acc;
        WFCAFGUtilities.stop = false;*/
        
        Account acc = [select id,Z_Codice_Servizi__c,Z_MacroCat__c
        				from Account
        				//where id= :acc.Id
        				limit 1];
        system.debug('$$$ acc.Z_Codice_Servizi__c '+acc.Z_Codice_Servizi__c);
        
        /*Contact con = TestMethod_Data.creaContact();
        con.AccountId = acc.Id;
        con.Z_MacroCat__c = acc.Z_MacroCat__c; //01/03/2016 - Rotatori - Aggiunto per Regola di Convalida sulla Macrocategoria a livello di Contact
        insert con;
        WFCAFGUtilities.stop = false;
        */
        
        Contact con = [select id, Z_Codice_Servizi_Contatto__c
        		from Contact
        		//where id = :con.Id
        		limit 1];     
        system.debug('$$$ con.Z_Codice_Servizi_Contatto__c '+con.Z_Codice_Servizi_Contatto__c);
        
        Test.startTest();
        
        Cases_STC_FTC_CAT csfc = new Cases_STC_FTC_CAT();        
        Messaging.InboundEmail email = new Messaging.InboundEmail();        
        Messaging.InboundEnvelope env = new Messaging.InboundEnvelope();
        //Imposto un codice servizi NON valido per coprire il codice (parametro tra 1 e 2)
        email.plainTextBody = '<0>0<1>'+con.Z_Codice_Servizi_Contatto__c+'AAA<2>001<3>002<stop>'; 
        email.fromAddress = 'PIPPO@PLUTO.COM'; 
        email.subject = 'Btcallmail - create ticket TPC1';                      
        csfc.handleInboundEmail(email, env);  //Crea tkt in casella per il contatto
        
        //Imposto un codice servizi corretto
        email.plainTextBody = '<0>0<1>'+con.Z_Codice_Servizi_Contatto__c+'<2>001<3>002<stop>';
        csfc.handleInboundEmail(email, env);
        
        //Genero il sollecito passando nuovamente la stessa mail
        csfc.handleInboundEmail(email, env);
        
        //12/07/2012:ABorsani: verifico che il sollecito non sia generato qualora lo stato
        //                     del ticket differisce da "Da Assegnare" e invio mail
        Case tkt = [select id 
                   from Case 
                   where Z_CS_Nominativo__c = :con.Z_Codice_Servizi_Contatto__c 
                        and Z_TktCasella__c = true limit 1];
       
        tkt.Status = 'mystatus';
        update tkt;
        
        csfc.handleInboundEmail(email, env);
        
        // Imposto i parametri con DAS diversi (parametro da 0 a 1)
        // e invoco il metodo per inviare la mail
        email.plainTextBody = '<0>1<1>'+con.Z_Codice_Servizi_Contatto__c+'<2>001<3>002<4>URGENTE<stop>';
        csfc.handleInboundEmail(email, env);
        
        email.plainTextBody = '<0>1<1>'+con.Z_Codice_Servizi_Contatto__c+'<2>001<3>002<4>test<stop>';
        csfc.handleInboundEmail(email, env);
        
        email.plainTextBody = '<0>4<1>'+con.Z_Codice_Servizi_Contatto__c+'<2>001<3>002<4>test<stop>';
        csfc.handleInboundEmail(email, env);
        
        email.plainTextBody = '<0>5<1>'+con.Z_Codice_Servizi_Contatto__c+'<2>001<3>002<4>test<stop>';
        csfc.handleInboundEmail(email, env);

        Test.stopTest();
        
        //Simulo la chiamata dal CAT
        email.subject = 'Btcallmail - create ticket TPC3';
        //Imposto un codice servizi NON valido per coprire il codice (parametro tra 1 e 2)
        email.plainTextBody = '<0>0<1>'+acc.Z_Codice_Servizi__c+'AAA<2>001<3>002<stop>';
        csfc.handleInboundEmail(email, env);
        
        //Imposto un codice servizi corretto
        email.plainTextBody = '<0>0<1>'+acc.Z_Codice_Servizi__c+'<2>001<3>002<stop>';
        csfc.handleInboundEmail(email, env);
   
        //Genero il sollecito passando nuovamente la stessa mail
        csfc.handleInboundEmail(email, env);

        //12/07/2012:ABorsani: verifico che il sollecito non sia generato qualora lo stato
        //                     del ticket differisce da "Da Assegnare" e invio mail
        tkt = [select id 
               from Case 
               where Z_Account_Codice_Servizi__c = :acc.Z_Codice_Servizi__c 
                    and Z_TktCasella__c = true limit 1];
       
        tkt.Status = 'mystatus';
        update tkt;
        
        csfc.handleInboundEmail(email, env);
        
        //Genero una mail passando il codice servizi dell'account e rimuovo i tkt
        // in casella del contatto per coprire il codice
        tkt = [select id,Status 
                   from Case 
                   where Z_CS_Nominativo__c = :con.Z_Codice_Servizi_Contatto__c 
                        and Z_TktCasella__c = true limit 1];
        
        
        //Invio la mail passando il codice servizi del nominativo
        email.plainTextBody = '<0>0<1>'+con.Z_Codice_Servizi_Contatto__c+'<2>001<3>002<stop>';
        csfc.handleInboundEmail(email, env);
        
        //Riporto il ticket su "Da Assegnare" e invio la mail
        tkt.Status = Cost.Caso_Status_Assegn;
        update tkt;
        
        email.plainTextBody = '<0>0<1>'+con.Z_Codice_Servizi_Contatto__c+'<2>001<3>002<stop>';
        csfc.handleInboundEmail(email, env);
        
        //Rimuovo i tkt in casella per account e contatto
        
        List<Case> listTkt = [select id from Case where 
                              ((Z_CS_Nominativo__c = :con.Z_Codice_Servizi_Contatto__c) or
                              (Z_Account_Codice_Servizi__c = :acc.Z_Codice_Servizi__c)) 
                                and Z_TktCasella__c = true];
          
        delete listTkt;
        
        //Invio mail per contatto e cliente     
        email.plainTextBody = '<0>0<1>'+con.Z_Codice_Servizi_Contatto__c+'<2>001<3>002<stop>';
        csfc.handleInboundEmail(email, env);        
        
        //Rimuovo il tikcte appena creato per coprire la parte mancante
        listTkt = [select id from Case where 
                              ((Z_CS_Nominativo__c = :con.Z_Codice_Servizi_Contatto__c) or
                              (Z_Account_Codice_Servizi__c = :acc.Z_Codice_Servizi__c)) 
                                and Z_TktCasella__c = true];
          
        delete listTkt;
        
        email.plainTextBody = '<0>0<1>'+acc.Z_Codice_Servizi__c+'<2>001<3>002<stop>';
        csfc.handleInboundEmail(email, env);
        
        /* 12/07/2012:ABorsani: commentata versione precedente
        //// Creo un utente con codice servizi
        //Contact nom = new Contact();
        //nom.Z_Codice_Servizi_Contatto__c = '111';
        //nom.LastName = 'Nom Prova';
        //nom.Z_Nominativo_Principale__c = true;
        //nom.Z_Qualifica_Contatto__c = [Select Id, Name from Z_Qualifica_Contatto__c where Name = 'TITOLARE'].Id;
        //nom.AccountId = [Select Id from Account where Z_IDCliente__c = '9999-000'].Id;
        //insert nom;
        
        // Imposto i parametri con subject e DAS (nel body) diversi e invoco il metodo per inviare la mail
        Cases_STC_FTC_CAT csfc1 = new Cases_STC_FTC_CAT();        
        Messaging.InboundEmail email1 = new Messaging.InboundEmail();        
        Messaging.InboundEnvelope env1 = new Messaging.InboundEnvelope();   
        email1.plainTextBody = '<0>0<1>16<2>001<3>002<stop>';  // FTC A.Piazza 
        email1.fromAddress = 'PIPPO@PLUTO.COM'; 
        email1.subject = 'Btcallmail - create ticket TPC1';                      
        csfc1.handleInboundEmail(email1, env1);
        
        // Invoco la classe per lo stesso utente       
        Cases_STC_FTC_CAT csfc12 = new Cases_STC_FTC_CAT();        
        Messaging.InboundEmail email12 = new Messaging.InboundEmail();        
        Messaging.InboundEnvelope env12 = new Messaging.InboundEnvelope();   
        email12.plainTextBody = '<0>0<1>16<2>001<3>002<stop>';   // FTC A.Piazza 
        email12.fromAddress = 'PIPPO1@PLUTO1.COM'; 
        email12.subject = 'Btcallmail - create ticket TPC1';                      
        csfc12.handleInboundEmail(email12, env12);
        
        Cases_STC_FTC_CAT csfc2 = new Cases_STC_FTC_CAT();        
        Messaging.InboundEmail email2 = new Messaging.InboundEmail();        
        Messaging.InboundEnvelope env2 = new Messaging.InboundEnvelope();   
        email2.plainTextBody = '<0>1<1>aaa<2>001<3>002<stop>';   
        email2.fromAddress = 'PIPPO@PLUTO.COM'; 
        email2.subject = 'Btcallmail - create ticket TPC3';                      
        csfc2.handleInboundEmail(email2, env2);

        Cases_STC_FTC_CAT csfc3 = new Cases_STC_FTC_CAT();        
        Messaging.InboundEmail email3 = new Messaging.InboundEmail();        
        Messaging.InboundEnvelope env3 = new Messaging.InboundEnvelope();   
        email3.plainTextBody = '<0>2<1>aaa<2>001<3>002<stop>';   
        email3.fromAddress = 'PIPPO@PLUTO.COM'; 
        email3.subject = 'Btcallmail - create ticket TPC3';                      
        csfc3.handleInboundEmail(email3, env3);
        
        Cases_STC_FTC_CAT csfc4 = new Cases_STC_FTC_CAT();        
        Messaging.InboundEmail email4 = new Messaging.InboundEmail();        
        Messaging.InboundEnvelope env4 = new Messaging.InboundEnvelope();   
        email4.plainTextBody = '<0>3<1>aaa<2>001<3>002<stop>';   
        email4.fromAddress = 'PIPPO@PLUTO.COM'; 
        email4.subject = 'Btcallmail - create ticket TPC1';                      
        csfc4.handleInboundEmail(email4, env4);
        
        Cases_STC_FTC_CAT csfc5 = new Cases_STC_FTC_CAT();        
        Messaging.InboundEmail email5 = new Messaging.InboundEmail();        
        Messaging.InboundEnvelope env5 = new Messaging.InboundEnvelope();   
        email5.plainTextBody = '<0>5<1>aaa<2>001<3>002<stop>';   
        email5.fromAddress = 'PIPPO@PLUTO.COM'; 
        email5.subject = 'Btcallmail - create ticket TPC3';                      
        csfc5.handleInboundEmail(email5, env5);
        
        // Entro come un cliente CAT conosciuto: Domo Sistem
        Cases_STC_FTC_CAT csfc6 = new Cases_STC_FTC_CAT();        
        Messaging.InboundEmail email6 = new Messaging.InboundEmail();        
        Messaging.InboundEnvelope env6 = new Messaging.InboundEnvelope();   
        email6.plainTextBody = '<0>4<1>95807550<2>001<3>002<stop>';   
        email6.fromAddress = 'PIPPO6@PLUTO6.COM'; 
        email6.subject = 'Btcallmail - create ticket TPC3';                      
        csfc6.handleInboundEmail(email6, env6);
        
        // Entro come un nominativo CAT conosciuto: Tosini Renzo
        Cases_STC_FTC_CAT csfc7 = new Cases_STC_FTC_CAT();        
        Messaging.InboundEmail email7 = new Messaging.InboundEmail();        
        Messaging.InboundEnvelope env7 = new Messaging.InboundEnvelope();   
        email7.plainTextBody = '<0>4<1>32201<2>001<3>002<stop>';   
        email7.fromAddress = 'PIPPO7@PLUTO7.COM'; 
        email7.subject = 'Btcallmail - create ticket TPC3';                      
        csfc7.handleInboundEmail(email7, env7);
        */
    }
	
	@testSetup
	public static void generateData(){
		
		Z_CAP__c cap;
		Z_Nazione__c nazione;
		
		//Creo il cap, la nazione e il codice oggetto per l'entità account
        cap = TestMethod_Data.createCAP();
        insert cap;
        
        nazione = TestMethod_data.createNazione();
        insert nazione;
        
        Z_Codice_Oggetto__c codOgg = TestMethod_data.createCodiceOggetto(Cost.OGGETTO_CLIENTE, 0);
        insert codOgg;
        
        Codice_Servizi__c codServCS = TestMethod_Data.createCodiceServiziCustomSetting();
        insert codServCS;
	      
	    //********** Inizio Creazione listino ed estensione RR ***********
        
        List<Z_Listino__c> listExt = new List<Z_Listino__c>();
        List<Pricebook2> listPb = new List<Pricebook2>();
        TestMethod_Data.createListinoEstensione(Cost.Listino_RR,listExt, listPb);
        
        //********** Fine Creazione listino ed estensione RR ***********  
	    
	    //Creazione custom setting email
		TestMethod_Data.createEmailCustomSetting();
		
		//Usato per la generazione dei contatti
        TestMethod_Data.createCampaignCustomSetting();
	    
	    //Creazione custom setting casi
		Casi__c casiCS =  TestMethod_Data.createCasiCustomSetting();
		casiCS.MaxNumTentativi__c 		= 3;
		casiCS.PriorityHigh__c 			= 'Alta';
		casiCS.PriorityLow__c 			= 'Bassa';
		casiCS.ExtendMinutesUrgent__c 	= 5;
		casiCS.ExtendMinutesLow__c 		= 30;
		casiCS.ExtendMinutesHigh__c		= 15;
		insert casiCS;
		
	    //Creazione cliente
        Account acc = TestMethod_Data.createAccountNew(cap.Z_Localit__c, cap.Name, cap.Z_provincia__c);
        acc.sede_invio_NC__c = true;
        acc.Z_Flag_SedeOmaggio__c = true;
        acc.sede_invio_extrasconto__c = true;
        insert acc;
		
		//Generazione tkt
		Case tkt = TestMethod_Data.createCase();
        tkt.AccountId = acc.Id;
		insert tkt;

        Contact con		= TestMethod_Data.creaContact();
		con.AccountId 	= acc.Id;
		con.Email		= 'test@myEmail.org';
		insert con;
	}
	
	public static EmailTemplate createEmailTemplate(){
    	
    	return new EmailTemplate(FolderId		= UserInfo.getUserId(),
						    	Body			= 'test',
						    	DeveloperName	= 'test',
						    	name			= 'test',
						    	TemplateType	= 'text',
						    	IsActive		= true
    						);
    }
    
    public static ParamEmailCC__c createParamEmailCC(String tktSubj, String msgType, String templName, String IAMTemplName){
    	
    	return new ParamEmailCC__c(Oggetto_Ticket__c	= tktSubj,
    								Tipo_messaggio__c	= msgType,
    								Nome_Template__c	= templName,
									Z_NomeTemplateIAM__c= IAMTemplName
    								);
    }
}