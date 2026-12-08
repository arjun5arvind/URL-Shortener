trigger ShortLinkTrigger on Short_Link__c (before insert, before update) {
    for (Short_Link__c link : Trigger.new) {
        if (link.Long_URL__c == null || !Pattern.matches('(?i)https?://\\S+', link.Long_URL__c)) {
            link.addError('Long URL must be an http or https URL without spaces.');
        }
    }
}
