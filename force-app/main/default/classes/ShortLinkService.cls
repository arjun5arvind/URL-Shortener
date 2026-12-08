public with sharing class ShortLinkService {
    private static final String ALPHABET = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz';

    public static Short_Link__c create(String longUrl) {
        Integer attempts = 0;
        while (true) {
            Short_Link__c link = new Short_Link__c(Code__c = newCode(), Long_URL__c = longUrl);
            try {
                insert as user link;
                return link;
            } catch (DmlException e) {
                // The unique index is the collision check: no query-then-insert race.
                if (e.getDmlType(0) != StatusCode.DUPLICATE_VALUE || ++attempts == 3) {
                    throw e;
                }
            }
        }
        return null; // unreachable, required by the compiler
    }

    // Random rather than sequential, so links cannot be enumerated.
    private static String newCode() {
        String code = '';
        for (Integer i = 0; i < 7; i++) {
            Integer n = Math.mod(Crypto.getRandomInteger() & 2147483647, 62);
            code += ALPHABET.substring(n, n + 1);
        }
        return code;
    }
}
