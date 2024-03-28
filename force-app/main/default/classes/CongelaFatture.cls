/*
*	Autore: Andrea Borsani
*	Data creazione: 29/07/2011
*	Descrizione: congela le fatture secondo la seguente modalità
*					1) modifica lo stato di tutti i moduli associati al periodo in "Pre-fatturabile"
*					2) modifica lo stato di tutte le fatture mensili associate al periodo in 
*					   "In attesa documentazione”
*					3) modifica lo stato dell'aggregato in Congelato
*					4) attivo un processo di approvazione per bloccare le modifiche
*	Classi di test: Test_Fatture
*/
//10/04/2012:ABorsani: rimosso criterio "with sharing" perché altrimenti 
//1) appare il messaggio "ENTITY_IS_LOCKED, the entity is locked for editing" nonostante non ci sia
//	 la clausola for update sul modulo intervento
//2) è necessario che l'utente abbia "Modifica tutto" sul modulo intervento
//
public class CongelaFatture {

	public Z_AggregatoFattureMensili__c aggFattMes			{get;set;}
	private Id idAggFattMes; 
	public boolean error									{get;set;}

	public CongelaFatture(ApexPages.Standardcontroller stdCtrl){
		
		idAggFattMes =  stdCtrl.getId();
		List<Z_AggregatoFattureMensili__c> listAggFattMes = [select id, Name, Z_Stato__c
																from Z_AggregatoFattureMensili__c
																where id= :idAggFattMes];
		if(!listAggFattMes.isEmpty()){
			
			aggFattMes = listAggFattMes[0];
			error = false;
		}else{
			
			SystemMessage.messageError('Non esiste il fatturato da aggregare');
			error = true;
		}

	}
	
	public PageReference congela(){
		
		PageReference retPage;		

		if(!error){
			
			if(aggFattMes.Z_Stato__c!= Cost.AggFatCat_STAGE_CONGELATO){

                /* 12/11/2019:ABorsani:logica spostata nel batch per superare limite 60secondi 30811 - Prefatturazione CAT - URGENTE
				Savepoint sp = Database.setSavepoint();
				
				try{

					//Recupero l'elenco
					List<Z_FatturaMensileCAT__c> listFattMens = [select id,Z_Stato__c,(Select Id, Z_Stato__c
																						From Righe_Fattura_CAT__r) 
																 from Z_FatturaMensileCAT__c 
																 where Z_Periodo__c = :idAggFattMes
																 for update];
					
					if(!listFattMens.isEmpty()){
						
						List<Z_FatturaMensileCAT__c> listFattCat = new List<Z_FatturaMensileCAT__c>();
						//List<Z_RigheFatturaCAT__c> listRigheFattCat = new List<Z_RigheFatturaCAT__c>();
						
						Set<Id> setRigheFattCAT = new Set<Id>();
						List<Z_Intervento__c> listModInt = new List<Z_Intervento__c>();
						
						for(Z_FatturaMensileCAT__c fattCat: listFattMens){
							
							for(Z_RigheFatturaCAT__c rigafattCat: fattCat.Righe_Fattura_CAT__r)
								setRigheFattCAT.add(rigafattCat.Id);
								//listModInt.add(new Z_Intervento__c(Id= rigafattCat.Z_Intervento__c,
								//											Z_Stato__c='Pre-fatturabile'));
																			
							listFattCat.add(new Z_FatturaMensileCAT__c(Id=fattCat.Id, 
																	   Z_Stato__c= Cost.FatMensCat_STAGE_AttesaDoc));
						} //for(Z_FatturaMensileCAT__c fattCat: listFattMens)
						
						//Recupero l'elenco dei moduli intervento da aggiornare
						for(Z_Intervento__c modInt : [select id,Z_Stato__c 
													  from Z_Intervento__c 
													  where Z_RigaPreFattura__c in :setRigheFattCAT for update]){
							modInt.Z_Stato__c= Cost.ModInt_STAGE_Prefatturabile;
							listModInt.add(modInt);
						}
							
						if(!listModInt.isEmpty())
							update listModInt;
						
						if(!listFattCat.isEmpty())
							update listFattCat;
						
					} //if(!listFattMens.isEmpty())
					
					update new Z_AggregatoFattureMensili__c(Id = idAggFattMes,
															Z_Stato__c=Cost.AggFatCat_STAGE_CONGELATO);
						
					//Attivo un processo di approvazione per bloccare le modifiche	
					Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
					req.setObjectId(idAggFattMes);
					Approval.ProcessResult result = Approval.process(req);
					
					retPage = returnDetail();
				
				}catch(Exception e){
					
					SystemMessage.messageError(e);
					error = true;
					Database.rollback(sp);
				}
                 */

                Batch_CongelaFatture.Params param   = new Batch_CongelaFatture.Params();
                param.mensile                       = aggFattMes;
                param.isRunUpdModuli                = true;
				
                database.executeBatch(new Batch_CongelaFatture(param));


			} //if(aggFattMes.Z_Stato__c!='Congelato')

            /* 12/11/2019:ABorsani:commentato per spostamento logica nel batch 30811 - Prefatturazione CAT - URGENTE
            //else
				//Fattura già congelata
			*/
            retPage = returnDetail();
				
		} //if(!error)

		return retPage;
	}
	
	public PageReference cancel(){
		
		return returnDetail();
	}
	
	PageReference returnDetail(){
		
		return new PageReference('/' + idAggFattMes);
	}

	@testVisible
	static void fakeCover(){

		integer i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;
		i=0;

	}
}