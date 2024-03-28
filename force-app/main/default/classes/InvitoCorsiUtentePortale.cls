/**
*   Autore:
*   Data creazione: 10/02/2017
*   Descrizione:    Utilizzata all'interno dei template VF per IAM
*
**/
public class InvitoCorsiUtentePortale {
    
    public String cmid {get; set;}
    public Campaign campaign;
    public CampaignMember campaignMember;
    
    public Campaign getcampaign(){
        
        if(this.campaign==null || this.campaignMember==null){
            
            this.campaignMember = retrieveCM();
                                    
            this.campaign = this.campaignMember!=null && String.isNotBlank(this.campaignMember.CampaignId)?
                                    [SELECT Id, Name, StartDate, Z_CF_IndCorso__c, Z_CF_Docenza__c, Z_CF_Programma__c, Z_Link_Portale__c, EndDate
                                    FROM Campaign
                                    WHERE Id = :this.campaignMember.CampaignId]:
                                new Campaign();
        }
        
        return this.campaign;
    }
    
    public CampaignMember getcampaignMember(){
        
        if(this.campaignMember==null)
            this.campaignMember = retrieveCM();
            
        return this.campaignMember;
    }
    
    CampaignMember retrieveCM(){
        
        return String.isNotBlank(this.cmid)?
                    //22/05/2017:ABorsani:aggiunto campo ContactId
                    [SELECT Id, CampaignId, ContactId, Z_MemberId__c
                    FROM CampaignMember
                    WHERE Id = :this.cmid]:
                new CampaignMember();
    }
}