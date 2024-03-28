/*
	Autore: Andrea Borsani
	Data creazione: 03/06/2011
	Descrizione: 
*/
global class MyHome_Add_SOAP_PunteggiAdd {

	//Rappresenta l'input della richiesta
	global class Add{
		
		webservice integer COD_SERVIZIO;
		webservice integer PUNTEGGIO;
            
		public Add(integer COD_SERVIZIO,integer PUNTEGGIO)
		{
			this.COD_SERVIZIO = COD_SERVIZIO;
			this.PUNTEGGIO = PUNTEGGIO;
		}
	}
	
	//Rappresenta l'output della richiesta
	global class Response
	{
		webservice Error err;
		webservice String COD_SERVIZIO;
		
		public Response(Error err,String COD_SERVIZIO)
		{
			this.err = err;
			this.COD_SERVIZIO = COD_SERVIZIO;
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
	
	webservice static Response Insert_Punteggi(Add addItem)
	{
		Error err = null;
		String COD_SERVIZIO = null;
		
		try{
			//Recupero l'account tramite il codice servizi
			List<Account> listAcc= [Select id,Z_Codice_Servizi__c,Z_Stato_Cliente__c
		        					from Account 
		        					where Z_Codice_Servizi__c=: String.valueOf(addItem.Cod_Servizio)];
		    
		    if(listAcc.isEmpty())
		    	err= new Error(1,Cost.WS_Rec_Not_Found);
		    else
		    {
		    	if(listAcc.get(0).Z_Stato_Cliente__c==Cost.cliAttivo)
	        	{
	        		//Aggiorno il punteggio dell'account
	        		update new Account(id= listAcc.get(0).id, Z_Punteggio__c= addItem.Punteggio);
	        		
	        		err = new Error(0,Cost.WS_UpdateOK);
	        		COD_SERVIZIO = listAcc.get(0).Z_Codice_Servizi__c;
	        	} //if(listAcc.get(0).Z_Stato_Cliente__c==Cost.cliAttivo)
	        	else
		        	err = new Error(6,Cost.WS_Account_NotActive);
		    } //else di if(listAcc.isEmpty()) 						
		}catch(Exception exc){
			err= new Error(-1,Cost.WS_Error_DB+' '+exc);
		}
		
		return new Response(err,COD_SERVIZIO);
	}
}