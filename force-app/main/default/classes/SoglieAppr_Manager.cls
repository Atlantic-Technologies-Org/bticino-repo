/**
*	Autore:			Emanuele Martini
*	Data creazione:	3 Aprile 2009
*	Descrizione:	Inserisce o modifica una soglia di approvazione
*
*	Modifica: 03/08/2018:ABorsani: previsto utente richiedente	per
*									CRM-1077:Modifica della configurazione delle soglie di approvazione trattative
*
*	Classe di test: Test_SoglieApprovazione
*
**/
public class SoglieAppr_Manager{
	
    public Z_Soglia_Approvazione__c newSoglia {get; set;}
	ApexPages.StandardController stdCtrl;
    
    //ABorsani:08/10/2010:modificata visibilità e rinominate variabili 
    public String selectedIdRoleAppr {get;set;}
    public String selectedIdRoleRich {get;set;}
    
    public List<SelectOption> listSORich {get; set;}
    public List<SelectOption> listSOAppr {get; set;}
   
   	@testVisible
   	static String noSel = ''; 
    
    @testVisible
    static String missingRole 	= 'Ruolo: È necessario immettere un valore';
    
    @testVisible
    static String invalidRich 	= 'L\'utente richiedente';
    
    @testVisible
    static String invalidApprov = 'L\'utente approvatore';
    
    static String invalidRoleSuffix = ' non è associato al ruolo indicato.';
    
    @testVisible
    static String newRetPageUrl = '/apex/ruoloApprovatore';
    
    public SoglieAppr_Manager(ApexPages.StandardController stdCtrl){
    	
    	listSORich = new List<SelectOption>();
    	listSOAppr = new List<SelectOption>();
    	
        this.stdCtrl 	= stdCtrl;
        newSoglia 		= (Z_Soglia_Approvazione__c)stdCtrl.getRecord();

        if(stdCtrl.getId()!=null){
        	
        	//03/08/2018:ABorsani:aggiunto campo Z_UtenteRich__c CRM-1077:Modifica della configurazione delle soglie di approvazione trattative
            newSoglia = [Select Id, Z_MDN__c, Z_Valore_dal__c, Z_Valore_al__c, Z_Utente_MKO__c, Z_Id_Ruolo__c, 
            					Z_Nome_Ruolo__c, Z_Solo_Responsabili__c, Z_Id_Ruolo_Rich__c, Z_UtenteRich__c
                            From Z_Soglia_Approvazione__c
                            Where Id=:stdCtrl.getId()];
            
            selectedIdRoleAppr = newSoglia.Z_Id_Ruolo__c;
            selectedIdRoleRich = newSoglia.Z_Id_Ruolo_Rich__c;  
        }
        
        listSORich.addAll(getRoleSO());
        listSORich.add(0, new SelectOption(noSel,'-- Nessuno-- '));
        
        listSOAppr.addAll(getRoleSO());
    }
    
    static List<SelectOption> getRoleSO(){
    	
    	List<SelectOption> lisSO = new List<SelectOption>();
    	
    	for(UserRole ruolo: getMapRuoli().values())
			lisSO.add(new SelectOption(ruolo.Id,ruolo.Name));
    	
    	return lisSO;
    }
    
    static Map<Id, UserRole> getMapRuoli(){
    	
    	return new Map<Id, UserRole>([Select Id, Name
				        			From UserRole
				        			where PortalRole=null
				        			order by Name]);
    }
    
    public PageReference save(){
    	
    	PageReference retPage;
    	
    	try{
    	
	    	Map<Id, UserRole> ruoliMap = new Map<Id, UserRole>(getMapRuoli());
	    	
	        if(String.isNotBlank(selectedIdRoleAppr)){
	        	
	            newSoglia.Z_Id_Ruolo__c 	= selectedIdRoleAppr;
	            newSoglia.Z_Nome_Ruolo__c 	= ruoliMap.get(selectedIdRoleAppr).Name;
	        }        	
	
	        //08/10/2010:ABorsani:aggiunto blocco IF
	        if(String.isNotBlank(selectedIdRoleRich)){
	        	
	            newSoglia.Z_Id_Ruolo_Rich__c 	= selectedIdRoleRich;
	            newSoglia.Z_Nome_Ruolo_Rich__c 	= ruoliMap.get(selectedIdRoleRich).Name;
	        }else{
	        	
	        	newSoglia.Z_Id_Ruolo_Rich__c 	= null;
	        	newSoglia.Z_Nome_Ruolo_Rich__c 	= null;
	        	//newSoglia.Z_UtenteRich__c		= null;
	        }
	        
	        //03/08/2018:ABorsani:aggiunto campo Z_UtenteRich__c CRM-1077:Modifica della configurazione delle soglie di approvazione trattative
	        if(newSoglia.Z_UtenteRich__c!=null){
	        
	        	List<User> listUs  = [Select Id, UserRoleId, UserRole.name
	            						From User
	            						Where Id=:newSoglia.Z_UtenteRich__c];
	            								
	            if(listUs[0].UserRoleId!=newSoglia.Z_Id_Ruolo_Rich__c){
	                SystemMessage.messageError(invalidRich+getUserRoleName(listUs[0])+invalidRoleSuffix);
	                return retPage;
	            }
	        		
	        }
	        //
	        
	        if(newSoglia.Z_Id_Ruolo__c!=null){
	        	
	            if(newSoglia.Z_Utente_MKO__c!=null){
	            	
	                List<User> listUs  = [Select Id, UserRoleId, UserRole.name
	                						From User
	                						Where Id=:newSoglia.Z_Utente_MKO__c];
	                						
	                if(listUs[0].UserRoleId!=newSoglia.Z_Id_Ruolo__c){
	                
	                	SystemMessage.messageError(invalidApprov+getUserRoleName(listUs[0])+invalidRoleSuffix);
	                    return retPage;
	                }
	            }
	                        
	            upsert newSoglia;
	              
	            retPage = new PageReference('/'+newSoglia.Id);
	            retPage.setRedirect(true);
	        }else
	            SystemMessage.messageError(missingRole);
         
    	}catch(Exception e){
    		
    		systemMessage.messageError(e);
    	}
    	
    	return retPage; 
    }
    
    static string getUserRoleName(User us){
    	
    	return ', avente ruolo ['+us.UserRole.Name+'], ';
    }
    
    public PageReference saveAndNew(){
    	
        PageReference page = save();
        if(page!=null){
        	
            page = new PageReference(newRetPageUrl);
            page.setRedirect(true);
        }
        
        return page;
    }
    
    public PageReference cancel(){
    	
        PageReference page = stdCtrl.cancel();
        page.setRedirect(true);
        return page;
    }
    
    public List<Z_MDN__c> getMDN(){
    	
        return Cost.get().MDN;
    }
}