/**
*	Autore:			Andrea Borsani
*	Data creazione: 27/01/2015
*	Descrizione:	Ricerca gli impianti relativi ad un cliente e restituisce gli allegati dei contratti
*	Test class:		Test_WebServices_New, Test_WS_Impianti_Search_Att
**/
global class WS_Impianti_Search_Att {

	static String CLASS_NAME = WS_Impianti_Search_Att.class.getName();

	webservice static Response searchImpianti(String idAccountSF){
		
		String debugPrefix = '### '+CLASS_NAME+'.searchImpianti ';
		
		Error err = new Error();
		List<DatiImpianto> listDatiImp = new List<DatiImpianto>();
		Response res = new Response(err, listDatiImp);
		
		if(String.isnotblank(idAccountSF)){
			
			//27/01/2015:ABorsani:gestione allegati contratto
			Map<Id,DatiContratto> mapContratti = new Map<Id,DatiContratto>();
			
			//01/023/2016:ABorsani:aggiunto controllo
			List<String> listStatusContr = new List<String>{Cost.CONTRACT_STATUS_ATTIVATO, Cost.CONTRACT_STATUS_SCADUTO};
			
			//Estrazione impianti attivi
			//03/02/2015:ABorsani:aggiunto campo Status
			//12/01/2016:ABorsani: aggiunto Name del contratto
			//26/01/2016:ABorsani: aggiunto campi Z_Codice_Prodotto_MH__c, Z_Codice_Prodotto__c
			//24/05/2016:ABorsani:aggiunto campi Z_Codice_Prodotto__r.Name, Z_Codice_Prodotto_MH__r.Name, Z_Tipologia_Servizio__c
			//12/03/2018:ABorsani:aggiunto campi Z_Data_Acquisto__c, Z_Prodotto__r.Name per nuovo sito attivazioni
			List<Asset> listAsset = [SELECT Z_Cod_Impianto__c,Description,Z_Type__c,InstallDate,
											Z_Indirizzo_Impianto__c,Z_Localita_Impianto__c,Z_CAP_Impianto__c,
											Z_Provincia_Impianto__c,Z_Flag_Stesso_Indirizzo_Proprietario__c, Z_Nazione_Impianto__c,
											(SELECT Z_Codice_Attivazione__c, Z_Codice_Coupon__c, Z_Codice_Prodotto__r.ProductCode,
													Z_Prodotto__r.ProductCode, Z_Data_Scadenza__c, StartDate, Z_Serial_Number__c,
													Z_Serial_Number_UM__c, Z_Type__c, Z_Codice_Prodotto_MH__r.ProductCode, Status, Name,
													Z_Codice_Prodotto_MH__c, Z_Codice_Prodotto__c,
													Z_Codice_Prodotto__r.Name, Z_Codice_Prodotto_MH__r.Name, 
													Z_codice_prodotto__r.Z_Tipologia_Servizio__c, Z_Codice_Prodotto_MH__r.Z_Tipologia_Servizio__c,
													Z_Data_Acquisto__c, Z_Prodotto__r.Name
											 FROM	Contratti__r
											 //R.S. 20160202
											 WHERE	status in :listStatusContr
											 ),//where Z_Provenienza__c=:Cost.CONTRACT_PROVENIENZA_ECOMM),		
											(SELECT	Id, Z_Data_Apertura_Intervento_CAT__c,
													Z_Serial_Number__c, Z_ImportoFatturato__c, 
													Z_Codice_Coupon_Ods__c,Z_TipoServizio__c,
													Z_Prodotto_BT__r.ProductCode,Z_Servizio__r.ProductCode,
													Z_Importo__c, Z_Note__c,Z_Type__c 
											FROM	Ordini_di_servizio__r
											),//where Z_Provenienza__c=:Cost.ODS_PROVENIENZA_eCOMM),
											(SELECT Z_Funzione__r.Z_Codice__c
											 FROM	Funzioni_Impianti_MH__r),
											(SELECT	Z_Dispositivo__r.Z_Codice__c, Z_Quantita__c
											 FROM	Dispositivi_Impianti__r)
									  FROM	Asset
									  WHERE	Z_Cliente_Finale__c= :idAccountSF AND
									  		status='1'];
									  		//and Z_Origine__c=:Cost.ASSET_ORIGINE_eCOMM];		
			
			if(!listAsset.isEmpty()){
				
				DatiImpianto di;
				DatiContratto dContr;
				
				Set<String> setNaz		= new Set<String>();
				List<String> listNaz	= new List<String>();
				
				for(Asset imp: listAsset) {
					if (imp.Z_Nazione_Impianto__c != null) {
						
						if (!setNaz.contains(imp.Z_Nazione_Impianto__c)) {
							setNaz.add(imp.Z_Nazione_Impianto__c);
							listNaz.add(imp.Z_Nazione_Impianto__c);
						}
					}
				}
					
				//Mappe utilizzate per trovare la corrispondenza della nazione in base al nome o tramite codice
				Map<String,Z_Nazione__c> mapNazioneNome		= new Map<String,Z_Nazione__c>();
				Map<String,Z_Nazione__c> mapNazioneCodice	= new Map<String,Z_Nazione__c>();
			
				system.debug(debugPrefix+'listNaz '+listNaz);
				if(!setNaz.isEmpty()) {
					for (Z_Nazione__c naz : [
							SELECT	id, Name, Z_Codice__c
							FROM	Z_Nazione__c
							WHERE	Name in :listNaz or Z_Codice__c in :listNaz
					]) {
						mapNazioneNome.put(naz.Name.toLowerCase(), naz);
						mapNazioneCodice.put(naz.Z_Codice__c.toLowerCase(), naz);
					}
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
					system.debug(debugPrefix+'nazione '+nazione);
					system.debug(debugPrefix+'mapNazioneNome.containsKey(nazione) '+mapNazioneNome.containsKey(nazione));
					system.debug(debugPrefix+'mapNazioneCodice.containsKey(nazione) '+mapNazioneCodice.containsKey(nazione));
					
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
							//06/11/2023:ABorsani: sostituita per BICSWT-1710 - Contratti - I codici contratto MH formati da lettere non sono visibili sul sito MyBT
							//dContr.codiceAttivazione 	= String.isNotBlank(contr.Z_Codice_Attivazione__c)? contr.Z_Codice_Attivazione__c : contr.Name;
							dContr.codiceAttivazione 	= String.isNotBlank(contr.Z_Codice_Attivazione__c) && contr.Z_Codice_Attivazione__c.isNumeric()?
															contr.Z_Codice_Attivazione__c:
															contr.Name;
							//
							
							dContr.codiceCoupon			= contr.Z_Codice_Coupon__c;
							
							//26/01/2016:ABorsani:sostituita logica per prodotti MH
							//dContr.codiceProdottoAcq	= isMH? contr.Z_Codice_Prodotto_MH__r.ProductCode : 
							//									(isUPS?contr.Z_Codice_Prodotto__r.ProductCode:null);					
							dContr.codiceProdottoAcq	= (contr.Z_Codice_Prodotto_MH__c!=null? contr.Z_Codice_Prodotto_MH__r.ProductCode:
																(contr.Z_Codice_Prodotto__c!=null? contr.Z_Codice_Prodotto__r.ProductCode: null)
															);
							
							//12/03/2018:ABorsani: ripristinato per nuovo sito attivazioni
							dContr.descrProdottoAcq		= String.isNotBlank(contr.Z_Codice_Prodotto_MH__r.ProductCode)?contr.Z_Codice_Prodotto_MH__r.Name:
															contr.Z_Codice_Prodotto__r.Name;
							//
							
							dContr.codiceProdottoUPS	= contr.Z_Prodotto__r.ProductCode;
							
							//12/03/2018:ABorsani:aggiunto per nuovo sito attivazioni
							dContr.descrProdottoUPS		= contr.Z_Prodotto__r.Name;
							dContr.dataAcquisto			= contr.Z_Data_Acquisto__c;
							//
							
							dContr.dataFine				= contr.Z_Data_Scadenza__c;
							dContr.dataInizio			= contr.StartDate;
							
							//24/05/2016:ABorsani:rimozione controllo tipologia
							dContr.serialNumber			= //isUPS?contr.Z_Serial_Number_UM__c:null;
														contr.Z_Serial_Number_UM__c;
														
							//dContr.tipologiaContratto	= integer.valueOf(contr.Z_Type__c);
							dContr.tipologiaContratto	= contr.Z_codice_prodotto__c != null ? 
															integer.valueOf(contr.Z_codice_prodotto__r.Z_Tipologia_Servizio__c) : 
															(contr.Z_Codice_Prodotto_MH__c!=null? integer.valueOf(contr.Z_Codice_Prodotto_MH__r.Z_Tipologia_Servizio__c):
															null); //R.S. 20160202
							dContr.stato				= contr.Status; 
							
							di.contratto.add(dContr);
							
							//27/01/2015:ABorsani:gestione allegati contratto
							mapContratti.put(contr.id, dContr);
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
						
						for(Z_MH_Funzioni_Impianti__c funzImp: imp.Funzioni_Impianti_MH__r) {
							if (!isFirst) {
								funzioni += ',' + funzImp.Z_Funzione__r.Z_Codice__c;
							}else {
								
								funzioni = funzImp.Z_Funzione__r.Z_Codice__c;
								isFirst = false;
							}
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
				
				system.debug(debugPrefix+'mapContratti '+mapContratti);
				//27/01/2015:gestione allegati contratto
				if(!mapContratti.isEmpty()){
					
					DatiContratto dc;
					List<Z_CodiciContratto__c> listCodContr;
					Z_CodiciContratto__c codContr;
					
					Set<Id> setAttach = new Set<Id>();

					//21/01/2022:ABorsani:added for BICSWT-1269 SITO ATTIVAZIONI: Contratti - Problemi generazione e visualizzazione file
					Set<String> setContrName = new Set<String>();
					//
					
					//I campi binary non possono essere estratti nelle query innestate pertanto 
					//1) recupero l'id dell'allegato
					//2) con un'altra query recupero il body dell'allegato
					//
					//12/03/2018:ABorsani:aggiunta query sui codici contratto per nuovo sito attivazioni
					//21/01/2022:ABorsani:added field Name for BICSWT-1269 SITO ATTIVAZIONI: Contratti - Problemi generazione e visualizzazione file
					for(Contract contr: [SELECT id, Name,
												(SELECT Id
												 FROM	Attachments
												 ORDER BY createddate
												 LIMIT 1),
												 (SELECT	Z_TipoContratto__c, Z_TipoServizio__c,
												 			Z_Richiesta__r.Z_DescServ__c
												 FROM		Codice_Contratto__r)
					                     FROM	Contract
					                     WHERE	id in :mapContratti.keySet()]){
					                     	
						if(!contr.Attachments.isEmpty()) {
							setAttach.add(contr.Attachments[0].Id);
						}
						//21/01/2022:ABorsani:added for BICSWT-1269 SITO ATTIVAZIONI: Contratti - Problemi generazione e visualizzazione file
						else{
							setContrName.add(contr.Name);
						}
						//

						//12/03/2018:ABorsani:aggiunto per nuovo sito attivazioni
						dc 					= mapContratti.get(contr.Id);
						listCodContr		= contr.Codice_Contratto__r;
						
						if(!listCodContr.isEmpty()){
							
							codContr = listCodContr[0];
							
							dc.tipoContratto 		= (String.isNotBlank(codContr.Z_TipoContratto__c)? integer.valueOf(codContr.Z_TipoContratto__c): null);
							dc.tipoServizio			= (String.isNotBlank(codContr.Z_TipoServizio__c)? integer.valueOf(codContr.Z_TipoServizio__c) : null);
							dc.descrTipoContratto 	= codContr.Z_Richiesta__r.Z_DescServ__c;
						}
						//
						
					} //for(Contract contr
					
					if(!setAttach.isEmpty()) {
						for (Attachment att : [
								SELECT	id, ParentId, Name, /*ContentType,*/ BodyLength, Body
								FROM	Attachment
								WHERE	id in :setAttach
						]) {
							
							//Inizializzazione dati file
							File doc		= new File();
							doc.Name		= att.Name;
							doc.BodyLength	= att.BodyLength;
							doc.Body		= att.Body;
							
							system.debug(debugPrefix + 'doc.Name ' + doc.Name);
							
							//Aggiunta dell'allegato nei risultati
							mapContratti.get(att.ParentId).allegato = doc;
						}
					}

					//21/01/2022:ABorsani:added to retrieve PDF from files
					// 						BICSWT-1269 SITO ATTIVAZIONI: Contratti - Problemi generazione e visualizzazione file
					retrievePDFFiles(setContrName, mapContratti);
					//
					
				} //if(!mapContratti.isEmpty())
				
				err.setMsg('0', Cost.WS_Valid_Code);
            }else{
				err.setMsg('1', Cost.WS_Rec_Not_Found);
                system.debug('No assets found, err returned: '+err);
			}
		}else {
			err.setMsg('8', 'Dati Obbligatori');
		}

		system.debug(debugPrefix+'Limits.getHeapSize() '+Limits.getHeapSize());
		system.debug(debugPrefix+'Limits.getLimitHeapSize() '+Limits.getLimitHeapSize());

		return res;
	}

	//21/01/2022:ABorsani:added to retrieve PDF from files
	// 						BICSWT-1269 SITO ATTIVAZIONI: Contratti - Problemi generazione e visualizzazione file
	static void retrievePDFFiles(Set<String> setContrName, Map<Id, DatiContratto> mapContratti) {

		String debugPrefix = '### '+CLASS_NAME+'.retrievePDFFiles ';
		
		if (!setContrName.isEmpty()) {

			system.debug(debugPrefix+'mapContratti.keySet() '+mapContratti.keySet()+
							' - setContrName '+setContrName);

			List<ContentDocumentLink> listCDL = [	SELECT	id, ContentDocument.Id, LinkedEntityId,
															contentDocument.LatestPublishedVersionId, contentdocument.Title
													FROM	ContentDocumentLink
													WHERE	LinkedEntityId in :mapContratti.keySet()];

			if(!listCDL.isEmpty()){

				Map<Id, ContentDocumentLink> mapFilePDFCDL = new Map<Id, ContentDocumentLink>();

				String tmpName;
				for (ContentDocumentLink cdl : listCDL) {

					tmpName = cdl.contentdocument.Title.removeEndIgnoreCase('.pdf');
					system.debug(debugPrefix+'tmpName '+tmpName+
							' - setContrName '+setContrName);

					if(setContrName.contains(tmpName)) {

						mapFilePDFCDL.put(cdl.contentDocument.LatestPublishedVersionId, cdl);
					}
				}

				if(!mapFilePDFCDL.isEmpty()) {

					Id contrIdTmp;

					for (ContentVersion cvPDF : [
							SELECT id, FirstPublishLocationId, Title, ContentSize, VersionData
							FROM ContentVersion
							WHERE id in :mapFilePDFCDL.keySet()
					]) {

						//Inizializzazione dati file
						File doc		= new File();
						doc.Name		= cvPDF.Title.removeEndIgnoreCase('.pdf');
						doc.BodyLength	= cvPDF.ContentSize;
						doc.Body		= CVPDF.VersionData;

						contrIdTmp = mapFilePDFCDL.get(cvPDF.Id).LinkedEntityId;

						system.debug(debugPrefix+'doc.Name ' + doc.Name+
									' - cvPDF.Id '+cvPDF.Id+' - contrIdTmp '+contrIdTmp);

						//Aggiunta dell'allegato nei risultati
						if(mapContratti.containsKey(contrIdTmp)) {
							mapContratti.get(contrIdTmp).allegato = doc;
						}
					}
				}
			}
		}
	}
	//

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
    	
    	webservice integer tipologiaContratto;	// Numerico	MH - Gar. Estese a Pagamento (e-comm)	Z_Tipologia
    	webservice String serialNumber;			// Testo	SN registrato (chiamata WS in esic)	Z_Serial_Number__c o Z_Serial_Number_UM__c
    	webservice String codiceProdottoUPS;	// Articolo prodotto UPS	Testo 	Deve essere un articolo presente su BIC	Z_prodotto__C
    	webservice Date	dataInizio;				// StartDate
    	webservice String codiceProdottoAcq;	// Ricerca	Il codice prodotto dovrà essere presente nella tabella dei prodotti	Z_Codice_Prodotto__c
    	webservice Date dataFine;				// Da calcolare sulla base della Data Inizio + 5	Z_Data_Scadenza
    	webservice String codiceCoupon;			// Codice Promozione
    	webservice String codiceAttivazione;	// Testo	Codice contratto già registrato	Name
		
		//12/03/2018:ABorsani:ripriatinato per nuovo sito attivazioni
		webservice String descrProdottoAcq; 	// Nome dell'articolo acquistato
		//
		
    	//03/02/2015:ABorsani:gestione allegati contratto
    	webservice String stato;
    	
    	//27/01/2015:ABorsani:gestione allegati contratto
    	webservice File allegato;
    	
    	//12/03/2018:ABorsani: aggiunte per nuovo sito attivazioni
    	webservice integer 	tipoContratto;		//Recuperato dal codice contratto
    	webservice integer 	tipoServizio;		//Recuperato dal codice contratto
    	webservice String 	descrTipoContratto;	//Recuperato dalla richiesta codice contratto
    	//webservice String 	descrProdottoContratto;
    	webservice String 	descrProdottoUPS;	//Nome articolo UPS
    	webservice Date 	dataAcquisto;		//Data acquisto presente sul contratto
    	//
    }
    
    //27/01/2015:ABorsani:gestione allegati contratto
    global class File{
    	
    	webservice String 	Name;
    	//webservice String ContentType;
    	webservice integer 	BodyLength;
    	webservice Blob 	Body; 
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