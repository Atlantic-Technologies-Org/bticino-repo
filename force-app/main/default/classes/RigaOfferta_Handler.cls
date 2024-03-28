/**
*	Autore:			Andrea Borsani
*	Data creazione: 07/09/2012
*	Descrizione:	Gestisce le operazioni sulle righe dell'offerta da bottoni sul layout
*
*
**/
global class RigaOfferta_Handler {

	//07/09/2012:ABorsani: cancella le righe offerta selezionate dall'elenco correlato sull'offerta
	static webservice String DeleteSelectedRows(List<Id> listSelectedRows){
        
        String retVal='';
        
        try{
    			
	            List<Z_RigaOfferta__c> listRigheOff = [select id 
                                                       from Z_RigaOfferta__c
                                                       where id in :listSelectedRows and 
                                                       		Z_Offerta__r.Z_Stato__c=:Cost.OFFERTA_STAGE_InLavorazione];
	
	            if(!listRigheOff.isEmpty())
	                delete listRigheOff;
	            else
	            	retVal = 'Pulsante abilitato quando sono presenti delle righe e lo stato '+
	            			SObjectType.Z_Offerta__c.getLabel()+' corrisponde a ['+
	            			Cost.OFFERTA_STAGE_InLavorazione+']';
 
    		
        }catch(Exception e){
            retVal = SystemMessage.getWellFormedMessage(e);
        }

        return retVal;
    }
    
    //04/12/2012:ABorsani: controllo prodotti macrotipo affinché i flussi
    // 			di integrazione possa verificare il prodotto tramite il risolutore
    //03/06/2015:ABorsani: si avvisa anche l'ultimo utente che ha inoltrato la richiesta, al momento del termine
    //			dell'elaborazione, indipendentemente dal fatto che ci sia più di una richiesta per la
    //			stessa ogfferta
    static webservice String CheckProdMacrotipo(Id idOff){
    	
    	String retVal='';
    	
    	Savepoint sp;
    	try{
    		
    		//Verifico lo stato dell'offerta
    		//03/06/2015:ABorsani:gestione utente ultima richiesta
    		List<Z_Offerta__c> listOff = [select id, Z_Stato__c, Z_TotProdMacrotipo__c, Z_UtenteInvioRis__c
    									  from Z_Offerta__c
    									  where id= :idOff
    									  for update];
    									  
    		if(!listOff.isEmpty()){
    			
    			Z_Offerta__c off = listOff[0];
    			
    			if(off.Z_Stato__c==Cost.OFFERTA_STAGE_InLavorazione){
    			
	    			String codMacrotipo='2';
	    			
	    			//Qualora ci sia almeno un prodotto macrotipo, aggiorno il campo della richiesta al
	    			// risolutore sulle righe dell'offerta con tali prodotti
	    			if(off.Z_TotProdMacrotipo__c>0){
	    				
	    				//03/06/2015:ABorsani:gestione utente ultima richiesta
	    				List<Z_RigaOfferta__c> listRighe = [select id, Z_DataRisolutore__c
	    													from Z_RigaOfferta__c 
	    													where Z_Offerta__c=:idOff and 
	    														  Z_Prodotto__r.Family=:codMacrotipo and
	    														  Z_ElaborazioneRisolutore__c=false];
	    														  
	    				if(!listRighe.isEmpty()){
	    					
		    				Datetime dtNow = system.now();
		    				 
		    				for(Z_RigaOfferta__c rigaOff: listRighe)
		    					rigaOff.Z_DataRisolutore__c = dtNow;
	    				
	    					sp = Database.setSavepoint();
	    					//Imposto l'utente che ha inoltrato la richiesta di elaborazione al risolutore
	    					update new Z_Offerta__c(id= off.Id, Z_UtenteInvioRis__c=UserInfo.getUserId());
	    					update listRighe;
	    				}//if(!listRighe.isEmpty())
	    				else
	    					retVal = 'Attendere l\'esito delle richieste in corso prima di inoltrare ulteriori richieste';
	    			
	    			}else{
	    				
	    				//Recupero l'etichetta tradotta dell'elenco di selezione
	    				
	    				String prodMacrotipo;
	    				
	    				for(Schema.PickListEntry entry: SObjectType.Product2.Fields.Family.getPickListValues())
	    					if(entry.isActive() && entry.getValue()==codMacrotipo)
	    						prodMacrotipo = entry.getLabel();
	    				
	    				retVal = 'Non sono presenti prodotti '+(prodMacrotipo!=null?prodMacrotipo:'Macrotipo');
	    			
	    			} //if(off.Z_TotProdMacrotipo__c>0)
    			} //if(off.Z_Stato__c=='In Lavorazione')
    			else
    				retVal = 'Pulsante abilitato quando lo stato corrisponde a ['+
    				Cost.OFFERTA_STAGE_InLavorazione+']. Stato attuale: ['+off.Z_Stato__c+']';
    		}else
    			retVal = SObjectType.Z_Offerta__c.getLabel()+' non esistente';
    		
    	}catch(Exception e){
    		
    		if(sp!=null)
    			Database.rollback(sp);
    		
    		retVal = SystemMessage.getWellFormedMessage(e);
    	}
    	
    	
    	return retVal;
    } 
     
    //09/01/2013:ABorsani: aggiunge la traduzione sulle righe del prodotto in base alla
    //						lingua indicata sulla richiesta preventivo
    static webservice String productTranslations(Id idOff){
    	
    	String retVal='';
    	
    	try{
    		system.debug('$$$ idOff '+idOff);
    		
    		//Verifico lo stato dell'offerta
    		List<Z_RigaOfferta__c> listRigheOff = [select id, Z_Prodotto__c
    											//, Z_Offerta__r.Z_Richiesta_Preventivo__r.Z_Lingua_stampa_offerta__c /*Dario Buitta 2023-09-07 Pulizia
	    									  from Z_RigaOfferta__c
	    									  where Z_Offerta__c= :idOff
	    									  for update];
    									  
    		if(!listRigheOff.isEmpty()){
    			
    			//String richPrevLang = listRigheOff[0].Z_Offerta__r.Z_Richiesta_Preventivo__r.Z_Lingua_stampa_offerta__c;  /*Dario Buitta 2023-09-01 Pulizia
    			
    			String defaultLang=UserInfo.getLanguage();

			    /*Dario Buitta 2023-09-01 Pulizia
    			//Verifico il valore di default
    			List<Schema.Picklistentry> listLingue = 
    				Z_RichiestaPreventivo__c.Z_Lingua_stampa_offerta__c.getDescribe().getPickListValues();
    				
    			for(Schema.Picklistentry pe: listLingue)
    				if(pe.isDefaultValue())
    					defaultLang = pe.getValue();


    			if(richPrevLang != defaultLang){

    				//Identifico i campi contenenti le traduzioni
    				String fieldLang;
    				if(Product2.Z_Descrizione_DE__c.getDescribe().getName().contains('_'+richPrevLang))
    					fieldLang = Product2.Z_Descrizione_DE__c.getDescribe().getName();
    				else
    					if(Product2.Z_Descrizione_EN__c.getDescribe().getName().contains('_'+richPrevLang))
    						fieldLang = Product2.Z_Descrizione_EN__c.getDescribe().getName();
    				else
    					if(Product2.Z_Descrizione_ES__c.getDescribe().getName().contains('_'+richPrevLang))
    						fieldLang = Product2.Z_Descrizione_ES__c.getDescribe().getName();
    				else
    					if(Product2.Z_Descrizione_FR__c.getDescribe().getName().contains('_'+richPrevLang))
    						fieldLang = Product2.Z_Descrizione_FR__c.getDescribe().getName();

    				if(fieldLang!=null){

    					List<Z_RigaOfferta__c> listRigaUpd = new List<Z_RigaOfferta__c>();

    					//Recupero la lista dei prodotti
    					Set<Id> setProd = new Set<Id>();

    					for(Z_RigaOfferta__c tmpRiga: listRigheOff)
    						setProd.add(tmpRiga.Z_Prodotto__c);

    					//Recupero le traduzioni dei prodotti
    					Map<Id,Product2> mapProd = new Map<Id,Product2>();
    					Product2 prod;
    					for(sobject sObj:Database.query('select id,'+fieldLang+
    													 ' from '+sObjectType.Product2.getName()+
    													 ' where id in :setProd')){

    						prod = (Product2)sObj;
    						mapProd.put(prod.Id,prod);
    					}

    					sObject sObj, sObjProd;
    					String descrTradottaField = Z_RigaOfferta__c.Z_DescrTradotta__c.getDescribe().getName();

    					for(Z_RigaOfferta__c rigaOff: listRigheOff){

    						sObj = new Z_RigaOfferta__c(Id=rigaOff.Id);

    						if(mapProd.containsKey(rigaOff.Z_Prodotto__c)){

	    						sObjProd = mapProd.get(rigaOff.Z_Prodotto__c);

	    						//Recupero dinamicamente la traduzione
	    						sObj.put(descrTradottaField,sObjProd.get(fieldLang));
	    						system.debug('$$$ sObjProd '+sObjProd+' - sObj '+sObj);

	    						listRigaUpd.add((Z_RigaOfferta__c)sObj);
    						}

    					} //for(Z_RigaOfferta__c rigaOff: listRigheOff)

    					//Aggiorno le righe con le traduzioni
    					if(!listRigaUpd.isEmpty())
    						update listRigaUpd;

    				}else
    					retVal='Lingua per la traduzione su Richiesta Preventivo non specificata/valida.';

    			}else{*/
    				//Svuoto il campo della traduzione perché è stata impostata la lingua di default

    				List<Z_RigaOfferta__c> listRigaUpd = new List<Z_RigaOfferta__c>();

    				for(Z_RigaOfferta__c rigaOff: listRigheOff)
    					listRigaUpd.add(new Z_RigaOfferta__c(Id=rigaOff.Id,Z_DescrTradotta__c=null));

    				//Aggiorno le righe senza le traduzioni
					if(!listRigaUpd.isEmpty())
						update listRigaUpd;

    			//}     /*Dario Buitta 2023-09-01 Pulizia

    		} //if(!listRigheOff.isEmpty())

		}catch(Exception e){

			retVal = SystemMessage.getWellFormedMessage(e);
		}

    	return retVal;
    }
}