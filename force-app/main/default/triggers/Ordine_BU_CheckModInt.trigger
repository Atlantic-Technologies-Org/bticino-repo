/**
*	Autore:			Andrea Borsani
*	Data creazione: 02/09/2011
*	Data modifica:	-
*	Descrizione: 	impedisce che l'ordine sia associato/rimosso dal modulo quando lo stato
*				 	di questo sia diverso da Bozza, Aperto, Rifiutato e Chiuso  
*
*	Batch size: 	200
**/
trigger Ordine_BU_CheckModInt on Z_Ordine__c (before update) {

	Map<Id,Z_Ordine__c> mapOld = Trigger.oldMap;
	Map<Id,List<Z_Ordine__c>> mapModuloOrdini = new Map<Id,List<Z_Ordine__c>>();
	List<Z_Ordine__c> listOrdini;
	Id tmpModIntId;
	
	Utility__c ut = Utility__c.getInstance();
	RecordType rt = [SELECT Id FROM RecordType WHERE DeveloperName =: ut.RTSostAnticipata__c];
	
	for(Z_Ordine__c ord: Trigger.new)
		//Verifico se il buono sia stato associato o rimosso dal modulo
		if(ord.Z_ModuloIntervento__c!=mapOld.get(ord.Id).Z_ModuloIntervento__c && ord.RecordTypeId==rt.Id &&
		   ord.Z_ModuloIntervento__c==null){

				tmpModIntId = mapOld.get(ord.Id).Z_ModuloIntervento__c;
				if(!mapModuloOrdini.containsKey(tmpModIntId))
					mapModuloOrdini.put(tmpModIntId,new List<Z_Ordine__c>{ord});
				else
					mapModuloOrdini.get(tmpModIntId).add(ord);
			}
		
	if(!mapModuloOrdini.isEmpty()){
		Map<Id,Z_Intervento__c> mapModInt= new Map<Id,Z_Intervento__c>(
													[select id,Z_Stato__c 
													 from Z_Intervento__c
													 where id in:mapModuloOrdini.keySet()]);
		String tmpStato;
		for(Id modIntId: mapModuloOrdini.keySet() ){
			tmpStato = mapModInt.get(modIntId).Z_Stato__c;
			
			//Inibisco la modifica se il modulo si trova in determinati stati
			//22/05/2012:ABorsani: aggiunto controllo sullo stato "Chiuso" 
			if(tmpStato!=Cost.ModInt_STAGE_BOZZA && 
			   tmpStato<>Cost.ModInt_STAGE_APERTO && 
			   tmpStato<>Cost.ModInt_STAGE_RIFIUTATO &&
			   tmpStato<>Cost.ModInt_STAGE_CHIUSO)
						for(Z_Ordine__c ord: mapModuloOrdini.get(modIntId))
							ord.addError('Operazione NON ammessa perché l\'ordine si trova nello stato ['+tmpStato+']');
		}
	}
}