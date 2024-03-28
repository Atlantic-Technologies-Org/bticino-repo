/**
*	Autore:			Alberto Franzini
*	Data creazione:	-
*	Descrizione:	Controllore pagina omonima di creazione contratti
*
**/
public class ContractController {

    public List<Contract> resultListContract;
    
    public String     errorMessage {get;set;}
    public String     errorTitle {get;set;}
    public String     errorSeverity {get;set;}
    public Boolean    errorShow {get;set;}
    public Boolean    showResult {get;set;}
    public Boolean    noAssetResult {get;set;}
    
    public Contract   newContratto {get;set;}
    public Asset      assetOrig {get;set;}
    public String     idImpianto {get;set;}
    //public String     tipoImpianto {get;set;} R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto
    public String     nomeCliACrm {get;set;}
    
    public ContractController (ApexPages.StandardController stdController) {
        errorMessage = '';
        errorTitle = ''; 
        errorSeverity = '';
        errorShow = false;
        showResult = false;
        noAssetResult = false;

        idImpianto = ApexPages.currentPage().getParameters().get('idImpianto');        
        assetOrig = [SELECT Id, Name, /*Z_Tipo_Impianto_Descr__c, R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto */
        			 	Z_Indirizzo_Impianto__c, Z_CAP_Impianto__c, Z_Nazione_Impianto__c,
                     	Z_Localita_Impianto__c, Z_Provincia_Impianto__c, Z_Flag_Installatore_Titolare__c, AccountId,
                     	Z_Flag_Titolare_Cliente_Finale__c, Z_Cliente_Finale__c, Z_Cognome_Cliente_Finale__c,
                     	Z_Nome_Cliente_Finale__c, Z_Ragione_Sociale_Proprietario__c, Z_Indirizzo_Proprietario__c,
                     	Z_CAP_Proprietario__c, Z_Localita_Proprietario__c, Z_Provincia_Proprietario__c, Z_Telefono_Proprietario__c,
                     	Z_Codice_Fiscale_Proprietario__c, Z_Email_Proprietario__c, Z_Fax_Proprietario__c, Z_Codice_Impianto__c, Z_Cod_Impianto__c  
                     FROM Asset
                     WHERE Id = :idImpianto];
        this.startIns();              
    }
    
    public PageReference startIns() {
        errorMessage = '';
        
        // Inserisco i DATI CONTRATTO che riporto dall'impianto
        newContratto = new Contract();
        newContratto.Z_Impianto__c = idImpianto;
        //tipoImpianto = assetOrig.Z_Tipo_Impianto_Descr__c; R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto
        
        // Inserisco il codice del contratto = codice impianto se non differentemente specificato
        // + un progressivo nel caso esistano già dei contratti per quell'impianto
        /*List<Contract> lCon = [Select Id From Contract Where Z_Impianto__c = :assetOrig.Id];
        if(lCon.isEmpty()) {
            newContratto.Name = assetOrig.Name;
        } else {
            Integer cont = lCon.size() + 1;
            newContratto.Name = assetOrig.Name + ' - CONTR. ' + String.valueOf(cont);
        }*/
        
        // Inserisco il codice del contratto = codice impianto, all'Attivazione verifico che
        // non ne esista già uno dello stesso Tipo e Attivato
        newContratto.Name = assetOrig.Z_Cod_Impianto__c;
        
        // Inserisco la data iniziale = giorno di creazione e la data di acquisto
        newContratto.StartDate = Date.Today();
        newContratto.Z_Data_Acquisto__c = Date.Today();

        // Inserisco il Titolare riprendendolo da quello dell'impianto
        if(assetOrig.Z_Flag_Installatore_Titolare__c) {
            newContratto.AccountId = assetOrig.AccountId; 
            nomeCliACrm = [SELECT Name FROM Account WHERE Id = :newContratto.AccountId].Name;
            
            // Carico i campi corrispondenti
            for(Contact c : [SELECT LastName, FirstName
            				FROM Contact
                            WHERE AccountId = :newContratto.AccountId AND
                            		Z_Nominativo_Principale__c = TRUE]) {
                newContratto.Z_Cognome_Titolare_Impianto__c = c.LastName;
                newContratto.Z_Nome_Titolare_Impianto__c = c.FirstName;
            }
                
            Account acc = [SELECT BillingStreet, BillingState, BillingPostalCode, BillingCountry, BillingCity,
                           			Z_Posta_Elettronica__c, Z_Codice_Fiscale__c, Phone, Fax  
                           FROM Account
                           WHERE Id = :newContratto.AccountId];
                           
            newContratto.Z_Ragione_Sociale_Proprietario__c 		= null;
            newContratto.Z_Indirizzo_Proprietario__c 			= acc.BillingStreet;
            newContratto.Z_Provincia_Proprietario__c 			= acc.BillingState;
            newContratto.Z_CAP_Proprietario__c 					= acc.BillingPostalCode;
            newContratto.Z_Localita_Proprietario__c 			= acc.BillingCity;             
            newContratto.Z_Telefono_Proprietario__c 			= acc.Phone;
            newContratto.Z_Email_Proprietario__c 				= acc.Z_Posta_Elettronica__c;
            newContratto.Z_Codice_Fiscale_Proprietario__c 		= acc.Z_Codice_Fiscale__c;
            newContratto.Z_Fax_Proprietario__c 					= acc.Fax;
            
        } else {
            // Se il Titolare è il Cliente Finale
            newContratto.AccountId = assetOrig.Z_Cliente_Finale__c;
            nomeCliACrm = [SELECT Name
            				FROM Account
            				WHERE Id = :newContratto.AccountId].Name;
            newContratto.Z_Ragione_Sociale_Proprietario__c 	= assetOrig.Z_Ragione_Sociale_Proprietario__c;
            newContratto.Z_Cognome_Titolare_Impianto__c 	= assetOrig.Z_Cognome_Cliente_Finale__c;
            newContratto.Z_Nome_Titolare_Impianto__c 		= assetOrig.Z_Nome_Cliente_Finale__c;
            newContratto.Z_Indirizzo_Proprietario__c 		= assetOrig.Z_Indirizzo_Proprietario__c;
            newContratto.Z_CAP_Proprietario__c 				= assetOrig.Z_CAP_Proprietario__c;
            newContratto.Z_Localita_Proprietario__c 		= assetOrig.Z_Localita_Proprietario__c;
            newContratto.Z_Provincia_Proprietario__c 		= assetOrig.Z_Provincia_Proprietario__c;
            newContratto.Z_Telefono_Proprietario__c 		= assetOrig.Z_Telefono_Proprietario__c;
            newContratto.Z_Fax_Proprietario__c 				= assetOrig.Z_Fax_Proprietario__c;
            newContratto.Z_Codice_Fiscale_Proprietario__c 	= assetOrig.Z_Codice_Fiscale_Proprietario__c;
            newContratto.Z_Email_Proprietario__c 			= assetOrig.Z_Email_Proprietario__c;

        }
        
        // Inserisco l'utente approvatore
        //newContratto.Z_Approvatore_contratto__c = [select Id From User Where alias = 'mmurg'].Id;
        newContratto.Z_Approvatore_contratto__c = [SELECT Id FROM User WHERE alias = 'DSI'].Id;

        // Inserisco la Provenienza
        newContratto.Z_Provenienza__c = Cost.CONTRACT_PROVENIENZA_BO;

        // Redirect su pagina VF di creazione contratto
        PageReference pageRef = new PageReference('/apex/creaContratto?retURL=%2F02i%2Fo');    
        return pageRef; 
    }
    
    public PageReference Save() {
        return Check(false);
    }
    
    public PageReference SaveAndNew() {
        return Check(true);
    }
    
    public PageReference Check(Boolean saveAndNew) {
    
        // *** Verifico i dati inseriti *** 
        Boolean redirect = false;
        Boolean findError = false;      
        if(newContratto.Name == null) {
            findError = true;
            errorMessage = 'Il campo Codice Contratto è obbligatorio.';                 
        }
        if(newContratto.StartDate == null && !findError) {
            findError = true;
            errorMessage = 'Il campo Data Inizio è obbligatorio.';                  
        }
        if(newContratto.Z_Data_Scadenza__c != null && newContratto.Z_Intervallo_di_Allert__c == null && !findError) {
            findError = true;
            errorMessage = 'Il campo Intervallo di Alert è obbligatorio se la Data di Scadenza è stata specificata.';                   
        }
        if(newContratto.AccountId == null && !findError) {
            findError = true;
            errorMessage = 'Il campo Ragione Sociale Titolare è obbligatorio.';
        }
        /* R.S. - 20151230 Eliminazione Tipologia Contratto
        if(newContratto.Z_Tipologia__c == null && !findError) {
            findError = true;
            errorMessage = 'Il campo Tipologia Contratto è obbligatorio.';
        }        
        R.S. - 20151230 Eliminazione Tipologia Contratto */
        // Verifico che sia stato selezionato il Tipo Impianto
        /* INIZIO - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto
        if(tipoImpianto == null && !findError) {
            findError = true;
            errorMessage = 'Attenzione: per inserire un contratto occorre specificare la Tipologia sull\'impianto di riferimento.'; 
        }
        
        
        if(newContratto.Z_Tipologia__c != null && !findError) {
            
            // Verifico la congruenza tra Tipo Contratto e Tipo Impianto
            String  tipoContratto = newContratto.Z_Tipologia__c.substring(0,4).toUpperCase();       
            
            if(!tipoImpianto.contains(tipoContratto) && !findError) {
                findError = true;
                errorMessage = 'Il campo Tipologia Contratto è incongruente con la Tipologia dell\'Impianto di riferimento.';
            }
            
            // Verifico di non aver inserito il Servizio manualmente nel caso di contratto di Tipo UM
            if(newContratto.Z_Tipologia__c.contains('UM') && newContratto.Z_Codice_Prodotto_MH__c != null && !findError) {
                findError = true;
                errorMessage = 'Il campo Contratto/Servizio è inseribile solo per contratti di Tipo diverso da Ups - Metasystem, '+
                               'per il quale si deve inserire quel valore nella sezione corrispondente.';   
            }
            
            // Verifico di aver inserito Servizio e Serial Number nel caso di contratto di Tipo UM
            if(newContratto.Z_Tipologia__c.contains('UM') && !findError &&
              (newContratto.Z_Codice_Prodotto__c == null || newContratto.Z_Serial_Number_UM__c == null) ) {
                findError = true;
                errorMessage = 'Attenzione: è necessario inserire il Contratto/Servizio ed il Serial Number per contratti di Tipo Ups - Metasystem.';   
            }
            
            // Verifico di non inserire il Serial Number per contratti NON UM
            if(!newContratto.Z_Tipologia__c.contains('UM') && !findError) {
                if(newContratto.Z_Serial_Number_UM__c != null) {
                    findError = true;
                    errorMessage = 'Attenzione: il Serial Number NON può essere inserito per contratti di Tipo diverso da Ups - Metasystem.';   
                }
            }
        }
		FINE - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto */
        // *** Verifiche e decodifica SERIAL NUMBER UM ***
        // 1. L'impianto deve essere di tipo UM (vedi sopra)
        // 2. Il S.N. non può essere già usato in un altro Contratto ancora ATTIVATO
        // 3. Il S.N. deve avere il formato corretto
        // 4. Mediante WS recupero l'articolo BT corrispondente al Serial Number

        if(!findError) {
        	
            // Verifico che il Serial Number UM non sia già stato utilizzato
            // if(newContratto.Z_Tipologia__c.contains('UM') && newContratto.Z_Serial_Number_UM__c != null) { R.S. - 20151230 Eliminazione Tipologia Contratto
            if(newContratto.Z_Serial_Number_UM__c != null) { //R.S. - 20151230 Eliminazione Tipologia Contratto
            	
            	
               	//09/02/2017:ABorsani:commentato per rimozione controllo SN duplicato in fase bozza
                //List<Contract> lc = [Select Z_Serial_Number_UM__c, Z_Impianto__r.Z_Cod_Impianto__c, Z_Impianto__r.Name, 
                //                     		Z_Impianto__c, Z_Codice_Prodotto__c, Name, Id, Status 
                //                     From Contract c
                //                     Where Z_Serial_Number_UM__c = :newContratto.Z_Serial_Number_UM__c
                //                     and Status = 'Attivato'];
                //if(!lc.isEmpty()) {
                //    findError = true;
                //    for(Contract c : lc) {
                //    	errorMessage = 'ATTENZIONE: impossibile inserire il Serial Number UM perché è già utilizzato '+
                //                       'nel Contratto: '+c.Name+' relativo all\'Impianto: '+c.Z_Impianto__r.Name+' - cod. '+c.Z_Impianto__r.Z_Cod_Impianto__c+
                //                       ' ed il Contratto è ancora ATTIVATO.';
                //    }
                //}
                //
                
                /* 13/11/2017:ABorsani:commentato controllo formato
                
                // Verifico che il Serial Number UM sia nel formato corretto
                if(newContratto.Z_Serial_Number_UM__c.length() < 6) {
                    findError = true;
                    errorMessage = 'ATTENZIONE: il Serial Number specificato non è corretto, verificare la lunghezza.';
                } else {
                
                    // Verifico l'anno
                    String aSN = newContratto.Z_Serial_Number_UM__c.substring(0,1);
                    if(aSN.isNumeric()) {
                        findError = true;
                        errorMessage = 'ATTENZIONE: Serial Number non corretto, controllare la lettera corrispondente all\'anno di produzione.';
                    }
                    
                    // Verifico la settimana    
                    String sSN = newContratto.Z_Serial_Number_UM__c.substring(1,3);  
                    if(!sSN.isNumeric()) {
                        findError = true;
                        errorMessage = 'ATTENZIONE: Serial Number non corretto, controllare i caratteri corrispondenti alla settimana di produzione.';
                    }
                
                    // Verifico il Modello UPS
                    String modUPS = newContratto.Z_Serial_Number_UM__c.substring(3,5);
                    //List<Z_Modello_UPS__c> lmUPS = [Select Id, Name, Z_Descrizione_Modello_UPS__c, Z_Prodotto_BT__c
                    //                                From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = :modUPS];
                    //if(lmUPS.isEmpty()) {
                    //    findError = true;
                    //    errorMessage = 'ATTENZIONE: Serial Number non corretto, il codice Modello UPS inserito "'+modUPS+'" non esiste.';
                    //}
                
                    // Verifico il N° progressivo
                    String nProgr = newContratto.Z_Serial_Number_UM__c.substring(5,newContratto.Z_Serial_Number_UM__c.length());
                    if(!nProgr.isNumeric()) {
                        findError = true;
                        errorMessage = 'ATTENZIONE: Serial Number non corretto, correggere il numero progressivo '+nProgr+'.';
                    }               
                }
                
                */
                
                //21/06/2016:ABorsani:aggiunto ripristino
                newContratto.Z_Prodotto__c = null;
                newContratto.Z_Data_Bolla_Vendita__c = null;
                //22/07/2020:GNapoli: aggiunto per BICSWT-786 - 00038100 - Modifica del ws che restituisce l'articolo del serial number
                newContratto.NumeroBolla__c = null;
                newContratto.NumeroOrdine__c = null;
                //
                
                // Per UM - Recupero via WS il Prodotto BT (la Data ed il Numero di Bolla) corrispondente al Serial Number 
                Callout_SerialNumber.resultClass retVal = Callout_SerialNumber.WS_getArticolo_Sinc(newContratto.Z_Serial_Number_UM__c);
                if(retVal.isCalloutExc) {
                    // Se la procedura va in TimeOut non segnalo nulla e non riporto nessun risultato
                    //findError = true;
                    //errorMessage = 'ATTENZIONE: Serial Number TimeOut!';
                } else {
                	
                    // Se recupero l'articolo BT corrispondente lo riporto nel Contratto:
                    // se NON è NULL
                    // se ne ottengo SOLO UNO 
                    // se ne ottengo PIU' di UNO ma tutti UGUALI
                    // e senza segnalare anomalie
                    system.debug('*** retVal.result: ' + retVal.result);
                    if(retVal.result != null) {
                    	
                        String codArticolo;
                        Integer cont = 0;
                        Integer contArtDiversi = 0;
                        
                        for(WS_ArticoloBySeriale.outputArticoloBySeriale res : retVal.result) {
                            
                            // Verifico se ritorna più di un articolo e se questi sono diversi
                        	if(String.isNotBlank(codArticolo) && (codArticolo != res.articolo))
								contArtDiversi++;
                            
                            //31/07/2015:SAnastasi: PPM Luglio 2015 - ticket 78886 - viene considerata solo la data bolla di vendita del primo articolo
                            if (cont == 0){
                            	
                                newContratto.Z_Data_Bolla_Vendita__c = res.dataBolla;
                                //22/07/2020:GNapoli: aggiunto per BICSWT-786 - 00038100 - Modifica del ws che restituisce l'articolo del serial number
                                newContratto.NumeroBolla__c = res.numeroBolla;
                                newContratto.NumeroOrdine__c = String.valueOf(res.numeroOrdine);
                                //
                                
                                //21/06/2016:ABorsani:considero solo il primo, pertanto viene eseguita solo la prima volta
                                codArticolo = res.articolo;
                            }
                            //
                            
                            //21/06/2016:ABorsani:commentata e spostata di sopra
                            //codArticolo = res.articolo;
                            cont++;
                        }
                        
                        //17/06/2016:ABorsani: rimosso controllo SN multipli
						//if(String.isNotBlank(codArticolo) && (cont==1 || (cont>1 && contArtDiversi==0)))
						if(String.isNotBlank(codArticolo))
	                        for(Product2 prd : [SELECT Id
	                        					FROM Product2
	                        					WHERE ProductCode = :codArticolo])
	                            newContratto.Z_Prodotto__c = prd.Id;
                    }
                }
                /*  FIRST VERSION con 1 solo risultato contemplato
                Callout_SerialNumber.resultClass retVal = Callout_SerialNumber.WS_getArticolo_Sinc(newContratto.Z_Serial_Number_UM__c);
                if(retVal.isCalloutExc) {
                    // Se la procedura va in TimeOut non segnalo nulla e non riporto nessun risultato
                    //findError = true;
                    //errorMessage = 'ATTENZIONE: Serial Number TimeOut!';
                } else {
                    // Se recupero l'articolo BT corrispondente lo riporto nel Contratto
                    // solamente se NON è NULL e se ne ottengo SOLO UNO - senza segnalare anomalie
                    if(retVal.result != null) {
                        String articolo;
                        Integer cont = 0;
                        for(WS_ArticoloBySeriale.outputArticoloBySeriale res : retVal.result) {
                            articolo = res.articolo;
                            cont++;
                        }
                        if(articolo!=null && articolo!='' && cont==1) {
                            List<Product2> lPrd = [Select Id From Product2 Where ProductCode = :articolo];
                            if(!lPrd.isEmpty()) {
                                for(Product2 prd : lPrd) {
                                    newContratto.Z_Prodotto__c = prd.Id;
                                }
                            }                        
                        }                       
                    }
                }*/                                              
            }
        }
        
        if(findError) {
            errorTitle = 'Inserimento Contratto';
            errorSeverity = 'warning';
            errorShow = true;
            return null;
        }        
        // ***
        
        // Sostituisco il Cliente Titolare con quello Alternativo se questo viene specificato
        Account acc = new Account();
        if(newContratto.Z_Altro_Cliente_Titolare__c != null) {
            newContratto.AccountId = newContratto.Z_Altro_Cliente_Titolare__c;    

            acc = [SELECT BillingStreet, BillingState, BillingPostalCode, BillingCountry, BillingCity,
                   			Z_Posta_Elettronica__c, Z_Partita_IVA__c, Phone, Fax, Z_Codice_Fiscale__c  
                   FROM Account
                   WHERE Id = :newContratto.AccountId];

            newContratto.Z_Ragione_Sociale_Proprietario__c 	= null;
            newContratto.Z_Indirizzo_Proprietario__c 		= acc.BillingStreet;
            newContratto.Z_Provincia_Proprietario__c 		= acc.BillingState;
            newContratto.Z_CAP_Proprietario__c 				= acc.BillingPostalCode;
            newContratto.Z_Localita_Proprietario__c 		= acc.BillingCity;             
            newContratto.Z_Telefono_Proprietario__c 		= acc.Phone;
            newContratto.Z_Email_Proprietario__c 			= acc.Z_Posta_Elettronica__c;
            newContratto.Z_Codice_Fiscale_Proprietario__c 	= acc.Z_Codice_Fiscale__c;
            newContratto.Z_Fax_Proprietario__c 				= acc.Fax;
            
            for(Contact c : [SELECT Z_Nominativo_Principale__c, LastName, Id, FirstName, AccountId
                              FROM Contact
                              WHERE AccountId = :acc.Id AND Z_Nominativo_Principale__c = TRUE]) {
                newContratto.Z_Cognome_Titolare_Impianto__c = c.LastName;
                newContratto.Z_Nome_Titolare_Impianto__c = c.FirstName;
            } 
        }
        
        // Imposto l'indirizzo di Fatturazione del Cliente selezionato      
        newContratto.BillingStreet 		= acc.BillingStreet;
        newContratto.BillingState 		= acc.BillingState;
        newContratto.BillingPostalCode 	= acc.BillingPostalCode;
        newContratto.BillingCountry 	= acc.BillingCountry;
        newContratto.BillingCity 		= acc.BillingCity;
        
        // Riporto la P.Iva, il Telefono, il Fax e l'Email del Cliente selezionato              
        newContratto.Z_Telefono__c 			= acc.Phone;
        newContratto.Z_Posta_Elettronica__c = acc.Z_Posta_Elettronica__c;
        newContratto.Z_PIVA__c 				= acc.Z_Partita_IVA__c;
        newContratto.Z_Fax__c 				= acc.Fax;
         
        // Associo il/i Contratto/i all'Impianto
        newContratto.Z_Impianto__c = assetOrig.Id;

        // L'aggiornamento sul Contratto di Località, Indirizzo, CAP e Provincia dell'Impianto associato
        // e delle Funzioni Impianto (nel caso sia un Contratto MH) è fatto dal trigger
        // Contract_BI_BU_Recupero_Funzioni_e_Indirizzo_Impianto       
                         
        // Inserisco il nuovo Contratto
        try {
            insert newContratto;
        } catch(DMLException e){            
            systemMessage.MessageError(e);
            redirect = true;
            return null;
        }
        
        // Se l'operazione va a buon fine referenzio la pagina del Contratto inserito
        // e brucio il Serial Number nel caso UM
        if (!redirect) {
            
            // Brucio il Serial Number
            /*if(newContratto.Z_Ser_Number__c != null) {
                Z_Serial_Number__c sNum = [Select Z_Contratto__c, Z_Codice_Serial_Number__c, Name, Id 
                                           From Z_Serial_Number__c 
                                          Where Id = :newContratto.Z_Ser_Number__c];
                sNum.Z_Contratto__c = newContratto.Id;
                Update sNum;
            }*/

            if(!saveAndNew)
                return new PageReference('/'+newContratto.Id);
            else{
                // Se seleziono Salva e Nuovo
                startIns();
                return null;
            }
        } else 
            return null;
    }
    
    public PageReference cancel() {
        PageReference page = new PageReference('/'+idImpianto);        
        page.setRedirect(true);      
        return page;   
    }
    
}