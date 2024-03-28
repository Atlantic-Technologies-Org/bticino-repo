/**
*	Autore:			RB
*	Data creazione: 10/11/2015
*	Descrizione:	Trigger che gestisce tutti gli eventi sull'oggetto Z_CodiceFatturazione__c
*
**/
trigger CodiceFatturazione on Z_CodiceFatturazione__c (before update, after update, after delete) {

	if (Trigger.isAfter && Trigger.isUpdate) {
		List<Z_CodiceFatturazione__c> selectedList = new List<Z_CodiceFatturazione__c>();
		List<Z_CodiceFatturazione__c> unselectedList = new List<Z_CodiceFatturazione__c>();
		for (Z_CodiceFatturazione__c f: Trigger.new) {
			// è stato selezionato un codice di fatturazione --> aggiorna ods
			if (f.Z_Selezionato__c && !Trigger.oldMap.get(f.Id).Z_Selezionato__c) {
				System.debug('-RB: SELEZIONO');
				selectedList.add(f);
			// è stato deselezionato un codice di fatturazione --> verifica selezione
			} else if (!f.Z_Selezionato__c && Trigger.oldMap.get(f.Id).Z_Selezionato__c) {
				System.debug('-RB: DESELEZIONO');
				unselectedList.add(f);
			}
		}
		
		if (!selectedList.isEmpty()) {
			CodiceFatturazione.selectCodiceFatturazione(selectedList, Trigger.newMap);
		}
		
		if (!unselectedList.isEmpty()) {
			CodiceFatturazione.checkSelection(unselectedList);
		}
	}
	
	if (Trigger.isBefore && Trigger.isUpdate) {
		// sta per essere selezionato un codice di fatturazione --> deseleziona tutti gli altri
		List<Z_CodiceFatturazione__c> mod = new List<Z_CodiceFatturazione__c>();
		for (Z_CodiceFatturazione__c f: Trigger.new) {
			if  (f.Z_Selezionato__c && !Trigger.oldMap.get(f.Id).Z_Selezionato__c) {
				// deselect others
				mod.add(f);
			}
		}
		CodiceFatturazione.deselectOthers(mod);
	}
	
	if (Trigger.isAfter && Trigger.isDelete) {
		List<Z_CodiceFatturazione__c> del = new List<Z_CodiceFatturazione__c>();
		for (Z_CodiceFatturazione__c f: Trigger.old) {
			if (f.Z_Selezionato__c) {
				del.add(f);
			}
		}
		if (!del.isEmpty())
			CodiceFatturazione.checkSelection(del);
	}
}