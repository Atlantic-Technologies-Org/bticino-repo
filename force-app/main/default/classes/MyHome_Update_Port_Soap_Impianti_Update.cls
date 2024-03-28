/*
	Autore: Andrea Borsani
	Data creazione: 03/06/2011
	Descrizione: 
*/
global class MyHome_Update_Port_Soap_Impianti_Update {

	//Rappresenta l'istanza di input operazione "Query_Impianti"
	global class Query
	{
		webservice integer Cod_Servizio;
		
		public Query(integer Cod_Servizio)
		{
			this.Cod_Servizio = Cod_Servizio;
		}
	}
	
	//Rappresenta l'istanza di output operazione "Query_Impianti"
	global class QueryResponse
	{
		webservice Error err;
		webservice List<Record> rec;
		
		public QueryResponse(Error err, List<Record> rec)
		{
			this.err = err;
			this.rec = rec;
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
	
	global class Record
	{
		webservice String ID_IMPIANTO;
		webservice String COD_SERVIZIO;
		webservice String STATE;
		webservice String ID_TIPOLOGIA;
		webservice String TELEASSISTENZA;
		webservice String TELEGESTIONE;
		webservice String VERSIONE;
		webservice String DESCRIZIONE;
		
		public Record(String ID_IMPIANTO, String COD_SERVIZIO, String STATE, String ID_TIPOLOGIA,
					  String TELEASSISTENZA, String TELEGESTIONE, String VERSIONE, String DESCRIZIONE
		)
		{
			this.ID_IMPIANTO = ID_IMPIANTO;
			this.COD_SERVIZIO = COD_SERVIZIO;
			this.STATE = STATE;
			this.ID_TIPOLOGIA = ID_TIPOLOGIA;
			this.TELEASSISTENZA = TELEASSISTENZA;
			this.TELEGESTIONE = TELEGESTIONE;
			this.VERSIONE = VERSIONE;
			this.DESCRIZIONE = DESCRIZIONE;
		}
                  
	}
	
	//Rappresenta l'istanza di input per l'operazione "Update_Impianti"
	global class Add
	{
		webservice integer Cod_Servizio;
		webservice integer Id_Tipologia;
		webservice String TeleGestione;
		webservice String TeleAssistenza;
		webservice String Descrizione;
		webservice integer Stato;
		webservice integer Id_Impianto;
		webservice integer versione;
            
		public Add(integer Cod_Servizio, integer Id_Tipologia, String TeleGestione,	String TeleAssistenza,
				   String Descrizione, integer Stato, integer Id_Impianto,integer versione)
		{
			this.Cod_Servizio = Cod_Servizio;
			this.Id_Tipologia = Id_Tipologia;
			this.TeleGestione = TeleGestione;
			this.TeleAssistenza = TeleAssistenza;
			this.Descrizione = Descrizione;
			this.Stato = Stato;
			this.Id_Impianto = Id_Impianto;
			this.versione = versione;
		}
	}
	
	//Rappresenta l'istanza di output per l'operazione "Update_Impianti"
	global class Response
	{
		webservice Error err;
		webservice integer Id_Impianto;
		
		public Response(Error err, integer Id_Impianto)
		{
			this.err = err;
			this.Id_Impianto = Id_Impianto;
		}
	}
	
	webservice static QueryResponse Query_Impianti(Query q)
	{
		List<Record> listRec=null;
	    Error err=null;
	    
	    //Verifico che il parametro di input sia valorizzato
		if(q==null || q.Cod_Servizio==null)
			err = new Error(1, Cost.WS_Rec_Not_Found);
		else
		{
			
			try{
				//Ricerco gli asset di un determinato account
				List<Asset> listAsset = [select Z_Codice_Impianto__c,Account.Z_Codice_Servizi__c,Account.Z_Stato_Cliente__c,
				           				         Status,Z_Type__c,Z_Teleassistenza__c,Z_Telegestione__c,Description,Z_Versione__c
						                 from Asset
						                 where Account.Z_Codice_Servizi__c=: String.valueOf(q.Cod_Servizio)];
						     
				if(listAsset.isEmpty())
					err = new Error(1, Cost.WS_Rec_Not_Found);
				else
				{
					if(listAsset.get(0).Account.Z_Stato_Cliente__c==Cost.cliAttivo)
						err = new Error(0, Cost.WS_Valid_Code);
					else
						err = new Error(6,Cost.WS_Account_NotActive);
						
					listRec = new List<Record>();
					
					for(Asset a: listAsset)
						listRec.add(new Record(a.Z_Codice_Impianto__c,a.Account.Z_Codice_Servizi__c,
											    a.Status,a.Z_Type__c,String.valueOf(a.Z_Teleassistenza__c),
											    String.valueOf(a.Z_Telegestione__c),String.valueOf(a.Z_Versione__c),a.Description));				
				} //else di if(listAsset.isEmpty())
				
			}catch(Exception exc){
				err= new Error(-1,Cost.WS_Error_DB+' '+exc);
			}
		} // else di if(q==null || q.Cod_Servizio==null)
		
		return new QueryResponse(err,listRec);
	}
	
	webservice static Response Update_Impianti(Add a)
	{
		Error err = null;
		integer Id_Impianto= null;
		
		if(a==null)
			err = new Error(1, Cost.WS_Account_NotFound);
		else
		{
			//Savepoint sp;
			try{
			
				List<Account> listAcc= [select id,Z_Stato_Cliente__c 
				                        from Account 
				                        where Z_codice_Servizi__c= :String.valueOf(a.Cod_Servizio)];
				
				if(listAcc.isEmpty())
					err = new Error(1, Cost.WS_Account_NotFound);
				else
				{
					if(listAcc.get(0).Z_Stato_Cliente__c==Cost.cliAttivo)
					{	
						List<Asset> listImpianto = [select id, Z_Type__c,Description,Z_TeleGestione__c, Z_TeleAssistenza__c,
														   Z_Codice_Impianto__c,Status,Z_Versione__c
													from Asset 
													where Z_Codice_Impianto__c= :String.valueOf(a.Id_Impianto)
													for update];
						
						if(listImpianto.isEmpty())
						{	//Impianto da inserire
							//05/11/2013:ABorsani:aggiunto campi Z_Tipo_Impianto_Descr__c e Z_Flag_Installatore_Titolare__c
							insert new Asset(AccountId=listAcc.get(0).Id,Z_Type__c = String.valueOf(a.Id_Tipologia),Description =a.Descrizione,
												Z_TeleGestione__c= Boolean.ValueOf(a.TeleGestione), Z_TeleAssistenza__c= Boolean.ValueOf(a.TeleAssistenza),
												Z_Codice_Impianto__c= String.valueOf(a.Id_Impianto),Status = String.valueOf(a.Stato),
												Name='Impianto-'+a.Id_Impianto,
												Z_Tipo_Impianto_Descr__c= Cost.ASSET_TIPO_IMPIANTO_MH, Z_Flag_Installatore_Titolare__c=true);//, Z_Versione__c = a.versione);
							err = new Error(0, Cost.WS_Valid_Code);
						}
						else
						{ //Impianto esistente: verifica versione
							
							Asset impianto = listImpianto.get(0);
							if(impianto.Z_Versione__c!=a.versione)
								err = new Error(2, Cost.WS_NotValidVersion);
							else
							{	//Aggiornamento impianto
								integer newVersion = Integer.valueOf(a.versione);
								newVersion++;
								//05/11/2013:ABorsani:aggiunto campi Z_Tipo_Impianto_Descr__c e Z_Flag_Installatore_Titolare__c
								update new Asset(Id=impianto.Id,Z_Type__c = String.valueOf(a.Id_Tipologia),Description =a.Descrizione,
												 Z_TeleGestione__c= Boolean.ValueOf(a.TeleGestione),Z_TeleAssistenza__c= Boolean.ValueOf(a.TeleAssistenza),
												 Status = String.valueOf(a.Stato),Z_Versione__c = newVersion,
												 Z_Tipo_Impianto_Descr__c= Cost.ASSET_TIPO_IMPIANTO_MH, Z_Flag_Installatore_Titolare__c=true);
								//system.debug('$$$ impianto '+impianto);
								err = new Error(0,Cost.WS_Valid_Code);
							} //else di if(impianto.Z_Versione__c!=a.versione)
						} //else di if(listImpianto.isEmpty())
					} //if(listAcc.get(0).Z_Stato_Cliente__c==Cost.cliAttivo)
					else
						err = new Error(6,Cost.WS_Account_NotActive);
					//Asset impianto = new Asset(AccountId=listAcc.get(0).Id,Z_Type__c = String.valueOf(a.Id_Tipologia),Description =a.Descrizione,
					//						Z_TeleGestione__c= Boolean.ValueOf(a.TeleGestione), Z_TeleAssistenza__c= Boolean.ValueOf(a.TeleAssistenza),
					//						Z_Codice_Impianto__c= String.valueOf(a.Id_Impianto),Status = String.valueOf(a.Stato),
					//						Name='Impianto-'+a.Id_Impianto);
											//Name='asset 123'+a.Id_Impianto);
					
					////sp = database.setSavepoint();

					//VariabiliStatiche.isRun_WS_Impianti_Update = true;
					//upsert impianto Asset.Z_Codice_Impianto__c;
					//VariabiliStatiche.isRun_WS_Impianti_Update = false;
					/*Database.UpsertResult upsRes = Database.upsert(impianto, Asset.Z_Codice_Impianto__c);
					
					//Qualora l'operazione abbia avuto successo ed è stato un aggiornamento,
					//allora incremento il numero della versione
					if(upsRes.isSuccess() && !upsRes.isCreated())
					{
						List<Asset> listAsset = [select id,Z_Versione__c from Asset 
										 where Z_Codice_Impianto__c = :(''+a.Id_Impianto)];
						
						impianto =listAsset.get(0);				 
						impianto.Z_Versione__c =  (impianto.Z_Versione__c==null)? 0 : (impianto.Z_Versione__c++);
					}*/
					
					Id_Impianto = a.Id_Impianto;
						
				} //else di if(listAcc.isEmpty())
				
				/*
				Status  STATE
Type__c  ID_TIPOLOGIA
Z_Teleassistenza__c  TELEASSISTENZA
Z_Telegestione__c  TELEGESTIONE
0  VERSIONE
             Description  DESCRIZIONE
				*/
				
				
			}catch(Exception exc){
				err= new Error(-1,Cost.WS_Error_DB+' '+exc);
				
				//if(sp!=null)
				//	database.rollback(sp);
			}
		} //else di if(a==null || Cod_Servizio==0)
		
		return new Response(err,Id_Impianto);
	}
}