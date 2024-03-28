@isTest
global class Test_JSON2ApexBing  implements HttpCalloutMock{
	
	global HTTPResponse respond(HTTPRequest req) {
		String json = '{"authenticationResultCode":"ValidCredentials","brandLogoUri":"test.png","copyright":"Microsoft","resourceSets":[{"estimatedTotal":4,"resources":[{"__type":"Location:testtesttest","bbox":[45.506215282429324,9.1982201761426374,45.513940717570676,9.2129178238573637],"name":"Viale Sarca, 20126 Milano MI","point":{"type":"Point","coordinates":[45.510078,9.205569]},"address":{"addressLine":"Viale Sarca","adminDistrict":"Lomb.","adminDistrict2":"MI","countryRegion":"Italia","formattedAddress":"Viale Sarca, 20126 Milano MI","locality":"Milano","postalCode":"20126"},"confidence":"Medium","entityType":"RoadBlock","geocodePoints":[{"type":"Point","coordinates":[45.510078,9.205569],"calculationMethod":"Interpolation","usageTypes":["Display","Route"]}],"matchCodes":["Ambiguous","Good"]},{"__type":"testtesttest","bbox":[45.574037282429323,9.2373483062876165,45.581762717570676,9.252063693712385],"name":"Via Sarca, 20900 Monza Monza e Brianza","point":{"type":"Point","coordinates":[45.5779,9.244706]},"address":{"addressLine":"Via Sarca","adminDistrict":"Lomb.","adminDistrict2":"Monza e Brianza","countryRegion":"Italia","formattedAddress":"Via Sarca, 20900 Monza Monza e Brianza","locality":"Monza","postalCode":"20900"},"confidence":"Medium","entityType":"RoadBlock","geocodePoints":[{"type":"Point","coordinates":[45.5779,9.244706],"calculationMethod":"Interpolation","usageTypes":["Display","Route"]}],"matchCodes":["Ambiguous","Good"]},{"__type":"testetstt","bbox":[45.445793282429321,11.869674051567762,45.453518717570674,11.884355948432239],"name":"Via Sarca, 35135 Padova PD","point":{"type":"Point","coordinates":[45.449656,11.877015]},"address":{"addressLine":"Via Sarca","adminDistrict":"Ven.","adminDistrict2":"PD","countryRegion":"Italia","formattedAddress":"Via Sarca, 35135 Padova PD","locality":"Padova","postalCode":"35135"},"confidence":"Medium","entityType":"RoadBlock","geocodePoints":[{"type":"Point","coordinates":[45.449656,11.877015],"calculationMethod":"Interpolation","usageTypes":["Display","Route"]}],"matchCodes":["Ambiguous","Good"]},{"__type":"testtest","bbox":[45.417053282429322,10.952078788767118,45.424778717570675,10.966753211232881],"name":"Via Sarca, 37137 Verona VR","point":{"type":"Point","coordinates":[45.420916,10.959416]},"address":{"addressLine":"Via Sarca","adminDistrict":"Ven.","adminDistrict2":"VR","countryRegion":"Italia","formattedAddress":"Via Sarca, 37137 Verona VR","locality":"Verona","postalCode":"37137"},"confidence":"Medium","entityType":"RoadBlock","geocodePoints":[{"type":"Point","coordinates":[45.420916,10.959416],"calculationMethod":"Interpolation","usageTypes":["Display","Route"]}],"matchCodes":["Ambiguous","Good"]}]}],"statusCode":200,"statusDescription":"OK","traceId":"fa553217a5784948803f4d98741b685a|PRAM000030|02.00.107.1700|PRAMSNVM001903, PRAIPEVM000034"}';        
        System.assertEquals('GET', req.getMethod());      
        //fake response
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody(json);
        res.setStatusCode(200);
        return res;
    }

    @isTest static void testCallout() {
        // Set mock callout class 
        Test.setMock(HttpCalloutMock.class, new Test_JSON2ApexBing());        
        System.RestContext.request = new RestRequest();
        RestContext.request.requestURI = '/ADJsonResponse/IT/Milano/MI/20123/viale%20Sarca/';
        List<ADJsonService.AddressResult> results = ADJsonService.doGet();
    }
}