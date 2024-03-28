@isTest
public class TEST_IAM2_DeleteNewsLetterSubscription {
	
    public static testmethod void IAM2_DeleteSubscr(){
    	
        Test.startTest();
        
        Z_PortalUser__c pu = [select id
        						from Z_PortalUser__c
        						limit 1];
        
        // Add parameters to page URL
        Map<String, String> mapParams = ApexPages.currentPage().getParameters();
        
        //Accesso senza portal user valida
        mapParams.put('userid', 'a');          
		IAM2_DeleteNewsLetterSubscription idns =new IAM2_DeleteNewsLetterSubscription();
		
		idns.likeDelete=false;
		idns.deleteSubscription();
		
		idns.likeDelete=true;
        idns.deleteSubscription();
		
		//Ripetizione accesso con parametro valido
		mapParams.put('userid', pu.Id);
		idns = new IAM2_DeleteNewsLetterSubscription();		
        idns.likeDelete=true;
        idns.deleteSubscription();
        
        Test.stopTest();
    }
    
    @testSetup
    static void generateData(){
    	
    	//Creazione custom setting per escludere campagna privacy lead
		TestMethod_Data.createCampaignCustomSetting();
    	
    	Lead l	= TestMethod_Data.creaLead();     
        insert l;
        
        Z_PortalUser__c pu = TestMethod_Data.createPortalUser();
        pu.Z_Lead__c=l.id;
        insert pu;
    }
    
}