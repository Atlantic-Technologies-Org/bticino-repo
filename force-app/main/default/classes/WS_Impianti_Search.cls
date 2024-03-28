/**
*	Autore:			Andrea Borsani
*	Data creazione: 27/05/2014
*	Descrizione:	Ricerca gli impianti relativi ad un cliente
*
**/
global class WS_Impianti_Search {

	webservice static Response searchImpianti(String idAccountSF){
		
		Error err = new Error();
		List<DatiImpianto> listDatiImp = new List<DatiImpianto>();
		Response res = new Response(err, listDatiImp);
		
		if(idAccountSF!=null){
			
			//01/023/2016:ABorsani:aggiunto controllo
			List<String> listStatusContr = new List<String>{Cost.CONTRACT_STATUS_ATTIVATO, Cost.CONTRACT_STATUS_SCADUTO};
			
			//Estrazione impianti attivi
			List<Asset> listAsset = [Select Z_Cod_Impianto__c,Description,Z_Type__c,InstallDate,
											Z_Indirizzo_Impianto__c,Z_Localita_Impianto__c,Z_CAP_Impianto__c,
											Z_Provincia_Impianto__c,Z_Flag_Stesso_Indirizzo_Proprietario__c, Z_Nazione_Impianto__c,
											
											//12/01/2016:ABorsani: aggiunto Name del contratto
											//24/05/2016:ABorsani:aggiunto campi Z_Codice_Prodotto__r.Name e Z_Codice_Prodotto_MH__r.Name
											(Select Z_Codice_Attivazione__c, Z_Codice_Coupon__c, Z_Codice_Prodotto__r.ProductCode,
													Z_Prodotto__r.ProductCode, Z_Data_Scadenza__c, StartDate, Z_Serial_Number__c,
													Z_Serial_Number_UM__c, Z_Type__c, Z_Codice_Prodotto_MH__r.ProductCode, Name,
													Z_Codice_Prodotto__r.Name, Z_Codice_Prodotto_MH__r.Name,
													Z_codice_prodotto__r.Z_Tipologia_Servizio__c, Z_Codice_Prodotto_MH__r.Z_Tipologia_Servizio__c
											 From Contratti__r //R.S. 20160202
											 where status in :listStatusContr 
											 ),//where Z_Provenienza__c=:Cost.CONTRACT_PROVENIENZA_ECOMM),		
											(Select Id, Z_Data_Apertura_Intervento_CAT__c, 
													Z_Serial_Number__c, Z_ImportoFatturato__c, 
													Z_Codice_Coupon_Ods__c,Z_TipoServizio__c,
													Z_Prodotto_BT__r.ProductCode,Z_Servizio__r.ProductCode,
													Z_Importo__c, Z_Note__c,Z_Type__c 
											From Ordini_di_servizio__r
											),//where Z_Provenienza__c=:Cost.ODS_PROVENIENZA_eCOMM),
											(Select Z_Funzione__r.Z_Codice__c From Funzioni_Impianti_MH__r), 
											(Select Z_Dispositivo__r.Z_Codice__c, Z_Quantita__c 
											From Dispositivi_Impianti__r) 
									  From Asset
									  where Z_Cliente_Finale__c= :idAccountSF and status='1']; 
									  		//and Z_Origine__c=:Cost.ASSET_ORIGINE_eCOMM];		
			
			if(!listAsset.isEmpty()){
				
				DatiImpianto di;
				DatiContratto dContr;
				
				Set<String> setNaz = new Set<String>();
				List<String> listNaz = new List<String>();
				for(Asset imp: listAsset)
					if(imp.Z_Nazione_Impianto__c!=null){
						
						if(!setNaz.contains(imp.Z_Nazione_Impianto__c)){
							setNaz.add(imp.Z_Nazione_Impianto__c);
							listNaz.add(imp.Z_Nazione_Impianto__c);
						}
					}
					
				//Mappe utilizzate per trovare la corrispondenza della nazione in base al nome o tramite codice
				Map<String,Z_Nazione__c> mapNazioneNome = new Map<String,Z_Nazione__c>();
				Map<String,Z_Nazione__c> mapNazioneCodice = new Map<String,Z_Nazione__c>();
			
				system.debug('$$$ listNaz '+listNaz);
				if(!setNaz.isEmpty())
					for(Z_Nazione__c naz: [select id,Name, Z_Codice__c
											from Z_Nazione__c
											where Name in :listNaz or Z_Codice__c in :listNaz]){
						mapNazioneNome.put(naz.Name.toLowerCase(), naz);
						mapNazioneCodice.put(naz.Z_Codice__c.toLowerCase(), naz);
					}
				
				String nazione;
				
				for(Asset imp :listAsset){	//Valorizzazione dati impianto
					
					di = new DatiImpianto();
					
					di.id_impianto_sf	= imp.id;
					di.Ind_Imp			= imp.Z_Flag_Stesso_Indirizzo_Proprietario__c?'1':'0';
					di.cap 				= imp.Z_CAP_Impianto__c;
					di.codiceImpianto 	= imp.Z_Cod_Impianto__c;
					di.dataAttivazione	= imp.InstallDate;
					di.descrizione		= imp.Description;
					di.localita			= imp.Z_Localita_Impianto__c;
					
					nazione 			= imp.Z_Nazione_Impianto__c!=null? imp.Z_Nazione_Impianto__c.toLowerCase(): null;
					system.debug('$$$ nazione '+nazione);
					system.debug('$$$ mapNazioneNome.containsKey(nazione) '+mapNazioneNome.containsKey(nazione));
					system.debug('$$$ mapNazioneCodice.containsKey(nazione) '+mapNazioneCodice.containsKey(nazione));
					
					di.nazione			= nazione!=null?
												(mapNazioneNome.containsKey(nazione)? mapNazioneNome.get(nazione).Z_Codice__c: 
														(mapNazioneCodice.containsKey(nazione)? mapNazioneCodice.get(nazione).Z_Codice__c:
														null)
												): null;
												 
					di.provincia		= imp.Z_Provincia_Impianto__c;
					di.tipoImpianto		= imp.Z_Type__c;
					di.via				= imp.Z_Indirizzo_Impianto__c;
					
					if(!imp.Contratti__r.isEmpty()){	//Valorizzazione dati contratto
						
						di.contratto = new List<DatiContratto>();
						
						boolean isMH, isUPS;
						for(Contract contr: imp.Contratti__r){
							
							//24/05/2016:ABorsani:rimozione controllo tipologia
							//isMH = contr.Z_Type__c!=null && (''+contr.Z_Type__c).startsWith('10');	//Contratto My Home
							//isUPS = contr.Z_Type__c!=null && (''+contr.Z_Type__c).startsWith('20');	//Contratto Metasystem
							
							dContr = new DatiContratto();
							//12/01/2016:ABorsani: se codice attivazione è vuoto, come per MH, si restituisce il nome del contratto generato in BIC
							dContr.codiceAttivazione 	= String.isNotBlank(contr.Z_Codice_Attivazione__c)? contr.Z_Codice_Attivazione__c : contr.Name;
							dContr.codiceCoupon			= contr.Z_Codice_Coupon__c;
							
							//24/05/2016:ABorsani:rimozione controllo tipologia
							dContr.codiceProdottoAcq	= //isMH? contr.Z_Codice_Prodotto_MH__r.ProductCode : 
															//	(isUPS?contr.Z_Codice_Prodotto__r.ProductCode:null);
															String.isNotBlank(contr.Z_Codice_Prodotto_MH__r.ProductCode)? contr.Z_Codice_Prodotto_MH__r.ProductCode: 
															contr.Z_Codice_Prodotto__r.ProductCode;
							dContr.codiceProdottoUPS	= contr.Z_Prodotto__r.ProductCode;
							dContr.dataFine				= contr.Z_Data_Scadenza__c;
							dContr.dataInizio			= contr.StartDate;
							
							//dContr.descrProdottoUAcq		= String.isNotBlank(contr.Z_Codice_Prodotto_MH__r.ProductCode)?contr.Z_Codice_Prodotto_MH__r.Name:
							//								contr.Z_Codice_Prodotto__r.Name;
							
							//24/05/2016:ABorsani:rimozione controllo tipologia
							dContr.serialNumber			= //isUPS?contr.Z_Serial_Number_UM__c:null;
														contr.Z_Serial_Number_UM__c;
							//dContr.tipologiaContratto	= integer.valueOf(contr.Z_Type__c); //R.S. 20160202 
							dContr.tipologiaContratto	= contr.Z_codice_prodotto__c != null ? 
															integer.valueOf(contr.Z_codice_prodotto__r.Z_Tipologia_Servizio__c) : 
															(contr.Z_Codice_Prodotto_MH__c!=null? integer.valueOf(contr.Z_Codice_Prodotto_MH__r.Z_Tipologia_Servizio__c):
															null); //R.S. 20160202
							di.contratto.add(dContr);
						}
					}
					
					if(!imp.Dispositivi_Impianti__r.isEmpty()){	//Valorizzazione dispositivi
						
						di.dispositivo = new List<Dispositivo>();
						Dispositivo disp;
						for(Z_Dispositivi_Impianto__c dispImp: imp.Dispositivi_Impianti__r){
							
							disp = new Dispositivo();
							disp.codice = dispImp.Z_Dispositivo__r.Z_Codice__c; 
							disp.qta	= dispImp.Z_Quantita__c!=null?integer.valueOf(dispImp.Z_Quantita__c):0;
							
							di.dispositivo.add(disp);
						}
					}
					
					if(!imp.Funzioni_Impianti_MH__r.isEmpty()){	//Elenco funzioni impianto
						
						String funzioni;
						boolean isFirst = true;
						for(Z_MH_Funzioni_Impianti__c funzImp: imp.Funzioni_Impianti_MH__r)
							if(!isFirst)
								funzioni +=','+funzImp.Z_Funzione__r.Z_Codice__c;
							else{
								
								funzioni = funzImp.Z_Funzione__r.Z_Codice__c;
								isFirst = false;
							}

						di.funzioni = funzioni;
					}
					
					if(!imp.Ordini_di_servizio__r.isEmpty()){	//Valorizzazione ordini di servizio
						
						di.ordineServizio = new List<DatiOrdineServizio>();
						DatiOrdineServizio dos;
						boolean isUPS;
						for(Z_OrdineServizio__c os: imp.Ordini_di_servizio__r){
							
							dos = new DatiOrdineServizio();
							
							isUPS 	= os.Z_TipoServizio__c!=null && os.Z_TipoServizio__c.startsWith('UM -');
							
							dos.serialNumber 		= isUPS?os.Z_Serial_Number__c:null;//	NULL se MYHOME, Serial NUMBER DEL SINGOLO ups
							dos.descrizione 		= os.Z_Prodotto_BT__r.ProductCode;//Descrizione	Opzionale
							dos.codiceTipoServizio 	= ''+os.Z_Type__c;//Codice tipo di servizio
							dos.codiceArticolo 		= os.Z_Servizio__r.ProductCode;
							dos.codiceCoupon 		= os.Z_Codice_Coupon_Ods__c;//Codice Coupon	Opzionale
							dos.importoOriginale	= os.Z_Importo__c;//Importo originale
							dos.importoScontato		= os.Z_ImportoFatturato__c;//Importo Scontato	
							dos.note 				= os.Z_Note__c ;//Note	Opzionale

							di.ordineServizio.add(dos);
						}
					}
					
					listDatiImp.add(di);
				} //for(Asset imp :
				
				err.setMsg('0', Cost.WS_Valid_Code);
			}else
				err.setMsg('1', Cost.WS_Rec_Not_Found);
		}else
			err.setMsg('8', 'Dati Obbligatori');

		return res;
	}
	
	global class Response {
    	
        webservice Error err;
        webservice List<DatiImpianto> listDatiImp;
        
        public Response(Error err, List<DatiImpianto> listDatiImp)
        {
            this.err		= err;
            this.listDatiImp= listDatiImp;
        }
    }
    
    global class Error {
        
        webservice String code;
        webservice String description;
        
        public void setMsg(String code, String description){
        	
        	this.code = code;
            this.description = description;
        }
    }
    
    global class Dispositivo{
    	
    	webservice String codice;
    	webservice integer qta;	
    }
    
    global class DatiImpianto{
    	
		webservice String codiceImpianto;
		webservice String descrizione;
		webservice String tipoImpianto;
		webservice Date	  dataAttivazione;
		webservice String id_impianto_sf;
		
		webservice String Ind_Imp;
		webservice String nazione;
		webservice String provincia;
		webservice String cap;
		webservice String localita;
		webservice String via;
		webservice String funzioni;
		webservice List<Dispositivo> dispositivo;
		webservice List<DatiContratto> contratto;
		webservice List<DatiOrdineServizio> ordineServizio;
		
    }
    
    global class DatiContratto{
    	
    	webservice integer tipologiaContratto;//	Numerico	MH - Gar. Estese a Pagamento (e-comm)	Z_Tipologia
    	webservice String serialNumber;//	Testo	SN registrato (chiamata WS in esic)	Z_Serial_Number__c o Z_Serial_Number_UM__c
    	webservice String codiceProdottoUPS;//Articolo prodotto UPS	Testo 	Deve essere un articolo presente su BIC	Z_prodotto__C
    	webservice Date	dataInizio;//			StartDate
    	webservice String codiceProdottoAcq;//	Ricerca	Il codice prodotto dovrà essere presente nella tabella dei prodotti	Z_Codice_Prodotto__c
    	webservice Date dataFine;//		Da calcolare sulla base della Data Inizio + 5	Z_Data_Scadenza
    	webservice String codiceCoupon;//		Codice Promozione	Da creare
    	webservice String codiceAttivazione;//	Testo	Codice contratto già registrato	Name
    	//webservice String descrProdottoUAcq; //Nome dell'articolo UPS
    }
	
	global class DatiOrdineServizio{
		
		webservice String serialNumber;//	NULL se MYHOME, Serial NUMBER DEL SINGOLO ups
		webservice String descrizione;//Descrizione	Opzionale
		webservice String codiceTipoServizio;//Codice tipo di servizio
		webservice String codiceArticolo;
		webservice String codiceCoupon;//Codice Coupon	Opzionale
		webservice Decimal importoOriginale;//Importo originale
		webservice Decimal importoScontato;//Importo Scontato	
		webservice String note;//Note	Opzionale
			
	}
	
}