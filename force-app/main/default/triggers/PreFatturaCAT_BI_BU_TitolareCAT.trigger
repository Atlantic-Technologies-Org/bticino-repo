/**
*   Autore:             Andrea Borsani
*   Data creazione:     29/09/2011
*   Modifica:           -
*   Descrizione:        Popola il campo Z_Titolare_CAT__c ricavato dal CAT
*
*   Batch size:         200 record
**/
trigger PreFatturaCAT_BI_BU_TitolareCAT on Z_FatturaMensileCAT__c (before insert, before update) {

	Map<Id,Z_FatturaMensileCAT__c> mapOld = Trigger.oldMap;
	Map<Id,List<Z_FatturaMensileCAT__c>> mapCAT_PreFattCat = new Map<Id,List<Z_FatturaMensileCAT__c>>();
	
	for(Z_FatturaMensileCAT__c fattMens: Trigger.new)
		if(fattMens.Z_CAT__c==null)
			fattMens.addError('CAT di riferimento deve essere popolato');
		else //Se il cat NON esiste nella mappa lo aggiungo 
			if(!mapCAT_PreFattCat.containsKey(fattMens.Z_CAT__c))
				mapCAT_PreFattCat.put(fattMens.Z_CAT__c, new List<Z_FatturaMensileCAT__c>{fattMens});
			else //Se il catesiste nella mappa il record alla lista
				mapCAT_PreFattCat.get(fattMens.Z_CAT__c).add(fattMens);
	
	if(!mapCAT_PreFattCat.isEmpty()){
		
		//Recupero gli utenti che rappresentano i titolari dei CAT        						   
    	Map<Id,Id> mapTitolareCAT = new Map<Id,Id>();
    	for(User u:[select id, accountId, Z_CAT_Titolare__c from User 
    				where accountId in :mapCAT_PreFattCat.keySet() and isactive=true and Z_CAT_Titolare__c=true])
    		mapTitolareCAT.put(u.accountId,u.Id);
		
		Id ownerId;
		for(id catId: mapCAT_PreFattCat.keySet()){
			ownerId = mapTitolareCAT.get(catId);
			if(ownerId!=null)
				for(Z_FatturaMensileCAT__c fattMens: mapCAT_PreFattCat.get(catId))
					fattMens.Z_Titolare_CAT__c = ownerId;
			else
				for(Z_FatturaMensileCAT__c fattMens: mapCAT_PreFattCat.get(catId))
					fattMens.addError('Il CAT deve avere un titolare');
			
		} //for(id catId: mapCAT_PreFattCat.keySet())
	} //if(!mapCAT_PreFattCat.isEmpty())  		
	
}