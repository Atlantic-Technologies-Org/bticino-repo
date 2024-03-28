/**
*
* Autore:               Carmine Barbuto, Andrea Borsani
* Data creazione:       18/07/2011
* Data ultima modifica: 23/09/2011
* Descrizione:          Popola in automatico il campo CAT in base al titolare del modulo intervento.
*
* Batch size:   		200 record
*     
**/
trigger Intervento_BI_BU_AccountCAT on Z_Intervento__c (before insert, before update) {
    
    Map<Id,Z_Intervento__c> mapOld = Trigger.oldMap; 
    Set<Z_Intervento__c> setInterv;
    Map<Id,Set<Z_Intervento__c>> mapOwnerInterv = new Map<Id,Set<Z_Intervento__c>>();

	if(Trigger.isInsert)
		for(Z_Intervento__c interv: Trigger.new)
			//Verifico l'esistenza del titolare all'interno della mappa
            if(!mapOwnerInterv.containsKey(interv.OwnerId))
                mapOwnerInterv.put(interv.OwnerId, new Set<Z_Intervento__c>{interv});
            else {	//Il titolare esiste, quindi aggiugo al set il riferimento all'intervento
                setInterv = mapOwnerInterv.get(interv.OwnerId);
                setInterv.add(interv);
                mapOwnerInterv.put(interv.OwnerId,setInterv);
            }
            
	else	//Trigger.isUpdate    
	    for(Z_Intervento__c interv: Trigger.new)
	        //Verifico se sia variato il titolare dell'intervento
	        if(interv.OwnerId != mapOld.get(interv.Id).OwnerId)
	        	//Verifico l'esistenza del titolare all'interno della mappa
	            if(!mapOwnerInterv.containsKey(interv.OwnerId))
	                mapOwnerInterv.put(interv.OwnerId, new Set<Z_Intervento__c>{interv});
	            else {	//Il titolare esiste, quindi aggiugo al set il riferimento all'intervento
	                setInterv = mapOwnerInterv.get(interv.OwnerId);
	                setInterv.add(interv);
	                mapOwnerInterv.put(interv.OwnerId,setInterv);
	            }
   
    if(!mapOwnerInterv.isEmpty())
    {
        Map<Id,User> mapUserCat = new Map<Id,User>([select id, accountId from User 
        						   where id in :mapOwnerInterv.keySet() and isactive=true]);

		User tmpUser;
		Set<Id> setAccountId = new Set<Id>();
		
		//Scorro la mappa per creare la mappa CAT- CAT titolare 
		for(Id ownerId: mapUserCat.keySet()){
			
			//Recupero il riferimento al titolare
            tmpUser = mapUserCat.get(ownerId);
            if(tmpUser.AccountId!=null)
            	//Popolo un insieme che contiene l'elenco dei cat da cui ricavare il titolare
            	if(tmpUser.AccountId!=null)
            		if(!setAccountId.contains(tmpUser.AccountId))
            			setAccountId.add(tmpUser.AccountId);
		} //for(Id ownerId: mapUserCat.keySet()){	
		
		//Recupero gli utenti che rappresentano i titolari dei CAT        						   
    	Map<Id,Id> mapTitolareCAT = new Map<Id,Id>();
    	for(User u:[select id, accountId, Z_CAT_Titolare__c from User 
    				where accountId in :setAccountId and isactive=true and Z_CAT_Titolare__c=true])
    		mapTitolareCAT.put(u.accountId,u.Id);
		
        //Scorro la mappa dei titolari degli interventi
        for(Id ownerId: mapOwnerInterv.keySet()){
        	
        	//Recupero il riferimento al titolare
            tmpUser = mapUserCat.get(ownerId);
            //Recupero l'elenco degl interventi per ogni distinto titolare
            setInterv = mapOwnerInterv.get(ownerId);
            	
            //Valorizzo il CAT sugli interventi del titolare
            if(tmpUser!=null)
            	for(Z_Intervento__c interv: setInterv){
            		
            		if(mapTitolareCAT.containsKey(tmpUser.AccountId)){
            			interv.Z_Cat__c = tmpUser.AccountId;
            			interv.Z_Titolare_CAT__c = mapTitolareCAT.get(tmpUser.AccountId);
            		}
            		else
            			interv.addError(Cost.missingTitolareCAT);
            	}
			else
				for(Z_Intervento__c interv: setInterv)
            		//interv.Z_Cat__c = null;
            		interv.addError(Cost.missingTitolareCAT);
       
        } //for(Id ownerId: mapOwnerInterv.keySet()){
        
        /*
        //Se i titolari degli interventi sono relativi ad un cat...
        if(!setAccountId.isEmpty()){
        	
        	//Recupero gli utenti che rappresentano i titolari dei CAT        						   
        	Map<Id,Id> mapTitolareCAT = new Map<Id,Id>();
        	for(User u:[select id, accountId, Z_CAT_Titolare__c from User 
        				where accountId in :setAccountId and isactive=true and Z_CAT_Titolare__c=true])
        		mapTitolareCAT.put(u.accountId,u.Id);
        	       						   
        	//Scorro nuovamente la mappa dei titolari degli interventi
        	for(Id ownerId: mapOwnerInterv.keySet()){
        		
        		//Recupero il riferimento al titolare
            	tmpUser = mapUserCat.get(ownerId);

            	//Valorizzo il campo "Titolare CAT" sugli interventi del titolare
	            if(tmpUser!=null){
	            	
	            	if(tmpUser.AccountId!=null){
	            		
	            		//Recupero l'elenco degli interventi associati ad ogni distinto titolare
	            		setInterv = mapOwnerInterv.get(ownerId);

	            		if(!mapTitolareCAT.containsKey(tmpUser.AccountId))
	            			for(Z_Intervento__c interv: setInterv)
	            				interv.addError('Non esiste alcun titolare del CAT');
	            		else
	            			for(Z_Intervento__c interv: setInterv)
	            				interv.Z_Titolare_CAT__c = mapTitolareCAT.get(tmpUser.AccountId);
	            				
	            	} //if(tmpUser.AccountId!=null)
	            } //if(tmpUser!=null)
            	
            	
        	} //for(Id ownerId: mapOwnerInterv.keySet())
        	
        } //if(!setAccountId.isEmpty())
        */
        
    } //if(!mapOwnerInterv.isEmpty())
    
    //if (Trigger.isInsert) {
	
	//Z_Intervento__c modulo = Trigger.new.get(0);
    //User catUser = [SELECT AccountId FROM User WHERE Id =:Userinfo.getUserId()];
    //modulo.Z_CAT__c = catUser.AccountId;  
    //} // if (Trigger.isInsert)
    //else
    //{	//Trigger.isUpdate
}