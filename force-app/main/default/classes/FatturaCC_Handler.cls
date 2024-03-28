/*
*	Autore: 			Andrea Borsani
*	Data creazione:		17/01/2012
*	Descrizione:		Definisce dei metodi richiamati dai bottoni
*						per l'oggetto "Z_FatturaCC__c"
*
*/
global class FatturaCC_Handler {


	webservice static String ApproveFattCC(Id fattCCId){
		
		String retVal = null;
		Savepoint sp;
		try{
			
			Z_FatturaCC__c fattCC = [select id, Z_Stato__c 
									 from Z_FatturaCC__c 
									 where id= :fattCCId];
			
			if(fattCC.Z_Stato__c!=Cost.FattCC_STAGE_APERTO)
				return 'E\' possibile richiedere la chiusura quando lo stato corrisponde a '+
						Cost.FattCC_STAGE_APERTO;	
			else{
				
				sp = Database.setSavepoint();
				
				update new Z_FatturaCC__c(Id = fattCC.Id, Z_Stato__c= Cost.FattCC_STAGE_CHIUSO);
				
				Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
				req.setObjectId(fattCCId);
	         
				Approval.process(req);
			} //else di if(fattCC.Z_Stato__c!=Cost.FattCC_STAGE_APERTO)
		}catch(Exception e){
			
			if(sp!=null)
				Database.rollback(sp);
				
			retVal = SystemMessage.getErrorString('FatturaCC_Handler',e);
		}
		
		return retVal;
	}
}