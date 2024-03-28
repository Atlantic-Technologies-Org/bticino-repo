/**
*
* Autore:       Carmine Barbuto
* Data:         28/06/2011
* Descrizione:  Classe per gestire i calendari dei CAT tramite Google Calendar.
*				1. Accesso a Google
*				2. Generazione eventi richiesta chiusura dai CAT
*				3. Approvazione-Annullamento richieste da BTICINO	
*       
*				//02/11/2011:ABorsani: la versione sviluppata da Carmine è funzionante fino alla versione 18.0
*									   per poter aggiornare i custom setting; A partire dalla 18.0 i custom 
*									   setting non si possono più aggiornare perché il campo id viene nascosto
*				
**/
public class GoogleCalendarController {
	
	// URL ACCESSO LOGIN
	public String scope = 'http://www.google.com/calendar/feeds/';
    public String forceReDirect = '/_ui/core/google/GoogleAuthSubCallback?url=' ;
	public String googleRedir = 'https://www.google.com/accounts/AuthSubRequest?next=';
	public String myApp = EncodingUtil.urlEncode('/apex/catCalendar', 'UTF-8');
	public String nextURL = 'https://cs8.salesforce.com' + forceReDirect + myApp;
	public String tokenRequestUrl  = googleRedir + EncodingUtil.urlEncode(nextURL, 'UTF-8') + '&session=1&secure=0&scope=' + scope;
	
	// GESTIONE TOKEN
	public Boolean 			hasToken 	{get; set;}
	public Utility__c 		ut 			{get; set;}
	
	public Utility__c 		ev 			{get; set;}
	
	// OGGETTI
	public Event		calEvent		{get; set;}
	public Event		calEventEnd		{get; set;}	
	public Account		cat				{get; set;}
	
	public List<CustomEvent>	feeds	{get; set;}
	public List<Account>		cats	{get; set;}
	
	public Boolean		isCAT			{get; set;}
	private	Date		dtToday			{get; set;}
	private	Date		firstDayYear	{get; set;}
	private	Date		lastDayYear		{get; set;}
	
	public List<selectOption> lstRegion	{get; set;}
	public String				regSelected	{get; set;}
	private Date currentDay;
  	Map<String,set<Id>> mapRegionCAT;
  
  
  	public Event		evtCATDa		{get; set;}
  	public Event		evtCATA			{get; set;}
  	
  
  	private List<Event> events;
  	private Month month;
	
	
	public GoogleCalendarController() {
		
		try{
			
			dtToday = Date.today();
			firstDayYear = Date.newInstance(dtToday.Year(),1,1);
			lastDayYear = Date.newInstance(dtToday.Year(),12,31);
			
			evtCATDa = new Event(ActivityDate=firstDayYear);
			evtCATA  = new Event(ActivityDate=lastDayYear);
			
			hasToken = false;
			ev = Utility__c.getInstance();
			isCAT = ev.CATProfile__c;
			//ut = [SELECT Id, GoogleToken__c FROM Utility__c WHERE SetupOwnerId =:UserInfo.getUserId() OR SetupOwnerId =:UserInfo.getProfileId()];
			//ut = [SELECT RT_EvtIndispCAT__c/*GoogleToken__c*/ FROM Utility__c WHERE SetupOwnerId =:UserInfo.getUserId()];
			ut = Utility__c.getInstance();
			system.debug('$$$ ev '+ev+ ' -ut '+ut);
			//if (ut.GoogleToken__c != null && ut.GoogleToken__c != '') hasToken = true;
			cats = new List<Account>();
			
			// Per gestire data finale (e avere input field calendar)
			calEventEnd = new Event();
			system.debug('$$$ calEventEnd '+calEventEnd);
			if (isCAT) {
				// Ottengo CAT portale
				User portal = [SELECT Id, AccountId 
                               FROM User WHERE Id =:UserInfo.getUserId()];
				cat = [SELECT Id, Name 
                       FROM Account WHERE Id =:portal.AccountId];
				// Per gestire evento e data iniziale
				calEvent = new Event();
				calEvent.Description = ev.RichiestaCAT__c;
				calEvent.Subject = cat.Name;
				calEvent.Z_EvtType__c = Cost.evtIndispCAT;
		    	calEvent.RecordTypeId = ut.RT_EvtIndispCAT__c;
		    	calEvent.Z_Stato__c = ev.RichiestaCAT__c;
		    	calEvent.whatId = cat.Id;
				system.debug('$$$ cat.Name '+cat.Name);
			} else {
				// Ottengo tutti i CAT
				//EScudo, 19/07/2018, changed Z_Region__c with Z_MacroArea__c
				cats = [SELECT Id, Name, Z_MacroArea__c 
                        FROM Account WHERE isPartner = true];
				
				mapRegionCAT = new Map<String,set<Id>>();
				
				for(Account acc: cats){
					if(!mapRegionCAT.containsKey(acc.Z_MacroArea__c))
						mapRegionCAT.put(acc.Z_MacroArea__c,new set<Id>{acc.Id});
					else
						mapRegionCAT.get(acc.Z_MacroArea__c).add(acc.Id);
				}
				system.debug('$$$ mapregionCat.isEmpty() '+mapregionCat.isEmpty()+' mapregionCat '+mapregionCat);
				//String tmpReg;
				//Recupero l'elenco delle region
				lstRegion = new List<SelectOption>();

				lstRegion.add(new selectOption('-1','Nessuna'));
				for(Territory2 t : [Select Name, DeveloperName From Territory2
											where DeveloperName like'M_']){							
					lstRegion.add(new SelectOption(t.DeveloperName,t.DeveloperName));						
				}/*Migrazione Territory CHECK*/
			} //else di if (isCAT) 
			
			regSelected = '-1';
			
			//googleEvents();
			CATEvents();
			
			currentDay = system.today();  // default to today
			RepeatCon();
		
		}catch(Exception e){
			SystemMessage.getWellFormedMessage(e);
		}
	}
	
	public void next() { 
   		 //currentDay = currentDay.addDays(7);
    	//fiveDayView();
    	addMonth(1);
  	}

  	public void prev() { 
   	 	//currentDay = currentDay.addDays(-7);
    	//fiveDayView();
   		 addMonth(-1); 
  	}
  
  	public Month getMonth() { return month; } 


  	private void setMonth(Date d) { 
   	 	month = new Month(d);  
    	//system.assert(month != null); 

		system.debug('$$$ setMonth '+d);
	    Date[] da = month.getValidDateRange();  // gather events that fall in this month
	    
	    
	    if(regSelected!='-1'){
	    	system.debug('$$$ regSelected <>-1');
	    	system.debug('$$$ regSelected '+regSelected+' - da '+da+' mapRegionCAT.get(regSelected) '+mapRegionCAT.get(regSelected));
		    events = [ select id,subject,activitydate,activitydatetime,DurationInMinutes,
		    				   WhatId,IsAllDayEvent, endDateTime,startdateTime   
		        from Event 
		        where ((activitydate >= :da[0] AND activityDate <= :da[1]) OR
		        		//20/06/2012:ABorsani: recupero eventi a cavallo del mese
		               (startdateTime<= :da[0] and enddateTime>=:da[0] and enddateTime <=:da[1] )) AND 
		        		recordTypeId=:ut.RT_EvtIndispCAT__c and Z_Stato__c= :ev.ConfermaCAT__c
		        		and whatid!=null and what.type='Account' and accountid!=null 
		        		and Accountid in :mapRegionCAT.get(regSelected)
		        order by activitydatetime];
	
	      // merge those events into the month class
	    }
	    else{
	    	events = new List<Event>();
	    	system.debug('$$$ regSelected ==-1');
	    }
	    	month.setEvents(events);
	 }
  
  	private void addMonth(Integer val) { 
    	Date d = month.getFirstDate();
    	d = d.addMonths(val);
    	currentDay = d;
    	setMonth(d);
  	}
  	
  	public List<Month.Week> getWeeks() { 
    	//system.assert(month!=null,'month is null');
    	return month.getWeeks();
  	}
	
	
	public void RepeatCon(){
		
		  
		  /*Integer mo = currentDay.month(); 
		   String m_param = System.currentPageReference().getParameters().get('mo');
		   String y_param = System.currentPageReference().getParameters().get('yr');
		   
		   // allow a month to be passed in on the url as mo=10
		   if (m_param != null) { 
		        Integer mi = Integer.valueOf(m_param); 
		        if (mi > 0 && mi <= 12) {
		          currentDay = Date.newInstance(currentDay.year(),mi,currentDay.day());
		        }
		   }
		   
		   // and year as yr=2008
		   if (y_param != null) { 
		        Integer yr = Integer.valueOf(y_param); 
		        currentDay = Date.newInstance(yr, currentDay.month(), currentDay.day());
		   }*/
		   
		//currentDay = Date.today();
		setMonth(currentDay);
		
	}
	
/*	
	// VADO ALLA PAGINA DI LOGIN GOOGLE
	public pagereference loginCal() {
		Pagereference loginPage = new Pagereference(tokenRequestUrl);
		return loginPage;
	}
	
	// MEMORIZZO IL TOKEN
    public Pagereference exchangeRequestToken() {
        if ( ApexPages.currentPage().getParameters().get('token') != null) { 
            string sessToken = AuthSubUtil.exchangeForSessionToken(ApexPages.currentPage().getParameters().get('token'));
            ut.GoogleToken__c = sessToken;
            update ut; 
        }
        Pagereference loginOK = new Pagereference('/apex/catCalendar?token=ok');
        loginOK.setRedirect(true);
        return loginOK;
    }
    
   	public boolean getRequestToken() {
        return (ApexPages.currentPage().getParameters().get('token') == null);
    }
  */  
    public void createEvent(){
    	
    	system.debug('$$$ calEvent '+calEvent);
    	calEvent = calEvent.clone(false);
    	system.debug('$$$ calEventEnd '+calEventEnd);
    	system.debug('dates '+calEvent.activitydate + 'end: '+calEventEnd.activitydate);
    	//20/06/2012:ABorsani:lista utilizzata per inserire 
    	//			eventi con un intervallo superiore ai 14 giorni
    	List<Event> listCalEvent 	= new List<Event>();
    	boolean 	isLongEvent 	= false;
    	
    	//Verifico la data di inizio
    	if(calEvent.ActivityDate == null){
    		calEvent.addError('Specificare un valore');
    		return;
    	}else if(calEventEnd.ActivityDate != null && calEvent.ActivityDate > calEventEnd.ActivityDate){
    			calEventEnd.addError('La data di fine non può precedere la data di inizio');
    			return;
    	}else if (calEventEnd.ActivityDate != null && calEvent.ActivityDate < calEventEnd.ActivityDate) {
    		
    		//Specifico evento su un intervallo di giorni
    		
    		Date dtStart 	= calEvent.ActivityDate;
	    	DateTime dt 	= Datetime.newInstance(dtStart.year(),dtStart.month(),dtStart.day(),9,0,0);
	    	Date dtEnd 		= calEventEnd.ActivityDate;
	    	
	    	calEvent.ActivityDateTime = dt;
	    	//calEvent.DurationInMinutes = totalMinutes(dtStart,dtEnd);
	    	
	    	calEvent.IsAllDayEvent = false;
	    	calEvent.Z_Duration__c = Cost.evtInsertManual;
	    	
	    	//Verifico se l'intervallo fra le date supera i 14 giorni
    		Integer dayDiff = dtStart.daysBetween(dtEnd);
    		if(dayDiff>13){
    		
    			calEvent.DurationInMinutes = 1440* 13 + 540;
    			isLongEvent = true;
    			listCalEvent.add(calEvent);
    			
    			//Creo gli eventi affinché non superino la durata di 14 giorni
    			do{
    				
    				calEvent = calEvent.clone(false);
    				dt = dt.addDays(14);
    				//calEvent.ActivityDate = dt.Date();
    				calEvent.ActivityDateTime = dt;
    				dayDiff = dt.Date().daysBetween(dtEnd);
    				system.debug('$$$ dayDiff '+dayDiff);
    				if(dayDiff>13)
    					calEvent.DurationInMinutes = 1440* 13;
    				else
    					calEvent.DurationInMinutes = 1440* dayDiff;
    				
    				system.debug('$$$ calEvent '+calEvent);
    				
    				listCalEvent.add(calEvent);
    				
    				dayDiff = dayDiff-13;
    			}while(dayDiff>0);
    			
    		}else{
    			
    			calEvent.DurationInMinutes= 1440*daydiff + 540;
	    		isLongEvent = false;
    		} //else di if(dayDiff>14)
	    	
    	} else {
    		
    		//Specifico evento sullo stesso giorno
	    	Date d = calEvent.ActivityDate;
	    	DateTime dt = Datetime.newInstance(d.year(),d.month(),d.day(),9,0,0);
	    	//calEvent.ActivityDateTime = dt;
	    	calEvent.ActivityDate = dt.Date();
	    	//calEvent.DurationInMinutes = 540;
	    	
	    	//26/01/2012:ABorsani: duration in minutes
	    	
	    	calEvent.IsAllDayEvent = true;
	    	calEvent.Z_Duration__c = Cost.evtAllDay;
	    	
	    	isLongEvent = false;
    	}

		if(!isLongEvent){
			system.debug('$$$ calEvent '+calEvent);
    		insert calEvent;
		}else
			insert listCalEvent;
    	
    	CATEvents();
    }
   /* 
   	// CREO EVENTO SU CALENDARIO
    public void createNewGoogleEvent() {
    	// Collegamento a Google Calendar
		CalendarService service = new CalendarService(); 
		service.setAuthSubToken(ut.GoogleToken__c);
    	GoogleData.Calendar cal = service.getCalendarByTitle(cat.Name);
    	
    	if (calEventEnd.ActivityDate != null && calEvent.ActivityDate < calEventEnd.ActivityDate) {
    		Date i = calEvent.ActivityDate;
	    	DateTime dt = Datetime.newInstance(i.year(),i.month(),i.day(),9,0,0);
	    	Date f = calEventEnd.ActivityDate;
	    	calEvent.ActivityDateTime = dt;
	    	calEvent.DurationInMinutes = totalMinutes(i,f);
    	} else {
	    	Date d = calEvent.ActivityDate;
	    	DateTime dt = Datetime.newInstance(d.year(),d.month(),d.day(),9,0,0);
	    	calEvent.ActivityDateTime = dt;
	    	calEvent.DurationInMinutes = 540;
    	}
		
		//event newEvent = new Event(subject = 'Test FROM SF',description = 'SALESFORCE.COM',ActivityDateTime = system.now(),DurationInMinutes = 60);
		xmldom.element entry = service.insertEvent( cal, calEvent );  
		entry.dumpAll(); 
		googleEvents();
    }
   */ 
    // OTTENGO LE RICHIESTE DEI CAT
    public void CATEvents()
    {
    	feeds = new List<CustomEvent>();
    	
    	List<Event> listEvt;
    	
    	String dateFilter = '';
    	String stato = ev.RichiestaCAT__c;
    	String recordTypeId = ut.RT_EvtIndispCAT__c;
    	String catId;
    	//String dataDa;
    	//String dataA;// =  evtCATA.ActivityDate.format();
    	
    	Date dataDa, dataA;
    	
    	if(evtCATDa.ActivityDate!=null)
    		dataDa = evtCATDa.ActivityDate;
	    	//dataDa = evtCATDa.ActivityDate.year()+'-'+(evtCATDa.ActivityDate.month()<10? ('0'+evtCATDa.ActivityDate.month()):(''+evtCATDa.ActivityDate.month()))+'-'+
	    	//		 (evtCATDa.ActivityDate.day()<10? ('0'+evtCATDa.ActivityDate.day()):(''+evtCATDa.ActivityDate.day()))+'T00:00:00.000Z';
    	
    	
    	if(evtCATA.ActivityDate!=null)
    		dataA = evtCATA.ActivityDate;
    		//dataA =  evtCATA.ActivityDate.year()+'-'+(evtCATA.ActivityDate.month()<10? ('0'+evtCATA.ActivityDate.month()):(''+evtCATA.ActivityDate.month()))+'-'+
	    	//		 (evtCATA.ActivityDate.day()<10? ('0'+evtCATA.ActivityDate.day()):(''+evtCATA.ActivityDate.day()))+'T00:00:00.000Z';

    	
    	if(isCAT){
    		//Solo per i CAT: recupera l'elenco degli eventi di indisponibilità

    		//Determino i filtri sui criteri
	    	if(evtCATDa.ActivityDate!=null && evtCATA.ActivityDate!=null)
	    		dateFilter += ' and ((startdateTime>= :dataDa and startDateTime<= :dataA) or '+
	    					  '      (enddateTime>= :dataDA and enddateTime<= :dataA) or '+
	    					  '		 (startdateTime<= :dataDa and endDateTime>=:dataA ) or '+
	    					  '		 (startdateTime>= :dataDa and enddateTime<=: dataA))';
	    	else
	    		if(evtCATDa.ActivityDate!=null && evtCATA.ActivityDate==null)
	    			dateFilter += ' and ( (startDateTime>=: dataDa) or '+
	    								' (startDateTime<=: dataDa and endDateTime>= :dataDa) )';
	    	else
	    		if(evtCATDa.ActivityDate==null && evtCATA.ActivityDate!=null)
	    			dateFilter += ' and ( (endDateTime<=: dataA) or '+
	    								' (endDateTime>=: dataA and startDateTime<= :dataA) )';
    		
    		system.debug('$$$ dateFilter '+dateFilter);
    		//listEvt = new List<Event>();
    		catId = cat.Id;
    		
    		listEvt = Database.query('select id,Subject,Description,activityDateTime,DurationInMinutes,activityDate '+
    	                             'from Event '+
    	                        	 'where whatId= :catId and recordTypeId=:recordTypeId '+
    	                        	 dateFilter
    	                        	 +' order by activityDate desc');
    	    
    	    
    	    
    	    
    		/*
    		system.debug('$$$ query CAT '+firstDayYear+' - lastDayYear '+lastDayYear);
    		listEvt = [select id,Subject,Description,activityDateTime,DurationInMinutes,activityDate
    	                        from Event
    	                        where //OwnerId=:UserInfo.getUserId()
    	                        	whatId= :cat.Id //20/06/2012:ABorsani: filtro in base all'account CAT 
    	                        	and recordTypeId=:ut.RT_EvtIndispCAT__c and
    	                        	//activityDate>= :firstDayYear and activityDate<= :lastDayYear
    	                        order by activityDate desc ];
    	     */                   
    	                        
    	}
    	else //Solo per amministratori: recupera l'elenco degli eventi in attesa di approvazione
    		/*listEvt = [select id,Subject,Description,activityDateTime,DurationInMinutes,activityDate
    	                        from Event
    	                        where Z_Stato__c=:ev.RichiestaCAT__c and recordTypeId=:ut.RT_EvtIndispCAT__c //and
    	                        	//activityDate>= :firstDayYear and activityDate<= :lastDayYear
    	                        order by activityDate];*/
    		listEvt = Database.query('select id,Subject,Description,activityDateTime,DurationInMinutes,activityDate '+
    	                             'from Event '+
    	                        	 'where Z_Stato__c=:stato and recordTypeId=:recordTypeId '
    	                        	 //+ dateFilter
    	                        	 +' order by activityDate desc');
    	                        	 
    	for(Event evt: listEvt){
    		
	        CustomEvent temp = new CustomEvent();
			temp.gcal = evt;
			temp.inizio = evt.ActivityDate.format();//Datetime.valueOf(evt.ActivityDate).format('dd/MM/yyyy');
			temp.fine = endDate(evt.ActivityDate, evt.DurationInMinutes);
			
			if (evt.Description == ev.RichiestaCAT__c) temp.pending = true;
			else if (evt.Description == ev.ConfermaCAT__c) temp.approved = true;
			else temp.rejected = true;
			
			feeds.add(temp);    
    	}                   
    	                        
    }
   /* 
    // OTTENGO LE RICHIESTE DEI CAT
    private void googleEvents()
    {    
    	// Collegamento a Google Calendar
		CalendarService service = new CalendarService(); 
		service.setAuthSubToken(ut.GoogleToken__c);
		feeds = new List<CustomEvent>();
		//List<Event> evs = new List<Event>();
		List<xmldom.element> xml = new List<xmldom.element>();
		// Se sono CAT scarico solo i miei eventi
		if (isCAT) {
				
			system.debug('$$$ cat '+cat.Name);
			GoogleData.Calendar cal = service.getCalendarByTitle(cat.Name);
			system.debug('$$$ cal '+cal);
			
			//23/08/2011:ABorsani:aggiunto controllo
			if(cal!=null)
			{
				String color = cal.entry.getElementByTagName('gCal:color').getAttribute('value');
				system.debug('$$$ color '+color);
				GoogleData evs_range = service.getEventsRange(cal,system.now().addDays(-30),system.now().addDays(+30));
				xml = evs_range.getEntries();
				for (xmldom.element curr:xml) {
					CustomEvent temp = new CustomEvent();
					temp.xe = curr;
					temp.colorCal = color;
					temp.gcal = cal.singleEventFactory(curr);
					temp.inizio = temp.gcal.ActivityDateTime.format('dd/MM/yyyy');
					temp.fine = endDate(temp.gcal.ActivityDateTime, temp.gcal.DurationInMinutes);
					if (temp.gcal.Description == ev.RichiestaCAT__c) temp.pending = true;
					else if (temp.gcal.Description == ev.ConfermaCAT__c) temp.approved = true;
					else temp.rejected = true;
					feeds.add(temp);
				}
				//evs = cal.eventFactory(xml);
				
			} //if(cal!=null)
			
		// Altrimenti ottengo tutti gli eventi pending dai calendari di tutti i CAT a sistema	
		} else {
			System.debug('$$$ ACCOUNT: ' + cats);
			for (Account acc :cats) {
				GoogleData.Calendar cal = service.getCalendarByTitle(acc.Name);
				GoogleData evs_range = service.getEventsRange(cal,system.now().addDays(-30),system.now().addDays(+30));
				String color = cal.entry.getElementByTagName('gCal:color').getAttribute('value');
				xml = evs_range.getEntries();
				for (xmldom.element curr:xml) {
					if (curr.getValue('content') == ev.RichiestaCAT__c) {
						CustomEvent temp = new CustomEvent();
						temp.xe = curr;
						temp.colorCal = color;
						temp.gcal = cal.singleEventFactory(curr);
						temp.inizio = temp.gcal.ActivityDateTime.format('dd/MM/yyyy');
						temp.fine = endDate(temp.gcal.ActivityDateTime, temp.gcal.DurationInMinutes);
						if (temp.gcal.Description == ev.RichiestaCAT__c) temp.pending = true;
						else if (temp.gcal.Description == ev.ConfermaCAT__c) temp.approved = true;
						else temp.rejected = true;
						feeds.add(temp);
					}
				}
				//evs.addAll(cal.eventFactory(xml));
			}
		}
    }
    */
    
    //	20/06/2012:ABorsani: commentato per consentire
    // 			in modo trasparente la creazione di eventi
    //			su più di 14 giorni
    //
    //// CALCOLA TOTALE MINUTI TRA GIORNO INIZIO E FINE
    //private Integer totalMinutes(Date inizio, Date fine)
    //{
    //	Integer minutes = 0;
    //	Integer daydiff = inizio.daysBetween(fine);
    //	
    //	//minutes = 1440*daydiff + 540;
    //	minutes = 1440*daydiff + 540;
    //	
    //	system.debug('$$$ daydiff '+daydiff+' - minutes '+minutes);
    //	
    //	return minutes;
    //}
    
    // CALCOLA LA DATA DI FINE DA INIZIO E MINUTI
    private String endDate(DateTime inizio, Integer minutes)
    {
    	//Integer day = inizio.day() + 1 + ((minutes - 540)/60)/24; 
    	Integer day = inizio.day()+ ((minutes - 540)/60)/24;
    	String fine = DateTime.newInstance(inizio.year(), inizio.month(), day).format('dd/MM/yyyy');
    	return fine;
    }
    
    // AGGIORNA EVENTI CONFERMANDOLI
    public void approveEvents()
    {
    	try{
	    	List<Event> lisEvtToUpd = new List<Event>();
	    	
	    	for (CustomEvent curr :feeds)
				if (curr.selected)
					lisEvtToUpd.add(new Event(Id= curr.gcal.Id,Description = ev.ConfermaCAT__c, Z_stato__c = ev.ConfermaCAT__c));
		    
		    update lisEvtToUpd;
    	}catch(Exception e){
			SystemMessage.getWellFormedMessage(e);
		}
		
	    CATEvents();
	    setMonth(currentDay);
    	
    	/*// Collegamento a Google Calendar
		CalendarService service = new CalendarService(); 
		service.setAuthSubToken(ut.GoogleToken__c);
		
		for (CustomEvent curr :feeds) {
			if (curr.selected) {
			  	curr.xe.getElementByTagName('title').nodeValue = ev.ConfermaCAT__c;
			  	service.updateEvent(curr.xe);
			}
	    }
	    googleEvents();*/
    }
    
    // AGGIORNA EVENTI ANNULLANDOLI
    public void rejectEvents()
    {
    	try{
	    	List<Event> lisEvtToUpd = new List<Event>();
	    	
	    	for (CustomEvent curr :feeds)
				if (curr.selected)
					lisEvtToUpd.add(new Event(Id= curr.gcal.Id,Description = ev.AnnullaCAT__c ,Z_stato__c = ev.AnnullaCAT__c));
		    
		    update lisEvtToUpd;
		    
	    }catch(Exception e){
			SystemMessage.getWellFormedMessage(e);
		}
		
	    CATEvents();
	    setMonth(currentDay);
	    
    	/*// Collegamento a Google Calendar
		CalendarService service = new CalendarService(); 
		service.setAuthSubToken(ut.GoogleToken__c);
		
		for (CustomEvent curr :feeds) {
			if (curr.selected) {
			  	curr.xe.getElementByTagName('title').nodeValue = ev.AnnullaCAT__c;
			  	service.updateEvent(curr.xe);
			}
	    }
	    googleEvents();*/
    }
    
    public class CustomEvent
    {   
    	public Boolean  selected	{get; set;} 	
    	public Boolean 	approved	{get; set;}
    	public Boolean	pending		{get; set;}
    	public Boolean	rejected	{get; set;}
    	
    	public String	colorCal	{get; set;}
    	public Event	gcal		{get; set;}
    	public String	inizio		{get; set;}
    	public String	fine		{get; set;}
    	
    	//Commentato in quanto non si utilizza più il calendario di google
    	//public Xmldom.Element	xe	{get; set;}
    	
    	public CustomEvent()
    	{
    		this.approved 	= false;
    		this.pending 	= false;
    		this.rejected	= false;
    	}
    }
}