/*
	Autore: Andrea Borsani
	Data creazione: 03/06/2011
	Descrizione: 
*/
global class MyHome_add_SOAP_FunzioniImpianti {

	//Rappresenta l'istanza di input dell'operazione "Query_FI"
	global class Query
	{
		webservice String id_impianto;
		
		public Query(String id_impianto)
		{
			this.id_impianto = id_impianto;
		}
	}
	
	//Rappresenta l'istanza di output dell'operazione "Query_FI"
	global class ReturnQuery
	{
		webservice Error err;
		webservice List<Record> rec;
		
		public ReturnQuery(Error err, List<Record> rec)
		{
			this.err = err;
			this.rec = rec;
		}
	}
	
	global class Record
	{
		webservice String ID_FUNZIONE_IMPIANTO;
		webservice String ID_IMPIANTO;
		webservice String ID_FUNZIONE;
		webservice String VERSIONE;
		webservice String STATO;
		
		public Record(String ID_FUNZIONE_IMPIANTO, String ID_IMPIANTO, String ID_FUNZIONE, String VERSIONE,
					  String STATO)
		{
			this.ID_FUNZIONE_IMPIANTO = ID_FUNZIONE_IMPIANTO;
			this.ID_IMPIANTO = ID_IMPIANTO;
			this.ID_FUNZIONE = ID_FUNZIONE;
			this.VERSIONE = VERSIONE;
			this.STATO = STATO;	
		}             
	}
	
	global class Error{
		
		webservice String Code;
		webservice String description;
		
		public Error(integer code, String description)
		{
			this.code= String.valueOf(code);
			this.description= description;
		}
	}
	
	//Rappresenta l'input dell'operazione "Insert_FI"
	global class Add{
		
		webservice String id_impianto;
		webservice String id_funzione;
            
		public Add(String id_impianto, String id_funzione)
		{
			this.id_impianto = id_impianto;
			this.id_funzione = id_funzione;
		}
	}
	
	global class Response
	{
		webservice Error err;
		webservice String row_in;
		webservice String row_out;
		
		public Response(Error err, String row_in, String row_out)
		{
			this.err = err;
			this.row_in = row_in;
			this.row_out = row_out;
		}
	}
	
	webservice static ReturnQuery Query_FI(Query q)
	{
		Error err = null;
		List<Record> listRec = null;
		
		//system.debug('$$$ q '+q);
		//Verifico che il parametro di input sia valorizzato
		if(q==null || q.id_impianto==null)
			err = new Error(1, Cost.WS_Rec_Not_Found);
		else
		{
			try{
				
				List<Z_MH_Funzioni_Impianti__c> listFI=[select Id, Z_Asset__r.Z_Codice_Impianto__c,
															   Z_Asset__r.Account.Z_Stato_Cliente__c,
															   Z_Funzione__r.Z_Codice__c,
															   Z_Funzione__r.Z_Versione__c,
															   Z_Asset__r.Status
														from Z_MH_Funzioni_Impianti__c
														where Z_Asset__r.Z_Codice_Impianto__c = :q.id_impianto];
				
				if(listFI.isEmpty())
					err = new Error(1, Cost.WS_Rec_Not_Found);
				else
				{
					if(listFI.get(0).Z_Asset__r.Account.Z_Stato_Cliente__c==Cost.cliAttivo)
						err = new Error(0, Cost.WS_Valid_Code);
					else
						err = new Error(6,Cost.WS_Account_NotActive);
					
					listRec = new List<Record>();
						
					for(Z_MH_Funzioni_Impianti__c fi: listFI)
						listRec.add(new Record(fi.Id,fi.Z_Asset__r.Z_Codice_Impianto__c,
											   fi.Z_Funzione__r.Z_Codice__c,
											   String.valueOf(fi.Z_Funzione__r.Z_Versione__c),
											   fi.Z_Asset__r.Status));
						
				} //else di if(listFI.isEmpty())
				
			}catch(Exception exc){										
				err= new Error(-1,Cost.WS_Error_DB+' '+exc);
			}
		} // else di if(q==null || q.id_impianto==null)

		return new ReturnQuery(err,listRec);
	}
	
	webservice static Response Insert_FI(List<Add> listAdd)
	{
		Error err = null;
		String row_in = null;
		String row_out = null;
		
		if(listAdd==null || listAdd.isEmpty())
			err = new Error(1, Cost.WS_Rec_Not_Found);
		else
		{
			row_in = String.valueOf(listAdd.size());
			row_out = '0';
			
			//creo una mappa di asset e funzioni
			Map<String,Id> mapAsset = new Map<String,Id>();
			Map<String,Id> mapFunzioni = new Map<String,Id>();
			
			//Set per la gestione di eventuali duplicati
			Set<String> setAdd = new Set<String>();
			List<Integer> listDuplicate = new List<Integer>();
			integer index =0;
			for(Add addItem: listAdd)
			{
				if(!mapAsset.containsKey(addItem.id_impianto))
				{
					mapAsset.put(addItem.id_impianto,null);
					setAdd.add(addItem.id_impianto+'-'+addItem.id_funzione);
					mapFunzioni.put(addItem.id_funzione,null);
				}
				else //Asset esistente: verifico l'esistenza della funzione
					if(!mapFunzioni.containsKey(addItem.id_funzione))
					{
						mapFunzioni.put(addItem.id_funzione,null);
						setAdd.add(addItem.id_impianto+'-'+addItem.id_funzione);
					}
					else
						//Verifico se il record sia duplicato
						if(setAdd.contains(addItem.id_impianto+'-'+addItem.id_funzione))
							//Ordino la lista in modo decrescente, affinché, quando
							//si cancella, l'indice punti al corretto elemento da rimuovere
							if(!listDuplicate.isEmpty())
								listDuplicate.add(0,index);
							else
								listDuplicate.add(index);
				
				index++;
			} //for(Add addItem: listAdd)
			
			system.debug('$$$ listDuplicate '+listDuplicate);
			//Rimozione record duplicati
			for(Integer value: listDuplicate)
				listAdd.remove(value);
			
			//Identifico gli asset
			List<Asset> listAsset = [select id,Z_Codice_Impianto__c from Asset 
									 where Z_Codice_Impianto__c IN  :mapAsset.keySet()];
			
			//List<Asset> listAsset = [select id,AccountId from Asset where Z_Codice_Impianto__c= :a.id_impianto];
			
			if(listAsset.isEmpty())
				err=  new Error(-1,Cost.WS_Error_DB);//new Error(1,Cost.WS_Rec_Not_Found);
			else
			{
				//Identifico la funzione da associare all'impianto
				//List<Z_MH_Funzionalit__c> listMH_Funz = new List<Z_MH_Funzionalit__c>();
				List<Z_MH_Funzionalit__c> listMH_Funz = [Select id,Z_Codice__c from Z_MH_Funzionalit__c
														 where Z_Codice__c IN :mapFunzioni.keySet()];
				
				if(listMH_Funz.isEmpty())
					err=  new Error(-1,Cost.WS_Error_DB);//new Error(1,Cost.WS_Rec_Not_Found);
				else
				{
					Savepoint sp;
					try{
						
						//Costruisco l'elenco delle funzionalità-impianti da creare
						
						for(Asset a: listAsset)
							mapAsset.put(a.Z_Codice_Impianto__c,a.id);
						
						for(Z_MH_Funzionalit__c mhFunz: listMH_Funz)
							mapFunzioni.put(mhFunz.Z_Codice__c,mhFunz.id);
						
						List<Z_MH_Funzioni_Impianti__c> listMhFunzImp = new List<Z_MH_Funzioni_Impianti__c>();
						Z_MH_Funzioni_Impianti__c tmpMhFunz;
						
						for(Add addItem: listAdd)
							if(mapAsset.containsKey(addItem.id_impianto) && mapFunzioni.containsKey(addItem.id_funzione))
								//05/11/2013:ABorsani: aggiunto campo Z_Tipo_Impianto__c
								listMhFunzImp.add(new Z_MH_Funzioni_Impianti__c(Z_Asset__c=mapAsset.get(addItem.id_impianto), 
														 	 Z_Funzione__c=mapFunzioni.get(addItem.id_funzione),
														 	 Z_Tipo_Impianto__c=Cost.FUNZIONALITA_MH));
						
						if(!listMhFunzImp.isEmpty())
						{
							//Verifico se tutte le funzioni esistono
							/*integer totNotFound = 0;
							
							for(Add addItem: listAdd)
								if(mapFunzioni.get(addItem.id_funzione)==null)
									totNotFound++;

							err=  (totNotFound==0)? new Error(0, Cost.WS_Valid_Code) : 
										 new Error(-1,Cost.WS_Error_DB);
										 
							row_in = ''+mapFunzioni.size();
							row_out = ''+(Integer.valueOf(row_in) - totNotFound);*/
							
							//Recupero le associazioni presenti sull'impianto perché devono essere rimosse
							List<Z_MH_Funzioni_Impianti__c> listOldMhFi=[select id from Z_MH_Funzioni_Impianti__c
																		 where Z_Asset__r.Z_Codice_Impianto__c IN :mapAsset.keySet()];
							
							sp = Database.setSavepoint();
							delete listOldMhFi;
							
							insert listMhFunzImp;
							
							//Conteggio righe inserite
							row_out = String.valueOf(listMhFunzImp.size());
							
							err=  (row_in==row_out)? new Error(0, Cost.WS_Valid_Code) : 
										 new Error(-1,Cost.WS_Error_DB);
							
						} //if(!listMhFunzImp.isEmpty())
						else
							err=  new Error(-1,Cost.WS_Error_DB);//new Error(1,Cost.WS_Rec_Not_Found);

						//Associo la funzione all'impianto
						//insert new Z_MH_Funzioni_Impianti__c(Z_Asset__c=listAsset.get(0).Id, 
						//								 	 Z_Funzione__c= listMH_Funz.get(0).Id);

					}catch(Exception exc){
						err= new Error(-1,Cost.WS_Error_DB+' '+exc);
						
						if(sp!=null)
							Database.rollback(sp);	
					}
				} //else di if(listMH_Funz.isEmpty())
			} //else di if(listAsset.isEmpty())
		} //else di if(a== null)
		
		return new Response(err, row_in, row_out);
	}
	
}