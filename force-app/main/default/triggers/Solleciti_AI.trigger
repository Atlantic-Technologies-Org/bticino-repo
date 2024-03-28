/*
*	Autore: 		Ramona Tocchella
*	Data creazione:	
*	Descrizione:	Alza il flag di sollecito sul ticket in caso
*					di crezione di un record di sollecito
*
*	Modifica:		10/07/2012:ABorsani: Permetto il sollecito solo 
*					se lo stato del ticket è diverso da "Da Assegnare"
*					
*					08/10/2012:ABorsani: annullata modifica di sopra	
					
					23/01/2018:RTocchella: aggiunta gestione trigger in quanto senza la "TriggerUtilities.isBypassTrigger"
					non scatta il trigger in creazione sollecito tramite WS_CTI_STCBO_CreaTktCasella				
*
*	Batch size:		200 record
* 	Classi di test: Solleciti_AITest
*	
*/
trigger Solleciti_AI on Z_Sollecito__c (after insert) {

	// Condizionamento ripresa dati
    if ( TriggerUtilities.isDisableForUser() == false || TriggerUtilities.isBypassTrigger)
    {
		Map<Id,List<Z_Sollecito__c>> mapTktSollec = new Map<Id,List<Z_Sollecito__c>>();
		
		for(Z_Sollecito__c soll: Trigger.new)
			if(!mapTktSollec.containsKey(soll.Z_Id_Caso__c))
				mapTktSollec.put(soll.Z_Id_Caso__c, new List<Z_Sollecito__c>{soll});
			else
				mapTktSollec.get(soll.Z_Id_Caso__c).add(soll);
	
		List<Case> listTkt = new List<Case>();
		
		
		//08/10/2012:ABorsani: commentata modifica in quanto il sollectio deve essere bloccato solo via mail (vedi classe Cases_STC_FTC_CAT)
		////Recupero i tkt legati ai solleciti
		//for(Case tkt: [select id, Status 
		//			   from Case 
		//			   where id in:mapTktSollec.keySet()])
		//	
		//	//Qualora lo stato sia diverso da "Da Assegnare", blocco il sollecito
		//	if(tkt.Status!= Cost.Caso_Status_Assegn)
		//		for(Z_Sollecito__c soll: mapTktSollec.get(tkt.Id))
		//			soll.addError('Il sollecito è ammesso solo quando il ticket si trova nello stato "'+
		//							Cost.Caso_Status_Assegn+'". In alternativa creare un nuovo ticket.');	   	
		//	else		   	
		//		listTkt.add(new Case(id = tkt.Id, Z_Caso_Sollecito__c = true));
				
		//08/10/2012:ABorsani: sostituziona codice di sopra
		for(Case tkt: [select id
					   from Case 
					   where id in:mapTktSollec.keySet()])
			listTkt.add(new Case(id = tkt.Id, Z_Caso_Sollecito__c = true));
				
		//Aggiorno eventualmente i ticket validi
		if(!listTkt.isEmpty()){
			
			WFCAFGUtilities.stop = true;
			update listTkt;
		} //if(!listTkt.isEmpty())
		
    } //if ( TriggerUtilities.isDisableForUser() == false )

 /*  10/07/2012:ABorsani:commentata versione precedente
 
    Z_Sollecito__c rigaSollecito ;
    
    if (Trigger.isInsert || Trigger.isUpdate || Trigger.isUndelete) 
            {
                rigaSollecito = Trigger.New[0]; 

            } else if (Trigger.isDelete){

                rigaSollecito = Trigger.Old[0]; 

            }

    // Condizionamento ripresa dati
    if ( TriggerUtilities.isDisableForUser() == false )
    {  
            Case sollecito;
            
            sollecito = [select id, Z_Caso_Sollecito__c 
                        from Case 
                        where id = :rigaSollecito.Z_Id_Caso__c limit 1];
            
            //INSERT e UNDELETE  
            if (Trigger.isInsert)
            {
                //Alzo il flag Sollecito all'interno del tkt
                sollecito.Z_Caso_Sollecito__c = true;
            }

            WFCAFGUtilities.stop = true;
            update sollecito;
    }  
    
   */ 
}