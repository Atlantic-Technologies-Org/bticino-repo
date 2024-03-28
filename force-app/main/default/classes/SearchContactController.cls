/**
*   Autore:         Santi Anastasi
*   Data creazione: 10/2015
*   Descrizione:    Ricerca i contatti duplicati e consente di creare anche l'account, 
*					qualora non esista il contatto
 *	Classi di test: Test_SearchContactController
*	
**/
public /*with sharing*/ class SearchContactController {
	
//	public List<GroupWrapper> groups {get; set;}
	public String groupFieldName {get; set;}
	
	public String	contactFirstName	{get; set;}
	public String	contactLastName		{get; set;}
	public String	contactPhone		{get; set;}
	public String	contactCity			{get; set;}
	public String	contactState		{get; set;}
	public String	contactAccountName	{get; set;}
	public String	accountName			{get; set;}
	public String	accountVat			{get; set;}
	public String	accountCity			{get; set;}
	public String	accountState		{get; set;}
	public String	accountServiceCode	{get; set;}
		
	public Boolean	errorShow			{get; set;}
    public String	errorTitle			{get; set;}
    public String	errorMessage		{get; set;}
    public String	errorSeverity		{get; set;}
	
	public Integer 	numberOfContacts	{get; set;}
    public Integer 	numberOfAccounts	{get; set;}
    public Integer 	numberOfLeads	{get; set;}
	
	public Boolean 	contactNotFound		{get; set;}
    public Boolean 	accountNotFound		{get; set;}
    public Boolean 	LeadNotFound		{get; set;}
	
	public List<Contact> listOfContacts	{get; set;}
	public List<Account> listOfAccounts	{get; set;}
    public List<Lead> listOfLeads	{get; set;}
	
	public Account newAccount			{get;set;}
    public Contact newContact			{get;set;}
	
	public Boolean          isCAT       {get;set;}
    public User             catUser     {get;set;}
	
	Id  currUserId;
	
	public DefaultCAT__c    defCAT          {get;set;}
	public Utility__c       utilCustSett    {get;set;}
	
	//08/02/2016:ABorsani:aggiunte variabili per controllo duplicati
    public boolean hasDupRes		{get; set;}
    public List<SObject> dupRecords	{get; set;}
	//public static boolean skipDuplicate = false;
	
	public static boolean skipDuplAcc = false;
    public static boolean skipDuplCon = false;
    public boolean isAccDupl 		{get; set;}
    public boolean isConDupl 		{get; set;}
	
    public String tipoOggetto	{get; set;}
    public String nameObject	{get; set;}
    public String cityObject	{get; set;}
    public String streetObject	{get; set;}
    public String stateObject	{get; set;}
    
	public SearchContactController(ApexPages.StandardController stdController) {
		
		//08/02/2016:ABorsani:aggiunta istruzione
        hasDupRes 	= false;
        dupRecords 	= new List<SObject>();
		isAccDupl	= false;
		isConDupl	= false;
        //15/03/2016 - Rotatori - BIC-Deduplica - Logica di identificazione Account e Contact per recupero informazioni Street,City,State
        tipoOggetto	=	'';
        nameObject	=	'';
        cityObject	=	'';
        streetObject=	'';
        stateObject	=	'';
		
		currUserId = UserInfo.getUserId();
		
		isCatUser();
        isCAT = catUser.IsPortalEnabled;
		
		defCAT = DefaultCAT__c.getInstance();
        utilCustSett = Utility__c.getInstance();
		
		groupFieldName = 'Name';
		
		contactFirstName = '';
		contactLastName = '';
		contactPhone = '';
		accountName = '';
		accountVat = '';
		accountCity = '';
		accountState = '';
		accountServiceCode = '';
		
		listOfContacts = new List<Contact>();
		numberOfContacts = 0;
		contactNotFound = true;
        
        listOfLeads = new List<Lead>();
		numberOfLeads = 0;
		LeadNotFound = true;
		
		listOfAccounts = new List<Account>();
		numberOfAccounts = 0;
		accountNotFound = true;
		
		errorTitle = '';
        errorMessage = '';
        errorSeverity = '';
        errorShow = false;
		
		newAccount = new Account();
		newContact = new Contact();
		
        selectedContactsPrinc = new list<Contact>();
    	selectedContactsSec = new list<Contact>();
        selectedLeads = new list<Lead>();
        
		// eseguito solo in caso di nuovo cliente
		init();
		
	}	
	
	String addCriteria(String value){
		
		return (String.isNotBlank(value) ? ' AND ' : ' ');
	}
	
	public void search() {
		/*
		system.debug('$$$ - contactFirstName: ' + contactFirstName);
		system.debug('$$$ - contactLastName: ' + contactLastName);
		system.debug('$$$ - contactPhone: ' + contactPhone);
		system.debug('$$$ - contactCity: ' + contactCity);
		system.debug('$$$ - contactState: ' + contactState);
		system.debug('$$$ - contactAccountName: ' + contactAccountName);
		
		system.debug('$$$ - accountName: ' + accountName);
		system.debug('$$$ - accountVat: ' + accountVat);
		system.debug('$$$ - accountCity: ' + accountCity);
		system.debug('$$$ - accountState: ' + accountState);
		system.debug('$$$ - accountServiceCode: ' + accountServiceCode);
		*/
		listOfContacts.clear();
		numberOfContacts = 0;
		contactNotFound = true;
        
        listOfLeads.clear();
		numberOfLeads = 0;
		LeadNotFound = true;
		
		listOfAccounts.clear();
		numberOfAccounts = 0;
		accountNotFound = true;
        
        String firstNameNorm = '';
        String lastNameNorm = '';
        String phoneNorm = '';
        String cityNorm = '';
        String stateNorm = '';
        String accountNameNorm = '';
        String nameNorm = '';
        String vatNorm = '';
        String cityNormAcc = '';
        String servCodeNorm = '';
        TipoDuplicato = '';
        
		searchContacts();
		
		searchAccounts();
		 
		searchLeads();
        
		if (String.isBlank(contactFirstName) && String.isBlank(contactLastName) && String.isBlank(contactPhone) && String.isBlank(contactCity) &&
			String.isBlank(contactState) && String.isBlank(contactAccountName) && String.isBlank(accountName) && String.isBlank(accountVat) && 
			String.isBlank(accountCity) && String.isBlank(accountState) && String.isBlank(accountServiceCode)) {
			
			listOfContacts.clear();
			numberOfContacts = 0;
			contactNotFound = true;
			
            listOfLeads.clear();
			numberOfLeads = 0;
			LeadNotFound = true;    
                
			listOfAccounts.clear();
			numberOfAccounts = 0;
			accountNotFound = true;
			
			errorTitle = 'ATTENZIONE';
            errorMessage = 'Compilare almeno uno dei criteri di ricerca.';
            errorSeverity = 'warning';
            errorShow = true;
			
		}
		
	}
	
	void searchContacts(){
		
        String firstNameNorm = '',
        		lastNameNorm = '',
        		phoneNorm = '',
        		cityNorm = '',
        		stateNorm = '',
        		accountNameNorm = '';
        
		
		// Ricerca Contatti
		if(String.isNotBlank(contactFirstName) || String.isNotBlank(contactLastName) || String.isNotBlank(contactPhone) || String.isNotBlank(contactCity) || 
           String.isNotBlank(contactState) || String.isNotBlank(contactAccountName)) {
			
			firstNameNorm 	= Normalization.BasicNormalize(contactFirstName);
			lastNameNorm 	= Normalization.BasicNormalize(contactLastName);
			phoneNorm 		= Normalization.BasicNormalize(contactPhone);
			cityNorm 		= Normalization.BasicNormalize(contactCity);
			stateNorm 		= Normalization.BasicNormalize(contactState);
			accountNameNorm = Normalization.BasicNormalize(contactAccountName);
			
			// 18/10/2016 Escudo: aggiunta campi CC (phone, mobilephone, email) in ricerca e visualizzazione
        	String query = 'SELECT Id, Account.Id, AccountId, Account.Name, Account.Z_IDCliente__c, Account.BillingStreet, Account.BillingCity, Account.BillingState, '+
        							'FirstName, LastName, MailingStreet, MailingCity, MailingState, Z_Cellulare__c, Z_Telefono__c, Email, Account.Z_LedFreschezza__c, '+
        							'Z_MobilePhone_Norm__c, Z_Phone_Norm__c, Z_Telefono_e_Telefono_CC__c, Z_Email_e_Email_CC__c, Z_UtentePortale__c '+
        					' FROM Contact';  
			
			String criterion = '';
			
			if (String.isNotBlank(firstNameNorm)){
				
				String tmpFirstName = applyForLike(firstNameNorm);
				criterion += ' Z_FirstNameNorm__c LIKE :tmpFirstName';
			}
			
			if (String.isNotBlank(lastNameNorm)){
				
				String tmpLastName = applyForLike(lastNameNorm);
				criterion += addCriteria(criterion) + 'Z_LastNameNorm__c LIKE :tmpLastName';
			} 
			
			if (String.isNotBlank(cityNorm)) { 
				
				String tmpCity = applyForLike(cityNorm);
				criterion += addCriteria(criterion) + 'Z_LocalitaNorm__c LIKE :cityNorm';
			}
			
			if (String.isNotBlank(stateNorm)) {
				
				String tmpState = applyForLike(stateNorm);
				criterion += addCriteria(criterion) + 'Z_ProvinciaNorm__c LIKE :tmpState';
			}
			
			if (String.isNotBlank(accountNameNorm)) {
				
				String tmpAccName = applyForLike(accountNameNorm);
				criterion += addCriteria(criterion) + 'Account.Z_Name_Norm__c LIKE :tmpAccName'; 
			}
			
			//26/02/2018:ABorsani: aggiunto filtro clienti attivi per CRM-936: Segnalazione nominativo doppio su cliente diverso
			String contAttivo = Cost.Stato_nominativo_Attivo;
			criterion += addCriteria(criterion)+ 'Z_Stato_Nominativo__c=:contAttivo';
			
			if (String.isNotBlank(phoneNorm)) {
				
				String tmpPhone = applyForLike(phoneNorm);
                //07/03/18 EScudo, changed condition on next line to AND, to avoid querying all active contacts
				criterion = (String.isNotBlank(criterion) ? ' (' + criterion + ' ) AND ' : ' ') + 
							'(Z_CellulareNorm__c LIKE :tmpPhone OR '+
							'Z_TelefonoNorm__c LIKE :tmpPhone OR '+
							'Z_Phone_Norm__c LIKE :tmpPhone OR '+
							'Z_MobilePhone_Norm__c LIKE :tmpPhone)';
                system.debug('$$$ - tmpPhone: ' + tmpPhone);
			}	
			
			query += ' WHERE' + criterion;
			system.debug('$$$ - query: ' + query);
            system.debug('$$$ - contAttivo: ' + contAttivo);
			
			try {
				listOfContacts = Database.query(query);
			} catch(Exception e) {
				errorTitle = e.getTypeName();
                errorMessage = e.getMessage();
                errorSeverity = 'error';
                errorShow = true;
                return;
			} 
			
			numberOfContacts = listOfContacts.size();
			contactNotFound = listOfContacts.isEmpty();
			
			errorTitle = '';
            errorMessage = '';
            errorSeverity = '';
            errorShow = false;
			
		}
	}
	
	void searchAccounts(){
		
		String nameNorm = '',
        		vatNorm = '',
        		cityNormAcc = '',
       			servCodeNorm = '';
		
		// Ricerca Account
		if (String.isNotBlank(accountName) || String.isNotBlank(accountVat) || String.isNotBlank(accountCity) || 
			String.isNotBlank(accountState) || String.isNotBlank(accountServiceCode)) {
			
			nameNorm 		= Normalization.BasicNormalize(accountName);
			vatNorm 		= Normalization.BasicNormalize(accountVat);
			cityNormAcc 	= Normalization.BasicNormalize(accountCity);
			servCodeNorm 	= Normalization.BasicNormalize(accountServiceCode);
			
			//09/02/2016 BUG-00011 - Aggiunto campo Macrocategoria per Creazione nuovo Nominativo con pre-popolamento della macrocat 
			//con quella presa dall'account di appartenenza
			// 18/10/2016 Escudo: Aggiunti campi formula Z_Telefono_e_Telefono_CC__c, Z_Email_e_Email_CC__c da visualizzare al posto di Email e telefono (per i contatti)
			String query = 'SELECT Id, Z_IDCliente__c, Z_MacroCat__c,Name, Z_Partita_IVA__c, BillingStreet, BillingCity, BillingState, Phone, Z_Name_Norm__c, '+
									'Z_Partita_IVA_Norm__c, Z_BillingStreet_Norm__c, Z_BillingCity_Norm__c, Z_Phone_Norm__c, Z_LedFreschezza__c, ' + 
									'(SELECT Id, AccountId, Account.Z_IDCliente__c, FirstName, LastName, Z_Cellulare__c, Email, Z_Telefono__c, '+
											'Z_Telefono_e_Telefono_CC__c, Z_Email_e_Email_CC__c '+
									'FROM Contacts '+
									'order by LastName) '+ // 2015/12/02 R. Scarcali ordinato i contatti per Cognome e aggiunto il campo Z_Telefono__c
        					'FROM Account ';
        					 
			String criterion = '';
			if (String.isNotBlank(nameNorm)){
				
				String tmpName = applyForLike(nameNorm);
				criterion += ' Z_Name_Norm__c LIKE :tmpName';
			}
			
			if (String.isNotBlank(vatNorm)){
				
				String tmpVat = applyForLike(vatNorm);
				criterion += addCriteria(criterion) + 'Z_Partita_IVA_Norm__c LIKE :tmpVat';
			}
			
			if (String.isNotBlank(cityNormAcc)){
				
				String tmpCity = applyForLike(cityNormAcc);
				criterion += addCriteria(criterion) + 'Z_BillingCity_Norm__c LIKE :tmpCity';
			}
			
			if (String.isNotBlank(accountState)){
				
				String tmpState = applyForLike(accountState);
				criterion += addCriteria(criterion)+ 'BillingState LIKE :tmpState';
			}
			
			if (String.isNotBlank(accountServiceCode)){
				
				String tmpAccServ = applyForLike(accountServiceCode);
				criterion += addCriteria(criterion) + 'Z_Codice_Servizi__c LIKE :tmpAccServ';
			}
            
			query += ' WHERE' + criterion;
			system.debug('$$$ - query: ' + query);
			
			try {
				listOfAccounts = Database.query(query);
				//setupGrouping();
			} catch(Exception e) {
				errorTitle = e.getTypeName();
                errorMessage = e.getMessage();
                errorSeverity = 'error';
                errorShow = true;
                return;
			} 
			
			numberOfAccounts = listOfAccounts.size();
			accountNotFound = listOfAccounts.isEmpty();
			
			errorTitle = '';
            errorMessage = '';
            errorSeverity = '';
            errorShow = false;
			
		}
	}
	
	void searchLeads(){
		
		String firstNameNorm = '',
        		lastNameNorm = '',
        		phoneNorm = '',
        		cityNorm = '',
        		stateNorm = '',
        		accountNameNorm = '',
        		nameNorm = '',
        		vatNorm = '',
        		cityNormAcc = '',
       			servCodeNorm = '';
		
		//Escudo: Aggiunta Ricerca Lead
        if (String.isNotBlank(accountName) || String.isNotBlank(accountVat) || String.isNotBlank(accountCity) || String.isNotBlank(accountState) || 
        	String.isNotBlank(accountServiceCode) || String.isNotBlank(contactFirstName) || String.isNotBlank(contactLastName) || String.isNotBlank(contactPhone) || 
        	String.isNotBlank(contactCity) || String.isNotBlank(contactState) || String.isNotBlank(contactAccountName)) {
			
			nameNorm 		= Normalization.BasicNormalize(accountName);
			vatNorm 		= Normalization.BasicNormalize(accountVat);
			cityNormAcc 	= Normalization.BasicNormalize(accountCity);
			servCodeNorm 	= Normalization.BasicNormalize(accountServiceCode);
			firstNameNorm 	= Normalization.BasicNormalize(contactFirstName);
			lastNameNorm 	= Normalization.BasicNormalize(contactLastName);
			phoneNorm 		= Normalization.BasicNormalize(contactPhone);
			cityNorm 		= Normalization.BasicNormalize(contactCity);
			stateNorm 		= Normalization.BasicNormalize(contactState);
			accountNameNorm = Normalization.BasicNormalize(contactAccountName);
			
               
			String query = 'SELECT Id, FirstName, LastName, Company, Street, City, State, Z_Telefono_e_Telefono_CC__c, Z_Email_e_Email_CC__c, Z_Partita_IVA__c, '+
									'Z_Codice_Servizi__c, Z_Company_Norm__c '+ 
        					' FROM Lead'; 
               
			boolean checkFirst = false;
            boolean checkSecond = false;
			String criterion = '';
			
			if (String.isNotBlank(nameNorm)) {
				
				String tmpName = applyForLike(nameNorm);
				criterion += ' ( Z_Company_Norm__c LIKE :tmpName';
			}
			
			if (String.isNotBlank(vatNorm)) {
					
				String tmpVat = applyForLike(vatNorm);
				criterion += (String.isNotBlank(criterion) ? ' AND ' : ' (') + 'Z_Partita_IVA__c LIKE :tmpVat';
			}
			
			if (String.isNotBlank(cityNormAcc)) {
				
				string tmpCityAcc = applyForLike(cityNormAcc);
				criterion += (String.isNotBlank(criterion) ? ' AND ' : ' (') + 'Z_City_Norm__c LIKE :tmpCityAcc';
			}
			
			if (String.isNotBlank(accountState)) {
				
				String tmpStateAcc = applyForLike(accountState);
				criterion += (String.isNotBlank(criterion) ? ' AND ' : ' (') + 'State LIKE :tmpStateAcc';
			}
			
			if (String.isNotBlank(accountServiceCode)) {
				
				String tmpAccServ = applyForLike(accountServiceCode);
				criterion += (String.isNotBlank(criterion) ? ' AND ' : ' (') + 'Z_Codice_Servizi__c LIKE :tmpAccServ';
			}
			
			if( criterion != '' ){
                criterion += ') OR (' ;
                checkFirst = true;
            }   
             
			if (String.isNotBlank(firstNameNorm)) {
				
				String tmpFirstName = applyForLike(firstNameNorm);
                criterion += (checkfirst? '':'(')+ ' Z_Nome_Normalizzato__c LIKE :tmpFirstName';
                checkSecond = true;
			}
				
			if (String.isNotBlank(lastNameNorm)) {
				
				String tmpLastName = applyForLike(lastNameNorm);
				criterion += (checkSecond ? ' AND ' : 
								(checkfirst? ' ': ' ('))+
								'Z_Cognome_Normalizzato__c LIKE :tmpLastName';	
                checkSecond = true;
			}
			
			if (String.isNotBlank(cityNorm)) {
				
				string tmpCity = applyForLike(cityNorm);
				criterion += (checkSecond ? ' AND ' : 
								(checkfirst?' ': ' (')) + 'Z_City_Norm__c LIKE :tmpCity';
                system.debug('in contact city');
                checkSecond = true;
			}
			
			if (String.isNotBlank(stateNorm)){
				
				String tmpState = applyForLike(stateNorm);
				criterion += (checkSecond ? ' AND ' : 
								(checkfirst?' ':' (')) +
							'State LIKE :tmpState';
                checkSecond = true;
			}
			
			if (String.isNotBlank(accountNameNorm)) {
				
				String accName = applyForLike(accountNameNorm);
				criterion += (checkSecond ? ' AND ' : 
								(checkfirst?' ':' (')) +
								'Z_Company_Norm__c LIKE :accName';
                checkSecond = true;
			}
			
			if (String.isNotBlank(phoneNorm)) {
				
				String tmpPhone = applyForLike(phoneNorm); 
				criterion = (checkSecond ? ' (' + criterion + ' ) OR ' : ' (') + 
											'(Z_Cellulare_CC_Norm__c LIKE :tmpPhone OR '+
											'Z_Telefono_CC_Norm__c LIKE :tmpPhone OR '+
											'Z_Phone_Norm__c LIKE :tmpPhone OR '+
											'Z_MobilePhone_Norm__c LIKE :tmpPhone)';
            	checkSecond = true;
            }
            	
            criterion += ' )';
            
            string removed = 'OR ( )';
            if(!checksecond)
          		criterion = criterion.remove(removed);
               
			query += ' WHERE isconverted = false AND (' + criterion + ')';
			system.debug('$$$ - query lead : ' + query);
			system.debug('$$$ - query lead criterion : ' + criterion);
			try {
				listOfLeads = Database.query(query);
			} catch(Exception e) {
				errorTitle = e.getTypeName();
                errorMessage = e.getMessage();
                errorSeverity = 'error';
                errorShow = true;
                return;
			}
			
			numberOfLeads = listOfLeads.size();
			LeadNotFound = listOfLeads.isEmpty();
			
			errorTitle = '';
            errorMessage = '';
            errorSeverity = '';
            errorShow = false;
			
		}
	}
	
	public String applyForLike(String value){
		
		return '%' + value + '%';
	}
	
	public PageReference reset() {
		
		// 21/11/2016 Escudo: lasciare così
		contactFirstName = '';
		contactLastName = '';
		contactPhone = '';
		contactCity = '';
		contactState = '';
		contactAccountName = '';
		accountName = '';
		accountVat = '';
		accountCity = '';
		accountState = '';
		accountServiceCode = '';
		
		listOfContacts.clear();
		numberOfContacts = 0;
		contactNotFound = true;
        
        listOfLeads.clear();
		numberOfLeads = 0;
		LeadNotFound = true;
		
		listOfAccounts.clear();
		numberOfAccounts = 0;
		accountNotFound = true;
		
		errorTitle = '';
        errorMessage = '';
        errorSeverity = '';
        errorShow = false;
		
		return null;
		
	}
	//MMARINELLI Annulla nuovo account
	public PageReference cancelNewAccount() {
		PageReference pageRef = new PageReference('/apex/SearchContact');
		pageRef.setRedirect(true);
		return pageRef;
	}
	public PageReference newAccount() {
		
        // 21/11/2016 Escudo: lasciare così e crea uno simile per segnala duplicato
		PageReference pageRef = new PageReference('/apex/SearchContact_NewAccount');

		Map<String, String> mapParams = pageRef.getParameters();
		
		mapParams.put('op', 'new_acc');
		mapParams.put('a_name', accountName);
		mapParams.put('a_vat', accountVat);
		mapParams.put('a_city', accountCity);
		mapParams.put('a_state', accountState);
		mapParams.put('c_fname', contactFirstName);
		mapParams.put('c_lname', contactLastName);
		mapParams.put('c_phone', contactPhone);
		
        return pageRef;
	}
	
	//09/02/2016:ABorsani:aggiunto metodo per forzare il salvataggio indipendentemente 
    //					dalla regola di deduplica    	
	public PageReference saveDupAccConCreateTkt(){
		
		//skipDuplicate = true;
		skipDuplAcc = (isAccDupl? isAccDupl : skipDuplAcc);
		skipDuplCon = (isConDupl? isConDupl : skipDuplCon);
		return saveAccount_ContactAndCreateTicket();
	}
	
	public PageReference saveAccount_ContactAndCreateTicket() {
		
		Boolean redirect 	= false, 
				isAccount 	= false,
				isContact 	= false;
				
		Database.SaveResult sr;
		
        try{
        	
            IsCatUser();
            VariabiliStatiche.isCatUser = catUser.IsPortalEnabled;
            //system.debug('$$$ VariabiliStatiche.isCatUser '+VariabiliStatiche.isCatUser);
            
            // Gli utenti STC (call center) non possono gestire i clienti GG 
            String ruoloUtente = UserInfo.GetUserRoleId();
            if (ruoloUtente.contains(Cost.RUOLO_STC)) {
            
                // Verifico la scelta dell' Area di competenza
                if (newAccount.Z_Canale_territori__c != Cost.CANALE_TERRITORI_STC) {
                    SystemMessage.messageError('Attenzione: selezionare Area di Competenza per STC.');
                    return null;
                }
                
                // 11/01/2016 - Rotatori - Cambiato controllo per nuovo Campo MacroCategoria 
                //Impedisco la scelta della Macrocategoria GG
                /*if (newAccount.Z_Macrocategoria_BT__c == Cost.MACROCATEGORIA_GG ||
					newAccount.Z_Macrocategoria_LG__c == Cost.MACROCATEGORIA_GG ||
					newAccount.Z_Macrocategoria_CM__c == Cost.MACROCATEGORIA_GG ||
   					newAccount.Z_Macrocategoria_ZUC__c == Cost.MACROCATEGORIA_GG ||
   					newAccount.Z_Macrocategoria_MSE__c == Cost.MACROCATEGORIA_GG) { 
    				SystemMessage.messageError('Attenzione: impossibile selezionare la Macrocategoria GG.');
    				return null;
                }*/
                if (newAccount.Z_Macrocat__c == Cost.MACROCAT_GG)
                {
                	SystemMessage.messageError('Attenzione: impossibile selezionare la Macrocategoria GG.');
    				return null;
                }	
                                
            }
        	
        	// Gli utenti GDPE (MKE) non possono gestire i clienti GG 
            String ruoloUtenteGdpe = UserInfo.GetUserRoleId();
            if (ruoloUtenteGdpe.contains(Cost.RUOLO_GDPE)) 
            {
                // Verifico la scelta dell' Area di competenza MKE
                if (newAccount.Z_Canale_territori__c != Cost.CANALE_TERRITORI_GDPE) {
                    SystemMessage.messageError('Attenzione: selezionare Area di Competenza per MKE.');
                    return null;
                }
                
                // 11/01/2016 - Rotatori - Cambiato controllo per nuovo Campo MacroCategoria 
                // Impedisco la scelta della Macrocategoria GG
                /*if (newAccount.Z_Macrocategoria_BT__c == Cost.MACROCATEGORIA_GG ||
					newAccount.Z_Macrocategoria_LG__c == Cost.MACROCATEGORIA_GG ||
					newAccount.Z_Macrocategoria_CM__c == Cost.MACROCATEGORIA_GG ||
					newAccount.Z_Macrocategoria_ZUC__c == Cost.MACROCATEGORIA_GG ||
					newAccount.Z_Macrocategoria_MSE__c == Cost.MACROCATEGORIA_GG) { 
					SystemMessage.messageError('Attenzione: impossibile selezionare la Macrocategoria GG.');
					return null;
                }*/
                
                if (newAccount.Z_Macrocat__c == Cost.MACROCAT_GG){
                	
                	SystemMessage.messageError('Attenzione: impossibile selezionare la Macrocategoria GG.');
    				return null;
                }               
            }
        	
        	// Se l'e-mail del Cliente non è specificata ci metto NO@EMAIL.IT; se l'e-mail del Nominativo
            // non è specificato ci metto quella del Cliente

			/*
			CRM-1215 latrap: eliminata logica di popolamento con email fittizia
			START OLDCODE
				if(newAccount.Z_Posta_Elettronica__c == null || newAccount.Z_Posta_Elettronica__c == '') {
					newAccount.Z_Posta_Elettronica__c = Cost.EMAIL_DEFAULT;
				}
			END OLDCODE
			*/


            if(newContact.Email == null || newContact.Email == '') {
                newContact.Email = newAccount.Z_Posta_Elettronica__c;
            }
        	
        	// Forzo sul Nominativo i dati di indirizzo del Cliente
            newContact.MailingStreet = newAccount.BillingStreet;  
            newContact.MailingCity = newAccount.BillingCity;
            newContact.MailingState = newAccount.BillingState;
            newContact.MailingPostalcode = newAccount.BillingPostalcode;
            newContact.MailingCountry = newAccount.BillingCountry;
        	
        	// Inserimento Cliente
            VariabiliStatiche.runClienteWizard = true;
            //VariabiliStatiche.selMacroCatAcc = mar.Z_Macrocategoria__c; //AF - 08.05.2013
            //VariabiliStatiche.selMacroCatAcc = newAccount.Z_Macrocategoria_BT__c; //Rotatori 11/01/2016
            VariabiliStatiche.selMacroCatAcc = newAccount.Z_Macrocat__c;	//Rotatori 11/01/2016 - Aggiunto nuovo campo
        	
			//Rotatori 08/02/2016 - Aggiunto nuovo campo
			newAccount.Z_Macrocat__c	=	newContact.Z_Macrocat__c;
			
        	//08/02/2016:ABorsani:gestione messaggio errore
			//insert newAccount;
			//if(skipDuplicate)
			if(skipDuplAcc)
	        	sr = insertWithDMLOpt(newAccount);
	        else
            	sr = Database.insert(newAccount,false);
            if(!sr.isSuccess())
            	throw new MyException(sr.getErrors()[0].getMessage());
            //
        	
        	try {
                // Inserimento Nominativo
                newContact.AccountId = newAccount.Id;
                
                //22/05/2017:ABorsani: CRM-634: Flag Principale - Impostare a false in fase di creazione contatto
        		newContact.Z_Nominativo_Principale__c = true;
				
            	// Inserimento Codice Servizi uguale a quello del Cliente, forzo e ripristino WFCAFGUtilities.stop 
                WFCAFGUtilities.stop = false;
                VariabiliStatiche.runPrivacyWizard = true; 
                
                //08/02/2016:ABorsani:gestione messaggio errore
                //insert newContact;
                if(skipDuplCon)
               		sr = insertWithDMLOpt(newContact);
               	else
                	sr = Database.insert(newContact,false);
            	if(!sr.isSuccess())
            		throw new MyException(sr.getErrors()[0].getMessage());
                //  
                
                WFCAFGUtilities.stop = true;           
                VariabiliStatiche.runPrivacyWizard = false;
                 
            }catch(Exception e){
                SystemMessage.messageError('Attenzione: errore in compilazione dati nella sezione Primo Nominativo.'+SystemMessage.getWellFormedMessage(e));
                delete newAccount;
                
                //08/02/2015:ABorsani: gestione duplicati
    			if(sr!=null){
    				isContact = true;
                	showDuplicates(sr, isAccount, isContact);
    			}
                
                newAccount = newAccount.clone(false,true);
                newContact = newContact.clone(false,true); 
                redirect = true;              
            }      
        } catch(Exception e) {
            SystemMessage.messageError('Attenzione: errore in compilazione dati nella sezione Cliente.'+SystemMessage.getWellFormedMessage(e));
            
            //08/02/2015:ABorsani: gestione duplicati
			if(sr!=null){
				isAccount = true;
            	showDuplicates(sr, isAccount, isContact);
			}
            
            newAccount = newAccount.clone(false, true);
            return null;
        }
		
        if (!redirect) {
            //EScudo, 04/12/17: rimando al cliente senza creazione ticket se flag su CS non è alzato
            UserPermission__c csUserPerm = UserPermission__c.getInstance();
            if(!csUserPerm.NuovoContattoCliente_CreaTicket__c){
                string urlNoTicket = '/'+newAccount.Id;
                return new PageReference(urlNoTicket);
            }
            //Casi__c custSett = Casi__c.getInstance(); 
        	//String url = '/500/e?retURL=%2Fapex%2FSearchContact&def_contact_id=' + newContact.Id + '&def_account_id=' + newAccount.Id + '&RecordType=' + custSett.RT_TktAperto__c + '&ent=Case';
        	//PageReference pageRef = new PageReference(url);
        	PageReference pageRef = new PageReference('/'+newContact.Id);
            return pageRef;
        } else {
			return null;
		}
		
	}
	
	//08/02/2016:ABorsani:gestione duplicati
	void showDuplicates(Database.SaveResult sr, boolean isAccount, boolean isContact){
    	
    	dupRecords.clear();
        		
		for(Database.Error err : sr.getErrors()){
			        
			if (err instanceof Database.DuplicateError){
										
				Database.DuplicateError duplicateError 		= (Database.DuplicateError)err;
				
				Datacloud.DuplicateResult duplicateResult 	= duplicateError.getDuplicateResult();

				//Restituisce le corrispondenze identificate dalle regole
				Datacloud.MatchResult[] matchResults 		= duplicateResult.getMatchResults();
				
				//Recupero la prima corrispondenza che contiene i campi coi valori duplicati
				Datacloud.MatchResult matchResult 			= matchResults[0];
				
				Datacloud.MatchRecord[] matchRecords 		= matchResult.getMatchRecords();

				//Aggiungo l'elemento duplicato alla lista
				for (Datacloud.MatchRecord matchRecord : matchRecords) {
					dupRecords.add(matchRecord.getRecord());
				}
                
                //INZIO - 15/03/2016 - Rotatori - Spostata logica di identificazione Account e Contact per recupero informazioni Street,City,State
                if(isAccount){
			   		isAccDupl = isAccount;
			   		isConDupl = false;
                    List<Account> listAccount=[select Name,BillingCity,BillingState,BillingStreet
                    							from Account
                    							where Id =:matchRecords[0].getRecord().Id];
                    
                    nameObject		=	listAccount[0].Name;
                    tipoOggetto		=	'ACC';	//Tipologia duplicazione Account	
                    stateObject		=	listAccount[0].BillingState;
                    cityObject		=	listAccount[0].BillingCity;
                    streetObject	=	listAccount[0].BillingStreet;
			   	}
                else if(isContact) 
                {
                    isConDupl = isContact;
                    List<Contact> listContact=[select Name,MailingCity,MailingState,MailingStreet
                    							from Contact
                    							where Id =:matchRecords[0].getRecord().Id];
                    nameObject		=	listContact[0].Name;
                    tipoOggetto		=	'NOM';	//Tipologia duplicazione Account	
                    stateObject		=	listContact[0].MailingState;
                    cityObject		=	listContact[0].MailingCity;
                    streetObject	=	listContact[0].MailingStreet;
                }
                //FINE - 15/03/2016 - Rotatori - Spostata logica di identificazione Account e Contact per recupero informazioni Street,City,State
				
                hasDupRes = true;
			}
		}
    }
    
    //09/02/2016:ABorsani:aggiunto metodo per forzare il salvataggio indipendentemente 
    //					dalla regola di deduplica
    public PageReference saveDupConAndCreateTicket(){
    	
    	//skipDuplicate = true;
    	skipDuplAcc = (isAccDupl? isAccDupl : skipDuplAcc);
		skipDuplCon = (isConDupl? isConDupl : skipDuplCon);
    	return saveContactAndCreateTicket();
    }
	
	public PageReference saveContactAndCreateTicket() {
		
		PageReference pageRef;
		
		Map<String,String> mapParams = ApexPages.currentPage().getParameters();
		Database.SaveResult sr;
		try{
			
			String op 				= mapParams.get('op');
	        ID accountID 			= mapParams.get('p1');
	        String isPrimaryContact = mapParams.get('p2');
	        //system.debug('$$$ - accountID: ' + accountID);
	        //system.debug('$$$ - isPrimaryContact: ' + isPrimaryContact);
	        newContact.AccountId = accountID;
	        newContact.Z_Nominativo_Principale__c = Boolean.valueOf(isPrimaryContact);
	        //system.debug('$$$ - newContact: ' + newContact);
	        
	        //09/02/2016:ABorsani:sostutizione logica per duplicati
	        //insert newContact;
	       
	        //if(skipDuplicate)
	        if(skipDuplCon)
	        	sr = insertWithDMLOpt(newContact);
			else
	        	sr = Database.insert(newContact, false);
	        
	        if(!sr.isSuccess())
				throw new MyException(sr.getErrors()[0].getMessage());
			
            //EScudo, 04/12/17: rimando al contatto senza creazione ticket se flag su CS non è alzato
            UserPermission__c csUserPerm = UserPermission__c.getInstance();
            if(!csUserPerm.NuovoContattoCliente_CreaTicket__c){
                string urlNoTicket = '/'+newContact.Id;
                return new PageReference(urlNoTicket);
            }
	        //Casi__c custSett = Casi__c.getInstance(); 
	        //String url = '/500/e?retURL=%2Fapex%2FSearchContact&def_contact_id=' + newContact.Id + '&def_account_id=' + accountID + '&RecordType=' + custSett.RT_TktAperto__c + '&ent=Case';
	        //pageRef = new PageReference(url);
        	pageRef = new PageReference('/'+newContact.Id);

		}catch(Exception e){

			if(sr!=null){
				boolean isAccount = false;
				boolean isContact = true;
            	showDuplicates(sr, isAccount, isContact);
			}
    			
	        SystemMessage.messageError(e);			
		}
		
		return pageRef;
    }
    
    //10/02/2016:ABorsani:aggiunto metodo
    Database.SaveResult insertWithDMLOpt(SObject sObj){
    
    	 Database.DMLOptions dml = new Database.DMLOptions();
    	 dml.DuplicateRuleHeader.allowSave = true;
    	 return Database.insert(sObj, dml);
    }

	public PageReference createTicket() {
		Map<String,String> mapParams = ApexPages.currentPage().getParameters();
		//ID accountID = mapParams.get('p1');
		ID contactID = mapParams.get('p1');

		//Casi__c custSett = Casi__c.getInstance();
		//String url = '/flow/CreateTicketFromContact?recordId='+contactID+'&retURL=%2Fapex%2FSearchContact&def_contact_id=' + contactID + '&def_account_id=' + accountID + '&RecordType=' + custSett.RT_TktAperto__c + '&ent=Case';
		String url = '/flow/CreateTicketFromContact?recordId='+contactID;//+'&retURL=/'+contactID;
		PageReference pageRef = new PageReference(url);
		//Case createdCase = [SELECT Id FROM Case WHERE AccountId =: accountID AND ContactId =: contactID ORDER BY CreatedDate DESC LIMIT 1];
		//PageReference pageRefRet = new PageReference('/'+createdCase.Id);
		return pageRef;

	}
	
	String getValue(String value){
		
		return String.isNotBlank(value)? value: '';
	}
	
	void init() {
		
		Map<String,String> mapParams = ApexPages.currentPage().getParameters();
		
		String op 					= getValue(mapParams.get('op'));
        newAccount.Name 			= getValue(mapParams.get('a_name'));
		newAccount.Z_Partita_IVA__c = getValue(mapParams.get('a_vat'));
		newAccount.BillingCity 		= getValue(mapParams.get('a_city'));
		newAccount.BillingState 	= getValue(mapParams.get('a_state'));
		newContact.FirstName		= getValue(mapParams.get('c_fname'));
		newContact.LastName 		= getValue(mapParams.get('c_lname'));
		newContact.Z_Cellulare__c 	= getValue(mapParams.get('c_phone'));
		// 09/02/2016 Rotatori - BUG-00011 Add accMacrocat2016 - Con macrocategoria Account settata nel Contact nuovo
		newContact.Z_MacroCat__c 	= getValue(mapParams.get('accMacrocat2016'));
		
		if (op == 'new_acc') {
		
			if (!isCAT) {
	            // Inserisco il Valore di Default nella picklist Area di competenza
	            String Canale_Default;
	            Schema.DescribeFieldResult F = Account.Z_Canale_territori__c.GetDescribe();
	            List<Schema.PickListEntry> FP = F.GetPickListValues();
	            for (Schema.PickListEntry Entry: FP) {
	                if (Entry.isDefaultValue()) {
	                    Canale_Default = Entry.GetValue();
	                    break;
	                }
	            }
	            newAccount.Z_Canale_territori__c = Canale_Default;
	        } else {
	            newAccount.Z_Canale_territori__c = Cost.CANALE_TERRITORI_STC_CAT;
	        }
	        
	        // Forzo Nazione Italia
	        newAccount.BillingCountry = 'IT';
	        
	        // Forzo il flag di Sede Principale
	        newAccount.Z_Sede_Principale__c = true;
			
			// Forzo Area di Competenza per utenti STC
	        UserRole uRole = [SELECT Id, Name
	        					FROM UserRole
	        					WHERE Id = :UserInfo.GetUserRoleId()];
	        					
	        if (uRole.Name.contains(Cost.RUOLO_STC))
	            newAccount.Z_Canale_territori__c = Cost.CANALE_TERRITORI_STC;
	        else
		        // Forzo Area di Competenza per utenti MKE - ora solo GDPE     
		        if (uRole.Name.contains(Cost.RUOLO_GDPE))
		            newAccount.Z_Canale_territori__c = Cost.CANALE_TERRITORI_GDPE;
			
			if (isCAT) {
	            newContact.LastName = defCAT.Cognome__c;
	            newContact.Z_Qualifica_Contatto__c = defCAT.MansioneID__c;
	        } else {
	            // Imposto mansione default per utenti BIC
	            if (utilCustSett.NomeMansDefault__c != null && utilCustSett.NomeMansDefault__c != '') {
	            	
	                List<Z_Qualifica_Contatto__c> listQC = [SELECT id 
	                										  FROM Z_Qualifica_Contatto__c 
	                                                         WHERE Name = :utilCustSett.NomeMansDefault__c.trim()];
	            
	                if (!listQC.isEmpty())
	                    newContact.Z_Qualifica_Contatto__c = listQC[0].Id; 
	            }
	        } 
	        
	        // 11/01/2016 - Rotatori - Campo obsoleto non più utilizzato
			/*if (!isCAT) { 
				newAccount.Z_Macrocategoria_BT__c = Cost.MACROCATEGORIA_IQ;
			} else {
	            newAccount.Z_Macrocategoria_BT__c = Cost.MACROCATEGORIA_IQ;
	            newAccount.Z_Categoria_BT__c = defCAT.CategoriaMArchio__c;   
	        }*/
	        
	        // 11/01/2016 - Rotatori - Aggiunto nuovo campo Macrocategoria 2016
	        newAccount.Z_Macrocat__c = Cost.MACROCAT_IQ;
		
		}
		
	}
	
	void isCatUser() {
        catUser = [SELECT Id, AccountId, isPortalEnabled
        			FROM User
        			WHERE Id = :currUserId];
    }
    
/* Escudo : commentato raggruppamento per account con stessa ragione sociale	
	private void setupGrouping() {
		
		Map<String, List<Account>> groupedMap = new Map<String, List<Account>>();
  		
  		for (Account acc : listOfAccounts) {	
			String key = String.valueof(acc.get(groupFieldName));
            system.debug('####Contatti: ' + acc.Contacts);
			if ((null == key) || (0 == key.length())) {
				key='Undefined';
			}
			List<Account> groupedAccs = groupedMap.get(key);
			if (null == groupedAccs) {
				groupedAccs = new List<Account>();
				groupedMap.put(key, groupedAccs);
			}
			groupedAccs.add(acc);
		}
  
		groups = new List<GroupWrapper>();
		
		for (String key : groupedMap.keySet()) {
			GroupWrapper gr=new GroupWrapper();
			groups.add(gr);
			gr.accs = groupedMap.get(key);
			gr.groupedVal = key;
		}
		
	}

	public class GroupWrapper {
		
		public List<Account> accs {get; set;}
		public String groupedVal {get; set;}
		public Integer count {get {return accs.size(); } set;}
	
	}
*/
	// Escudo 24/11/2016:
    
	public List<accountwrapper> accountList = new List<accountwrapper>();
    public List<Contact> selectedAccountsPrinc = new List<Contact>();
    public List<Contact> selectedAccountsSec = new List<Contact>();
    
    public List<Contact> selectedContactsPrinc {get; set;}
    public List<Contact> selectedContactsSec {get; set;}
	public List<Contactwrapper> ContactList = new List<Contactwrapper>();   
    set<account> accsContSec = new set<account>();
    
    public List<Contactwrapper> getContacts(){
    	
        ContactList.clear();
        for(Contact a: listofContacts)
        	ContactList.add(new contactwrapper(a));
        return ContactList;
    }
    
	public class Contactwrapper{
		
        public Contact con{get; set;}
        public Boolean selConPrinc {get; set;}
        public Boolean selConSec {get; set;}
        
        public Contactwrapper(Contact c){
            con = c;
            selConPrinc = false;
            selConSec = false;
        }
    }
    
    public void getSelectedCon(){
    	
        system.debug('çççççç');
        selectedContactsPrinc.clear();
        selectedContactsSec.clear();
        accsContSec.clear();
        
        for(Contactwrapper conWrapper: ContactList){
        	
        	if(conWrapper.selConPrinc)
        		selectedContactsPrinc.add(conWrapper.con);
        		
            if(conWrapper.selConSec){
        		selectedContactsSec.add(conWrapper.con);
            	if(conWrapper.con.Account.Z_IDCliente__c != null)
                	accsContSec.add(conWrapper.con.Account);
            }
        }
        
    }
    
    public List<Lead> selectedLeads {get; set;}
	public List<Leadwrapper> LeadList = new List<Leadwrapper>();    
    
    public List<Leadwrapper> getLeads(){
    	
        LeadList.clear();
        for(Lead l: listofLeads)
        	LeadList.add(new Leadwrapper(l));
        return LeadList;
    }
    
    public class Leadwrapper{
    	
        public Lead lea {get; set;}
        public Boolean selLead {get; set;}
        
        public Leadwrapper(Lead l){
            lea = l;
            selLead = false;
        }
    }
    
    public void getSelectedLead(){
    	
        selectedLeads.clear();
        for(Leadwrapper LeaWrapper: LeadList){
        	if(LeaWrapper.selLead == true)
        		selectedLeads.add(LeaWrapper.lea);
        }
        
    }
     
    public class accountwrapper{
    	
        public Account acc{get; set;}
        public List<Contactwrapper> cons {get; set;}
        public integer CountCon {get; set;}
        
        public accountwrapper(Account a, List<Contactwrapper> cts){
            acc = a;
            cons = cts;
            CountCon = cts.size();
        }
    }
    
    public List<Contactwrapper> contatti = new list<Contactwrapper>();
    
    
    public List<Accountwrapper> getAccounts(){
    	
        AccountList.clear();
        
        for(Account a: listofAccounts){
            contatti = new list<Contactwrapper>();
            for(contact con: a.contacts){
                contatti.add(new contactwrapper(con));
            }
            
            AccountList.add(new accountwrapper(a, contatti ));
        }    
        return AccountList;
    }
    
	public void getSelectedAccCon(){
		
        system.debug('$$$$AccountList: ' + AccountList);
        selectedAccountsPrinc.clear();
        selectedAccountsSec.clear();
        
        for(accountwrapper accs: AccountList){
        	
            for(Contactwrapper cont: accs.cons){
            	
        		if(cont.selConPrinc)
        			selectedAccountsPrinc.add(cont.con);
        			
                if(cont.selConSec){
        			selectedAccountsSec.add(cont.con);
                    if(accs.Acc.Z_IDCliente__c != null)
                		accsContSec.add(accs.Acc);
            	}   
        	}
        }
        
    }
    public void clearSelected(){
        
		selectedContactsPrinc.clear();
        selectedContactsSec.clear();
        selectedLeads.clear();
    }
    
    public string TipoDuplicato {get;set;}
    
    public void SegnalaDuplicatoCont(){
    	
        TipoDuplicato = 'Con';
        
        if(!selectedLeads.isEmpty())
            TipoDuplicato = 'Lea';
            
        SegnalaDuplicato(selectedContactsPrinc, selectedContactsSec, selectedLeads);
    }
    
    public void SegnalaDuplicatoAcc(){
    	
        list<lead> lea = new list<lead>();
        boolean DiffAccount = false;
        system.debug('££££selectedAccountsPrinc: ' + selectedAccountsPrinc);
        system.debug('££££selectedAccountsSec: ' + selectedAccountsSec);
        
        if(!selectedAccountsPrinc.isEmpty()){
        	
            for(Contact con: selectedAccountsSec){
                if(con.AccountId != selectedAccountsPrinc[0].AccountId)
                    DiffAccount = true;
            }
            
            TipoDuplicato = 'Acc';
              
            if(!DiffAccount)    
                SegnalaDuplicato(selectedAccountsPrinc, selectedAccountsSec, lea );    
            else{
                SystemMessage.messageError('Attenzione: la segnalazione è consentita solo tra contatti dello stesso cliente');
                clearSelected();   
            }
        }
    }
    
    public void SegnalaDuplicato(list<Contact> selectedContactsPrinc, list<Contact> selectedContactsSec, list<Lead> selectedLeads){
    	
        boolean updating = false;
        boolean updateAcc = false;
        system.debug('@@@@selectedContactsPrinc: ' + selectedContactsPrinc);
        system.debug('@@@@selectedContactsSec: ' + selectedContactsSec);
        system.debug('@@@@accsContSec: ' + accsContSec);
        
        List<contact> updateConts = new list<contact>();
        
        //26/02/2018:ABorsani: preparazione nominativi da eliminare per 
        //						CRM-936:Segnalazione nominativo doppio su cliente diverso
        //List<account> updateAccs = new list<account>();
        List<Contact> listContProc = new List<Contact>();
        //
        
        if(selectedContactsPrinc.isEmpty()){
           	SystemMessage.messageError('Attenzione: selezionare un contatto principale');
			clearSelected();
        }
        else if(selectedContactsSec.isEmpty() && selectedLeads.isEmpty()){
            SystemMessage.messageError('Attenzione: selezionare almeno un contatto / lead secondario');
            clearSelected();
        }
        else if(selectedContactsPrinc.size() > 1){
        	SystemMessage.messageError('Attenzione: selezionare un solo contatto principale');
            clearSelected();
        }
        else{
        	
            contact ContattoPrincipale = selectedContactsPrinc[0];
            
            if(!selectedContactsSec.isEmpty()){
            	
                for(Contact cont: selectedContactsSec){ 
                	
                    if(cont.id == ContattoPrincipale.Id){
                        SystemMessage.messageError('Attenzione: selezionare un contatto secondario differente dal contatto principale');
                        ClearSelected();
                        break;
                    }
                    else{
                    	
                        for(Account Acc: accsContSec){
                        	
                            if(Acc.Id == cont.AccountId){
                            	
                                if(Acc.Z_IDCliente__c != ContattoPrincipale.Account.Z_IDCliente__c && TipoDuplicato == 'Con'){
                                	
                                	//26/02/2018:ABorsani: preparazione nominativi da eliminare per 
                                	//						CRM-936:Segnalazione nominativo doppio su cliente diverso
                                    //acc.Z_ClienteOriginale__c 	= ContattoPrincipale.AccountId; 
                                    //acc.Z_Segnalatore__c 		= UserInfo.getUserId();
                                    //updateAccs.add(acc);
                                    listContProc.add(new Contact(id= cont.Id,
                                    							Z_Stato_Nominativo__c= Util_Contact.Stato_RichEliminazione,
                                    							Z_RicEli_Motivo__c		= Util_Contact.MotivoEliminND));
                                    //
                                }
                                else{
                                    cont.Z_ReferenteOriginale__c 	= ContattoPrincipale.Id;
                                    cont.Z_Segnalatore__c 			= UserInfo.getUserId();
                                    updateConts.add(cont);
                                }
                            }
                        }
                    }
                    
                } //for(Contact cont:
                
                //26/02/2018:ABorsani: sostituzione per preparazione nominativi da eliminare per 
				//						CRM-936:Segnalazione nominativo doppio su cliente diverso
                //if(!updateConts.isEmpty() || !updateAccs.isEmpty()){
                if(!updateConts.isEmpty() || !listContProc.isEmpty()){
                	
                	Savepoint sp;
                	
                    try{
                    	
                    	sp = Database.setSavepoint();

						update updateConts;
                        
                        //26/02/2018:ABorsani: sostituzione per preparazione nominativi da eliminare per 
                        //						CRM-936:Segnalazione nominativo doppio su cliente diverso
						//update updateAccs;
                        update listContProc;
                        //
                        
                        SystemMessage.messageConfirm('La segnalazione duplicati è stata eseguita correttamente');
                        
                    }catch(exception e){
                    	
                    	if(sp!=null)
                    		Database.rollback(sp);
                    		
						SystemMessage.messageError(e);
                        SystemMessage.messageError('Attenzione: la segnalazione duplicati ha riscontrato un errore: riprovare più tardi.');
                    }
                    
                } //if(!updateConts.isEmpty() || !listContProc.isEmpty())
            } //if(!selectedContactsSec.isEmpty())
            
            if(!selectedLeads.isEmpty()){
            	
                for(Lead le: selectedLeads){
                        le.Z_ClienteOriginale__c = ContattoPrincipale.AccountId;
                        le.Z_Segnalatore__c = UserInfo.getUserId();
                }
                
                try{
                    update selectedLeads;
                    SystemMessage.messageConfirm('La segnalazione duplicati è stata eseguita correttamente');
                }
                catch(exception e){
                	
                	SystemMessage.messageError(e);
                    SystemMessage.messageError('Attenzione: la segnalazione duplicati ha riscontrato un errore; riprovare più tardi');
                }
            }
            
        	clearSelected();
        	
        } //if(!selectedContactsSec.isEmpty())
    }
}