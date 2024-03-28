public class EventItem {
	public Event ev;
	public String formatedDate; 
	public EventItem(Event e) { 
		ev= e;
		// build formated date
		//9:00 AM - 1:00 PM
	//	system.debug(e.activitydatetime.format('MMM a'));
	//	system.debug(e.DurationInMinutes);
	/*	Datetime endd = e.activitydatetime.addMinutes(e.DurationInMinutes);
		//system.debug(e.activitydatetime.format('h:mm a '));
		formatedDate = e.activitydatetime.format('h:mm a') + 
		' - ' + endd.format('h:mm a');*/
		
		//Datetime endd = e.activitydate.addDays(e.DurationInMinutes/1440);
		Datetime endd = e.activitydate;//.addDays(e.DurationInMinutes/1440);
		//system.debug(e.activitydatetime.format('h:mm a '));
		//formatedDate = e.activitydate.format() + 
		//' - ' + endd.format('h:mm a');
		formatedDate = (!e.IsAllDayEvent?e.StartDateTime.format()+' - '+e.EndDateTime.format():e.ActivityDate.format()); 
		//' - ' + endd.format('h:mm a');
		
		
		system.debug('$$$ '+formateddate +' - e '+ e);
	}
	public Event getEv() { return ev; }
	public String getFormatedDate() { return formatedDate; }
}