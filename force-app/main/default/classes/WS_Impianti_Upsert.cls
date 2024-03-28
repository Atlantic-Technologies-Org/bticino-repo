/**
*	Autore:			Andrea Borsani
*	Data creazione: 20/05/2014
*	Descrizione:	Inserisce o aggiorna un impianto per il portale eCommerce
*
**/
global class WS_Impianti_Upsert {
	
	webservice static Response upsertImpianto(InputImpianto custImp){
		
		VariabiliStatiche.runWsEcomm = true;
		
		Error err = new Error();
		DatiImpianto datiImp = new DatiImpianto();
		Response res = new Response(err, datiImp);
		
		Savepoint sp;
		try{

			if(custImp!=null){
				
				system.debug('$$$ custImp '+custImp);
				boolean isInsert = true;
				
				//if(String.isBlank(custImp.Stato)){
				//	
				//	err.setMsg('8', 'Stato obbligatorio');
				//	return res;
				//}
				
				//21/10/2014:ABorsani:aggiunto controllo obbligatorietà campi
				String required = checkCampiObbligatori(custImp);
				if(String.isNotBlank(required)){
					
					err.setMsg('8', required);
					return res;
				}

				if(String.isNotBlank(custImp.Id_Impianto_Sf)){	//Verifico la possibilità di aggiornamento dell'impianto
					
					isInsert = false;
					
					//Controllo validità impianto
                	Asset imp = recuperaImpianto(custImp, err);
                	if(imp==null)
                    	return res;
                    
					//Aggiornamento impianto

					List<Account> listAcc = recuperaProperietario(custImp.Id_Cliente_Sf);
					if(!listAcc.isEmpty()){
						Account acc = listAcc[0];
						if(acc.Z_Stato_Cliente__c==Cost.cliAttivo){
							
							//Recupero l'installatore generico
							Account install = AccountUtilities.getInstallatoreGenerico(); 
							
							String tipoImpianto = (custImp.Tipologia=='10'?'MH':(custImp.Tipologia=='20'?'UM':''));
							
							if(!checkStatoImpianto(custImp, isInsert)){
								
								err.setMsg('6','Stato impianto non valido');
								return res;
							}
							
							//03/02/2015:ABorsani:aggiunto parametri isInsert e l'impianto
							Asset impUpd = generaImpianto(custImp,install,acc, isInsert, imp);
							impUpd.Id = imp.Id;
							
							system.debug('$$$ impUpd '+impUpd);
							
							sp = Database.setSavepoint();
							
							update impUpd;
								
							//Rimozione funzioni impianto esistenti
							List<Z_MH_Funzioni_Impianti__c>	listFunzImp = [select id
																			from Z_MH_Funzioni_Impianti__c
																			where Z_Asset__c=:imp.Id];
							if(!listFunzImp.isEmpty())
								delete listFunzImp;
							
							//Rigenerazione funzioni impianto
							generaFunzioniImpianto(custImp, imp);
						
							//Rimozione dispositivi esistenti
							List<Z_Dispositivi_Impianto__c> listDispImp = [select id
																			from Z_Dispositivi_Impianto__c
																			where Z_Asset__c=:imp.Id];
							if(!listDispImp.isEmpty())
								delete listDispImp;
							
							//Rigenerazione dispositivi impianto
							generaDispositiviImpianto(custImp, imp, tipoImpianto);
							
							//Popolamento dati di output
							restituisciDatiImp(imp, datiImp, err);
								
						}else
							err.setMsg('6', Cost.WS_Account_NotActive);
					}else
						err.setMsg('1', 'Cliente Proprietario non esistente');

				}else{
					//Inserimento nuovo impianto
					
					system.debug('$$$ custImp.Id_Cliente_Sf '+custImp.Id_Cliente_Sf);
					//Ricerca del cliente proprietario dell'impianto
					
					List<Account> listAcc = recuperaProperietario(custImp.Id_Cliente_Sf);
					
					if(!listAcc.isEmpty()){
						
						Account acc = listAcc[0];
						if(acc.Z_Stato_Cliente__c==Cost.cliAttivo){
							
							//Recupero l'installatore generico
							Account install = AccountUtilities.getInstallatoreGenerico(); 
							
							String tipoImpianto = (custImp.Tipologia=='10'?'MH':(custImp.Tipologia=='20'?'UM':''));
							
							if(!checkStatoImpianto(custImp, isInsert)){
								
								err.setMsg('6','Stato impianto non valido');
								return res;
							}
							
							//Generazione impianto
							//03/02/2015:ABorsani:aggiunto parametri isInsert e l'impianto
							Asset imp = generaImpianto(custImp, install, acc, isInsert, null);
							//08/03/2016:ABorsani:valorizzazione nome impianto solo in creazione pe evitare sovrascrittura
							imp.Name = 'Impianto';	
							sp = Database.setSavepoint();
							
							system.debug('$$$ imp '+imp);
							
							insert imp;
							
							//Recupero codice automatico da includere nel nome
							imp = [select id, Name, Z_Cod_Impianto__c
								   from Asset
								   where id=:imp.Id
								   for update]; 
								   
							update new Asset(Id=imp.Id, Name=imp.Name+'-'+imp.Z_Cod_Impianto__c.replace('IMP-',''));
							
							//Rilevamento funzioni impianto
							generaFunzioniImpianto(custImp, imp);
							
							//Rilevamento dispositivi impianto
							generaDispositiviImpianto(custImp, imp, tipoImpianto);
					
							//Popolamento dati di output
							restituisciDatiImp(imp, datiImp, err);
						}else
							err.setMsg('6', Cost.WS_Account_NotActive);
					}else
						err.setMsg('1', 'Cliente Proprietario non esistente');
					
				} //else di if(custImp.ID_SF_IMP!=null)
			}else
				err.setMsg('8', 'Dati obbligatori');
		
		}catch(Exception e){
			
			system.debug('$$$ exception '+e);
			err.setMsg('-1', Cost.WS_Error_DB+': '+e);
			
			if(sp!=null)
				Database.rollback(sp);
		}
		
		return res;
	}
	
	//Verifica la validità dell'impianto
    static Asset recuperaImpianto(InputImpianto custImp, Error err){
        
        Asset imp;
        //04/02/2015:ABorsani:aggiunto campo Z_Tipo_Impianto_Descr__c
        List<Asset> listImp = [select id, Status, Z_Tipo_Impianto_Descr__c
							   from Asset 
							   where id=:custImp.Id_Impianto_Sf
							   for update];
        if(listImp.isEmpty())
            err.setMsg('1', 'Impianto non trovato');
        else{
            
            if(listImp[0].Status=='1'){
            	
            	//Controllo presenza contratti e ods
                if(custImp.Stato=='0' && !Util_eCommerce.checkContrOdsForAssetWS(listImp[0].Id)) //Richiesta disattivazione
					err.setMsg('6', 'Impianto associato a contratti/ordini di servizio attivi');
                else
                	imp=listImp[0];
                	
            }else
				err.setMsg('6', 'Impianto non attivo');
        }
        
        return imp;
    }
    
    static boolean checkStatoImpianto(InputImpianto custImp, boolean isInsert){
    	
    	return ((!isInsert && custImp.stato=='0') || custImp.stato=='1');
    }
	
	//21/10/2014:ABorsani:aggiunto metodo
	static String checkCampiObbligatori(InputImpianto custImp){
		
		String retVal='';
		
		if(String.isBlank(custImp.Stato))
			retVal += (String.isNotBlank(retVal)?',':'')+'Stato obbligatorio';
					
		if(String.isBlank(custImp.DESCR))
			retVal += (String.isNotBlank(retVal)?',':'')+'Descrizione obbligatoria';
		
		return retVal;
	}
	
	//03/02/2015:ABorsani:aggiunto parametri isInsert e impianto originale
	static Asset generaImpianto(InputImpianto custImp, Account install, Account acc, boolean isInsert, Asset origImp){
		
		//03/02/2015:ABorsani: valorizzazione multi select picklist
		String tmpValue ='';
		if(!isInsert && origImp.Z_Tipo_Impianto_Descr__c!=null)
			for(String value: origImp.Z_Tipo_Impianto_Descr__c.split(';'))
				tmpValue += ((String.isNotBlank(tmpValue)?';':'')+value);
		
		tmpValue += (custImp.Tipologia=='10'? (!tmpValue.contains('MH - MyHome')? 
												((String.isNotBlank(tmpValue)?';':'') +'MH - MyHome') :''):
				    (custImp.Tipologia=='20'? (!tmpValue.contains('UM - Ups Metasystem')?
				    							((String.isNotBlank(tmpValue)?';':'') + 'UM - Ups Metasystem'):''):
					 '' )
					);
		
		
		system.debug('$$$ tmpValue '+tmpValue  );
		system.debug('$$$ tipologia '+(custImp.Tipologia!='30'));
		system.debug('$$$ tmpValue.split(\';\').size()>1 '+tmpValue.split(';').size());
		
		return new Asset(Description 				= custImp.DESCR,
						//08/03/2016:ABorsani:spostata valorizzazione nome impianto fuori dal metodo
						//				affinché in aggiornamento non sia sovrascritto
						//Name						= 'Impianto',
						Z_Cliente_Finale__c			= acc.Id,
						AccountId 					= install.Id,
						//03/02/2015:ABorsani: in caso di tipologia 30, il campo Z_Type__c rimarrà vuoto
						Z_Type__c 					= (custImp.Tipologia!='30'?(tmpValue.split(';').size()>1? null:custImp.Tipologia): null),
						Z_Value_Type__c 			= (custImp.Tipologia=='10'?'MH - MyHome':(custImp.Tipologia=='20'?'UM - Ups Metasystem':null)),
						
						//03/02/2015:ABorsani: in caso aggiornamento si aggiungerà il tipo anziché sovrascrivere il campo
						Z_Tipo_Impianto_Descr__c	= isInsert?
														(custImp.Tipologia=='10'?'MH - MyHome':(custImp.Tipologia=='20'?'UM - Ups Metasystem':null)):
														(tmpValue/*+(custImp.Tipologia=='10'? (!tmpValue.contains('MH - MyHome')?';MH - MyHome':''):
								   								   (custImp.Tipologia=='20'? (!tmpValue.contains('UM - Ups Metasystem')?';UM - Ups Metasystem':''):
								   								   '' )
								   								  )*/ 
								   						),
						InstallDate 				= custImp.DATA_INSTALL!=null?custImp.DATA_INSTALL: date.Today(),
						Z_Flag_Stesso_Indirizzo_Proprietario__c	= custImp.IND_IMP,
						Z_Nazione_Impianto__c 		= !custImp.IND_IMP?custImp.NAZIONE: (acc.Z_Descrizione_Nazione__r.Name!=null? acc.Z_Descrizione_Nazione__r.Name: 'Italia'),
						Z_Provincia_Impianto__c 	= !custImp.IND_IMP?custImp.PROVINCIA: acc.BillingState,
						Z_CAP_Impianto__c 			= !custImp.IND_IMP?custImp.CAP:acc.BillingPostalCode,
						Z_Localita_Impianto__c 		= !custImp.IND_IMP?custImp.LOCALITA:acc.BillingCity,
						Z_Indirizzo_Impianto__c 	= !custImp.IND_IMP?custImp.VIA:acc.BillingStreet,
						Z_Ragione_Sociale_Proprietario__c 	= acc.Name,
						Z_Indirizzo_Proprietario__c 		= acc.BillingStreet,
						Z_Provincia_Proprietario__c 		= acc.BillingState,
						Z_CAP_Proprietario__c 				= acc.BillingPostalCode,
						Z_Localita_Proprietario__c 			= acc.BillingCity,             
						Z_Telefono_Proprietario__c 			= acc.Phone,
						Z_Email_Proprietario__c 			= acc.Z_Posta_Elettronica__c,
						Z_Codice_Fiscale_Proprietario__c 	= acc.Z_Codice_Fiscale__c,
						Z_Fax_Proprietario__c 				= acc.Fax,
						//Z_Origine__c impostato a 'e-commerce' dal trigger Asset_BI_BU_Deduplica
						Z_Flag_Titolare_Cliente_Finale__c	= true,//custImp.ISTITOLARECONTR,
						//Il flag di sotto funziona al contrario del precedente
						Z_Flag_Installatore_Titolare__c		= false,//!custImp.ISTITOLARECONTR,
						Status						= custImp.Stato);
	}
	
	static List<Account> recuperaProperietario(Id proprId){
		
		return [select id,Name,Z_Stato_Cliente__c,BillingStreet, BillingState, BillingPostalCode, 
						BillingCountry, BillingCity,Z_Descrizione_Nazione__r.Name,
                		Z_Posta_Elettronica__c, Z_Codice_Fiscale__c, Phone, Fax
				from Account
				where id=:proprId];
	}
	
	static void generaFunzioniImpianto(InputImpianto custImp, Asset imp){
		
		String funzioni = custImp.FUNZIONI;
		if(funzioni!=null){
					
			List<String> listFunz = funzioni.split(',');
			Set<String> setFunz = new Set<String>();
			for(String funz:listFunz)
				setFunz.add(funz);

			//Generazione funzioni da associare all'impianto		 
			List<Z_MH_Funzioni_Impianti__c>	listFunzImp = new List<Z_MH_Funzioni_Impianti__c>();
			for(Z_MH_Funzionalit__c funzMH : [ Select id,Z_Codice__c,Z_Tipo_Impianto__c 
											   from Z_MH_Funzionalit__c
											   where Z_Codice__c IN :setFunz])
				listFunzImp.add(new Z_MH_Funzioni_Impianti__c(Z_Asset__c=imp.Id, 	
															  Z_Funzione__c= funzMH.Id, 
															  Z_Tipo_Impianto__c= funzMH.Z_Tipo_Impianto__c));
						
			//Inserimento funzioni impianto
			if(!listFunzImp.isEmpty())
				insert listFunzImp;							   
		}
	}
	
	static void generaDispositiviImpianto(InputImpianto custImp, Asset imp, String tipoImpianto){
		
		if(custImp.Dispositivi!=null && !custImp.Dispositivi.isEmpty()){
								
			List<Dispositivo> listCustDisp = custImp.Dispositivi;
			Map<String, List<Dispositivo>> mapCustDisp = new Map<String, List<Dispositivo>>();
			
			for(Dispositivo custDisp: listCustDisp)
				if(custDisp.codice!=null)
					if(!mapCustDisp.containsKey(custDisp.codice))
						mapCustDisp.put(custDisp.codice, new List<Dispositivo>{custDisp});
					else
						mapCustDisp.get(custDisp.codice).add(custDisp);

								
			List<Z_Dispositivi_Impianto__c> listDispImp = new List<Z_Dispositivi_Impianto__c>();
			for(Z_Elenco_Dispositivi_Impianti__c edi:[	select Id, Z_Codice__c, Z_Tipo_Impianto__c
														from Z_Elenco_Dispositivi_Impianti__c
														where Z_Codice__c in :mapCustDisp.keySet()]) //and Z_Tipo_Impianto__c=:tipoImpianto])
				for(Dispositivo custDisp: mapCustDisp.get(edi.Z_codice__c))
					listDispImp.add(new Z_Dispositivi_Impianto__c(	Z_Asset__c= imp.Id,
																	Z_Dispositivo__c= edi.Id,
																	Z_Quantita__c = custDisp.qta,
																	Z_Tipo_Impianto__c = edi.Z_Tipo_Impianto__c));
								
			if(!listDispImp.isEmpty())
				insert listDispImp;		
			
		}
	}
	
	static void restituisciDatiImp(Asset imp, DatiImpianto datiImp, Error err){
	
		//Recupero codice impianto
		Asset tmpImp = [select id, Z_Cod_Impianto__c, Description
					 from Asset 
					 where id=:imp.Id];
		
		datiImp.Descrizione = tmpImp.Description;
		datiImp.CodiceImpianto = tmpImp.Z_Cod_Impianto__c;
		datiImp.ID_Impianto_SF = imp.Id;
		err.setMsg('0', Cost.WS_Valid_Code);					
	}
	
	global class InputImpianto{
		
		webservice String 	Id_Impianto_Sf;
		webservice String 	Descr;
		webservice String 	Id_Cliente_Sf;
		webservice String 	Tipologia;
		webservice Date		Data_Install;
		webservice boolean 	Ind_Imp;
		webservice String 	Nazione;
		webservice String 	Provincia;
		webservice String 	Cap;
		webservice String 	Localita;
		webservice String 	Via;
		webservice String 	Funzioni;
		webservice List<Dispositivo> Dispositivi;
		webservice String	Stato;
		
		public InputImpianto(String ID_Impainto_SF, String DESCR,String Id_Cliente_Sf, String TIPOLOGIA,
						Date DATA_INSTALL,boolean IND_IMP, String NAZIONE, String PROVINCIA,
						String 	CAP,String LOCALITA,String VIA, String FUNZIONI,List<Dispositivo> DISPOSITIVI, String stato){
							
			this.Id_Impianto_Sf	= Id_Impianto_Sf;
			this.DESCR 			= DESCR;
			this.Id_Cliente_Sf 	= Id_Cliente_Sf;
			this.TIPOLOGIA 		= TIPOLOGIA;
			this.DATA_INSTALL 	= DATA_INSTALL;
			this.IND_IMP 		= IND_IMP;
			this.NAZIONE 		= NAZIONE;
			this.PROVINCIA 		= PROVINCIA;
			this.CAP 			= CAP;
			this.LOCALITA 		= LOCALITA;
			this.VIA 			= VIA;
			this.FUNZIONI 		= FUNZIONI;
			this.DISPOSITIVI 	= DISPOSITIVI;
			this.Stato			= Stato;
		}             
	}
	
	global class Response {
    	
        webservice Error err;
        webservice DatiImpianto datiImp;
        
        public Response(Error err, DatiImpianto datiImp)
        {
            this.err	= err;
            this.datiImp= datiImp;
        }
    }
    
    global class Dispositivo{
    	
    	webservice String codice;
    	webservice integer qta;	
    }
    
    global class DatiImpianto{
    	
    	webservice String ID_Impianto_SF;
		webservice String CodiceImpianto;
		webservice String Descrizione;

    }

    global class Error {
        
        webservice String code;
        webservice String description;
        
        public void setMsg(String code, String description){
        	
        	this.code = code;
            this.description = description;
        }
    }
}