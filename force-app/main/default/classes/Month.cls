public class Month {
	private List<Week> weeks; 
	public Date firstDate; // always the first of the month
	private Date upperLeft; 
	public Boolean fiveDayView = false;
	
	public List<Date> getValidDateRange() { 
		// return one date from the upper left, and one from the lower right
		List<Date> ret = new List<Date>();
		ret.add(upperLeft);
		ret.add(upperLeft.addDays(5*7) );
		return ret;
	}
	
	public String getMonthName() { 
		//return Utils.getMonthName(firstdate.month());
		//return DateTime.newInstance(firstDate.year(),firstdate.month(),firstdate.day()).format('MMMM');
		return getMonthName(firstdate.month());
	} 
	
	//27/10/2011:Aborsani: creato metodo per conversione nome mese
	public String getMonthName(integer monthNum){
		
		if(monthNum==1)
			return 'Gennaio';
		else if(monthNum==2)
			return 'Febbraio';
		else if(monthNum==3)
			return 'Marzo';
		else if(monthNum==4)
			return 'Aprile';
		else if(monthNum==5)
			return 'Maggio';
		else if(monthNum==6)
			return 'Giugno';
		else if(monthNum==7)
			return 'Luglio';
		else if(monthNum==8)
			return 'Agosto';
		else if(monthNum==9)
			return 'Settembre';
		else if(monthNum==10)
			return 'Ottobre';
		else if(monthNum==11)
			return 'Novembre';
		else if(monthNum==12)
			return 'Dicembre';
		else
			return null;	
	}
	
	public String getYearName() { 
		return DateTime.newInstance(
		firstDate.year(),firstdate.month(),firstdate.day()).format('yyyy');
	} 
	
	public String[] getWeekdayNames() { 
		Date today = system.today().toStartOfWeek();
		DateTime dt = DateTime.newInstanceGmt(today.year(),today.month(),today.day());		
		list<String> ret = new list<String>();
		for(Integer i = 0; i < 7;i++) { 
			ret.add( dt.formatgmt('EEEE') );
			dt= dt.addDays(1);
		} 
		return ret;
	}
	
	public Date getfirstDate() { return firstDate; } 

	public Month( Date value ) {
		weeks = new List<Week>();
		firstDate = value.toStartOfMonth();
		upperLeft = firstDate.toStartOfWeek();
		Date tmp = upperLeft;
		for (Integer i = 0; i < 5; i++) {
			Week w = new Week(i+1,tmp,value.month());	
			system.assert(w!=null); 
			this.weeks.add( w );
			tmp = tmp.addDays(7);
		}

	}
 
	public void setEvents(List<Event> ev) { 
		// merge these events into the proper day
		
		//Map<Date,Map<Id,Event>> mapEventMultiDay = new Map<Date,Map<Id,Event>>();
		Map<Date,List<Event>> mapEventMultiDay = new Map<Date,List<Event>>();
		
		for(Event e:ev) { 
			
			Date dtTemp;
			if(!e.IsAllDayEvent){ //Gestione eventi multi giornata
				integer diff = e.ActivityDateTime.date().daysBetween(e.EndDateTime.date());
				
				system.debug('$$$ diff '+diff);
				for(integer i=0;i<=diff;i++){
					dtTemp = e.ActivityDateTime.addDays(i).Date();
					if(!mapEventMultiDay.containsKey(dtTemp))
						//mapEventMultiDay.put(dtTemp,new Map<Id,Event>{e.Id => e.clone(true)});
						mapEventMultiDay.put(dtTemp,new List<Event>{e});
					else
						//mapEventMultiDay.get(dtTemp).put(e.Id,e.clone(true));
						mapEventMultiDay.get(dtTemp).add(e.clone(true));
				}
				system.debug('$$$ mapEventMultiDay '+mapEventMultiDay);
			}
			else{
				dtTemp = e.ActivityDate;
				if(!mapEventMultiDay.containsKey(dtTemp))
						mapEventMultiDay.put(dtTemp,new List<Event>{e});
					else
						mapEventMultiDay.get(dtTemp).add(e);
			}
		}
		
		ev.clear();
		Map<Id,Event> tmpMapEv;

		for(Week w:weeks)  
			for(Day c: w.getDays() ) 
				if(mapEventMultiDay.containsKey(c.theDate)){
						for(Event evt: mapEventMultiDay.get(c.theDate))
							c.eventsToday.add(new EventItem(evt));
							
						//system.debug('$$$ mapEventMultiDay.get(c.theDate) '+mapEventMultiDay.get(c.theDate)+
						//		' - c.theDate '+c.theDate);
				}
			
		 
		
	}
	
	public List<Week> getWeeks() { 
		system.assert(weeks!=null,'could not create weeks list');
		return this.weeks; 
	}
	
	public List<Week> getCurrentWeek(Date d)
    {
        List<Week> returnWeek = new List<Week>();
        for(Week w:weeks)
        {
            for(Day c: w.getDays())
            {
                if( d.isSameDay(c.theDate))
                {
                    returnWeek.add(w);
                    break;
                }
            }
        }
        weeks = returnWeek;
        return returnWeek;
    }
		

	/* 
	 * helper classes to define a month in terms of week and day
	 */
	public class Week {
	 public List<Day> days;
	 public Integer weekNumber; 
	 public Date startingDate; // the date that the first of this week is on
	 // so sunday of this week
	 
	 public List<Day> getDays() { return this.days; }
	 
	 public Week () { 
	 	days = new List<Day>(); 	
	 }
	 public Week(Integer value,Date sunday,Integer month) { 
	 	this();
	 	weekNumber = value;
	 	startingDate = sunday;
	 	Date tmp = startingDate;
	 	for (Integer i = 0; i < 7; i++) {
	 		Day d = new Day( tmp,month ); 
	 		tmp = tmp.addDays(1);
	 		d.dayOfWeek = i+1;  		
	 	//	system.debug(d);
	 		days.add(d);
	 	} 
	 	
	 }
	 public Integer getWeekNumber() { return this.weekNumber;}
	 public Date getStartingDate() { return this.startingDate;}
	 
	}
	
	public class Day {
		 
		public Date 		theDate;
		public List<EventItem> 	eventsToday; // list of events for this date
		public Integer 		month, dayOfWeek;
		public String 		formatedDate; // for the formated time 	
		private String 		cssclass = 'calActive';
		 
		public Date 		getDate() { return theDate; }
		public Integer 		getDayOfMonth() { return theDate.day(); }
		public String 		getDayOfMonth2() { 
			if ( theDate.day() <= 9 ) 
				return '0'+theDate.day(); 
			return String.valueof( theDate.day()); 
		}
		public Integer getDayOfYear() { return theDate.dayOfYear(); }
		public List<EventItem> 	getDayAgenda() { return eventsToday; }
		public String 		getFormatedDate() { return formatedDate; }
		public Integer 		getDayNumber() { return dayOfWeek; }
		public List<EventItem> 	getEventsToday() { return eventsToday; }
		public String 		getCSSName() { 	return cssclass; }
		
		public Day(Date value,Integer vmonth) { 
			theDate=value; month=vmonth; 		
			formatedDate = '12 21 08';// time range..
			//9:00 AM - 1:00 PM
			eventsToday = new List<EventItem>();  
			// three possible Inactive,Today,Active	 
			if ( theDate.daysBetween(System.today()) == 0 ) cssclass ='calToday';
			// define inactive, is the date in the month?
			if ( theDate.month() != month) cssclass = 'calInactive';
		}
			
	}
}