@isTest
private class Test_Event {
    
    static testMethod void run() {
    	
    		//11/04/2011:ABorsani: creazione account
    		//Creazione istanza account ed inserimento
	        Account acc=new Account();
	        acc.name='TEST ACCOUNT';
	        acc.Z_Region__c='01';
	        acc.BillingCountry='IT';
	        acc.BillingPostalCode='21100';
	        acc.BillingState='VA';
	        acc.BillingStreet='Corso Europa';
	        acc.BillingCity='Varese';
	        acc.Z_Partita_IVA__c='01234567890';
	        acc.Z_Macrocategoria__c=Cost.MACROCAT_GG;
	        acc.Z_Stato_Fatt__c=false;
	        acc.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
        	acc.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';
	        insert acc;
    		
	        Event e = new Event();
	        
	        e.Subject = 'Visita';
	        e.Z_Causale__c = 'V - Trattativa/Preventivo/Offerta';
	        e.IsAllDayEvent = true;
	        e.StartDateTime = e.EndDateTime = DateTime.now();
	        e.WhatId = null;
	        
	        boolean failed = false;
	        try {
	            insert e;
	        } catch (Exception ex) {
	            failed = true;
	        }
	        
	        //System.assert(failed);
	        
	        e = new Event();
	        
	        e.Subject = 'Visita';
	        e.Z_Causale__c = 'V - Trattativa/Preventivo/Offerta';
	        e.IsAllDayEvent = true;
	        e.StartDateTime = e.EndDateTime = DateTime.now();
	        
	        //11/04/2011:ABorsani: sostituita istruzione
	        //e.WhatId = [select Id from Account Limit 1].Id;
	        e.WhatId = acc.Id;
	        
	        insert e;
	        
	        failed = false;
	        try {
	            e.Z_Causale__c = 'A - Fiera';
	            update e;
	        } catch (Exception ex) {
	            failed = true;
	        }
	        //System.assert(failed);
	        
	        // Roberto 04/10/2017
	        failed = false;
	        try {
	        	e.Z_EvtType__c = cost.EVENT_ATTIVITA;
	            e.Subject = 'Attività';
	            e.Z_Localit__c='';
	            e.Z_Causale__c = Util_Event.descAttivita;
	            update e;
	        } catch (Exception ex) {
	            failed = true;
	        }
	        
	        // Roberto 04/10/2017
	        failed = false;
	        try {
	            e.Z_Localit__c = Util_Event.descAttLuogo;
	            //e.Z_Causale__c = Util_Event.descAttivita;
	            update e;
	        } catch (Exception ex) {
	            failed = true;
	        }
	        
	         // Roberto 04/10/2017
	        failed = false;
	        try {
	            e.Z_Localit__c = 'ROMA MILANO TORINO ' + Util_Event.descAttLuogo;
	            e.Z_Causale__c = 'V - Trattativa/Preventivo/Offerta' ;
	            update e;
	        } catch (Exception ex) {
	            failed = true;
	        }
	        // Roberto 04/10/2017
	        failed = false;
	        try {
	            e.Z_Localit__c = Util_Event.descAttLuogo;
	            e.Z_Causale__c = 'V - Trattativa/Preventivo/Offerta' ;
	            update e;
	        } catch (Exception ex) {
	            failed = true;
	        }
	        // Roberto 04/10/2017
	        failed = false;
	        try {
	            e.Z_Localit__c = 'ROMA MILANO TORINO';
	            e.Z_Causale__c = 'V - Trattativa/Preventivo/Offerta' ;
	            update e;
	        } catch (Exception ex) {
	            failed = true;
	        }
	        
	        failed = false;
	        try {
	            e.Subject = 'Attività';
	            e.Z_Causale__c = 'V - Visita Cantiere';
	            update e;
	        } catch (Exception ex) {
	            failed = true;
	        }
	        //System.assert(failed);
	        
	        // Controllo cliente Attivo
	        Event ev = [Select AccountId, Id, Z_Causale__c from Event 
	        			//where Subject = 'Visita' and Z_Causale__c <> 'V - Visita Cantiere' and AccountId <> null limit 1];
	        			where whatid =:e.WhatId limit 1];
	          
	        acc.Z_Stato_Cliente__c = Cost.cliNonAttivo;
	        //11/04/2011:ABorsani: evito il conflitto con la regola di convalida "Account_Blocca_Disattivaz_Cli_Non_Fatt"
	        acc.Z_Stato_Fatt__c = true;
	        update acc;
	        
	        try {
	            ev.Z_Causale__c = 'V - Visita Cantiere';
	            update ev;
	        } catch (Exception ex) {
	            failed = true;
	        }
    }
    
    static testMethod void Event_BI_BU_setTypeAndDateTime()
    {
    	//Creazione cliente
		Account acc=new Account();
		acc.name='TEST ACCOUNT';
		acc.Z_Region__c='01';
		acc.BillingCountry='IT';
		acc.BillingPostalCode='19100';
		acc.BillingState='SP';
		acc.BillingStreet='Corso Italia';
		acc.BillingCity='La Spezia';
		acc.Z_Partita_IVA__c='12345678900';
		acc.Z_Macrocategoria__c=Cost.MACROCAT_GG;
		acc.Z_Stato_Fatt__c=false;
		acc.Z_Macrocategoria_BT__c=Cost.MACROCAT_GG;
        acc.Z_Categoria_BT__c='GG - GROSSISTI CLASSIFICATI';
		insert acc;
		
    	List<Event> listEvt = new List<Event>();
    	Event evt;
    	Test.startTest();
    	
    	for(Integer i =0;i<5;i++)
    	{
    		evt = new Event();
	    	evt.ActivityDateTime = DateTime.now();
	    	evt.DurationInMinutes = 60;
	    	if(i==0)
	    		evt.Z_Duration__c = Cost.evtMorning;
	    	else
	    		if(i==1)
	    			evt.Z_Duration__c = Cost.evtAfternoon;
	    	else
	    		if(i==2)
	    			evt.Z_Duration__c = Cost.evtEvening;
	    	else
	    		if(i==3)
	    			evt.Z_Duration__c = Cost.evtInsertManual;
	    	else
	    		if(i==4)
	    			evt.Z_Duration__c = Cost.evtAllDay;
	    		
	    	//evt.IsAllDayEvent  = true;
	    	evt.WhatId = acc.id;
	    	
	    	listEvt.add(evt);
    	}
    	
    	insert listEvt;
    	
    	
    	Test.stopTest();
    }
    
    //Rosa Pepe: classi testate: Intervento_Handler, EventItem
    static testMethod void test_EventItem()
    {	
    	Id profId=Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;
        
        User testUser=TestMethod_Data.createUser();
        testUser.ProfileId=profId;
        testUser.Username='test@evtItem.it';
    	Account a=TestMethod_Data.createAccount();
    	//a.Z_Macrocategoria__c=Cost.MACROCAT_CAT;
    	a.Z_Macrocategoria__c=Cost.MACROCAT_IQ;
    	insert a;
    	Contact c=TestMethod_Data.creaContact();
    	c.AccountId=a.Id;
    	insert c;
    	testUser.ContactId=c.Id;
    	testUser.Z_CAT_Titolare__c=true;
    	
    	
    	//Creazione cliente
		Account acc=new Account();
		acc.name='TEST ACCOUNT';
		acc.Z_Region__c='01';
		acc.BillingCountry='IT';
		acc.BillingPostalCode='19100';
		acc.BillingState='SP';
		acc.BillingStreet='Corso Italia';
		acc.BillingCity='La Spezia';
		acc.Z_Partita_IVA__c='12345678900';
		acc.Z_Macrocategoria__c=Cost.MACROCAT_IQ;
		acc.Z_Stato_Fatt__c=false;
		acc.Z_Macrocategoria_BT__c='IQ - INSTALLATORI/QUADRISTI';
        acc.Z_Categoria_BT__c='100 - INSTALLATORI GENERICI';
		insert acc;
    	system.runAs(testUser){
	    	Event ev=new Event();
	    	ev.ActivityDate=date.today();
	    	ev.EndDateTime=date.today();
	    	ev.StartDateTime=date.today();
	    	ev.WhatId=acc.id;
	    	ev.Z_Tipo_Intervento__c= Cost.ModInt_RtName_Analogico;
	    	ev.Z_EvtType__c = Cost.evtIntervTec;
	    	insert ev;
	    	
	    	EventItem ev_c=new EventItem(ev);
	    	ev=ev_c.getEv();
	    	String sev=ev_c.getFormatedDate();
	    	
	    	ev.Z_EvtType__c = Cost.evtMessaInServiz;
	    	update ev;
	    	
	    	Intervento_Handler.createModulo(ev.id);
	    	Intervento_Handler.createModuloFromAccount(acc.Id);
    	}
     		//eseguo l'azione come Amministratore
     		Event ev=new Event();
	    	ev.ActivityDate=date.today();
	    	ev.EndDateTime=date.today();
	    	ev.StartDateTime=date.today();
	    	ev.WhatId=acc.id;
	    	ev.Z_Tipo_Intervento__c= Cost.ModInt_RtName_Analogico;
	    	ev.Z_EvtType__c = Cost.evtIntervTec;
	    	insert ev;
	    	
	    	EventItem ev_c=new EventItem(ev);
	    	ev=ev_c.getEv();
	    	String sev=ev_c.getFormatedDate();
	    	
	    	ev.Z_EvtType__c = Cost.evtMessaInServiz;
	    	update ev;
	    	
	    	Intervento_Handler.createModulo(ev.id);
	    	Intervento_Handler.createModuloFromAccount(acc.Id);
    }
    
    //26/01/2012:ABorsani: creato metodo di test
    static testMethod void test_GoogleCalendarController(){
		
		GoogleCalendarController gcc = new GoogleCalendarController();
		
		
		//Richiamo la pagina come utente CAT
		
		Id profId=Test_CreazioneIntervento.getProfileResponsabile_CAT().Id;
        
    	Account acc=TestMethod_Data.createAccount();
    	//acc.Z_Macrocategoria__c=Cost.MACROCAT_CAT;
        acc.Z_Macrocategoria__c=Cost.MACROCAT_IQ;
    	insert acc;
    	
    	Contact con=TestMethod_Data.creaContact();
    	con.AccountId=acc.Id;
    	insert con;
    	
    	User testUser				= TestMethod_Data.createUser();
        testUser.ProfileId			= profId;
        testUser.Username			= 'googlecal@test.org';
    	testUser.ContactId			= con.Id;
    	testUser.Z_CAT_Titolare__c	= true;
    	
    	system.runAs(testUser){
    		
    		gcc = new GoogleCalendarController();
			//gcc.regSelected = '02';
			
			Date dtToday = Date.today();
			
			//Creo un evento su più giorni
			gcc.calEvent = new Event();
			gcc.calEvent.ActivityDate = dtToday;
			gcc.calEventEnd = new Event();
			gcc.calEventEnd.ActivityDate = dtToday.addDays(1);
			gcc.createEvent();
			
			//Creo un evento sul giorno odierno
			gcc.calEvent = new Event(); 
			gcc.calEvent.ActivityDate = dtToday;
			gcc.calEventEnd = new Event(); 
			gcc.calEventEnd.ActivityDate =  dtToday;
			gcc.createEvent();
            
            //Creo un evento sul giorno odierno
			gcc.calEvent = new Event(); 
			gcc.calEvent.ActivityDate = dtToday;
			gcc.calEventEnd = new Event(); 
			gcc.calEventEnd.ActivityDate =  dtToday.addDays(20);
			gcc.createEvent();
			
			//Gestisco l'eccezione impostando date errate
			try{
				gcc.calEvent = new Event(); 
				gcc.calEvent.ActivityDate = dtToday.addDays(1);
				gcc.calEventEnd = new Event();
				gcc.calEventEnd.ActivityDate =  dtToday;
				gcc.createEvent();
				
			}catch(Exception e){}
			
			//Gestisco l'eccezione non specificando la data
			try{
				gcc.calEvent = new Event(); 
				gcc.calEventEnd = new Event();
				gcc.createEvent();
				
			}catch(Exception e){}
    		
    	} //system.runAs(testUser)
    	
    	gcc = new GoogleCalendarController();
    	gcc.getWeeks();
    	gcc.regSelected = 'R02';
		gcc.next();
		gcc.prev();
		gcc.getMonth();
		
  		//Approvo e rifiuto gli eventi creati dal CAT
  		List<GoogleCalendarController.CustomEvent> feeds = gcc.feeds;
  		//feeds[0].selected = true;
  		gcc.approveEvents();
  		
  		//feeds[1].selected = true;
  		gcc.rejectEvents();
  		  	
	}

}