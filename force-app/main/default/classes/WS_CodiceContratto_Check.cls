/**
*	Autore:			Andrea Borsani
*	Data creazione: 06/05/2016
*	Descrizione:	Verifica la disponibilità del codice contratto.
*					Richiamato solo dal sito attivazioni
*
**/
global class WS_CodiceContratto_Check {
    
    public static String errCodeFail	= '-1';
    public static String errCodeOK 		= '0';
    public static String errCodeNotFound= '1';
    public static String errCodAssigned = '2';
    
    webservice static Response check(String codContr){
    	
    	Error err = new Error();
		OuputData od = new OuputData();
		Response res = new Response(err, od);
		
		try{
			
			//Verifico l'obbligatorietà del codice
			if(!String.isBlank(codContr)){

				codContr = codContr.trim();
				
				//Si ricerca il codice all'interno di Z_CodiciContratto
				List<Z_CodiciContratto__c> listCodContr = [select id, Z_Assegnato__c, Z_Data_Assegnazione__c,
                                                           			Z_Richiesta__r.Z_DescServ__c,	
																	Z_Richiesta__r.Z_Prodotto__c,
																	Z_Richiesta__r.Z_Prodotto__r.ProductCode, Z_Richiesta__r.Z_Prodotto__r.Name,
																	Z_Richiesta__r.Z_Prodotto__r.Z_Macrofamiglia__r.ProductCode,
																	Z_TipoContratto__c, Z_TipoServizio__c
															from Z_CodiciContratto__c
															where  Z_Codice__c= :codContr OR Z_CodiceCodif__c =: codContr
															for update];
				if(listCodContr.isEmpty())
					err.setMsg(errCodeNotFound, 'Codice ['+codContr+'] inesistente');
				else{
					
					Z_CodiciContratto__c codContrObj = listCodContr[0];
					if(codContrObj.Z_Assegnato__c)
						err.setMsg(errCodAssigned, 'Codice ['+codContr+'] già assegnato');
					else{
						
						od.idCodContrSF = codContrObj.Id;
						od.tipoContr	= codContrObj.Z_TipoContratto__c;
						od.tipoServ		= codContrObj.Z_TipoServizio__c;
						od.articolo		= codContrObj.Z_Richiesta__r.Z_Prodotto__r.ProductCode;
						od.idProdSF		= codContrObj.Z_Richiesta__r.Z_Prodotto__c;
						od.descrizione	= codContrObj.Z_Richiesta__r.Z_Prodotto__r.Name;
						od.macroFam		= codContrObj.Z_Richiesta__r.Z_Prodotto__r.Z_Macrofamiglia__r.ProductCode;
                        od.descServizi 	= codContrObj.Z_Richiesta__r.Z_DescServ__c;
											
						err.setMsg(errCodeOK, Cost.WS_Valid_Code);
					}
					
				}
			}else
				err.setMsg('8', 'Dati obbligatori');

		}catch(Exception e){
		
			system.debug('$$$ exception '+e);
			err.setMsg(errCodeFail,Cost.WS_Error_DB+': '+e);
		}
		system.debug('$$$ retunr '+res);
		return res;
    }
    
    global class Error {
        
        webservice String code;
        webservice String description;
        
        public void setMsg(String code, String description){
        	
        	this.code = code;
            this.description = description;
        }
    }
    
    global class OuputData{
    	
    	webservice String articolo;
    	webservice String idProdSF;
		webservice String descrizione;
		webservice String macroFam;
		webservice String descServizi;
        
		//Coincide col seriale della macchina
		//webservice String seriale;
		
		webservice String idCodContrSF;
		webservice String tipoContr;
		webservice String tipoServ;
    }
	
	global class Response{
		
		webservice Error err;
        webservice OuputData retValue;
        
        public Response(Error err, OuputData retValue){
        	
            this.err		= err;
            this.retValue	= retValue;
        }
		
	}
	
	/*
	<retValue>
	<articolo>BT-MHREADY5A</articolo>
	<descrizione>Buono estensione garanzia immobiliari</descrizione>
	<macroFam>CIV.</macroFam>
	<seriale>M25345719075/0003</seriale>
	</retValue>
    */
}