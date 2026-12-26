---
name: s3x-osint-attack-surface
description: Build an organization's external surface from open sources only — subsidiary and acquisition mapping, bucket and SaaS exposure, code and CI leakage, secret sprawl, people and helpdesk intel for pretexting. Use before any packet-touching phase, or as pure T0 work. Skip when the client already handed you a complete asset list.
version: 1.0.0
author: Masriyan (sudo3rs)
license: MIT
tags: [osint, asm, attack-surface, cloud-exposure, github-dork, secrets]
---

# 🛰️ OSINT & Attack Surface Mapping

> The target tells you where it is weak. You just have to read.

Everything here sends **zero packets to the target** unless explicitly marked.

## When to use

- T0 phase of an engagement, or whenever the SOC must not see anything.
- To size an unknown organization before scoping a black-box test.
- To find the forgotten asset that makes the loud phase unnecessary.

## Preconditions

Only company name, one known domain, and the scope list. Work from an egress
that is not attributable: Tor for web scraping, cloud IP for API calls.

## Phase 1 — Organization, not hostnames

```bash
# legal entity graph: parent, subsidiaries, acquisitions
curl -s "https://api.opencorporates.com/v0.4/companies/search?q=$ORG" | jq -r '.results.companies[] | [.name,.jurisdiction_code,.company_number] | @tsv'
# ASN ownership
amass intel -org "$ORG" -asn
whois -h whois.radb.net -- "-i origin AS$(...)"
```

Cross-link what you find: press releases for acquisitions, job ads for
"migrating to Azure", SEC/IDX filings, trademark records, `crunchbase` style
data. Every subsidiary is a new scope negotiation and often a softer target.

## Phase 2 — Domain and certificate graph

```bash
subfinder -d $T -all -silent | anew domains.txt
amass enum -passive -d $T -o amass.txt
# CT-derived, includes SANs of neighbours and staging
curl -s "https://crt.sh/?q=%25.$T&output=json" | jq -r '.[]|(.name_value,.common_name)' | sort -u | anew domains.txt
# typosquat / lookalike inventory
dnstwist --registered $T -o csv > lookalikes.csv
```

Worth flagging: `staging`, `dev`, `uat`, `vpn`, `old`, `legacy`, `mail`,
`autodiscover`, `owa`, `adfs`, `sso`, `jenkins`, `gitlab`, `jira`, `nexus`,
`artifactory`, `grafana`, `kibana`, `minio`, `s3`, `storage`.

## Phase 3 — Cloud and storage exposure

```bash
# bucket permutations, cheap and passive-ish (S3/GS/Azure blob)
python3 - <<'EOF'
import itertools,sys
base=open('bases.txt').read().split()
for b in base:
    for s in ('','-dev','-prod','-backup','-assets','-static','-data','-logs','-media'):
        print(f"{b}{s}")
EOF
# probe each with the correct host syntax; 403 = exists, 200 = listable
curl -s -o /dev/null -w "%{http_code} %{url_effective}\n" "https://BUCKET.s3.amazonaws.com/"
curl -s -o /dev/null -w "%{http_code}\n" "https://storage.googleapis.com/BUCKET"
curl -s -o /dev/null -w "%{http_code}\n" "https://ACCOUNT.blob.core.windows.net/BUCKET?restype=container&comp=list"
```

Also sweep SaaS defaults: `*.atlassian.net`, `*.zendesk.com`, `*.myshopify.com`,
`*.sharepoint.com`, `*.azurewebsites.net`, `*.herokuapp.com`, `*.netlify.app`,
`*.vercel.app` — name-guess from the org name and check for "signup disabled"
(tenant exists) vs marketing page.

## Phase 4 — Code, CI and secret sprawl

```bash
# GitHub code search needs auth; use the API for precision
gh api -X GET search/code -f q="org:$ORG password" --jq '.items[]|.html_url' | head -50
for q in "AKIA" "BEGIN RSA PRIVATE KEY" "xox[baprs]-" "ghp_" "sk_live_" "AIza" "mongodb://" "postgres://"; do
  gh api -X GET search/code -f q="org:$ORG $q" --jq '.items[]|.repository.full_name+" "+.path'
done
```

Then the public mirrors and CI: `grep.app`, Sourcegraph public search, npm/PyPI
package name squatting on the org, Docker Hub org, GitLab public groups,
`/robots.txt` of docs sites, Wayback diffs for removed JS.

Validate any secret found *from a neutral IP* and record the account it belongs
to, never the full key.

## Phase 5 — People and process (pretext fuel)

| Need | Source |
|------|--------|
| Naming convention | LinkedIn, email permutation tools, signature blocks |
| Tech stack claims | job ads, StackShare, conference talks |
| Org chart / reporting lines | LinkedIn, press, `theorg.com` |
| Helpdesk process | status page, "how to request access" docs |
| MFA/vendor stack | Okta/Azure AD tenant discovery, DNS MX/SPF |
| Vacation calendar | out-of-office patterns, public holidays + local timezone |

Tenant discovery for M365 (useful for spray later):

```bash
curl -s "https://login.microsoftonline.com/getuserrealm.srf?login=probe@$T&xml=1" | grep -E 'NameSpaceType|FederationBrandName'
```

## Phase 6 — Prioritisation

Score every asset: `exposure (public/auth/internal) × freshness (live/forgotten)
× data value × exploit ease`. Forgotten-but-live beats shiny-and-hardened.
Produce a one-page map, not a 400-row CSV — the next phase consumes a ranked
shortlist.

## Telemetry map

| Action | Seen by target? | Notes |
|--------|-----------------|-------|
| CT logs, WHOIS, passive DNS | no | cached upstream |
| GitHub/`grep.app` code search | no | unless repo is private-logged |
| Bucket probe | yes if bucket exists | 1 request per candidate; keep < 5 rps |
| SaaS tenant check | yes, app logs | usually no SOC visibility |
| `dnstwist` DNS lookups | resolver only | not target |

## Failure modes

- **Everything is a CDN** — you map hostnames that all land on one edge IP. Keep
  hostnames, note the CDN, and rank by origin behaviour not by IP count.
- **Bucket false positives** — a 403 on `s3.amazonaws.com` means the *name* is
  taken by anyone on earth; confirm the content/owner before reporting.
- **Dead subsidiary data** — an acquired brand's domain may be parked; check
  `Date` and cert age before including.
- **Scope creep** — a subsidiary is not in scope until the client says so.

## Checklist

- [ ] Legal entity + ASN graph built
- [ ] Domain/cert graph deduped and bucketed
- [ ] Cloud storage candidates probed and confirmed
- [ ] Code/secret leakage searched per ecosystem
- [ ] People/process material collected for pretexting
- [ ] Ranked shortlist produced, out-of-scope items separated
- [ ] Every claim has a source URL and UTC timestamp

## Handoff

→ `s3x-stealth-recon` (live validation of shortlist) and
`s3x-cloud-attack-paths` (any confirmed cloud asset). Give the ranked list plus
the "forgotten assets" section separately — that one is usually the way in.
