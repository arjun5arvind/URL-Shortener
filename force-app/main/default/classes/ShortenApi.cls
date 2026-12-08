// Authenticated only. Never grant this class to the guest user.
@RestResource(urlMapping='/shorten')
global with sharing class ShortenApi {
    @HttpPost
    global static void shorten() {
        RestResponse res = RestContext.response;
        res.addHeader('Content-Type', 'application/json');
        Map<String, String> result;
        try {
            Map<String, Object> body = (Map<String, Object>) JSON.deserializeUntyped(RestContext.request.requestBody.toString());
            Short_Link__c link = ShortLinkService.create((String) body.get('url'));
            res.statusCode = 201;
            result = new Map<String, String>{ 'code' => link.Code__c, 'path' => '/services/apexrest/s/' + link.Code__c };
        } catch (DmlException e) {
            res.statusCode = 400;
            result = new Map<String, String>{ 'error' => e.getDmlMessage(0) };
        } catch (Exception e) {
            res.statusCode = 400;
            result = new Map<String, String>{ 'error' => 'Body must be JSON: {"url": "https://..."}' };
        }
        res.responseBody = Blob.valueOf(JSON.serialize(result));
    }
}
