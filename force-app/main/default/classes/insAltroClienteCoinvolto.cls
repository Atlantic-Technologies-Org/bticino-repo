public class insAltroClienteCoinvolto {

    public String     errorMessage {get;set;}
    public String     errorTitle {get;set;}
    public String     errorSeverity {get;set;}
    public Boolean    errorShow {get;set;}
    public String     idImpianto {get;set;}
    public Asset      assetOrig {get;set;}
    public Z_Altri_Clienti_Coinvolti_Impianto__c    newCliCoinv {get;set;}
    
    public insAltroClienteCoinvolto (ApexPages.StandardController stdController) {
    
        idImpianto = ApexPages.currentPage().getParameters().get('idImpianto');
        assetOrig = [Select Id, Name, Z_Cod_Impianto__c, Z_Codice_Impianto__c, Z_Tipo_Impianto_Descr__c, Z_Indirizzo_Impianto__c, Z_CAP_Impianto__c,
                     Z_Localita_Impianto__c, Z_Provincia_Impianto__c, Z_Flag_Installatore_Titolare__c, AccountId,
                     Z_Flag_Titolare_Cliente_Finale__c, Z_Cliente_Finale__c, Z_Cognome_Cliente_Finale__c,
                     Z_Nome_Cliente_Finale__c, Status
                     From Asset 
                     Where Id = :idImpianto];
        newCliCoinv = new Z_Altri_Clienti_Coinvolti_Impianto__c();
        newCliCoinv.Z_Impianto__c = idImpianto;
    
    }
    
    public PageReference Save() {
    
        if(newCliCoinv.Z_Cliente__c == null) {
            errorMessage = 'ATTENZIONE: è obbligatorio selezionare il cliente!';
            errorTitle = 'Altro Cliente Coinvolto';
            errorSeverity = 'warning';
            errorShow = true;
            return null;
        }
    
        if(newCliCoinv.Z_Funzione__c == null || newCliCoinv.Z_Funzione__c == '') {
            errorMessage = 'ATTENZIONE: è obbligatorio selezionare la funzione!';
            errorTitle = 'Altro Cliente Coinvolto';
            errorSeverity = 'warning';
            errorShow = true;
            return null;
        }
        
        try {
        
            // Verifico esistenza cliente tra quelli già coinvolti
            List<Z_Altri_Clienti_Coinvolti_Impianto__c> lCliCoinvExist = [Select Id, Z_Cliente__c From Z_Altri_Clienti_Coinvolti_Impianto__c Where Z_impianto__c = :idImpianto];
            if(!lCliCoinvExist.isEmpty()) {
                for(Z_Altri_Clienti_Coinvolti_Impianto__c cc : lCliCoinvExist) {
                    if(cc.Z_Cliente__c == newCliCoinv.Z_Cliente__c) {
                        errorMessage = 'ATTENZIONE: il cliente selezionato è già presente tra quelli coinvolti!';
                        errorTitle = 'Altro Cliente Coinvolto';
                        errorSeverity = 'warning';
                        errorShow = true;
                        return null;
                    }
                }
            }
         
            // Inserimento
            insert newCliCoinv;
            PageReference page = new PageReference('/'+idImpianto);        
            page.setRedirect(true);      
            return page;
        } catch(DMLException e){
            errorMessage = 'ATTENZIONE: '+e;
            errorTitle = 'Altro Cliente Coinvolto';
            errorSeverity = 'warning';
            errorShow = true;
            return null;
        }
        
        return null;
    }
    
    public PageReference cancel() {
        PageReference page = new PageReference('/'+idImpianto);        
        page.setRedirect(true);      
        return page;  
    }
    
}