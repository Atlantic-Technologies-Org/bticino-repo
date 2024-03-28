/**
*
* Autore:       Carmine Barbuto
* Data:         18/07/2011
* Descrizione:  Classe per gestire l'aggiornamento dell'importo
*				sulle righe fattura corrispondenti, quando questo
*				viene modificato sui moduli intervento.
*
* Batch size:	200 record
*     
**/
trigger Intervento_AU_ImportoFattura on Z_Intervento__c (after update) {
	
	List<Z_Intervento__c> moduli = Trigger.new;
	Map<String,Z_Intervento__c> mapImport = new Map<String,Z_Intervento__c>();
	
	List<String> righeIDs = new List<String>();
	for (Z_Intervento__c curr :moduli) {
		mapImport.put(curr.Z_RigaPreFattura__c, curr);
	}
	List<Z_RigheFatturaCAT__c> righeToUpdate = [SELECT Id, Z_TotaleInterventi__c FROM Z_RigheFatturaCAT__c WHERE Id IN :mapImport.keySet()];
	for (Z_RigheFatturaCAT__c curr :righeToUpdate) {
		curr.Z_TotaleInterventi__c = mapImport.get(curr.Id).Z_Importo__c;
	}
	
	update righeToUpdate;
}