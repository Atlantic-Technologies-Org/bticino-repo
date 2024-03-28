/**
*   Autore:         Andrea Borsani
*   Data creazione: 27/01/2015
*   Descrizione:    Contiene le logiche invocate dal trigger omonimo
*
*	Classi di test:	Test_InterventoNew
*
**/
public class Intervento {

	//07/06/2016:ABorsani:blocco il metodo
	public static boolean runAggiornaCampi = false;

    public static void AggiornaCampi(List<Z_Intervento__c> listNew, Map<Id,Z_Intervento__c> mapOld){
        
        Z_Intervento__c oldModInt;
        boolean isInsert = (mapOld==null);

        //Mappa ticket-intervento
        Map<Id,Id> mapTicketInt     = new Map<Id,Id>();
        //Mappa ODS intervento
        Map<Id,Id> mapODSInt        = new Map<Id,Id>();
        //09-04-2015:sanastasi:add
        //Mappa Intervento ODS
        Map<Id,Id> mapIntODS        = new Map<Id,Id>();
        //09-04-2015:sanastasi:add:end

        List<Z_Intervento__c> listModIntUpd = new List<Z_Intervento__c>();

        for(Z_Intervento__c modInt: listNew)
            if(modInt.Z_Tipo_Intervento__c == Cost.MODINT_TIPO_UPS || modInt.Z_Tipo_Intervento__c == Cost.MODINT_TIPO_UpsPrim)
            {   //16/05/2016 - Rotatori - Aggiunta Logica UPS Primetech
                
                oldModInt = (!isInsert? mapOld.get(modInt.Id):null);
                
                if((!isInsert && ((modInt.Z_Ticket__c!=oldModInt.Z_Ticket__c) ||
                                   (modInt.Z_OrdineServizioID__c!=oldModInt.Z_OrdineServizioID__c)
                                  )) || isInsert
                   ){
                    
                    if(!isInsert)
                    	system.debug('$$$ modInt.Z_OrdineServizioID__c '+modInt.Z_OrdineServizioID__c+
                    				' - oldModInt.Z_OrdineServizioID__c '+oldModInt.Z_OrdineServizioID__c);
                    
                    if(modInt.Z_Ticket__c==null && modInt.Z_OrdineServizioID__c==null)
                        listModIntUpd.add(new Z_Intervento__c(Id= modInt.Id,
                                                Z_Num_Intervento_Man__c = modInt.Name));
                                    
                    else
                        if(modInt.Z_OrdineServizioID__c!=null){
                            //Può esserci un solo ODS legato allo stesso intervento, per via del campo univoco Z_Num_Intervento_Man__c
                            //09-04-2015:sanastasi:add
                            mapIntODS.put(modInt.Id, modInt.Z_OrdineServizioID__c);
                            //09-04-2015:sanastasi:add:end
                        }else
                            if(modInt.Z_Ticket__c!=null)
                            
                                //Può esserci un solo ticket legato allo stesso intervento, per via del campo univoco Z_Num_Intervento_Man__c
                                mapTicketInt.put(modInt.Z_Ticket__c, modInt.Id);
                                
                } //if((!isInsert && 
            } //if(modInt.Z_Tipo_Intervento__c == 'UPS')
        
        //Valorizzazione Numero Intervento per interventi legati a ODS
        
        //09-04-2015:sanastasi:add
        //Mappa odsID -> intIds
        Map<id,List<id>> mapOds2Int = new Map<id,List<id>>();
        if (!mapIntODS.isEmpty()) {
            for (Z_Intervento__c i : [SELECT	Id, Name, Z_OrdineServizioID__c
            							FROM	Z_Intervento__c
            							WHERE	Z_OrdineServizioID__c IN : mapIntODS.values()]) {   
                if (mapOds2Int.containsKey(i.Z_OrdineServizioID__c)) {  
                    mapOds2Int.get(i.Z_OrdineServizioID__c).add(i.Id);
                } else {
                    List<Id> tmp = new List<Id>();
                    tmp.add(i.Id);
                    mapOds2Int.put(i.Z_OrdineServizioID__c, tmp);
                }           
            }
        }
        if(!mapOds2Int.isEmpty()){
            for(Z_OrdineServizio__c ods : [SELECT	Id, Name
            								FROM	Z_OrdineServizio__c
            								WHERE	Id IN : mapOds2Int.keySet()]) { 
                String sMax = '0';
                for (Z_Intervento__c i : [SELECT	Z_Num_Intervento_Man__c
                							FROM	Z_Intervento__c
                							WHERE	Z_OrdineServizioID__c = :ods.Id AND 
                									Z_Num_Intervento_Man__c LIKE :ods.Name+'-%'
                							ORDER BY	Z_Num_Intervento_Man__c DESC LIMIT 1]) {
                    sMax = i.Z_Num_Intervento_Man__c;
                }
                if (!String.isBlank(sMax)) {
                    List<String> parts = sMax.split('-',-1);
                    sMax = parts[parts.size()-1];
                }
                Integer iMax = Integer.valueOf(sMax) + 1;
                for (Id modIntId : mapOds2Int.get(ods.Id)) {
                    if (mapIntODS.containsKey(modIntId)) {
                        listModIntUpd.add(new Z_Intervento__c(Id = modIntId, Z_Num_Intervento_Man__c = ods.Name+'-'+iMax)); 
                    }
                }
            }
        }
        //09-04-2015:sanastasi:add:end
        
        //Valorizzazione Numero Intervento per interventi legati a tkt
        if(!mapTicketInt.isEmpty()){    
            
            for(Case tkt: [select id,CaseNumber
                            from Case
                            where id in :mapTicketInt.keySet()])        
                listModIntUpd.add(new Z_Intervento__c(Id= mapTicketInt.get(tkt.Id),
                                            Z_Num_Intervento_Man__c = tkt.CaseNumber));
        }
        
        if(!listModIntUpd.isEmpty()){
        	 if(!runAggiornaCampi){	
                    runAggiornaCampi = true;
            		update listModIntUpd;
        	 }
        }
            
    }
    
    //15/03/2019:ABorsani:spostato dal trigger Intervento_BU_RifiutoApprovazione
	//	Autore: 			Andrea Borsani
	//  Data creazione: 	05/10/2011
	//  Descrizione: 		ripristina la quantità dell'articolo installato sul conto deposito
	//                		dello specifico CAT in caso di rifiuto del modulo.
	//   					
	//						Deve essere rifiutato un modulo alla volta
	//
	//  Batch size: 		1 record
	//
    public static void RifiutoApprovazione(List<Z_Intervento__c> listNew, Map<Id, Z_Intervento__c> mapOld){
    	
    	//Verifico che sia stato rifiutato un solo modulo
		Z_Intervento__c modInt;
		boolean error = false;
		
		for(Z_Intervento__c currModInt: listNew){
			
			system.debug('$$$ currModInt.Z_Stato__c '+currModInt.Z_Stato__c+
					' - mapOld.get(currModInt.Id).Z_Stato__c '+mapOld.get(currModInt.Id).Z_Stato__c);
						
			if(currModInt.Z_Stato__c!=mapOld.get(currModInt.Id).Z_Stato__c && 
				currModInt.Z_Stato__c==Cost.ModInt_STAGE_RIFIUTATO){
					
				if(modInt!=null)
					error = true;
				else
					modInt = currModInt;
					
				system.debug('$$$ rifiutato');
			}
		}		
		
		if(error)
			for(Z_Intervento__c currModInt: listNew)
				currModInt.addError('Rifiutare una sola richiesta alla volta');
		else{
			
			if(modInt!=null){
				
				//Verifica che la quantità degli articoli sostituiti, con causale diversa da "da tenere"
				// NON superi la disponibilità nel conto deposito del CAT associato al modulo intervento
				//15/03/2019:ABorsani: aggiunto filtro sui ricambi per 22013 - ODS gestiti da Primetech
				List<Z_ArticoloSostituito__c> listAI = [Select	id, Z_Installato__c, Z_Installato__r.ProductCode, 
																Z_Installato__r.Name, Z_Quantita__c
														From	Z_ArticoloSostituito__c
														Where	Z_ModuloIntervento__c =:modInt.Id and
																isRicambio__c=false and
																Z_Stato__c<>:Cost.ArtSost_Stato_DaTenere
														for update];
						  
		        Set<Id> setCatProduct = new Set<Id>();
		
			    //Verifico che le righe da elaborare appartengano ad un solo CAT
			    for(Z_ArticoloSostituito__c ai : listAI)
			        if(!setCatProduct.contains(ai.Z_Installato__c))
			        	setCatProduct.add(ai.Z_Installato__c);
		        
		        List<Z_ContoDeposito__c> listContDep =	[Select	Z_Prodotto__c, Z_Quantita__c, Z_Impegnato__c
														From	Z_ContoDeposito__c
														Where	Z_CAT__c= :modInt.Z_CAT__c and
								                       			Z_Prodotto__c in :setCatProduct
														for update];
			    
			    //Ricalcolo la quantità degli articoli sostituiti
			    String retVal = Approvazione_ModInt.ResetArticoliSostituiti(modInt,listContDep,listAI);                   
			    
			    if(retVal!=null)
			    	modInt.addError(retVal);
			    else
			    	//Aggiornamento qta conti deposito
		            if(!listContDep.isEmpty())
			            update listContDep;
				
			} //if(modInt!=null){
			
		} //else di if(error)
    }
    
    // Ticket 23142 (CRM-1225 - nel modulo PRIMETECH inserire il ws sul serial number)
    public static void RecuperaSN(List<Z_Intervento__c> listNew, Map<Id, Z_Intervento__c> mapOld) {
    	
    	for (Z_Intervento__c currModInt: listNew) {
    		
    		//system.debug('##### currModInt.Z_SerialNumber__c: ' + currModInt.Z_SerialNumber__c);
    		//system.debug('##### mapOld: ' + mapOld);
    		
    		if (currModInt.Z_Tipo_Intervento__c == Cost.MODINT_TIPO_UpsPrim) {
	    		if (String.isNotBlank(currModInt.Z_SerialNumber__c)) {
	    			if (mapOld == null || (mapOld != null && currModInt.Z_SerialNumber__c != mapOld.get(currModInt.Id).Z_SerialNumber__c)) {
		    			if (!System.isFuture()) {
		    				Callout_SerialNumber.WS_getArticolo_Intervento(currModInt.Id);
		    			}    				
	    			}
	    		}    			
    		}
    	}
    }
    //
    
}