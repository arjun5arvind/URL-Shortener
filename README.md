# URL shortener on Salesforce

## Design

    POST /services/apexrest/shorten {"url":"https://..."}   (logged in)
        ShortenApi -> ShortLinkService -> insert Short_Link__c

    GET <site>/services/apexrest/s/{code}                   (public)
        RedirectApi -> lookup by Code__c -> 302 + Location, Click_Count__c + 1

| Decision | Choice | Why |
|---|---|---|
| Code | 7 random base62 chars (3.5 trillion) | Not guessable in sequence |
| Collisions | Unique, case-sensitive index; retry 3 times | No race condition |
| Long URL | Long Text Area | The URL field type stops at 255 characters |
| Validation | Trigger: http/https only | Covers every way a record gets created |
| Redirect | 302 | Every click reaches the server and is counted |
| Security | Create and redirect are separate classes | The guest user can only redirect |

## Limits
- Every redirect uses the org's daily API / Site request limits. Not built for internet-scale traffic.
- Each click locks the link's row. A very popular link will lose some counts.
- Each link uses data storage (about 2 KB per record).

## Deploy
    sf project deploy start -o <org> --test-level RunSpecifiedTests --tests ShortLinkTest
    sf org assign permset -n Short_Link_Creator -o <org>

## Make redirects public (manual, in Setup)
1. Sites: register a domain and create an active Site.
2. Site > Public Access Settings > View Users > guest user: assign **Short Link Guest**.
3. Short URL: `https://<site-domain>/<site-path>/services/apexrest/s/{code}`
