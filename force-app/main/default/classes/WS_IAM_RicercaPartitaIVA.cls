/**
*  Autore:          Riccardo Rotatori
*  Data creazione:  10/12/2015
*  Descrizione:     IAM 2.0 -   Estrazione di tutti clienti che hanno la partita iva data in input.
*                               Il ws viene richiamato in fase di registrazione azienda per verificare 
*                               se la partita iva inserita  dalll’utente esiste già a sistema; in caso 
*                               affermativo vengono mostrate tutte le sedi con la partita iva di input 
*                               e l’utente sceglie quela di sua competenza.
*
**/  

global class WS_IAM_RicercaPartitaIVA {
    webservice static Response RicercaPartitaIVA(Request req)
    {
        Error       err =   null;
        Response    Res = new Response ();
        try
        {
            Res = RicercaPiva(req.partitaIVA,Res);
        }
        catch(Exception e)
        {
            err             = new Error();
            err.Codice      = '-1';
            err.Descrizione = 'Errore generico: ' + e;
            Res.Error       = err;
        }
        return Res;
    }
    
    global class Request {
    
        webservice String partitaIVA;  
      
        public Request() {
            partitaIVA = '';
        }
    }
    
    global class Response 
    {
        webservice List<ClientiPIVA> ClientiPIVA = new List<ClientiPIVA>();
        webservice Error Error ;
    }
    
    global class Error
    {
        webservice String Codice;
        webservice String Descrizione;
        
        public Error()
        {
          
        }
    }
    
    global class ClientiPIVA 
    {
      webservice String accountId;
      webservice String ragsociale;
      webservice String via;
      webservice String citta;
      webservice String cap;
      webservice String provincia;
      webservice String macrocategoria;
      webservice String numeroIndirizzo;
      
      public ClientiPIVA() 
      {
          accountId         = '';
          ragsociale        = '';
          via               = '';
          citta             = '';
          cap               = '';
          provincia         = '';
          macrocategoria    = '';
          numeroIndirizzo   = '';
      }
    }
    
    static Response RicercaPiva (String piva,Response Res) 
    {
        Error   err =   new Error();
        String  soql;
        List<Account> listAccount;
                
        try 
        {
            if(piva != null && piva != '')
            {
                soql = 'SELECT Id,Name,Z_MacroCat__c,BillingStreet,ADSF__HouseNumber__c,BillingCity,BillingPostalCode,BillingState FROM Account WHERE Z_Stato_Cliente__c = \'Attivo\' AND Z_Partita_IVA__c = \'' + piva + '\'';

                listAccount = Database.query(soql);
                
                if(!listAccount.isEmpty())
                {
                    for (Account tmp: listAccount)
                    {
                        ClientiPIVA ClientePIVA = new ClientiPIVA();

                        if (tmp.Id != null)                 
                            ClientePIVA.accountId   = tmp.Id;
                        
                        if (tmp.Name != null)               
                            ClientePIVA.ragsociale  = tmp.Name;

                        if (tmp.BillingStreet != null) 
                            ClientePIVA.via = tmp.BillingStreet;
                            
                        if(tmp.ADSF__HouseNumber__c != null)
                            ClientePIVA.numeroIndirizzo = tmp.ADSF__HouseNumber__c;

                        if (tmp.BillingCity != null)        
                            ClientePIVA.citta       = tmp.BillingCity;
                        
                        if (tmp.BillingPostalCode != null)  
                            ClientePIVA.cap         = tmp.BillingPostalCode;
                        
                        if (tmp.BillingState != null)       
                            ClientePIVA.provincia   = tmp.BillingState;
                        
                        if (tmp.Z_MacroCat__c != null)      
                            ClientePIVA.macrocategoria   = tmp.Z_MacroCat__c;

                        Res.ClientiPIVA.add(ClientePIVA);
                    }
                    
                    err.Codice        = '0';
                    err.Descrizione   = 'Codice Valido';
                    Res.Error         = err;
                }
                else
                {
                    err.Codice        = '1';
                    err.Descrizione   = 'Nessuna Partita IVA presente a sistema';
                    Res.Error         = err;
                }
            }
            else
            {
                err.Codice        = '8';
                err.Descrizione   = 'Campi obbligatori non valorizzati';
                Res.Error         = err;
            }
        }
        catch(Exception e)
        {
            err             = new Error();
            err.Codice      = '-1';
            err.Descrizione = 'Errore generico: ' + e;
            Res.Error       = err;
        }
        return Res;
    }
}