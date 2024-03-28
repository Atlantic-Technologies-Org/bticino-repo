/*
*	Autore: Roberto
*	Data: 22/03/2016
*	La classe controlla la modifica dei parametri della sezione competenze del progetto.
*	La pagina visualforce associata è ProgettoModCompetenze
*	Classe di Test: Test_Progetto_ModCompetenze
*/

public class ProgettoModCompetenze {
	String idPrg;

	public Z_progetto__c prg {get;set;}
	public Boolean isprg {get;set;}

    public ProgettoModCompetenze(ApexPages.StandardController stdCtrl){
    	
    	idPrg = stdCtrl.getId();
    	    	
    	List<Z_progetto__c> listPrg = [Select id,Name,Z_Anno_di_competenza__c, Z_ACD_KAP__c 
    	                                 from Z_progetto__c 
    	                                where id = :idPrg];
    	
    	if (!listPrg.isEmpty() ) {
    		
    		// Verifico Se l'utente é presente nel TeamAzione del progetto
    		if ( isTeamAzione( ) ) {
    			 isprg = true;
    			 prg = listPrg[0];
    		} else {
    			systemmessage.messagewarning('Non Appartieni al Team Azione del Progetto, modifica bloccata');
    		}
    	} else {
    		isprg=false;
    		systemmessage.messagewarning('Progetto non esiste');
    	}
    	
    }
    
    /*
    	Metodo che salva la modifica.
    */
    public pagereference Save()  {
    	
   		Pagereference pg;
   		
    	try {
    		
    		if ( isTeamAzione( ) ) {
    			update prg;
    			pg = new PageReference('/'+ prg.id);
    		} else
    			systemmessage.messagewarning('Non Appartieni al Team Azione del Progetto, modifica bloccata');
    			
    	} catch (Exception  ex) {
    		systemMessage.messageError(ex);
   		}
   		
    	return pg;
	}
	
	/*
	  Metodo che verifica se l'utente appartiene al 
	  Team Azione Del Progetto
	*/
	public Boolean isTeamAzione( ) {
		
		Boolean isTeamAzione = true;
		
		if(UserInfo.GetProfileId() != [Select Id from Profile where Id = :Cost.PROFILE_ADMIN].Id) {
			Id currUserId = UserInfo.getUserId();
		
			List<Z_Team_Azione__c> listTa = [Select id
											   from Z_Team_Azione__c 
											  where Z_Utente__c = :currUserId
											    and Z_Progetto__c = :idPrg ];
										  
			if (listTa.IsEmpty() )
				isTeamAzione = false;										  
		}
		return isTeamAzione ;
	}
}