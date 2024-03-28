public class CreaDestinazioneDaCliente {
        
        public string                     idAccount;
        public Account                    account ;
        public Z_Destinazioni_Merce__c    dm;
        public String retUrl {get;set;}
        //14/09/2010:ABorsani:variabili create per gestione bottoni elenchi correlati
        public boolean canCopy {get;set;}
        public boolean isDestMerceValidare {get;set;}
        public List<Z_Destinazioni_Merce__c> selected {get;set;}
        
    public CreaDestinazioneDaCliente(ApexPages.StandardController controller) {
        try {   
            
            idAccount = ApexPages.currentPage().getParameters().get('idAccount');  
            system.debug('DestMerce ID ACCOUNT: ' + idAccount );
            canCopy = false;
            isDestMerceValidare = false;
            loadAccount();
                             
            }catch(Exception e)        
            {            
            SystemMessage.controllerError('CreaDestinazioneDaCliente', e);        
            }    
    }
    
    public CreaDestinazioneDaCliente(ApexPages.StandardSetController controller) {
        try {   
            
                //Recupero l'elenco dei record che ho selezionato dalla pagina di dettaglio
                selected = controller.getSelected();                
                //Recupero il riferimento all'account
                idAccount = ApexPages.currentPage().getParameters().get('idAccount');
                canCopy = false;
                isDestMerceValidare = false;
                loadAccount();
            
                //Recupero tramite interrogazione i valori dei campi                
                selected= [Select z.Account__c, z.Id, z.Z_Cds__c, z.Z_Codice_Cliente_eSIC_Centralizzato__c, 
                                  z.Z_Codice_Cliente_eSIC_di_Riferimento__c, z.Z_Codice_Cliente_eSIC_Diretto__c, 
                                  z.Z_Codice_Listino_Estero__c, z.Z_Codice_Sede_eSic_Centralizzato__c, z.Z_Codice_Sede_eSic_Diretto__c, 
                                  z.Z_DM_Cap__c, z.Z_DM_Codice_Fiscale__c, z.Z_DM_Codice_NAD__c, z.Z_DM_Delivery_Point__c, 
                                  z.Z_DM_Descrizione_Delivery_Point__c, z.Z_DM_Fax__c, z.Z_DM_Gestione_Residuo__c, z.Z_DM_Indirizzo__c, 
                                  z.Z_DM_NumeroCivico__c, z.Z_DM_Localita__c, z.Z_DM_Nominativo__c, z.Z_DM_Partita_IVA__c, z.Z_DM_Provincia__c, 
                                  z.Z_DM_Ragione_Sociale__c,  z.Z_DM_TIPO_CLIENTE__c, z.Z_Operazione_WEA__c, 
                                  z.Z_Referente__c, z.Z_Settimana_scadenza_OM__c 
                                  // Roberto 20/10/2016 z.Z_DM_Spedizioniere__c,
                            from Z_Destinazioni_Merce__c z 
                            where id in :selected];
         
                if(selected!=null && selected.size()>1)
                {
                    SystemMessage.messageWarning('Non e\' consentito selezionare più di una destinazione merce da clonare');
                }
            }catch(Exception e)        
            {            
                SystemMessage.controllerError('CreaDestinazioneDaCliente', e);        
            }    
    }
    /*
        Carica i dati del cliente da utilizzare per definire la destinazione
    */
    public void loadAccount()    {      
        account = [Select Id, Name, BillingStreet, BillingCity, 
                          BillingState, BillingCountry, BillingPostalCode, ADSF__HouseNumber__c,
                          Fax, Z_Codice_Fiscale__c, Z_Partita_IVA__c, Z_WEA_Avviato__c
                     From Account 
                    Where Id=:idAccount];   
        system.debug('IN LOAD ACCOUNT: ' + idAccount );
        system.debug('CIVICO 2 : ' + account.ADSF__HouseNumber__c );
        if(account.Z_WEA_Avviato__c==false)
            canCopy = true;          
    }   

    public PageReference CopiaDaCliente() {
    
         dm = new Z_Destinazioni_Merce__c();
         
         dm.Account__c                = account.Id;
         dm.Z_DM_Ragione_Sociale__c   = account.Name;
         dm.Z_DM_Indirizzo__c         = account.BillingStreet; 
         dm.Z_DM_Cap__c               = account.BillingPostalCode;
         dm.Z_DM_Localita__c          = account.BillingCity;
         dm.Z_DM_Provincia__c         = account.BillingState;
         dm.Z_DM_Fax__c               = account.Fax;
         dm.Z_DM_Partita_IVA__c       = account.Z_Partita_IVA__c;
         dm.Z_DM_Codice_Fiscale__c    = account.Z_Codice_Fiscale__c;
         dm.Z_DM_NumeroCivico__c	  = account.ADSF__HouseNumber__c;
         
          try {
           insert dm;
               system.debug('Insert Successful');
          } catch(System.DmlException e) {
           system.debug(e.getDmlMessage(0));
          }

        if(dm.Id!=null)
        {
            PageReference page = new PageReference('/'+dm.Id+'/e?retURL=%2F'+dm.Id);
            page.setRedirect(true);
            return page;
        }
        else
            return null;
    }
    
    //Questo metodo crea una nuova destinazione e mostra all'utente la pagina in modalità di modifica
    public PageReference CreaNuovaDestinazione() {
    
         system.debug('$$$ CreaNuovaDestinazione - account.Id'+account.Id );
         dm = new Z_Destinazioni_Merce__c();
         dm.Account__c = account.Id;
         dm.Z_DM_Ragione_Sociale__c   = account.Name;
         dm.Z_DM_Indirizzo__c         = account.BillingStreet;
         dm.Z_DM_NumeroCivico__c	  = account.ADSF__HouseNumber__c;
         
          try {
           insert dm;
               system.debug('Insert Successful');
          } catch(System.DmlException e) {
           system.debug('$$$ ' +e.getDmlMessage(0));
          }

        if(dm.Id!=null)
        {
            PageReference page = new PageReference('/'+dm.Id+'/e?retURL=%2F'+dm.Id);
            page.setRedirect(true);
            return page;
        }
        else
            return null;
    }

    //Questo metodo crea delle copie delle destinazioni selezionate dall'elenco correlato
    public PageReference ClonaDestinazione()
    {
        List<Z_Destinazioni_Merce__c> clonedDestMerce = new List<Z_Destinazioni_Merce__c>();
        Z_Destinazioni_Merce__c curr = null;
        for(Z_Destinazioni_Merce__c dest: selected)
        {   
            curr = dest.clone(false,true);
            //La destinazione merce clonata deve essere validata, allora imposto il campo uguale a false
            curr.Z_Stato_DestMerce__c = false;
            
            //Clono i record selezionati dall'elenco correlato e li aggiungo all'elenco
            clonedDestMerce.add(curr);
        } //for(Z_Destinazioni_Merce__c dest: selected)

        if(!clonedDestMerce.isEmpty())
            //Inserisco i cloni
            insert clonedDestMerce;
        
        return BackToAccount();
    }
    
    public PageReference BackToAccount()
    {
        PageReference page = new PageReference('/'+idAccount);
        page.setRedirect(true);
        return page;
    }
    
}