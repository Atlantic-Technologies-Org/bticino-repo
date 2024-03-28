/*
 * Creato da : Ramona
 * Data: febbraio 2011
 * Descrizione: Si recupera dall'oggetto Costi tkt il costo del singolo tkt e lo si riporta nel campo
 * Costi dell'oggetto Caso. Serve per il rapporto riguardante i costi dei tkt. 
 */

trigger Caso_BI_BU_CostiTkt on Case  (before insert, before update) {
   
   //14/02/2012:Aborsani: aggiunta variabile runFatturazioneCC
    system.debug('VariabiliStatiche.runFatturazioneCC: '+VariabiliStatiche.runFatturazioneCC);
    system.debug('WFCAFGUtilities.stop: '+WFCAFGUtilities.stop);
    system.debug('TriggerUtilities.isDisableForUser(): '+TriggerUtilities.isDisableForUser());
    if (!VariabiliStatiche.runFatturazioneCC && (!WFCAFGUtilities.stop || VariabiliStatiche.runCaseCostiTktFromMerge) && !TriggerUtilities.isDisableForUser()){
    system.debug('::Caso_BI_BU_CostiTkt::after if');	
    	
    	Map<String,List<Case>> mapTktOgg = new Map<String,List<Case>>();
    	
    	// Recupero il valore del campo Oggetto (Z_Caso_Oggetto__c) dal tkt
    	for(Case tkt: Trigger.new)
    		if(tkt.Z_Caso_Oggetto__c!=null)
	    		if(!mapTktOgg.containsKey(tkt.Z_Caso_Oggetto__c))
	    			mapTktOgg.put(tkt.Z_Caso_Oggetto__c, new List<Case>{tkt});
	    		else
	    			mapTktOgg.get(tkt.Z_Caso_Oggetto__c).add(tkt);
    			
    	if(!mapTktOgg.isEmpty()){
    		
    		//Dall'Oggetto Costo-Oggetto recupero l'ID del record per risalire alla tariffa relativa all'oggetto 
        	//del tkt salvato
    		
    		
    		Map<String,String> mapOggDescr = new Map<String,String>();
    		
    		//Recupero la descrizione della tariffa tramite l'oggetto del tkt
    		for(Z_Caso_CostoOggetto__c cco :[ Select Oggetto_Tkt__c, Costi_Ticket__r.Z_CostoTicket_Descrizione__c
    										  From Z_Caso_CostoOggetto__c
    										  where Oggetto_Tkt__c in :mapTktOgg.keySet()
    										])	
    			mapOggDescr.put(cco.Oggetto_Tkt__c, cco.Costi_Ticket__r.Z_CostoTicket_Descrizione__c);								
    		
    		String tmpDescr;
            for(String tktOgg: mapTktOgg.keySet()){	//Scorro la mappa degli oggetti tkt
                system.debug('@@@@tktOgg: '+tktOgg);
    			if(mapOggDescr.containsKey(tktOgg)){	//Verifico che la mappa delle descrizioni contenga l'oggetto del tkt
    				
    				tmpDescr = mapOggDescr.get(tktOgg);
                    system.debug('°°°°tmpDescr: '+tmpDescr);
    				if(tmpDescr!=null)					//Verifico che la descrizione sia specificata
    					for(Case tkt: mapTktOgg.get(tktOgg))	//Scorro i tkt legati al singolo oggetto
    						tkt.Z_Tariffa_Tkt__c = tmpDescr;
    				
    			} //if(mapOggDescr.containsKey(tktOgg))
    			else
    				//27/03/2012:ABorsani: aggiunto controllo esistenza descrizione
    				for(Case tkt: mapTktOgg.get(tktOgg))	//Scorro i tkt legati al singolo oggetto
    					tkt.Z_Tariffa_Tkt__c = null;
			}
    	} //if(!mapTktOgg.isEmpty())
    	
    
    	/*
    	
    	//27/03/2012:ABorsani: commentata versione precedente per gestione massiva
    	
         try 
              {
        // Recupero il valore del campo Oggetto (Z_Caso_Oggetto__c) dal tkt.        
        Case caso = Trigger.Old[0]; 
        Case casoNew = Trigger.New[0];
        
        String  tktOgg = casoNew.Z_Caso_Oggetto__c;
        //system.debug ('%%% tktOgg =  ' + tktOgg); 
                 
        //Dall'Oggetto Costo-Oggetto recupero l'ID del record per risalire alla tariffa relativa all'oggetto 
        //del tkt salvato.
        
                
                Z_Caso_CostoOggetto__c IdCostoOgg;
                
                IdCostoOgg = [select Id, Costi_Ticket__c
                                from Z_Caso_CostoOggetto__c
                               where Oggetto_Tkt__c =:tktOgg limit 1];
                
                //system.debug ('%%% IdCostoOgg =  ' + IdCostoOgg.Id );
                //system.debug ('%%% IdCostoOgg =  ' + IdCostoOgg.Costi_Ticket__c ); 
                
                //recuperiamo la Descrizione della tariffa
                Z_Caso_Costi__c DescrTariffa;
                    
                DescrTariffa = [select Z_CostoTicket_Descrizione__c 
                                from Z_Caso_Costi__c 
                               where id =:IdCostoOgg.Costi_Ticket__c limit 1];
                
                //system.debug ('%%% Tariffa = '+ DescrTariffa.Z_CostoTicket_Descrizione__c );    
                               
                //inserisco la tariffa associata all'oggetto all'interno del tkt nel campo "Z_Costo_Ticket__c"
                
                // 14/02/2012:ABorsani: commentata e sotituita istruzione perché l'update sul ticket stesso scatena nuovamente i trigger
                //casoNew.Z_Tariffa_Tkt__c = DescrTariffa.Z_CostoTicket_Descrizione__c;
                //update casoNew;
                casoNew.Z_Tariffa_Tkt__c = DescrTariffa.Z_CostoTicket_Descrizione__c;
                
         } 
         catch (Exception e) {                              
        
         } 
         */
                  
    } //if (!VariabiliStatiche.runFatturazioneCC && !WFCAFGUtilities.stop && !TriggerUtilities.isDisableForUser())
}