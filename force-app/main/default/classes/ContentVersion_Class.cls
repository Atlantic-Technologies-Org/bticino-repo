/**
*	Autore:			Andrea Borsani
*	Data creazione: 07/10/2014
*	Descrizione:	Classe che contiene in metodi invocati dall'omonimo trigger
*
**/
public class ContentVersion_Class {

    public static void HandleTicketPreventivazione(List<ContentVersion> listNewCV, Map<Id,ContentVersion> mapNew){
        Map<Id, Id> ContentIdByCaseId = new Map<Id, Id>();
        utility__c ut = utility__c.getInstance();
        string regex = ut.Regex_matcher_Preventivo_Content__c;
        system.debug('§§§regex: '+regex);
        for(ContentVersion file: listNewCV){
            if(file.Content_Caso__c != null && regex != null){
                system.debug('°°°°°file.title: '+file.title);
                if(Pattern.matches(regex, file.title))
                    ContentIdByCaseId.put(file.Content_Caso__c, file.Id);
            }
        }
        List<Case> ticketprev = [select Id, Z_FilePrevCaricato__c from Case Where Id IN: ContentIdByCaseId.keySet()];
        system.debug('§§§§ticketprev:'+ticketprev);
        for(Case caso: ticketprev){
            caso.Z_FilePrevCaricato__c = true;
        	string contentId = '';
        	if(ContentIdByCaseId.keySet().contains(caso.Id))
            	contentId = ContentIdByCaseId.get(caso.Id);
        	if(contentId != '')
        		caso.Z_LinkPreventivo__c = URL.getSalesforceBaseUrl().toExternalForm() + '/' + contentId;
            system.debug('§§§§caso.Z_LinkPreventivo__c:'+caso.Z_LinkPreventivo__c);
        }
        if(!ticketprev.isEmpty()){
            try{
            	update ticketprev;
            }
            catch(exception exc){
                system.Debug('Error updating case, owner will not be notified for quote file: '+exc);
            }
        }
    }
    
	//07/10/2014:ABorsani: verifica presenza flag "Ultima Versione" una sola volta per i file aggiunti su offerta e preventivo
	//12/05/2015:ABorsani: aggiunta gestione richieste preventivo
	public static void CheckUltimaVersionePrev(List<ContentVersion> listNewCV, Map<Id,ContentVersion> mapOld){
		
		Map<String, ContentVersion> mapCVOff = new Map<String, ContentVersion>();
		Map<String, ContentVersion> mapCVPrev = new Map<String, ContentVersion>();
		
		boolean isInsert = (mapOld==null);
		
		List<String> listOffFileName = new List<String>();
		 
		for(ContentVersion cv: listNewCV){
			
			if(cv.Z_UltimaVersione__c && (isInsert || cv.Z_UltimaVersione__c!=mapOld.get(cv.Id).Z_UltimaVersione__c)){
				
				if(cv.Z_Offerta__c!=null)
					//Solo l'ultimo file viene considerato come ultima versione
					mapCVOff.put(cv.Z_Offerta__c, cv);

				/*Dario Buitta 2023-09-07 Pulizia
				if(cv.Z_RichiestaPreventivo__c!=null && cv.Z_Offerta__c==null)
					//Solo l'ultimo file viene considerato come ultima versione
					mapCVPrev.put(cv.Z_RichiestaPreventivo__c, cv);*/
			}
		} //for(ContentVersion cv:
		
		//Estrazione file con nomi uguali a quelli che sono stati inseriti/aggiornati come ultima versione
		String tmpName;
		ContentVersion tmpCV;
		List<ContentVersion> listCVUpd = new List<ContentVersion>();
		
		system.debug('$$$ mapCVOff '+mapCVOff);
		
		//Esclusione documenti legati alla cartella "Preventivazione" in quanto l'utente 
		//deve avere permesso superiore a "Viewer"
		//12/05/2015:ABorsani: aggiunta gestione richieste preventivo
		for(ContentVersion cv: [select id, Title, Z_Offerta__c// , Z_RichiestaPreventivo__c /*Dario Buitta 2023-09-07 Pulizia
								from ContentVersion
								where (Z_Offerta__c in :mapCVOff.keySet()
									//or Z_RichiestaPreventivo__c in :mapCVPrev.keySet()    /*Dario Buitta 2023-09-07 Pulizia
								)
										and Z_UltimaVersione__c=true
										and Content_Caso__c = null
								]){
			
			//***** File legati all'offerta *****			
			if(cv.Z_Offerta__c!=null){ //Verifico la corrispondenza del nome all'interno della mappa
				
				if(mapCVOff.containsKey(cv.Z_Offerta__c)){
					
					tmpCV = mapCVOff.get(cv.Z_Offerta__c);
					
					if(tmpCV.Id!=cv.Id)
					 	listCVUpd.add(new ContentVersion(Id=cv.Id, Z_UltimaVersione__c=false));
				}
			}

			/*Dario Buitta 2023-09-07 Pulizia
			//***** File legati al solo preventivo *****	
			if(cv.Z_Offerta__c==null && cv.Z_RichiestaPreventivo__c!=null){
				
				if(mapCVPrev.containsKey(cv.Z_RichiestaPreventivo__c)){
						
					tmpCV = mapCVPrev.get(cv.Z_RichiestaPreventivo__c);
					if(tmpCV.Id!=cv.Id)
					 	listCVUpd.add(new ContentVersion(Id=cv.Id, Z_UltimaVersione__c=false));
				}
			}*/
			
		} //for(ContentVersion cv:		

		system.debug('$$$ listCVUpd '+listCVUpd);
		if(!listCVUpd.isEmpty())
			update listCVUpd;
	}
	
}