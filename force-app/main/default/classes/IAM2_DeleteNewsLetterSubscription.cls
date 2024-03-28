public class IAM2_DeleteNewsLetterSubscription {
    String userId;
    String portalId;
    public boolean  MyDeleted    {get; set;}
    //
    public boolean likeDelete   {get;set;}
    public String userMessage {get;set;}
    
//    public String option {get;set;}
/***
@RemoteAction
    public static  boolean  setDeleted (boolean del) {        
        //isDeleted=del;
        likeDelete=del;
        return likeDelete;
    }    
*********/
//    public PageReference  test2(){return null;}
    /*****
    public List<SelectOption> getItems() {
        List<SelectOption> options = new List<SelectOption>();
        options.add(new SelectOption('Y','Si'));
        options.add(new SelectOption('N','No'));
        return options;
    }
*********/
    
    public IAM2_DeleteNewsLetterSubscription(){
    
        Map<String,String> mapParams = ApexPages.currentPage().getParameters();
        
        if(mapParams.containsKey('userid'))     userId = String.escapeSingleQuotes(mapParams.get('userid'));
        
        if(mapParams.containsKey('portalid'))    portalId = String.escapeSingleQuotes(mapParams.get('portalid'));

        if(mapParams.containsKey('likeDelete'))    likeDelete = Boolean.valueOf(mapParams.get('likeDelete'));
        if(mapParams.containsKey('userMessage'))    userMessage = String.escapeSingleQuotes(mapParams.get('userMessage'));
        if(mapParams.containsKey('MyDeleted'))    MyDeleted = Boolean.valueOf(mapParams.get('MyDeleted'));
                   
    }
    
     public  System.PageReference deleteSubscription(){
        System.debug('---- deleteSubscription started '+likeDelete);
         PageReference pageRef = new PageReference('/apex/IAM2_NewsLetterUnsubscriptionResult?likeDelete='+likeDelete);
	      userMessage= Label.IAM2_CONFERMA_DISISCRIZIONE_NEWS;
         if(!likeDelete){
           System.debug('---- deleteSubscription the user doesnt unscribe '+likeDelete);
             userMessage= Label.IAM2_ANNULLA_DISISCRIZIONE_NEWS ; //'Grazie per essere rimasto';
             pageRef.getParameters().put('userMessage',userMessage);
//             pageRef.getParameters().put('likeDelete',likeDelete);
      		return pageRef.setRedirect(true);
         }
        MyDeleted = false;
        try{            
            if(String.isNotEmpty(userid)){ // && String.isNotEmpty(portalId)){                
                DateTime dtNow = Datetime.now();                 

				List<Z_PortalUser__c> portalUser = [select  name, 
                                               Z_Lead__c, 
                                               Z_Contatto__c, 
                                               Z_Login__c 					                          
                                               from Z_PortalUser__c 
//                                              	where Z_Login__c=:userId LIMIT 1
                                           	where Id=:userId LIMIT 1
                                             ]; // where   Z_isEnabled__c= true ];
                if(portalUser.isEmpty()){
                  System.debug('---- portal user '+userId+' not found');     
                  userMessage='Si è verificato un errore durante il processo';
                  pageRef.getParameters().put('MyDeleted',String.valueOf(MyDeleted));  
                } 
                else {
                     String contactId=portalUser[0].Z_Contatto__c;
                    String leadId=portalUser[0].Z_Lead__c;
                    List<Contact> myContact=[select id,name, Z_Disiscrizione_NL__c from Contact where id=:contactId];
                    List<Lead> myLead=[select id,name, Z_Disiscrizione_NL__c from Lead where id=:leadId];
                   
                    if(!myLead.isEmpty()) {
                        System.debug('-- myLead is not null');
//                        myLead[0].Z_Disiscrizione_NL__c=dtNow;
                       myLead[0].Z_Newsletter__c ='N';
                        update myLead;
                        System.debug('--- myLead updated '+myLead[0].Id);
                    }else System.debug('---myLead is null '+leadId);
                    
                    if(!myContact.isEmpty()) {
                         System.debug('-- myContact is not null');
//                        myContact[0].Z_Disiscrizione_NL__c=dtNow; 
                         myContact[0].Z_Newsletter__c='N';
                        update myContact;
                       System.debug('--- myContact updated '+myContact[0].Id);
                    }else System.debug('---myContact is null '+contactId);
                    MyDeleted = true;
                   
            		
                }                
 
        } //try
        } catch(Exception e) {
            MyDeleted = false;
            userMessage='Si è verificato un errore durante il processo';
            System.debug('--- EXCEPTION '+e.getMessage());
        }
         pageRef.getParameters().put('userMessage',userMessage);
         pageRef.getParameters().put('MyDeleted',String.valueOf(MyDeleted));
         return pageRef.setRedirect(true);
    }
}