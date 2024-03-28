@IsTest
public class Test_RichiestaPreventivoFOCallout implements HttpCalloutMock{

    public HttpResponse respond(HttpRequest req) {
        // Create a fake response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"access-url" : "http://mybticino.dmgroup.it/my/preventivi/preventivi.jsp?access_token=ca2382e062d0cc9e343610fe9efb74be0a24e7ef5d61a41c35e1a7c119a3be251608200752610"}');
        res.setStatusCode(200);
        System.debug('Test Mockup');
        return res;
    }
    
    @IsTest
    public static void method1(){
        
        Campaign__c camp = TestMethod_Data.createCampaignCustomSetting();
        
        Opportunity opp = TestMethod_Data.createOptyNew('Qualifica', 'Sell out', 'Famiglia');
        opp.CloseDate= date.today().addDays(1);
        opp.Stato__c = 'Vendita';
        insert opp;
        
        Contact c = new Contact(
            FirstName   = 'FirstName',
			LastName    = 'LastName',
			Z_Nominativo_Principale__c = true,
        	Email = [Select Id, Email, Alias From User u Where Id = :UserInfo.GetUserId()].Email
        );
        insert c;
        
        Test.setMock(HttpCalloutMock.class, new Test_RichiestaPreventivoFOCallout());
        Test.startTest();
        RichiestaPreventivoFOCallout.richiestaPreventivazione(opp.Id);
        
    }
    
}