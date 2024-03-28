/**
*	Autore:			R. Scarcali
*	Data creazione: 09/11/2015
*	Descrizione:	Inserisce un contratto e relativo ordine di servizio per il portale eCommerce
*	Classi di test:	Test_WebServices_New
**/
global class WS_Contratto_OdS_Insert {
	
    public static Map<String,String> mapCodiceTipoContr = new Map<String,String>{
							//08/03/2016:ABorsani:sostituzione tipo ODS MH
							//'1010'=>'MH - Intervento CAT',
							'1010'=>'MH - Estensione Garanzia',
							'2010'=>'UM - Assistenza on Site F.G.',
							'2020'=>'UM - Assistenza Tecnica',
							'2030'=>'UM - Exchange',
							'2040'=>'UM - Intervento per Verifica Tecnica',
							'2050'=>'UM - Messa in Funzione',
							'2060'=>'UM - Riparazione',
							'2070'=>'UM - Sostituzione F.G.',
							'2080'=>'UM - Visita di Manutenzione Preventiva'
							};
                                        
	webservice static Response insertContrattoConOdS(InputContrattoConOdS inputContrConOdS) {
		
		Error err = new Error();
		DatiContratto datiContr = new DatiContratto();
		DatiOrdineServizio dods = new DatiOrdineServizio();
		Response res = new Response(err, datiContr, dods);
		Savepoint sp;
		
		try {
			system.debug('$$$ inputContrConOdS '+inputContrConOdS);
			
			if(inputContrConOdS==null || String.isBlank(inputContrConOdS.contr_idAccountSF) || String.isBlank(inputContrConOdS.idImpiantoSF)) {
				err.setMsg('8', 'Dati obbligatori');		
			} else {
				// ***********************************************************************************************************
				// *** CONTRATTO *********************************************************************************************
				// ***********************************************************************************************************
				
				system.debug('$$$ inputContrConOdS '+inputContrConOdS);
				
				//Controllo validità account
				Account acc = recuperaCliente(inputContrConOdS.contr_idAccountSF, err);
				if(acc==null)
					return res;
	
				//Controllo validità impianto
				Asset imp = recuperaImpianto(inputContrConOdS.idImpiantoSF, err);
				if(imp==null)
					return res;
				
				//Controllo eventuale codice prodotto acquisito
				Product2 prodAcq;
				if(String.isNotBlank(inputContrConOdS.contr_codiceProdottoAcq)){
					
					prodAcq = recuperaProdotto(inputContrConOdS.contr_codiceProdottoAcq.trim(), err);	// LISTA SERVIZI	
					if(prodAcq==null)
						return res;
				}
				
				//Controllo eventuale codice prodotto UPS
				Product2 prodUPS;
				if(String.isNotBlank(inputContrConOdS.contr_codiceProdottoUPS)) {
					
					prodUPS = recuperaProdotto(inputContrConOdS.contr_codiceProdottoUPS.trim(), err);
					if(prodUPS==null)
						return res;
				}
				 
				boolean isMH, isUPS;
				//isMH = inputContrConOdS.contr_tipologiaContratto!=null && (''+inputContrConOdS.contr_tipologiaContratto).startsWith('10');	//Contratto My Home
				//isUPS = inputContrConOdS.contr_tipologiaContratto!=null && (''+inputContrConOdS.contr_tipologiaContratto).startsWith('20');	//Contratto Metasystem
				isUPS = true; 
				
				//11/02/2016:ABorsani:gestione scadenza contratto
				Prodotto__c prodCS = Prodotto__c.getInstance();
				integer yearExp = prodAcq.Z_Anni_Validita_Servizio__c!=null?
									integer.valueof(prodAcq.Z_Anni_Validita_Servizio__c):
									integer.valueOf(prodCS.Z_AnniValContr__c);

				//22/02/2019: RScarcali 00023141 - CRM-1234 - Rendere l'intervallo di alert dei contratti configurabile
				Utility__c utilCS = Utility__c.getInstance();
				String alertScadenza = utilCS.AlertScadenza__c != null ?
										Util_Decimal.formatLocalValue(utilCS.AlertScadenza__c, 0, Util_Decimal.decimalSep) + ' giorni':
										'90 giorni';


				//
				//Si procede con l'inserimento del contratto
				Contract contr = new Contract(Name						= inputContrConOdS.contr_codiceAttivazione,
											  Z_Codice_Attivazione__c	= inputContrConOdS.contr_codiceAttivazione,
											  Z_Codice_Coupon__c		= inputContrConOdS.codiceCoupon,
											  AccountId					= acc.Id,
											  Z_Impianto__c				= imp.Id,
											  ////Z_Type__c					= inputContrConOdS.contr_tipologiaContratto,
											  Z_Serial_Number_UM__c 	= inputContrConOdS.serialNumber,
											  Z_Prodotto__c				= prodUPS!=null? prodUPS.Id:null,
											  Z_Codice_Prodotto__c		= prodAcq != null ? prodAcq.Id : null,
											  ////Z_Codice_Prodotto_MH__c 	= isMH	?	(prodAcq != null ? prodAcq.Id : null)	:	null,
											  StartDate					= inputContrConOdS.contr_dataInizio,
											  //Z_Data_Scadenza__c		= inputContrConOdS.contr_dataInizio!=null? inputContrConOdS.contr_dataInizio.addYears(1):null,
											  
											  //11/02/2016:ABorsani: getsione scadenza contratto
											  //Z_Data_Scadenza__c		= prodAcq.Z_Anni_Validita_Servizio__c != null ? 
											  //									(inputContrConOdS.contr_dataInizio != null ? 
											  //										(inputContrConOdS.contr_dataInizio.addYears(Integer.valueof(prodAcq.Z_Anni_Validita_Servizio__c))).addDays(-1) : null) 
											  //									: null,
											  Z_Data_Scadenza__c		= (inputContrConOdS.contr_dataInizio != null?
											  									inputContrConOdS.contr_dataInizio.addYears(yearExp).addDays(-1):null),
											  
											  Status					= Cost.CONTRACT_STATUS_BOZZA,
											  Z_Provenienza__c			= Cost.CONTRACT_PROVENIENZA_ECOMM,
											  Z_Intervallo_di_Allert__c	= alertScadenza,
											  
											  //28/08/2015:ABorsani:aggiunto campi
											  Z_Data_Acquisto__c		= inputContrConOdS.contr_dataAcqUPS,
											  //Formattazione data come se fosse GMT per evitare ricalcolo dovuto al fuso orario
											  //https://help.salesforce.com/HTViewHelpDoc?id=formula_using_date_datetime.htm
											  Z_Data_Bolla_Vendita__c	= inputContrConOdS.contr_dataBolla!=null?DateTime.newInstance(inputContrConOdS.contr_dataBolla.date(), inputContrConOdS.contr_dataBolla.time()): null ////,
											  ////Z_Tipologia__c = 'UM - Trimod' //TEMPORANEO!!!
											  );
				system.debug('$$$ contr '+contr);
				
				//Valorizzazione campi titolare impianto
				initTitolareImpianto(contr,imp);
				
				sp = Database.setSavepoint();
				
				insert contr;
				system.debug('##### contr: ' + contr);
				/*
				if(!String.isEmpty(inputContrConOdS.contr_nomeFile) && inputContrConOdS.contr_contenutoFile != null) {
					// Creo l'Attachment
					
					Attachment atcm = new Attachment(	Name = inputContrConOdS.contr_nomeFile,
														body = inputContrConOdS.contr_contenutoFile,
														parentId = contr.Id);
					insert atcm;
				}
				*/
				system.debug('##### contr(2): ' + contr);
				Contract newContr = [select id,	ContractNumber
									 from Contract
									 where id=:contr.Id];
				
				//24/03/2015:ABorsani: rimossa ridenominazione contratto
				//if(String.isBlank(contr.Name))
				//07/04/2015:ABorsani: la ridenominazione del contratto vale per MH
				//if(isMH && String.isBlank(contr.Name))
				//28/09/2015:ABorsani: dal sito eCommerce provengono anche i contratti UPS, per cui se
				//						il codice attivazione è vuoto, si utilizza la numerazione automatica
				if(String.isBlank(contr.Name))
					update new Contract(Id=contr.Id,Name='EC-'+newContr.ContractNumber);
				
				datiContr.idContrattoSF 		= contr.Id;
				datiContr.numeroContratto		= newContr.ContractNumber;
				datiContr.serialNumberContratto = contr.Name;
				
				//err.setMsg('0', Cost.WS_Valid_Code);
				
				// ***********************************************************************************************************
				// *** ORDINE DI SERVIZIO ************************************************************************************
				// ***********************************************************************************************************
				
	        	//Verifico se l'indirizzo dell'impianto coincide con quello del proprietario
	            Z_OrdineServizio__c ods = new Z_OrdineServizio__c(
	                                                Z_Impianto__c       				= imp.Id,
	                                                Z_Cliente__c			        	= imp.Z_Cliente_Finale__c,
	                                                Z_Serial_Number__c  				= inputContrConOdS.serialNumber,
	                                                Z_Prodotto_BT__c			    	= prodUPS !=null ? prodUPS.Id : null,
	                                                //Z_Note__c				           	= inputOds.note,
	                                                Z_Type__c				           	= integer.valueOf(inputContrConOdS.ods_codiceTipoServizio),
	                                                Z_TipoServizio__c				   	= mapCodiceTipoContr.get(inputContrConOdS.ods_codiceTipoServizio),
	                                                Z_Codice_Coupon_Ods__c			 	= inputContrConOdS.codiceCoupon,
	                                                Z_Servizio__c				       	= prodAcq.Id,
	                                                Z_Provenienza__c			    	= Cost.ODS_PROVENIENZA_eCOMM,
	                                                Stato__c          				  	= Cost.ODS_PREVENTIVATO,
	                                                Z_Fax_Intervento__c                 = imp.Z_Fax_Proprietario__c,
	                                                Z_Posta_Elettronica_Intervento__c   = imp.Z_Email_Proprietario__c,
	                                                Z_Societa_Intervento__c             = imp.Z_Ragione_Sociale_Proprietario__c,
	                                                Z_Telefono_Intervento__c            = imp.Z_Telefono_Proprietario__c,
	                                                Z_Fatturazione__c                   = false,
	                                                Z_Contratto__c						= contr.Id,
	                                                Z_Metodo_Pagamento__c				= inputContrConOdS.ods_metodoPagamento,
	                                                Z_Codice_Pagamento__c				= inputContrConOdS.ods_codice_pagamento,
	                                                Z_Scadenza_MAV__c					= inputContrConOdS.ods_scadenzaMav,
	                                                Z_Data_Bolla_Vendita__c	= inputContrConOdS.contr_dataBolla!=null?DateTime.newInstance(inputContrConOdS.contr_dataBolla.date(), inputContrConOdS.contr_dataBolla.time()): null
	                                    );
	                                    
	            if(imp.Z_Flag_Stesso_Indirizzo_Proprietario__c){
	            
	                ods.Z_Indirizzo_Intervento__c   	= imp.Z_Indirizzo_Proprietario__c;
	                ods.Z_Cap_Intervento__c         	= imp.Z_CAP_Proprietario__c;
	                ods.Z_Localita_Intervento__c    	= imp.Z_Localita_Proprietario__c;
	                ods.Z_Provincia_Intervento__c   	= imp.Z_Provincia_Proprietario__c;
	                ods.Z_Nazione_Intervento__c     	= imp.Z_Cliente_Finale__r.Z_Descrizione_Nazione__r.Name!=null?imp.Z_Cliente_Finale__r.Z_Descrizione_Nazione__r.Name:'Italia';
	                ods.Z_Stesso_Indirizzo_Richiedente__c = true;   
	            }else{
	            
	                ods.Z_Indirizzo_Intervento__c   = imp.Z_Indirizzo_Impianto__c;
	                ods.Z_Cap_Intervento__c         = imp.Z_CAP_Impianto__c;
	                ods.Z_Localita_Intervento__c    = imp.Z_Localita_Impianto__c;
	                ods.Z_Provincia_Intervento__c   = imp.Z_Provincia_Impianto__c;
	                ods.Z_Nazione_Intervento__c     = imp.Z_Nazione_Impianto__c;
	            }
	            
	            Util_eCommerce.getContatto(ods);
	            
	            insert ods;
	            
	            res.ordineServizio.idOrdineSF	= ods.Id;
	            res.ordineServizio.numeroODS	= [select Name from Z_OrdineServizio__c where id = :ods.Id].Name;
	            
	            list<Z_RigaOrdineServizio__c> lRigaOdS = new list<Z_RigaOrdineServizio__c>();
	            
	            if (inputContrConOdS.ods_articoli != null) {
	            	
	            	map<String, Product2> mapProductCode_Prd = recuperaMappaProdotti(inputContrConOdS.ods_articoli, err);
	            	system.debug('###### inputContrConOdS.ods_articoli: ' + inputContrConOdS.ods_articoli);
	            	system.debug('###### mapProductCode_Prd: ' + mapProductCode_Prd);
	            	Product2 prdROds;
		            for (Articolo artc :inputContrConOdS.ods_articoli) {
		            	if (mapProductCode_Prd.containsKey(artc.codiceArticoloBT)) {
		            		
		            		prdROds = mapProductCode_Prd.get(artc.codiceArticoloBT);
				            Z_RigaOrdineServizio__c rigaOds = new Z_RigaOrdineServizio__c(
				                                                                        Z_Ordine_di_servizio__c		= ods.Id,
				                                                                        Z_Prezzo_di_Listino__c		= artc.importoOriginale,
				                                                                        Z_Importo__c        		= artc.importoScontato,
				                                                                        Z_Desc_Prodotto__c 		 	= prdROds.Z_Gruppo__r.Name + ' - ' + prdROds.Name,
				                                                                        Z_Prodotto__c       		= prdROds.Id,
				                                                                        Z_RichiestaFatturazione__c	= true);
				            lRigaOdS.add(rigaOds);                                                         	            		
		            	}
		            	
		            }
		        	
	            }

	            insert lRigaOdS;

	            err.setMsg('0', Cost.WS_Valid_Code);
			
			
			} //FINE else

		} catch(Exception e) {
			system.debug('$$$ exception '+e);
			err.setMsg('-1',Cost.WS_Error_DB+': '+e);
			
			if(sp!=null) {
				res = new Response(err, null, null);
				Database.rollback(sp);
			}
				
		}
		
		return res;
	}
	
	//Valorizza i campi di riferimento al titolare dell'impianto
	static void initTitolareImpianto(Contract newContratto, Asset assetOrig) {
		
        newContratto.Z_Ragione_Sociale_Proprietario__c 	= assetOrig.Z_Ragione_Sociale_Proprietario__c;
        newContratto.Z_Cognome_Titolare_Impianto__c 	= assetOrig.Z_Cognome_Cliente_Finale__c;
        newContratto.Z_Nome_Titolare_Impianto__c 		= assetOrig.Z_Nome_Cliente_Finale__c;
        newContratto.Z_Indirizzo_Proprietario__c 		= assetOrig.Z_Indirizzo_Proprietario__c;
        newContratto.Z_CAP_Proprietario__c 				= assetOrig.Z_CAP_Proprietario__c;
        newContratto.Z_Localita_Proprietario__c 		= assetOrig.Z_Localita_Proprietario__c;
        newContratto.Z_Provincia_Proprietario__c 		= assetOrig.Z_Provincia_Proprietario__c;
        newContratto.Z_Telefono_Proprietario__c 		= assetOrig.Z_Telefono_Proprietario__c;
        newContratto.Z_Fax_Proprietario__c 				= assetOrig.Z_Fax_Proprietario__c;
        newContratto.Z_Codice_Fiscale_Proprietario__c 	= assetOrig.Z_Codice_Fiscale_Proprietario__c;
        newContratto.Z_Email_Proprietario__c 			= assetOrig.Z_Email_Proprietario__c;
		
	}
	
	//Verifica la validità del cliente
	static Account recuperaCliente(String accId, Error err) {
		
		Account acc;
		
		List<Account> listAcc = [select id,Name,Z_Stato_Cliente__c,BillingStreet, BillingState, BillingPostalCode, 
										BillingCountry, BillingCity,Z_Descrizione_Nazione__r.Name,
				                		Z_Posta_Elettronica__c, Z_Codice_Fiscale__c, Phone, Fax
								from Account
								where id=:accId];
		
		if(listAcc.isEmpty())
			err.setMsg('1', 'Cliente non trovato');
		else{
			
			if(listAcc[0].Z_Stato_Cliente__c==Cost.cliAttivo)
				acc=listAcc[0];//isValid = true;
			else
				err.setMsg('6', 'Cliente non attivo');
		} //else di if(listAcc.isEmpty())
		
		return acc;
	}
	
	//Verifica la validità dell'impianto
	static Asset recuperaImpianto(String impId, Error err) {
		
		Asset imp;
		List<Asset> listImp = [select id,Status,Z_Cliente_Finale__c,Z_Cognome_Cliente_Finale__c,Z_Nome_Cliente_Finale__c,
										Z_Indirizzo_Proprietario__c,Z_CAP_Proprietario__c,Z_Localita_Proprietario__c,
										Z_Provincia_Proprietario__c,Z_Telefono_Proprietario__c,Z_Fax_Proprietario__c,
										Z_Codice_Fiscale_Proprietario__c,Z_Email_Proprietario__c,Z_Ragione_Sociale_Proprietario__c,
										Z_Flag_Stesso_Indirizzo_Proprietario__c, Z_Indirizzo_Impianto__c, Z_CAP_Impianto__c, 
										Z_Localita_Impianto__c, Z_Provincia_Impianto__c, Z_Nazione_Impianto__c, Z_Cliente_Finale__r.Z_Descrizione_Nazione__r.Name
								from Asset
								where id=:impId];
		if(listImp.isEmpty())
			err.setMsg('1', 'Impianto non trovato');
		else{
			
			if(listImp[0].Status=='1')
				imp=listImp[0];//isValid = true;
			else
				err.setMsg('6', 'Impianto non attivo');
		}
		
		return imp;
	}

    //Verifica la validità del prodotto
    static Product2 recuperaProdotto(String productCode, Error err){
        
        Product2 prod;
        List<Product2> listProd = [select id,isActive, Name, Z_Gruppo__r.Name, Z_Anni_Validita_Servizio__c 
                                    from Product2
                                    where productCode=:productCode];
        
        if(!listProd.isEmpty()){
        
            if(listProd[0].isActive)
                prod = listProd[0];
            else
                err.setMsg('6','Prodotto ['+productCode+'] non attivo');
        }else
            err.setMsg('1','Prodotto ['+productCode+'] non esistente');
        
        return prod;
    }
	
	//Verifica la validità del prodotti
	static map<String, Product2> recuperaMappaProdotti(list<Articolo> listArticoli, Error err) {
		map<String, Product2> mapId_Prod =  new map<String, Product2>();

		if (!listArticoli.isEmpty()) {
			set<String> setCodiceArticoli = new set<String>();
			
			for(Articolo artcl :listArticoli)
				setCodiceArticoli.add(artcl.codiceArticoloBT);
				
			//Creo lista codici affinché la query non sia case sensitive
			List<String> listCodArt = new List<String>(setCodiceArticoli);
			
			List<Product2> listProdInput = [SELECT id, Name, isActive, productCode, Z_Gruppo__r.Name 
									   		FROM Product2
									   		WHERE productCode IN :listCodArt];
			
			if(!listProdInput.isEmpty()) {
				
				for (Product2 prod :listProdInput) {
					if(prod.isActive)
						mapId_Prod.put(prod.productCode, prod);
					else
						err.setMsg('6', 'Prodotto [' + prod.productCode + '] non attivo');				
				}
					
			} else {
				err.setMsg('1', 'Prodotti non esistenti');
			}			
		}
		
		return mapId_Prod;
	}
	
	global class InputContrattoConOdS {
		webservice String	idImpiantoSF;					// ID_IMPIANTO_SF	Testo	Id SF dell’impianto	Z_Impianto
		webservice String	serialNumber; 					// Serial Number UPS	Testo	SN registrato (chiamata WS in esic)	Z_Serial_Number__c o Z_Serial_Number_UM__c
    	webservice String	codiceCoupon;					// Codice Promozione	Da creare

		
		// Campi Contratto *************************************************************************************
		webservice String	contr_idAccountSF;				// Id sf dell’account (recuperato da IAM)	Account
		webservice String	contr_codiceProdottoUPS;		// Articolo prodotto UPS	Testo 	Deve essere un articolo presente su BIC	Z_prodotto__C
		webservice Date		contr_dataInizio;				// StartDate
    	webservice String	contr_codiceProdottoAcq;		// Ricerca  Il codice prodotto dovrà essere presente nella tabella dei prodotti Z_Codice_Prodotto__c
    	webservice Date		contr_dataFine;
    	webservice String	contr_codiceAttivazione;		// Testo	Codice contratto già registrato	Name
		webservice Date		contr_dataAcqUPS;
		webservice DateTime contr_dataBolla;
		/*
		webservice String	contr_nomeFile;
		webservice Blob		contr_contenutoFile;
		*/	
		// Campi Ordine di Servizio ****************************************************************************
        webservice String	ods_descrizione;				// Descrizione Opzionale
        webservice String	ods_codiceTipoServizio;			// Codice tipo di servizio
        //webservice String		ods_codiceArticolo;
        //webservice Decimal	ods_importoOriginale;			// Importo originale
        //webservice Decimal	ods_importoScontato;			// Importo Scontato   
        webservice String	ods_note;						// Note   Opzionale
		webservice String	ods_metodoPagamento;
		webservice String	ods_codice_pagamento;
		webservice Date		ods_scadenzaMav;
		
		webservice list<Articolo> ods_articoli;
	}
	
	global class Error {
        webservice String code;
        webservice String description = '';
        
        public void setMsg(String code, String description) {
        	this.code = code;
            this.description = description + ' ' +  description;
        }
    }

    global class Articolo {
    	webservice String codiceArticoloBT;
		webservice Decimal importoScontato;		
		webservice Decimal importoOriginale;
		//Id idArticoloBTSF;						// Id SF prodotto
    }
    
    global class DatiContratto {
    	webservice String idContrattoSF;			// Id SF contratto
		webservice String numeroContratto;			// Numero contratto
		webservice String serialNumberContratto;	// Name
    }

    global class DatiOrdineServizio {
        webservice String idOrdineSF;
        webservice String numeroODS;
    }
	
	global class Response {
		webservice Error err;
        webservice DatiContratto contratto;
        webservice DatiOrdineServizio ordineServizio;
         
        public Response(Error err, DatiContratto contratto, DatiOrdineServizio dos) {        	
            this.err			= err;
            this.contratto		= contratto;
            this.ordineServizio = dos;
        }
		
	}
	

}