/*
	Autore: Andrea Borsani
	Data creazione: 27/07/2011
	Descrizione: Alla chiusura del DDT, sui moduli intervento presenti sulle righe DDT
				 viene valorizzato il riferimento al DDT
*/
trigger DDT_AU_AggiornaModuloIntervento on Z_DDT__c (after update) {

	Id currDDT = null;
	Map<Id,Z_DDT__c> mapOld = Trigger.oldMap;
	boolean error = false;
	
	for(Z_DDT__c ddt: Trigger.new)
		if(ddt.Z_Stato__c == Cost.DDT_STAGE_Chiuso && ddt.Z_Stato__c!= mapOld.get(ddt.id).Z_Stato__c)
			if(currDDT==null)
				currDDT = ddt.id;
			else
			{
				error = true;
				break;
			}
	system.debug('/////1 currDDT:  '+ currDDT);		
	system.debug('/////1 error:  '+ error);		
	if(!error)
	{
		if(currDDT!=null)
		{
			//Recupero i moduli intervento associati alle righe del DDT
			system.debug('///// currDDT:  '+ currDDT);
			List<AggregateResult> listAR=[Select Z_ModuloIntervento__c idModInterv
											From Z_RigaDDT__c
										  where Z_DDT__c = :currDDT
										  Group by Z_ModuloIntervento__c];

			if(!listAR.isEmpty())
			{
				Id tmpInt;
				List<Z_Intervento__c> listInt = new List<Z_Intervento__c>();
				
				for(AggregateResult ar: listAR)
				{
					tmpInt = (Id)ar.get('idModInterv');
					if(tmpInt!=null)
						listInt.add(new Z_Intervento__c(Id=tmpInt, Z_DDT__c= currDDT));
				}  //for(AggregateResult ar: listAR)
				
				if(!listInt.isEmpty())
					update listInt;
				
			} //if(!listAR.isEmpty())
		} //if(currDDT!=null)
	} //if(!error)
	else
		for(Z_DDT__c ddt: Trigger.new)
			ddt.AddError('L\'operazione di chiusura deve avvenire su un solo DDT alla volta.');
		
}