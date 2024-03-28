/*
*   Autore:         Roberto Dell'Acqua
*   Data creazione: 17/04/2014
*   Descrizione:    WS per anagrafica parco cliente BIC.
*                   I parametri di input ( codice FTC ) e output rappresentano un file
*                   XML.
*
*/
global class WS_AnagTipre {

    webservice static Response AnagTipreResponse(Integer mode, String CodFtc)
    {
        Response resp = null;
        String outputString = null;
        Error err=null;
       
            
        try{
            system.debug('Mode: ' + mode);
            XmlStreamWriter wtr = new XmlStreamWriter();
            WS_AnagTipreResp ws_atpr = new WS_AnagTipreResp(wtr);
            err = ws_atpr.Anagrafica_Tipre(CodFtc);
            
            outputString = wtr.getXmlString();
            
            if (mode == 1)
            {
                // Blob outputBlob = Blob.valueOf(outputString);
            
                //String output64 = EncodingUtil.base64Encode(outputBlob);
                outputString = EncodingUtil.base64Encode(Blob.valueOf(outputString));
           
                // outputString = output64;
            }             
                
            wtr.close();

        }catch(Exception e){
        
            err= new Error(-1,Cost.WS_Error_DB+' '+e);
        }
        
   
        return new Response(outputString, err);
    }

    global class AnagTipreRequest
    {
        webservice String inputString;
        
        public AnagTipreRequest(String inputString){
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