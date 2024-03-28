/**
*	Autore:			Alberto Franzini
*	Data creazione:	
*	Descrizione:	Controllore della pagina omonima per la creazione dell'asset/contratto
*
**/
public /*with sharing*/ class SearchAssetController {

    public List<Asset> resultListAsset;
    
    public String errorTitle {get;set;}
    public String errorSeverity {get;set;}
    public String errorMessage {get;set;}
    public boolean errorShow {get;set;}
    public boolean showResult {get;set;}
    public Integer numImpianti  {get;set;}
    
    // Criteri di ricerca
    public String searchImpianto        {get;set;}
    public String searchNomeImpianto    {get;set;}
    public String searchTipoImpianto    {get;set;}
    public String searchLocaImpianto    {get;set;}
    public String searchTipoContratto   {get;set;}
    public String searchNameAccount     {get;set;}
    public String searchCliFinale       {get;set;}
    public String searchCliInstallatore {get;set;}
    public String searchPIva            {get;set;}
    public String searchCodContratto    {get;set;}
    public String searchSerNumber       {get;set;}
    
    public boolean emptyAssetList       {get;set;}
    public boolean noAssetResult        {get;set;}
    
    public Asset newImpianto            {get;set;}
    public Asset lockedAsset            {get;set;}
    public Contract newContratto        {get;set;}
    public Contract newContract         {get;set;}
    
    public List<String> lSerNum         {get;set;}
    public String       serNum          {get;set;}
    
    public Boolean	flagCreazioneContratto {get;set;} //R.S. - 20160128 Eliminazione Tipologia Impianto e Contratto
    
    public SearchAssetController (ApexPages.StandardController stdController) {
    	
    	flagCreazioneContratto 	= false;
        numImpianti 			= 0;
        errorTitle 				= '';
        errorMessage 			= '';
        errorSeverity 			= '';
        showResult 				= false;
        noAssetResult 			= false;
        errorShow 				= false; 
        lockedAsset 			= new Asset(); 
        
        // Se rientro dalla pagina di decodifica dei serial number riporto quel valore sul campo di ricerca
        searchSerNumber = ApexPages.currentPage().getParameters().get('serNumb'); 
    }

    public PageReference createNewAsset(){
      
      	PageReference retPage;
      
      	//17/03/2016:ABorsani:commentato controllo
      	//
        //// BLOCCO l'Inserimento mediante pulsante NUOVO di un IMPIANTO di Tipo 'MH' (tranne per DSI)
        ////String uteRole = [Select Id, Name From UserRole Where Id = :UserInfo.getUserRoleId()].Name;
        ////if(searchTipoImpianto != null && searchTipoImpianto != '' && uteRole != Cost.RUOLO_DSI) {
        //    if(searchTipoImpianto.contains('MH')) {
        //        errorTitle = 'Tipologia Impianto';            
        //        errorMessage = 'Impossibile creare da BIC un Impianto di Tipo My Home!';           
        //        errorSeverity = 'warning';            
        //        errorShow = true;
        //        showResult = false; // per far scomparire il pulsante NUOVO e cancellare la RICERCA
        //        numImpianti = 0;    // per resettare il numero degli impianti ottenuti
        //        return null;
        //    }               
        //}
        
        //17/03/2016:ABorsani:commentato controllo sul ruolo e sostituito dal custom setting
        UserPermission__c upCS = UserPermission__c.getInstance();
        system.debug('$$$ upCS '+upCS);
        
        // CONSENTO l'inserimento di un nuovo Impianto solo agli utenti seguenti
        //if(uteRole != Cost.RUOLO_DSI && uteRole != Cost.RUOLO_DCIMSE) {
        if(!upCS.Z_CreaImpianti__c){
        	
            errorTitle = 'Creazione Impianto';            
            errorMessage = 'ATTENZIONE: non avete i privilegi per inserire un nuovo Impianto!';           
            errorSeverity = 'warning';            
            errorShow = true;
            showResult = false; // per far scomparire il pulsante NUOVO e cancellare la RICERCA
            numImpianti = 0;    // per resettare il numero degli impianti ottenuti
        }else{
        	
        	startIns();
        	
        	//Redirect su pagina VF di creazione impianto
        	retPage = new PageReference('/apex/creaImpianto?retURL=%2F001%2Fo');   
        }
        
        return retPage;
    }

    public List<Asset> getresultListAsset() {
        return resultListAsset;
    }

    public PageReference cancel(){
        PageReference retPage = new PageReference('/apex/searchImpianto');
        return retPage;
    }
    
    public void search() {
    	
        resultListAsset = null;
        errorShow 		= false;
        
        Integer lenTipoImpianto 	= 0,
        		lenTipoContratto 	= 0;
        		
        if(lockedAsset != null) {
            if(lockedAsset.Z_Tipo_Impianto_Sel__c != null) {
                searchTipoImpianto = lockedAsset.Z_Tipo_Impianto_Sel__c;
                lenTipoImpianto = lockedAsset.Z_Tipo_Impianto_Sel__c.length();
            } else {
                searchTipoImpianto = null;
                lenTipoImpianto = 0;            
            }
            if(lockedAsset.Z_Tipo_Contratto_Sel__c != null) {
                searchTipoContratto = lockedAsset.Z_Tipo_Contratto_Sel__c;
                lenTipoContratto = lockedAsset.Z_Tipo_Contratto_Sel__c.length();
            } else {
                searchTipoContratto = null;
                lenTipoContratto = 0;
            }
        } 
        
        // Impedisco la ricerca per Codice Contratto o Serial Number insieme agli altri criteri
        if((searchImpianto.length()>0 || searchNameAccount.length()>0 || searchCliFinale.length()>0 || searchLocaImpianto.length()>0 || 
           searchNomeImpianto.length()>0 || lenTipoContratto>0 || lenTipoImpianto>0 || searchPIva.length()>0) &&
           (searchCodContratto.length()>0 || searchSerNumber.length()>0)) {    
            errorTitle = 'Criteri di ricerca';
            errorMessage = 'Impossibile cercare per Codice Contratto e Serial Number insieme agli altri criteri di ricerca.';
            errorSeverity = 'warning';
            errorShow = true; 
        } else {
            // RICERCA 
            if(searchImpianto.length()>2 || searchNameAccount.length()>2 || searchCliFinale.length()>2 || searchLocaImpianto.length()>2 || 
               searchNomeImpianto.length()>2 || lenTipoContratto>0 || lenTipoImpianto>0 || searchPIva.length()>2 ||
               searchCodContratto.length()>2 || searchSerNumber.length()>2)       
            {
                Asset lockedAsset2 = new Asset();
                lockedAsset2.Z_Account_Norm__c = Normalization.BasicNormalize(this.searchNameAccount);
                lockedAsset2.Z_Cliente_Finale_Normalizzato__c = Normalization.BasicNormalize(this.searchCliFinale);
                //lockedAsset2.Z_Cod_Impianto__c = this.searchImpianto; 
                lockedAsset2.Name = this.searchNomeImpianto;
                lockedAsset2.Z_Tipo_Impianto_Sel__c = searchTipoImpianto;
                lockedAsset2.Z_Tipo_Contratto_Sel__c = searchTipoContratto;
                lockedAsset2.Z_Localita_Impianto__c = searchLocaImpianto; //Normalization.BasicNormalize(this.searchLocaImpianto);
                lockedAsset2.Z_Partita_Iva_Cli_Finale__c = searchPIva; 
                lockedAsset2.Z_Partita_Iva_Installatore__c = searchPIva;                                
                try 
                {
                    resultListAsset = Score.CalculateAssetScoreSFBI(lockedAsset2,searchImpianto,searchCodContratto,searchSerNumber);
                    numImpianti = resultListAsset.size();
                    emptyAssetList = resultListAsset.isEmpty() ? true : false;
                    noAssetResult = emptyAssetList;  
                    showResult = true;
                } catch (Exception e) {
                    errorTitle = e.getMessage();
                    errorMessage = e.getMessage();
                    errorSeverity = 'error';
                    errorShow = true;
                }
            }else
            {
                errorTitle = 'Criteri di ricerca';
                errorMessage = 'Compilare almeno uno dei criteri di ricerca inserendo almeno 3 caratteri.';
                errorSeverity = 'warning';
                errorShow = true;
            }
        }
    }
    
    public void startIns() {
    
        Integer i = 1;
        Integer y = 2;
        lSerNum = new List<String>();
        lSerNum.add(String.valueOf(i));
        lSerNum.add(String.valueOf(y));         
        errorTitle = '';
        errorMessage = '';
        
        // Dati IMPIANTO
        newImpianto = new Asset();
        
        // Inserisco gli eventuali dati del Impianto già valorizzati nella form di ricerca
        //if(searchImpianto.length()>2) newImpianto.Z_Cod_Impianto__c = searchImpianto;
        // Alla creazione il codice impianto viene generato automaticamente
        
        Account accNonFatt = [Select Id, Name
        					 From Account
        					 Where Z_IDCliente__c = :Cost.CLINONACRM and
        					 		Z_Macrocategoria__c = :Cost.MacroCAT_CFI];  // Cli 7777-001
        system.debug('$$$ accNonFatt '+accNonFatt);
        
        // Riporto il cliente inserito nella form di ricerca solo se verifico la sua unicità
        if(String.isNotBlank(searchNameAccount) && searchNameAccount.length()>2) {           
            
            String nomeCliNorm = '%'+Normalization.BasicNormalize(searchNameAccount)+'%'; // Lavoro sul campo normalizzato
            system.debug('$$$ nomeCliNorm '+nomeCliNorm);
            
            //Account accNonFatt = [Select Id, Name From Account Where Z_IDCliente__c = :Cost.CLINONACRM and Z_Macrocategoria__c = 'CFI'];  // Cli 7777-001            
            List<Account> accList = [Select Id
            						from Account
            						where Z_Name_Norm__c LIKE :nomeCliNorm and
            								id!=:accNonFatt.Id
            								//Name != :accNonFatt.Name
            						limit 2];
            								            
            if(accList.size()==1) {
                for(Account a :accList) {
                    newImpianto.AccountId = a.Id;
                }
            } else { 
                errorTitle = 'Cliente Installatore';            
                errorMessage = 'Impossibile riportare in automatico sul Cliente Installatore quello di ricerca perché ne esistono più di uno!';           
                errorSeverity = 'warning';            
                errorShow = true;
            }
        }

        // Riporto il cliente inserito nella form di ricerca solo se verifico la sua unicità tra i CFI
        if(String.isNotBlank(searchCliFinale) && searchCliFinale.length()>2) {
            
            String nomeCliFinNorm = '%'+Normalization.BasicNormalize(searchCliFinale)+'%'; // Lavoro sul campo normalizzato
            system.debug('$$$ nomeCliNorm '+nomeCliFinNorm);
                
            //Account accNonFatt = [Select Id, Name From Account Where Z_IDCliente__c = :Cost.CLINONACRM and Z_Macrocategoria__c = 'CFI'];  // Cli 7777-001            
            List<Account> accList = [Select Id
            						from Account
            						where Z_Name_Norm__c LIKE :nomeCliFinNorm and 
            								Z_Macrocategoria__c = :Cost.MacroCAT_CFI and 
            								id!=: accNonFatt.Id
            								//Name != :accNonFatt.Name
            						limit 2];
            
            // Se non esiste a CRM come CFI lo riporto sulla Ragione Sociale digitabile
            if(accList.isEmpty()) {
                newImpianto.Z_Ragione_Sociale_Proprietario__c = searchCliFinale;
            } else {
                // Se ne esiste 1 solo a CRM riporto quello, se ne trovo più di uno segnalo l'anomalia
                if(accList.size()==1) {
                	
                    for(Account a :accList) {
                        newImpianto.Z_Cliente_Finale__c = a.Id;
                        
                        // Se esiste il Nominativo Principale riporto Cognome e Nome
                        for(Contact c : [Select LastName, FirstName
                    						From Contact
                                        	Where AccountId = :a.Id and
                                        		Z_Nominativo_Principale__c = true]) {
                            newImpianto.Z_Cognome_Cliente_Finale__c = c.LastName;
                            newImpianto.Z_Nome_Cliente_Finale__c = c.FirstName;
                        } 
                    }
                    
                } else {            
                    errorTitle += (errorTitle!=''?' - ':'')+'Cliente Finale';            
                    errorMessage += (errorMessage!=''?' - ':'')+'Impossibile riportare in automatico il Proprietario perché ne esistono più di uno a CRM!';           
                    errorSeverity = 'warning';            
                    errorShow = true;                
                }
            }            
        }
                
        // Imposto lo STATO dell'Impianto Attivo di default
        newImpianto.Status = '1';
        
        // Imposto il NOME di default se viene specificato lui oppure il Codice Impianto
        if(String.isNotBlank(searchNomeImpianto)) {
            newImpianto.Name = searchNomeImpianto;
        }
        /*} else if(newImpianto.Z_Cod_Impianto__c != null && newImpianto.Z_Cod_Impianto__c != '') {
            newImpianto.Name = 'Impianto ' + newImpianto.Z_Cod_Impianto__c;
        }*/
        
        // Imposto la Località se specificata
        if(String.isNotBlank(searchLocaImpianto)) {
            newImpianto.Z_Localita_Impianto__c = searchLocaImpianto;
        }
        
        /* INIZIO - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto
        // Imposto i Tipo Impianto e Tipo Contratto se specificati
        if(searchTipoImpianto != null && searchTipoImpianto != '') {
            newImpianto.Z_Tipo_Impianto_Descr__c = searchTipoImpianto;
        }
        
        if(searchTipoContratto != null && searchTipoContratto != '') {
            newImpianto.Z_Tipo_Contratto__c = searchTipoContratto;
        }
		FINE - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto */
		
        // Imposto la TIPOLOGIA via trigger: scrivendo Z_Type__c aggiorno Z_Value_Type__c e viceversa        
        
        // DATI CONTRATTO ASSOCIATO
        newContratto = new Contract();
        newContratto.Z_Impianto__c = newImpianto.Id;

        // Imposto Codice Contratto e Serial Number
        if(String.isNotBlank(searchCodContratto)) {
            newContratto.Name = searchCodContratto;
        } 
        // Con il nuovo cod.Imp non lo riporto più xé il cod.Imp non sarà quello che imposto in ricerca!!!
        /*else {
            // Inserisco il codice del contratto = codice impianto se non differentemente specificato
            if(searchImpianto.length()>2) newContratto.Name = searchImpianto;             
        }*/
        if(String.isNotBlank(searchSerNumber)) {
            newContratto.Z_Serial_Number_UM__c = searchSerNumber;
        }
      
        // Inserisco la data di acquisto e la data iniziale = giorno di creazione
        newContratto.Z_Data_Acquisto__c = Date.Today();
        newContratto.StartDate = Date.Today();

        // Inserisco l'utente approvatore
        //newContratto.Z_Approvatore_contratto__c = [select Id From User Where alias = 'mmurg'].Id;
        newContratto.Z_Approvatore_contratto__c = [select Id From User Where alias = 'DSI'].Id;
        
        // Inserisco la Provenienza
        newContratto.Z_Provenienza__c = Cost.CONTRACT_PROVENIENZA_BO;
    }

    public PageReference Save(){
    	
        return Check(false);
    }
    
    public PageReference SaveAndNew(){
    	
        return Check(true);
    }
    
    public PageReference Check(Boolean saveAndNew){
    	
        SavePoint sp;
        PageReference retPage;
        
        try {
            
            //17/03/2016:ABorsani:commentato controllo sul ruolo e sostituito dal custom setting
	        UserPermission__c upCS = UserPermission__c.getInstance();
	        // CONSENTO l'inserimento di un nuovo Impianto solo agli utenti seguenti
	        if(!upCS.Z_CreaImpianti__c){
	            errorTitle = 'Creazione Impianto';            
	            errorMessage = 'ATTENZIONE: non avete i privilegi per inserire un nuovo Impianto!';           
	            errorSeverity = 'warning';            
	            errorShow = true;
	            return null;
	        }
            //
            
            Account accCliNoCRM = [Select Id, Name
            					   From Account
            					   Where Z_Macrocategoria__c = :Cost.MACROCAT_CFI and
            					   			Z_IDCliente__c = :Cost.CLINONACRM];
            
            if(newImpianto==null)
            	newImpianto = new Asset();
            
            if(newContratto==null)
            	newContratto = new Contract();
            
            // Reset CLIENTE A CRM se 7777-001 (serve nel caso vada in errore il salvataggio)
            if(newImpianto.Z_Cliente_Finale__c == accCliNoCRM.Id)
                newImpianto.Z_Cliente_Finale__c = null;            	
            
            // Verifico la presenza dei campi obbligatori
            /*if(newImpianto.Name == null) {
                errorMessage = 'Il campo Nome Impianto è obbligatorio!';
                errorTitle = 'Nome Impianto';
                errorSeverity = 'warning';
                errorShow = true;
                return null;                
            }*/
            /*if(newImpianto.Z_Cod_Impianto__c == null) {
                errorMessage = 'Il campo Codice Impianto è obbligatorio!';
                errorTitle = 'Codice Impianto';
                errorSeverity = 'warning';
                errorShow = true;
                return null;                
            }*/
            // Inserisco un nome impianto perché è obbligatorio se no va in errore la deduplica
            // Poi il trigger inserisce un nome legato al codice impianto
            if(newImpianto.Name == null) {
                newImpianto.Name = 'Impianto xxx';
            }
            
            // Controllo se esiste già un Impianto con quel codice normalizzato e con la stessa origine
            // nImp può essere uguale a 1 o 0 in quanto non ci possono essere più Impianti con lo stesso codice.
            Integer nImp = 0;
            
            // Ri-Normalizzo il Nome impianto ed il Codice Impianto e ricavo il profilo dell'utente
            //newImpianto.Z_Nome_Impianto_Norm__c = Normalization.BasicNormalize(newImpianto.Name);
            //newImpianto.Z_Codice_Impianto_Normalizzato__c = Normalization.BasicNormalize(newImpianto.Z_Cod_Impianto__c);            
            String profileId = UserInfo.getProfileId();
            
            // Controllo che non esistano Impianti con lo stesso campo Codice e creati da un utente avente lo stesso Profilo
            /*List<Asset> lImp = [ select Id, CreatedById from Asset where Z_Codice_Impianto_Normalizzato__c = :newImpianto.Z_Codice_Impianto_Normalizzato__c];
            if(!lImp.isEmpty()) {
                List<User> luser = [select Id from User where profileId = :profileId];
                if(!luser.isEmpty()) {
                    for(Asset a : lImp) {
                        for(User u : luser) {
                            if(a.CreatedById == u.Id) {
                                errorMessage = 'Codice Impianto già esistente per il profilo utente!'+newImpianto.Z_Codice_Impianto_Normalizzato__c;
                                errorTitle = 'Codice Impianto';
                                errorSeverity = 'warning';
                                errorShow = true;
                                return null;
                            }
                        }
                    }
                }
            }*/ // Non serve più essendo il Codice un progressivo automatico
            
            // Ricavo i clienti e le loro partite iva verificando che ne sia stato inserito almeno uno
            String  cliInstallatore;
            String  cliFinale;
            
            if(newImpianto.AccountId != null) {
            	Account accIdImp = [select Id, Name, Z_Partita_IVA__c
            						from Account
            						Where Id = :newImpianto.AccountId];
            	
                cliInstallatore 								= accIdImp.Name;
                newImpianto.Z_Partita_Iva_Installatore__c 		= accIdImp.Z_Partita_IVA__c;
                newImpianto.Z_Partita_Iva_Installatore_Norm__c 	= Normalization.BasicNormalize(newImpianto.Z_Partita_Iva_Installatore__c);
            }
            
            if(newImpianto.Z_Cliente_Finale__c != null) {
                //Account accNonFatt = [Select Id, Name
                //						From Account
                //						Where Z_IDCliente__c = :Cost.CLINONACRM and 
                //								Z_Macrocategoria__c = 'CFI'];  // Cli 7777-001
                
                Account accCliFin = [select Id, Name, Z_Partita_IVA__c
                					 from Account
                					 Where Id = :newImpianto.Z_Cliente_Finale__c];
                
                cliFinale 										= accCliFin.Name;
                newImpianto.Z_Partita_Iva_Cli_Finale__c 		= accCliFin.Z_Partita_IVA__c;
                newImpianto.Z_Partita_Iva_Cli_Finale_Norm__c 	= Normalization.BasicNormalize(newImpianto.Z_Partita_Iva_Cli_Finale__c); 
                //if(cliFinale == accNonFatt.Name) {
                if(cliFinale == accCliNoCRM.Name) {
                    errorMessage = 'Non è possibile selezionare questo Cliente tra quelli a CRM.';
                    errorTitle = 'Cliente a CRM';
                    errorSeverity = 'warning';
                    errorShow = true;
                    return null;    
                }
            }
            
            // Non posso selezionare il Cliente non a CRM tra quelli a CRM ma se imposto
            // la Ragione Sociale o il Cognome forzo newImpianto.Z_Cliente_Finale__c = 'Cliente non a CRM'
            if(cliFinale == null && newImpianto.Z_Ragione_Sociale_Proprietario__c != null) {
            	
                cliFinale = newImpianto.Z_Ragione_Sociale_Proprietario__c;
                //newImpianto.Z_Cliente_Finale__c = [Select Id From Account Where Z_Macrocategoria__c = 'CFI' and Z_IDCliente__c = :Cost.CLINONACRM].Id;  // Cli 7777-001
                
                newImpianto.Z_Cliente_Finale__c = accCliNoCRM.Id;
            } else if(cliFinale == null && newImpianto.Z_Cognome_Cliente_Finale__c != null) {
            	
                cliFinale = newImpianto.Z_Cognome_Cliente_Finale__c;
                //newImpianto.Z_Cliente_Finale__c = [Select Id From Account Where Z_Macrocategoria__c = 'CFI' and Z_IDCliente__c = :Cost.CLINONACRM].Id;  // Cli 7777-001
                
                newImpianto.Z_Cliente_Finale__c = accCliNoCRM.Id;
            }
            
            if(String.isBlank(cliInstallatore) && String.isBlank(cliFinale)) {
                    errorMessage = 'E\' necessario selezionare almeno un Cliente Installatore o Finale';
                    errorTitle = 'Cliente di Riferimento';
                    errorSeverity = 'warning';
                    errorShow = true;
                    return null;
            }
                        
            // Verifico che sia stato specificato il TITOLARE del Contratto in base al/ai clienti inseriti
            if(newImpianto.Z_Flag_Installatore_Titolare__c == true && String.isBlank(cliInstallatore)) {
                errorMessage = 'Occorre inserire il Cliente Installatore se è stato selezionato Titolare dei Contratti.';
                errorTitle = 'Titolare Impianto';
                errorSeverity = 'warning';
                errorShow = true;
                return null;                    
            }
            
            if(newImpianto.Z_Flag_Titolare_Cliente_Finale__c == true && String.isBlank(cliFinale)) {
                errorMessage = 'Occorre inserire il Proprietario se è stato selezionato Titolare dei Contratti.';
                errorTitle = 'Titolare Impianto';
                errorSeverity = 'warning';
                errorShow = true;
                return null;                    
            }
			
			/* INIZIO - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto
            // Verifico che sia stata selezionata una Tipologia Impianto
            if(newImpianto.Z_Tipo_Impianto_Descr__c == '' || newImpianto.Z_Tipo_Impianto_Descr__c == null) {
                errorMessage = 'Il campo Tipologia Impianto è obbligatorio.';
                errorTitle = 'Tipologia Impianto';
                errorSeverity = 'warning';
                errorShow = true;
                return null;                
            }
            // Verifico le combinazioni di Tipo Impianto e Tipo Contratto
            // ATTENZIONE: è possibile inserire un Impianto senza Contratto ma non viceversa
            Boolean errType = false;
            String tipo;
            if(newImpianto.Z_Tipo_Contratto__c != '' && newImpianto.Z_Tipo_Contratto__c != null) {
                if(newImpianto.Z_Tipo_Contratto__c.contains('MH')) {
                    if(!newImpianto.Z_Tipo_Impianto_Descr__c.contains('MH')) {
                        tipo = 'MH';
                        errType = true;
                    }   
                } 
                if(newImpianto.Z_Tipo_Contratto__c.contains('UM')) {
                    if(!newImpianto.Z_Tipo_Impianto_Descr__c.contains('UM')) {
                        tipo = 'UM';
                        errType = true;
                    }   
                }
                if(newImpianto.Z_Tipo_Contratto__c.contains('QU')) {
                    if(!newImpianto.Z_Tipo_Impianto_Descr__c.contains('QU')) {
                        tipo = 'QU';
                        errType = true;
                    }   
                }
                if(newImpianto.Z_Tipo_Contratto__c.contains('ZU')) {
                    if(!newImpianto.Z_Tipo_Impianto_Descr__c.contains('ZU')) {
                        tipo = 'ZU';
                        errType = true;
                    }   
                }
                if(newImpianto.Z_Tipo_Contratto__c.contains('ST')) {
                    if(!newImpianto.Z_Tipo_Impianto_Descr__c.contains('ST')) {
                        tipo = 'ST';
                        errType = true;
                    }   
                }
                if(errType) {
                    errorMessage = 'Per inserire un Contratto di Tipo '+tipo+' è necessario'+
                                   ' selezionare la tipologia corrispondente sull\'Impianto';
                    errorTitle = 'Verifica congruenze Tipo Contratto';
                    errorSeverity = 'warning';
                    errorShow = true;
                    return null;                
                }
            }
			FINE - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto */
            
            /* INIZIO - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto
            // Verifico la selezione del Contratto/Servizio se è stata selezionata la Tipologia Contratto UM
            if(newImpianto.Z_Tipo_Contratto__c != null) {
                if(newImpianto.Z_Tipo_Contratto__c.contains('UM -') == true) {
                    if(newContratto.Z_Codice_Prodotto__c == null || newContratto.Z_Serial_Number_UM__c == null) {
                        errorMessage = 'E\' necessario selezionare il Contratto/Servizio UM ed il Serial Number UM nel caso di Contratti Ups Metasystem.';
                        errorTitle = 'Verifica selezione Tipo Contratto';
                        errorSeverity = 'warning';
                        errorShow = true;
                        return null;                    
                    }   
                    if(newContratto.Z_Codice_Prodotto_MH__c != null) {
                        errorMessage = 'Il campo Contratto/Servizio MH è inseribile solo per contratti di Tipo MH - MyHome.';
                        errorTitle = 'Verifica selezione Tipo Contratto';
                        errorSeverity = 'warning';
                        errorShow = true;
                        return null;
                    }
                } else {
                    // Se ho selezionato più Contratti diversi da UM non posso inserire il Contratto/Servizio
                    // perché sarebbe lo stesso per tutti                                   
                    Integer num = newImpianto.Z_Tipo_Contratto__c.countMatches(';'); 
                    if(num > 0 && newContratto.Z_Codice_Prodotto_MH__c != null) {
                        errorMessage = 'E\' possibile inserire il Contratto/Servizio MH solo se si crea un solo Contratto e di Tipo MyHome.';
                        errorTitle = 'Verifica selezione Tipo Contratto';
                        errorSeverity = 'warning';
                        errorShow = true;
                        return null;    
                    }
                }       
            } else {
                if(newContratto.Z_Codice_Prodotto_MH__c != null) {
                    errorMessage = 'Se si inserisce il campo Contratto/Servizio MH è necessario selezionare il Tipo Contratto, che deve essere di Tipo MH - MyHome.';
                    errorTitle = 'Verifica selezione Tipo Contratto';
                    errorSeverity = 'warning';
                    errorShow = true;
                    return null;
                }   
            }
			
			
            // *** Verifiche SERIAL NUMBER UM ***
            // 1. L'impianto deve essere di tipo UM
            // 2. Il S.N. non può essere già usato in un altro Contratto ancora ATTIVATO
            // 3. Il S.N. deve avere il formato corretto

            // Impedisco l'inserimento del Serial Number UM se l'impianto non è di tipo UM
            if(!newImpianto.Z_Tipo_Impianto_Descr__c.contains('UM') && newContratto.Z_Serial_Number_UM__c != null) {
                errorMessage = 'ATTENZIONE: non è corretto inserire il Serial Number UM perché l\'impianto non è di tipo UM!';
                errorTitle = 'Verifica Serial Number';
                errorSeverity = 'warning';
                errorShow = true;
                return null;
            }
            FINE - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto */
            // Verifico che il Serial Number UM non sia già utilizzato
            if(newContratto.Z_Serial_Number_UM__c != null) {
            	
                    //09/02/2017:ABorsani:commentato per rimozione controllo SN duplicato in fase bozza
                    //for(Contract c : [Select Z_Serial_Number_UM__c, Z_Impianto__r.Z_Cod_Impianto__c, Z_Impianto__r.Name, 
                    //                 		Z_Impianto__c, Z_Codice_Prodotto__c, Name, Id, Status 
                    //                 From Contract
                    //                 Where Z_Serial_Number_UM__c = :newContratto.Z_Serial_Number_UM__c and
                    //                 		Status = :Cost.CONTRACT_STATUS_ATTIVATO]) {
                    //                 	
                    //    errorMessage = 'ATTENZIONE: impossibile inserire il Serial Number UM '+c.Z_Serial_Number_UM__c+' perché è già utilizzato '+
                    //                   'nel Contratto: '+c.Name+' relativo all\'Impianto: '+c.Z_Impianto__r.Name+' - cod. '+c.Z_Impianto__r.Z_Cod_Impianto__c+
                    //                   ' ed il Contratto è ancora ATTIVATO.';
                    //    errorTitle = 'Verifica Serial Number';
                    //    errorSeverity = 'warning';
                    //    errorShow = true;
                    //    return null;
                    //}

                
                /* 15/04/2015:ABorsani: commentato per richiesta PPM 80795 
                // Verifico che il Serial Number UM sia nel formato corretto
                if(newContratto.Z_Serial_Number_UM__c.length() < 6) {
                    errorMessage = 'ATTENZIONE: il Serial Number UM specificato non è corretto, verificare la lunghezza.';
                    errorTitle = 'Verifica Serial Number';
                    errorSeverity = 'warning';
                    errorShow = true;
                    return null;
                } else {
                
                    // Verifico l'anno
                    String aSN = newContratto.Z_Serial_Number_UM__c.substring(0,1);
                    if(aSN.isNumeric()) {
                        errorMessage = 'ATTENZIONE: Serial Number UM non corretto, controllare la lettera corrispondente all\'anno di produzione.';
                        errorTitle = 'Verifica Serial Number';
                        errorSeverity = 'warning';
                        errorShow = true;
                        return null;
                    }
                    
                    // Verifico la settimana    
                    String sSN = newContratto.Z_Serial_Number_UM__c.substring(1,3);  
                    if(!sSN.isNumeric()) {
                        errorMessage = 'ATTENZIONE: Serial Number UM non corretto, controllare i caratteri corrispondenti alla settimana di produzione.';
                        errorTitle = 'Verifica Serial Number';
                        errorSeverity = 'warning';
                        errorShow = true;
                        return null;
                    }
                
                    //// Verifico il Modello UPS
                    //String modUPS = newContratto.Z_Serial_Number_UM__c.substring(3,5);
                    //List<Z_Modello_UPS__c> lmUPS = [Select Id, Name, Z_Descrizione_Modello_UPS__c, Z_Prodotto_BT__c
                    //                                From Z_Modello_UPS__c Where Z_Codice_Modello_UPS__c = :modUPS];
                    //if(lmUPS.isEmpty()) {
                    //    errorMessage = 'ATTENZIONE: Serial Number UM non corretto, il codice Modello UPS inserito "'+modUPS+'" non esiste.';
                    //    errorTitle = 'Verifica Serial Number';
                    //    errorSeverity = 'warning';
                    //    errorShow = true;
                    //    return null;
                    //}
                	//
                	
                    // Verifico il N° progressivo
                    String nProgr = newContratto.Z_Serial_Number_UM__c.substring(5,newContratto.Z_Serial_Number_UM__c.length());
                    if(!nProgr.isNumeric()) {
                        errorMessage = 'ATTENZIONE: Serial Number UM non corretto, correggere il numero progressivo '+nProgr+'.';
                        errorTitle = 'Verifica Serial Number';
                        errorSeverity = 'warning';
                        errorShow = true;
                        return null;
                    }           
                }
                */

                // Per UM - Recupero via WS il Prodotto BT corrispondente al Serial Number                      
                Callout_SerialNumber.resultClass retVal = Callout_SerialNumber.WS_getArticolo_Sinc(newContratto.Z_Serial_Number_UM__c);
                
                //21/06/2016:ABorsani:svuoto data bolla e prodotto
				newContratto.Z_Data_Bolla_Vendita__c = null;
				newContratto.Z_Prodotto__c = null;
                
                if(retVal.isCalloutExc) {
                    // Se la procedura va in TimeOut non segnalo nulla e non riporto nessun risultato
                    system.debug('ALB - timeout');
                } else {
                
                    system.debug('ALB - retVal: '+retVal);
                
                    // Se recupero l'articolo BT corrispondente lo riporto nel Contratto:
                    // se NON è NULL
                    // se ne ottengo SOLO UNO 
                    // se ne ottengo PIU' di UNO ma tutti UGUALI
                    // e senza segnalare anomalie
                    if(retVal.result != null) {
                    	
                        String codArticolo;
                        Integer cont 			= 0,
                        		contArtDiversi 	= 0;
                        
                        for(WS_ArticoloBySeriale.outputArticoloBySeriale res : retVal.result) {
                        
                            // Verifico se ritorna più di un articolo e se questi sono diversi
                        	if(String.isNotBlank(codArticolo) && (codArticolo != res.articolo))
								contArtDiversi++;
                            
                            //21/06/2016:ABorsani:considero solo il primo, pertanto viene eseguita solo la prima volta
                            if(cont==0){
                            	codArticolo = res.articolo;
                            	
                            	newContratto.Z_Data_Bolla_Vendita__c = res.dataBolla; 
                            }
                        
                        	//21/06/2016:ABorsani:commentata e spostata di sopra
                            //codArticolo = res.articolo;
                            cont++;
                        }
                        
                        // Se ritorna 1 solo articolo oppure più di un risultato avente lo stesso articolo
                        //17/06/2016:ABorsani: rimosso controllo SN multipli
                    	//if(String.isNotBlank(codArticolo) && (cont==1 || (cont>1 && contArtDiversi==0)))
                   		if(String.isNotBlank(codArticolo))
	                        for(Product2 prd : [Select Id
	                    						From Product2
	                    						Where ProductCode = :codArticolo])
	                            newContratto.Z_Prodotto__c = prd.Id;
                    }
                }                         
            }
			
			/* INIZIO - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto
            // Verifico la selezione di Contratto/Servizio se viene inserito il Serial Number
            if(newContratto.Z_Serial_Number_UM__c != null) {
                if(newContratto.Z_Codice_Prodotto__c == null) {
                    errorMessage = 'E\' necessario selezionare il Contratto/Servizio UM per inserire il Serial Number UM.';
                    errorTitle = 'Verifica selezione Contratto/Servizio';
                    errorSeverity = 'warning';
                    errorShow = true;
                    return null;                    
                }
            }
            /* FINE - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto
            
            /* INIZIO - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto
            // Verifico che sia stato scelto 1 solo Tipo Contratto UM nel caso che si inserisca 
            // un Servizio ed il Serial Number - controllo in fase di scelta Servizio            
            if(newContratto.Z_Codice_Prodotto__c != null) {
                if(newImpianto.Z_Tipo_Contratto__c.countMatches(';') > 0) {
                    errorMessage = 'Il campo Contratto/Servizio UM è inseribile solo se si sta creando un solo Contratto e di Tipo UM.';
                    errorTitle = 'Verifica selezione Tipo Contratto';
                    errorSeverity = 'warning';
                    errorShow = true;
                    return null;                    
                }   
                if(newImpianto.Z_Tipo_Contratto__c.contains('UM -') == false) {             
                    errorMessage = 'Il campo Contratto/Servizio UM è inseribile solo per i Contratti di Tipo Ups Metasystem.';
                    errorTitle = 'Verifica selezione Tipo Contratto';
                    errorSeverity = 'warning';
                    errorShow = true;
                    return null;
                }
                FINE - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto */
                // Verifico la congruenza tra Tipo Contratto e Contratto/Servizio (sia MS che LG corrispondente)
                /*String    tipoContratto = newImpianto.Z_Tipo_Contratto__c.substring(5).toUpperCase();
                Product2 prdServ = [Select Name, Id, ProductCode From Product2 Where Id = :newContratto.Z_Codice_Prodotto__c];              
                if(prdServ.ProductCode.substring(0,2) == 'MS') {
                    List<Z_Serial_Number__c> lsn = [Select Z_Tipologia_Contratto__c, Z_Codice_Serial_Number__c,
                                                 Z_Codice_Prodotto_MS__c, Z_Codice_Prodotto_LG__c, Name, Id 
                                                 From Z_Serial_Number__c 
                                                 Where Z_Tipologia_Contratto__c = :tipoContratto
                                                 and Z_Codice_Prodotto_MS__c = :prdServ.ProductCode];
                    if(lsn.isEmpty()) {
                        errorMessage = 'Il Contratto/Servizio non è compatibile con il Tipo Contratto selezionato.';
                        errorTitle = 'Verifica selezione Contratto/Servizio';
                        errorSeverity = 'warning';
                        errorShow = true;
                        return null;                        
                    } else {
                        Boolean findSN = false;
                        for(Z_Serial_Number__c sn : lsn) {                          
                            String sNumId = [Select Z_Codice_Serial_Number__c, Id From Z_Serial_Number__c Where Z_Codice_Serial_Number__c = :sn.Z_Codice_Serial_Number__c].Id;                          
                            if(sNumId == newContratto.Z_Ser_Number__c)
                                findSN = true;      
                        }
                        if(!findSN) {
                            errorMessage = 'Il Serial Number non è compatibile con il Contratto/Servizio selezionato.';
                            errorTitle = 'Verifica selezione Serial Number';
                            errorSeverity = 'warning';
                            errorShow = true;
                            return null;                            
                        }
                    }
                } else if(prdServ.ProductCode.substring(0,2) == 'LG') { 
                    List<Z_Serial_Number__c> lsn = [Select Z_Tipologia_Contratto__c, Z_Codice_Serial_Number__c,
                                                 Z_Codice_Prodotto_MS__c, Z_Codice_Prodotto_LG__c, Name, Id 
                                                 From Z_Serial_Number__c 
                                                 Where Z_Tipologia_Contratto__c = :tipoContratto
                                                 and Z_Codice_Prodotto_LG__c = :prdServ.ProductCode];
                    if(lsn.isEmpty()) {
                        errorMessage = 'Il Contratto/Servizio non è compatibile con il Tipo Contratto selezionato.';
                        errorTitle = 'Verifica selezione Prodotto/Servizio';
                        errorSeverity = 'warning';
                        errorShow = true;
                        return null;                        
                    } else {
                        Boolean findSN = false;
                        for(Z_Serial_Number__c sn : lsn) {
                            String sNumId = [Select Z_Codice_Serial_Number__c, Id From Z_Serial_Number__c Where Z_Codice_Serial_Number__c = :sn.Z_Codice_Serial_Number__c].Id;                          
                            if(sNumId == newContratto.Z_Ser_Number__c)
                                findSN = true;      
                        }
                        if(!findSN) {
                            errorMessage = 'Il Serial Number non è compatibile con il Contratto/Servizio selezionato.';
                            errorTitle = 'Verifica selezione Serial Number';
                            errorSeverity = 'warning';
                            errorShow = true;
                            return null;                            
                        }
                    }
                }*/
            /*} R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto */
			/* INIZIO - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto
            // *** Verifico i campi Cliente necessari in base alle Tipologie Impianto e Contratto selezionate *** 
            if(cliInstallatore == '' || cliInstallatore == null) {
                if(newImpianto.Z_Tipo_Impianto_Descr__c.contains('MH - MyHome')) {
                    errorMessage = 'Il campo Cliente Installatore è obbligatorio.';
                    errorTitle = 'Inserimento Impianto MH - MyHome';
                    errorSeverity = 'warning';
                    errorShow = true;
                    return null;                    
                }
                if(newImpianto.Z_Tipo_Contratto__c != null && newImpianto.Z_Tipo_Contratto__c != '') {
                    if(newImpianto.Z_Tipo_Contratto__c.contains('ST - Garanzie Estese 25 anni BTnet')) {
                            errorMessage = 'Il campo Cliente Installatore è obbligatorio.';
                            errorTitle = 'Inserimento Contratto';
                            errorSeverity = 'warning';
                            errorShow = true;
                            return null;                    
                    } 
                }  
            }
            if(cliFinale == '' || cliFinale == null) {
                if(newImpianto.Z_Tipo_Impianto_Descr__c.contains('UM - Ups Metasystem')) {
                        errorMessage = 'Il campo Proprietario è obbligatorio.';
                        errorTitle = 'Inserimento Impianto UM - Ups Metasystem';
                        errorSeverity = 'warning';
                        errorShow = true;
                        return null;                    
                }
                if(newImpianto.Z_Tipo_Contratto__c != null && newImpianto.Z_Tipo_Contratto__c != '') {
                    if(newImpianto.Z_Tipo_Contratto__c != '' && newImpianto.Z_Tipo_Contratto__c != null) {
                        if(newImpianto.Z_Tipo_Contratto__c.contains('MH - Garanzie Estese KIT') ||
                           newImpianto.Z_Tipo_Contratto__c.contains('MH - Garanzie Estese Alto Automation') ||
                           newImpianto.Z_Tipo_Contratto__c.contains('MH - Garanzie Estese Immobiliare')) {
                                errorMessage = 'Il campo Proprietario è obbligatorio.';
                                errorTitle = 'Inserimento Contratto';
                                errorSeverity = 'warning';
                                errorShow = true;
                                return null;                    
                        }   
                    }
                }
            }
            FINE - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto */
            
            // INIZIO - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto
            if(String.isBlank(cliInstallatore) && String.isBlank(cliFinale)) {
				errorMessage = 'Inserire almeno uno fra Installatore e Cliente';
				errorTitle = 'Inserimento Cliente/Installatore';
				errorSeverity = 'warning';
				errorShow = true;
				return null;            	
            }
            // FINE - R.S. - 20151222 Eliminazione Tipologia Impianto e Contratto
            
            // Se viene inserito il Proprietario da CRM diverso dal Cliente 7777-001
            // popolo i campi Cognome e Nome con il Nominativo principale del Cliente qualora 
            // esista ed i vari campi di dettaglio         
            String NazioneAcc;
            //Account CFInoFatt = [Select Id From Account Where Z_Macrocategoria__c = 'CFI' and Z_IDCliente__c = :Cost.CLINONACRM];       
            if(newImpianto.Z_Cliente_Finale__c != null && newImpianto.Z_Cliente_Finale__c != accCliNoCRM.Id){ //CFInoFatt.Id) {
                
                // Uso una lista ma ovviamente dovrebbe esserci solo 1 Nominativo Principale
				for(Contact c : [Select LastName, FirstName
                				From Contact
                                Where AccountId = :newImpianto.Z_Cliente_Finale__c and
                                		Z_Nominativo_Principale__c = true]){
					
					newImpianto.Z_Cognome_Cliente_Finale__c = c.LastName;
					newImpianto.Z_Nome_Cliente_Finale__c = c.FirstName;
                }

                // Imposto i dettagli del Cliente CFI selezionato da CRM
                Account acc = [Select BillingStreet, BillingState, BillingPostalCode, BillingCountry, BillingCity,
                               			Z_Posta_Elettronica__c, Z_Codice_Fiscale__c, Phone, Fax  
                               From Account
                               Where Id = :newImpianto.Z_Cliente_Finale__c];
                               
                newImpianto.Z_Ragione_Sociale_Proprietario__c 	= null;
                newImpianto.Z_Indirizzo_Proprietario__c 		= acc.BillingStreet;
                newImpianto.Z_Provincia_Proprietario__c 		= acc.BillingState;
                newImpianto.Z_CAP_Proprietario__c 				= acc.BillingPostalCode;
                newImpianto.Z_Localita_Proprietario__c 			= acc.BillingCity;             
                newImpianto.Z_Telefono_Proprietario__c 			= acc.Phone;
                newImpianto.Z_Email_Proprietario__c 			= acc.Z_Posta_Elettronica__c;
                newImpianto.Z_Codice_Fiscale_Proprietario__c 	= acc.Z_Codice_Fiscale__c;
                newImpianto.Z_Fax_Proprietario__c 				= acc.Fax;
                
                NazioneAcc = [Select Id, Z_Codice__c, Name
                				From Z_Nazione__c
                				Where Z_Codice__c = :acc.BillingCountry].Name;  //acc.BillingCountry; 
            }            
            
            // Riporto l'indirizzo del Proprietario su quello dell'impianto se viene selezionato il flag
            if(newImpianto.Z_Flag_Stesso_Indirizzo_Proprietario__c) {
                newImpianto.Z_Indirizzo_Impianto__c =  newImpianto.Z_Indirizzo_Proprietario__c;
                newImpianto.Z_Localita_Impianto__c 	= newImpianto.Z_Localita_Proprietario__c;
                newImpianto.Z_Provincia_Impianto__c = newImpianto.Z_Provincia_Proprietario__c;
                newImpianto.Z_CAP_Impianto__c 		= newImpianto.Z_CAP_Proprietario__c;  
                newImpianto.Z_Nazione_Impianto__c 	= NazioneAcc;
            }
            
            // Se non è stato inserito un Installatore ci forzo il cliente BTICINO 9999-000
            if(String.isBlank(cliInstallatore)){
                Account accBT = [select Id
                				From Account
                				Where Z_IDCliente__c = :Cost.IDClienteBT];
                newImpianto.AccountId = accBT.Id;                       
            }
            
            // Inserimento Contratti - solo se è stato selezionato almeno 1 Tipo Contratto
            //String tipoContratto = newImpianto.Z_Tipo_Contratto__c; R.S. - 20160128 Eliminazione Tipologia Impianto e Contratto
            //if(tipoContratto != null && tipoContratto != '') { R.S. - 20160128 Eliminazione Tipologia Impianto e Contratto
			if(flagCreazioneContratto) {
                // Verifico la presenza dei campi obbligatori
                Boolean findError = false;
                if(newContratto.Name == null) {
                    findError = true;
                    errorMessage = 'Il campo Codice Contratto è obbligatorio.';                 
                }
                if(newContratto.StartDate == null) {
                    findError = true;
                    errorMessage = 'Il campo Data Inizio è obbligatorio.';                  
                }
                if(newContratto.Z_Data_Scadenza__c != null && newContratto.Z_Intervallo_di_Allert__c == null) {
                    findError = true;
                    errorMessage = 'Il campo Intervallo di Alert è obbligatorio se la Data di Scadenza è stata specificata.';                   
                }
                                
                // Il Serial Number può essere inserito solo per Tipo Contratto Metasystem
                /* INIZIO - R.S. - 20160128 Eliminazione Tipologia Impianto e Contratto
                if(newContratto.Z_Serial_Number_UM__c != null && !newImpianto.Z_Tipo_Contratto__c.contains('UM - ')) {
                    findError = true;
                    errorMessage = 'Il campo Serial Number UM è inseribile solo per Tipologia Contratto Ups Metasystem.';
                }
                FINE - R.S. - 20160128 Eliminazione Tipologia Impianto e Contratto */
                // Errore o Inserimenti             
                if(findError) {
                    errorTitle = 'Inserimento Contratto';
                    errorSeverity = 'warning';
                    errorShow = true;
                    return null;
                } else {                
                    List<Contract> lContract = new List<Contract>();
                    try {            
                        
                        sp = database.setSavePoint();
                        
                        // Inserimento Nuovo Impianto
                        insert newImpianto;                        

                        // *** Inserimento Contratto/i selezionato/i ***
                        
                        // Associo il/i Contratto/i all'Impianto
                        newContratto.Z_Impianto__c = newImpianto.Id;
                        
                        // Il CLIENTE DI RIFERIMENTO sul Contratto è quello specificato come TITOLARE sull'Impianto.
                        // ATTENZIONE: se viene specificato un ALTRO CLIENTE TITOLARE sul Contratto questo sovrascrive quello TITOLARE.
                        // Successivamente alla creazione del Contratto NON potrà essere modificato se non partendo dall'Impianto                        
                        Boolean CFInonFatt = false;
                        if(newContratto.AccountId == null) {
                            if(newImpianto.Z_Flag_Installatore_Titolare__c == true) {
                                newContratto.AccountId = newImpianto.AccountId;
                            } else if(newImpianto.Z_Flag_Titolare_Cliente_Finale__c == true) {
                                if(newImpianto.Z_Cliente_Finale__c != null && newImpianto.Z_Cliente_Finale__c != accCliNoCRM.Id){ //CFInoFatt.Id) {
                                    newContratto.AccountId = newImpianto.Z_Cliente_Finale__c;
                                } else if(newImpianto.Z_Cliente_Finale__c != null && newImpianto.Z_Cliente_Finale__c == accCliNoCRM.Id){ //CFInoFatt.Id) {
                                    CFInonFatt = true;
                                    newContratto.AccountId = accCliNoCRM.Id; //[select Id from Account Where Z_IDCliente__c = :Cost.CLINONACRM].Id;  // Cli 7777-001
                                }
                            }           
                        }                         
                        
                        system.debug('ALB - newContratto.AccountId: '+newContratto.AccountId);
                        
                        // Se il Cliente di Riferimento è a CRM (Installatore o Proprietario)
                        if(newContratto.AccountId != null && CFInonFatt == false) {
                            
                            // Imposto l'indirizzo di Fatturazione del Cliente selezionato
                            Account acc = [Select BillingStreet, BillingState, BillingPostalCode, BillingCountry, BillingCity,
                                           			Z_Posta_Elettronica__c, Z_Partita_IVA__c, Phone, Fax, Z_Codice_Fiscale__c  
                                           From Account
                                           Where Id = :newContratto.AccountId];
                            newContratto.BillingStreet 		= acc.BillingStreet;
                            newContratto.BillingState 		= acc.BillingState;
                            newContratto.BillingPostalCode 	= acc.BillingPostalCode;
                            newContratto.BillingCountry		= acc.BillingCountry;
                            newContratto.BillingCity 		= acc.BillingCity;
                            newContratto.Z_PIVA__c 			= acc.Z_Partita_IVA__c;
                            
                            newContratto.Z_Telefono_Proprietario__c 		= acc.Phone;
                            newContratto.Z_Email_Proprietario__c 			= acc.Z_Posta_Elettronica__c;                          
                            newContratto.Z_Fax_Proprietario__c 				= acc.Fax;
                            newContratto.Z_Codice_Fiscale_Proprietario__c 	= acc.Z_Codice_Fiscale__c;
                            newContratto.Z_Indirizzo_Proprietario__c 		= acc.BillingStreet;
                            newContratto.Z_Localita_Proprietario__c 		= acc.BillingCity;
                            newContratto.Z_CAP_Proprietario__c 				= acc.BillingPostalCode;
                            newContratto.Z_Provincia_Proprietario__c 		= acc.BillingState;
            
                            // Riporto Cognome e Nome del Nominativo Principale
                            for(Contact c : [Select LastName, FirstName
                        					From Contact
                                            Where AccountId = :newContratto.AccountId and 
                                            		Z_Nominativo_Principale__c = true]) {
                                newContratto.Z_Cognome_Titolare_Impianto__c = c.LastName;
                                newContratto.Z_Nome_Titolare_Impianto__c = c.FirstName;
                            }
                        } else {
                            
                            // Se il Cliente di Riferimento è un Cliente Proprietario NON a CRM
                            newContratto.Z_Ragione_Sociale_Proprietario__c 	= newImpianto.Z_Ragione_Sociale_Proprietario__c;
                            newContratto.Z_Cognome_Titolare_Impianto__c 	= newImpianto.Z_Cognome_Cliente_Finale__c;
                            newContratto.Z_Nome_Titolare_Impianto__c 		= newImpianto.Z_Nome_Cliente_Finale__c;
                            newContratto.Z_Codice_Fiscale_Proprietario__c 	= newImpianto.Z_Codice_Fiscale_Proprietario__c;
                                     
                            newContratto.Z_Telefono_Proprietario__c 		= newImpianto.Z_Telefono_Proprietario__c;
                            newContratto.Z_Email_Proprietario__c 			= newImpianto.Z_Email_Proprietario__c;                         
                            newContratto.Z_Fax_Proprietario__c 				= newImpianto.Z_Fax_Proprietario__c;
                            newContratto.Z_Codice_Fiscale_Proprietario__c 	= newImpianto.Z_Codice_Fiscale_Proprietario__c;
                            newContratto.Z_Indirizzo_Proprietario__c 		= newImpianto.Z_Indirizzo_Proprietario__c;
                            
                            newContratto.Z_Localita_Proprietario__c 		= newImpianto.Z_Localita_Proprietario__c; //
                            newContratto.Z_CAP_Proprietario__c 				= newImpianto.Z_CAP_Proprietario__c; //
                            newContratto.Z_Provincia_Proprietario__c 		= newImpianto.Z_Provincia_Proprietario__c; //
                           
                        }
                        
                        // Riporto sul Contratto Località, Indirizzo, CAP e Provincia dell'Impianto associato
                        if(newImpianto.Z_Localita_Impianto__c != null)
                            newContratto.Z_Localita_Impianto__c = newImpianto.Z_Localita_Impianto__c;
                        if(newImpianto.Z_Indirizzo_Impianto__c != null)
                            newContratto.Z_Indirizzo_Impianto__c  = newImpianto.Z_Indirizzo_Impianto__c;
                        if(newImpianto.Z_Provincia_Impianto__c != null)
                            newContratto.Z_Provincia_Impianto__c = newImpianto.Z_Provincia_Impianto__c.toUpperCase();
                        if(newImpianto.Z_CAP_Impianto__c != null)
                            newContratto.Z_CAP_Impianto__c = newImpianto.Z_CAP_Impianto__c;
                        if(newImpianto.Z_Nazione_Impianto__c != null)
                            newContratto.Z_Nazione_Impianto__c = newImpianto.Z_Nazione_Impianto__c;
                        
                        // Inserisco il/i Contratto/i
                        /* INIZIO - R.S. - 20160128 Eliminazione Tipologia Impianto e Contratto
                        Integer num = tipoContratto.countMatches(';'); 
                        if(num > 0) {
                            List<String> ls = tipoContratto.split(';');
                            Integer cont = 0;
                            for(String s : ls) {
                                cont++;
                                newContract = newContratto.clone(false,false);
                                
                                // Se inserisco più di 1 Contratto aggiorno il Codice con un progressivo
                                // (per UM è sempre solo un contratto per volta)
                                if(cont > 1) 
                                    newContract.Name = newContratto.Name + ' - n.' + String.valueOf(cont);
                                
                                // Riporto la Tipologia Contratto
                                newContract.Z_Tipologia__c = s;
                                
                                // Riporto il Serial Number ed il Codice Prodotto solo sui contratti UPS METASYSTEM (UM)
                                // perché di questi posso inserirne 1 solo per volta
                                if(s.contains('UM - ')) {
                                    //newContract.Z_Ser_Number__c = newContratto.Z_Ser_Number__c;
                                    newContract.Z_Serial_Number_UM__c = newContratto.Z_Serial_Number_UM__c;
                                    newContract.Z_Codice_Prodotto__c = newContratto.Z_Codice_Prodotto__c;
                                } else {
                                    // Per le altre tipologie il Serial Number non esiste ed il Codice Prodotto
                                    // andrà inserito successivamente non potendo coincidere su contratti diversi
                                    newContract.Z_Serial_Number_UM__c = null;
                                    newContract.Z_Codice_Prodotto__c = null;
                                }                   
                                
                                lContract.add(newContract);
                            }
                            insert lContract;       
                        } else {
                        
                            newContratto.Z_Tipologia__c = tipoContratto;
                            FINE - R.S. - 20160128 Eliminazione Tipologia Impianto e Contratto */
                            insert newContratto;
                            
                            // Brucio il Serial Number eventualmente selezionato
                            /*if(newContratto.Z_Ser_Number__c != null) {
                                Z_Serial_Number__c sNum = [Select Z_Contratto__c, Z_Codice_Serial_Number__c, Name, Id 
                                                           From Z_Serial_Number__c 
                                                          Where Id = :newContratto.Z_Ser_Number__c];
                                sNum.Z_Contratto__c = newContratto.Id;
                                Update sNum;
                            }*/
                                
                        //} R.S. - 20160128 Eliminazione Tipologia Impianto e Contratto
                      
                    } catch(Exception e) {                      
                        errorMessage = 'ERRORE in Inserimento Impianto e Contratti: '+e;
                        errorTitle = 'Inserimento Contratto';
                        errorSeverity = 'warning';
                        errorShow = true;
                        
                        // Reset
                        if(sp != null)
                            database.RollBack(sp);
                        newImpianto = newImpianto.clone(false);
                        lContract = lContract.deepclone(false);
                        newContratto = newContratto.clone(false);
                        
                        return null;            
                    }                        
                }
            } else {
                                        
                // Inserimento solo del Nuovo Impianto
                insert newImpianto;    
                               
                system.debug('ALB - IMP: '+newImpianto);             
            }
            
        	// Se l'operazione va a buon fine referenzio la pagina del impianto inserito
			if(!saveAndNew)
				retPage = new PageReference('/'+newImpianto.Id);
			else
	        	// Se seleziono Salva e Nuovo
	        	startIns();   
                        
        } catch(Exception e){
        	          
            SystemMessage.messageError(e);
            newImpianto=newImpianto.clone(false,true);
        }
        
        return retPage;
    }
    
    public PageReference searchPrdServ() {           
        PageReference page = new PageReference('/apex/SelezionePrdServizio?idContratto='+newContratto.Id);             
        page.setRedirect(true);            
        return page;
    }
    
    public PageReference verifSerNumb() {
        if(searchSerNumber == null || searchSerNumber == '') {    
            errorTitle = 'Decodifica Serial Number UM';
            errorMessage = 'ATTENZIONE: specificare un Serial Number UM per effettuarne la decodifica!';
            errorSeverity = 'warning';
            errorShow = true;
            return null;
        } else {
            PageReference page = new PageReference('/apex/verifSerNumber?searchSerNumber='+searchSerNumber);        
            page.setRedirect(true);      
            return page;
        }
    }
        
    public PageReference reset() {
        numImpianti = 0;
        errorTitle = '';
        errorMessage = '';
        errorSeverity = '';
        searchImpianto = '';
        searchNameAccount = '';
        searchCliFinale = '';
        searchCliInstallatore = '';
        searchNomeImpianto = '';
        searchLocaImpianto = '';
        searchTipoContratto = '';
        searchTipoImpianto = '';
        searchCodContratto = '';
        searchSerNumber = '';
        lockedAsset = null;
        showResult = false; 
        noAssetResult = false;  
        emptyAssetList = true;
        errorShow = false;

        return null;    
    }
}