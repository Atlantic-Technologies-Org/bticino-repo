/**
*
* 	Autore:       Andrea Borsani
* 	Data:         07/09/2011
* 	Descrizione:  Decrementa le quantità degli articoli dal conto deposito ed avvia un processo di
*					approvazione fittizio per impedire modifiche degli utenti NON amministratori 
*         
*	Modifica: 	  26/03/2013:ABorsani: aggiunta logica per DDT SA per obbligatorietà campo "Destinazione"
*				  28/04/2015:ABorsani: gestion chiusura DDT per Mixnet
*
**/
global class DDT_Handler {
	
	webservice static String closeDDT(Id ddtId){
		
		String retVal;
		Savepoint sp;
		boolean isOK = true;
		
		try{
			Z_DDT__C ddt = [select id,Z_CAT__c,Z_Stato__c, RecordType.DeveloperName, Z_Destinazione__c 
							from Z_DDT__c 
							where id = :ddtId for update];
			
			if(ddt.Z_Stato__c== Cost.DDT_STAGE_CHIUSO)
				retVal = 'DDT risulta già chiuso';
			else{
				
				sp = Database.setSavepoint();
				
				DDTCost__c ddtCS = DDTCost__c.getInstance();
				
				//Verifico che il tipo del DDT sia "modulo Intervento" 
				//28/04/2015:ABorsani: aggiunto filtro per Mixnet
				if(ddt.RecordType.DeveloperName == ddtCS.RT_ModInt__c || ddt.RecordType.DeveloperName == ddtCS.RT_UPS__c){
					
					Map<Id,Double> mapProdQta = new Map<Id,Double>();
				
					//Decremento qta sul conto deposito
					for(AggregateResult ar:[select Z_Prodotto__c prod, sum(Z_Quantita__c)qta
										  from Z_RigaDDT__c 
										  where Z_DDT__c = :ddt.Id
										  group by Z_Prodotto__c])
						mapProdQta.put((Id)ar.get('prod'),(Double)ar.get('qta'));
	
					Map<Id,Z_ContoDeposito__c> mapProdCD = new Map<Id, Z_ContoDeposito__c>();
					for(Z_ContoDeposito__c cd :  [select id,Z_Prodotto__c,Z_Quantita__c,Z_Impegnato__c 
												  from Z_ContoDeposito__c 
												  where Z_CAT__c = :ddt.Z_CAT__c and Z_Prodotto__c in :MapProdQta.keySet()
												  for update])
						mapProdCD.put(cd.Z_Prodotto__c,cd);
					
					Z_ContoDeposito__c tmpCD;
					List<Z_ContoDeposito__c> listCDToUpd = new List<Z_ContoDeposito__c>();						   
					for(Id prodId : mapProdQta.keySet())
						if(mapProdCD.containsKey(prodId)){
							tmpCD = mapProdCD.get(prodId);
							//Decremento qta e impegnato
							tmpCD.Z_Impegnato__c -= mapProdQta.get(prodId); 
							tmpCD.Z_Quantita__c -= mapProdQta.get(prodId);	
							listCDToUpd.add(tmpCD);
						}
						
					if(!listCDToUpd.isEmpty())
						update listCDToUpd;
					
				} // if(ddt.RecordType.DeveloperName == ddtCS.RT_ModInt__c)
				else
					//26/03/2013:ABorsani: aggiunta logica 
					if(ddt.RecordType.DeveloperName == ddtCS.RT_SostAnt__c){
						
						//DDT di sostituzione anticipata
						if(ddt.Z_Destinazione__c==null || ddt.Z_Destinazione__c==''){
							isOK = false;
							retVal = 'Il campo '+sObjectType.Z_DDT__c.Fields.Z_Destinazione__c.getLabel()+
									' e\' obbligatorio per la chiusura del DDT';
						}
					}
					
				if(isOk){
					
					//Avvio il processo di approvazione
					Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
					req.setObjectId(ddt.Id);
					Approval.ProcessResult result = Approval.process(req);
				}
				
			} //else di if(ddt.Z_Stato__c== Cost.DDT_STAGE_CHIUSO)	
		}catch(Exception e){
			
			if(sp!=null)
				Database.rollback(sp);
				
			retVal = SystemMessage.getErrorString('DDT_Handler',e);
		}
		
		return retVal;
	}
	
	//29/07/2015:SAnastasi: PPM Luglio 2015 - ticket 82369
	webservice static String RicevutoMateriale(List<Id> ddtIDs){

		String retVal;

		if (!ddtIDs.isEmpty()) {
			List<Z_DDT__c> ddt2upd = new List<Z_DDT__c>();

			for (Z_DDT__c ddt: [SELECT Id, Z_Ricevuto_materiale__c, Z_TipoDDT__c, Z_Stato__c
								  FROM Z_DDT__c
								 WHERE Id IN :ddtIDs
								   AND Z_TipoDDT__c =: Cost.DDT_TIPO_UPS 
								   AND Z_Stato__c IN (:Cost.DDT_STAGE_APERTO, :Cost.DDT_STAGE_CHIUSO)
						    FOR UPDATE]) {			   	
				ddt2upd.add(new Z_DDT__c(Id = ddt.Id, Z_Ricevuto_materiale__c = true));								  	
			}
		
			if (!ddt2upd.isEmpty()) {
				if (ddt2upd.size() < 1000) {
					update ddt2upd;
				} else {
					retVal = 'Non e\' possibile selezionare piu\' 1000 DDT alla volta.';
				}
			} else {
				retVal = 'Nessun DDT selezionato e\' di tipo ' + Cost.DDT_TIPO_UPS + ' e si trova nello stato [' + Cost.DDT_STAGE_APERTO + '] o nello stato [' + Cost.DDT_STAGE_CHIUSO + '].'; 
			}
		}
		
		return retVal;
	}
	//
}