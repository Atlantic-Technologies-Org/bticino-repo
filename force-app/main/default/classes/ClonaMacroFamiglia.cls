public class ClonaMacroFamiglia {
        
        public string                            idAccount;
        public Account                           account ;
        public Z_Macrofamiglia_Fatturata__c      mf;
        public String retUrl {get;set;}
        
        //14/09/2010:ABorsani:variabili create per gestione bottoni elenchi correlati
        public boolean canCopy {get;set;}
        public boolean isMacroValidare {get;set;}
        public List<Z_Macrofamiglia_Fatturata__c> selected {get;set;}
        
    public ClonaMacroFamiglia (ApexPages.StandardController controller) {
        try {   
            
            idAccount = ApexPages.currentPage().getParameters().get('idAccount');  
            system.debug('MacroFam, ID ACCOUNT: ' + idAccount );
            canCopy = false;
            isMacroValidare = false;
            loadMacroFam();                 
            }catch(Exception e)        
            {            
            SystemMessage.controllerError('ClonaBanca', e);        
            }    
    }
    
    public ClonaMacroFamiglia (ApexPages.StandardSetController controller) {
        try {   
            
              //Recupero l'elenco dei record che ho selezionato dalla pagina di dettaglio
              selected = controller.getSelected();              
              //Recupero il riferimento all'account
              idAccount = ApexPages.currentPage().getParameters().get('idAccount');
              canCopy = false;
              isMacroValidare = false;
              loadMacroFam();  
            
           //Recupero tramite interrogazione i valori dei campi            
             selected= [Select z.Id, z.Name, z.Z_Account__c, z.Z_Causale_Resa__c, 
                               z.Z_CdS__c, z.Z_Codice_FTC__c, z.Z_Codice_Listino__c, 
                               z.Z_Condizioni_Pagamento__c, z.Z_Declassificata__c, 
                               z.Z_Descrizione_Causale_Resa__c, z.Z_Fatturazione_Centralizzata__c, 
                               z.Z_Fido__c, z.Z_FTC_Assegnato__c, z.Z_FTC_Principale__c, 
                               z.Z_Macrofamiglia__c, z.Z_Sconto_Cassa__c, 
                               z.Z_Settimana_Scadenza_OM__c 
                          from Z_Macrofamiglia_Fatturata__c z where id IN :selected ];
         
            if(selected!=null && selected.size()>1)
             {
               SystemMessage.messageWarning('Non e\' consentito selezionare più di una Macro Famiglia da clonare');
             }
            }catch(Exception e)        
            {            
              SystemMessage.controllerError('ClonaMacroFamiglia ', e);        
            }    
    }
    
    //Questo metodo crea delle copie delle destinazioni selezionate dall'elenco correlato
    public PageReference ClonaMacroFamiglia ()
    {
        List<Z_Macrofamiglia_Fatturata__c> clonedMacroFam = new List<Z_Macrofamiglia_Fatturata__c>();
        Z_Macrofamiglia_Fatturata__c curr = null;
        for(Z_Macrofamiglia_Fatturata__c dest: selected)
        {   
          curr = dest.clone(false,true);
          //La Banca clonata deve essere validata, allora imposto il campo uguale a false
          curr.Z_Stato_MacroFam__c = false;
          
          //Clono i record selezionati dall'elenco correlato e li aggiungo all'elenco
            clonedMacroFam.add(curr);
        } //for(Z_Macrofamiglia_Fatturata__c dest: selected)
        
        if(!clonedMacroFam.isEmpty())
            //Inserisco i cloni
            insert clonedMacroFam;
        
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
    public void loadMacroFam()    {      
        account = [Select Id, Name, BillingStreet, BillingCity, 
                          BillingState, BillingCountry, BillingPostalCode, 
                          Fax, Z_Codice_Fiscale__c, Z_Partita_IVA__c, Z_WEA_Avviato__c,
                          OwnerId
                     From Account 
                    Where Id=:idAccount];   
        /*        
        List<Z_Macrofamiglia_Fatturata__c > macroFamValidare=
            [Select id 
             from  Z_Macrofamiglia_Fatturata__c 
             where Z_Account__c = :account.Id and 
                   Z_Stato_MacroFam__c = false];
        
        system.debug('$$$ macroFamValidare.size() '+ macroFamValidare.size()+ 
               ' macroFamValidare.isEmpty() '+ macroFamValidare.isEmpty());
        if(macroFamValidare.isEmpty())
          isMacroValidare = true;
        */
        if(account.Z_WEA_Avviato__c==false)
            canCopy = true;          
    }
    //Questo metodo crea una nuova destinazione e mostra all'utente la pagina in modalità di modifica
    public PageReference CreaNuovaMacroFam() {
    
       system.debug('$$$ CreaNuovaMacroFam - account.Id'+account.Id );
         mf = new Z_Macrofamiglia_Fatturata__c();
         mf.Z_Account__c = account.Id;
         mf.Z_FTC_Assegnato__c = account.OwnerId;
         
         try {
           insert mf ;
               system.debug('Insert Successful');
          } catch(System.DmlException e) {
           system.debug('$$$ ' +e.getDmlMessage(0));
          }

    if(mf.Id!=null)
    {
          PageReference page = new PageReference('/'+mf.Id+'/e?retURL=%2F'+mf.Id);
          page.setRedirect(true);
          return page;
    }
    else
      return null;
    } 

}