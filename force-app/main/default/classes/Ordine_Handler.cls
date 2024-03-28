/**
*	Autore: 			Andrea Borsani
*	Data craezione: 	21/09/2011
*	Modifica:			
*	Descrizione:		Contiene i metodi richiamati dai bottoni sul layout
*
**/
global class Ordine_Handler {

	//Chiusura ordine di sostituzione anticipata
	webservice static String closeOrdineSostAnt(Id ordId){
		
		Z_Ordine__c ord = [select id,RecordType.Name,RecordType.DeveloperName, Z_Stato__c 
									 from Z_Ordine__c where id= :ordId for update];
		
		if(ord.Z_Stato__c== Cost.ORD_STAGE_CHIUSO)
			return 'L\'ordine risulta già chiuso';
		else
			//if(ord.Z_Stato__c!= Cost.ORD_STAGE_APPROV_CHIUD)
			//	return 'La chiusura dell\'ordine può avvenire solo dopo l\'approvazione del modulo intervento';
			//else
			//28/04/2014:ABorsani: aggiunto controllo di associazione sul modulo intervento
			if(ord.Z_Stato__c== Cost.ORD_STAGE_APPROV_REND){
			
				List<Z_Ordine__c> listOrd = [Select Z_ModuloIntervento__c, Z_ModuloIntervento__r.Name
													From Z_Ordine__c
													where id=:ord.Id];
				
				if(!listOrd.isEmpty() && listOrd[0].Z_ModuloIntervento__c!=null)
					return 'L\'ordine risulta associato a '+sObjectType.Z_Intervento__c.Fields.Name.getLabel()+
							' ['+listOrd[0].Z_ModuloIntervento__r.Name+
							'], pertanto la chiusura sara\' possibile a seguito dell\'approvazione del '+sObjectType.Z_Intervento__c.getLabel();									
				
			}
			
			if(ord.RecordType.DeveloperName != Cost.ORD_RtDevName_Sostituzione)
				return 'L\'ordine deve essere di tipo "'+ord.RecordType.Name+'"';	
			else
				try{
					update new Z_Ordine__c(Id = ord.Id,Z_Stato__c=Cost.ORD_STAGE_CHIUSO);
					return null;
				}catch(Exception e){
					return SystemMessage.getWellFormedMessage(e);
				}	
	}
	
	//Chiusura ordine di sostituzione anticipata
	webservice static String updateRifiutoDefinitivo(Id ordId){
		
		Z_Ordine__c ord = [select id,Z_Stato__c,Z_Rifiuto_Definitivo__c 
						   from Z_Ordine__c where id= :ordId for update];
		
		if(ord.Z_Stato__c!=Cost.ORD_STAGE_InAPPROVAZIONE)
			return 'L\'ordine deve essere nello stato "'+ Cost.ORD_STAGE_InAPPROVAZIONE+'"';
		else
			try{
				update new Z_Ordine__c(Id = ord.Id,Z_Rifiuto_Definitivo__c= !ord.Z_Rifiuto_Definitivo__c);
				return null;
			}catch(Exception e){
				return SystemMessage.getWellFormedMessage(e);
			}	
	}
	
	//Generazione DDT Sostituzione Anticipata
	webservice static List<String> createDDTSA(ID ordId){
		
		List<String> listRetVal = new List<String>();
		
		//25/09/2012:ABorsani: aggiunto campo Z_DataBollaCliente__c
		List<Z_Ordine__c> listOrd = [select id,Z_Stato__c, RecordType.Name, 
											RecordType.DeveloperName, Z_Rifiuto_Definitivo__c,
										    Z_DDT__c, Z_NumBollaCliente__c, Z_TicketBlu__c, Z_DataBollaCliente__c
								   from Z_Ordine__c 
								   where id= :ordId 
								   for update];
		
		if(listOrd.isEmpty()){
			listRetVal.add('Ordine cancellato: creare un nuovo ordine');
			return listRetVal;
		}
		else{
		
			Z_Ordine__c ord = listOrd[0];
			
			//Verifico le condizioni prima di generare le righe del ddt
			if(ord.RecordType.DeveloperName != Cost.ORD_RtDevName_Sostituzione)
				listRetVal.add('L\'ordine deve essere di tipo "'+Cost.DDT_Caus_ResoSA+'"');
			else
				if(ord.Z_Rifiuto_Definitivo__c)
					listRetVal.add('Ordine rifiutato definitivamente: creare un nuovo ordine');
				else
					//Condizione di errore:
					// 1: lo stato dell'ordine è diverso da quelli di approvazione
					//
					// 2: lo stato dell'ordine risulta fra quelli di appprovazione ma 
					//	  è già stato generato il DDT SA
					//				
					if( (ord.Z_Stato__c != Cost.ORD_STAGE_APPROV_REND && 
					     ord.Z_Stato__c != Cost.ORD_STAGE_APPROV_CHIUD) ||
					     
						((ord.Z_Stato__c == Cost.ORD_STAGE_APPROV_REND || 
						  ord.Z_Stato__c == Cost.ORD_STAGE_APPROV_CHIUD) && ord.Z_DDT__c!=null))
						listRetVal.add('L\'ordine deve trovarsi negli stati "'+ Cost.ORD_STAGE_APPROV_REND +
							   '" oppure "' + Cost.ORD_STAGE_APPROV_CHIUD +'" e NON è stato generato il relativo DDT SA.');

			if(!listRetVal.isEmpty())	//E' stata riscontrata una condizione NON valida
				return listRetVal;
			
			Savepoint sp;
			try{
				
				sp = Database.setSavepoint();
				
				//Identifico il tipo record "Sostituzione Anticipata"
				DDTCost__c ddtCs = DDTCost__c.getInstance();
				List<RecordType> listRT = [select id 
										   from RecordType
										   where developerName= :ddtCs.RT_SostAnt__c];	
				
				if(listRT.isEmpty())
					throw new myException('Non esiste il tipo record "'+ddtCs.RT_SostAnt__c+
										 '": contattare l\'amministratore di sistema');
				
				//Creo il DDT
				Z_DDT__c ddtSA = new Z_DDT__c(Z_Num_DDT__c 	= ord.Z_NumBollaCliente__c,
											  RecordTypeId 	= listRT[0].Id,
											  Z_Causale__c 	= Cost.DDT_Caus_ResoSA+ (ord.Z_TicketBlu__c?' - Ticket Blu':''),
											  //25/09/2012:ABorsani: la data dell'ordine SA viene replicata sul DDT SA
											  Z_Data__c		= ord.Z_DataBollaCliente__c);				
				insert ddtSA;
				
				List<Z_RigaDDT__c> listRigaDDT = new List<Z_RigaDDT__c>();
				
				Z_RigaDDT__c rigaDDT;
				//Recupero le righe dell'ordine per creare le righe del DDT
				for(Z_RigaOrdine__c rigaOrd: [select Id,Z_Quantita__c, Z_Smontato__c,Z_Prodotto__c
											  From Z_RigaOrdine__c
										      where Z_Ordine__c= :ord.Id]){
										      	
					//26/06/2012:ABorsani: considero il prodotto smontato anziché quello montato
					rigaDDT = new Z_RigaDDT__c(Z_NonReintegrabile__c 	= true,
												Z_Prodotto__c 			= rigaOrd.Z_Smontato__c,
												Z_Quantita__c 			= rigaOrd.Z_Quantita__c,
												Z_RigaOrdine__c 		= rigaOrd.Id,
												Z_DDT__c 				= ddtSA.Id,
												//18/09/2012:ABorsani:aggiunta mappatura sul campo univoco
												Z_IdUnivoco__c			= rigaOrd.Id
											  );
					
					listRigaDDT.add(rigaDDT);
									      	
				} //for(Z_RigaOrdine__c rigaOrd
				
				//Inserisco le righe del DDT
				if(!listRigaDDT.isEmpty())
					insert listRigaDDT;
				else
					throw new myException('Non è possibile creare il DDT in quanto l\'ordine'+
										 ' non possiede alcuna riga');
				
				update new Z_Ordine__c(id= ord.Id, Z_DDT__c = ddtSA.Id);

				listRetVal.add('');
				listRetVal.add(ddtSA.Id);
				
			}catch(Exception e){
			
				Database.rollback(sp);
				listRetVal.add(SystemMessage.getWellformedMessage(e));	
			}	
				   
			return listRetVal;
		} //if(listOrd.isEmpty())
	}
}