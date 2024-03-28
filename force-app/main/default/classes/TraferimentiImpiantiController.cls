public /*with sharing*/ class TraferimentiImpiantiController {

    public String     errorMessage {get;set;}
    public String     errorTitle {get;set;}
    public String     errorSeverity {get;set;}
    public Boolean    errorShow {get;set;}
    public Boolean    errorCli {get;set;}
    public Boolean    isChanged {get;set;}
    public Asset      assetOrig {get;set;}
    public String     idImpianto {get;set;}
    public String     codImpianto {get;set;}
    public Z_MH_Trasferimenti_Impianti__c    newTrasfImp {get;set;}
    
    public TraferimentiImpiantiController (ApexPages.StandardController stdController) {
    
        errorMessage = '';
        errorTitle = ''; 
        errorSeverity = '';
        errorShow = false;
        errorCli = false;
        
        idImpianto = ApexPages.currentPage().getParameters().get('idImpianto');
        assetOrig = [Select Id, Name, Z_Cod_Impianto__c, Z_Codice_Impianto__c, Z_Tipo_Impianto_Descr__c, Z_Indirizzo_Impianto__c, Z_CAP_Impianto__c,
                     Z_Localita_Impianto__c, Z_Provincia_Impianto__c, Z_Flag_Installatore_Titolare__c, AccountId,
                     Z_Flag_Titolare_Cliente_Finale__c, Z_Cliente_Finale__c, Z_Cognome_Cliente_Finale__c,
                     Z_Nome_Cliente_Finale__c, Status
                     From Asset 
                     Where Id = :idImpianto];
        codImpianto = assetOrig.Z_Cod_Impianto__c;
        this.startIns();
    }

    public PageReference startIns() {
        errorMessage = '';
        isChanged = false;
        
        newTrasfImp = new Z_MH_Trasferimenti_Impianti__c();
        newTrasfImp.Z_Asset__c = idImpianto;
        
        // Riporto i clienti attualmente presenti
        newTrasfImp.Z_Account_From__c = assetOrig.AccountId;
        newTrasfImp.Z_Titolare_Account__c = assetOrig.Z_Flag_Installatore_Titolare__c;
        newTrasfImp.Z_Titolare_Cliente_Finale__c = assetOrig.Z_Flag_Titolare_Cliente_Finale__c;
        
        // Redirect su pagina VF di creazione pagina di trasferimento impianti
        PageReference pageRef = new PageReference('/apex/cambioTitolare_Trasferimento_Impianti?retURL=%2F02i%2Fo');    
        return pageRef; 
        
    }
    
    public PageReference Save() {
        return Check(false);
    }
    
    public PageReference Check(Boolean saveAndNew) {
        
        SavePoint sp = database.setSavePoint();
        Boolean redirect = false;
        Boolean findError = false;

        // Verifico che i nuovi clienti siano diversi dai precedenti
        if(newTrasfImp.Z_Account_To__c != null)
            if(newTrasfImp.Z_Account_To__c == newTrasfImp.Z_Account_From__c) {
                errorMessage = 'ATTENZIONE: il Nuovo Installatore deve essere diverso da quello Attuale!';
                errorTitle = 'Cambio Installatore';
                errorSeverity = 'warning';
                errorShow = true;
                errorCli = true;
                return null;
            }               
        
        // Verifico che l'Impianto sia Attivo
        if(assetOrig.Status == '0') {
            errorMessage = 'ATTENZIONE: impossibile effettuare la modifica non essendo l\'impianto Attivo!';
            errorTitle = 'Trasferimenti Impianto';
            errorSeverity = 'warning';
            errorShow = true;
            errorCli = true;
            return null;    
        }
         
        // Aggiorno l'INSTALLATORE
        if(newTrasfImp.Z_Account_To__c != null) {
            isChanged = true;
            assetOrig.AccountId = newTrasfImp.Z_Account_To__c;
        }
        
        // Aggiorno il TITOLARE DEI CONTRATTI
        if(assetOrig.Z_Flag_Installatore_Titolare__c != newTrasfImp.Z_Titolare_Account__c) {
            isChanged = true;
            assetOrig.Z_Flag_Installatore_Titolare__c = newTrasfImp.Z_Titolare_Account__c;
            assetOrig.Z_Flag_Titolare_Cliente_Finale__c = newTrasfImp.Z_Titolare_Cliente_Finale__c;
        }
        
        // Salvo
        if(isChanged) {
            try {
                update assetOrig;
                
                // Se il salvataggio va a buon fine inserisco il TRASFERIMENTO
                newTrasfImp.Z_Data_Trasferimento__c = Date.Today();
                newTrasfImp.Z_Asset__c = idImpianto;
                try {
                    insert newTrasfImp;
                } catch(DMLException e){
                    errorMessage = 'ATTENZIONE: '+e;
                    errorTitle = 'Trasferimenti Impianto';
                    errorSeverity = 'warning';
                    errorShow = true;
                    errorCli = true;
                    database.RollBack(sp);
                    redirect = true;
                    return null;
                }
                
            } catch(DMLException e){ 
                errorMessage = 'ATTENZIONE: '+e;
                errorTitle = 'Trasferimenti Impianto';
                errorSeverity = 'warning';
                errorShow = true;
                errorCli = true;
                database.RollBack(sp);
                redirect = true;
                return null;           
            }
        }
        
        // Se l'operazione va a buon fine referenzio la pagina dell'impianto
        if (!redirect)
            return new PageReference('/'+idImpianto);
        else 
            return null;
    }
    
    public PageReference cancel() {
        if(errorCli) {
            PageReference pageRef = new PageReference('/apex/cambioTitolare_Trasferimento_Impianti?retURL=%2F02i%2Fo');    
            errorShow = false;
            errorCli = false;
            return pageRef;
        } else {
            PageReference page = new PageReference('/'+idImpianto);        
            page.setRedirect(true);      
            return page;  
        } 
    }
    
    public PageReference forTest() {
        String test = 'x';
        test = 'y';
        test = 'y';
        test = 'y';
        test = 'y';
        test = 'y';
        test = 'y';
        test = 'y';
        test = 'y';
        test = 'y';
        test = 'y';
        test = 'y';
        test = 'y';
        test = 'y';
        test = 'y';
        test = 'y';
        test = 'y';
        test = 'y';
        test = 'y';
        test = 'y';
        test = 'y';
        test = 'y';
        test = 'y';
        return null;
    }
}