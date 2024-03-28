/*
	Autore 		= BobH2o
	Descrizione	= Bticino Academy Ritorno dei corsi di un utente 
	Input 		= Mode (1= Notifiche Inviti Corsi 2=Corsi a cui ha partecipato), IdUtente
	Output 		= elenco corsi disponibili per il cliente
*/
global class WS_BTA_CorsiUtente {
 //global class AnagRequest
 global class BTACorsiRequest
    {
        webservice Integer mode;
        webservice String  IdContact;
        
      
		
        public BTACorsiRequest(Integer mode, String IdContact)
        {
            this.mode = mode;
            
            if(IdContact != null)
            	this.IdContact = IdContact;
        }
    }
    
    global class Response
    {
        webservice Error err;
        webservice List<Corsi> IdCorsi;
        
        public Response(Error err, List<Corsi> IdCorsi)
        {
        	this.err= err;
        	this.IdCorsi= IdCorsi;
        }
    }

	global class Error{
		
		webservice String Code;
		webservice String description;
		
		public Error(integer code, String description)
		{
			this.code= String.valueOf(code);
			this.description= description;
		}
	}
	
	global class Corsi{
		
		webservice String ID_CORSO;
				
		public Corsi( String ID_CORSO)
		{
			this.ID_CORSO = ID_CORSO;
		}
	}
	
    webservice static Response CorsiUtente(BTACorsiRequest BTAcr)
    {
    	List<Corsi> cr = new List<Corsi>();
	    Error err=null;
	    
	    Set<String> setConId = new Set<String>();
		Set<String> setLeaId = new Set<String>();	
		    
    	try{
    		// Verifico i Paramentri in Input
    		if( BTAcr.IdContact <> null && BTAcr.mode <> null) {
    			// Parametri di input valorizzati
    		
    			//Verifico se id che viene passato é un  id di un contatto o no
    			Id tmpId; 
           		sObject sObj;
    			tmpId = (Id) BTAcr.IdContact;      
               	sObj = tmpId.getSObjectType().newSObject();    
               	if(sObj instanceof Contact || sObj instanceof Lead ) {
               		
               		if ( BTAcr.mode == 1 || BTAcr.mode == 2 ) {		
						// Verifica se IdContact é un ID SF e se é un ID Contatto o Prospect
						checkIdSF(BTAcr.IdContact, err, setConId, setLeaId ) ;
												
		    			if (!setConId.IsEmpty()) {
		    				// Verifico che il Contatto sia Attivo
			    			List<Contact> listCont = [ Select c.Z_Stato_Nominativo__c From Contact c where id = :string.valueOf(BTAcr.IdContact)];
			    			if( !listCont.isEmpty()) {
			    				// Verifico se il cliente é Attivo
			    				for(Contact con: listCont ){
			    					if (con.Z_Stato_Nominativo__c == cost.cliAttivo ){
			    						
			    						List<CampaignMember> lcm = new List<CampaignMember>();
			    						
			    						if (BTAcr.mode == 1 ) {
			    							/* 	Se il mode di chiamata = 1 allora cerco i corsi che hanno le seguenti carateristiche
			    								Tipo Campagna = 'Corso di Formazione' 
			    								Stato Campagna = 'Pianificato' o  'Completo'
			    								Stato Menbro Campagna = 'Invitato'
			    							*/
			    							lcm = [Select Status, Contactid, 
														   CampaignId
													  From CampaignMember  
													 where Campaign.Type = 'Corso di Formazione'
													   and CampaignMember.Status = 'Invitato'
													   and Contact.id = :BTAcr.IdContact
													   and ( Campaign.Status = 'Pianificato' OR Campaign.Status = 'Completo')]; 
			    							
			    						} else {
			    							/* 	Se il mode di chiamata = 2 allora cerco i corsi che hanno le seguenti carateristiche
			    								Tipo Campagna = 'Corso di Formazione' 
			    								Stato Menbro Campagna = 'Partecipazione'
												Stato Campagna = 'Chiuso'
			    							*/
			    							 lcm = [Select Status, Contactid, 
														   CampaignId
													  From CampaignMember  
													 where Campaign.Type = 'Corso di Formazione'
													   and Status = 'Partecipazione'
													   and Campaign.Status = 'Chiuso'
													   and Contactid = :BTAcr.IdContact];
			    						} // Endif Controllo Mode di chiamata
			    						
			    						if( !lcm.isEmpty())
			    						{
			    						    integer a = lcm.size();
			    						    
			    							// Corsi Trovati compilo la risposta
			    							for(CampaignMember cm: lcm ){
			    								cr.Add(new Corsi (cm.CampaignId));
			    							}
			    							
			    							err =new Error(0,'Codice Valido - Trovati n.' + string.valueOf(a) + ' corsi');
			    						
			    						} else {
			    							// Errore Nessun corso per l'utente selezionato
			    							err =new Error(12,'Risposta Vuota');	
			    						}
			    					} else {
			    						// Errore Contatto non attivo 
			    						err = new Error(6,'CLIENTE  NON ATTIVO');
			    					} // Endif Controllo Contatto Attivo
			    				} //Chiusura For sui Contatti
		    				} //if (!setConId.IsEmpty())
		    			} else {
		    				// LEAD
		    				if (!setLeaId.IsEmpty()) {
		    					List<Lead> listLead = [ Select id From Lead  where id = :string.valueOf(BTAcr.IdContact) and isDeleted = false];
			    				if( !listLead.isEmpty()) {
			    					// Verifico se il cliente é Attivo
			    					for(Lead ld: listLead ){
			    						List<CampaignMember> lcm = new List<CampaignMember>();
			    						
			    						if (BTAcr.mode == 1 ) {
			    							/* 	Se il mode di chiamata = 1 allora cerco i corsi che hanno le seguenti carateristiche
			    								Tipo Campagna = 'Corso di Formazione' 
			    								Stato Campagna = 'Pianificato' o  'Completo'
			    								Stato Menbro Campagna = 'Invitato'
			    							*/
			    							lcm = [Select Status, LeadId, 
														   CampaignId
													  From CampaignMember  
													 where Campaign.Type = 'Corso di Formazione'
													   and CampaignMember.Status = 'Invitato'
													   and Lead.Id = :BTAcr.IdContact
													   and ( Campaign.Status = 'Pianificato' OR Campaign.Status = 'Completo')]; 
			    							
			    						} else {
			    							/* 	Se il mode di chiamata = 2 allora cerco i corsi che hanno le seguenti carateristiche
			    								Tipo Campagna = 'Corso di Formazione' 
			    								Stato Menbro Campagna = 'Partecipazione'
												Stato Campagna = 'Chiuso'
			    							*/
			    							 lcm = [Select Status, Contactid, 
														   CampaignId
													  From CampaignMember  
													 where Campaign.Type = 'Corso di Formazione'
													   and Status = 'Partecipazione'
													   and Campaign.Status = 'Chiuso'
													   and Lead.Id = :BTAcr.IdContact];
			    						} // Endif Controllo Mode di chiamata
			    						
			    						if( !lcm.isEmpty())
			    						{
			    						    integer a = lcm.size();
			    						    
			    							// Corsi Trovati compilo la risposta
			    							for(CampaignMember cm: lcm ){
			    								cr.Add(new Corsi (cm.CampaignId));
			    							}
			    							
			    							err =new Error(0,'Codice Valido - Trovati n.' + string.valueOf(a) + ' corsi');
			    						
			    						} else {
			    							// Errore Nessun corso per l'utente selezionato
			    							err =new Error(12,'Risposta Vuota');	
			    						}// if( !lcm.isEmpty())
			    					} //Chiusura For sui Contatti
			    				} //if (!listLead.IsEmpty())
		    				} //if (!setLeaId.IsEmpty())
		    			} //if( !listCont.isEmpty())
               		} else {
               			// Errore il Parametro Mode non è del valore che ci si aspetta
               			err = new Error(11,'Il Parametro mode non valido. Il valore passato è: ' + string.valueOf(BTAcr.mode));
               		} //if ( BTAcr.mode == 1 || BTAcr.mode == 2 )
               			
               	} else {
               		// Errore Id Passato non è un ID Contatto o un id Lead
               		err = new Error(9,'ID SF non valido');	
               	} // endif Verifica ID Contatto
    		} 
    		else {	
    			//Codice Cliente Nullo - Impossibile Continuare
    			err = new Error(8, 'Dati Obbligatori');
    		}  // Endif Controllo parametri input
    		
    		} catch(Exception e)
    		{
    			err= new Error(-1,Cost.WS_Error_DB+' '+e);
    		}
    	
        	return new Response(err,Cr);
    }
    
    // Verifico che tipo di ID viene passato, Contatto o Prospect
	static void checkIdSF ( string idrec, Error err, Set<String> setConId, Set<String> setLeaId) {
		sObject sObj;
		Id tmpId;
					
		try{
			
			tmpId = (Id) idrec;
			sObj = tmpId.getSObjectType().newSObject();
						
			if(sObj instanceof Contact)	//L'id fa riferimento ad un contatto
				setConId.add(tmpId);
			else
				if(sObj instanceof Lead)	//L'id fa riferimento ad un lead
					setLeaId.add(tmpId);
				else
					//Tipo di dato non previsto
					err = new Error(10,'ID SF Diverso da Contatto o Prospect');
		}catch(Exception e){
			err = new Error(9,'ID SF non valido');		
		}
	}
    		
}