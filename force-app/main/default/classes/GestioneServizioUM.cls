/**
*	Autore:			Alberto Franzini
*	Data creazione: 
*	Descrizione:	Consente il cambio di serial number sui contratti
*
**/
public /*with sharing*/ class GestioneServizioUM {
    
    public String     errorMessage {get;set;}
    public String     errorTitle {get;set;}
    public String     errorSeverity {get;set;}
    public Boolean    errorShow {get;set;}
    
    public Contract   c_Orig {get;set;}
    public String     idContratto {get;set;}
    public String     old_SerialNumber {get;set;}
    
    UserPermission__c upCS = UserPermission__c.getInstance();
    
    public Boolean isError {get; set;}
    
    public GestioneServizioUM (ApexPages.StandardController stdController) {
    	
    	try{
    		
	        errorMessage = '';
	        errorTitle = ''; 
	        errorSeverity = '';
	        errorShow = false;
	
	        idContratto = ApexPages.currentPage().getParameters().get('id');          
	        c_Orig = [SELECT Z_Tipologia__c, Z_Telefono__c, Z_Provincia_Impianto__c, Z_Posta_Elettronica__c, Z_PIVA__c, Z_Nome_Titolare_Impianto__c,
		                  Z_Localita_Impianto__c, Z_Indirizzo_Impianto__c, Z_Impianto__c, Z_Fax__c, Z_Data_Acquisto__c, Z_Serial_Number_UM__c, Z_Contratto_Origine__c,
		                  Z_Cognome_Titolare_Impianto__c, Z_CAP_Impianto__c, Z_Approvatore_Contratto__c, Status, StartDate, Z_Codice_Prodotto__c,
		                  RecordTypeId, Name, EndDate, Description, BillingStreet, BillingState, BillingPostalCode, BillingCountry, BillingCity, AccountId, OwnerId 
	                  FROM Contract
	                  WHERE Contract.Id = :idContratto];
	        old_SerialNumber = c_Orig.Z_Serial_Number_UM__c;
	        
			//27/01/2016:ABorsani: aggiunta condizione
			//11/10/2016:ABorsani: abilitazione pulsanti contratto
			if(c_Orig.OwnerId==UserInfo.getUserId() || upCS.Modifica_SN__c || upCS.Z_AbilitaPulsContr__c){
				 
				/*
				
				24/06/2016:ABorsani:commentata per rimozione tipologia
				
		        // Per sicurezza verifico che il Contratto sia UM
		        if(!c_Orig.Z_Tipologia__c.contains('UM -')) { // RS Verifica in base al prodotto e non alla tipologia
		            errorMessage = 'Funzione non abilitata per la tipologia del contratto: '+c_Orig.Name;
		            errorTitle = 'Gestione Servizio e Serial Number UM';
		            errorSeverity = 'warning';
		            errorShow = true;
		            //return null;
		        }
		        
		        */
		        
		        //27/01/2016:ABorsani: rimossa condizione
		        //
		        //// Verifico che il Contratto sia in stato BOZZA
		        //if(c_Orig.Status!='Bozza') {
		        //    errorMessage = 'Funzione abilitata solo per contratti in stato BOZZA';
		        //    errorTitle = 'Gestione Servizio e Serial Number UM';
		        //    errorSeverity = 'warning';
		        //    errorShow = true;
		        //    return null;
		        //}
		        //
			}else{
				
				errorMessage = 'Utente non abilitato';
	            errorTitle = 'Gestione Servizio e Serial Number UM';
	            errorSeverity = 'warning';
	            errorShow = true;
			}
			
			isError = errorShow;
			
		}catch(Exception e){
			SystemMessage.messageError(e);
			isError = true;
		}
    
        integer i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
        i=0;
              
    }
    
    public PageReference save() {

        Boolean redirect = false;
        Boolean findError = false;             
     
// *** Verifico la correttezza del Contratto/Servizio ***
        // Verifico di aver inserito il Servizio
        if(!findError && c_Orig.Z_Codice_Prodotto__c == null) {
            findError = true;
            errorMessage = 'Attenzione: è necessario inserire il Contratto/Servizio per contratti di Tipo Ups - Metasystem.';   
        }        
        if(findError) {
            errorTitle = 'Gestione Servizio UM';
            errorSeverity = 'warning';
            errorShow = true;
            return null;
        }              
        
// *** Verifico la correttezza del Serial Number ***

        // Verifico di aver inserito il Serial Number
        if(!findError && c_Orig.Z_Serial_Number_UM__c == null) {
            findError = true;
            errorMessage = 'Attenzione: è necessario inserire il Serial Number per contratti di Tipo Ups - Metasystem.';   
        }

		/* 15/04/2015:ABorsani: commentato per richiesta PPM 80795 
        // Verifico la lunghezza minima
        if(!findError && c_Orig.Z_Serial_Number_UM__c.length() < 6) {
            findError = true;
            errorMessage = 'ATTENZIONE: il Serial Number specificato non è corretto, verificare la lunghezza.';
        }
        
        // Decodifico l'anno
        if(!findError) {
            String aSN = c_Orig.Z_Serial_Number_UM__c.substring(0,1);       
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
                findError = true;
                errorMessage = 'ATTENZIONE: Serial Number non corretto, controllare la prima cifra che deve essere una lettera corrispondente all\'anno di produzione.';
            }
        }
        
        // Decodifico la settimana 
        if(!findError) {   
            String sSN = c_Orig.Z_Serial_Number_UM__c.substring(1,3);  
            if(!sSN.isNumeric()) {
                findError = true;
                errorMessage = 'ATTENZIONE: Serial Number non corretto, controllare i caratteri corrispondenti alla settimana di produzione.';
            }
        }

        if(!findError) {
            // Decodifico il Modello UPS
            String modUPS = c_Orig.Z_Serial_Number_UM__c.substring(3,5);
                
            // Decodifico il N° progressivo
            String nProgr = c_Orig.Z_Serial_Number_UM__c.substring(5,c_Orig.Z_Serial_Number_UM__c.length());
            if(!nProgr.isNumeric()) {
                findError = true;
                errorMessage = 'ATTENZIONE: Serial Number non corretto, correggere il numero progressivo '+nProgr+'.';
            }
        }
        */
        if(!findError) {
            // Verifico che il Serial Number UM non sia già utilizzato in un altro contratto ATTIVATO che non sia
            // il Contratto Origine (cioé sto generando un contratto di Rinnovo)
            List<Contract> lc = [SELECT Z_Serial_Number_UM__c, Z_Impianto__r.Z_Cod_Impianto__c, Z_Impianto__r.Name,
                                 Z_Impianto__c, Z_Codice_Prodotto__c, Name, Id, Status FROM Contract c
                                 WHERE Z_Serial_Number_UM__c = :c_Orig.Z_Serial_Number_UM__c
                                 AND Id != :c_Orig.Z_Contratto_Origine__c
                                 AND Status = 'Attivato'];
            if(!lc.isEmpty()) {
                for(Contract co : lc) {
                    errorMessage = 'ATTENZIONE: impossibile inserire il Serial Number perché è già utilizzato '+
                                   'nel Contratto: '+co.Name+' relativo all\'Impianto: '+co.Z_Impianto__r.Name+' - cod. '+co.Z_Impianto__r.Z_Cod_Impianto__c+
                                   ' ed il Contratto è ancora ATTIVATO.';
                }
                findError = true;
            }
        }

        if(findError) {
            errorTitle = 'Gestione Serial Number';
            errorSeverity = 'warning';
            errorShow = true;
            return null;
        } else {
        
            // *** Se viene inserito/cambiato il Serial Number recupero il Prodotto BT corrispondente mediante WS ***
            if(c_Orig.Z_Serial_Number_UM__c != old_SerialNumber) {
                
                // Reset del Prodotto BT
                c_Orig.Z_Prodotto__c = null;
                
                //21/06/2016:ABorsani:svuoto data bolla
				c_Orig.Z_Data_Bolla_Vendita__c = null;
                //22/07/2020:GNapoli: aggiunto per BICSWT-786 - 00038100 - Modifica del ws che restituisce l'articolo del serial number
                c_Orig.NumeroBolla__c = null;
                c_Orig.NumeroOrdine__c = null;
                //
                
                Callout_SerialNumber.resultClass retVal = Callout_SerialNumber.WS_getArticolo_Sinc(c_Orig.Z_Serial_Number_UM__c);
                if(retVal.isCalloutExc) {
                    // Se la procedura va in TimeOut non segnalo nulla e non riporto nessun risultato
                    //c_Orig.Z_Prodotto__c = [Select Id From Product2 Where ProductCode = 'MS-PHO0039'].Id;
                    
                } else {
                    // Se recupero l'articolo BT corrispondente lo riporto nel Contratto:
                    // se NON è NULL
                    // se ne ottengo SOLO UNO 
                    // se ne ottengo PIU' di UNO ma tutti UGUALI
                    // e senza segnalare anomalie
                    if(retVal.result != null) {
                        String codArticolo;
                        Integer cont = 0,
                        		contArtDiversi = 0;
                                        
                        for(WS_ArticoloBySeriale.outputArticoloBySeriale res : retVal.result) {
                            
                            // Verifico se ritorna più di un articolo e se questi sono diversi
                        	if(String.isNotBlank(codArticolo) && (codArticolo != res.articolo)){
								contArtDiversi++;
                            }
                            
                            //21/06/2016:ABorsani:considero solo il primo, pertanto viene eseguita solo la prima volta
                            if(cont==0){
                            	codArticolo = res.articolo;
                            	
                        		c_Orig.Z_Data_Bolla_Vendita__c = res.dataBolla;
                                //22/07/2020:GNapoli: aggiunto per BICSWT-786 - 00038100 - Modifica del ws che restituisce l'articolo del serial number
                                c_Orig.NumeroBolla__c = res.numeroBolla;
                                c_Orig.NumeroOrdine__c = String.valueOf(res.numeroOrdine);
                                //
                            }
                            
                            cont++;
                        }
                        
                        //17/06/2016:ABorsani: rimosso controllo SN multipli
                    	//if(String.isNotBlank(codArticolo) && (cont==1 || (cont>1 && contArtDiversi==0)))
                    	if(String.isNotBlank(codArticolo))
							for(Product2 prd : [SELECT Id
												FROM Product2
												WHERE ProductCode = :codArticolo])
	                            // Recupero il Prodotto BT
	                            c_Orig.Z_Prodotto__c = prd.Id;
                    }
                }
            }       
        }       
                         
		// *** Aggiorno il Contratto con Contratto/Servizio e Serial Number UM selezionati ***
        try {
        	
            update c_Orig;
        } catch(DmlException e){
            SystemMessage.messageError(e);
            redirect = true; 
        }

        // Se l'operazione va a buon fine referenzio la pagina del Contratto inserito
		return !redirect? new PageReference('/'+idContratto) : null;
    }
    
    public PageReference cancel() {
        PageReference page = new PageReference('/'+idContratto);        
        page.setRedirect(true);      
        return page;   
    }
    
}