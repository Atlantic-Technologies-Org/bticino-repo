/**
*   Autore:         Andrea Borsani
*   Data creazione: 16/12/2015
*   Descrizione:    Classe che contiene web services
*
*   Modifica:
*       
**/
global class Contratto_Handler {

	webservice static String allegaContratto(Id contrId){
		
		String retVal;
			
		try{
			
			PageReference pdfPage = new PageReference('/apex/ContrattoUPSforAttachment?id='+contrId);
	        Blob pdfBlob = !Test.isRunningTest()? pdfPage.getContent(): Blob.valueOf('test');
	        
	        List<Contract> listContr = [select id,Name
	        							from Contract
	        							where id=:contrId];
	        
	        if(!listContr.isEmpty()){
	        	
	        	Attachment pdfFile = new Attachment(OwnerId = UserInfo.getUserId(),
												ParentId 	= contrId, 
												IsPrivate 	= false,
												Body 		= pdfBlob,
												Name 		= listContr[0].name + '.pdf');							  
	        							  
				insert pdfFile;
	        }
	        
		}catch(Exception e){
			retVal = e.getMessage();
		}
		return retVal;
	}
}