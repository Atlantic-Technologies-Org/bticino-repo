/**
*	Autore:			RB
*	Data creazione: 10/11/2015
*	Descrizione:	Classe che contiene i metodi inovcati dal trigger omonimo
*
**/
public class CodiceFatturazione {
	
	public static void selectCodiceFatturazione(List<Z_CodiceFatturazione__c> selectedCfList, Map<Id, Z_CodiceFatturazione__c> newMap) {
		Set<Id> odsIds = new Set<Id>();
		for (Z_CodiceFatturazione__c cf: selectedCfList) {
			odsIds.add(cf.Z_OrdineServizio__c);
		}
		
		List<Z_OrdineServizio__c> odsList = [
			SELECT Z_CodiceFatturazione__c, Z_Condizioni_di_Pagamento__c,
				(select Z_CodiceDestinazione__c FROM Codici_di_Fatturazione__r where Z_Selezionato__c = true)
			FROM Z_OrdineServizio__c
			WHERE Id IN :odsIds
		];
		
		for (Z_OrdineServizio__c ods: odsList) {
			// ci sarà un solo cf selezionato per ods (vedi before save)
			ods.Z_CodiceFatturazione__c = ods.Codici_di_Fatturazione__r[0].Z_CodiceDestinazione__c;
		}
		update odsList;
	}
	
	public static void checkSelection(List<Z_CodiceFatturazione__c> deselectedList) {
		Set<Id> odsIds = new Set<Id>();
		for (Z_CodiceFatturazione__c cf: deselectedList) {
			odsIds.add(cf.Z_OrdineServizio__c);
		}

		List<Z_OrdineServizio__c> odsList = [
			SELECT Z_CodiceFatturazione__c, Z_Condizioni_di_Pagamento__c,
				(select Z_CodiceDestinazione__c FROM Codici_di_Fatturazione__r where Z_Selezionato__c = true)
			FROM Z_OrdineServizio__c
			WHERE Id IN :odsIds
		];

		// elabora ogni ods e verifica se c'è almeno un cf selezionato
		List<Z_OrdineServizio__c> mod = new List<Z_OrdineServizio__c>();
		for (Z_OrdineServizio__c ods: odsList) {
			System.debug('-RB: ods = ' + ods);
			if (ods.Codici_di_Fatturazione__r.isEmpty()) {
				ods.Z_CodiceFatturazione__c = null;
				mod.add(ods);
			}
		}
		
		if (!mod.isEmpty()) {
			update mod;
		}
	}
	
	public static void deselectOthers(List<Z_CodiceFatturazione__c> selectedList) {
		Set<Id> odsIds = new Set<Id>();
		Map<Id, Id> selectedMap = new Map<Id, Id>(); // per ogni ods traccio id del cf selezionato
		for (Z_CodiceFatturazione__c cf: selectedList) {
			odsIds.add(cf.Z_OrdineServizio__c);
			if (selectedMap.get(cf.Z_OrdineServizio__c) == null)
				selectedMap.put(cf.Z_OrdineServizio__c, cf.Id);
		}
		
		// carica ods completi di tutti i CF
		List<Z_OrdineServizio__c> odsList = [
			SELECT Z_CodiceFatturazione__c, Z_Condizioni_di_Pagamento__c,
				(select Z_CodiceDestinazione__c, Z_Selezionato__c FROM Codici_di_Fatturazione__r)
			FROM Z_OrdineServizio__c
			WHERE Id IN :odsIds
		];
		
		// elabora ogni ods e deseleziona cf che non è nella mappa dei selezionati
		List<Z_CodiceFatturazione__c> deselectedList = new List<Z_CodiceFatturazione__c>();
		for (Z_OrdineServizio__c ods: odsList) {
			for (Z_CodiceFatturazione__c cf: ods.Codici_di_Fatturazione__r) {
				if (cf.Id != selectedMap.get(ods.Id)) {
					if (cf.Z_Selezionato__c) {
						cf.Z_Selezionato__c = false;
						deselectedList.add(cf);
					}
				}
			}
		}
		
		update deselectedList; // fa passare lo stato da selezionato a non-selezionato -> il trigger after update non interviene
	}
}