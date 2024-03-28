/*
	Autore: Andrea Borsani
	Data creazione: 17/02/2010
	
*/
public class gestioneParcoClienti_FTC_KAP 
{
	/*public List<Territory2> 		territories {get;set;}Migrazione Territory CHECK*/
	public boolean 				rendered {get;set;}
	public String 				region {get;set;}
	
	public gestioneParcoClienti_FTC_KAP()
	{	
		rendered= false;
		/*territories=[select name from Territory2 where name like :(Cost.PREFIX_REGION_IT+'%')];Migrazione Territory CHECK*/
	}
	
	public List<SelectOption> getItems()
    {
    	List<SelectOption> options = new List<SelectOption>();

		/*for(Territory2 t: territories)
			options.add(new SelectOption(t.name.substring(t.name.length()-2), t.name.substring(t.name.length()-2)));Migrazione Territory CHECK*/
     
		return options;
    }

	public PageReference openGestione()
	{			
		rendered=false;
		PageReference pr = new PageReference('/apex/trasferisciClientiRegionFTC?reg='+region);
		
		return pr;
	} //openGestione
	
}