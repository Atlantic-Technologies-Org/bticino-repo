/*
* Autore: 			Carmine Barbuto
* Data creazione: 	12/07/2011
* Modifica:			15/07/2011 - Andrea Borsani
* Descrizione: 		Gestisce il cambio di stato nella campagna Email e il passaggio
*				 	a quella cartacea, nel caso l'indirizzo email del nomivativo non
*					risulti valido (indicato tramite funzione standard salesforce).
*/
public class CampaignMemberController {
	
	public Contact			nominativo	{get; set;}
	public Campaign			newCamp		{get; set;}
	public Campaign__c		setting		{get; set;}
	
	public String			campaignID	{get; set;}
	public String			contactID	{get; set;}
	public boolean			error		{get; set;}		
	
	public CampaignMemberController()
	{
		setting = Campaign__c.getInstance();
		campaignID = ApexPages.currentPage().getParameters().get('campagna');
		contactID  = ApexPages.currentPage().getParameters().get('contatto');
		
		String year = String.valueOf(Date.today().year());
		String campagnaCartaceo = setting.NomeCartaceo__c + ' - ' + year;
		
		//15/07/2011:ABorsani: aggiunto controllo esistenza campagna
		List<Campaign> listCamp = [SELECT Id FROM Campaign where Name =:campagnaCartaceo limit 1];
		if(!listCamp.isEmpty())
		{
			newCamp = listCamp[0];
			error = false;
		} //if(!listCamp.isEmpty())
		else
		{
			ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.Error, 'Non esiste la campagna cartacea denominata ['+campagnaCartaceo+']:'+
																				 'contattare l\'amministratore del sistema'));
			error = true;
		} //else di if(!listCamp.isEmpty())
	}
	
	// CAMBIA STATO E SPOSTA IN CAMPAGNA CARTACEA
	public Pagereference changeStatus()
	{
		PageReference retPage = new Pagereference('/' + contactID);
		//15/07/2011:ABorsani: aggiunto controllo esistenza campagna
		if(!error)
		{
			if (campaignID != null && campaignID != '' && campaignID != newCamp.Id) {
				
				try{
					// Aggiorno vecchio membro nella campagna Email
					CampaignMember old = [SELECT Id, Status FROM CampaignMember WHERE ContactId =:contactID AND CampaignId =:campaignID];
					old.Status = setting.NonValido__c;
					update old;	
					
					// Creo nuovo membro nella campagna cartacea
					CampaignMember member 	= new CampaignMember();
					member.CampaignId		= newCamp.Id;
					member.ContactId		= contactID;
					member.Status			= setting.DaInviare__c;
					insert member;
					// Cambio Campagna Principale nominativo
					nominativo = [SELECT Id, Z_CampagnaPrincipale__c FROM Contact WHERE Id =:contactID];
					nominativo.Z_CampagnaPrincipale__c = newCamp.Id;
					nominativo.Z_Data_Campagna__c = Date.today();
					update nominativo;
					
					return retPage;
					
				}catch(Exception e){
					SystemMessage.controllerError('CampaignMemberController', e);
					error = true;
					return null;
				}
			} //if (campaignID != null && campaignID != '' && campaignID != newCamp.Id) {
			else
				return retPage;
		} //if(!error)
		else
			return null;
	}
	
	public PageReference cancel()
	{
		return new Pagereference('/' + contactID);
	}
}