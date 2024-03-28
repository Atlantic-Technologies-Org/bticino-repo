/**
*	Autore:			Andrea Borsani
*	Data creazione: 06/11/2014
*	Descrizione:	Trigger che gestisce tutti gli eventi sull'oggetto Z_OrdineServizio__c
*
**/
trigger OrdineServizio on Z_OrdineServizio__c (after delete, after insert, after undelete, 
												after update, before delete, before insert, before update) {

	boolean isBefore = trigger.isBefore,
			isAfter	 = trigger.isAfter,
			isInsert = trigger.isInsert,
			isUpdate = trigger.isUpdate;
	
	
	if(isBefore && (isInsert || isUpdate)){
		
		OrdineServizio.ValorizzaCampi(trigger.new, trigger.oldMap);
		
		//29/03/2016:ABorsani: aggiunto metodo
		OrdineServizio.generaImpianto(trigger.new, trigger.oldMap);
	}
	
	if(isBefore && isUpdate){
		
		OrdineServizio.controllaFattPagam(Trigger.new, Trigger.oldMap);
	}

	if (isAfter && (isInsert || isUpdate)) {
		
		// 19/10/2015 -RB: su inserimento e/o aggiornamento, se cambia cliente richiedente occorre recuperare condizioni pagamento esic via WS
		// 					trigger agisce solo se il cliente è cambiato
		//12/02/2016:ABorsani: spostata logica nella classe
		OrdineServizio.checkClienteFatt(Trigger.new, Trigger.oldMap);
	}
	// end
	
	/*
	if(isAfter && isUpdate) {

		OrdineServizio.controllaFattPagam(Trigger.new, Trigger.oldMap);
		
		//11/12/2015:ABorsani:aggiunto metodo
		OrdineServizio.checkMAV(Trigger.new, Trigger.oldMap);
		
	}
	*/
	
	if(isAfter && isUpdate) {
		
		OrdineServizio.richiediFatturazioneODS(Trigger.new, Trigger.oldMap);
		
	}
}