public with sharing class BS_GestioneGruppoPreventivoController {
	@AuraEnabled
    public static List<Z_Gruppo_offerta__c> getGruppiPreventivo(Id recordId) {

		List<Z_Gruppo_offerta__c> gruppiOffertaList = [SELECT Id, Name, Z_Descrizione__c FROM Z_Gruppo_offerta__c WHERE Z_Offerta__c = :recordId ORDER BY Name ASC];

		return gruppiOffertaList;

	}
}