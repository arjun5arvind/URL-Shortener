// Public through a Salesforce Site. The guest user has no object access, hence SYSTEM_MODE.
@RestResource(urlMapping='/s/*')
global without sharing class RedirectApi {
    @HttpGet
    global static void follow() {
        String code = RestContext.request.requestURI.substringAfterLast('/');
        List<Short_Link__c> links = [
            SELECT Long_URL__c FROM Short_Link__c WHERE Code__c = :code WITH SYSTEM_MODE
        ];
        if (links.isEmpty()) {
            RestContext.response.statusCode = 404;
            return;
        }
        // 302, not 301: browsers cache a 301 and later clicks would go uncounted.
        RestContext.response.statusCode = 302;
        RestContext.response.addHeader('Location', links[0].Long_URL__c);
        countClick(links[0].Id);
    }

    // shortcut: one row lock per click, move to a Platform Event if a link gets heavy traffic.
    private static void countClick(Id linkId) {
        try {
            Short_Link__c link = [
                SELECT Click_Count__c FROM Short_Link__c WHERE Id = :linkId WITH SYSTEM_MODE FOR UPDATE
            ];
            link.Click_Count__c = (link.Click_Count__c == null ? 0 : link.Click_Count__c) + 1;
            update as system link;
        } catch (Exception e) {
            // A lost count must not break the redirect.
            System.debug(LoggingLevel.ERROR, e.getMessage());
        }
    }
}
