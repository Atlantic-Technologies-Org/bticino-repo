/**
*	Autore:			Andrea Borsani
*	Data creazione: 02/12/2014
*	Descrizione:	Verifica l'associazione fra il servizio (contratto) e il prodotto
*
**/
global class WS_ServizioProdotto_Check {

	webservice static Response checkMatchServizioProdotto(String codArtUPS, String codArtServ){
		
		Error err = new Error();
        Response res = new Response(err);
		
		system.debug('$$$ codArtUPS '+codArtUPS+' - codArtServ '+codArtServ);
		
		if(String.isNotBlank(codArtUPS) && String.isNotBlank(codArtServ)){
			
			//Si ricerca l'esistenza della corrispondenza fra prodotto e servizio (contratto)
			List<Z_ServizioProdotto__c> listServProd = [select id
														from Z_ServizioProdotto__c
														where Z_Prodotto__r.ProductCode=:codArtUPS and 
															  Z_Servizio__r.ProductCode=:codArtServ];
			
			if(!listServProd.isEmpty()){
			
				res.isValid = true;
				err.setMsg('0', Cost.WS_Valid_Code);
			}else
				err.setMsg('1', Cost.WS_Rec_Not_Found);
				
		}else
			err.setMsg('8','Dati obbligatori');
		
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

    global class Response{
        
        webservice Error err;
        webservice boolean isValid;
        
        public Response(Error err){
            
            this.err      = err;
            this.isValid = false;
        }
    }
	
}