/**
*	Autore:			Andrea Borsani
*	Data creazione: 26/09/2013
*	Descrizione:	Contiene i metodi che effettuano le operazioni necessarie
*					alla registrazione dell'utente sul portale
*
**/
public class IAM_UserRegistration {


	public static List<Account> searchPIVA(String piva){ 
		
		return [select id,Name,Z_Partita_IVA__c, BillingStreet, BillingCity, BillingState,
						BillingPostalCode, BillingCountry,Z_Macrocategoria__c,Z_Classe_MyHome__c,Z_Liberatoria__c,Z_Stato_Cliente__c,Z_Codice_Fiscale__c,ADSF__HouseNumber__c
				from Account
				where Z_Partita_IVA__c=:piva and Z_Stato_Cliente__c='Attivo']; 
	}
	
	public static List<Account> searchAccountNameAndAddress(String ragSoc, String prov, String comune){
		
		//Normalizzazione valori
		String ragSocNorm 	= String.escapeSingleQuotes(Normalization.BasicNormalize(ragsoc));
		String cityNorm		= String.escapeSingleQuotes(Normalization.BasicNormalize(comune));
		
		return [select id,Name,BillingState,BillingCity,Z_Partita_Iva__c
				from Account
				where Z_Name_Norm__c like :('%'+ragSocNorm+'%') and BillingState=:prov and Z_BillingCity_Norm__c=:cityNorm and Z_Stato_Cliente__c='Attivo'];
	}
 	
	
	public static boolean createAccountAndContact(Account acc, Contact con){
		
		Savepoint sp;
		boolean retVal = true;
		
		try{
			
			sp = Database.setSavepoint();
			
			//Impostazione variabile di sistema affinch� i trigger eseguano la corretta sequenza di esecuzione
			//Queste variabili sono valorizzate in modo simile al metodo "Save" della classe searchFirstController
			VariabiliStatiche.runClienteWizard = true;
			
//TO DO: Verificare se viene esposta la decrizione completa: in caso positivo, deve essere valorizzata la variabile statica
            VariabiliStatiche.selMacroCatAcc = acc.Z_Macrocategoria_BT__c;
            //31/10/2013:ABorsani: valorizzata variabile per bloccare controllo duplicati 
            VariabiliStatiche.stopAccountDuplicateCheck = true;
            
            if(acc.BillingState!=null)
            	acc.BillingState = acc.BillingState.toUpperCase().trim(); 
            insert acc;

            WFCAFGUtilities.stop = false;
   //TO DO: Verificare se il contatto debba essere incluso nella campagna della privacy email/cartacea oppure non deve essere incluso nella campagna privacy 
            //VariabiliStatiche.runPrivacyWizard = true; 
            con.AccountId = acc.Id;
            con.Z_Nominativo_Principale__c = true;
            insert con;			
			
			/*
			//Verifico la presenza di eventuali altri clienti con la stessa partiva iva, affinch� sia segnalato
			List<Account> listAcc = searchPIVA(acc.Z_Partita_Iva__c);
			boolean isDuplicated = false;
			for(Account tmpAcc: listAcc){
				
				if(tmpAcc.Id!=acc.Id){
					
//TO DO: Come gestire segnalazione???
				}
				
			} //for(Account acc: listAcc)
			*/
			
			//23/10/2013:ABorsani: in fase di creazione si verificano gli eventuali duplicati non pi� per partita iva 
			//						ma per ragione sociale e indirizzo
			List<Account> listAcc = searchAccountNameAndAddress(acc.Name, acc.BillingState, acc.BillingCity);
			boolean isDuplicated = false;
			Id origAccId;
			for(Account tmpAcc: listAcc)
				if(tmpAcc.Id!=acc.Id){
					
					isDuplicated = true;
					origAccId = tmpAcc.Id;
					break;
				}
			
			if(isDuplicated)
				update new Account(id=acc.Id, Z_DuplicatoIAM__c = true, Z_Segnalatore__c = userInfo.getUserId(), 
									Z_ClienteOriginale__c=origAccId);
			
			
		}catch(Exception e){
			System.debug('ERRORE create account:'+e.getMessage());
			acc = acc.clone(false,true);
            con = con.clone(false,true);
			
			Database.rollback(sp);
			retVal = false;
		}
		
		return retVal;
	}
	
	//13/12/2013:ABorsani: 
	//	1) rimossi campi normalizzati poichè interviene il metodo Lead_Class.NormalizzaCampi dal trigger sui lead
	//	2) inserimento immediato del lead
	public static Lead generateLead(String cell, String tel,String area,String macro,String categoria, String mansione,String email,
									String password, String name, String lastname, 	String adpaese,String adlocalita, 
									String adprovincia, String adcap, String address, String taxCode, String language, String facebookID) {
		Lead newlead = new Lead(
				Z_Cellulare_Contatto__c= cell,
				Z_Telefono_Contatto__c= tel,
				//Z_Phone_Norm__c 					= Normalization.NormalizeName(tel),
				phone								= tel,
				Email 								= email,
				Data_Richiesta_Accesso_Portale__c 	= Datetime.now(),
				Street 								= address,
				City 								= adlocalita,
				//Z_City_Norm__c 					= Normalization.NormalizeName(adlocalita),
				PostalCode 							= adcap,
				Country 							= adpaese,
        		State 								= adprovincia,
        		FirstName 							= name,
        		//Z_Nome_Normalizzato__c 			= Normalization.NormalizeName(name),
				LastName 							= lastname,
				//Z_Cognome_Normalizzato__c 		= Normalization.NormalizeName(lastname), 
				Z_Area_Competenza__c 				= area,
				Z_Mansione__c 						= mansione,
				Z_Macrocategoria__c 				= categoria,		
				Company 							= name+' '+lastname,
				//Z_Company_Norm__c 				= Normalization.NormalizeName(name+lastname),
				Status 								= 'Aperto',
				Z_PasswordTmp__c 					= password,
				Z_LanguageLocaleKey__c              = language,
				Z_Facebook_ID__c					= facebookID,
				Z_CodiceFiscale__c					= (taxCode!=null?taxCode.toUpperCase():null)
		);
		//insert newlead;
		return newlead;
	}
	
	//13/12/2013:ABorsani: creato metodo che recupera la mansione per la categoria Privato
	public static Z_Qualifica_Contatto__c getMansionePrivato(){
		
		Z_Qualifica_Contatto__c mansione;
		Utility__c	utilityCS = Utility__c.getInstance();
		String mans = utilityCS.IAM_MANSIONE_PRIVATI__c;
		/*
		List<Z_Qualifica_Contatto__c> listMans = [Select Z_Privato__c,id,Name 
												From Z_Qualifica_Contatto__c 
												where Z_Privato__c = true];
		*/
		system.debug('QQQ - mans: ' + mans);
		List<Z_Qualifica_Contatto__c> listMans = [Select id, Name 
												From Z_Qualifica_Contatto__c 
												where Name =: mans];
		system.debug('QQQ - listMans: ' + listMans);
		if(!listMans.isEmpty())
			mansione = listMans[0];
		
		return mansione;
		
	}
	
	//Crea o restituisce un contatto esistente
	//19-12-2014 CMazzaro modificato valore campo Z_LanguageLocaleKey__c durante inserimento contatto
	public static Contact generateContact(Account acc, Contact con){
		
		Contact retCon;
		
		try{
			
			System.debug('RICEVO ACC:'+acc+' CONTACT:'+con);
			String nomeNorm 	= Normalization.NormalizeName(con.FirstName);
			String cognomeNorm 	= Normalization.NormalizeName(con.LastName);
			
			List<Contact> listCon = [Select id,Account.name,Account.Z_Stato_Cliente__c,Z_Codice_Servizi_Contatto__c,
		        							FirstName,LastName,Z_Stato_Nominativo__c,Z_FirstNameNorm__c, Z_LastNameNorm__c, 
		        							Email,Z_Qualifica_Contatto__r.Name,Z_DataAccessoPortale__c,Z_IAMOLDLOGIN__c,Z_Nominativo_Principale__c,Z_LanguageLocaleKey__c,MailingCountry
		        					   from Contact
		        					   where AccountId=:acc.Id and Z_FirstNameNorm__c like :nomeNorm+'%' 
										     and Z_LastNameNorm__c like :cognomeNorm+'%'];
										     
			list<Account> listAcc = [select id, Z_Macrocat__c from Account where id = :acc.id];
							     
			if(!listCon.isEmpty()){
				System.debug('LISTA CONTACT NON VUOTA');
				//Verifico se il contatto trovato possiede una mail uguale a quella di input
				//oppure corrisponde alla mail di default
				boolean found = false;
				for(Contact tmpCon: listCon)
					if(tmpCon.Email==con.Email || tmpCon.Email==Cost.EMAIL_DEFAULT){
						System.debug('DENTRO IF CHECK EMAIL');
						retCon = tmpCon;	 
						found = true;
						break;	
					}
				
				if(!found){ //Generazione del contatto duplicato
					System.debug('GENERA CONTATTO DUPLICATO');
					con.accountId 			= acc.Id;
					con.Z_DuplicatoIAM__c 	= true;
					con.Z_DataAccessoPortale__c = Datetime.now();
					con.Z_Nominativo_Principale__c = false;
					con.Z_LanguageLocaleKey__c = con.Z_LanguageLocaleKey__c;
					con.Z_Macrocat__c = listAcc[0].z_macrocat__c;
					
					insert con;
					
					//Restituisco il contatto	
					retCon = con;
				}else{
					
					//Aggiornamento del contatto con i dati provenienti dalla pagina
					System.debug('AGGIORNAMENTO CONTATTO');
					con.Id=retCon.Id;
					con.Z_Nominativo_Principale__c = retCon.Z_Nominativo_Principale__c;
					update con;
					
					//Restituisco il contatto
					retCon = con;
				}
				
			}else{
				//Non esiste il contatto con nome e cognome normalizzati
				System.debug('NON ESISTE CONTATTO CON NOME E COGNOME NORM.');
				listCon = [Select id,Account.name,Account.Z_Stato_Cliente__c,Z_Codice_Servizi_Contatto__c,
								FirstName,LastName,Z_Stato_Nominativo__c,Z_FirstNameNorm__c, Z_LastNameNorm__c, 
								Email,Z_DataAccessoPortale__c,Z_IAMOLDLOGIN__c,Z_LanguageLocaleKey__c,MailingCountry,Z_Nominativo_Principale__c
						   from Contact
						   where AccountId=:acc.Id and LastName like 'TITOLARE']; //and Email=:con.Email
				
				if(listCon.isEmpty()){	//Inserimento contatto associato al nuovo cliente
					System.debug('INSERIMENTO CONTATTO ASSOCIATO AL CLIENTE');
					con.accountId = acc.Id;
					con.Z_DataAccessoPortale__c = Datetime.now();
					con.Z_Nominativo_Principale__c = false;
					con.Z_LanguageLocaleKey__c = con.Z_LanguageLocaleKey__c;
					con.Z_Macrocat__c = listAcc[0].z_macrocat__c;
					insert con;
					//Restituisco il contatto
					retCon = con;
				}else{
					System.debug('TIT');
					//29/11/2013:ABorsani:qualora esista il contatto "Titolare" controllo la mail				
					if(listCon[0].Email==Cost.EMAIL_DEFAULT){
						System.debug('DENTRO TIT EMAIL');
						//Aggiornamento del contatto con i dati provenienti dalla pagina
						con.Id = listCon[0].Id;
						con.Z_DataAccessoPortale__c = Datetime.now();
						con.Z_LanguageLocaleKey__c = con.Z_LanguageLocaleKey__c;
						con.Z_Nominativo_Principale__c = listCon[0].Z_Nominativo_Principale__c;
						
						system.debug('*** Contatto: ' + con);
						update con;
						
						//Restituisco il contatto
						retCon = con;
						
					}else{
						System.debug('INS CONT. ASSOCIATO NUOVO CLIENTE');
						//Inserimento contatto associato al nuovo cliente
						con.accountId = acc.Id;
						con.Z_DataAccessoPortale__c = Datetime.now();
						con.Z_Nominativo_Principale__c = false;
						con.Z_LanguageLocaleKey__c = con.Z_LanguageLocaleKey__c;
						con.Z_Macrocat__c = listAcc[0].z_macrocat__c;
						insert con;
						
						//Restituisco il contatto
						retCon = con;
					}
				}
			}
			
		}catch(Exception e){ 
			
			con = con.clone(false,true);	
			SystemMessage.messageError(''+e);		
		}
		
		return retCon;
		
	}
	
	//13/12/2013:ABorsani: genera un contatto sui dati specificati sulla pagina
	//19/12/2014:CMazzaro: corretto inserimento campo lingua
	public static Contact createNewContact(String name, String lastname, String email, String tel, String cell, String categ, String lavoroIn, 
											String password, String street, String postalcode, String nation, String locality, 
											String province,String oldloginid, String language, String facebookID){
		
		return new Contact(FirstName = name,LastName	= lastname, Email = email, Z_Telefono__c = tel, Z_Cellulare__c = cell,
    						Z_Categoria__c=categ, Z_Lavoro_In__c=lavoroIn, Z_PasswordTmp__c= password,Z_PwdTmpChiaro__c=password,
    						MailingStreet= street, MailingPostalCode= postalcode, MailingCountry= nation,
    						MailingCity = locality, MailingState = province,Z_IAMOLDLOGIN__c = oldloginid,Z_Nominativo_Principale__c = false,Z_LanguageLocaleKey__c=language, Z_Facebook_ID__c = facebookID);
		
	}
	
	//29/10/2013:ABorsani: campi nome e cognome normalizzati
	public static List<Lead> searchLead(String nome, String cognome, String email){
		
		return [select id,FirstName,LastName,Email
				from Lead
				where Z_Nome_Normalizzato__c=:Normalization.NormalizeName(nome) and Z_Cognome_Normalizzato__c=:Normalization.NormalizeName(cognome) 
					and email=:email and isConverted=false];
		
	}
	
	public static List<Contact> searchContactFTC(String email,Account acc) {
		return [Select id,Account.name,Account.Z_Stato_Cliente__c,Z_Codice_Servizi_Contatto__c,
								FirstName,LastName,Z_Stato_Nominativo__c,Z_FirstNameNorm__c, Z_LastNameNorm__c, 
								Email, Z_Qualifica_Contatto__r.Name
						   from Contact
						   where AccountId=:acc.Id  and Email=:email];
	}
	
	public static List<Contact> searchContactLead(String nome, String cognome, String email){
		
		String nomeNorm 	= Normalization.NormalizeName(nome);
		String cognomeNorm 	= Normalization.NormalizeName(cognome);
		String macroCatCFI	= Utility__c.getInstance().IAM_CATEGORIA_PRIVATI__c;
		
		system.debug('@@@ nome: ' + nome);
		system.debug('@@@ cognome: ' + cognome);
		system.debug('@@@ email: ' + email);
		system.debug('@@@ macroCatCFI: ' + macroCatCFI);
		
			
		return [select id,FirstName,Z_FirstNameNorm__c,LastName,Z_LastNameNorm__c,Email,AccountId,Z_Nominativo_Principale__c
				from Contact
				where Z_FirstNameNorm__c like :nomeNorm+'%' and 
					  Z_LastNameNorm__c like :cognomeNorm+'%'	and
					  email= :email and
					  Account.Z_Macrocategoria_BT__c = :macroCatCFI
				];
	}
	
	//Effettua l'invio della mail di conferma al termine della registrazione
	public static boolean sendEmail(Id contactLeadId, String emailAddress,String password,String action){
		System.debug('SENDMAIL PARAMS id:'+contactLeadId+' email:'+emailAddress+' password:'+password+' action:'+action);
		boolean retVal = true;
        boolean forgot = action.equalsIgnoreCase('changepassword')?true:false; // true = siamo nel caso di password dimenticata, non necessita di conferma.
        boolean deleteme = action.equalsIgnoreCase('delete')?true:false;
        boolean changeEmail = action.equalsIgnoreCase('changeemail')?true:false;
        boolean changeOldEmail = action.equalsIgnoreCase('changeoldemail')?true:false;
        boolean modifyPassword = action.equalsIgnoreCase('modifyemail')?true:false;
        boolean isReg = false;
        // deleteme = true --> mail di cancellazione utente.
		List<Messaging.SingleEmailMessage> listMail = new List<Messaging.SingleEmailMessage>();
    	Messaging.SingleEmailMessage mail;
    
		//Recupero nome utente e password
        Set<Id> setLeadId = new Set<Id>();
        Set<Id> setContactId = new Set<Id>();
        
        if(String.isNotBlank(contactLeadId)){
        	
	        sObject sObj = contactLeadId.getSObjectType().newSObject();
	        
	        if(sObj instanceof Lead)
	        	setLeadId.add(contactLeadId);
	        else
	        	if(sObj instanceof Contact)
	        		setContactId.add(contactLeadId);
	        
	        Map<Id,Lead> mapLea;
	    	Map<Id,Contact> mapCon = new Map<Id,Contact>();	
	    	boolean isLead = false;
			
			if(!setLeadId.isEmpty()){
	        	mapLea = new Map<Id,Lead>([select id,Z_PasswordTmp__c 
	        							   from Lead 
	        							   where id in :setLeadId]);
	        	isLead = true;							   
			}else
	        	mapLea = new Map<Id,Lead>();
	        
	        if(!setContactId.isEmpty())
	        	mapCon = new Map<Id,Contact>([select id,Z_PasswordTmp__c 
	        							   from Contact 
	        							   where id in :setContactId]);
	        else
	        	mapCon = new Map<Id,Contact>();
			  
			//changeEmail = false;
			if(!mapLea.isEmpty() || !mapCon.isEmpty()){
				
				String body;
				String subject= 'Conferma Registrazione Portale';
				Utility__c utCS = Utility__c.getInstance();
				
		        String userid = contactLeadId;
	            mail = new Messaging.SingleEmailMessage();  
	            //mail.setToAddresses(new String[] {emailAddress});	           	
	           
	           //	String pwd = (forgot)?password:'';
	           	if (deleteme) {		//Rimozione utente

	           		if(isLead)
	           			mail.setTemplateId(getEmailTemplate(utCS.Z_TemplDelUserLead__c));
	           		else
	           			mail.setTemplateId(getEmailTemplate(utCS.Z_TemplDelUserContact__c));
	           		
	           		
	           		//subject = 'Cancellazione profilo IAM';
	           		//body = 'Gentile cliente abbiamo provveduto a cancellare il suo profilo come richiesto.';
	           	}else
	           		if(changeEmail){	//Cambio email
	           			
	           		if(isLead) {
	           			mail.setTemplateId(getEmailTemplate(utCS.Z_TemplNewEmailLead__c));
	           		} else {
	           			mail.setTemplateId(getEmailTemplate(utCS.Z_TemplNewEmailContact__c));
	           		}
	           		mail.setToAddresses(new List<String>{ emailAddress });	
	           			
	           		
	           	} else
	           		if(forgot){			// Cambio password
	           		
		           		if(isLead)
				   			mail.setTemplateId(IAM_UserRegistration.getEmailTemplate(utCS.Z_TemplNewPwdLead__c));
				   		else
				   			mail.setTemplateId(IAM_UserRegistration.getEmailTemplate(utCS.Z_TemplNewPwdContact__c));
				   	}
	           else if (modifypassword){
	           	  if (isLead)
	           	       mail.setTemplateId(IAM_UserRegistration.getEmailTemplate(utCS.Z_TemplModPwdLead__c));
	           	  else
	           	      mail.setTemplateId(IAM_UserRegistration.getEmailTemplate(utCS.Z_TemplModPwdContact__c));
	           	
	           } else if (changeOldemail) {
	           	   if (isLead) {
	           	       mail.setTemplateId(IAM_UserRegistration.getEmailTemplate(utCS.Z_TemplOldEmailLead__c));	           	       
	           	   }else {
	           	      mail.setTemplateId(IAM_UserRegistration.getEmailTemplate(utCS.Z_TemplOldEmailContact__c));
	           	   } 
	           	   mail.setToAddresses(new List<String>{ emailAddress });  
	           }
	           else{	           		
	           		//Registrazione nuovo utente
	           		isReg = true;
	           		if(isLead)
	           			mail.setTemplateId(getEmailTemplate(utCS.Z_TemplNewUserLead__c));
	           		else
	           			mail.setTemplateId(getEmailTemplate(utCS.Z_TemplNewUserContact__c));
	        
	           	}
	            mail.setTargetObjectId(contactLeadId);
				listMail.add(mail);		        
		        //In questo modo le mail che si possono inviare prima di raggiungere il limite vengono spedite
		        Messaging.SendEmailResult[] results = Messaging.sendEmail(listMail,false);		        
		        for(Messaging.SendEmailResult ser: results)
		            if(!ser.isSuccess()){		                
		                List<Messaging.SendEmailError> listErrs = ser.getErrors();
		                for(Messaging.SendEmailError see: listErrs){
		                    
		                    if(see.getStatusCode()==StatusCode.SINGLE_EMAIL_LIMIT_EXCEEDED){
		                        
		                        retVal = false;
		                        system.debug('$$$ raggiunto limite giornaliero');
		                    }else
		                    	system.debug('$$$ impossibile invio email: '+see.getMessage());
		                }
		            }else{
		            	System.debug('MAIL SENT id:'+contactLeadId);
//TO DO: eventualmente verificare che non tenta di regsitrarsi nuovamente l'utente potenziale

						//07/11/2013:ABorsani: annullamento campo pwd
		            	
		            	if(!mapLea.isEmpty()) {
		            		System.debug('JJJJJ');
		            		if (isReg || !deleteme) update new Lead(Id=contactLeadId, Z_AttesaConfermaUserName__c = true, Z_DataInvioMailReg__c = DateTime.now(),Z_PwdTmpChiaro__c =null);
		            	}
		            	else
		            		if (isReg || !deleteme) update new Contact(Id=contactLeadId, Z_AttesaConfermaUserName__c = true, Z_DataInvioMailReg__c = DateTime.now(),Z_PwdTmpChiaro__c =null);
		            
		            }
		            
				
			} //if(!mapLea.isEmpty() || mapCon.isEmpty())
        } //if(String.isNotBlank(contactLeadId))
		return retVal;
	}
	
	//07/11/2013:ABorsani: retituisce l'id del template indicato nel parametro
	public static Id getEmailTemplate(String templDevName){
		
		Id retVal;
		
		List<EmailTemplate> listET = [select id
									  from EmailTemplate
									  where developerName = :templDevName 
									  ];
		
		if(!listET.isEmpty())
			retVal = listET[0].Id;
		
		return retVal;
		
	}
	
	//31/10/2013:ABorsani: creato per registrare l'accesso ai portali, tramite la coppia <Id portale>,<Id utente>
	//i.	Se esiste aggiorna la data di ultima login
	//ii.	Se non esiste lo crea ed aggiorna la data
	public static void registraStoricoAccessi(String portalId, String userId){
		
		List<Z_Storico_Accessi_Portale__c> listSP = [select id
		 											from Z_Storico_Accessi_Portale__c
		 											where Z_UtentePortale__c=:userId and Z_Portale_Web__c=:portalId];
		
		DateTime dtNow = DateTime.now();
		if(!listSP.isEmpty())//Al massimo dovrebbe esserci un solo record	
			update new Z_Storico_Accessi_Portale__c (Id=listSP[0].Id, Z_Ultimo_Accesso__c=dtNow);
		else
			insert new Z_Storico_Accessi_Portale__c (Z_UtentePortale__c=userId, Z_Portale_Web__c=portalId, Z_Ultimo_Accesso__c=dtNow);
		
	}
	
	//31/10/2013:ABorsani: verifica che la password impostata sia valida
	public static Boolean checkPassword(String userId, String nome, String cognome, String pwd, String pwdCheck){
		Boolean check = false;
		String retVal;
//TODO: tradurre con etichette i messaggi
			
		if(String.isBlank(nome))
			return check; /*'Specificare il nome';*/
			
		if(String.isBlank(cognome))
			return check; //'Specificare il cognome';
		
		if(String.isBlank(pwd))
			return check;//'Specificare la password';
		
		if(pwd==pwdCheck){
		
			pattern myPattern = pattern.compile('((?=.*[0-9])(?=.*[a-z])(?=.*[A-Z]).{8,20})'); 
			matcher myMatcher = myPattern.matcher(pwd);
			
			system.debug('$$$ myMatcher.matches() '+myMatcher.matches()+' - pwd '+pwd);
			if(!myMatcher.matches())
			    check = false;
				//retVal = 'Password non valida';
			else{
				check = true;
				String errMsg = 'La password non pu� contenere nome/cognome';
				
				//Controllo che la password non contenga nome/cognome
				if(pwd.contains(nome))
					//retVal = errMsg;
					check = false;
				if(pwd.contains(cognome))
					//retVal = errMsg;
					check = false;
			}
			
			if(String.isNotBlank(userId)){ //Controllo password precedenti
				
				List<Z_PortalUser__c> listPU = [select id, Z_Password_CP1__c, Z_Password_CP2__c, Z_Password_CP3__c, Z_Password_CP4__c
												from Z_PortalUser__c
												where id=:userId];
												
				if(!listPU.isEmpty()){
					
					String errMsg = ' - Password utilizzata in precedenza';
					
					Z_PortalUser__c pu = listPU[0];
					
					if(pwd==pu.Z_Password_CP1__c || pwd==pu.Z_Password_CP2__c || pwd==pu.Z_Password_CP3__c || pwd==pu.Z_Password_CP4__c)
						check = false;//retVal = (retVal!=null ? (retVal +errMsg): errMsg );
				}else
					//retVal = 'Utente non valido';
					check = false;
			}
			
		}else
			//retVal = 'Le password non coincidono';
			check = false;
		
		return check;
	}
}