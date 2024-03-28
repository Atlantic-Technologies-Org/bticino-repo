/**
*   Autore:         Andrea Borsani
*   Data creazione: 23/10/2013
*   Descrizione:    Gestisce la richiesta di cancellazione di ricezione
*                   della newsletter
*
**/
public class IAM_DeleteNewsletterSubscription {

    String userId;
    String portalId;
    public boolean isDeleted    {get; set;}
    
    public IAM_DeleteNewsletterSubscription(){
    
        Map<String,String> mapParams = ApexPages.currentPage().getParameters();
        
        if(mapParams.containsKey('userid'))
            userId = String.escapeSingleQuotes(mapParams.get('userid'));
        
        if(mapParams.containsKey('portalid'))
            portalId = String.escapeSingleQuotes(mapParams.get('portalid'));
                   
    }
    
    public void deleteSubscription(){
        
        try{
            isDeleted = false;
            if(String.isNotEmpty(userid) && String.isNotEmpty(portalId)){
                
                DateTime dtNow = Datetime.now();
                
                List<Z_Newsletter_Utente__c> listNews = [select id,Z_Data_disattivazione__c,Z_Attiva__c
                                                        from Z_Newsletter_Utente__c 
                                                        where Z_Utente_Portale__r.Z_Login__c=:userid and
                                                              Z_Utente_Portale__r.Z_isEnabled__c = true and 
                                                              Z_Portale_Web__c=:portalId];
                for(Z_Newsletter_Utente__c nu: listNews) {
                    if(nu.Z_Attiva__c){                   
                        nu.Z_Attiva__c=false;
                	}                	
                }
				system.debug('### listNews: '+listNews);
                if(!listNews.isEmpty()) {
                	update listNews;
                }
            	isDeleted = true;
            } //if(String.isNotEmpty(userid) && String.isNotEmpty(portalId))
            
        } catch(Exception e) {
            isDeleted = false;
        }
    }
}