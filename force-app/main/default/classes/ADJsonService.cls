@RestResource(urlMapping='/ADJsonResponse/*')
global with sharing class ADJsonService {
	private static String bingkey = Utility__c.getinstance().IAM_Bing_Key__c;
	

	@HttpDelete
    global static void doDelete() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        /*String accountId = req.requestURI.substring(req.requestURI.lastIndexOf('/')+1);
        Account account = [SELECT Id FROM Account WHERE Id = :accountId];
        delete account;*/
    }
  
    @HttpGet
    global static List<AddressResult> doGet() {
        //UnifiedLogin iam = new UnifiedLogin(true);
        RestRequest req = RestContext.request;
        //String remoteAddress = req.remoteAddress;        	 
        RestResponse res = RestContext.response;               
        String uri = EncodingUtil.urlDecode(req.requestURI, 'UTF-8');        
        List<String> params = uri.split('/');
        String country = params[2];
        String city = params[3];
        String province = params[4];
        String cap = params[5];
        String address = params[6];
      /*  iam.country = country; 
        iam.locality = city;
        iam.postalcode = cap;
        iam.street = address;*/
        System.debug('country:'+country+' city:'+city+' cap:'+cap+' address:'+address);
       // iam.checkAddress();
        List<AddressResult> jsonresp = new List<AddressResult>();
        Http h = new Http();

// Instantiate a new HTTP request, specify the method (GET) as well as the endpoint
    HttpRequest reqn = new HttpRequest();
    String q1 = '';
    
    String url = 'http://dev.virtualearth.net/REST/v1/Locations?q=';
    String rawurl = address+' '+city+' '+cap+' '+country;
    String encoded = EncodingUtil.urlEncode(rawurl,'UTF-8');
    reqn.setEndpoint(url+encoded+'&culture=it&key='+bingkey);
    reqn.setMethod('GET');

// Send the request, and return a response
    HttpResponse resn = h.send(reqn);
    System.debug('BING'+resn.getBody());
        JSONParser parser = JSON.createParser(resn.getBody());
        JSON2ApexBing r = new JSON2ApexBing(System.JSON.createParser(resn.getBody()));
        List<JSON2ApexBing.ResourceSets> resources = r.resourceSets;
        List<JSON2ApexBing.Address> bingaddressList = new  List<JSON2ApexBing.Address>();
        for (JSON2ApexBing.ResourceSets tmp:resources) {
        	List<JSON2ApexBing.Resources> resourcesfinal = tmp.resources;
        	for (JSON2ApexBing.Resources tmp2: resourcesfinal) {
        		bingaddressList.add(tmp2.Address);
        	}
        }
        System.debug('BINGBING:'+bingaddressList);
        for (JSON2ApexBing.Address tmp:bingaddressList){
        	AddressResult ar = new AddressResult();
	        ar.country = tmp.countryRegion;
	        ar.locality = tmp.locality;
	        ar.province = tmp.adminDistrict2;
	        ar.postalcode = tmp.postalCode;
	        ar.street = tmp.addressLine;
	        jsonresp.add(ar);
        }
        /*AddressResult ar = new AddressResult();
        ar.country = country;
        ar.locality = city;
        ar.province = province;
        ar.postalcode = cap;
        ar.street = address;
        jsonresp.add(ar);*/
       /* if (iam.addresses!= null) {
	        for (UnifiedLogin.AddressResult temp: iam.addresses) {
	        	AddressResult ar = new AddressResult();
	        	ar.street = temp.street;
	        	ar.building = temp.building;
	        	ar.locality = temp.locality;
	        	ar.postalcode = temp.postalcode;
	        	ar.country = temp.country;
	        	jsonresp.add(ar);
	        	
	        }
        }*/
         // iam.addresses;
        //String accountId = req.requestURI.substring(req.requestURI.lastIndexOf('/')+1);
        //Account result = [SELECT Id, Name, Phone, Website FROM Account limit 1];
        return jsonresp;
    }
    /*
    private static String buildJSON(Map<String,String> inputs){
    	JSONGenerator gen = JSON.createGenerator(true);
    	gen.writeStartObject();
    	Set<String> fieldsname = inputs.keyset();
    	for (String tmp:fieldsname) {
    		gen.writeStringField(tmp, inputs.get(tmp));
    	}
    	gen.writeEndObject();
    
        String prettyout = gen.getAsString();
        System.debug('PRETTYOUT'+prettyout);
      return prettyout;
    }*/
  
  @HttpPost
    global static String doPost(String name) {      
        return '';
    }
    
    global class AddressResult {				
		public String POBox{get;set;}
		public String DeliveryAddressLine{get;set;}
		public String street {get;set;}
		public String building{get;set;}
		public String Residue{get;set;}
		public String locality {get;set;}
		public String province {get;set;}
		public String postalCode {get;set;}
		public String country {get;set;}
		public String houseNumber{get;set;}
		public Boolean selected {get;set;}
		public Double percentage {get;set;}
		public String resultStatus {get;set;}
		public String matchStatus {get;set;}
		public Integer Index{get;set;}		

   }
   
   

}