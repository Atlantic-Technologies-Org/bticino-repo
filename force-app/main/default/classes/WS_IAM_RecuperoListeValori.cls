/**
*  Autore:          Riccardo Rotatori
*  Data creazione:  04/01/2016
*  Descrizione:     IAM 2.0 -   Estrazione degli elenchi valori BIC utilizzati nel form di registrazione/modifica anagrafica.
*                               
*                               La lista macrocat contiene i valori da mostrare nel campo Professione/Macrocategoria.
*                               La lista ruoli contiene i valori da mostrare nel campo Ruolo.
*                               L’elenco dei ruoli è dipendente dall’elenco delle Macrocategorie: per filtrare i Ruoli in base alla 
*                               MacroCategoria selezionata bisogna confrontare il tag codice della lista macroCat con il tag macrocatcod della lista ruoli.
*
**/  

global class WS_IAM_RecuperoListeValori {
    webservice static Response RecuperoListeValori()
    {
        Error       err =   new Error();
        
        List<MacroCategoria> listMacroCategoria = new List<MacroCategoria>();
        List<Ruolo> listRuolo = new List<Ruolo>();
        Response res = new Response(err, listMacroCategoria,listRuolo);
        MacroCategoria options;
        Ruolo r;

        try
        {
            Schema.Describefieldresult fieldResult  = Schema.sObjectType.Contact.fields.Z_Ruolo__c;
            fieldResult                             = fieldResult.getSObjectField().getDescribe();

            Map<String,List<String>> risultato = new Map<String,List<String>>();
                
            risultato = GetDependentOptions('Contact','Z_MacroCat__c','Z_Ruolo__c');
            
            Schema.SObjectField controller              =   fieldResult.getController();
            Schema.Describefieldresult  fieldResultNEW  =   controller.getDescribe();
            PicklistEntry[] picklistValuesNEW           =   fieldResultNEW.getPicklistValues();
            
        //05/02/2016 Rotatori - Inserisco recupero informazioni dal Custom Setting "" per parametrizzare l'estrazione dei valori. 
            Map<String, Z_Macrocat_IAM__c> macrocatIAM = Z_Macrocat_IAM__c.getAll();

            
            for (Schema.PicklistEntry g : picklistValuesNEW) 
            { 
                options                     =   new MacroCategoria();
                List<String> ctrl_ple       =   risultato.get(g.getLabel());
                
                System.debug('Valore Custom Setting Macrocategoria IAM: '+g.getValue());
                
                if(macrocatIAM.get(g.getValue()) != null)
                {
                    options.codice              =   g.getValue();
                    options.descrizione         =   g.getLabel();               
                    
                    for (Integer i = 0; i < ctrl_ple.size(); i++ )
                    {
                        r   =   new Ruolo();
                        
                        r.macrocatcod           =   options.codice;
                        r.codiceruolo           =   ctrl_ple.get(i);
                        r.ruolo                 =   ctrl_ple.get(i);

                        listRuolo.add(r);
                    }
                    listMacroCategoria.add(options);
                }
                else
                    err.setMsg('1','Valore Macrocategoria non presente nelle Impostazioni Personalizzate - Macrocategorie IAM');
            }
            err.setMsg('0', Cost.WS_Valid_Code);
        }
        catch(Exception e)
        {
            err             = new Error();
            err.code      = '-1';
            err.description = 'Errore generico: ' + e;
            Res.err       = err;
        }
        return Res;
    }

    //**********************************************************SOAP Response 
    global class Response 
    {
        webservice List<MacroCategoria> macrocategoria;
        webservice List<Ruolo> ruolo;
        webservice Error err;
        
        public Response(Error err,List<MacroCategoria> macrocategoria,List<Ruolo> ruolo)
        {
            this.err= err;
            this.macrocategoria= macrocategoria;
            this.ruolo= ruolo;
        }
    }
    
    //**********************************************************GESTIONE ERRORE
    global class Error
    {
        webservice String code;
        webservice String description;
        
        public void setMsg(String code, String description)
        {
            this.code = code;
            this.description = description;
        }
    }
    
    //**********************************************************STRUTTURA OGGETTO MACROCATEGORIA
    global class MacroCategoria 
    {
        webservice String codice;
        webservice String descrizione;
    }
    
    //**********************************************************STRUTTURA OGGETTO RUOLO
    global class Ruolo 
    {
        webservice String macrocatcod;
        webservice String codiceruolo;
        webservice String ruolo;
    }
    
    //*****************************************************************START GetDependentOptions
    public static List<Integer> B64ToBytes (String sIn) 
    {
        Map<Integer,Integer> base64 = new Map<Integer,Integer>{65=>0,66=>1,67=>2,68=>3,69=>4,70=>5,71=>6,72=>7,73=>8,74=>9,75=>10,76=>11,77=>12,78=>13,79=>14,80=>15,81=>16,82=>17,83=>18,84=>19,85=>20,86=>21,87=>22,88=>23,89=>24,90=>25
                                                               ,97=>26,98=>27,99=>28,100=>29,101=>30,102=>31,103=>32,104=>33,105=>34,106=>35,107=>36,108=>37,109=>38,110=>39,111=>40,112=>41,113=>42,114=>43,115=>44,116=>45,117=>46,118=>47,119=>48,120=>49,121=>50,122=>51
                                                               ,48=>52,49=>53,50=>54,51=>55,52=>56,53=>57,54=>58,55=>59,56=>60,57=>61,43=>62,47=>63};

        List<Integer> lstOut = new List<Integer>();
        if ( sIn == null || sIn == '' ) return lstOut;
        
        sIn += '='.repeat( 4 - Math.mod( sIn.length(), 4) );

        for ( Integer idx=0; idx < sIn.length(); idx += 4 ) 
        {
            if ( base64.get(sIn.charAt(idx+1)) != null ) lstOut.add( (base64.get(sIn.charAt(idx)) << 2) | (base64.get(sIn.charAt(idx+1)) >>> 4) );
            if ( base64.get(sIn.charAt(idx+2)) != null ) lstOut.add( ((base64.get(sIn.charAt(idx+1)) & 15)<<4) | (base64.get(sIn.charAt(idx+2)) >>> 2) );
            if ( base64.get(sIn.charAt(idx+3)) != null ) lstOut.add( ((base64.get(sIn.charAt(idx+2)) & 3)<<6) | base64.get(sIn.charAt(idx+3)) );
        }
        
        return lstOut;
    }//B64ToBytes
    
    public static List<Integer> BlobToBytes (Blob input) 
    {
        return B64ToBytes( EncodingUtil.base64Encode(input) );
    }//BlobToBytes

    // Converts a base64 string into a list of integers indicating at which position the bits are on
    public static List<Integer> cnvBits (String b64Str) 
    {
        List<Integer> lstOut = new List<Integer>();
        if ( b64Str == null || b64Str == '' ) return lstOut;

        List<Integer> lstBytes = B64ToBytes(b64Str);

        Integer i, b, v;
        for ( i = 0; i < lstBytes.size(); i++ ) 
        {
            v = lstBytes[i];
            for ( b = 1; b <= 8; b++ ) 
            {
                if ( ( v & 128 ) == 128 ) lstOut.add( (i*8) + b );
                v <<= 1;
            }
        }

        return lstOut;
    }//cnvBits

    global class TPicklistEntry
    {
        public string active {get;set;}
        public string defaultValue {get;set;}
        public string label {get;set;}
        public string value {get;set;}
        public string validFor {get;set;}
        public TPicklistEntry(){
        }
    }//TPicklistEntry
     
    public static Map<String,List<String>> GetDependentOptions(String pObjName, String pControllingFieldName, String pDependentFieldName) 
    {
        Map<String,List<String>> mapResults = new Map<String,List<String>>();
        
        //verify/get object schema
        Schema.SObjectType pType = Schema.getGlobalDescribe().get(pObjName);
        if ( pType == null ) return mapResults;
        Map<String, Schema.SObjectField> objFieldMap = pType.getDescribe().fields.getMap();

        //verify field names
        if (!objFieldMap.containsKey(pControllingFieldName) || !objFieldMap.containsKey(pDependentFieldName)) return mapResults;     

        //get the control & dependent values   
        List<Schema.PicklistEntry> ctrl_ple = objFieldMap.get(pControllingFieldName).getDescribe().getPicklistValues();
        List<Schema.PicklistEntry> dep_ple = objFieldMap.get(pDependentFieldName).getDescribe().getPicklistValues();

        //clear heap
        objFieldMap = null;

        //initialize results mapping
        for(Integer pControllingIndex=0; pControllingIndex<ctrl_ple.size(); pControllingIndex++){           
            mapResults.put( ctrl_ple[pControllingIndex].getLabel(), new List<String>());
        }
        //cater for null and empty
        mapResults.put('', new List<String>());
        mapResults.put(null, new List<String>());

        //serialize dep entries        
        List<TPicklistEntry> objDS_Entries = new List<TPicklistEntry>();
        objDS_Entries = (List<TPicklistEntry>)JSON.deserialize(JSON.serialize(dep_ple), List<TPicklistEntry>.class);
        
        List<Integer> validIndexes;
        for (TPicklistEntry objDepPLE : objDS_Entries)
        {
            validIndexes = cnvBits(objDepPLE.validFor);
            
            for (Integer validIndex : validIndexes)
            {              
                mapResults.get( ctrl_ple[validIndex-1].getLabel() ).add( objDepPLE.label );
            }
        }
        objDS_Entries = null;

        return mapResults;
    }
    //**************************************************************************************END GetDependentOptions
}