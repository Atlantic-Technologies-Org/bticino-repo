/**
*	Autore: 		Andrea Borsani
*	Data creazione: 31/08/2011
*	Descrizione: 	blocca la cancellazione degli ordini quanto lo stato differisce da
*				 	Aperto e Rifiutato
*
*	Batch size:	 	200
**/

trigger Ordine_BD_BloccaCancellazione on Z_Ordine__c (before delete) {

	for(Z_Ordine__c ord: Trigger.old)
		//20/02/2012:ABorsani: consento la cancellazione degli ordini in Bozza
		if(ord.Z_Stato__c!= Cost.ORD_STAGE_BOZZA &&
		   ord.Z_Stato__c!= Cost.ORD_STAGE_APERTO && 
		   ord.Z_Stato__c!= Cost.ORD_STAGE_RIFIUTATO)
			ord.addError('E\' possibile rimuovere solamente gli ordini con stati corrispondenti a ['+
							Cost.ORD_STAGE_BOZZA+'] ,['+Cost.ORD_STAGE_APERTO+'] e ['+
							Cost.ORD_STAGE_RIFIUTATO+']');
				
}