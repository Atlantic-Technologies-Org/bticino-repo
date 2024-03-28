/**
*
* Autore:               Andrea Borsani
* Data creazione:       25/08/2011
* Descrizione:          Popola in automatico il campo CAT in base al titolare del DDT.
*
* Batch size:   		200 record
*     
**/
trigger DDT_BI_BU_AccountCAT on Z_DDT__c (before insert, before update) {

	Map<Id,Z_DDT__c> mapOld = Trigger.oldMap; 
    Set<Z_DDT__c> setDDT;
    Map<Id,Set<Z_DDT__c>> mapOwnerDDT = new Map<Id,Set<Z_DDT__c>>();

	if(Trigger.isInsert)
		for(Z_DDT__c ddt: Trigger.new)
			//Verifico l'esistenza del titolare all'interno della mappa
            if(!mapOwnerDDT.containsKey(ddt.OwnerId))
                mapOwnerDDT.put(ddt.OwnerId, new Set<Z_DDT__c>{ddt});
            else {	//Il titolare esiste, quindi aggiugo al set il riferimento al ddt
                setDDT = mapOwnerDDT.get(ddt.OwnerId);
                setDDT.add(ddt);
                mapOwnerDDT.put(ddt.OwnerId,setDDT);
            }
            
	else	//Trigger.isUpdate    
	    for(Z_DDT__c ddt: Trigger.new)
	        //Verifico se sia variato il titolare del ddt
	        if(ddt.OwnerId != mapOld.get(ddt.Id).OwnerId)
	        	//Verifico l'esistenza del titolare all'interno della mappa
	            if(!mapOwnerDDT.containsKey(ddt.OwnerId))
	                mapOwnerDDT.put(ddt.OwnerId, new Set<Z_DDT__c>{ddt});
	            else {	//Il titolare esiste, quindi aggiugo al set il riferimento del ddt
	                setDDT = mapOwnerDDT.get(ddt.OwnerId);
	                setDDT.add(ddt);
	                mapOwnerDDT.put(ddt.OwnerId,setDDT);
	            }
   
    if(!mapOwnerDDT.isEmpty())
    {
        Map<Id,User> mapUserCat = new Map<Id,User>([select id, accountId from User 
        						   where id in :mapOwnerDDT.keySet() and isactive=true]);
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
    	
        
        //Scorro la mappa dei titolari dei ddt
        for(Id ownerId: mapOwnerddt.keySet()){
        	
        	//Recupero il riferimento al titolare
            tmpUser = mapUserCat.get(ownerId);
            setDDT = mapOwnerDDT.get(ownerId);
            	
            //Valorizzo il CAT sui ddt del titolare
            if(tmpUser!=null)
            	for(Z_DDT__c ddt: setDDT){
            		
            		if(mapTitolareCAT.containsKey(tmpUser.AccountId)){
            			ddt.Z_Cat__c = tmpUser.AccountId;
            			ddt.Z_Titolare_CAT__c = mapTitolareCAT.get(tmpUser.AccountId);
            		}
            		else
            			ddt.addError(Cost.missingTitolareCAT);
            	}
			else
				for(Z_DDT__c ddt: setDDT)
            		//ddt.Z_Cat__c = null;
            		ddt.addError(Cost.missingTitolareCAT);
            
            /*if(tmpUser!=null)
            	for(Z_DDT__c ddt: setDDT)
            		ddt.Z_Cat__c = tmpUser.AccountId;
			else
				for(Z_DDT__c ddt: setDDT)
            		ddt.Z_Cat__c = null;
            */    
        } //for(Id ownerId: mapOwnerDDT.keySet()){
    } //if(!mapOwnerDDT.isEmpty())
}