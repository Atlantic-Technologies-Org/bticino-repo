//25/03/2011:ABorsani: rimosso clausola "With sharing" perché 
// i duplicati devono essere ricercati a livello globale anziché in base
// alla visibilità del profilo
public /*with sharing*/ class SearchPRGController {
    protected List<List<sObject>> searchResults  = new List<List<sObject>>{};
    public List<CustomPRG> resultListPRG;
    
    //Criteri di ricerca
    public String searchNameAccount                 { get; set; }
    public String searchPrg                         { get; set; }
    public String searchBillingStreet               { get; set; }
    public String searchBillingCity                 { get; set; }
    public String searchBillingState                { get; set; }
    public String searchIDBando                     { get; set; }
    
    public boolean noLeadResult{ get; set; }
    public boolean noPRGResult{ get; set; }  
    public boolean emptyLeadList{ get; set; }
    public boolean emptyPRGList{ get; set; }
    public boolean showResult{get; set; }
    public boolean errorShow{ get; set; }
    public String errorTitle{ get; set; }
    public String errorMessage{ get; set; }
    public String errorSeverity{ get; set; }
    public Integer numPRG{ get; set; }
    
    public Z_Progetto__c newPRG         {get;set;}
    public Account acc                  {get;set;}
    public Contact nom                  {get;set;}
    //public Z_Marchio_Account__c mar     {get;set;}        DBuitta	BTICINO PULIZIA COD SFDC:
    
    // Flag sul tipo bando per modifiche layout di pagina
    public Boolean tipoBando            {get;set;}
    
    // Variabili per gestione duplicati
    public String origPRGId             {get;set;}
    public Boolean origSelected         {get;set;}
    
    //22/04/2013:ABorsani:commentata variabile
    //public String IdProgetto {get;set;}
    public String idPrev 					{get; set;}
	/*Dario Buitta 2023-08-03 Pulizia
    public Z_RichiestaPreventivo__c	origRP	{get; set;}
    public Z_RichiestaPreventivo__c	newRP	{get; set;}*/
    
    //27/04/2016:ABorsani:aggiunto per cantieri
    public boolean isCantiere	{get; set;}
    
    public SearchPRGController (ApexPages.StandardController stdController) {
    	
            emptyPRGList = true;
            numPRG = 0;
            noLeadResult = true;   
            noPRGResult = true;
            showResult = false;
            errorShow = false;
            errorTitle = '';
            errorMessage = '';
            errorSeverity = '';
            tipoBando = false;
            origSelected = false;
            isCantiere	= false;
            
            //
            ////RPEPE 19/12/12 modifica dovuta al pulsante "Associa Lavoro" dul dettaglio della richiesta preventivo. 
            ////quando da quel pulsante si sceglie di creare un nuovo progetto viene aperta questa pagina, precaricato il progetto con le informazioni disponibili sulla
            ////richiesta preventivo da associare
            //String progPrev = Apexpages.currentPage().getParameters().get('idProg');
            //if(progPrev!=null){
            //
            //	List<String> listProgPrev =  progPrev.split('-');
            //	IdProgetto = listProgPrev[0];
	        //    idPrev     = listProgPrev.size()>1? listProgPrev[1] : null;
	        //    
	        //    if(IdProgetto != '' && IdProgetto!= null){
	        //    	newPRG = [Select id, Name, Z_Account__c, Z_Mercato__c, Z_citta__c, Z_Provincia__c, Z_CAP__c, Z_Nazione__c,
	        //    		             Z_Apertura_Effettiva_del_Progetto__c,Z_Settore_di_Mercato__c ,Z_Tipo_di_Opportunita__c,
	        //    		             Z_Categoria_Lavoro__c , Z_Stato_dell_Opportunit__c, Z_Fonte_Opportunita__c, Z_Completamento_Lavoro__c, Z_Nome_Bando__c,
	 		//						 Z_Segnalato_da__c ,Z_Stadio_Bando__c, Z_Tipo_Lavoro__c, Z_Indirizzo__c,  Z_Potenziale_IE__c          		             
	        //    		      from Z_Progetto__c where id=:IdProgetto ];	
	        //    		      
	        //    }	
            //} //if(progPrev!=null)
            //
            
            //22/04/2013:ABorsani: accedo a questa pagina anche per creare i lavori da associare alla richiesta preventivo
	        /*Dario Buitta 2023-08-03 Pulizia
            idPrev	= Apexpages.currentPage().getParameters().get('idRP');
            if(!String.isEmpty(idPrev)){
            	
            	newPrg 				= new Z_Progetto__c();	    		
	    		origRP = [select id, Z_Descrizione__c, Z_ViaCantiere__c,
            					   Z_ProvinciaCantiere__c, Z_CittaCantiere__c, 
            					   Z_NazioneCantiere__c,Z_CAPCantiere__c,
            					   Z_Mercato__c, Z_SettoreMercato__c, 
            					   Z_Cliente__c
            			  from Z_RichiestaPreventivo__c 
	    				  where id=: idPrev];
	    				  
	    		newPrg.Name 		= origRP.Z_Descrizione__c;
	    		newPrg.Z_Account__c = origRP.Z_Cliente__c;
	    		
	    		//Valorizza i campi del lavoro con quelli provenienti dalla richiesta preventivo
	    		RichiestaPrev_Utilities.ValorizzaLavoro(newPrg, origRP);
	    		
	    		String value = !String.isEmpty(origRP.Z_CapCantiere__c) && origRP.Z_CapCantiere__c!='ND'? origRP.Z_CapCantiere__c : '';
    			newPrg.Z_Cap__c =  value;
	    		
    			value = !String.isEmpty(origRP.Z_CittaCantiere__c) && origRP.Z_CittaCantiere__c!='ND'? origRP.Z_CittaCantiere__c : '';
    			newPrg.Z_Citta__c =  value;
    			
    			value = !String.isEmpty(origRP.Z_ProvinciaCantiere__c) && origRP.Z_ProvinciaCantiere__c!='ND'? origRP.Z_ProvinciaCantiere__c : '';
    			newPrg.Z_Provincia__c =  value;
    			
            } */
    }
    
    public List<CustomPRG> getresultListPRG() {
        return resultListPRG;
    }   
        
    public PageReference search() {
        errorShow = false;
        //if((searchName!='' && searchName.lenght>3 ) || (searchBillingStreet!='') || searchBillingCity!='' || searchBillingState!='' || searchPhone!='' || searchCodiceServizi!='')
        if(searchPrg.length()>2 || searchNameAccount.length()>2 || searchBillingCity.length()>2 || searchBillingState.length()>1 || searchIDBando.length()>1)
        //   searchCap.length()>2 )        
        {
            Z_Progetto__c lockedPRG = new Z_Progetto__c();
            lockedPRG.Z_Account_Norm__c = Normalization.BasicNormalize(this.searchNameAccount);
            lockedPRG.Name = this.searchPrg;                       
            lockedPRG.Z_citta__c = this.searchBillingCity;
            lockedPRG.Z_Provincia__c = this.searchBillingState;
            lockedPRG.Z_Nome_Bando__c = this.searchIDBando;
            try 
            {
                resultListPRG = Score.CalculatePRGScoreSFBI(lockedPRG);
                numPRG = resultListPRG.size();
                emptyPRGList = resultListPRG.isEmpty() ? true : false;
                noPRGResult = emptyPRGList;  
                showResult = true;
            } catch (Exception e) {
                //System.debug('Error when executing the search: ' + e);
                errorTitle = e.getMessage(); errorMessage = e.getMessage(); errorSeverity = 'error'; errorShow = true;
            }
        }else
        {
            errorTitle = 'Criteri di ricerca';
            errorMessage = 'Compilare almeno uno dei criteri di ricerca inserendo almeno 3 caratteri.';
            errorSeverity = 'warning'; errorShow = true;
        }

        return null;
    }
 
    public PageReference reset() {
        numPRG = 0;
        emptyPRGList = true;
        searchPrg = '';
        searchNameAccount = '';                        
        searchBillingStreet = '';
        searchBillingCity = '';
        searchBillingState = '';
        searchIDBando = '';
        errorTitle = '';
        errorMessage = '';
        errorSeverity = '';
        errorShow = false;
        noLeadResult = true;
        noPRGResult = true;
        showResult = false;
        origSelected = false;

        return null;
    }
    
    public PageReference createNewPRG(){
        
        startIns();
        
        // Redirect su pagina VF di creazione progetto
        PageReference pageRef = new PageReference('/apex/creaProgetto?retURL=%2F001%2Fo');        
        return pageRef;
        
        //insert newPRG;
        //PageReference pageRef = new PageReference('/a1E/e?retURL=%2Fa1E%2Fo');
        //PageReference pageRef = new PageReference('/'+newPRG.Id+'/e?retURL=%2F'+newPRG.Id);            
        //pageRef.setRedirect(true);            
        //return pageRef;        
    }
    
    //27/04/2016:ABorsani:aggiunto metodo per cantieri
    public PageReference initCantiere(){
    	
    	isCantiere = true;
    	
    	return createNewPRG();
    }
    
    /* GESTIONE PROBABILI DUPLICATI */
    public PageReference alertDuplicate(){
    	
        PageReference page = null;
        try 
        {

            Z_Progetto__c orig;
            List<Z_Progetto__c> prgCloni = new List<Z_Progetto__c>();
            for(CustomPRG tmp: resultListPRG)
                if(tmp.orig){orig = tmp.prg;}
                else if(tmp.clone){prgCloni.add(tmp.prg);}

            
            if(!prgCloni.isEmpty()){
            	
                for(Z_Progetto__c p: prgCloni) {
                    p.Z_Progetto_Originale__c = orig.Id;
                    p.Z_Segnalato_Duplicato_da__c = UserInfo.GetUserId();
                }
                update prgCloni;
                
                // Apro il PRG Originale dove posso vedere i Possibili Duplicati nel corrispondente elenco correlato
                page = new PageReference('/'+orig.Id);
            }else{
            	
                systemMessage.messageWarning('Per segnalare un possibile duplicato impostare un solo Progetto originale e almeno un Progetto duplicato.');
                errorShow = false;          
            }
        }catch(Exception e){
            SystemMessage.messageError(e);
        }
        return page;
    }
    
    
    public void origChange()
    {
        origSelected = !origSelected;
        
        if(origSelected)
        {
            for(CustomPRG curr: resultListPRG)
            {
                if(curr.orig && origPRGId==curr.prg.Id)
                {
                    curr.clone = false; curr.disableClon = true;
                }else
                {
                    curr.orig = false; curr.disableOrig = true;
                }   
            }
        }else
        {
            for(CustomPRG curr: resultListPRG)
            {
                curr.clone = false; curr.orig = false; curr.disableClon = false; curr.disableOrig = false;
            }
        }      
    }
    
     public void startIns() {
     
        newPRG = new Z_Progetto__c();
        
        // Inserisco gli eventuali dati del Progetto già valorizzati nella form di ricerca
        if(searchPrg.length()>2) newPRG.Name = searchPrg;
        if(searchBillingCity.length()>2) newPRG.Z_citta__c = searchBillingCity;
        if(searchBillingState.length()>1) newPRG.Z_Provincia__c = searchBillingState;
        if(searchIDBando.length()>1) newPRG.Z_Nome_Bando__c = searchIDBando;
        
        // Riporto il cliente inserito nella form di ricerca solo se verifico la sua unicità
        if(searchNameAccount.length()>2) {
            String nomeCliNorm = '%'+Normalization.BasicNormalize(searchNameAccount)+'%'; // Lavoro sul campo normalizzato
            List<Account> accList = [Select Id from Account where Z_Name_Norm__c LIKE :nomeCliNorm];
            if(accList.size()==1) {
                for(Account a :accList)
                    newPRG.Z_Account__c = a.Id;
            } else  
                errorTitle = 'Cliente di Riferimento';            
                errorMessage = 'Impossibile riportare in automatico sul Cliente di Riferimento quello di ricerca perché ne esistono più di uno!';           
                errorSeverity = 'warning';  errorShow = true;
        }

        // Inserisco i Valori di Default
        newPRG.Z_Nazione__c = 'Italia';
        
        if(!isCantiere){	//27/04/2016:ABorsani:aggiunta per gestione cantiere
        	
	        newPRG.Z_Tipo_di_Opportunita__c = Cost.TIPO_PROGETTO_LAVORO;
	                                
	        // Per il Ruolo 'SEG-KAP' forzo i campi Tipo e Stato Opportunità con 'Segnalazione' e 'Bando' e in salvataggio controllo se li cambiano,
	        // inoltre forzo Fonte Opportunità con 'Bando'
	        if(UserInfo.getUserRoleId() == Util.URoleSegKap.Id) {
	            newPRG.Z_Tipo_di_Opportunita__c 	= Cost.TIPO_PROGETTO_SEGNALAZIONE;
	            newPRG.Z_Stato_dell_Opportunit__c 	= Cost.PROGETTO_STATO_BANDO;
	            newPRG.Z_Fonte_Opportunita__c 		= ProjectUtilities.fonteBando;
	            tipoBando = true;
	        } else {
	            newPRG.Z_Tipo_di_Opportunita__c 	= Cost.TIPO_PROGETTO_LAVORO;
	            newPRG.Z_Stato_dell_Opportunit__c 	= Cost.PROGETTO_STATO_IN_PROGETTAZIONE;
	            newPRG.Z_Fonte_Opportunita__c 		= ProjectUtilities.fonteNess;
	        }

        }else{
        	//27/04/2016:ABorsani:gestione cantiere
        	//Estrazione tipo record
        	newPRG.recordTypeId 			= ProjectUtilities.rtCantiere.Id;
        	newPRG.Z_Segnalato_da__c 		= UserInfo.getUserId();
        	newPRG.Z_Fonte_Opportunita__c 	= ProjectUtilities.fonteFTC;
        	newPRG.Z_Tipo_di_Opportunita__c = ProjectUtilities.tipoProgettoCant;
        	newPrg.Z_Stato_dell_Opportunit__c = ProjectUtilities.statusAperta;
        }
    }
    
    public PageReference Save()
    {
        return Check(false);
    }
    
    public PageReference SaveAndNew()
    {
        return Check(true);
    }
    
    public PageReference Check(Boolean saveAndNew)
    {
        Boolean redirect = false;
        Savepoint sp;
        try{
            
            // Gli utenti STC (call center) non possono gestire i clienti GG 
            //String ruoloUtente = UserInfo.GetUserRoleId();
            //if(ruoloUtente.contains(Cost.RUOLO_STC)) {
            
            // Gli utenti con ruolo SEG-KAP possono inserire solo Bandi
            if(UserInfo.GetUserRoleId() == Util.URoleSegKap.Id) {
                if(newPRG.Z_Stato_dell_Opportunit__c != Cost.PROGETTO_STATO_BANDO &&
                   newPRG.Z_Tipo_di_Opportunita__c!=ProjectUtilities.tipoProgettoCant) {
                    SystemMessage.messageError('Attenzione: Non si dispone del livello di accesso necessario per eseguire questa operazione, '+
                    							'Voi potete inserire solo Bandi (Tipo Opportunità=SEGNALAZIONE e lo Stato=BANDO) o CANTIERI');
                    redirect = true; 
                    return null;
                }
            }
                        
            // Inserimento del Progetto
           
           
			//
			////RPEPE 19/12/12 controllo se provengo da Associa lavoro, se si aggiorno il lavoro, altrimenti lo creo
            ////oltre ad aggiornare il progetto devo aggiornare la richiesta preventivo aggiungendo il lavoro appena creato
            //if(IdProgetto != '' && IdProgetto!= null && idPrev!='' && idPrev!=null){
            //	update newPRG;
            //	Z_RichiestaPreventivo__c richPrev = new Z_RichiestaPreventivo__c();
            //	richPrev = [select id, name, Z_Stato__c,Z_Lavoro__c,Z_Descrizione__c,Z_ProvinciaCantiere__c,Z_CittaCantiere__c,Z_NazioneCantiere__c,Z_Mercato__c,
            //				   Z_CAPCantiere__c,Z_SettoreMercato__c,Z_Cliente__c
            //           	from Z_RichiestaPreventivo__c where id=:idPrev];
            //	richPrev.Z_Lavoro__c = IdProgetto;
    		//	update richPrev;
    		//	return new Pagereference('/'+idPrev);
            //}else{
            //	insert newPRG;                   
            //}
            
            //22/04/2013:ABorsani: nuova gestione creazione lavoro da pulsante "Associa Lavoro" su richiesta preventivo
            if(String.isEmpty(idPrev)){insert newPRG;}
            else{
            	
            	sp = Database.setSavepoint();
            	insert newPRG;
	            /*Dario Buitta 2023-08-02 Pulizia
						//Associazione del lavoro sulla richiesta preventivo
					  newRP = new Z_RichiestaPreventivo__c(id=idPrev);
					  newRP.Z_Lavoro__c = newPRG.Id;
					  update newRP;*/
            }
                
        }catch(Exception e){
        	
            //ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR,'Attenzione: errore in compilazione in inserimento Nuovo Progetto.'+
            //						SystemMessage.getWellFormedMessage(e)));
            SystemMessage.MessageError(e);
            newPRG=newPRG.clone(false,true);
            redirect = true;
            
            if(sp!=null){Database.rollback(sp);}

            return null;
        }
        
        boolean isLavoro = String.isEmpty(idPrev);
        system.debug('$$$ isLavoro '+isLavoro + '\nsaveAndNew '+!saveAndNew + '\nisLavoro '+isLavoro + '\nredirect '+redirect);
        
        // Se l'operazione va a buon fine referenzio la pagina del cliente inserito
        if (!redirect){

	        if(!saveAndNew && isLavoro) {return new PageReference('/' + newPRG.Id);}
	        //22/04/2013:Aborsani: aggiunta istruzione
            else if(!saveAndNew && !isLavoro) {return goRichPrev();}
            else{
                // Se seleziono Salva e Nuovo
                startIns(); return null;
            }
        }
        else {return null;}
    }
    
    public PageReference cancel()
    {   
    	//
    	////RPEPE 19/12/12 nel caso si provenga dalla pagina Associa Lavoro queste variabili sono popolate quindi devo gestire la cancellazione del progetto creato al
    	////click del pulsante nuovo, poichè per poter precaricare i campi è necessario creare a sistema il progetto.
    	////ritorno sulla pagina del preventivo da cui provengo
    	//if(IdProgetto != '' && IdProgetto!= null && idPrev!='' && idPrev!=null){
    	//	delete newPrg;
    	//	return new PageReference('/'+idPrev);
    	//}
    	//

		//22/04/2013:ABorsani:creato metodo per associazione lavoro da richiesta preventivo
        // Ritorno sulla pagina dei Progetti
        return String.isEmpty(idPrev) ? new PageReference('/a1E/o') : new PageReference('/apex/RichiestaPrev_Ricerca?id='+idPrev);
        
    }
    
    //22/04/2013:ABorsani:creato metodo per associazione lavoro da richiesta preventivo 
    public PageReference goRichPrev(){
    	return new PageReference('/'+idPrev);
    }
    
    
    public class CustomPRG
    {
        public Boolean orig             {get;set;}
        public Boolean clone            {get;set;}
        public Z_Progetto__c prg        {get;set;}
        //public integer score          {get;set;}
        //public String matchingFields  {get;set;}
        
        public Boolean disableOrig      {get;set;}
        public Boolean disableClon      {get;set;}
        
        //public CustomAccount(Account acc, integer score, string matchingFields)
        public CustomPRG(Z_Progetto__c prg)
        {
            this.orig = false;
            this.clone = false;
            this.prg = prg;
            
            this.disableOrig = false;
            this.disableClon =false;
        }
    }
        
}