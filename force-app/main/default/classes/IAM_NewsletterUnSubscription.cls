public class IAM_NewsletterUnSubscription {
    String cmId;
    public boolean  MyDeleted    {get; set;}
    //
    public boolean likeDelete   {get;set;}
    public String userMessage {get;set;}

    public IAM_NewsletterUnSubscription(){

        Map<String,String> mapParams = ApexPages.currentPage().getParameters();

        if(mapParams.containsKey('cmid'))     cmId = String.escapeSingleQuotes(mapParams.get('cmid'));

        if(mapParams.containsKey('likeDelete'))    likeDelete = Boolean.valueOf(mapParams.get('likeDelete'));
        if(mapParams.containsKey('userMessage'))    userMessage = String.escapeSingleQuotes(mapParams.get('userMessage'));
        if(mapParams.containsKey('MyDeleted'))    MyDeleted = Boolean.valueOf(mapParams.get('MyDeleted'));

        System.debug('##### cmid:***' + cmid + '***');
        System.debug('##### likeDelete: ' + likeDelete);
        System.debug('##### userMessage: ' + userMessage);
        System.debug('##### MyDeleted: ' + MyDeleted);
    }

    public  System.PageReference deleteSubscription(){
        System.debug('---- deleteSubscription started '+likeDelete);
        PageReference pageRef = new PageReference('/apex/IAM2_NewsLetterUnsubscriptionResult?likeDelete='+likeDelete);
        userMessage= Label.IAM_CONFERMA_DISISCRIZIONE_NEWS;
        if(!likeDelete){
            System.debug('---- deleteSubscription the user doesnt unscribe '+likeDelete);
            userMessage= Label.IAM2_ANNULLA_DISISCRIZIONE_NEWS ; //'Grazie per essere rimasto';
            pageRef.getParameters().put('userMessage',userMessage);
//             pageRef.getParameters().put('likeDelete',likeDelete);
            return pageRef.setRedirect(true);
        }
        MyDeleted = false;
        try {
            if (String.isNotEmpty(cmId)) {
                list<CampaignMember> listCM = [Select id, Z_SW_TienimiAgg__c, Z_RP_TienimiAgg__c, Z_EV_TienimiAgg__c, campaign.type
                From CampaignMember
                Where Id = :cmId];

                system.debug('##### listCM: ' + listCM);

                if(!listCM.isEmpty()) {
                    CampaignMember cMbr = listCM.get(0);

                    if (cMbr.campaign.type == 'Newsletter') {
                        VariabiliStatiche.runDeleteCampaignMember=false;
                        Database.DeleteResult deleteRS = database.delete(cmId);
                        MyDeleted = true;
                    } else {
                        cMbr.Z_SW_TienimiAgg__c = false;
                        cMbr.Z_RP_TienimiAgg__c = false;
                        cMbr.Z_EV_TienimiAgg__c = false;
                        cMbr.EmailEventi__c = null;

                        Database.SaveResult saveRS = database.update(cMbr);
                        MyDeleted = true;
                    }


                }
            } else {
                System.debug('##### campaign member '+cmId+' not found');
            }

        } catch(Exception e) {
            MyDeleted = false;
            System.debug('##### EXCEPTION '+e.getMessage());
        }

        if (!MyDeleted) {
            userMessage='Si è verificato un errore durante il processo';
        }

        pageRef.getParameters().put('userMessage',userMessage);
        pageRef.getParameters().put('MyDeleted',String.valueOf(MyDeleted));
        return pageRef.setRedirect(true);
    }
}