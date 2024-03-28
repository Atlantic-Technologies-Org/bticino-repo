/**
*	Autore:			Roberto DellAcqua
*	Data creazione: 25/11/2014
*	Descrizione:	Contiene i metodi richiamati dal trigger che gestisce tutti gli eventi
*					per l'oggetto "Accordo Studio".
					17/03/2015 aggiunto metodo per gestione pulsante di revoca.
*
**/

public class AccordoStudio {
	
	public Boolean showButton {get;set;} 
	String  AccId;
	
	// Invia una email partendo dal contenuto del Team Azione ai Responsabili degli FTC coinvolti 
	public static void SendEmail(List<Z_Accordo_Studio__c> AccStd,
		  						 Map<Id,Z_Accordo_Studio__c> mapOldAs )
	{
											        
	    if (!AccStd.IsEmpty()) {
	    	for ( Z_Accordo_Studio__c accStudio : AccStd) {
	    		
	    		if(accStudio.Z_Stato__C == 'In Approvazione' ) {
	    			String idLav = accStudio.Z_Progetto__c;
	    			
	    			// Leggo i dati del team azione del progetto
	    			//Identifico gli utenti a cui inviare la mail
					List<Z_Team_Azione__c> listTA = [select Z_Utente__c,
															Z_Utente__r.Z_Coordinatore__c	
												 	   from Z_Team_Azione__c
												      where Z_Progetto__c = :idLav
												        and Z_utente__r.IsActive = true];
	    			
	    			if (!listTA.IsEmpty()) {
	    				set<id> setCoord = new set<id>();
	    				
	    				Email__c csEmail = Email__c.getInstance();
				
						//Recupero l'id dei template
						List<EmailTemplate> listET = [select id, DeveloperName 
														from EmailTemplate
											  		   where DeveloperName = :csEmail.AS_EmailCoordinatori__c];
	    				
	    				if (!listET.isEmpty()) {
	    				
	        				for (Z_Team_Azione__c ta :listTA) {
	        					if (ta.Z_Utente__r.Z_Coordinatore__c != null )
	        						setCoord.Add(ta.Z_Utente__r.Z_Coordinatore__c);	
	        				}
	        				
	        				system.debug ('BOBH2O setCoord: ' + setCoord);
	        				
	        				if (!setCoord.isEmpty()) {
		        				List<Messaging.Singleemailmessage> listEmail = new List<Messaging.Singleemailmessage>();
		        				Messaging.Singleemailmessage email; 
		        			
			        			for (id cooId :setCoord) {
			        			
			        				email = new Messaging.Singleemailmessage();						
									system.debug ('BOBH2O: ' + cooId);
									// email.setCCAddresses(toAddresses);   AS_EmailCoordinatori__c
									email.setTargetObjectId(cooId);
									email.setWhatId(accStudio.Id);
									email.setTemplateId(listET[0].id);
									email.setSaveAsActivity(false);
			
									listEmail.add(email);
			        			} //for (id cooId :setCoord)
			        			Messaging.sendEmail(listEmail);
	        				} //if (!setCoord.isEmpty())						
	    				} //if (!listET.isEmpty())
	    			} //if (!listTA.IsEmpty())
	    		} //if(accStudio.Z_Stato__C = 'In Approvazione' )
	    	}   //for ( Z_Accordo_Studio__c accStudio : AccStd)
	    }// if (!AccStd.IsEmpty())
	}//public static void SendEmail
	
	public pagereference revoca() {
		
		/* Mappa per accesso ai parametri della pagina */
		map<string, string> mapParam = apexpages.currentPage().getParameters();
		pagereference retPage;
		showButton = false;
		
		/* Recupero il parametro */
		String idAS = mapParam.get('id');
		// List<Account> aCon = new List<Account>();
		List<Z_Accordo_Studio__c> AStu = new List<Z_Accordo_Studio__c>();
		
		/* Verifico la crrettezza del parametro */
		if (string.isNotBlank(idAS)) {
			
			/* Verifico che si tratti di un id AS */
			Id AsId; 
            sObject sObj;
            try{
               AsId = (Id) idAS;      
               sObj = AsId.getSObjectType().newSObject();  
               if(sObj instanceof Z_Accordo_Studio__c) //L'id fa riferimento ad Un AS
               {
               		showButton = true;
               		AccId = AsId;         
               		     
               		/* Recupero lo stato dell'accordo Studio */
               		AStu = [Select id, Z_Stato__c 
                  	   	     From Z_Accordo_Studio__c  
                   		    Where Id = :AsId limit 1 for update];
                   		    
                   	/* Se lo stato è approvato, imposto lo stato revocato */	    
                   	if ( !AStu.IsEmpty() && Astu[0].Z_Stato__c == cost.AS_STATO_APPROVATO )  {
                    	Astu[0].Z_Stato__c = cost.AS_STATO_REVOCATO;
						update Astu[0];
						
						/* Ritorno alla pagina chiamante */  
						
						retPage = back();							                   		

                   	} else {
                   		/* Impossibile impostare lo stato Revocato se lo stato è diverso da Approvato */
                   		systemMessage.messageError('ATTENZIONE - Non è possibile revocare un accordo se non è in stato APPROVATO. Stato Attuale: ' + Astu[0].Z_Stato__c);
                   		
                   	} //if ( !AStu.IsEmpty() ) {
               }//if(sObj instanceof Contact)
           	}catch (System.StringException e)
            {
            	System.debug('catch: ' + e);
            	systemMessage.messageError('ERRORE - ' + e);
            } //try
			
		} else {
			systemMessage.messageError('ATTENZIONE - Accordo Studio non valido');
		} //if (isAD != null )
		return retPage;	  
	} // public void revoca()
	
	public pagereference back() {
		
		/* Ritorno alla pagina chiamante */  
		return new pagereference('/'+AccId);
	}
	
}