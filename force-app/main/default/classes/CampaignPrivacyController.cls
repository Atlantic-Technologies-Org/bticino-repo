/**
*
*	Autore:			Carmine Barbuto
*	Data:         	21/06/2011
*	Descrizione:  	Classe per gestire dei membri campagna privacy.
*					Viene generato un PDF unico contenente tutte le pagine
*					relative alla privacy. Viene data la possibilità di
*					selezionare i contatti.
*
*	Modifica: 16/10/2012:ABorsani: creata classe custom per stampa Privacy	
*  
**/
public class CampaignPrivacyController {
	
	public List<CustomMember> 	members		{get; set;}
	
	public List<CustMemberStampa>	listMemberStampa {get; set;}
	
	public Campaign				mainCam		{get; set;}
	
	public Boolean				allCheck	{get; set;}
	public String				oggi		{get; set;}
	public String				firma		{get; set;}
	
	public Campaign__c			camCost		{get; set;}
	
	public static String paramCamp 		= 'campagna';
	public static String paramContId 	= 'contactId';
	public static String paramLeadId	= 'leadId';
	public static String paramHTML		= 'isHTML';
	
	public String renderAs	{get; set;}
	
	String contactId, leadId, campaignId;
	String campMemId;
	
	public CampaignPrivacyController(){
		
		members = new List<CustomMember>();
		
		//Inizializzazioni		
		Map<String, String> mapParams = ApexPages.currentPage().getParameters();
		
		boolean isHTML = false;
		
		for(String key: mapParams.keySet()){
			
			system.debug('$$$ key '+key);
			
			if(key==paramCamp)
				campaignID = mapParams.get(key);
			else
				if(key==paramContId)
					contactId = mapParams.get(key);
			else
				if(key==paramLeadId)
					leadId = mapParams.get(key);
			else
				if(key==paramHTML)
					isHTML = true;
			/*else
				if(key=='campMemId')
					campMemId = mapParams.get(key);*/
		}
		
		
		
		renderAs = !isHTML?'PDF':'';
					
		allCheck = false;
		oggi = Date.today().format();
		Server__c serv = Server__c.getInstance();
		camCost = Campaign__c.getInstance();
		
		//23/10/2017:ABorsani:sostituita con risorsa statica
		//firma = serv.url__c+'/servlet/servlet.FileDownload?file=015D00000011Aay';
		firma = Url.getSalesforceBaseUrl().toExternalForm()+
				'/servlet/servlet.ImageServer?id=015D00000011Aay&oid='+UserInfo.getOrganizationId().subString(0,15);
		
		mainCam	= [SELECT Id, Name
					FROM Campaign
					WHERE Id =:campaignID];
		
		/*List<CampaignMember> cmTmp = [select id,Name
									from CampaignMember
									where campaignId=:campaignID];
		system.debug('$$$ cmTmp '+cmTmp);
		*/
		
		String statusSpedito = camCost.Spedito__c;
		
		listMemberStampa = new List<CustMemberStampa>();
		
		system.debug('$$$ String.isBlank(contactId) '+String.isBlank(contactId)+' - leadId '+leadId+' - campaignID '+campaignID+' - campMemId '+campMemId);
		
		String myCampId = campMemId;
		
		//16/10/2012:ABorsani: classe custom per stampa privacy
		//pp 2310 aggiunti nuovi campi per l'indirizzo del cliente
		//23/10/2017:ABorsani:modificata query in formato stringa e aggiunto campi lead
		//						per CRM-853:Inviare la lettera della privacy anche in fase di creazione di un lead		
		String queryStampa = 'SELECT Id, Status, Z_Selected__c, Contact.Name, Contact.MailingCity, Contact.MailingStreet,'+
								'Contact.MailingPostalCode, Contact.MailingState, '+ //Contact.Z_Codice_Servizi_Contatto__c, Contact.Z_Qualifica_Contatto__c
								'Contact.Account.Name, Contact.Account.BillingStreet, Contact.Account.BillingState, Contact.Account.BillingPostalCode,'+
								'Contact.Account.BillingCountry, Contact.Account.BillingCity, Lead.Company, Lead.Name, Lead.Street, Lead.State, Lead.PostalCode,'+
								'Lead.City '+								
							'FROM CampaignMember '+
							//'where id=:myCampId '
							'WHERE CampaignId =:campaignID '+
								(String.isBlank(contactId) && String.isBlank(leadId)? 'and Z_Selected__c=true and Status !=:statusSpedito':
									(String.isNotBlank(contactId)? 'and contactId=:contactId': 'and leadId=:leadId')
								)
							;
			
		system.debug('$$$ queryStampa '+queryStampa);				
		
		for(CampaignMember cm: database.query(queryStampa))
			listMemberStampa.add(new CustMemberStampa(cm,false));
			
		//Imposto il flag isLast sull'ultimo elemento
		if(!listMemberStampa.isEmpty())
			listMemberStampa[listMemberStampa.size()-1].isLast = true;
		
		loadCampMembToSend();
		
	}
	
	// METODI GESTIONE MASSIVA FLAG
	public void selectAll(){
		
		for (CustomMember curr :members) {
			curr.selected = true;
		}
		
		allCheck = true;
		saveSelection();
	}
	
	public void deselectAll(){
		
		for(CustomMember curr :members)
			curr.selected = false;
			
		allCheck = false;
		saveSelection();
	}
	
	// METODO SALVA SELEZIONE CORRENTE
	public void saveSelection(){
		
		List<CampaignMember> temp = new List<CampaignMember>();
		for (CustomMember curr :members) {
			curr.member.Z_Selected__c = curr.selected;
			temp.add(curr.member);
		}
		
		update temp;
	}
	
	// METODO CREAZIONE PDF
	public Pagereference generatePDF() {
		
		Pagereference pdfPage = new Pagereference('/apex/InformativaPrivacy?campagna=' + mainCam.Id);
		pdfPage.setRedirect(true);
        return pdfPage;
	}
	
	// METODO CHIUDI
	public Pagereference closePage(){
		
		return new Pagereference('/' + mainCam.Id);
	}
	
	// METODO IMPOSTA STATO
	public void impostaSpedito(){
		
		ApexPages.getMessages().clear();
		List<CampaignMember> statusUpdate = new List<CampaignMember>();
		
		for (CustomMember curr :members)
			if (curr.selected) {
				
				curr.member.Status = camCost.Spedito__c;
				statusUpdate.add(curr.member);
			}

		update statusUpdate;
		
		loadCampMembToSend();
	}
	
	void loadCampMembToSend(){
				
		//pp 2310 aggiunta di un contatore per mostrare solo i primi 500
		members.clear();
		Integer contamembri = 0;
		
		for (CampaignMember curr :[SELECT Id, Status, Z_Selected__c, Contact.Name, 
											//Contact.MailingCity, Contact.MailingStreet, Contact.MailingPostalCode,
											//Contact.MailingState, Contact.Z_Codice_Servizi_Contatto__c, 
											Contact.Account.Name, Contact.Account.Z_IDCliente__c, Contact.Z_Ruolo__c,
											Lead.Company, Lead.Z_Ruolo__c, Lead.Name
											//Contact.Z_Qualifica_Contatto__c
										FROM CampaignMember
										WHERE CampaignId =:mainCam.Id AND
												Status =:camCost.DaInviare__c
										order by CreatedDate
										limit 501]){
			contamembri++;
			if(contamembri<=500){
				CustomMember cm = new CustomMember(curr);
				cm.selected = curr.Z_Selected__c;
				members.add(cm);				
			}
			else{
				 
				SystemMessage.messageWarning('ATTENZIONE: per la Campagna selezionata sono presenti più di 500 Membri.');
				break;
			}
		}
		
	}
	
	public class CustomMember {
		
		public Boolean 			selected 	{get; set;}
		public CampaignMember 	member 		{get; set;}
		
		public boolean			isContact	{get; set;}
		
		public CustomMember(CampaignMember 	member){
			
			this.member = member;
			
			isContact	= (member.ContactId!=null);
		}
		
	}
	
	public class CustMemberStampa{
		
		public boolean isLast		{get; set;}
		public CampaignMember cm	{get; set;}
		//public boolean sameName     {get; set;}
		
		//23/10/2017:ABorsani:aggiunte variabili		
		public String accountName	{get; set;}
		public String fullName		{get; set;}
		public String street		{get; set;}
		public String postalCode	{get; set;}
		public String city			{get; set;}
		public String state			{get; set;}
		
		public CustMemberStampa(CampaignMember cm, boolean isLast){
			
			this.cm = cm;
			this.isLast = isLast;
			
			//23/10/2017:ABorsani:aggiunto
			boolean isContact = (cm.ContactId!=null);
			if(isContact){
				
				//Campi del contatto				
				Contact con  	= cm.Contact;
				Account acc		= con.Account;
				
				fullName 		= con.Name.toUpperCase();
				accountName 	= getAccountName(acc.Name, fullName);
				postalCode 		= getFieldValue(acc.BillingPostalCode, con.MailingPostalCode);
				city			= getFieldValue(acc.BillingCity, con.MailingCity);
				state			= getFieldValue(acc.BillingState, con.MailingState);
				state			= String.isBlank(state)?'': formatState(state);
				street			= getFieldValue(acc.BillingStreet, con.MailingStreet);
				
			}else{
				
				//campi del lead
				Lead lea = cm.Lead;
				
				fullName 		= lea.Name.toUpperCase();
				accountName 	= getAccountName(lea.Company, fullName);
				postalCode 		= getFieldValue(lea.PostalCode, '');
				city			= getFieldValue(lea.City, '');
				state			= getFieldValue(lea.State, '');
				state			= String.isBlank(state)?'': formatState(state);
				street			= getFieldValue(lea.Street, '');
			}
			
			//pp controllo se il nome dell'account è lo stesso del nome del contatto
			//23/10/2017:ABorsani:commentata logica precedente
			//if(((this.cm.Contact.Account.Name).trim()).toUpperCase()==((this.cm.Contact.Name).trim()).toUpperCase()) sameName = true;  
		}
		
		String formatState(String val){
			
			return '('+val.toUpperCase()+')';
		}
		
		String getFieldValue(String accFieldVal, String contactFieldVal){
			
			return String.isBlank(contactFieldVal)?
					(String.isBlank(accFieldVal)? '': accFieldVal.toUpperCase()):
					contactFieldVal.toUpperCase();
		}
		
		String getAccountName(String accName, String conLeaName){
			
			return accName==conLeaName? '': 
					(String.isNotBlank(accName)? accName.toUpperCase():'');
		}
	}
}