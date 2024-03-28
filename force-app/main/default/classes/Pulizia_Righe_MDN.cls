/**
* Emanuele Martini
* Data: 2 Marzo 2009 
**/

public class Pulizia_Righe_MDN{

	String idTrattativa;
		
	public Pulizia_Righe_MDN(String idTrattativa){
		this.idTrattativa = idTrattativa;
	}
	
	public List<Z_Righe_MDN__c> loadRigheList(String tipoProdotto){
		return [SELECT Trattativa__c, Z_Squadra__c, Z_Sottogruppo__c, Z_RecordType_prodotto__c, Z_Prodotto__c, Z_Macrofamiglia__c, Z_Gruppo__c, Z_Codice_prodotto__c, Name, Id FROM Z_Righe_MDN__c WHERE Trattativa__c =:idTrattativa AND Z_RecordType_prodotto__c=:tipoProdotto];
	}
	
	public Map<Id,Z_Righe_MDN__c> loadRigheMap(List<Z_Righe_MDN__c> lista){
		Map<Id,Z_Righe_MDN__c> mappa = new Map<Id,Z_Righe_MDN__c>();
		for(Z_Righe_MDN__c curr: lista){
			mappa.put(curr.Z_Prodotto__c, curr);
		}
		return mappa;
	}
}