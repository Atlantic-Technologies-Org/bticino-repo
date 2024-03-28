/**
*
* Autore:       	Andrea Borsani
* Data creazione:   31/08/2011
* Descrizione:  	Copia sul record rispettivo di Z_RigheFatturaCAT__c il valore della spesa
*
* Batch size:	200 record
*     
**/
trigger Intervento_AU_CopiaSpese on Z_Intervento__c (after update) {

	Map<String,Z_Intervento__c> mapImport = new Map<String,Z_Intervento__c>();
	
	for (Z_Intervento__c modInt :Trigger.new)
		mapImport.put(modInt.Z_RigaPreFattura__c, modInt);

	List<Z_RigheFatturaCAT__c> righeToUpdate = [SELECT Id, Z_Spesa__c FROM Z_RigheFatturaCAT__c WHERE Id IN :mapImport.keySet()];
	for (Z_RigheFatturaCAT__c rigaFatt :righeToUpdate)
		rigaFatt.Z_Spesa__c = mapImport.get(rigaFatt.Id).Z_Spese__c;
	 
	update righeToUpdate;
}