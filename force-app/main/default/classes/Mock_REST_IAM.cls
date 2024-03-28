/**
 * Created by lsenesi on 11/13/2019.
 */

@IsTest
public class Mock_REST_IAM implements HttpCalloutMock {

    public HttpResponse respond(HttpRequest req) {
        Boolean ignoreNotFound = true;
        JSONGenerator jsonGen = JSON.createGenerator(true);
        jsonGen.writeStartObject();
        jsonGen.writeFieldName('users');
        jsonGen.writeStartArray();
        jsonGen.writeString('a1@a1.com');
        jsonGen.writeEndArray();
        jsonGen.writeObjectField('ignoreNotFound', ignoreNotFound);
        jsonGen.writeEndObject();

        HttpResponse response = new HttpResponse();
        response.setHeader('Content-Type', 'application/json');
        response.setBody(jsonGen.getAsString());
        response.setStatusCode(400);
        return response;
    }

}