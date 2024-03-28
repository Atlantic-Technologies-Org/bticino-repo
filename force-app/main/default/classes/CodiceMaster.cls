/**
*	Autore:			Andrea Borsani
*	Data creazione: 08/07/2014
*	Descrizione:	Classe che contiene i metodi invocati dal trigger omonimo
*
**/
public class CodiceMaster {

	public static void calcolaPeso(List<Z_Codice_Master__c> listNew, Map<Id,Z_Codice_Master__c> mapOld){
	
		//Variabile usata per l'allineamento dei dati iniziale
		boolean isNew = (mapOld==null);
		
		Map<Id,Z_Codice_Master__c> mapCM = new Map<Id,Z_Codice_Master__c>();
		for(Z_Codice_Master__c cm: listNew)
			if(isNew || cm.Z_Importo_erogato__c!=mapOld.get(cm.Id).Z_Importo_erogato__c)
				mapCM.put(cm.Id, cm);
		
		if(!mapCM.isEmpty()){
		
			//Calcolo del valore erogato in rapporto al peso
			List<Z_Codici_Master_Trattative__c> listCMT = new List<Z_Codici_Master_Trattative__c>();
			decimal peso;
			for(Z_Codici_Master_Trattative__c cmt: [select id, Z_Peso__c, Z_Codice_Master__c
													from Z_Codici_Master_Trattative__c
													where Z_Codice_Master__c in :mapCM.keySet()]){
				
				peso	= cmt.Z_Peso__c!=null? cmt.Z_Peso__c: 0; 
				listCMT.add(new Z_Codici_Master_Trattative__c(Id=cmt.Id, 
												Z_ImportoOrdinePesato__c = mapCM.get(cmt.Z_Codice_Master__c).Z_Importo_erogato__c * peso /100));
			}
			
			if(!listCMT.isEmpty())
				update listCMT;
			
		} //if(!mapCM.isEmpty())
		
	}
	
}