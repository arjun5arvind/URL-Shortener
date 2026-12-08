@IsTest
private class ShortLinkTest {
    private static RestResponse call(String uri, String body) {
        RestContext.request = new RestRequest();
        RestContext.request.requestURI = uri;
        RestContext.request.requestBody = body == null ? null : Blob.valueOf(body);
        RestContext.response = new RestResponse();
        if (body == null) {
            RedirectApi.follow();
        } else {
            ShortenApi.shorten();
        }
        return RestContext.response;
    }

    // Runs as a user holding the permission set, so the test does not depend on the runner's profile.
    private static User creator() {
        User u = new User(
            Username = 'sl' + Crypto.getRandomInteger() + '@example.com', LastName = 'Creator', Alias = 'slc',
            Email = 'slc@example.com', ProfileId = UserInfo.getProfileId(), TimeZoneSidKey = 'GMT',
            LocaleSidKey = 'en_US', EmailEncodingKey = 'UTF-8', LanguageLocaleKey = 'en_US'
        );
        insert as system u;
        PermissionSet ps = [SELECT Id FROM PermissionSet WHERE Name = 'Short_Link_Creator'];
        insert as system new PermissionSetAssignment(AssigneeId = u.Id, PermissionSetId = ps.Id);
        return u;
    }

    @IsTest
    static void shortensThenRedirectsAndCounts() {
        System.runAs(creator()) {
            RestResponse created = call('/shorten', '{"url":"https://example.com/a?b=1"}');
            Assert.areEqual(201, created.statusCode, created.responseBody.toString());
            Map<String, Object> body = (Map<String, Object>) JSON.deserializeUntyped(created.responseBody.toString());
            String code = (String) body.get('code');
            Assert.areEqual(7, code.length());

            RestResponse res = call('/s/' + code, null);
            Assert.areEqual(302, res.statusCode);
            Assert.areEqual('https://example.com/a?b=1', res.headers.get('Location'));
            Assert.areEqual(1, [SELECT Click_Count__c FROM Short_Link__c WITH SYSTEM_MODE].Click_Count__c);
        }
    }

    @IsTest
    static void rejectsBadInput() {
        System.runAs(creator()) {
            for (String body : new List<String>{
                '{"url":"javascript:alert(1)"}', '{"url":"https://a.com/\\r\\nX: y"}', '{}', 'not json'
            }) {
                Assert.areEqual(400, call('/shorten', body).statusCode, body);
            }
        }
    }

    @IsTest
    static void unknownCodeIs404() {
        Assert.areEqual(404, call('/s/nope', null).statusCode);
    }
}
