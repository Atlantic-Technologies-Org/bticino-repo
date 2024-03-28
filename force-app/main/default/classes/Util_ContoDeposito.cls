/**
*	Autore:			Andrea Borsani
*	Data creazione: 25/01/2017
*	Descrizione:	contiene metodi di utilità per il conto deposito
*
**/
public class Util_ContoDeposito {
    
    public static Map<Id,Z_ContoDeposito__c> retrieveContoDep(Id catId, Set<Id> setProdId){
    	
    	//25/01/2017:ABorsani:aggiunto per estrazione conto deposito solo per i prodotti selezionati in ricerca
		Map<Id,Z_ContoDeposito__c> mapCD = new Map<Id,Z_ContoDeposito__c>();
    	
    	for(Z_ContoDeposito__c cd: [SELECT Id, Z_Prodotto__c, Z_Prodotto__r.Name, Z_Prodotto__r.ProductCode, Z_Disponibilita__c,
    										Z_Impegnato__c, Z_Quantita__c 
										FROM Z_ContoDeposito__c 
										WHERE Z_CAT__c =:catId and
												Z_Prodotto__c in :setProdId])
			mapCD.put(cd.Z_Prodotto__c, cd);
    	
    	return mapCD;
    }
}