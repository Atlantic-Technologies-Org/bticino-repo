@isTest
public class Test_RestContentVersion {

    static testMethod void myUnitTest1() {
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        req.requestURI = 'https://bicbticino--quality.cs84.my.salesforce.com/services/apexrest/v.40/ContentVersion/v1/06857000000eBPAAA2';
        req.httpMethod = 'GET';
		RestContext.request = req;
		RestContext.response = res;
	
        string testResponse = RestContentVersions.doGet();
   }
     static testMethod void myUnitTestError() {
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        req.requestURI = 'https://bicbticino--quality.cs84.my.salesforce.com/services/apexrest/v.40/ContentVersion/v1/00157000000eBPAAA2';
        req.httpMethod = 'GET';
		RestContext.request = req;
		RestContext.response = res;
	
        string testResponse = RestContentVersions.doGet();
   }
    static testMethod void myUnitTestFound() {
        String myString = 'StringToBlob';
		Blob file = Blob.valueof(myString);
        ContentVersion v = new ContentVersion();
        v.versionData = file;
        v.title = 'from VF';
        v.pathOnClient ='/foo.txt';
        insert v;
        contentDistribution distr = new contentDistribution();
        distr.name = 'test abc';
        distr.ContentVersionId = v.Id;
        distr.PreferencesPasswordRequired = false;
        distr.ExpiryDate = datetime.now().addDays(1);
        distr.PreferencesNotifyOnVisit = false;
        distr.PreferencesNotifyRndtnComplete = false;
        distr.PreferencesExpires = true;
        insert distr;
        RestRequest req = new RestRequest(); 
        RestResponse res = new RestResponse();
        req.requestURI = 'https://bicbticino--quality.cs84.my.salesforce.com/services/apexrest/v.40/ContentVersion/v1/'+v.Id;
        req.httpMethod = 'GET';
		RestContext.request = req;
		RestContext.response = res;
	
        string testResponse = RestContentVersions.doGet();
   }
    /*
    @testSetup
    static testmethod void setupData{
        
        
    }
*/
}