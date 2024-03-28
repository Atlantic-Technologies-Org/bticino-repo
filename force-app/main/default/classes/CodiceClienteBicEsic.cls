/**
*	Autore:			Andrea Borsani
*	Data creazione: 12/06/2017
*	Descrizione:	Contiene i metodi richiamati dal trigger omonimo
*	 			
**/
public class CodiceClienteBicEsic {
    
    public static String codOggName = sObjectType.Z_Codice_Cliente_Bic_Esic__c.getName();
    
    public static void initCodiceCortesia(List<Z_Codice_Cliente_Bic_Esic__c> listNew, Map<Id, Z_Codice_Cliente_Bic_Esic__c> mapOld){
    
    	Map<Id, Z_Codice_Cliente_Bic_Esic__c> mapNew = new Map<Id, Z_Codice_Cliente_Bic_Esic__c>(listNew);
    
    	List<Z_Codice_Cliente_Bic_Esic__c> listCCBE = new List<Z_Codice_Cliente_Bic_Esic__c>();
    
    	for(Z_Codice_Cliente_Bic_Esic__c ccbe: listNew)
    		//Solo se il codice cortesia è vuoto, allora deve essere generato
    		if(String.isBlank(ccbe.Z_CodiceCortesia__c))// && (isInsert || ccbe.Z_CodiceCortesia__c!= mapOld.get(ccbe.Id).Z_CodiceCortesia__c))
    			listCCBE.add(new Z_Codice_Cliente_Bic_Esic__c(Id=ccbe.Id));
    		
    	if(!listCCBE.isEmpty()){
    		
    		Z_Codice_Oggetto__c co = [select Id, Z_Ultimo_Utilizzato__c
    									from Z_Codice_Oggetto__c
    									where Z_Oggetto__c = :codOggName
    									limit 1
    									for update];
    									
	        decimal lastUsedCount = Util_Decimal.getFieldValue(co.Z_Ultimo_Utilizzato__c);
			
			boolean isAllSuccess = false;
			boolean isAllOk;
			
			for(Z_Codice_Cliente_Bic_Esic__c ccbe: listCCBE){
				
	        	// Aumento di uno il valore 
	        	lastUsedCount++;
	        	
	        	ccbe.Z_CodiceCortesia__c = ''+lastUsedCount;
	        	
			} //for(Z_Codice_Cliente_Bic_Esic__c ccbe
		
			while(!isAllSuccess){
				
				isAllOk = true;
				integer i=0;
				
				for(Database.SaveResult sr: Database.update(listCCBE, false)){
					
					if(!sr.isSuccess()){
						
						for(Database.Error err: sr.getErrors())
							if(err.getStatusCode()==StatusCode.DUPLICATE_VALUE){
								lastUsedCount++;
								listCCBE[i].Z_CodiceCortesia__c = ''+lastUsedCount;
								isAllOk = false;		
							}else
								mapNew.get(listCCBE[i].Id).addError(err.getMessage());
					}
					
					i++;
				}
					
				isAllSuccess = isAllOk;
			}
	
	        // Aggiorno l'ultimo valore utilizzato in Z_Codice_Oggetto__c
	        co.Z_Ultimo_Utilizzato__c = lastUsedCount;
	        update co;
	        
    	} //if(!listCCBE.isEmpty())
    }
    
}