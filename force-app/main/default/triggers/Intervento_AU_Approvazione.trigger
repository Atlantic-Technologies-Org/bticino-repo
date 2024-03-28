/*
*	Autore:			Andrea Borsani
*	Data creazione:	22/05/2012
*	Descrizione:	In caso di approvazione del modulo, gli eventuali ordini
*					di sostituzione anticipata dovranno passare nello stato
*					"Approvato da chiudere"
*
*	Batch size:		200 record
*
*/
trigger Intervento_AU_Approvazione on Z_Intervento__c (after update) {

	//Recupero il tipo record di sotituzione anticipata
	boolean error = false;
	Utility__c utCS = Utility__c.getInstance();
	if(utCS==null || utCS.RTSostAnticipata__c==null)
		throw new MyException('Non è stata specificata sull\'impostazione personalizzata '+
							 ' il nome univoco del tipo record degli ordini di sostituzione anticipata.'+
							 'Contattare immediatamente l\'amministratore di sistema.');
	
	List<RecordType> listRTSostAnt= [select id 
								    from RecordType
						    		where developerName= :utCS.RTSostAnticipata__c];
	Id recTypeId;					    		
	if(listRTSostAnt.isEmpty())
		throw new MyException('Non esiste il tipo record "'+utCS.RTSostAnticipata__c+
					'". Contattare immediatamente l\'amministratore di sistema.');	
	else
		recTypeId = listRTSostAnt[0].Id;

	Map<Id,Z_Intervento__c> mapOld = Trigger.oldMap;
	Map<Id,Z_Intervento__c> mapNew = Trigger.newMap;
	
	Set<Id> setModInt = new Set<Id>();
	    		
	//Verifico l'approvazione dei moduli intervento
	for(Z_Intervento__c modInt: Trigger.new)
		
		if( (modInt.Z_Stato__c == Cost.ModInt_STAGE_APPROVATO ||
		     modInt.Z_Stato__c == Cost.ModInt_STAGE_CHIUSO_FG) &&
		     modInt.Z_Stato__c!= mapOld.get(modInt.Id).Z_Stato__c
		   )
			setModInt.add(modInt.Id);	
	
	if(!setModInt.isEmpty()){
		
		Map<Id, List<Z_Ordine__c>> mapModIntOrd = new Map<Id, List<Z_Ordine__c>>();
		//Recupero gli eventuali ordini associati al modulo intervento
		for(Z_Intervento__c  modInt :[select id, (select id,RecordTypeId
									 			  from Ordini__r
									 			 ) 
									 from Z_Intervento__c
									 where id in :setModInt])
			for(Z_Ordine__c ord: modInt.Ordini__r)
				if(ord.RecordTypeId == recTypeId){
				
					if(!mapModIntOrd.containsKey(modInt.Id))
						mapModIntOrd.put(modInt.Id, new List<Z_Ordine__c>{
										new Z_Ordine__c(Id= ord.Id,Z_Stato__c=Cost.ORD_STAGE_APPROV_CHIUD)});
					else
						mapModIntOrd.get(modInt.Id).add(new Z_Ordine__c(Id= ord.Id,
																Z_Stato__c=Cost.ORD_STAGE_APPROV_CHIUD));
				}else{
					
					//Caso rarissimo: sul modulo intervento è stato associato per errore
					// un ordine con tipo record diverso da sostituzione anticipata 
					mapNew.get(modInt.Id).addError('Il modulo intervento risulta associato a un ordine '+
													' diverso da "'+utCS.RTSostAnticipata__c+'"');
					mapModIntOrd.remove(modInt.Id);
					break;
				} //else di if(ord.RecordTypeId == recTypeId)
		
			if(!mapModIntOrd.isEmpty()){
				//Aggiorno gli ordini
				List<Z_Ordine__c> listOrd = new List<Z_Ordine__c>();
				for(List<Z_Ordine__c> tmpListOrd: mapModIntOrd.values() )
					listOrd.addAll(tmpListOrd);
				
				update listOrd;
			} //if(!mapModIntOrd.isEmpty())
	} //if(!setModInt.isEmpty())
	
}