@isTest
public class CreditScoreMock implements HttpCalloutMock {

    public HTTPResponse respond(HTTPRequest request) {
        HttpResponse response = new HttpResponse();
        response.setHeader('Content-Type', 'text/plain');
        response.setBody('42 is the answer to life the universe and everything.');
        response.setStatusCode(200);
        return response;
    }
}