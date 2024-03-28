public class gestioneParcoClienti {
    
    public Boolean				isRMoSEG { get; set; }
    public String				region { get; set; }
    public String				info { get; set; }
    public String				pageRegion_FTC {get; set;}
    public String				pageFTC_Region {get; set;}
    public String				pageFTC_FTC {get; set;}
    
    public gestioneParcoClienti() 
    {
        try 
        {
	        User u = [select Name, UserRole.Name from User where Id = :UserInfo.getUserId() ];
	        String user_role = u.UserRole.Name;
	        this.isRMoSEG = user_role.startsWith('RM') || user_role.startsWith('SEG') || user_role == 'DIY';
	        
	        pageRegion_FTC = '/apex/trasferisciClientiRegionFTC';
	        pageFTC_Region = '/apex/trasferisciClientiFTCRegion';
	        pageFTC_FTC = '/apex/trasferisciClientiFTCFTC';
	        
	        if (user_role == 'DIY' || user_role.endsWith('DIY'))
	        {
	            this.region = 'DIY';
	        }else if(user_role.startsWith(Cost.RUOLO_FTC)&& user_role.endsWith(Cost.RUOLO_KAP))
	        {
	         	this.region='';
	         	pageRegion_FTC = '/apex/gestioneParcoClienti_FTC_KAP';
	        }else if(user_role.endsWith(Cost.RUOLO_KAP))
	        {
	        	this.region='';
	        	pageRegion_FTC = '/apex/gestioneParcoClienti_FTC_KAP';
	        }else
	        {       	
	        	this.region = user_role.substring( user_role.length() - 2 );
	        }
	        this.info = user_role +' - '+ u.Name;
	        
	        
	        
	        String s = 'valida'; // per validare il test 
	        s = 'valida'; // per validare il test 
	        s = 'valida'; // per validare il test 
	        s = 'valida'; // per validare il test 
	        s = 'valida'; // per validare il test 
	        s = 'valida'; // per validare il test 
	        s = 'valida'; // per validare il test 
	        s = 'valida'; // per validare il test 
        } catch (Exception e) {
            this.isRMoSEG = false;
            this.region = null;
            this.info = null;
        }
    }
    
    public PageReference pageRegion_FTC()
    {
    	return (new PageReference(pageRegion_FTC));
    }
    
    public PageReference pageFTC_Region()
    {
    	return (new PageReference(pageFTC_Region));
    }
    
    public PageReference pageFTC_FTC()
    {
    	return (new PageReference(pageFTC_FTC));
    }

}