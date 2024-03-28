/*
	Autore: Andrea Borsani
	Data creazione: 03/06/2011
	Descrizione: 
*/
global class MyHome_update_SOAP_Trasferimenti {

	//Rappresenta l'input della richiesta
	global class Transfer{
		    
        webservice integer Id_Impianto;
        webservice integer Cod_service_from;
        webservice integer Cod_service_to;
        
        public Transfer(Integer Id_Impianto,Integer Cod_service_from, Integer Cod_service_to){
        	
        	this.Id_Impianto = Id_Impianto;
        	this.Cod_service_from = Cod_service_from;
        	this.Cod_service_to = Cod_service_to;
        }
        
	}
	
	//Rappresenta l'output della richiesta
	global class Response
    {
        webservice Error err;
        webservice integer Id_Impianto;
        
        public Response(Error err, integer Id_Impianto)
        {
        	this.err= err;
        	this.Id_Impianto= Id_Impianto;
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
	
	webservice static Response Transfer(Transfer tr)
	{
		Error err;
		integer Id_Impianto = null;
		
		if(tr==null)
			err= new Error(1,Cost.WS_Rec_Not_Found);
		else
		{
			Savepoint sp = null;
			try{
				
				//Identifico l'asset
				List<Asset> listAsset = [select id,AccountId from Asset where Z_Codice_Impianto__c=:String.valueOf(tr.Id_Impianto)];
				
				if(listAsset.isEmpty())
					err= new Error(1,Cost.WS_Rec_Not_Found);
				else
				{	//Identifico l'account di origine
					List<Account> listAccFrom= [select id,Z_Stato_Cliente__c 
				                        from Account 
				                        where Z_codice_Servizi__c= :String.valueOf(tr.Cod_service_from)];
				                        
				    if(listAccFrom.isEmpty())
						err= new Error(1,Cost.WS_Rec_Not_Found);
					else
					{	//Identifico l'account di destinazione
						List<Account> listAccTo = [select id,Z_Stato_Cliente__c 
				                        from Account 
				                        where Z_codice_Servizi__c= :String.valueOf(tr.Cod_service_to)];
						
						if(listAccTo.isEmpty())
							err= new Error(1,Cost.WS_Rec_Not_Found);
						else
						{
							//Verifico che l'account dell'asset NON corrisponda all'account
							//di destinazione
							if(listAsset.get(0).AccountId != listAccTo.get(0).Id)
							{
								if(listAccTo.get(0).Z_Stato_Cliente__c==Cost.cliAttivo)
								{
									//Creazione istanza di Z_MH_Trasferimenti_Impianti__c
									Z_MH_Trasferimenti_Impianti__c Mh_Ti = new Z_MH_Trasferimenti_Impianti__c();
									Mh_Ti.Z_Asset__c = listAsset.get(0).Id;
									Mh_Ti.Z_Account_From__c = listAccFrom.get(0).Id;
									Mh_Ti.Z_Account_To__c = listAccTo.get(0).Id;
									Mh_Ti.Z_Data_Trasferimento__c = Date.today();
									//Mh_ti.Z_Note__c = NON SERVE
									
									//Creazione punto di ripristino
									sp = Database.setSavepoint();
									
									insert Mh_Ti;
									
									//Aggiorno l'account associato all'asset
									update new Asset(id=Mh_Ti.Z_Asset__c, AccountId=Mh_Ti.Z_Account_To__c);
									
									Id_Impianto= tr.Id_Impianto;
									
									err = new Error(0, Cost.WS_TransferOK);
								}
								else
									err = new Error(6,Cost.WS_Account_NotActive);
							} //if(listAsset.get(0).AccountId != listAccTo.get(0).Id)
							else
							{	
								Id_Impianto= tr.Id_Impianto;
								if(listAccTo.get(0).Z_Stato_Cliente__c==Cost.cliAttivo)
									err = new Error(0, Cost.WS_TransferOK);
								else
									err = new Error(6,Cost.WS_Account_NotActive);
							}
						} //else di if(listAccTo.isEmpty())
					} //else di if(listAccFrom.isEmpty())
				} //else di if(listAss.isEmpty())				
				
			}catch(Exception exc){
				err= new Error(-1,Cost.WS_Error_DB+' '+exc);
				
				if(sp!=null)
					//Ripristino lo stato del database 
					Database.rollback(sp);
			}
		} //if(tr==null)
		
		return new Response(err,Id_Impianto);
	}
}