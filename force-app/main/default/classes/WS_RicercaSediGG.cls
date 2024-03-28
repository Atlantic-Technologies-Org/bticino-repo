/**
*	Autore:			Alessandro Turrin
*	Data creazione: 20/03/2014
*	Descrizione:	
*
**/	

global class WS_RicercaSediGG {
	
	webservice static Response RicercaSediGG(Request req){
		
		String aledebug;
		
		Error err=null;
		
		List<Account> listAcc;
		String sede;
		List<String> parts;
		
		Response Res = new Response ();
		
		List<Z_Codice_Cliente_Bic_Esic__c> listBicEsic;

		try {
			
			if (req.IdGG != null){
			
				if (req.Tipo == '1') {
					
					listAcc = [select id, Z_IDCliente__c, Z_Stato_Cliente__c,Z_Macrocategoria__c
	    						from Account 
	    						where Id=:req.IdGG.trim()];
	    			
	    			if(listAcc.isEmpty()){
	    				err = new Error();
	    				err.Codice = '1';
	    				err.Descrizione = 'Codice non valido';
	    				Res.Error = err;
	    				//errore
	    			}
	    			else {
	    				Account acc = listAcc.get(0);
	    				
	    				if (acc.Z_Stato_Cliente__c != 'Attivo') {
	    					err = new Error();
	    					err.Codice = '6';
	    					err.Descrizione = 'Cliente non attivo';
	    					Res.Error = err;
	    					//errore
	    				}
	    				else if (acc.Z_Macrocategoria__c != 'GG') {
	    					err = new Error();
	    					err.Codice = '10';
	    					err.Descrizione = 'Macrocategoria non GG';
	    					Res.Error = err;
	    					//errore
	    				}
	    				else if (acc.Z_IDCliente__c == null) {
	    					//errore
	    				}
	    				else{
	    					// ricerco sedi
	    					parts = acc.Z_IDCliente__c.split('-');
	    					sede = parts[0];
	    					Res = RicercaSedi(sede,Res);
	    				}
	    			}
				}
				else if (req.Tipo == '2'){
					listAcc = [select id, Z_IDCliente__c, Z_Stato_Cliente__c,Z_Macrocategoria__c
	    						from Account 
	    						where Z_IDCliente__c=:req.IdGG.trim()];
	    						
	    						
	    			if(listAcc.isEmpty()){
	    				//errore
	    				err = new Error();
	    				err.Codice = '1';
	    				err.Descrizione = 'Codice non valido';
	    				Res.Error = err;
	    			}
	    			else {
	    				
	    				Account acc = listAcc.get(0);
	    				
	    				if (acc.Z_Stato_Cliente__c != 'Attivo') {
	    					//errore
	    					err = new Error();
	    					err.Codice = '6';
	    					err.Descrizione = 'Cliente non attivo';
	    					Res.Error = err;
	    				}
	    				else if (acc.Z_Macrocategoria__c != 'GG') {
	    					//errore
	    					err = new Error();
	    					err.Codice = '10';
	    					err.Descrizione = 'Macrocategoria non GG';
	    					Res.Error = err;
	    					
	    				}
	    				else{
	    					// ricerco sedi
	    					parts = acc.Z_IDCliente__c.split('-');
	    					sede = parts[0];
	    					Res = RicercaSedi(sede,Res);
	    				}
	    			}
				} 
				else if (req.Tipo == '3'){
					// ricerco sedi
					Res = RicercaSedi(req.IdGG.trim(),Res);
				}
				else if (req.Tipo == '4'){
					listBicEsic = [select id, Z_Flag_Obsoleto_Esic__c,Id_Account__r.Z_Macrocategoria__c,
									Id_Account__r.Z_IDCliente__c,Id_Account__r.Z_Stato_Cliente__c
	    						from Z_Codice_Cliente_Bic_Esic__c 
	    						where Z_Codice_Cliente_Esic__c =:req.IdGG.trim()];	    			
	    						
	    			if(listBicEsic.isEmpty()){
	    				//errore
	    				err = new Error();
	    				err.Codice = '1';
	    				err.Descrizione = 'Codice non valido';
	    				Res.Error = err;
	    				
	    			}
	    			else {

	    				Z_Codice_Cliente_Bic_Esic__c BicEsic = listBicEsic.get(0);
	    				
	    				if (BicEsic.Id_Account__r.Z_Stato_Cliente__c != 'Attivo' || BicEsic.Z_Flag_Obsoleto_Esic__c == true) {
	    					err = new Error();
	    					err.Codice = '6';
	    					err.Descrizione = 'Cliente non attivo';
	    					Res.Error = err;
	    					//errore
	    				}
	    				else if (BicEsic.Id_Account__r.Z_Macrocategoria__c != 'GG') {
	    					err = new Error();
	    					err.Codice = '10';
	    					err.Descrizione = 'Macrocategoria non GG';
	    					Res.Error = err;
	    					//errore
	    				}
	    				else{
	    					// ricerco sedi
	    					parts = BicEsic.Id_Account__r.Z_IDCliente__c.split('-');
	    					sede = parts[0];
	    					Res = RicercaSedi(sede,Res);
	    				}
	    				
	    			}
				
				}
				else {
					//errore
					err = new Error();
	  				err.Codice = '-1';
	    			err.Descrizione = 'Errore generico';
	    			Res.Error = err;
				}
			}
			else {
				//errore
				err = new Error();
	  			err.Codice = '-1';
	    		err.Descrizione = 'Errore generico';
	    		Res.Error = err;
			}

		}
		
		catch(Exception e){
			err = new Error();
	  		err.Codice = '-1';
	    	err.Descrizione = 'Errore generico: ' + e;
	    	Res.Error = err;
		}
		
		
		return Res;
	}
	
	global class Request {
		
		webservice String IdGG;
		webservice String Tipo;		
    	
    	public Request() {
    		
    		IdGG = '';
    		Tipo = '';
    		
    	}
    }
	
	global class Response {
		
		webservice List<Sedi> Sedi = new List<Sedi>();
		webservice Error Error ;

    }
    
    global class Sedi {
    	
    	webservice String IDSalesforce;
    	webservice String CodiceCliente;
    	webservice String RagioneSociale;
    	webservice Boolean SedePrincipale;
    	webservice String Piva;
    	webservice String CodiceFiscale;
    	webservice String Email;
    	webservice String Via;
    	webservice String Civico;
    	webservice String Citta;
    	webservice String CAP;
    	webservice String Provincia;
    	webservice String Nazione;
    	webservice String Region;
    	webservice String FTC;
    	webservice String FTCMail;
    	webservice String FTCCodice;
    	webservice String CodiceEsic;
    	
    	public Sedi() {
    		
			IDSalesforce = '';
			CodiceCliente = '';
			RagioneSociale = '';
			Piva = '';
			CodiceFiscale = '';
			Email = '';
			Via = '';
			Civico = '';
			Citta = '';
			CAP = '';
			Provincia = '';
			Nazione = '';
			Region = '';
			FTC = '';
			FTCMail = '';
			FTCCodice = '';
			CodiceEsic = '';
		
    	}
    }

	global class Error{
		
		webservice String Codice;
		webservice String Descrizione;
		
		public Error(){
			
		}
	}
	
	static Response RicercaSedi (String idsede,Response Res) {
		
		String aledebug;
		Error err=null;
		
		String soql;
				
		String statoAttivo 	= Cost.cliAttivo;
		String macrocatGG	= Cost.MACROCAT_GG;
		String idSedeLike	= idsede + '-%';
		try {
			
			//25/06/2018:ABorsani:sostituzione campo Z_Region__c on Z_MacroArea__c per CRM-1073: nuova org vendita
			Map<Id, Account> mapAcc = new Map<Id, Account>([select Id,Z_IDCliente__c,Name,Z_Sede_Principale__c,Z_Partita_Iva__c,Z_Codice_Fiscale__c,Z_Posta_Elettronica__c,
																	BillingStreet,ADSF__HouseNumber__c,BillingCity,BillingPostalCode,BillingState,BillingCountry,
																	Z_MacroArea__c,//Z_Region__c,
																	Owner.Name,Owner.Email,Owner.Z_Cod_FTC_RM__c,Z_Stato_Cliente__c,Z_Macrocategoria__c
															from Account
															where Z_Stato_Cliente__c = :statoAttivo AND
																	Z_Macrocategoria__c = :macrocatGG AND
																	Z_IDCliente__c LIKE :idsedeLike]);

			//Response Res = new Response();
		
			for (Account tmp: mapAcc.values()){
			
				Sedi Sede = new Sedi();
			
				if (tmp.Id != null)							Sede.IDSalesforce = tmp.Id;
				if (tmp.Z_IDCliente__c != null)				Sede.CodiceCliente = tmp.Z_IDCliente__c;
				if (tmp.Name != null)						Sede.RagioneSociale = tmp.Name;
				if (tmp.Z_Sede_Principale__c != null)		Sede.SedePrincipale = tmp.Z_Sede_Principale__c;
				if (tmp.Z_Partita_Iva__c != null)			Sede.Piva = tmp.Z_Partita_Iva__c;
				if (tmp.Z_Codice_Fiscale__c != null)		Sede.CodiceFiscale = tmp.Z_Codice_Fiscale__c;
				if (tmp.Z_Posta_Elettronica__c != null)		Sede.Email = tmp.Z_Posta_Elettronica__c;
				if (tmp.BillingStreet != null)				Sede.Via = tmp.BillingStreet;
				if (tmp.ADSF__HouseNumber__c != null)		Sede.Civico = tmp.ADSF__HouseNumber__c;
				if (tmp.BillingCity != null)				Sede.Citta = tmp.BillingCity;
				if (tmp.BillingPostalCode != null)			Sede.CAP = tmp.BillingPostalCode;
				if (tmp.BillingState != null)				Sede.Provincia = tmp.BillingState;
				if (tmp.BillingCountry != null)				Sede.Nazione = tmp.BillingCountry;
				
				//25/06/2018:ABorsani:sostituzione campo Z_Region__c on Z_MacroArea__c per CRM-1073: nuova org vendita
				//if (tmp.Z_Region__c != null)				Sede.Region = tmp.Z_Region__c;
				if (tmp.Z_MacroArea__c != null)				Sede.Region = tmp.Z_MacroArea__c;
				//
				
				if (tmp.Owner.Name != null)					Sede.FTC = tmp.Owner.Name;
				if (tmp.Owner.Email != null)				Sede.FTCMail = tmp.Owner.Email;
   				if (tmp.Owner.Z_Cod_FTC_RM__c != null)		Sede.FTCCodice = tmp.Owner.Z_Cod_FTC_RM__c;
   				
   				
   				Map<id, Z_Codice_Cliente_Bic_Esic__c> mapCCBE = new Map<id, Z_Codice_Cliente_Bic_Esic__c>(
										   								[select Z_Codice_Cliente_Esic__c
											    						from Z_Codice_Cliente_Bic_Esic__c 
											    						where Id_Account__r.Id =:tmp.Id AND Z_Flag_Obsoleto_Esic__c = false]);
	    		
	    		for (Z_Codice_Cliente_Bic_Esic__c tmpesic: mapCCBE.values()){
	    			if (Sede.CodiceEsic == ''){
	    				Sede.CodiceEsic = tmpesic.Z_Codice_Cliente_Esic__c;
	    			}
	    			else {
	    				Sede.CodiceEsic = Sede.CodiceEsic + ';' + tmpesic.Z_Codice_Cliente_Esic__c;
	    			}
	    			
	    		}
			
				Res.Sedi.add(Sede);
			}
		
			err = new Error();
			err.Codice = '0';
			err.Descrizione = 'Codice Valido';
		
			Res.Error = err;
		
		}
		catch(Exception e){
			err = new Error();
	  		err.Codice = '-1';
	    	err.Descrizione = 'Errore generico: ' + e;
	    	Res.Error = err;
		}
		
		return Res;
		
	}
}