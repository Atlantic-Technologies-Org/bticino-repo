global class Mock_Captcha implements HttpCalloutMock {

	global HTTPResponse respond(HTTPRequest req) {
        
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('true');
        res.setStatusCode(200);
        return res;
        
    }
}