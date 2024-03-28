public /*with sharing*/ class verifSerNumberController {

    public String     serNumb {get;set;}
    public String     annoSN {get;set;}
    public String     settSN {get;set;}
    public String     modUPS {get;set;}
    public String     numProgr {get;set;}
    public String     errorMessage {get;set;}
    public Boolean    errorShow {get;set;}
    public String     errorTitle {get;set;}
    public String     errorSeverity {get;set;}
    public String     pageFindImp {get;set;}
    public String     title {get;set;}

    public verifSerNumberController (ApexPages.StandardController stdController) {
    
        errorShow = false;
        errorMessage = '';
        errorTitle = ''; 
        errorSeverity = '';
        
        pageFindImp = ApexPages.currentPage().getParameters().get('pageOrig');
        serNumb = ApexPages.currentPage().getParameters().get('searchSerNumber');
        title = 'Decodifica Serial Number UM';
        decodificaSN();
        
    }
    
    public PageReference decodificaSN() {

        // Verifico la lunghezza minima
        if(serNumb.length() < 6) {
            errorShow = true;
            errorMessage = 'ATTENZIONE: il Serial Number specificato non è corretto.';
            errorTitle = 'Errore in decodifica Serial Number';
            errorSeverity = 'warning'; 
            return null;
        }

        // Decodifico l'anno
        String aSN = serNumb.substring(0,1);       
        List<String> alfab = new String[26];
        alfab[0] = 'A';
        alfab[1] = 'B';
        alfab[2] = 'C';
        alfab[3] = 'D';
        alfab[4] = 'E';
        alfab[5] = 'F';
        alfab[6] = 'G';
        alfab[7] = 'H';
        alfab[8] = 'I';
        alfab[9] = 'J';
        alfab[10] = 'K';
        alfab[11] = 'L';
        alfab[12] = 'M';
        alfab[13] = 'N';
        alfab[14] = 'O';
        alfab[15] = 'P';
        alfab[16] = 'Q';
        alfab[17] = 'R';
        alfab[18] = 'S';
        alfab[19] = 'T';
        alfab[20] = 'U';
        alfab[21] = 'V';
        alfab[22] = 'W';
        alfab[23] = 'X';
        alfab[24] = 'Y';
        alfab[25] = 'Z';
        alfab.sort();
        Integer cont = 0;
        Boolean find = false;
        for(String s : alfab) {                      
            if(s == aSN) {
                find = true;
                break; 
            } else 
                cont++;                  
        }         
        if(!find) {
            errorShow = true;
            errorMessage = 'ATTENZIONE: l\'ANNO di produzione non è stato specificato in maniera corretta.';
            errorTitle = 'Errore in decodifica Serial Number';
            errorSeverity = 'warning';  
        } else 
            annoSN = String.valueOf(2000 + cont);
            
        // Decodifico la settimana    
        String sSN = serNumb.substring(1,3);  
        if(sSN.isNumeric()) {
            settSN = sSN;
        } else {
            errorShow = true;
            errorMessage = 'ATTENZIONE: la settimana di produzione non è stata specificata in maniera corretta.';
            errorTitle = 'Errore in decodifica Serial Number';
            errorSeverity = 'warning';
        }
        
        // Decodifico il Modello UPS
        modUPS = serNumb.substring(3,5);
        
        // Decodifico il N° progressivo
        String nProgr = serNumb.substring(5,serNumb.length());
        if(nProgr.isNumeric()) {
            numProgr = nProgr;
        } else {
            errorShow = true;
            errorMessage = 'ATTENZIONE: il numero progressivo '+nProgr+' non è specificato in maniera corretta.';
            errorTitle = 'Errore in decodifica Serial Number';
            errorSeverity = 'warning';
        }
            
        return null;
    }
    
    public PageReference cancel() {
      PageReference page = new PageReference('/apex/searchImpianto?serNumb='+serNumb);         
      page.setRedirect(true);      
      return page;  
    }
}