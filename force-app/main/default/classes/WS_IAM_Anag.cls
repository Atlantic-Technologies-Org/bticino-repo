/**
*	Autore:			Andrea Borsani
*	Data creazione: 28/01/2014
*	Descrizione:	Restituisce le anagrafiche presenti in BIC, utilizzando l'id del record
*					anziché il codice servizi
**/
global class WS_IAM_Anag {

	webservice static List<Anagrafica> SearchAnag(List<String> listRecId){
		
		List<Anagrafica> listAnag = new List<Anagrafica>();
		
		try{
			
			//Controllo che la lista non sia vuota
			if(listRecId==null || listRecId.isEmpty()){
				
				//Messaggio di errore				
				Anagrafica ag = new Anagrafica();
				setError(ag,'-1','Nessun dato di input');
				listAnag.add(ag);
				
			}else{

				Set<String> setAccId = new Set<String>();
				Set<String> setConId = new Set<String>();
				Set<String> setLeaId = new Set<String>();
				
				sObject sObj;
				
				for(String rec: listRecId){
					
					Id tmpId;
					
					try{
						
						tmpId = (Id) rec;
					
					}catch(Exception e){
						
						Anagrafica ag = new Anagrafica();
						setError(ag,'9','ID SF non valido');
						ag.recId = rec;
						listAnag.add(ag);
						
						continue;
					}
						
					sObj = tmpId.getSObjectType().newSObject();
					
					if(sObj instanceof Account)	//L'id fa riferimento ad un account
						setAccId.add(tmpId);
					else
						if(sObj instanceof Contact)	//L'id fa riferimento ad un contatto
							setConId.add(tmpId);
					else
						if(sObj instanceof Lead)	//L'id fa riferimento ad un lead
							setLeaId.add(tmpId);
					else{
							//Tipo di dato non previsto
							Anagrafica ag = new Anagrafica();
							//ag.err = new Error(9,'ID SF non valido');
							setError(ag,'9','ID SF non valido');
							ag.recId = rec;
							listAnag.add(ag);
							
					}
					
				} //for(String rec:
				
				if(!setAccId.isEmpty()){
					
					List<Account> listAcc = [select id, Name, BillingStreet, ADSF__HOUSENUMBER__C, BillingCity, BillingState,
													BillingPostalCode, BillingCountry, Phone, Fax, Z_Posta_Elettronica__c, Z_Stato_Cliente__c
											from Account
											where id in :setAccId
											and isdeleted = false];
					
					
					//Salvataggio in struttura dati da restituire
					for(Account acc: listAcc){
						
						Anagrafica ag = new Anagrafica();
						populateAccount(ag,acc);
						
						listAnag.add(ag);
						
						setAccId.remove(acc.Id);
					}
					
					//Verifico la presenza di record non più esistenti/cancellati
					detectMissingRecords(listAnag, setAccId);
					
				}
				
				//if(!listConId.isEmpty()){
				if(!setConId.isEmpty()){
					
					
					List<Contact> listCon = [select id, FirstName, LastName, Z_Cellulare__c,Z_Email__c,Z_Stato_Nominativo__c,Z_RichiestaCanc__c,
													Account.id, Account.Name, Account.BillingStreet, Account.ADSF__HOUSENUMBER__C, Account.BillingCity, 
													Account.BillingState,Account.BillingPostalCode, Account.BillingCountry, Account.Phone, Account.Fax, 
													Account.Z_Posta_Elettronica__c, Account.Z_Stato_Cliente__c
											from Contact
											where id in :setConId];
					
					//Salvataggio in struttura dati da restituire
					for(Contact con: listCon){
						
						Anagrafica ag = new Anagrafica();
						
						populateContact(ag,con);
						listAnag.add(ag);
						setConId.remove(con.Id);
					}
					
					//Verifico la presenza di record non più esistenti/cancellati
					detectMissingRecords(listAnag, setConId);
				}
				
				//if(!listLeaId.isEmpty()){
				if(!setLeaId.isEmpty()){
					
					List<Lead> listLea = [select id, FirstName, LastName, Company,
											Street, ADSF__HouseNumber__c, City, State,
											PostalCode, Country, Z_Cellulare_Contatto__c, Z_Telefono_Contatto__c, Z_Email__c,
											isConverted, ConvertedAccountId, ConvertedContactId
											from Lead
											where id in :setLeaId];			
					
					//Salvataggio in struttura dati da restituire
					for(Lead lea: listLea){
						
						Anagrafica ag = new Anagrafica();
						
						populateLead(ag,lea);
						listAnag.add(ag);
						setLeaId.remove(lea.Id);
					}
					
					//Verifico la presenza di record non più esistenti/cancellati
					detectMissingRecords(listAnag, setLeaId);
				}
				
			} //else if(listRecId==null ||
		
		}catch(Exception e){
			
			listAnag.clear();
			Anagrafica ag = new Anagrafica();
			setError(ag,'-1','Errore '+e.getMessage());
			listAnag.add(ag);
		}
		
		return listAnag;
	}
	
	static void populateAccount(Anagrafica ag, Account acc){
		
		ag.recId = acc.Id;
		
		if(acc.Z_Stato_Cliente__c==Cost.cliAttivo){
		
			ag.ID_ACC 			= acc.Id;
			ag.NOME_ACC			= acc.Name;
			ag.INDIRIZZO_ACC 	= acc.BillingStreet;
			ag.CIVICO_ACC		= acc.ADSF__HOUSENUMBER__C;
			ag.COMUNE_ACC		= acc.BillingCity;
			ag.PROVINCIA_ACC	= acc.BillingState;
			ag.CAP_ACC			= acc.BillingPostalCode;
			ag.NAZIONE_ACC		= acc.BillingCountry;
			
			ag.TELEFONO_ACC		= acc.Phone;
			ag.FAX_ACC			= acc.Fax;
			ag.EMAIL_ACC		= acc.Z_Posta_Elettronica__c;
			
			setError(ag,'0', Cost.WS_Valid_Code);
		}else
			setError(ag,'6',Cost.WS_Account_NotActive);	
	}
	
	static void populateContact(Anagrafica ag, Contact con){
		
		ag.recId = con.Id;
		
		if(con.Z_Stato_Nominativo__c==Cost.cliAttivo){
			
			if(!con.Z_RichiestaCanc__c){
				
				ag.ID_CON 			= con.Id;
				ag.NOME_CON 		= con.FirstName;
				ag.COGNOME_CON 		= con.LastName;
				ag.CELL_CON			= con.Z_Cellulare__c;
				ag.EMAIL_CON		= con.Z_Email__c;					
				
				ag.ID_ACC 			= con.Account.Id;
				ag.NOME_ACC			= con.Account.Name;
				ag.INDIRIZZO_ACC 	= con.Account.BillingStreet;
				ag.CIVICO_ACC		= con.Account.ADSF__HOUSENUMBER__C;
				ag.COMUNE_ACC		= con.Account.BillingCity;
				ag.PROVINCIA_ACC	= con.Account.BillingState;
				ag.CAP_ACC			= con.Account.BillingPostalCode;
				ag.NAZIONE_ACC		= con.Account.BillingCountry;
				
				ag.TELEFONO_ACC		= con.Account.Phone;
				ag.FAX_ACC			= con.Account.Fax;
				ag.EMAIL_ACC		= con.Account.Z_Posta_Elettronica__c;
				
				setError(ag,'0', Cost.WS_Valid_Code);
				
			}else
				setError(ag,'1', 'Richiesta cancellazione');
		}else
			setError(ag,'6','Contatto non attivo');
	
	}
	
	static void populateLead(Anagrafica ag, Lead lea){
		
		ag.recId 			= lea.Id;
		
		ag.ID_LEA 			= lea.Id;
		ag.NOME_LEA			= lea.FirstName;
		ag.COGNOME_LEA 		= lea.LastName;
		ag.AZIENDA_LEA		= lea.Company;
		
		ag.INDIRIZZO_LEA 	= lea.Street;
		ag.CIVICO_LEA		= lea.ADSF__HouseNumber__c;
		ag.COMUNE_LEA		= lea.City;
		ag.PROVINCIA_LEA	= lea.State;
		ag.CAP_LEA			= lea.PostalCode;
		ag.NAZIONE_LEA		= lea.Country;
		
		ag.TELEFONO_LEA		= lea.Z_Telefono_Contatto__c;
		ag.CELL_LEA			= lea.Z_Cellulare_Contatto__c;
		ag.EMAIL_LEA		= lea.Z_Email__c;
		
		ag.ISCONVERTED_LEA	= lea.IsConverted;
		ag.CONV_ACC_ID		= lea.ConvertedAccountId;
		ag.CONV_CON_ID		= lea.ConvertedContactId;
		
		setError(ag,'0', Cost.WS_Valid_Code);
	}
	
	static void detectMissingRecords(List<Anagrafica> listAnag, Set<String> setRecId){
		
		system.debug('$$$ setRecId '+setRecId);
		for(String recId: setRecId){
						
			Anagrafica ag = new Anagrafica();
			setError(ag,'1',Cost.WS_Rec_Not_Found);
			ag.recId = recId;
			listAnag.add(ag);
		}
		
	}
	
	static void setError(Anagrafica ag, String code, String descr){
		
		ag.Code_error = code;
		ag.Desc_error = descr;
	}
	
	global class Anagrafica{

		webservice String	Code_error;
		webservice String	Desc_error;
		webservice String 	RecId;

		webservice String ID_ACC;
		
		webservice String NOME_ACC;
		webservice String INDIRIZZO_ACC;
		webservice String CIVICO_ACC;
		webservice String COMUNE_ACC;
		webservice String PROVINCIA_ACC;
		webservice String CAP_ACC;
		webservice String NAZIONE_ACC;
		
		webservice String TELEFONO_ACC;
		webservice String FAX_ACC;
		webservice String EMAIL_ACC;
		
		webservice String ID_CON;
		
		webservice String NOME_CON;
		webservice String COGNOME_CON;
		webservice String CELL_CON;
		webservice String EMAIL_CON;
		
		webservice String ID_LEA;
		
		webservice String NOME_LEA;
		webservice String COGNOME_LEA;
		webservice String AZIENDA_LEA;
		
		webservice String INDIRIZZO_LEA;
		webservice String CIVICO_LEA;
		webservice String COMUNE_LEA;
		webservice String PROVINCIA_LEA;
		webservice String CAP_LEA;
		webservice String NAZIONE_LEA;
		
		webservice String TELEFONO_LEA;
		webservice String CELL_LEA;
		webservice String EMAIL_LEA;
		
		webservice boolean ISCONVERTED_LEA;
		webservice Id CONV_ACC_ID;
		webservice Id CONV_CON_ID;

	}
}