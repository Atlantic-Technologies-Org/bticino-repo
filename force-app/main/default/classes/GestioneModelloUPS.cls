public /*with sharing*/ class GestioneModelloUPS {
    
    public String     errorMessage {get;set;}
    public String     errorTitle {get;set;}
    public String     errorSeverity {get;set;}
    public Boolean    errorShow {get;set;}
    
    public Contract   c_Orig {get;set;}
    public String     idContratto {get;set;}
    
    public GestioneModelloUPS (ApexPages.StandardController stdController) {
        errorMessage = '';
        errorTitle = ''; 
        errorSeverity = '';
        errorShow = false;

        idContratto = ApexPages.currentPage().getParameters().get('id');          
        c_Orig = [Select Z_Tipologia__c, Z_Telefono__c, Z_Provincia_Impianto__c, Z_Posta_Elettronica__c, Z_PIVA__c, Z_Nome_Titolare_Impianto__c, 
                  Z_Localita_Impianto__c, Z_Indirizzo_Impianto__c, Z_Impianto__c, Z_Fax__c, Z_Data_Acquisto__c, Z_Serial_Number_UM__c,
                  Z_Cognome_Titolare_Impianto__c, Z_CAP_Impianto__c, Z_Approvatore_Contratto__c, Status, StartDate, Z_Codice_Prodotto__c,
                  RecordTypeId, Name, EndDate, Description, BillingStreet, BillingState, BillingPostalCode, BillingCountry, BillingCity, AccountId,
                  Z_Modello_UPS__c, Z_Descrizione_Modello_UPS__c, Z_Prodotto__c 
                  From Contract
                  Where Contract.Id = :idContratto];

        this.startIns();              
    }
    
    public PageReference startIns() {
        errorMessage = '';
        
        // Per sicurezza verifico che il Contratto sia UM se no impedisco l'utilizzo di questa funzione
        if(!c_Orig.Z_Tipologia__c.contains('UM -')) {
            errorMessage = 'Funzione non abilitata per la tipologia del contratto: '+c_Orig.Name;
            errorTitle = 'Gestione Modello UPS';
            errorSeverity = 'warning';
            errorShow = true;
            return null;
        }
        
        return null;
    }
    
    // Se il Modello UPS non è nullo lo aggiorno insieme alla sua Descrizione e recupero il Prodotto BT se possibile se no lo cancello
    public PageReference save() {
        
        Boolean redirect = false;
        Boolean findError = false;             
     
        // Verifico di aver inserito il Modello UPS
        if(!findError && c_Orig.Z_Modello_UPS__c == null) {
            findError = true;
            errorMessage = 'Attenzione: per salvare è necessario selezionare un Modello UPS corrispondete al Serial Number!';   
        }
        
        if(findError) {
            errorTitle = 'Gestione Modello UPS';
            errorSeverity = 'warning';
            errorShow = true;
            return null;
        }              
                         
        // *** Aggiorno il Modello UPS sul Contratto ***
        
        // Recupero i dati del Modello UPS         
        Z_Modello_UPS__c mUPS = [Select Id, Name, Z_Descrizione_Modello_UPS__c, Z_Prodotto_BT__c
                                 From Z_Modello_UPS__c 
                                 Where Id = :c_Orig.Z_Modello_UPS__c];
        
        c_Orig.Z_Descrizione_Modello_UPS__c = mUPS.Z_Descrizione_Modello_UPS__c;
        
        // Cerco il Prodotto su Product2 e lo inserisco solo se è univoco
        String prdCode = '%'+mUPS.Z_Prodotto_BT__c+'%';
        List<Product2> lPrd = [Select Id From Product2 Where ProductCode like :prdCode];
        if(!lPrd.isEmpty() && lPrd.size() == 1) {
            for(Product2 p : lPrd) {
                c_Orig.Z_Prodotto__c = p.Id;
            }
        } else {
            c_Orig.Z_Prodotto__c = null;
        }
        
        try {
            update c_Orig;
        } catch(DMLException e){            
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR,'Attenzione: errore in aggiornamento Modello UPS.'+SystemMessage.getWellFormedMessage(e)));
            redirect = true; 
            return null;
        }

        // Se l'operazione va a buon fine referenzio la pagina del Contratto inserito
        if (!redirect) {
            return new PageReference('/'+idContratto);
        } else 
            return null;
    }
    
    public PageReference cancel() {
        PageReference page = new PageReference('/'+idContratto);        
        page.setRedirect(true);      
        return page;   
    }
}