/**
*	Autore:			MVitamia
*	Data creazione: 04/01/2018
*	Descrizione:	
*					
*
**/
global class WS_SerialNumber_Check {
    
    public static String errSerialNotFound= '1';
    public static String errDataNotPassed= '0';

    webservice static Response getProductCode(String serial, String codContr, String tipoServizio){
        OutputData outData = new OutputData();
        Error err = new Error();
        Response res = new Response(err, outData);

        if(!String.isBlank(serial) && !String.isBlank(codContr) && !String.isBlank(tipoServizio)){
            system.debug('°°°serial: '+serial);
            Callout_SerialNumber.resultClass retVal = Callout_SerialNumber.WS_getArticolo_Sinc(serial);
            system.debug('§§§retval: '+retval);
            if(retval != null && retval.result != null)
            	system.debug('§§§retval2: '+retval.result[0].articolo);

            //handle outData e err using response from Esic
            if(retVal == null || retval.result == null)
                err.setMsg(errSerialNotFound, cost.WS_MissingAssetSerial);
            else{
                //anche se più di un articolo, prendo solo il primo
                boolean checkVerified = checkSerialNumberProdotto(retval.result[0].articolo, codContr, tipoServizio);
                system.debug('check: '+ checkVerified);
                WS_ArticoloBySeriale.outputArticoloBySeriale artEsic = retval.result[0];
                system.debug('§§§artEsic: '+artEsic);
                outData.art = artEsic.articolo;
                outData.dataBolla = artEsic.dataBolla.dateGMT();
                outData.codMacroFam = artEsic.macroFam;
                outData.numBlolla = artEsic.numeroBolla;
                outData.checkServ = checkVerified;
            }
        }   
        else{
            err.setMsg(errDataNotPassed, 'Dati obbligatori');
        }
        return res;
    }
    
    public static boolean checkSerialNumberProdotto(String codArtUPS, String codArtServ, String tipoServizio){
        
        if(tipoServizio == '41'){
            Return true;
        }
            
        boolean res = false;        
        if(String.isNotBlank(codArtUPS) && String.isNotBlank(codArtServ)){
            
            //Si ricerca l'esistenza della corrispondenza fra prodotto e servizio (contratto)
            List<Z_ServizioProdotto__c> listServProd = [SELECT id
                                                        FROM Z_ServizioProdotto__c
                                                        WHERE Z_Prodotto__r.ProductCode =: codArtUPS 
                                                        AND Z_Servizio__r.ProductCode =: codArtServ];
            
            if(!listServProd.isEmpty()){
                res = true;
            }      
        }
        return res; 
    }
    
    global class Response{
        
        webservice Error err;
        webservice OutputData retValue;
        
        public Response(Error err, OutputData retValue){
            
            this.err        = err;
            this.retValue   = retValue;
        }
        
    }

    global class OutputData{
        
        webservice String art;
        webservice Date dataBolla;
        webservice String codMacroFam;
        webservice String numBlolla;
        webservice boolean checkServ;
        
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