/**
*	Autore:			R. Scarcali
*	Data creazione: 14/12/2015
*	Descrizione:	Restituisce le fatture legate a un Ordine di Servizio (OdS)
*
**/

global class WS_Richiesta_PDF {
    
    webservice static Response fattureODS(Request rqs) {
		Error err = new Error();
		DatiOrdineServizio dos_resp;
		list<Fattura> fattureOdS_out;
			
		system.debug('$$$ rqs'+rqs);
		if (rqs == null || String.isBlank(rqs.idOdS)) {
			err.setMsg('8', 'Dati obbligatori');
		} else {
			list<Z_FatturaODS__c> listaFattureODS = [SELECT id, Z_NumFattura__c, Z_ImportoFattura__c, Z_DataFattura__c, Z_DataPagamento__c,
													 (select Id from Attachments)
													 FROM Z_FatturaODS__c
													 WHERE Z_OrdineServizio__c = :rqs.idOdS];
			
			system.debug('###### listaFattureODS: ' + listaFattureODS);
			if (!listaFattureODS.isEmpty()) {
				dos_resp = new DatiOrdineServizio();
				
				Map<Id, Z_FatturaODS__c>	mappaFattureOdS	= new Map<Id, Z_FatturaODS__c>(listaFattureODS);
				Map<Id, Attachment>			mappaAttachment	= new Map<Id, Attachment>([select Id, name, body
																						from Attachment
																						where parentid in :mappaFattureOdS.keyset()]);
				system.debug('###### mappaAttachment: ' + mappaAttachment);
				
				dos_resp.idOrdineSF = rqs.idOdS;
				Z_OrdineServizio__c ordineDiServizio = [select name from Z_OrdineServizio__c where id = :rqs.idOdS];
				dos_resp.numeroODS = ordineDiServizio != null ? ordineDiServizio.name : null;
				
				fattureOdS_out = new list<Fattura>();
				
				for (Z_FatturaODS__c fODS :listaFattureODS) {
					Fattura fattTemp = new Fattura();
					fattTemp.numeroFattura			= fODS.Z_NumFattura__c;
					fattTemp.importoFattura			= fODS.Z_ImportoFattura__c;
					fattTemp.dataFattura			= fODS.Z_DataFattura__c;
					fattTemp.dataPagamentoFattura	= fODS.Z_DataPagamento__c;
					
					if (!fODS.Attachments.isEmpty()) {
						Attachment atc = mappaAttachment.get(fODS.Attachments.get(0).Id);
						fattTemp.nomeFile		= atc.name;
						fattTemp.contenutoFile	= atc.body;						
					}
					
					fattureOdS_out.add(fattTemp);
				}
				
				dos_resp.ods_fatture = fattureOdS_out;
				err.setMsg('0', Cost.WS_Valid_Code);
				
			} else {
				err.setMsg('8', Cost.WS_Rec_Not_Found);
			}
													 
		}
		
    	return new Response(err, dos_resp);
    }
    
    global class Request {
    	webservice String	idOdS;
    }

	global class Error {
        webservice String code;
        webservice String description = '';
        
        public void setMsg(String code, String description) {
        	this.code = code;
            this.description = description;
        }
    }

    global class DatiOrdineServizio {
        webservice String idOrdineSF;
        webservice String numeroODS;
        
        webservice list<Fattura> ods_fatture;
    }

    global class Fattura {
    	webservice String	numeroFattura;
		webservice Decimal	importoFattura;		
		webservice Date		dataFattura;
		webservice Date		dataPagamentoFattura;
		webservice String	nomeFile;
		webservice Blob		contenutoFile;
    }

	global class Response {
		webservice Error err;
        webservice DatiOrdineServizio ordineServizio;
         
        public Response(Error err, DatiOrdineServizio dos) {        	
            this.err			= err;
            this.ordineServizio = dos;
        }
		
	}
    
    
}