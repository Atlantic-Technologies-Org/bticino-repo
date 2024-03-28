public /*with sharing*/ class ModificaProprietarioImpiantoController {

    public String     idImpianto {get;set;}
    public Asset      assetOrig {get;set;}
    public String     codImpianto {get;set;}
     
    public Boolean    errorCli {get;set;}
    public Boolean    errorShow {get;set;}
    public String     errorMessage {get;set;}
    public String     errorTitle {get;set;}
    public String     errorSeverity {get;set;}
    
    public ModificaProprietarioImpiantoController (ApexPages.StandardController stdController) {
    
        errorShow = false;
        errorCli = false;
        
        idImpianto = ApexPages.currentPage().getParameters().get('idImpianto');
        assetOrig = [Select Id, Name, Z_Codice_Impianto__c, Z_Cod_Impianto__c, Z_Tipo_Impianto_Descr__c, Z_Indirizzo_Impianto__c, Z_CAP_Impianto__c,
                     Z_Localita_Impianto__c, Z_Provincia_Impianto__c, Z_Flag_Installatore_Titolare__c, AccountId,
                     Z_Flag_Titolare_Cliente_Finale__c, Z_Cliente_Finale__c, Z_Cognome_Cliente_Finale__c,
                     Z_Nome_Cliente_Finale__c, Z_Ragione_Sociale_Proprietario__c, Z_Indirizzo_Proprietario__c,
                     Z_CAP_Proprietario__c, Z_Localita_Proprietario__c, Z_Provincia_Proprietario__c,
                     Z_Telefono_Proprietario__c, Z_Fax_Proprietario__c, Z_Codice_Fiscale_Proprietario__c, Z_Email_Proprietario__c  
                     From Asset 
                     Where Id = :idImpianto];
        codImpianto = assetOrig.Z_Cod_Impianto__c;
        
        this.startIns();
    }

    public PageReference startIns() {
    
        errorMessage = '';
        
        // Riporto i dati presenti sull'impianto tranne il Cliente a CRM nel caso sia quello fittizio 7777-001
        Account acc = [Select Id From Account Where Z_IDCliente__c = :Cost.CLINONACRM];
        if(assetOrig.Z_Cliente_Finale__c == acc.Id)
            assetOrig.Z_Cliente_Finale__c = null;

        // Redirect su pagina di modifica
        PageReference pageRef = new PageReference('/apex/modificaProprietarioImpianto?retURL=%2F02i%2Fo');    
        return pageRef; 
        
    }
    
    public PageReference Save() {
        return Check(false);
    }
    
    public PageReference SaveAndNew() {
        return Check(true);
    }
    
    public PageReference Check(Boolean saveAndNew) {
    
        SavePoint sp = database.setSavePoint();
        Boolean redirect = false;
        Boolean findError = false;
    
        // Se non seleziono un CFI da CRM gli imposto il Cliente Finale fittizio 7777-001
        Boolean cliNonFatt = false;
        if(assetOrig.Z_Cliente_Finale__c == null) {
            if(assetOrig.Z_Ragione_Sociale_Proprietario__c != null || assetOrig.Z_Cognome_Cliente_Finale__c != null) {
                assetOrig.Z_Cliente_Finale__c = [Select Id From Account Where Z_IDCliente__c = :Cost.CLINONACRM].Id;
                cliNonFatt = true;
            } else {
                errorMessage = 'ATTENZIONE: è necessario specificare almeno il Cognome del Proprietario se non è necessario che sia fatturabile!';
                errorTitle = 'Aggiornamento Proprietario';
                errorSeverity = 'warning';
                errorShow = true;
                errorCli = true;
                return null;
            }
        } else {
        
            // Impedisco la selezione 'manuale' del cliente 7777-001 tra quelli a CRM
            if(!cliNonFatt) {
                if(assetOrig.Z_Cliente_Finale__c == [Select Id From Account Where Z_IDCliente__c = :Cost.CLINONACRM].Id) {
                    errorMessage = 'ATTENZIONE: cliente non valido selezionato a CRM!';
                    errorTitle = 'Aggiornamento Proprietario';
                    errorSeverity = 'warning';
                    errorShow = true;
                    errorCli = true;
                    return null;
                }
            }
        
            // Riporto i valori presenti a CRM
            assetOrig.Z_Ragione_Sociale_Proprietario__c = null;
            
            Account acc = [Select BillingStreet, BillingState, BillingPostalCode, BillingCountry, BillingCity,
                           Z_Posta_Elettronica__c, Z_Partita_IVA__c, Phone, Fax, Z_Codice_Fiscale__c  
                           From Account Where Id = :assetOrig.Z_Cliente_Finale__c];

            assetOrig.Z_Indirizzo_Proprietario__c = acc.BillingStreet;
            assetOrig.Z_CAP_Proprietario__c = acc.BillingPostalCode;
            assetOrig.Z_Localita_Proprietario__c = acc.BillingCity;
            assetOrig.Z_Provincia_Proprietario__c = acc.BillingState;
            assetOrig.Z_Telefono_Proprietario__c = acc.Phone;
            assetOrig.Z_Fax_Proprietario__c = acc.Fax;
            assetOrig.Z_Codice_Fiscale_Proprietario__c = acc.Z_Codice_Fiscale__c;
            assetOrig.Z_Email_Proprietario__c = acc.Z_Posta_Elettronica__c;
            
            // Riporto Cognome e Nome del Nominativo Principale
            List<Contact> lc = [Select LastName, FirstName From Contact
                                Where AccountId = :assetOrig.Z_Cliente_Finale__c and Z_Nominativo_Principale__c = true];                               
            if(!lc.isEmpty()) {
                for(Contact c : lc) {
                    assetOrig.Z_Cognome_Cliente_Finale__c = c.LastName;
                    assetOrig.Z_Nome_Cliente_Finale__c = c.FirstName;
                }
            }            
        }   
        
        // Salvo
        try {       	
        	VariabiliStatiche.runRegistrazioneClienteACrm = true;        	
            update assetOrig;
        } catch(DMLException e){            
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR,'Attenzione: errore in aggiornamento Proprietario Impianto.'+SystemMessage.getWellFormedMessage(e)));
            database.RollBack(sp);
            redirect = true; 
        }       
        if (!redirect) {
            PageReference page = new PageReference('/'+idImpianto);        
            page.setRedirect(true);      
            return page; 
        } else 
            return null;    
    }
    
    public PageReference deleteCli() {
        if(assetOrig.Z_Flag_Titolare_Cliente_Finale__c) {
            errorMessage = 'ATTENZIONE: non è possibile cancellare il Proprietario essendo questo il Titolare dei Contratti!';
            errorTitle = 'Aggiornamento Proprietario';
            errorSeverity = 'warning';
            errorShow = true;
            errorCli = true;
            return null;
        } else {
        
            // Cancello il Prorietario
            assetOrig.Z_Cliente_Finale__c = null;
            assetOrig.Z_Ragione_Sociale_Proprietario__c = null;
            assetOrig.Z_Cognome_Cliente_Finale__c = null;
            assetOrig.Z_Nome_Cliente_Finale__c = null;
            assetOrig.Z_Indirizzo_Proprietario__c = null;
            assetOrig.Z_CAP_Proprietario__c = null;
            assetOrig.Z_Localita_Proprietario__c = null;
            assetOrig.Z_Provincia_Proprietario__c = null;
            assetOrig.Z_Telefono_Proprietario__c = null;
            assetOrig.Z_Fax_Proprietario__c = null;
            assetOrig.Z_Codice_Fiscale_Proprietario__c = null;
            assetOrig.Z_Email_Proprietario__c = null;
        
            // Salvo
            SavePoint sp = database.setSavePoint();
            Boolean redirect = false;
            Boolean findError = false;
            try {
                update assetOrig;
            } catch(DMLException e){            
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR,'Attenzione: errore in aggiornamento Proprietario Impianto.'+SystemMessage.getWellFormedMessage(e)));
                database.RollBack(sp);
                redirect = true; 
            }       
            if (!redirect) {
                PageReference page = new PageReference('/'+idImpianto);        
                page.setRedirect(true);      
                return page; 
            } else 
                return null;       
        }
    }
    
    public PageReference cancel() {
        PageReference page = new PageReference('/'+idImpianto);        
        page.setRedirect(true);      
        return page;  
    }
}