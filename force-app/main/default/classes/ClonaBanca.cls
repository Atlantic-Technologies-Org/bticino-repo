public class ClonaBanca {
        
        public string                            idAccount;
        public Account                           account ;
        public Z_Banca_Cliente_Fatturabile__c    bcf;
        public String retUrl {get;set;}
        
        //14/09/2010:ABorsani:variabili create per gestione bottoni elenchi correlati
        public boolean canCopy {get;set;}
        public boolean isBancaValidare {get;set;}
        public List< Z_Banca_Cliente_Fatturabile__c> selected {get;set;}
        
    public ClonaBanca(ApexPages.StandardController controller) {
        try {   
            
            idAccount = ApexPages.currentPage().getParameters().get('idAccount');  
            system.debug('Banca ID ACCOUNT: ' + idAccount );
            canCopy = false;
            isBancaValidare = false;
            loadBanche();                 
            }catch(Exception e)        
            {            
            SystemMessage.controllerError('ClonaBanca', e);        
            }    
    }
    
    public ClonaBanca(ApexPages.StandardSetController controller) {
        try {   
            
              //Recupero l'elenco dei record che ho selezionato dalla pagina di dettaglio
              selected = controller.getSelected();              
              //Recupero il riferimento all'account
              idAccount = ApexPages.currentPage().getParameters().get('idAccount');
              canCopy = false;
              isBancaValidare = false;
              loadBanche();  
            
           //Recupero tramite interrogazione i valori dei campi            
             selected= [Select z.Id, z.Name, z.Z_ABI__c, z.Z_Account__c, 
                        z.Z_CAB__c, z.Z_CIN__c, z.Z_Codice_Paese__c, 
                        z.Z_IBAN__c, z.Z_Numero_Conto__c                       
                        from Z_Banca_Cliente_Fatturabile__c z 
                          where id in :selected];
         
            if(selected!=null && selected.size()>1)
             {
               SystemMessage.messageWarning('Non e\' consentito selezionare più di una banca da clonare');
             }
            }catch(Exception e)        
            {            
              SystemMessage.controllerError('ClonaBanca', e);        
            }    
    }
    
    //Questo metodo crea delle copie delle destinazioni selezionate dall'elenco correlato
    public PageReference ClonaBanca()
    {
        List<Z_Banca_Cliente_Fatturabile__c> clonedBanche = new List<Z_Banca_Cliente_Fatturabile__c>();
        Z_Banca_Cliente_Fatturabile__c curr = null;
        for(Z_Banca_Cliente_Fatturabile__c dest: selected)
        {   
          curr = dest.clone(false,true);
          //La Banca clonata deve essere validata, allora imposto il campo uguale a false
          curr.Z_Stato_Banca__c = false;
          
          //Clono i record selezionati dall'elenco correlato e li aggiungo all'elenco
            clonedBanche.add(curr);
        } //for(Z_Banca_Cliente_Fatturabile__c dest: selected)

        if(!clonedBanche.isEmpty())
            //Inserisco i cloni
            insert clonedBanche;
        
        return BackToAccount();
    }
    
    public PageReference BackToAccount()
    {
        PageReference page = new PageReference('/'+idAccount);
        page.setRedirect(true);
        return page;
    }

    /*
        Carica i dati del cliente da utilizzare per definire la destinazione
    */
    public void loadBanche()    {      
        account = [Select Id, Name, BillingStreet, BillingCity, 
                          BillingState, BillingCountry, BillingPostalCode, 
                          Fax, Z_Codice_Fiscale__c, Z_Partita_IVA__c, Z_WEA_Avviato__c
                     From Account 
                    Where Id=:idAccount];   
        /*        
        List<Z_Banca_Cliente_Fatturabile__c > bancaValidare =
            [Select id 
             from Z_Banca_Cliente_Fatturabile__c 
             where Z_Account__c = :account.Id and 
                   Z_Stato_Banca__c = false];
        
        system.debug('$$$ bancaValidare.size() '+ bancaValidare.size()+ 
               ' bancaValidare.isEmpty() '+ bancaValidare.isEmpty());
        if(bancaValidare.isEmpty())
          isBancaValidare = true;
        */
        if(account.Z_WEA_Avviato__c==false)
            canCopy = true;          
    }
    //Questo metodo crea una nuova destinazione e mostra all'utente la pagina in modalità di modifica
    public PageReference CreaNuovaBanca() {
    
       system.debug('$$$ CreaNuovaBanca - account.Id'+account.Id );
         bcf = new Z_Banca_Cliente_Fatturabile__c();
         bcf.Z_Account__c = account.Id;
         bcf.Z_IBAN__c = 'IT12L1234512345123456789012';
         try {
           insert bcf ;
               system.debug('Insert Successful');
          } catch(System.DmlException e) {
           system.debug('$$$ ' +e.getDmlMessage(0));
          }

    if(bcf.Id!=null)
    {
          PageReference page = new PageReference('/'+bcf.Id+'/e?retURL=%2F'+bcf.Id);
          page.setRedirect(true);
          return page;
    }
    else
      return null;
    }  
}