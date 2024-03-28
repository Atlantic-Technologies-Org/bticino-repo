/*
*   Autore:         Roberto Dell'Acqua
*   Data creazione: 23/04/2014
*   Descrizione:    WS per recupero listini GG/RR/VD/CT da BIC a TIPRE
*                   I parametri di input ( Mode e Tipo Listino ) e output rappresentano un file
*                   XML.
*
*/
global class WS_ListinoTipre {

    webservice static Response ListinoTipreResponse( String TipoListino, Date dtAgg)
    {
        Response resp = null;
        String outputString = null;
        Error err=null;
       
        try{
            XmlStreamWriter wtr = new XmlStreamWriter();
            WS_ListinoTipreResp ws_atpr = new WS_ListinoTipreResp(wtr);
            err = ws_atpr.Listino_Tipre(TipoListino, dtAgg);
            
            outputString = wtr.getXmlString();
                                   
            wtr.close();

        }catch(Exception e){
        
            err= new Error(-1,Cost.WS_Error_DB+' '+e);
        }
        
   
        return new Response(outputString, err);
    }

    global class ListinoTipreRequest
    {
        webservice String inputString;
        
        public ListinoTipreRequest(String inputString, Date dtAgg){
            this.inputString= inputString;
        }
    }
    
    global class Response
    {
        webservice String outputString;
        webservice Error err;
        
        public Response(String outputString, Error err){
            this.outputString = outputString;
            this.err = err;
        }
    }
    
    global class Error{
        
        webservice String Code;
        webservice String description;
        
        public Error(integer code, String description)
        {
            this.code= String.valueOf(code);
            this.description= description;
        }
    }

}