/*
*	CREATORE:			Emanuele Martini
*	DATA:				27/12/2010
*	MODIFICA:			16/09/2011 - Andrea Borsani
*
*	DESCRIZIONE:		Controller della VF Page utilizzata per l'integrazione con il CTI.
*						Il CTI passa tramite GET il Codice Servizio relativo alla persona chiamante,
*						viene fatta la ricerca del codice tra gli Account e i Contatti. Viene aperta
*						la pagine di creazione nuovo Ticket, se la ricerca ha esito positivo vengono
*						popolati i campi "Ragione sociale" "Nome nominativo".
*/
public class CtiTicketCreation 
{

	private List<Contact> contacts;
	private List<Account> accounts;
	public String codServizi			{get; set;}

    public CtiTicketCreation(ApexPages.StandardController controller) 
    {
		codServizi = ApexPages.currentPage().getParameters().get('codServizi');
		System.debug('$$$ '+codServizi);
		contacts = [Select Id, Name, AccountId, Account.Name From Contact Where Z_Codice_Servizi_Contatto__c=:codServizi limit 1];
		if(contacts.size()==0)
			accounts = [Select Id, Name From Account Where Z_Codice_Servizi__c=:codServizi limit 1];
    }
    
    public PageReference redirect()
    {	
    	
    	PageReference page = null;
    	String radiceUrl = '/500/e?retURL=%2F500%2Fo';

    	//Predefault campo "Categoria"
    	radiceUrl += '&cas11='+EncodingUtil.urlEncode('STC FTC-CAT','UTF-8');
    	//Predefault campo "Servizio"
    	//QUALITY radiceUrl += '&00NM0000000Nm6A='+EncodingUtil.urlEncode('Problema Prodotto','UTF-8');
    	radiceUrl += '&00ND0000003JJgO='+EncodingUtil.urlEncode('Problema Prodotto','UTF-8');
    	//Predefault campo "Oggetto"
    	//QUALITY radiceUrl += '&00NM0000000Nm67='+EncodingUtil.urlEncode('Chiarimento/Approfondimento Tecnico','UTF-8');
    	radiceUrl += '&00ND0000003JJgL='+EncodingUtil.urlEncode('Chiarimento/Approfondimento Tecnico','UTF-8');
    	
    	String contact;
    	String account;
    	
    	if(contacts.size()>0){
    		
    		//Predefault campo "Nome Nominativo"
    		//16/09/2011:ABorsani: sostituito codice perché non permette il salvataggio del caso nell'eventualità di
    		// nomi e cognomi composti oppure con ragione sociale NON univoca (ad es. CERIANI ELETTROFORNITURE SPA)
    		//contact = EncodingUtil.urlEncode(contacts.get(0).Name,'UTF-8');
    		
    		contact = EncodingUtil.urlEncode(contacts.get(0).Id,'UTF-8').substring(0,15);
    		
    		//Predefault campo "Ragione Sociale"
    		//16/09/2011:ABorsani: sostituito codice
    		//account = EncodingUtil.urlEncode(contacts.get(0).Account.Name,'UTF-8');
    		account = EncodingUtil.urlEncode(contacts.get(0).AccountId,'UTF-8').substring(0,15);
    		
    		//16/09/2011:ABorsani: sostituito codice
    		//page = new PageReference(radiceUrl+'&cas3='+contact+'&cas4='+account);
    		page = new PageReference(radiceUrl+'&cas3_lkid='+contact+'&cas4_lkid='+account);

    	}
    	else if(accounts.size()>0) {
    		//Predefault campo "Ragione Sociale"
    		//16/09/2011:ABorsani: sostituito codice
    		//account = EncodingUtil.urlEncode(accounts.get(0).Name,'UTF-8');
    		account = EncodingUtil.urlEncode(accounts.get(0).Id,'UTF-8').substring(0,15);
    		
    		//16/09/2011:ABorsani: sostituito codice
    		//page = new PageReference(radiceUrl+'&cas4='+account);
    		page = new PageReference(radiceUrl+'&cas4_lkid='+account);
    	}
    	else
    		page = new PageReference(radiceUrl);
    	
    	return page;
    }

}