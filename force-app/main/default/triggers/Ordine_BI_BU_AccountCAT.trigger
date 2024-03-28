/**
*
* Autore:               Andrea Borsani
* Data creazione:       30/08/2011
* Descrizione:          Popola in automatico il campo CAT in base al titolare dell'ordine.
*
* Batch size:   		200 record
*     
**/
trigger Ordine_BI_BU_AccountCAT on Z_Ordine__c (before insert, before update) {

	Map<Id,Z_Ordine__c> mapOld = Trigger.oldMap; 
    Set<Z_Ordine__c> setOrdine;
    Map<Id,Set<Z_Ordine__c>> mapOwnerOrd = new Map<Id,Set<Z_Ordine__c>>();

	if(Trigger.isInsert)
		for(Z_Ordine__c ord: Trigger.new)
			//Verifico l'esistenza del titolare all'interno della mappa
            if(!mapOwnerOrd.containsKey(ord.OwnerId))
                mapOwnerOrd.put(ord.OwnerId, new Set<Z_Ordine__c>{ord});
            else {	//Il titolare esiste, quindi aggiugo al set il riferimento all'ddtento
                setOrdine = mapOwnerOrd.get(ord.OwnerId);
                setOrdine.add(ord);
                mapOwnerOrd.put(ord.OwnerId,setOrdine);
            }
            
	else	//Trigger.isUpdate    
	    for(Z_Ordine__c ord: Trigger.new)
	        //Verifico se sia variato il titolare dell'ordento
	        if(ord.OwnerId != mapOld.get(ord.Id).OwnerId)
	        	//Verifico l'esistenza del titolare all'interno della mappa
	            if(!mapOwnerOrd.containsKey(ord.OwnerId))
	                mapOwnerOrd.put(ord.OwnerId, new Set<Z_Ordine__c>{ord});
	            else {	//Il titolare esiste, quindi aggiugo al set il riferimento all'ordento
	                setOrdine = mapOwnerOrd.get(ord.OwnerId);
	                setOrdine.add(ord);
	                mapOwnerOrd.put(ord.OwnerId,setOrdine);
	            }
   
    if(!mapOwnerord.isEmpty())
    {
        Map<Id,User> mapUserCat = new Map<Id,User>([select id, accountId from User 
        						   where id in :mapOwnerOrd.keySet() and isactive=true]);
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
        
        
        //Scorro la mappa dei titolari degli ordenti
        for(Id ownerId: mapOwnerOrd.keySet()){
        	
        	//Recupero il riferimento al titolare
            tmpUser = mapUserCat.get(ownerId);
            setOrdine = mapOwnerOrd.get(ownerId);
            
            //Valorizzo il CAT sugli ordenti del titolare
            if(tmpUser!=null)
            	for(Z_Ordine__c ord: setOrdine){            		
            		if(mapTitolareCAT.containsKey(tmpUser.AccountId)){
            			ord.Z_Cat__c = tmpUser.AccountId;
            			ord.Z_Titolare_CAT__c = mapTitolareCAT.get(tmpUser.AccountId);
            		}
            		else
            			ord.addError(Cost.missingTitolareCAT);
            	}
			else
				for(Z_Ordine__c ord: setOrdine)
            		//ord.Z_Cat__c = null;
            		ord.addError(Cost.missingTitolareCAT);
            
            /*if(tmpUser!=null)
            	for(Z_Ordine__c ord: setOrdine)
            		ord.Z_Cat__c = tmpUser.AccountId;
			else
				for(Z_Ordine__c ord: setOrdine)
            		ord.Z_Cat__c = null;
            */    
        } //for(Id ownerId: mapOwnerord.keySet()){
    } //if(!mapOwnerord.isEmpty())
}