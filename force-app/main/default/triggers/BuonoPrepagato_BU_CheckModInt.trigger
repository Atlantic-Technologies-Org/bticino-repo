/**
*	Autore:			Andrea Borsani
*	Data creazione: 02/09/2011
*	Data modifica:	-
*	Descrizione: 	impedisce che il buono sia associato/rimosso dal modulo quando lo stato
*				 	di questo sia diverso da Bozza, Aperto e Rifiutato 
*
*	Batch size: 	200
**/
trigger BuonoPrepagato_BU_CheckModInt on Z_BuonoPrepagato__c (before update) {

	Map<Id,Z_BuonoPrepagato__c> mapOld = Trigger.oldMap;
	Map<Id,List<Z_BuonoPrepagato__c>> mapModuloBuoni = new Map<Id,List<Z_BuonoPrepagato__c>>();
	List<Z_BuonoPrepagato__c> listBuoni;
	Id tmpModInt;
	
	for(Z_BuonoPrepagato__c bp: Trigger.new)
		//Verifico se il buono sia stato associato o rimosso dal modulo
		if(bp.Z_ModuloIntervento__c!=mapOld.get(bp.Id).Z_ModuloIntervento__c){
			if(bp.Z_ModuloIntervento__c==null){
				//Rimosso
				tmpModInt = mapOld.get(bp.Id).Z_ModuloIntervento__c;
				if(!mapModuloBuoni.containsKey(tmpModInt))
					mapModuloBuoni.put(tmpModInt,new List<Z_BuonoPrepagato__c>{bp});
				else{
					listBuoni = mapModuloBuoni.get(tmpModInt);
					mapModuloBuoni.put(tmpModInt,new List<Z_BuonoPrepagato__c>{bp});
				}	
			}
			//else //Associato
			//	if(!mapModuloBuoni.containsKey(bp.Z_ModuloIntervento__c))
			//		mapModuloBuoni.put(bp.Z_ModuloIntervento__c,new List<Z_BuonoPrepagato__c>{bp});
			//	else{
			//		listBuoni = mapModuloBuoni.get(bp.Z_ModuloIntervento__c);
			//		mapModuloBuoni.put(tmpModInt,new List<Z_BuonoPrepagato__c>{bp});
			//	}
			
		} //if(bp.Z_ModuloIntervento__c!=mapOld.get(bp.Id).Z_ModuloIntervento__c){
		
	if(!mapModuloBuoni.isEmpty()){
		Map<Id,Z_Intervento__c> mapModInt= new Map<Id,Z_Intervento__c>(
													[select id,Z_Stato__c 
													 from Z_Intervento__c
													 where id in:mapModuloBuoni.keySet()]);
		String tmpStato;
		for(Id modIntId: mapModuloBuoni.keySet() ){
			tmpStato = mapModInt.get(modIntId).Z_Stato__c;
			//Inibisco la modifica se il modulo si trova in determinati stati 
			if(tmpStato!=Cost.ModInt_STAGE_BOZZA && tmpStato<>Cost.ModInt_STAGE_APERTO 
					&& tmpStato<>Cost.ModInt_STAGE_RIFIUTATO)
						for(Z_BuonoPrepagato__c bp: mapModuloBuoni.get(modIntId))
							bp.addError('Operazione NON ammessa perché il modulo intervento si trova nello stato ['+tmpStato+']');
		}
	}

}